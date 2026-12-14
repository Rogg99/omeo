"""Programme bêta : inscription, confirmation par email, validation, envoi des versions, désinscription."""

from __future__ import annotations

import re
from collections.abc import Callable
from typing import Any

import pytest
from django.core import mail
from rest_framework.test import APIClient

from apps.beta.models import BetaStatus, BetaTester
from apps.core import settings_store
from apps.core.models import AuditLog
from conftest import login_client

pytestmark = pytest.mark.django_db
SIGNUP = {"email": "Awa@Example.com", "name": "Awa", "platform": "android", "consent": True}


def _token(path: str) -> str:
    match = re.search(rf"/beta/{path}\?token=(\S+)", str(mail.outbox[-1].body))
    assert match, mail.outbox[-1].body
    return match.group(1)


def _signup_and_confirm(anon: APIClient) -> BetaTester:
    assert anon.post("/api/v1/beta/testers", SIGNUP, format="json").status_code == 202
    assert anon.post("/api/v1/beta/testers/confirm", {"token": _token("confirm")}, format="json").status_code == 200
    return BetaTester.objects.get()


@pytest.fixture
def links(reference: None) -> None:
    settings_store.set_value("beta.android_url", "https://play.google.com/apps/testing/com.steps.app.omeo")
    settings_store.set_value("beta.ios_url", "https://testflight.apple.com/join/abc")
    settings_store.set_value("beta.latest_version", "1.2.0-beta.1")
    settings_store.invalidate()


@pytest.fixture
def manager(make_staff: Callable[..., Any]) -> APIClient:
    member, _ = make_staff("support")
    return login_client(member)


class TestSignup:
    def test_signup_sends_confirmation_then_confirm(self, reference: None, anon: APIClient) -> None:
        tester = _signup_and_confirm(anon)
        assert tester.status == BetaStatus.CONFIRMED
        assert len(mail.outbox) == 2  # confirmation, puis « inscription enregistrée »

    def test_same_answer_for_known_address(self, reference: None, anon: APIClient) -> None:
        _signup_and_confirm(anon)
        response = anon.post("/api/v1/beta/testers", {**SIGNUP, "email": "awa@example.com"}, format="json")
        assert response.status_code == 202
        assert BetaTester.objects.count() == 1
        assert len(mail.outbox) == 2  # aucun nouvel email : déjà confirmé

    def test_consent_required(self, reference: None, anon: APIClient) -> None:
        response = anon.post("/api/v1/beta/testers", {**SIGNUP, "consent": False}, format="json")
        assert response.status_code == 400

    def test_invalid_token(self, reference: None, anon: APIClient) -> None:
        response = anon.post("/api/v1/beta/testers/confirm", {"token": "forged"}, format="json")
        assert response.status_code == 400

    def test_closed(self, reference: None, anon: APIClient) -> None:
        settings_store.set_value("beta.enabled", False)
        settings_store.invalidate()
        assert anon.post("/api/v1/beta/testers", SIGNUP, format="json").status_code == 409

    def test_app_config_exposes_signup_and_store_links(self, reference: None, anon: APIClient) -> None:
        body = anon.get("/api/v1/app/config").json()
        assert body["beta_signup_open"] is True
        # Lien vide = « Bientôt disponible » sur le site
        assert body["store_urls"] == {"google_play": "", "app_store": ""}


class TestValidation:
    def test_approve_sends_download_link(self, links: None, anon: APIClient, manager: APIClient) -> None:
        tester = _signup_and_confirm(anon)
        response = manager.post(
            f"/api/v1/admin/beta-testers/{tester.pk}/decision", {"decision": "approve"}, format="json"
        )
        assert response.status_code == 200, response.content
        assert response.json()["status"] == "approved"
        assert "https://play.google.com/apps/testing/com.steps.app.omeo" in mail.outbox[-1].body
        assert "1.2.0-beta.1" in mail.outbox[-1].body
        assert AuditLog.objects.filter(action="beta.approve").exists()

    def test_cannot_approve_unconfirmed(self, links: None, anon: APIClient, manager: APIClient) -> None:
        anon.post("/api/v1/beta/testers", SIGNUP, format="json")
        tester = BetaTester.objects.get()
        response = manager.post(
            f"/api/v1/admin/beta-testers/{tester.pk}/decision", {"decision": "approve"}, format="json"
        )
        assert response.status_code == 409

    def test_cannot_approve_without_download_link(self, reference: None, anon: APIClient, manager: APIClient) -> None:
        tester = _signup_and_confirm(anon)
        response = manager.post(
            f"/api/v1/admin/beta-testers/{tester.pk}/decision", {"decision": "approve"}, format="json"
        )
        assert response.json()["code"] == "beta_link_missing"

    def test_release_is_sent_once_per_version(self, links: None, anon: APIClient, manager: APIClient) -> None:
        tester = _signup_and_confirm(anon)
        manager.post(f"/api/v1/admin/beta-testers/{tester.pk}/decision", {"decision": "approve"}, format="json")
        assert manager.post("/api/v1/admin/beta/release").json() == {"sent": 0}  # déjà reçue à la validation
        settings_store.set_value("beta.latest_version", "1.2.0-beta.2")
        settings_store.invalidate()
        assert manager.post("/api/v1/admin/beta/release").json() == {"sent": 1}
        assert "1.2.0-beta.2" in mail.outbox[-1].body
        assert manager.post("/api/v1/admin/beta/release").json() == {"sent": 0}

    def test_unsubscribe_stops_releases(self, links: None, anon: APIClient, manager: APIClient) -> None:
        tester = _signup_and_confirm(anon)
        manager.post(f"/api/v1/admin/beta-testers/{tester.pk}/decision", {"decision": "approve"}, format="json")
        token = _token("unsubscribe")
        assert anon.post("/api/v1/beta/testers/unsubscribe", {"token": token}, format="json").status_code == 204
        settings_store.set_value("beta.latest_version", "2.0.0")
        settings_store.invalidate()
        assert manager.post("/api/v1/admin/beta/release").json() == {"sent": 0}

    def test_list_requires_permission(self, reference: None, make_staff: Callable[..., Any]) -> None:
        member, _ = make_staff("moderation")
        assert login_client(member).get("/api/v1/admin/beta-testers").status_code == 403
