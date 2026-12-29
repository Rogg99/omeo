"""App d'annotation, lot 7 : profil de paiement vérifié par SMS et relevés hebdomadaires (F15)."""

from __future__ import annotations

import re
from collections.abc import Callable
from datetime import date, datetime, timedelta
from typing import Any
from zoneinfo import ZoneInfo

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.annotation import payroll
from apps.annotation.models import (
    Annotator,
    AnnotatorStatus,
    PayoutMethod,
    PayrollReport,
    PayrollStatement,
    StatementStatus,
    Tier,
)
from apps.foodscan.models import ScanReview

pytestmark = pytest.mark.django_db
PAYOUT = "/api/v1/annotation/me/payout-method"
BODY = {
    "operator": "orange_money",
    "phone": "+237 699 45 68 21",
    "holder_name": "Awa Ngono",
    "legal_name": "Awa Ngono",
    "owner_confirmed": True,
}
MONDAY = date(2026, 12, 21)  # semaine du 21 au 27 décembre 2026

MakeAnnotator = Callable[..., tuple[User, APIClient]]


@pytest.fixture
def sent(monkeypatch: pytest.MonkeyPatch) -> list[str]:
    texts: list[str] = []
    monkeypatch.setattr("apps.core.sms.send", lambda *, phone, text: texts.append(text))
    return texts


def code_of(texts: list[str]) -> str:
    match = re.search(r"\d{6}", texts[-1])
    assert match is not None
    return match.group()


def correct(user: User, n: int, *, when: datetime, tier: str = Tier.GOOD, duration_ms: int = 4000) -> None:
    ScanReview.objects.bulk_create(
        ScanReview(
            user=user,
            source=ScanReview.Source.ANNOTATION,
            verdict="confirm",
            is_correct=True,
            judged_at=when,
            reviewer_tier=tier,
            duration_ms=duration_ms,
        )
        for _ in range(n)
    )


def in_week(hours: int = 30) -> datetime:
    return datetime(2026, 12, 21, tzinfo=ZoneInfo("UTC")) + timedelta(hours=hours)


