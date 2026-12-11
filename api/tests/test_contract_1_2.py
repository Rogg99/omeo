"""Contrat 1.2.0 : checklist d'accueil, activité du jour, comptes liés, réponse au support, parrainage, sport."""

from __future__ import annotations

import uuid
from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from rest_framework.test import APIClient

from apps.accounts import social
from apps.accounts.models import SocialAccount, User
from apps.core.localtime import local_today
from apps.nutrition.services import add_water
from apps.support.models import Ticket, TicketStatus

pytestmark = pytest.mark.django_db


def fake_identity(monkeypatch: pytest.MonkeyPatch, *, subject: str = "google-sub-1") -> None:
    def _verify(provider: str, token: str, *, nonce: str | None) -> social.SocialIdentity:
        return social.SocialIdentity(provider=provider, subject=subject, email="awa@gmail.com", email_verified=True)

    monkeypatch.setattr(social, "verify", _verify)


class TestHome:
    def test_getting_started_for_new_account(self, api: APIClient) -> None:
        checklist = api.get("/api/v1/me/home").json()["getting_started"]
        assert checklist["total"] == 4
        assert checklist["done"] == 1
        assert [i["kind"] for i in checklist["items"]] == ["profile", "first_meal", "connect_health", "first_water"]

    def test_getting_started_counts_water(self, api: APIClient, user: User) -> None:
        add_water(user=user, amount_ml=250)
        checklist = api.get("/api/v1/me/home").json()["getting_started"]
        assert checklist["done"] == 2
        assert next(i for i in checklist["items"] if i["kind"] == "first_water")["done"] is True

    def test_getting_started_sees_days_before_this_week(self, api: APIClient, user: User) -> None:
        # Inscrit il y a 6 jours, eau bue le jour de l'inscription : peut tomber la semaine précédente.
        signup_day = local_today(user) - timedelta(days=6)
        User.objects.filter(pk=user.pk).update(created_at=user.created_at - timedelta(days=6))
        add_water(user=user, amount_ml=250, day=signup_day)
        checklist = api.get("/api/v1/me/home").json()["getting_started"]
        assert next(i for i in checklist["items"] if i["kind"] == "first_water")["done"] is True

    def test_day_activity_and_over_by(self, api: APIClient) -> None:
        day = api.get("/api/v1/me/home").json()["day"]
        assert day["activity"] == {
            "steps": 0,
            "steps_goal": 8000,
            "steps_percent": 0,
            "source": None,
            "synced_at": None,
        }
        assert day["kcal"]["over_by"] == 0


class TestSocialAccounts:
    def test_link_then_unlink(self, api: APIClient, monkeypatch: pytest.MonkeyPatch) -> None:
        fake_identity(monkeypatch)
        response = api.post("/api/v1/me/social-accounts", {"provider": "google", "id_token": "t"}, format="json")
        assert response.status_code == 201
        assert response.json() == {"provider": "google", "email": "awa@gmail.com"}
        again = api.post("/api/v1/me/social-accounts", {"provider": "google", "id_token": "t"}, format="json")
        assert again.status_code == 409
        assert again.json()["code"] == "social_already_linked"
        assert api.delete("/api/v1/me/social-accounts/google").status_code == 204
        assert api.get("/api/v1/me/social-accounts").json() == []

    def test_identity_of_another_account(
        self, api: APIClient, make_user: Callable[..., User], monkeypatch: pytest.MonkeyPatch
    ) -> None:
        fake_identity(monkeypatch)
        other = make_user(email="autre@example.com")
        SocialAccount.objects.create(user=other, provider="google", subject="google-sub-1")
        response = api.post("/api/v1/me/social-accounts", {"provider": "google", "id_token": "t"}, format="json")
        assert response.status_code == 409
        assert response.json()["code"] == "social_in_use"

    def test_last_login_method_kept(self, api: APIClient, user: User) -> None:
        user.set_unusable_password()
        user.save()
        SocialAccount.objects.create(user=user, provider="apple", subject="apple-sub")
        response = api.delete("/api/v1/me/social-accounts/apple")
        assert response.status_code == 409
        assert response.json()["code"] == "last_login_method"

    def test_unlink_unknown_provider(self, api: APIClient) -> None:
        assert api.delete("/api/v1/me/social-accounts/google").status_code == 404


class TestTicketReply:
    def _ticket(self, api: APIClient) -> Ticket:
        api.post(
            "/api/v1/support/tickets",
            {"category": "question", "subject": "Analyse photo", "message": "Ma photo n'est pas reconnue."},
            format="json",
            HTTP_IDEMPOTENCY_KEY=str(uuid.uuid4()),
        )
        return Ticket.objects.get()

    def _reply(self, api: APIClient, ticket: Ticket, body: str = "Merci, voici plus de détails.") -> Any:
        return api.post(
            f"/api/v1/me/tickets/{ticket.pk}/messages",
            {"body": body},
            format="json",
            HTTP_IDEMPOTENCY_KEY=str(uuid.uuid4()),
        )

    def test_reply_reopens(self, api: APIClient) -> None:
        ticket = self._ticket(api)
        Ticket.objects.filter(pk=ticket.pk).update(status=TicketStatus.RESOLVED)
        response = self._reply(api, ticket)
        assert response.status_code == 201
        body = response.json()
        assert body["status"] == "open"
        assert [m["direction"] for m in body["messages"]] == ["inbound", "inbound"]

    def test_closed_ticket(self, api: APIClient) -> None:
        ticket = self._ticket(api)
        Ticket.objects.filter(pk=ticket.pk).update(status=TicketStatus.CLOSED)
        response = self._reply(api, ticket)
        assert response.status_code == 409
        assert response.json()["code"] == "ticket_closed"

    def test_other_users_ticket(self, api: APIClient, make_user: Callable[..., User]) -> None:
        ticket = self._ticket(api)
        Ticket.objects.filter(pk=ticket.pk).update(user=make_user(email="autre@example.com"))
        assert self._reply(api, ticket).status_code == 404


class TestReferralAndSport:
    def test_referral_days(self, api: APIClient) -> None:
        body = api.get("/api/v1/me/referral").json()
        assert body["days_per_referral"] == 7
        assert body["referee_trial_days"] > 0
        assert str(body["referee_trial_days"]) in body["share_message"]

    def test_week_summary_null_without_meals(self, api: APIClient) -> None:
        assert api.get("/api/v1/me/activity").json()["week_summary"] is None
