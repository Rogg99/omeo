"""App d'annotation, lot 3 : consensus pondéré, fiabilité (F10), photos de contrôle, arbitrage (F8)."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import User
from apps.annotation import quality
from apps.annotation.models import (
    AnnotationItem,
    Annotator,
    AnnotatorStatus,
    ControlOrigin,
    ControlSample,
    ItemStatus,
    Tier,
)
from apps.core.models import AuditLog
from apps.foodscan.models import ConfusionRule, ScanReview
from apps.meals.models import Analysis

pytestmark = pytest.mark.django_db
QUEUE = "/api/v1/annotation/queue"
ARBITRATION = "/api/v1/annotation/arbitration"
ERU = {"verdict": "wrong_dish", "corrected_dish_key": "eru"}

MakeAnnotator = Callable[..., tuple[User, APIClient]]


def review_url(analysis_id: Any) -> str:
    return f"/api/v1/annotation/analyses/{analysis_id}/review"


def decision_url(analysis_id: Any) -> str:
    return f"/api/v1/annotation/arbitration/{analysis_id}/decision"


@pytest.fixture
def new_item(
    knowledge: None, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
) -> Callable[[], AnnotationItem]:
    def _make() -> AnnotationItem:
        analysis = make_analysis(make_scanner())
        return AnnotationItem.objects.get(analysis_id=analysis.pk)

    return _make


def vote(make_annotator: MakeAnnotator, item: AnnotationItem, body: dict[str, Any], **kwargs: Any) -> Any:
    _, client = make_annotator(**kwargs)
    response = client.put(review_url(item.analysis_id), body, format="json")
    assert response.status_code == 200, response.content
    return response.json()


def verified_control(new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator) -> AnnotationItem:
    """Analyse tranchée à l'unanimité (eru), devenue photo de contrôle."""
    item = new_item()
    for _ in range(3):
        vote(make_annotator, item, ERU)
    item.refresh_from_db()
    assert item.status == ItemStatus.VERIFIED
    return item


class TestWeightedConsensus:
    def test_calibrating_reviews_count_half(
        self, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator
    ) -> None:
        item = new_item()
        for _ in range(5):
            vote(make_annotator, item, {"verdict": "confirm"}, tier=Tier.CALIBRATING)
        item.refresh_from_db()
        assert (item.status, item.reviews_count) == (ItemStatus.OPEN, 5)
        vote(make_annotator, item, {"verdict": "confirm"}, tier=Tier.CALIBRATING)
        item.refresh_from_db()
        assert (item.status, item.verdict_key) == (ItemStatus.VERIFIED, "ndole")

    def test_retrain_reviews_are_ignored(
        self, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator
    ) -> None:
        item = new_item()
        for _ in range(3):
            vote(make_annotator, item, ERU, tier=Tier.RETRAIN)
        vote(make_annotator, item, {"verdict": "confirm"})
        vote(make_annotator, item, {"verdict": "confirm"})
        item.refresh_from_db()
        assert (item.status, item.reviews_count) == (ItemStatus.OPEN, 5)

    def test_verdict_judges_reviews_and_unanimity_makes_a_control(
        self, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator
    ) -> None:
        item = new_item()
        wrong_user, wrong = make_annotator()
        wrong.put(review_url(item.analysis_id), {"verdict": "unusable", "unusable_reason": "blurry"}, format="json")
        _, unsure = make_annotator()
        unsure.put(review_url(item.analysis_id), {"verdict": "skip"}, format="json")
        for _ in range(3):
            vote(make_annotator, item, {"verdict": "confirm"})

        judged = dict(
            ScanReview.objects.filter(analysis_id=item.analysis_id).values_list("verdict", "is_correct").distinct()
        )
        assert judged == {"unusable": False, "skip": None, "confirm": True}
        annotator = Annotator.objects.get(user=wrong_user)
        assert (annotator.reliability, annotator.judged_count, annotator.tier) == (0.0, 1, Tier.CALIBRATING)
        # Pas unanime : pas de contrôle
        assert not ControlSample.objects.exists()

        other = verified_control(new_item, make_annotator)
        control = ControlSample.objects.get(item=other)
        assert (control.expected_key, control.expected_label, control.origin) == ("eru", "Eru", ControlOrigin.CONSENSUS)


