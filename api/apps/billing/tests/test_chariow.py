"""Chariow : signature des Pulses, lecture des ventes, paiement unique qui ouvre une période d'accès."""

from __future__ import annotations

import hashlib
import hmac
import json
from datetime import UTC, datetime
from typing import Any

import httpx
import pytest
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.billing import subscriptions
from apps.billing.models import Payment, Plan, Subscription, WebhookEvent
from apps.billing.providers.base import InvalidSignatureError, ProviderError
from apps.billing.providers.chariow import ChariowProvider
from apps.core.errors import ValidationFailed
from conftest import configure_provider

SECRET = "whsec_test"


def sign(body: bytes, secret: str = SECRET) -> str:
    return "sha256=" + hmac.new(secret.encode(), body, hashlib.sha256).hexdigest()


def pulse(
    event: str = "successful.sale", *, user_id: str = "u1", sale_id: str = "sal_1", product: str = "prd_m"
) -> bytes:
    payload = {
        "event": event,
        "sale": {
            "id": sale_id,
            "status": "completed" if event == "successful.sale" else "failed",
            "amount": {"value": 4.99, "formatted": "$4.99", "currency": "usd"},
            "custom_metadata": {"user_id": user_id},
            "created_at": "2026-11-17T10:00:00+00:00",
            "completed_at": "2026-11-17T10:01:00+00:00" if event == "successful.sale" else None,
            "failed_at": "2026-11-17T10:01:00+00:00" if event == "failed.sale" else None,
        },
        "product": {"id": product},
        "customer": {"email": "a@b.c"},
        "store": {"id": "sto_1"},
    }
    # Corps compact comme Chariow : la signature porte sur les octets reçus
    return json.dumps(payload, separators=(",", ":")).encode()


class TestSignature:
    def test_valid(self) -> None:
        body = pulse()
        ChariowProvider(webhook_secret=SECRET).verify_signature(body=body, header=sign(body))

    @pytest.mark.parametrize("header", ["", "abc", "sha256=00", f"sha256={'0' * 64}"])
    def test_invalid(self, header: str) -> None:
        with pytest.raises(InvalidSignatureError):
            ChariowProvider(webhook_secret=SECRET).verify_signature(body=pulse(), header=header)

    def test_body_altered(self) -> None:
        header = sign(pulse(user_id="u1"))
        with pytest.raises(InvalidSignatureError):
            ChariowProvider(webhook_secret=SECRET).verify_signature(body=pulse(user_id="attacker"), header=header)

    def test_missing_secret(self) -> None:
        body = pulse()
        with pytest.raises(InvalidSignatureError, match="not configured"):
            ChariowProvider(webhook_secret="").verify_signature(body=body, header=sign(body))


class TestParse:
    def parse(self, body: bytes) -> Any:
        return ChariowProvider(webhook_secret=SECRET).parse_webhook(
            body=body, headers={"x-chariow-signature": sign(body), "x-pulse-delivery-id": "dlv_1"}
        )

    def test_successful_sale(self) -> None:
        event = self.parse(pulse())
        assert event.type == "payment_succeeded"
        assert event.event_id == "successful.sale:sal_1"
        assert event.user_id == "u1"
        assert event.occurred_at == datetime(2026, 11, 17, 10, 1, tzinfo=UTC)
        assert event.payment["amount_cents"] == 499
        assert event.payment["currency"] == "USD"
        assert event.payment["product_id"] == "prd_m"
        assert event.payment["one_time"] is True

    def test_failed_sale(self) -> None:
        assert self.parse(pulse("failed.sale")).type == "payment_failed"

    @pytest.mark.parametrize("kind", ["abandoned.sale", "license.issued", "affiliate.joined"])
    def test_other_events_ignored(self, kind: str) -> None:
        assert self.parse(pulse(kind)).type == "ignored"


