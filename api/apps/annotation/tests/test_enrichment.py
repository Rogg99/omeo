"""App d'annotation, lot 4 : ingrédients et portion (F6), photos de terrain (F7), motivation (F11)."""

from __future__ import annotations

from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts.models import Consent, ConsentKind, User
from apps.annotation.models import AnnotationItem, Annotator, FieldPhoto, ItemReason, ItemStatus, Tier
from apps.core import storage
from apps.core.models import ContentStatus
from apps.foodscan import services as foodscan
from apps.foodscan.models import ConfusionRule, ScanReview
from apps.foodscan.schemas import ScanOutput
from apps.meals import services as meals
from apps.meals.models import Analysis, Upload, UploadKind, UploadStatus
from apps.nutrition import services as nutrition
from apps.nutrition.models import Food

from .conftest import jpeg_with_exif

pytestmark = pytest.mark.django_db
MakeAnnotator = Callable[..., tuple[User, APIClient]]


def review_url(analysis_id: Any) -> str:
    return f"/api/v1/annotation/analyses/{analysis_id}/review"


def food(name: str, *, published: bool = True) -> Food:
    status = ContentStatus.PUBLISHED if published else ContentStatus.DRAFT
    return nutrition.save_food(food=Food(name={"fr": name}, kcal=100, protein_g=1, status=status))


@pytest.fixture
def item(knowledge: None, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]) -> AnnotationItem:
    make_analysis(make_scanner())
    return AnnotationItem.objects.get()


class TestIngredients:
    def test_card_items_and_frequent_foods(
        self,
        item: AnnotationItem,
        make_scanner: Callable[..., User],
        make_analysis: Callable[..., Analysis],
        make_annotator: MakeAnnotator,
    ) -> None:
        leaves, peanut, draft = food("Feuilles de ndolé"), food("Arachide"), food("Brouillon", published=False)
        item.items = [{"food_id": str(leaves.pk), "label": "Feuilles de ndolé", "grams": 180.4}]
        item.save(update_fields=["items"])
        make_analysis(make_scanner())
        other = AnnotationItem.objects.exclude(pk=item.pk).get()
        other.items = [
            {"food_id": str(peanut.pk), "label": "Arachide", "grams": 40},
            {"food_id": str(draft.pk), "label": "Brouillon", "grams": 5},
        ]
        other.save(update_fields=["items"])

        _, client = make_annotator()
        cards = {c["analysis_id"]: c for c in client.get("/api/v1/annotation/queue").json()["items"]}
        assert cards[str(item.analysis_id)]["items"] == [
            {"food_id": str(leaves.pk), "label": "Feuilles de ndolé", "grams": 180}
        ]
        foods = client.get(f"/api/v1/annotation/analyses/{item.analysis_id}/foods").json()["items"]
        assert [(f["label"], f["grams"]) for f in foods] == [("Feuilles de ndolé", 180), ("Arachide", 40)]

        _, foreign = make_annotator("SN")
        assert foreign.get(f"/api/v1/annotation/analyses/{item.analysis_id}/foods").status_code == 404

    def test_review_keeps_items_and_portion(self, item: AnnotationItem, make_annotator: MakeAnnotator) -> None:
        leaves, draft = food("Feuilles de ndolé"), food("Brouillon", published=False)
        _, client = make_annotator()
        url = review_url(item.analysis_id)
        bad = client.put(url, {"verdict": "confirm", "items": [{"food_id": str(draft.pk), "grams": 10}]}, format="json")
        assert bad.json()["errors"]["items"][0]["code"] == "invalid"
        twice = [{"food_id": str(leaves.pk), "grams": 10}] * 2
        assert client.put(url, {"verdict": "confirm", "items": twice}, format="json").status_code == 400

        ok = client.put(
            url,
            {"verdict": "confirm", "items": [{"food_id": str(leaves.pk), "grams": 220}], "portion": "large"},
            format="json",
        )
        assert ok.status_code == 200
        review = ScanReview.objects.get(source=ScanReview.Source.ANNOTATION)
        assert (review.items, review.portion) == ([{"food_id": str(leaves.pk), "grams": 220}], "large")

        # Sans plat nommé, ingrédients et portion n'ont pas d'objet
        client.put(url, {"verdict": "skip", "portion": "small"}, format="json")
        review.refresh_from_db()
        assert (review.items, review.portion) == ([], "")


