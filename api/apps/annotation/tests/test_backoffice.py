"""App d'annotation, lot 8 : panneau admin des annotateurs, écran de paie et alertes (F16)."""

from __future__ import annotations

import io
from collections.abc import Callable
from datetime import date, datetime, timedelta
from typing import Any
from zoneinfo import ZoneInfo

import pytest
from PIL import Image
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.alerts.models import AdminAlert
from apps.annotation import payroll, vigilance
from apps.annotation.models import (
    Annotator,
    AnnotatorStatus,
    PayrollAdjustment,
    PayrollPayment,
    PayrollStatement,
    ReliabilitySnapshot,
    StatementStatus,
    Tier,
)
from apps.core import storage
from apps.core.models import AuditLog
from apps.foodscan.models import ScanReview
from apps.meals.models import Upload
from conftest import login_client

pytestmark = pytest.mark.django_db
ADMIN = "/api/v1/admin/annotation"
MONDAY = date(2026, 12, 21)

MakeAnnotator = Callable[..., tuple[User, APIClient]]


def staff(make_staff: Callable[..., Any], role: str, *, step_up: bool = True) -> APIClient:
    member, _ = make_staff(role)
    return login_client(member, mfa_verified=step_up)


@pytest.fixture
def finance(make_staff: Callable[..., Any]) -> APIClient:
    return staff(make_staff, "finance")


def correct(user: User, n: int) -> None:
    when = datetime(2026, 12, 22, 10, tzinfo=ZoneInfo("UTC"))
    ScanReview.objects.bulk_create(
        ScanReview(
            user=user,
            source=ScanReview.Source.ANNOTATION,
            verdict="confirm",
            is_correct=True,
            judged_at=when,
            reviewer_tier=Tier.GOOD,
            duration_ms=4000,
        )
        for _ in range(n)
    )


def statement(make_annotator: MakeAnnotator, n: int = 100) -> PayrollStatement:
    user, _ = make_annotator()
    correct(user, n)
    return payroll.close_week(Annotator.objects.get(user=user), MONDAY)


def png() -> bytes:
    buffer = io.BytesIO()
    Image.new("RGB", (40, 30), "green").save(buffer, format="PNG")
    return buffer.getvalue()


@pytest.fixture
def proof(bucket: dict[str, bytes], monkeypatch: pytest.MonkeyPatch, finance: APIClient) -> Callable[..., str]:
    def _ticket(**kw: Any) -> storage.PresignedUpload:
        return storage.PresignedUpload(
            key=kw["key"], url="https://s3.test/up", method="PUT", headers={}, expires_at=datetime.now(ZoneInfo("UTC"))
        )

    monkeypatch.setattr(storage, "presign_upload", _ticket)

    def _upload(data: bytes | None = None) -> str:
        response = finance.post(
            f"{ADMIN}/payroll/proof-uploads", {"content_type": "image/png", "size": 1000}, format="json"
        )
        assert response.status_code == 201, response.content
        upload = Upload.objects.get(pk=response.json()["id"])
        bucket[upload.storage_key] = png() if data is None else data
        return str(upload.pk)

    return _upload