class TestCheckout:
    def test_payload_and_redirect(self, monkeypatch: pytest.MonkeyPatch) -> None:
        sent: dict[str, Any] = {}

        def fake_post(url: str, **kwargs: Any) -> httpx.Response:
            sent.update(url=url, **kwargs)
            body = {"data": {"step": "payment", "payment": {"checkout_url": "https://pay.chariow.com/x"}}}
            return httpx.Response(201, json=body)

        monkeypatch.setattr(httpx, "post", fake_post)
        session = ChariowProvider(api_key="sk_test").create_checkout(
            user_id="u1",
            email="a@b.c",
            price_id="prd_m",
            amount_off_cents=0,
            percent_off=10,
            success_url="https://my-omeo.app/ok",
            cancel_url="https://my-omeo.app/ko",
            idempotency_key="idem",
            first_name="Awa",
            last_name="Diop",
            phone_number="771234567",
            phone_country="sn",
            promo_code="BIENVENUE",
        )
        assert session.url == "https://pay.chariow.com/x"
        assert sent["url"] == "https://api.chariow.com/v1/checkout"
        assert sent["headers"]["Authorization"] == "Bearer sk_test"
        assert sent["json"]["product_id"] == "prd_m"
        assert sent["json"]["phone"] == {"number": "771234567", "country_code": "SN"}
        assert sent["json"]["custom_metadata"]["user_id"] == "u1"
        assert sent["json"]["redirect_url"] == "https://my-omeo.app/ok"
        assert sent["json"]["discount_code"] == "BIENVENUE"

    def test_rejected_by_chariow(self, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setattr(httpx, "post", lambda url, **_: httpx.Response(422, json={}))
        with pytest.raises(ProviderError, match="422"):
            ChariowProvider(api_key="sk_test").create_checkout(
                user_id="u1",
                email="a@b.c",
                price_id="prd_m",
                amount_off_cents=0,
                percent_off=0,
                success_url="https://my-omeo.app/ok",
                cancel_url="https://my-omeo.app/ko",
                idempotency_key="idem",
                phone_number="771234567",
                phone_country="SN",
            )


@pytest.mark.django_db
class TestWebhookActivatesAccess:
    @pytest.fixture(autouse=True)
    def chariow(self, reference: None) -> None:
        configure_provider("payment", "chariow", secret_key="sk_live_x", webhook_secret=SECRET)
        # Identifiant du produit, ou lien de paiement du produit (l'identifiant prd_… en est extrait)
        Plan.objects.filter(code="plus_monthly").update(web_product_ids={"chariow": "prd_m"})
        Plan.objects.filter(code="plus_annual").update(web_product_ids={"chariow": "https://omeo.mychariow.shop/prd_y"})

    def post(self, body: bytes, signature: str | None = None) -> Any:
        return APIClient().generic(
            "POST",
            "/api/v1/webhooks/payments",
            body,  # type: ignore[arg-type]
            content_type="application/json",
            HTTP_X_CHARIOW_SIGNATURE=signature if signature is not None else sign(body),
        )

    def test_paid_month_then_replay(self, user: User) -> None:
        body = pulse(user_id=str(user.pk))
        for _ in range(2):
            assert self.post(body).status_code == 204
        subscription = Subscription.objects.get(channel="web")
        assert subscription.external_id == "sal_1"
        assert subscription.auto_renew is False
        assert subscription.plan.code == "plus_monthly"
        assert 28 <= (subscription.current_period_end - subscription.current_period_start).days <= 31
        assert Payment.objects.get(external_id="sal_1").status == "succeeded"
        assert WebhookEvent.objects.count() == 1

    def test_second_purchase_extends_after_current(self, user: User) -> None:
        self.post(pulse(user_id=str(user.pk), sale_id="sal_1"))
        self.post(pulse(user_id=str(user.pk), sale_id="sal_2", product="prd_y"))
        first, second = Subscription.objects.order_by("current_period_start")
        assert second.current_period_start == first.current_period_end
        assert second.current_period_end.year == first.current_period_end.year + 1

    def test_failed_sale_records_payment_only(self, user: User) -> None:
        assert self.post(pulse("failed.sale", user_id=str(user.pk))).status_code == 204
        assert not Subscription.objects.exists()
        assert Payment.objects.get(external_id="sal_1").status == "failed"

    def test_bad_signature_is_401(self, user: User) -> None:
        assert self.post(pulse(user_id=str(user.pk)), signature="sha256=bad").status_code == 401
        assert not Subscription.objects.exists()

    def test_checkout_requires_phone(self, user: User) -> None:
        with pytest.raises(ValidationFailed):
            subscriptions.create_checkout(
                user=user,
                plan_code="plus_monthly",
                promo_code=None,
                success_url="https://my-omeo.app/ok",
                cancel_url="https://my-omeo.app/ko",
                idempotency_key="idem",
            )
