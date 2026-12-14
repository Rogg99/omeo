"""Fournisseurs configurés depuis l'admin : rien n'est figé, secrets jamais renvoyés, paiement masqué si incomplet."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any

import httpx
import pytest
from rest_framework.test import APIClient

from apps.billing import subscriptions
from apps.billing.models import Plan
from apps.billing.providers.chariow import ChariowProvider, chariow_product_id
from apps.billing.providers.stripe import StripeProvider
from apps.core import integrations
from apps.core.models import AuditLog, IntegrationProvider
from apps.foodscan.client import Completion, ProviderChain, ProviderError, ProviderUnavailableError
from apps.foodscan.services import default_client
from conftest import configure_provider, login_client

pytestmark = pytest.mark.django_db


def _catalog() -> dict[str, Any]:
    response = APIClient().get("/api/v1/billing/plans")
    assert response.status_code == 200
    body: dict[str, Any] = response.json()
    return body


class TestPayments:
    def test_seed_creates_disabled_providers_and_no_checkout(self, reference: None) -> None:
        assert set(IntegrationProvider.objects.values_list("code", flat=True)) == {
            "chariow",
            "stripe",
            "openrouter",
            "rodiumai",
        }
        assert not IntegrationProvider.objects.filter(enabled=True).exists()
        catalog = _catalog()
        assert catalog["web_checkout"] == {"available": False, "phone_required": False}
        assert not any(p["web_checkout_available"] for p in catalog["plans"])

    def test_incomplete_provider_cannot_be_enabled(self, reference: None) -> None:
        spec = integrations.spec_for("payment", "chariow")
        assert spec is not None
        with pytest.raises(integrations.IncompleteProvider) as exc:
            integrations.update(
                spec=spec, enabled=True, priority=None, config=None, secrets={"secret_key": "sk"}, updated_by=None
            )
        assert exc.value.missing == ["webhook_secret"]

    def test_checkout_visible_only_when_provider_and_link_are_set(self, reference: None) -> None:
        configure_provider("payment", "chariow", secret_key="sk_live_1234", webhook_secret="whsec_9876")
        assert _catalog()["web_checkout"]["available"] is False  # aucun produit renseigné
        Plan.objects.filter(code="plus_monthly").update(
            web_product_ids={"chariow": "https://omeo.mychariow.shop/prd_abc123?ref=x"}
        )
        catalog = _catalog()
        by_code = {p["code"]: p for p in catalog["plans"]}
        assert by_code["plus_monthly"]["web_checkout_available"] is True
        assert by_code["plus_annual"]["web_checkout_available"] is False
        assert catalog["web_checkout"] == {"available": True, "phone_required": True}
        plan = Plan.objects.get(code="plus_monthly")
        assert subscriptions.web_product_id(plan, "chariow") == "prd_abc123"

    def test_provider_reads_admin_secrets(self, reference: None) -> None:
        configure_provider("payment", "stripe", secret_key="sk_test_abcd", webhook_secret="whsec_efgh")
        provider = subscriptions.payment_provider()
        assert isinstance(provider, StripeProvider)
        assert (provider.secret_key, provider.webhook_secret) == ("sk_test_abcd", "whsec_efgh")

    def test_only_one_payment_provider_is_active(self, reference: None) -> None:
        configure_provider("payment", "stripe", secret_key="sk_1", webhook_secret="wh_1")
        configure_provider("payment", "chariow", secret_key="sk_2", webhook_secret="wh_2")
        assert list(IntegrationProvider.objects.filter(enabled=True).values_list("code", flat=True)) == ["chariow"]
        assert isinstance(subscriptions.payment_provider(), ChariowProvider)

    def test_no_provider_means_checkout_unavailable(self, reference: None) -> None:
        with pytest.raises(subscriptions.PaymentsUnavailable):
            subscriptions.payment_provider()

    def test_secrets_are_encrypted_at_rest(self, reference: None) -> None:
        configure_provider("payment", "stripe", secret_key="sk_live_secret", webhook_secret="whsec_secret")
        row = IntegrationProvider.objects.get(code="stripe")
        assert "sk_live_secret" not in row.secrets

    @pytest.mark.parametrize(
        ("ref", "expected"),
        [
            ("prd_x1", "prd_x1"),
            ("https://omeo.mychariow.shop/prd_Ab12", "prd_Ab12"),
            ("https://omeo.mychariow.shop/", ""),
            ("", ""),
        ],
    )
    def test_chariow_product_from_link(self, ref: str, expected: str) -> None:
        assert chariow_product_id(ref) == expected


class TestAdminApi:
    def test_list_masks_secrets_and_update_is_audited(self, make_staff: Callable[..., Any]) -> None:
        member, _ = make_staff("superadmin")
        client = login_client(member, mfa_verified=True)
        response = client.patch(
            "/api/v1/admin/integrations/ai/openrouter",
            {
                "enabled": True,
                "secrets": {"api_key": "sk-or-1234567890"},
                "config": {"vision_model": "v"},
                "reason": "Mise en service",
            },
            format="json",
        )
        assert response.status_code == 200, response.content
        listed = {p["code"]: p for p in client.get("/api/v1/admin/integrations").json()}
        openrouter = listed["openrouter"]
        assert openrouter["enabled"] is True
        assert openrouter["configured"] is True
        assert openrouter["secrets"]["api_key"] == {"set": True, "last4": "7890"}
        assert "sk-or-1234567890" not in str(client.get("/api/v1/admin/integrations").content)
        log = AuditLog.objects.get(action="integration.update")
        assert "sk-or-1234567890" not in str(log.after) + str(log.before)

    def test_update_requires_step_up(self, make_staff: Callable[..., Any]) -> None:
        member, _ = make_staff("superadmin")
        client = login_client(member, mfa_verified=False)
        response = client.patch("/api/v1/admin/integrations/ai/openrouter", {"reason": "x" * 5}, format="json")
        assert response.status_code == 401

    def test_enabling_incomplete_provider_is_400(self, make_staff: Callable[..., Any]) -> None:
        member, _ = make_staff("superadmin")
        client = login_client(member, mfa_verified=True)
        response = client.patch(
            "/api/v1/admin/integrations/payment/stripe", {"enabled": True, "reason": "Essai"}, format="json"
        )
        assert response.status_code == 400
        assert set(response.json()["errors"]) == {"secret_key", "webhook_secret"}


class _Fake:
    def __init__(self, fail: bool, name: str, seen: list[str]) -> None:
        self.fail, self.name, self.seen = fail, name, seen

    def complete(self, *, messages: list[dict[str, Any]], model: str) -> Completion:
        self.seen.append(f"{self.name}:{model}")
        if self.fail:
            raise ProviderError("down")
        return Completion(content="{}", model=model, tokens_in=1, tokens_out=1, cost_usd_micros=None, raw={})


class TestAiProviders:
    def test_chain_falls_back_to_next_provider_with_its_own_model(self) -> None:
        seen: list[str] = []
        chain = ProviderChain([(_Fake(True, "openrouter", seen), "or-model"), (_Fake(False, "rodium", seen), "")])
        result = chain.complete(messages=[], model="default")
        assert seen == ["openrouter:or-model", "rodium:default"]
        assert result.model == "default"

    def test_no_provider_configured(self, reference: None) -> None:
        with pytest.raises(ProviderUnavailableError):
            default_client().complete(messages=[], model="m")

    def test_default_client_orders_by_priority(self, reference: None, monkeypatch: pytest.MonkeyPatch) -> None:
        configure_provider("ai", "rodiumai", api_key="rk-1", base_url="https://api.rodium.test/v1", vision_model="r-v")
        configure_provider("ai", "openrouter", api_key="ok-1", vision_model="o-v")
        calls: list[tuple[str, str]] = []

        def fake_post(self: Any, url: str, json: dict[str, Any], headers: dict[str, str]) -> httpx.Response:
            calls.append((url, json["model"]))
            if "openrouter" in url:
                return httpx.Response(401, request=httpx.Request("POST", url))
            assert "usage" not in json  # propre à OpenRouter
            body = {"model": json["model"], "choices": [{"message": {"content": "{}"}}], "usage": {}}
            return httpx.Response(200, json=body, request=httpx.Request("POST", url))

        monkeypatch.setattr(httpx.Client, "post", fake_post)
        result = default_client().complete(messages=[], model="fallback")
        assert calls == [
            ("https://openrouter.ai/api/v1/chat/completions", "o-v"),
            ("https://api.rodium.test/v1/chat/completions", "r-v"),
        ]
        assert result.model == "r-v"