class TestPayoutMethod:
    def test_queue_needs_verified_profile(self, make_annotator: MakeAnnotator) -> None:
        user, client = make_annotator()
        PayoutMethod.objects.filter(annotator__user=user).delete()
        response = client.get("/api/v1/annotation/queue")
        assert (response.status_code, response.json()["code"]) == (403, "payout_method_required")
        assert client.get("/api/v1/annotation/me").json()["payout_ready"] is False

    def test_sms_code_verifies_number(self, make_annotator: MakeAnnotator, sent: list[str]) -> None:
        user, client = make_annotator()
        PayoutMethod.objects.filter(annotator__user=user).delete()
        body = client.put(PAYOUT, BODY, format="json").json()
        assert (body["verified"], body["pending_verification"]) == (False, True)
        assert "mtn_momo" in body["operators"]
        assert client.post(f"{PAYOUT}/verify", {"code": "000000"}, format="json").status_code == 400
        verified = client.post(f"{PAYOUT}/verify", {"code": code_of(sent)}, format="json").json()
        assert verified["verified"] is True
        assert verified["phone_masked"] == "+237 ••• ••• 821"
        method = PayoutMethod.objects.get(annotator__user=user)
        assert "699" not in method.phone  # chiffré au repos
        assert method.changed_at is None  # premier numéro : pas une modification
        assert client.get("/api/v1/annotation/queue").status_code == 200

    def test_new_number_needs_new_code(self, make_annotator: MakeAnnotator, sent: list[str]) -> None:
        user, client = make_annotator()
        PayoutMethod.objects.filter(annotator__user=user).delete()
        client.put(PAYOUT, BODY, format="json")
        client.post(f"{PAYOUT}/verify", {"code": code_of(sent)}, format="json")
        client.put(PAYOUT, {**BODY, "phone": "", "holder_name": "Awa N. Ngono"}, format="json")
        assert len(sent) == 1  # numéro vérifié gardé : pas de code
        assert client.get(PAYOUT).json()["holder_name"] == "Awa N. Ngono"
        client.put(PAYOUT, {**BODY, "phone": "+237677123412"}, format="json")
        assert len(sent) == 2
        assert client.get(PAYOUT).json()["phone_masked"] == "+237 ••• ••• 821"  # ancien numéro jusqu'au code
        client.post(f"{PAYOUT}/verify", {"code": code_of(sent)}, format="json")
        assert PayoutMethod.objects.get(annotator__user=user).changed_at is not None

    def test_code_attempts_are_limited(self, make_annotator: MakeAnnotator, sent: list[str]) -> None:
        user, client = make_annotator()
        PayoutMethod.objects.filter(annotator__user=user).delete()
        client.put(PAYOUT, BODY, format="json")
        for _ in range(payroll.CODE_MAX_ATTEMPTS):
            client.post(f"{PAYOUT}/verify", {"code": "000000"}, format="json")
        response = client.post(f"{PAYOUT}/verify", {"code": code_of(sent)}, format="json")
        assert response.status_code == 400

    def test_invalid_fields(self, make_annotator: MakeAnnotator, sent: list[str]) -> None:
        _, client = make_annotator()
        body = {**BODY, "operator": "wave", "phone": "699456821", "owner_confirmed": False}
        response = client.put(PAYOUT, body, format="json")
        assert response.status_code == 400
        assert set(response.json()["errors"]) >= {"operator", "phone", "owner_confirmed"}
        assert sent == []

    def test_sms_unavailable(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.SMS_BACKEND = "disabled"
        _, client = make_annotator()
        assert client.put(PAYOUT, {**BODY, "phone": "+237677000111"}, format="json").status_code == 503


class TestStatements:
    def test_rate_and_exclusions(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_PAYROLL_MIN_PAYOUT_CENTS = 100
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        correct(user, 137, when=in_week())
        correct(user, 5, when=in_week(), tier=Tier.RETRAIN)  # en 🟠 : non payé
        correct(user, 5, when=in_week(), tier=Tier.CALIBRATING)
        correct(user, 5, when=in_week(), duration_ms=500)  # trop rapide
        correct(user, 5, when=in_week(hours=24 * 8))  # semaine suivante
        statement = payroll.close_week(annotator, MONDAY)
        assert (statement.correct_count, statement.total_cents, statement.status) == (137, 274, "to_pay")
        assert payroll.close_week(annotator, MONDAY).pk == statement.pk  # figé

    def test_below_minimum_is_carried(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        correct(user, 31, when=in_week())
        first = payroll.close_week(annotator, MONDAY)
        assert (first.status, first.carry_out_cents) == (StatementStatus.BELOW_MINIMUM, 62)
        correct(user, 20, when=in_week(hours=24 * 7 + 5))
        second = payroll.close_week(annotator, MONDAY + timedelta(days=7))
        assert (second.carried_in_cents, second.total_cents, second.status) == (62, 102, "to_pay")

    def test_suspended_is_frozen_and_cap_alerts(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_PAYROLL_WEEKLY_CAP_CENTS = 100
        user, _ = make_annotator()
        Annotator.objects.filter(user=user).update(status=AnnotatorStatus.SUSPENDED)
        annotator = Annotator.objects.get(user=user)
        correct(user, 310, when=in_week())
        statement = payroll.close_week(annotator, MONDAY)
        assert (statement.status, statement.over_cap, statement.carry_out_cents) == ("frozen", True, 0)

    def test_close_runs_for_finished_weeks_only(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        Annotator.objects.filter(user=user).update(created_at=datetime(2026, 12, 1, tzinfo=ZoneInfo("UTC")))
        sunday = datetime(2026, 12, 27, 20, tzinfo=ZoneInfo("UTC"))
        assert payroll.close_payroll_week(sunday) == 1  # semaine du 14 au 20
        assert payroll.close_payroll_week(sunday) == 0
        assert PayrollStatement.objects.get().week_start == date(2026, 12, 14)

    def test_payroll_endpoint(self, make_annotator: MakeAnnotator) -> None:
        user, client = make_annotator()
        correct(user, 34, when=timezone.now())
        ScanReview.objects.create(user=user, source=ScanReview.Source.ANNOTATION, verdict="confirm")
        body = client.get("/api/v1/annotation/me/payroll").json()
        assert body["week"]["correct"] == 34
        assert body["week"]["earned_cents"] == 68
        assert body["week"]["pending"] == 1
        assert (body["rate_cents"], body["min_payout_cents"], body["currency"]) == (2, 100, "USD")


class TestReport:
    def test_report_lists_accounts_once(
        self, settings: Any, monkeypatch: pytest.MonkeyPatch, make_annotator: MakeAnnotator, sent: list[str]
    ) -> None:
        settings.TELEGRAM_BOT_TOKEN, settings.TELEGRAM_CHAT_IDS = "token", ["finance"]
        messages: list[tuple[str, list[str] | None]] = []
        monkeypatch.setattr(
            "apps.alerts.telegram.send", lambda text, *, chat_ids=None: messages.append((text, chat_ids))
        )
        payer, client = make_annotator()
        PayoutMethod.objects.filter(annotator__user=payer).delete()
        client.put(PAYOUT, BODY, format="json")
        client.post(f"{PAYOUT}/verify", {"code": code_of(sent)}, format="json")
        make_annotator()  # sans retour cette semaine
        Annotator.objects.update(created_at=datetime(2026, 12, 1, tzinfo=ZoneInfo("UTC")))
        correct(payer, 412, when=in_week())
        monday = datetime(2026, 12, 28, 7, tzinfo=ZoneInfo("UTC"))  # 08:00 à Douala
        assert payroll.send_payroll_report(monday) is True
        assert payroll.send_payroll_report(monday) is False
        text, chats = messages[0]
        assert chats == ["finance"]
        assert "Total à payer : 8,24 USD" in text
        assert "+237699456821" in text
        assert "Awa Ngono" in text
        assert "SANS RETOUR" in text
        assert PayrollReport.objects.get().messages == 1

    def test_report_is_chunked(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_PAYROLL_REPORT_CHUNK = 2
        for _ in range(5):
            user, _ = make_annotator()
            payroll.close_week(Annotator.objects.get(user=user), MONDAY)
        pages = payroll.build_report(MONDAY)
        assert len(pages) == 3
        assert "3/3" in pages[-1]
