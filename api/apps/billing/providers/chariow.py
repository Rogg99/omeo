"""
Adaptateur Chariow de l'interface `PaymentProvider` (API REST, sans SDK). Chariow encaisse et rien d'autre :
pas d'abonnement chez eux, la durée d'accès est gérée par l'API Omeo (`subscriptions.handle_payments`).

Paiement : POST /v1/checkout sur le produit Chariow du plan (`Plan.web_product_ids["chariow"]`, id ou lien),
l'utilisateur Omeo voyage dans `custom_metadata` et revient dans le webhook.

Webhooks (« Pulses ») : en-tête `x-chariow-signature` = `sha256=<hex>`, HMAC-SHA256 du corps brut avec le secret
`whsec_…` de la Pulse. Pas d'horodatage signé : l'idempotence repose sur l'identifiant de la vente.
"""

from __future__ import annotations

import hashlib
import hmac
import json
import re
from datetime import UTC, datetime, timedelta
from decimal import Decimal
from typing import Any, Final

import httpx

from apps.billing.providers.base import (
    CheckoutSession,
    InvalidSignatureError,
    ProviderError,
    ProviderEvent,
)

API: Final = "https://api.chariow.com/v1"
TIMEOUT_S: Final = 10.0
# Chariow ne donne pas de durée de validité au lien de paiement : valeur indicative pour le client
CHECKOUT_TTL: Final = timedelta(hours=1)
SIGNATURE_PREFIX: Final = "sha256="
EVENT_TYPES: Final[dict[str, str]] = {"successful.sale": "payment_succeeded", "failed.sale": "payment_failed"}


_PRODUCT_ID: Final = re.compile(r"\bprd_[A-Za-z0-9]+")


def chariow_product_id(ref: str) -> str:
    """Identifiant `prd_…` du produit, qu'on ait saisi l'identifiant ou le lien de paiement du produit."""
    ref = (ref or "").strip()
    if not ref.lower().startswith("http"):
        return ref
    match = _PRODUCT_ID.search(ref)
    return match.group(0) if match else ""


def _parse_ts(value: Any) -> datetime:
    if not value:
        return datetime.now(tz=UTC)
    return datetime.fromisoformat(str(value))


def _minor_units(amount: Any) -> int:
    """Chariow donne les montants en unités principales (99 = 99,00)."""
    value = (amount or {}).get("value") if isinstance(amount, dict) else amount
    return int((Decimal(str(value or 0)) * 100).to_integral_value())


class ChariowProvider:
    requires_phone: Final = True

    def __init__(self, *, api_key: str = "", webhook_secret: str = "") -> None:
        self.api_key = api_key
        self.webhook_secret = webhook_secret

    def _post(self, path: str, data: dict[str, Any]) -> dict[str, Any]:
        if not self.api_key:
            raise ProviderError("payment secret key is not configured")
        try:
            response = httpx.post(
                f"{API}{path}",
                json=data,
                headers={"Authorization": f"Bearer {self.api_key}", "Accept": "application/json"},
                timeout=TIMEOUT_S,
            )
        except httpx.HTTPError as exc:
            raise ProviderError(f"chariow unreachable: {exc.__class__.__name__}") from exc
        if response.status_code >= 400:
            raise ProviderError(f"chariow {path} -> {response.status_code}")
        body: dict[str, Any] = response.json()
        return body

    def create_checkout(
        self,
        *,
        user_id: str,
        email: str,
        price_id: str,
        amount_off_cents: int,
        percent_off: int,
        success_url: str,
        cancel_url: str,
        idempotency_key: str,
        first_name: str = "",
        last_name: str = "",
        phone_number: str = "",
        phone_country: str = "",
        promo_code: str | None = None,
    ) -> CheckoutSession:
        # Les remises sont appliquées par Chariow à partir d'un code du même nom créé dans sa boutique
        del amount_off_cents, percent_off, cancel_url
        if not phone_number or not phone_country:
            raise ProviderError("chariow checkout requires a phone number")
        data: dict[str, Any] = {
            "product_id": price_id,
            "email": email,
            "first_name": first_name[:50] or "-",
            "last_name": last_name[:50] or "-",
            "phone": {"number": phone_number, "country_code": phone_country.upper()},
            "redirect_url": success_url,
            "custom_metadata": {"user_id": user_id, "checkout_ref": idempotency_key[:255]},
        }
        if promo_code:
            data["discount_code"] = promo_code
        body = self._post("/checkout", data).get("data") or {}
        if body.get("step") != "payment":
            # completed (gratuit) ou already_purchased : aucun paiement à faire, rien à activer côté Chariow
            raise ProviderError(f"chariow checkout step {body.get('step')!r}")
        return CheckoutSession(url=str(body["payment"]["checkout_url"]), expires_at=datetime.now(tz=UTC) + CHECKOUT_TTL)

    def create_portal(self, *, customer_id: str, return_url: str) -> str:
        raise ProviderError("chariow has no billing portal (one-time payments)")

    def refund(self, *, payment_external_id: str, amount_cents: int, idempotency_key: str) -> str:
        raise ProviderError("chariow refunds are made from the Chariow dashboard")

    def verify_signature(self, *, body: bytes, header: str) -> None:
        if not self.webhook_secret:
            raise InvalidSignatureError("payment webhook secret is not configured")
        if not header.startswith(SIGNATURE_PREFIX):
            raise InvalidSignatureError("malformed signature header")
        expected = hmac.new(self.webhook_secret.encode(), body, hashlib.sha256).hexdigest()
        if not hmac.compare_digest(expected, header.removeprefix(SIGNATURE_PREFIX)):
            raise InvalidSignatureError("signature mismatch")

    def parse_webhook(self, *, body: bytes, headers: dict[str, str]) -> ProviderEvent:
        self.verify_signature(body=body, header=headers.get("x-chariow-signature", ""))
        event = json.loads(body)
        kind = str(event.get("event") or headers.get("x-pulse-event", ""))
        sale: dict[str, Any] = event.get("sale") or {}
        sale_id = str(sale.get("id") or "")
        type_ = EVENT_TYPES.get(kind, "ignored")
        occurred_at = _parse_ts(sale.get("completed_at") or sale.get("failed_at") or sale.get("created_at"))
        # Clé métier : une vente n'est traitée qu'une fois, même rejouée depuis le tableau de bord Chariow
        event_id = f"{kind}:{sale_id}" if sale_id else str(headers.get("x-pulse-delivery-id", ""))
        if type_ == "ignored" or not sale_id:
            return ProviderEvent(event_id=event_id, type="ignored", occurred_at=occurred_at, user_id=None, raw=event)
        amount = sale.get("amount") or {}
        payment = {
            "external_id": sale_id,
            "subscription_external_id": sale_id,
            "product_id": str((event.get("product") or {}).get("id") or ""),
            "amount_cents": _minor_units(amount),
            "currency": str(amount.get("currency") or "USD")[:3].upper(),
            "receipt_url": "",
            "paid_at": occurred_at,
            "one_time": True,
        }
        metadata = sale.get("custom_metadata") or {}
        return ProviderEvent(
            event_id=event_id,
            type=type_,
            occurred_at=occurred_at,
            user_id=metadata.get("user_id"),
            payment=payment,
            raw=event,
        )
