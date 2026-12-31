"""Promotion d'un temps fort : public visé, envoi dans la fenêtre locale, bannière de l'app, email et désinscription."""

from __future__ import annotations

import re
from datetime import timedelta
from typing import Any

import pytest
from django.core import mail
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import Consent, User
from apps.billing.models import Plan, PromoCode, Subscription
from apps.marketing import calendar, rules, services
from apps.marketing.models import Moment, MomentStatus, Touch
from apps.notifications.services import preferences_for
from conftest import login_client

pytestmark = pytest.mark.django_db


def _consent(user: User) -> None:
    Consent.objects.create(user=user, kind="marketing", granted=True)
    preference = preferences_for(user)
    preference.categories = {**preference.categories, "campaigns": True}
    preference.save()
    user.email_verified_at = timezone.now()
    user.save(update_fields=["email_verified_at"])


def _moment(**extra: Any) -> Moment:
    today = timezone.localdate()
    promo = PromoCode.objects.create(code="FETE20", kind="percent", value=20)
    return Moment.objects.create(
        code="promo_day",
        kind="commercial",
        title={"fr": "Fête Omeo"},
        message={"fr": "20 % sur Plus aujourd'hui"},
        starts_on=today,
        ends_on=today + timedelta(days=2),
        weight=70,
        promo=promo,
        status=MomentStatus.RUNNING,
        steps_done=["prepare", "partners", "announce", "eve"],
        **extra,
    )


def _plus(user: User) -> None:
    plan = Plan.objects.exclude(interval="none").first()
    assert plan is not None
    now = timezone.now()
    Subscription.objects.create(
        user=user,
        plan=plan,
        channel="web",
        status="active",
        current_period_start=now - timedelta(days=1),
        current_period_end=now + timedelta(days=20),
        external_id=f"sub-{user.pk}",
    )


class TestCurrentPromo:
    def test_targeted_user_sees_promo(self, user: User, api: APIClient) -> None:
        _moment(poster_key="media/shared/poster.jpg", deeplink="omeo://plus")
        body = api.get("/api/v1/me/promo").json()["promo"]
        assert body["code"] == "FETE20"
        assert body["discount"]["label"] == "-20 %"
        assert body["poster_url"]
        assert body["deeplink"] == "omeo://plus"

    def test_plus_subscriber_excluded_when_audience_is_free(self, user: User, api: APIClient) -> None:
        _moment(audience="free")
        _plus(user)
        assert api.get("/api/v1/me/promo").json()["promo"] is None

    def test_used_code_is_not_offered_again(self, user: User) -> None:
        moment = _moment()
        assert moment.promo is not None
        moment.promo.redemptions.create(user=user)
        assert calendar.current_promo(user) is None


class TestDayStep:
    def test_waits_for_local_window_then_closes(self, user: User, monkeypatch: pytest.MonkeyPatch) -> None:
        _consent(user)
        moment = _moment()
        monkeypatch.setattr(rules, "in_marketing_quiet_hours", lambda _now: True)
        calendar.advance()
        moment.refresh_from_db()
        assert "day" not in moment.steps_done
        assert not Touch.objects.filter(user=user).exists()

        monkeypatch.setattr(rules, "in_marketing_quiet_hours", lambda _now: False)
        calendar.advance()
        moment.refresh_from_db()
        assert "day" in moment.steps_done
        assert Touch.objects.filter(user=user, channel="email").count() == 1

    def test_promo_email_has_poster_code_and_unsubscribe(
        self, user: User, monkeypatch: pytest.MonkeyPatch, anon: APIClient
    ) -> None:
        _consent(user)
        monkeypatch.setattr(rules, "in_marketing_quiet_hours", lambda _now: False)
        _moment(poster_key="media/shared/poster.jpg")
        calendar.advance()
        message = mail.outbox[-1]
        html = str(message.alternatives[0][0])  # type: ignore[attr-defined]
        assert "FETE20" in html
        assert "poster.jpg" in html
        assert message.extra_headers["List-Unsubscribe"].startswith("<")
        token = re.search(r"unsubscribe\?token=([^\s>\"&]+)", str(message.body))
        assert token is not None
        assert anon.post("/api/v1/marketing/unsubscribe", {"token": token.group(1)}, format="json").status_code == 204
        assert not services.marketing_consent(user)

    def test_no_email_without_consent(self, user: User, monkeypatch: pytest.MonkeyPatch) -> None:
        monkeypatch.setattr(rules, "in_marketing_quiet_hours", lambda _now: False)
        _moment()
        calendar.advance()
        assert not Touch.objects.filter(user=user, channel="email").exists()


def test_admin_rejects_unknown_deeplink(superadmin: tuple[User, str]) -> None:
    staff_api = login_client(superadmin[0], mfa_verified=True)
    today = timezone.localdate().isoformat()
    response = staff_api.post(
        "/api/v1/admin/marketing/moments",
        {
            "code": "x",
            "kind": "commercial",
            "title": {"fr": "X"},
            "message": {"fr": "X"},
            "starts_on": today,
            "ends_on": today,
            "deeplink": "omeo://scan",
        },
        format="json",
    )
    assert response.status_code == 400