class TestAnnotators:
    def test_list_filters_and_detail(self, moderator: APIClient, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator("CM")
        make_annotator("SN", tier=Tier.WATCH)
        correct(user, 3)
        rows = moderator.get(f"{ADMIN}/annotators", {"country": "cm"}).json()["results"]
        assert [row["country"] for row in rows] == ["CM"]
        assert len(moderator.get(f"{ADMIN}/annotators", {"tier": "watch"}).json()["results"]) == 1
        annotator = Annotator.objects.get(user=user)
        detail = moderator.get(f"{ADMIN}/annotators/{annotator.pk}").json()
        assert detail["breakdown"]["correct"] == 3
        assert detail["payout"]["verified"] is True
        assert "phone" not in detail["payout"]

    def test_suspend_reactivate_with_audit(self, moderator: APIClient, make_annotator: MakeAnnotator) -> None:
        user, client = make_annotator()
        annotator = Annotator.objects.get(user=user)
        url = f"{ADMIN}/annotators/{annotator.pk}/status"
        assert moderator.post(url, {"action": "suspend"}, format="json").status_code == 400  # motif obligatoire
        body = moderator.post(url, {"action": "suspend", "reason": "Fraude"}, format="json").json()
        assert body["status"] == AnnotatorStatus.SUSPENDED
        assert client.get("/api/v1/annotation/queue").status_code == 403
        assert moderator.post(url, {"action": "retrain", "reason": "Essai"}, format="json").json()["code"] == (
            "annotator_suspended"
        )
        assert moderator.post(url, {"action": "reactivate", "reason": "Erreur"}, format="json").status_code == 200
        assert moderator.post(url, {"action": "reactivate", "reason": "Encore"}, format="json").status_code == 409
        logs = AuditLog.objects.filter(action="annotation.status", target_id=str(annotator.pk))
        assert logs.count() == 2
        assert {log.reason for log in logs} == {"Fraude", "Erreur"}

    def test_grant_validator(self, moderator: APIClient, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        url = f"{ADMIN}/annotators/{annotator.pk}/status"
        assert moderator.post(url, {"action": "grant_validator", "reason": "Fiable"}, format="json").json()[
            "is_validator"
        ]

    def test_permissions(self, make_staff: Callable[..., Any], finance: APIClient) -> None:
        support = staff(make_staff, "support")
        assert support.get(f"{ADMIN}/annotators").status_code == 403
        assert support.get(f"{ADMIN}/payroll").status_code == 403
        assert finance.get(f"{ADMIN}/payroll").status_code == 200

    def test_adjustment_applied_at_close(self, finance: APIClient, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        url = f"{ADMIN}/annotators/{annotator.pk}/adjustments"
        assert finance.post(url, {"cents": -40, "reason": "Avis frauduleux"}, format="json").status_code == 201
        correct(user, 100)  # 200 cents
        closed = payroll.close_week(annotator, MONDAY)
        assert (closed.adjustment_cents, closed.total_cents) == (-40, 160)
        assert PayrollAdjustment.objects.get(annotator=annotator).statement_id == closed.pk


class TestPayroll:
    def test_list_with_summary_masks_numbers(self, finance: APIClient, make_annotator: MakeAnnotator) -> None:
        statement(make_annotator)
        body = finance.get(f"{ADMIN}/payroll", {"week": "2026-12-24"}).json()
        assert body["summary"]["week_start"] == "2026-12-21"
        assert body["summary"]["to_pay_cents"] == 200
        assert body["results"][0]["status"] == StatementStatus.TO_PAY

    def test_mark_paid_needs_step_up(self, make_staff: Callable[..., Any], make_annotator: MakeAnnotator) -> None:
        row = statement(make_annotator)
        client = staff(make_staff, "finance", step_up=False)
        response = client.post(f"{ADMIN}/payroll/{row.pk}/mark-paid", {}, format="json")
        assert response.status_code == 401

    def test_mark_paid_cancel_and_proof(
        self, finance: APIClient, proof: Callable[..., str], bucket: dict[str, bytes], make_annotator: MakeAnnotator
    ) -> None:
        row = statement(make_annotator)
        body = {"reference": "MP261222.1530.A1", "paid_on": "2026-12-22", "upload_id": proof()}
        paid = finance.post(f"{ADMIN}/payroll/{row.pk}/mark-paid", body, format="json")
        assert paid.status_code == 200, paid.content
        assert paid.json()["status"] == StatementStatus.PAID
        stored = PayrollPayment.objects.get(statement=row)
        assert bucket[stored.proof_key][:2] == b"\xff\xd8"  # ré-encodée en JPEG
        again = finance.post(f"{ADMIN}/payroll/{row.pk}/mark-paid", {**body, "upload_id": proof()}, format="json")
        assert again.json()["code"] == "statement_not_payable"
        assert finance.get(f"{ADMIN}/payroll/{row.pk}/proof").json()["expires_in"] == 120
        assert AuditLog.objects.filter(action="annotation.payroll.view_proof").exists()

        cancel = f"{ADMIN}/payroll/{row.pk}/cancel-paid"
        assert finance.post(cancel, {"reason": "Mauvais compte"}, format="json").json()["status"] == "to_pay"
        assert finance.post(cancel, {"reason": "Encore"}, format="json").json()["code"] == "statement_not_paid"
        assert PayrollPayment.objects.filter(statement=row).count() == 1  # l'historique reste

    def test_reference_is_unique(
        self, finance: APIClient, proof: Callable[..., str], make_annotator: MakeAnnotator
    ) -> None:
        first, second = statement(make_annotator), statement(make_annotator)
        body = {"reference": "REF-0001", "paid_on": "2026-12-22"}
        assert (
            finance.post(f"{ADMIN}/payroll/{first.pk}/mark-paid", {**body, "upload_id": proof()}, format="json")
        ).status_code == 200
        response = finance.post(f"{ADMIN}/payroll/{second.pk}/mark-paid", {**body, "upload_id": proof()}, format="json")
        assert response.json()["code"] == "payment_reference_used"

    def test_fake_image_refused(
        self, finance: APIClient, proof: Callable[..., str], make_annotator: MakeAnnotator
    ) -> None:
        row = statement(make_annotator)
        body = {"reference": "REF-0002", "paid_on": "2026-12-22", "upload_id": proof(b"%PDF-1.4 not an image")}
        assert finance.post(f"{ADMIN}/payroll/{row.pk}/mark-paid", body, format="json").status_code == 400
        assert PayrollStatement.objects.get(pk=row.pk).status == StatementStatus.TO_PAY

    def test_resend_report_lists_unpaid_weeks(
        self, settings: Any, monkeypatch: pytest.MonkeyPatch, finance: APIClient, make_annotator: MakeAnnotator
    ) -> None:
        settings.TELEGRAM_BOT_TOKEN, settings.TELEGRAM_CHAT_IDS = "123:secret", ["-1"]
        settings.TELEGRAM_FINANCE_CHAT_IDS = ["-100"]
        messages: list[str] = []
        monkeypatch.setattr("apps.alerts.telegram.send", lambda text, *, chat_ids=None: messages.append(text))
        statement(make_annotator)
        response = finance.post(f"{ADMIN}/payroll/report", {"week": "2026-12-28"}, format="json")
        assert response.json() == {"sent": True}
        assert "NON MARQUÉES PAYÉES" in "\n".join(messages)
        assert AuditLog.objects.filter(action="annotation.payroll.resend_report").exists()


class TestAlerts:
    def test_score_drop_alert(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        day = date(2026, 12, 28)
        ReliabilitySnapshot.objects.create(
            annotator=annotator, day=day - timedelta(days=7), reliability=0.9, tier="good"
        )
        ReliabilitySnapshot.objects.create(annotator=annotator, day=day, reliability=0.7, tier="watch")
        assert vigilance.alert_score_drops(day) == 1
        assert AdminAlert.objects.filter(text__contains="Score en chute").exists()

    def test_country_agreement_alert(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        now = datetime.now(ZoneInfo("UTC"))
        ScanReview.objects.bulk_create(
            ScanReview(
                user=user,
                source=ScanReview.Source.ANNOTATION,
                verdict="confirm",
                country="CM",
                is_control=True,
                is_correct=i < 14,
                judged_at=now,
            )
            for i in range(20)
        )
        assert vigilance.alert_country_agreement(now.date()) == ["CM"]
