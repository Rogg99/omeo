"""App d'annotation, lot 6 : avertissements (F14), anomalies, instantanés de fiabilité, expiration."""

from __future__ import annotations

from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.alerts.models import AdminAlert
from apps.annotation import quality, vigilance
from apps.annotation.models import (
    AnnotationItem,
    Annotator,
    AnnotatorStatus,
    AnnotatorWarning,
    ItemStatus,
    ReliabilitySnapshot,
    Tier,
    WarningKind,
)
from apps.foodscan.models import ScanReview
from apps.meals.models import Analysis

pytestmark = pytest.mark.django_db
WARNINGS = "/api/v1/annotation/me/warnings"

MakeAnnotator = Callable[..., tuple[User, APIClient]]


def reviews(user: User, n: int, *, duration_ms: int = 5000, verdict: str = "confirm", key: str = "") -> None:
    ScanReview.objects.bulk_create(
        ScanReview(
            user=user,
            source=ScanReview.Source.ANNOTATION,
            verdict=verdict,
            correct_key=key,
            duration_ms=duration_ms,
        )
        for _ in range(n)
    )


def judged(user: User, *, correct: bool) -> None:
    ScanReview.objects.create(
        user=user, source=ScanReview.Source.ANNOTATION, verdict="confirm", is_correct=correct, judged_at=timezone.now()
    )


class TestTierWarnings:
    def test_drop_to_watch_warns_with_score(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_CALIBRATION_MIN = 4
        user, client = make_annotator()
        for correct in (True, True, True, False):
            judged(user, correct=correct)
        quality.score_annotator(annotator_id=Annotator.objects.get(user=user).pk)
        body = client.get(WARNINGS).json()
        assert body["unread_count"] == 1
        assert body["warnings"][0]["kind"] == "tier_watch"
        assert body["warnings"][0]["params"] == {"score_percent": 75}
        assert client.post(f"{WARNINGS}/read").status_code == 204
        assert client.get(WARNINGS).json()["unread_count"] == 0

    def test_suspension_bypasses_daily_limit_and_alerts(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_CALIBRATION_MIN = 3
        user, client = make_annotator()
        annotator = Annotator.objects.get(user=user)
        vigilance.issue(annotator, WarningKind.TOO_FAST, count=5)
        for correct in (True, False, False):
            judged(user, correct=correct)
        quality.score_annotator(annotator_id=annotator.pk)
        kinds = set(AnnotatorWarning.objects.filter(annotator=annotator).values_list("kind", flat=True))
        assert kinds == {"too_fast", "suspended"}
        assert AdminAlert.objects.filter(category="moderation").exists()
        assert client.get("/api/v1/annotation/me").json()["suspended_reason"] == "reliability"

    def test_one_warning_a_day(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        annotator = Annotator.objects.get(user=user)
        assert vigilance.issue(annotator, WarningKind.TOO_FAST, count=5) is not None
        assert vigilance.issue(annotator, WarningKind.SAME_ANSWERS, count=30) is None


class TestAnomalies:
    def test_too_fast(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        reviews(user, 5, duration_ms=800)
        assert vigilance.detect_anomalies() == 1
        assert AnnotatorWarning.objects.get().kind == "too_fast"

    def test_skips_are_not_too_fast(self, make_annotator: MakeAnnotator) -> None:
        user, _ = make_annotator()
        reviews(user, 6, duration_ms=800, verdict="skip")
        assert vigilance.detect_anomalies() == 0

    def test_same_answers(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_SAME_ANSWERS_STREAK = 10
        user, _ = make_annotator()
        reviews(user, 10, verdict="wrong_dish", key="eru")
        assert vigilance.detect_anomalies() == 1
        assert AnnotatorWarning.objects.get().kind == "same_answers"

    def test_varied_answers_are_fine(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_SAME_ANSWERS_STREAK = 10
        user, _ = make_annotator()
        reviews(user, 9)
        reviews(user, 1, verdict="unusable")
        assert vigilance.detect_anomalies() == 0

    def test_burst_suspends(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_BURST_MAX = 20
        user, client = make_annotator()
        reviews(user, 20)
        assert vigilance.detect_anomalies() == 1
        annotator = Annotator.objects.get(user=user)
        assert (annotator.status, annotator.tier, annotator.suspended_reason) == (
            AnnotatorStatus.SUSPENDED,
            Tier.SUSPENDED,
            "anomaly",
        )
        assert AdminAlert.objects.filter(category="moderation", severity="high").exists()
        assert client.get("/api/v1/annotation/queue").status_code == 403


def test_snapshot_and_history(make_annotator: MakeAnnotator) -> None:
    user, client = make_annotator()
    annotator = Annotator.objects.get(user=user)
    Annotator.objects.filter(pk=annotator.pk).update(reliability=0.9)
    today = timezone.localdate()
    assert vigilance.snapshot_reliability(today) == 1
    assert vigilance.snapshot_reliability(today) == 1  # idempotent
    assert ReliabilitySnapshot.objects.count() == 1
    stats = client.get("/api/v1/annotation/me/stats").json()
    assert stats["reliability_history"] == [{"day": today.isoformat(), "score_percent": 90, "tier": "good"}]


def test_expire_items(
    knowledge: None,
    make_scanner: Callable[..., User],
    make_analysis: Callable[..., Analysis],
    bucket: dict[str, bytes],
) -> None:
    analysis = make_analysis(make_scanner())
    item = AnnotationItem.objects.get(analysis_id=analysis.pk)
    photo = item.photo_key
    AnnotationItem.objects.filter(pk=item.pk).update(created_at=timezone.now() - timedelta(days=15))
    assert vigilance.expire_items() == 1
    item.refresh_from_db()
    assert (item.status, item.photo_key) == (ItemStatus.EXPIRED, "")
    assert photo not in bucket
    assert Analysis.objects.get(pk=analysis.pk).review_status == ""
    assert vigilance.expire_items() == 0