class TestScore:
    def judged(self, user: User, *, correct: bool, control: bool = False) -> None:
        ScanReview.objects.create(
            user=user,
            country="CM",
            source=ScanReview.Source.ANNOTATION,
            verdict="confirm",
            is_control=control,
            is_correct=correct,
            judged_at=timezone.now(),
        )

    def test_controls_count_double_and_tiers_follow(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_CALIBRATION_MIN = 3
        user, _ = make_annotator(tier=Tier.CALIBRATING)
        annotator = Annotator.objects.get(user=user)
        self.judged(user, correct=True, control=True)
        self.judged(user, correct=False)
        scored = quality.score_annotator(annotator_id=annotator.pk)
        assert scored is not None
        assert (scored.tier, round(scored.reliability or 0, 2)) == (Tier.CALIBRATING, 0.67)

        for _ in range(8):
            self.judged(user, correct=True)
        scored = quality.score_annotator(annotator_id=annotator.pk)
        assert scored is not None
        assert (scored.tier, scored.judged_count) == (Tier.GOOD, 10)  # 10/11 ≈ 91 %
        assert AuditLog.objects.filter(action="annotation.tier").count() == 1

    def test_low_score_suspends_but_me_still_answers(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_CALIBRATION_MIN = 3
        user, client = make_annotator()
        for correct in (True, False, False):
            self.judged(user, correct=correct)
        quality.score_annotator(annotator_id=Annotator.objects.get(user=user).pk)

        annotator = Annotator.objects.get(user=user)
        assert (annotator.tier, annotator.status) == (Tier.SUSPENDED, AnnotatorStatus.SUSPENDED)
        me = client.get("/api/v1/annotation/me").json()
        assert me["status"] == "suspended"
        assert me["reliability"] == {
            "tier": "suspended",
            "score_percent": 33,
            "judged_count": 3,
            "calibration_min": 3,
            "retrain": None,
        }
        assert client.get(QUEUE).status_code == 403


class TestControls:
    def test_controls_mixed_in_queue_and_judged_apart(
        self,
        settings: Any,
        new_item: Callable[[], AnnotationItem],
        make_annotator: MakeAnnotator,
    ) -> None:
        settings.ANNOTATION_CONTROL_RATIO = 1.0
        settings.ANNOTATION_CONTROL_FEEDBACK_RATE = 1.0
        control = verified_control(new_item, make_annotator)
        open_item = new_item()
        user, client = make_annotator()

        cards = client.get(QUEUE).json()["items"]
        assert {c["analysis_id"] for c in cards} == {str(control.analysis_id), str(open_item.analysis_id)}
        assert set(cards[0]) == set(cards[1])  # rien ne distingue une carte de contrôle

        wrong = client.put(review_url(control.analysis_id), {"verdict": "confirm"}, format="json").json()
        assert wrong["control"] == {"correct": False, "expected": {"key": "eru", "label": "Eru"}}
        right = client.put(review_url(control.analysis_id), ERU, format="json").json()
        assert right["control"]["correct"] is True

        control.refresh_from_db()
        assert (control.status, control.reviews_count) == (ItemStatus.VERIFIED, 3)
        review = ScanReview.objects.get(user=user, analysis_id=control.analysis_id)
        assert (review.is_control, review.is_correct) == (True, True)
        rule = ConfusionRule.objects.get(country="CM", predicted_key="ndole", correct_key="eru")
        assert rule.support == 3  # l'avis de contrôle ne renforce pas la règle
        assert {c["analysis_id"] for c in client.get(QUEUE).json()["items"]} == {str(open_item.analysis_id)}

    def test_no_feedback_when_drawn_out(
        self, settings: Any, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator
    ) -> None:
        settings.ANNOTATION_CONTROL_FEEDBACK_RATE = 0.0
        control = verified_control(new_item, make_annotator)
        assert vote(make_annotator, control, ERU)["control"] is None

    def test_retrain_serves_guided_controls_until_passed(
        self, settings: Any, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator
    ) -> None:
        settings.ANNOTATION_RETRAIN_CARDS = 2
        settings.ANNOTATION_CONTROL_FEEDBACK_RATE = 0.0
        controls = [verified_control(new_item, make_annotator) for _ in range(3)]
        new_item()  # analyse ouverte : jamais servie en remise à niveau
        user, client = make_annotator(tier=Tier.RETRAIN)
        Annotator.objects.filter(user=user).update(tier_changed_at=timezone.now())

        cards = client.get(QUEUE).json()["items"]
        assert {c["analysis_id"] for c in cards} == {str(c.analysis_id) for c in controls}
        me = client.get("/api/v1/annotation/me").json()["reliability"]
        assert me["retrain"] == {"passed": 0, "required": 2}

        first = client.put(review_url(controls[0].analysis_id), ERU, format="json").json()
        assert first["control"]["correct"] is True  # toujours un retour en remise à niveau
        client.put(review_url(controls[1].analysis_id), {"verdict": "confirm"}, format="json")
        assert Annotator.objects.get(user=user).tier == Tier.RETRAIN
        client.put(review_url(controls[2].analysis_id), ERU, format="json")

        annotator = Annotator.objects.get(user=user)
        assert (annotator.tier, annotator.reliability, annotator.judged_count) == (Tier.CALIBRATING, None, 0)
        assert annotator.window_start is not None


class TestArbitration:
    @pytest.fixture
    def disputed(self, new_item: Callable[[], AnnotationItem], make_annotator: MakeAnnotator) -> AnnotationItem:
        item = new_item()
        for body in (
            {"verdict": "confirm"},
            {"verdict": "confirm"},
            ERU,
            ERU,
            {"verdict": "wrong_dish", "corrected_dish_key": "soya"},
            {"verdict": "unusable", "unusable_reason": "ambiguous"},
        ):
            vote(make_annotator, item, body, tier=Tier.WATCH if body == ERU else Tier.GOOD)
        item.refresh_from_db()
        assert item.status == ItemStatus.DISPUTED
        return item

    def test_only_validators(self, disputed: AnnotationItem, make_annotator: MakeAnnotator) -> None:
        _, client = make_annotator()
        response = client.get(ARBITRATION)
        assert response.status_code == 403
        assert response.json()["code"] == "not_validator"
        assert (
            client.post(decision_url(disputed.analysis_id), {"decision": "unusable"}, format="json").status_code == 403
        )

    def test_votes_side_by_side_with_reliability(self, disputed: AnnotationItem, make_annotator: MakeAnnotator) -> None:
        _, validator = make_annotator(validator=True)
        _, other_country = make_annotator("SN", validator=True)
        assert other_country.get(ARBITRATION).json()["items"] == []

        [row] = validator.get(ARBITRATION).json()["items"]
        assert row["analysis_id"] == str(disputed.analysis_id)
        assert row["reviews_count"] == 6
        votes = {(v["dish"] or {}).get("key", "unusable"): v for v in row["votes"]}
        assert {k: v["count"] for k, v in votes.items()} == {"ndole": 2, "eru": 2, "soya": 1, "unusable": 1}
        assert votes["eru"]["voters"] == [{"tier": "watch", "reliability_percent": None}] * 2
        assert votes["unusable"]["dish"] is None
        assert "user_id" not in str(row)

    def test_decision_creates_rule_judges_and_controls(
        self, disputed: AnnotationItem, make_annotator: MakeAnnotator
    ) -> None:
        validator_user, validator = make_annotator(validator=True)
        url = decision_url(disputed.analysis_id)
        assert validator.post(url, {"decision": "dish"}, format="json").status_code == 400
        bad = validator.post(url, {"decision": "dish", "dish_key": "foufou"}, format="json")
        assert bad.json()["errors"]["dish_key"][0]["code"] == "invalid"

        done = validator.post(url, {"decision": "dish", "dish_key": "eru"}, format="json")
        assert done.json() == {"analysis_id": str(disputed.analysis_id), "status": "verified", "verdict_key": "eru"}
        disputed.refresh_from_db()
        assert (disputed.status, disputed.decided_by) == (ItemStatus.VERIFIED, validator_user)

        rule = ConfusionRule.objects.get(country="CM", predicted_key="ndole", correct_key="eru")
        assert (rule.status, rule.origin) == (ConfusionRule.Status.ACTIVE, ConfusionRule.Origin.MODERATOR)
        soya = ScanReview.objects.get(analysis_id=disputed.analysis_id, correct_key="soya")
        assert soya.status == ScanReview.Status.REJECTED
        correct = ScanReview.objects.filter(analysis_id=disputed.analysis_id, is_correct=True)
        assert sorted(correct.values_list("correct_key", flat=True)) == ["eru", "eru"]
        assert ControlSample.objects.get(item=disputed).origin == ControlOrigin.VALIDATOR
        assert AuditLog.objects.filter(action="annotation.arbitrate").exists()

        assert validator.post(url, {"decision": "unusable"}, format="json").status_code == 404
        assert validator.get(ARBITRATION).json()["items"] == []