class TestFieldPhotos:
    @pytest.fixture
    def scan(self, monkeypatch: pytest.MonkeyPatch) -> None:
        output = ScanOutput.model_validate(
            {"contains_food": True, "dish_label": "Ndolé", "confidence": 0.9, "alternatives": [], "items": []}
        )
        result = foodscan.ScanResult(
            succeeded=True, failure_reason=None, output=output, low_confidence=False, model="t", prompt_version="t"
        )
        monkeypatch.setattr(meals.foodscan, "scan_photo", lambda **kw: result)  # type: ignore[attr-defined]

    def upload(self, user: User, bucket: dict[str, bytes]) -> Upload:
        key = storage.build_key(prefix="meal_photo", owner_id=user.pk, extension="jpg")
        bucket[key] = jpeg_with_exif()
        return Upload.objects.create(
            user=user,
            kind=UploadKind.MEAL_PHOTO,
            storage_key=key,
            content_type="image/jpeg",
            size=len(bucket[key]),
            status=UploadStatus.READY,
            expires_at=timezone.now() + timedelta(days=1),
        )

    def test_consent_and_known_dish_required(
        self, knowledge: None, bucket: dict[str, bytes], make_annotator: MakeAnnotator
    ) -> None:
        member, client = make_annotator()
        upload = self.upload(member, bucket)
        body = {"upload_id": str(upload.pk), "dish_key": "eru"}
        refused = client.post("/api/v1/annotation/field-photos", body, format="json")
        assert (refused.status_code, refused.json()["code"]) == (409, "photo_consent_required")

        Consent.objects.create(user=member, kind=ConsentKind.PHOTO_TRAINING, granted=True)
        unknown = client.post("/api/v1/annotation/field-photos", {**body, "dish_key": "foufou"}, format="json")
        assert unknown.json()["errors"]["dish_key"][0]["code"] == "invalid"
        assert not Analysis.objects.exists()

    def test_scanned_out_of_quota_then_queued_with_author_label(
        self,
        settings: Any,
        knowledge: None,
        scan: None,
        bucket: dict[str, bytes],
        make_annotator: MakeAnnotator,
    ) -> None:
        member, client = make_annotator()
        Consent.objects.create(user=member, kind=ConsentKind.PHOTO_TRAINING, granted=True)
        body = {"upload_id": str(self.upload(member, bucket).pk), "dish_key": "eru", "portion": "normal"}
        created = client.post("/api/v1/annotation/field-photos", body, format="json")
        assert created.status_code == 201
        assert created.json()["dish_label"] == "Eru"

        analysis = Analysis.objects.get(pk=created.json()["analysis_id"])
        assert (analysis.status, analysis.counted_in_quota) == ("succeeded", False)
        item = AnnotationItem.objects.get(analysis_id=analysis.pk)
        assert (item.reason, item.status, item.reviews_count) == (ItemReason.FIELD, ItemStatus.OPEN, 1)
        label = ScanReview.objects.get(user=member, analysis_id=analysis.pk)
        assert (label.verdict, label.correct_key, label.portion) == ("wrong_dish", "eru", "normal")
        assert FieldPhoto.objects.get().enqueued_at is not None
        # Sa propre photo n'est jamais dans sa file ; les autres la voient
        assert client.get("/api/v1/annotation/queue").json()["items"] == []
        _, other = make_annotator()
        assert [c["analysis_id"] for c in other.get("/api/v1/annotation/queue").json()["items"]] == [str(analysis.pk)]

        settings.ANNOTATION_FIELD_PHOTOS_PER_DAY = 1
        body["upload_id"] = str(self.upload(member, bucket).pk)
        limited = client.post("/api/v1/annotation/field-photos", body, format="json")
        assert (limited.status_code, limited.json()["code"]) == (409, "field_photo_limit")


class TestStats:
    def review(self, user: User, *, days_ago: int = 0, correct: bool | None = None, **values: Any) -> ScanReview:
        at = timezone.now() - timedelta(days=days_ago)
        review = ScanReview.objects.create(
            user=user,
            country="CM",
            source=ScanReview.Source.ANNOTATION,
            predicted_key=values.pop("predicted_key", "ndole"),
            predicted_label=values.pop("predicted_label", "Ndolé"),
            verdict=values.pop("verdict", "confirm"),
            is_correct=correct,
            judged_at=at if correct is not None else None,
            **values,
        )
        ScanReview.objects.filter(pk=review.pk).update(created_at=at)
        return review

    def test_goal_streak_badges_and_weak_dishes(self, settings: Any, make_annotator: MakeAnnotator) -> None:
        settings.ANNOTATION_MASTERY_MIN = 3
        member, client = make_annotator()
        for days_ago in (0, 0, 1, 2, 4):
            self.review(member, days_ago=days_ago)
        for _ in range(3):
            self.review(member, correct=True)
        self.review(member, correct=False, predicted_key="eru", predicted_label="Eru")

        stats = client.get("/api/v1/annotation/me/stats?tz=Africa/Douala").json()
        assert (stats["today_count"], stats["daily_goal"], stats["streak_days"]) == (6, 30, 3)
        assert stats["badges"] == [{"key": "ndole", "label": "Ndolé", "reviews": 3}]
        assert stats["weak_dishes"] == [{"key": "eru", "label": "Eru", "mistakes": 1}]
        assert client.get("/api/v1/annotation/me/stats?tz=Mars/Base").status_code == 400

    def test_rules_from_my_corrections_and_leaderboard(self, make_annotator: MakeAnnotator) -> None:
        member, client = make_annotator()
        member.profile.first_name, member.profile.last_name = "Awa", "Ngono"
        member.profile.save(update_fields=["first_name", "last_name"])
        rival, _ = make_annotator()
        rival.profile.first_name, rival.profile.last_name = "Paul", "Essomba"
        rival.profile.save(update_fields=["first_name", "last_name"])
        Annotator.objects.filter(user=rival).update(tier=Tier.CALIBRATING, reliability=None)
        Annotator.objects.filter(user=member).update(reliability=0.9)

        self.review(member, verdict="wrong_dish", correct_key="eru", correct_label="Eru")
        ConfusionRule.objects.create(
            country="CM", predicted_key="ndole", predicted_label="Ndolé", correct_key="eru", correct_label="Eru"
        )
        for _ in range(10):
            self.review(member, correct=True)
        for _ in range(12):
            self.review(rival, correct=True)

        stats = client.get("/api/v1/annotation/me/stats").json()
        assert stats["rules_this_week"] == 1
        board = stats["leaderboard"]
        assert (board["rank"], board["total"], board["points"]) == (1, 2, 9)
        assert board["top"] == [
            {"rank": 1, "name": "Awa N.", "points": 9, "me": True},
            {"rank": 2, "name": "Paul E.", "points": 6, "me": False},
        ]
