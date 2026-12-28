"""App d'annotation, lot 1 : invitation, entrée dans la file, file, plats proposés, avis et verdict."""

from __future__ import annotations

import io
from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from django.utils import timezone
from PIL import Image
from rest_framework.test import APIClient

from apps.accounts.models import Consent, ConsentKind, User
from apps.annotation import services
from apps.annotation.models import AnnotationItem, AnnotatorInvitation, ItemReason, ItemStatus
from apps.core.models import AuditLog
from apps.foodscan.models import ConfusionRule, ScanReview
from apps.meals.models import Analysis
from conftest import login_client

pytestmark = pytest.mark.django_db
QUEUE = "/api/v1/annotation/queue"


def review_url(analysis_id: Any) -> str:
    return f"/api/v1/annotation/analyses/{analysis_id}/review"


class TestInvitation:
    def test_create_accept_once(self, moderator: APIClient, make_user: Callable[..., User]) -> None:
        created = moderator.post("/api/v1/admin/annotation/invitations", {"country": "cm"}, format="json")
        assert created.status_code == 201
        code = created.json()["code"]
        assert created.json()["state"] == "pending"
        assert AuditLog.objects.filter(action="annotation.invite").exists()
        # Le code n'est stocké qu'en empreinte et n'est jamais relisté
        assert not AnnotatorInvitation.objects.filter(code_hash=code).exists()
        listed = moderator.get("/api/v1/admin/annotation/invitations").json()["results"]
        assert "code" not in listed[0]

        client = login_client(make_user())
        accepted = client.post("/api/v1/annotation/invitations/accept", {"code": code.lower()}, format="json")
        assert accepted.status_code == 201
        assert accepted.json()["country"] == "CM"
        assert client.get("/api/v1/annotation/me").json()["status"] == "active"
        assert client.post("/api/v1/annotation/invitations/accept", {"code": code}, format="json").status_code == 409

        other = login_client(make_user())
        reused = other.post("/api/v1/annotation/invitations/accept", {"code": code}, format="json")
        assert reused.status_code == 400

    def test_revoked_and_expired_give_same_error(self, moderator: APIClient, make_user: Callable[..., User]) -> None:
        first = moderator.post("/api/v1/admin/annotation/invitations", {"country": "CM"}, format="json").json()
        assert moderator.delete(f"/api/v1/admin/annotation/invitations/{first['id']}").status_code == 204
        second = moderator.post("/api/v1/admin/annotation/invitations", {"country": "CM"}, format="json").json()
        AnnotatorInvitation.objects.filter(pk=second["id"]).update(expires_at=timezone.now() - timedelta(minutes=1))

        client = login_client(make_user())
        for code in (first["code"], second["code"], "ZZZZZZZZZZ"):
            response = client.post("/api/v1/annotation/invitations/accept", {"code": code}, format="json")
            assert response.status_code == 400
            assert response.json()["errors"]["code"][0]["code"] == "invalid"

    def test_role_without_permission_refused(self, make_staff: Callable[..., Any]) -> None:
        member, _ = make_staff("support")
        response = login_client(member).post("/api/v1/admin/annotation/invitations", {"country": "CM"}, format="json")
        assert response.status_code == 403

    def test_non_annotator_refused(self, api: APIClient) -> None:
        assert api.get(QUEUE).json()["code"] == "not_annotator"
        assert api.get("/api/v1/annotation/me").status_code == 403


class TestEnqueue:
    def test_low_confidence_photo_enters_with_anonymized_copy(
        self, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis], bucket: dict[str, bytes]
    ) -> None:
        analysis = make_analysis(make_scanner())
        item = AnnotationItem.objects.get(analysis_id=analysis.pk)
        assert item.reason == ItemReason.LOW_CONFIDENCE
        assert item.media_ready
        assert item.alternatives == [
            {"key": "eru", "label": "Eru", "probability_percent": item.alternatives[0]["probability_percent"]}
        ]
        assert item.photo_key.startswith("annotation/shared/")  # rien sur l'auteur dans la clé
        with Image.open(io.BytesIO(bucket[item.photo_key])) as photo:
            assert max(photo.size) == 1280
            assert not photo.getexif()
        with Image.open(io.BytesIO(bucket[item.thumb_key])) as thumb:
            assert max(thumb.size) == 320

    def test_without_consent_nothing_enters(
        self, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
    ) -> None:
        make_analysis(make_scanner(consent=False))
        assert not AnnotationItem.objects.exists()

    def test_confident_scan_enters_only_when_refused(
        self, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
    ) -> None:
        scanner = make_scanner()
        analysis = make_analysis(scanner, confidence=0.9)
        assert not AnnotationItem.objects.exists()
        feedback = login_client(scanner).put(
            f"/api/v1/me/analyses/{analysis.pk}/feedback",
            {"rating": "down", "reason": "wrong_dish", "corrected_dish_label": "Eru"},
            format="json",
        )
        assert feedback.status_code == 200
        assert AnnotationItem.objects.get(analysis_id=analysis.pk).reason == ItemReason.REFUSED
        # Idempotent : rejouer l'entrée ne crée rien de plus
        services.enqueue_analysis(analysis_id=analysis.pk, reason=ItemReason.REFUSED)
        assert AnnotationItem.objects.count() == 1

    def test_consent_withdrawal_removes_items_and_media(
        self, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis], bucket: dict[str, bytes]
    ) -> None:
        scanner = make_scanner()
        make_analysis(scanner)
        item = AnnotationItem.objects.get()
        response = login_client(scanner).post(
            "/api/v1/me/consents", {"consents": [{"kind": "photo_training", "granted": False}]}, format="json"
        )
        assert response.status_code == 200
        item.refresh_from_db()
        assert item.status == ItemStatus.WITHDRAWN
        assert not item.photo_key
        assert not any(key.startswith("annotation/") for key in bucket)


class TestQueue:
    def test_country_own_photos_and_already_reviewed_excluded(
        self,
        make_scanner: Callable[..., User],
        make_analysis: Callable[..., Analysis],
        make_annotator: Callable[..., tuple[User, APIClient]],
    ) -> None:
        member, client = make_annotator()
        Consent.objects.create(user=member, kind=ConsentKind.PHOTO_TRAINING, granted=True)
        own = make_analysis(member)
        foreign = make_analysis(make_scanner(country="SN"))
        shown = make_analysis(make_scanner(), confidence=0.2)

        cards = client.get(QUEUE).json()["items"]
        ids = [card["analysis_id"] for card in cards]
        assert ids == [str(shown.pk)]
        assert str(own.pk) not in ids
        assert str(foreign.pk) not in ids
        card = cards[0]
        assert card["predicted"] == {"key": "ndole", "label": "Ndolé", "confidence_percent": 20}
        assert card["photo_url"].startswith("https://s3.test/annotation/")
        assert "owner" not in card
        assert "user_id" not in card

        assert client.put(review_url(shown.pk), {"verdict": "confirm"}, format="json").status_code == 200
        assert client.get(QUEUE).json()["items"] == []

    def test_lower_confidence_first(
        self,
        make_scanner: Callable[..., User],
        make_analysis: Callable[..., Analysis],
        make_annotator: Callable[..., tuple[User, APIClient]],
    ) -> None:
        refused = make_analysis(make_scanner(), confidence=0.9)
        services.enqueue_analysis(analysis_id=refused.pk, reason=ItemReason.REFUSED)
        unsure = make_analysis(make_scanner(), confidence=0.3)
        _, client = make_annotator()
        assert [c["analysis_id"] for c in client.get(QUEUE).json()["items"]] == [str(unsure.pk), str(refused.pk)]


class TestCandidates:
    def test_same_family_first_and_other_countries_excluded(
        self, knowledge: None, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        _, client = make_annotator()
        body = client.get("/api/v1/annotation/dishes/ndole/candidates").json()
        assert [c["key"] for c in body["items"]] == ["eru", "soya"]
        assert body["families"] == ["sauce", "grill"]


class TestReview:
    @pytest.fixture
    def item(
        self, knowledge: None, make_scanner: Callable[..., User], make_analysis: Callable[..., Analysis]
    ) -> AnnotationItem:
        make_analysis(make_scanner())
        return AnnotationItem.objects.get()

    def test_wrong_dish_needs_known_key(
        self, item: AnnotationItem, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        _, client = make_annotator()
        url = review_url(item.analysis_id)
        assert client.put(url, {"verdict": "wrong_dish"}, format="json").status_code == 400
        bad = client.put(url, {"verdict": "wrong_dish", "corrected_dish_key": "pizza"}, format="json")
        assert bad.json()["errors"]["corrected_dish_key"][0]["code"] == "invalid"
        same = client.put(url, {"verdict": "wrong_dish", "corrected_dish_key": "ndole"}, format="json")
        assert same.status_code == 400
        assert client.put(url, {"verdict": "unusable"}, format="json").status_code == 400

        ok = client.put(
            url, {"verdict": "wrong_dish", "corrected_dish_key": "soya", "duration_ms": 4200}, format="json"
        )
        assert ok.json() == {
            "analysis_id": str(item.analysis_id),
            "verdict": "wrong_dish",
            "corrected_dish_key": "soya",
            "control": None,
        }
        review = ScanReview.objects.get(source=ScanReview.Source.ANNOTATION)
        assert (review.correct_key, review.correct_label, review.duration_ms) == ("soya", "Soya", 4200)

    def test_new_review_replaces_previous(
        self, item: AnnotationItem, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        _, client = make_annotator()
        client.put(review_url(item.analysis_id), {"verdict": "skip"}, format="json")
        client.put(review_url(item.analysis_id), {"verdict": "unusable", "unusable_reason": "blurry"}, format="json")
        review = ScanReview.objects.get(source=ScanReview.Source.ANNOTATION)
        assert (review.verdict, review.unusable_reason, review.correct_key) == ("unusable", "blurry", "")

    def test_three_agreeing_corrections_verify_and_create_rule(
        self, item: AnnotationItem, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        for _ in range(3):
            _, client = make_annotator()
            response = client.put(
                review_url(item.analysis_id), {"verdict": "wrong_dish", "corrected_dish_key": "eru"}, format="json"
            )
            assert response.status_code == 200
        item.refresh_from_db()
        assert (item.status, item.verdict_key, item.reviews_count) == (ItemStatus.VERIFIED, "eru", 3)
        rule = ConfusionRule.objects.get(country="CM", predicted_key="ndole", correct_key="eru")
        assert rule.status == ConfusionRule.Status.ACTIVE
        # Tranchée : plus dans la file ; l'avis d'un nouvel annotateur n'y touche plus (photo de contrôle)
        _, late = make_annotator()
        assert late.get(QUEUE).json()["items"] == []
        assert late.put(review_url(item.analysis_id), {"verdict": "confirm"}, format="json").status_code == 200
        item.refresh_from_db()
        assert (item.status, item.reviews_count) == (ItemStatus.VERIFIED, 3)

    def test_skips_do_not_count_and_disagreement_goes_to_arbitration(
        self, item: AnnotationItem, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        for body in (
            {"verdict": "skip"},
            {"verdict": "confirm"},
            {"verdict": "confirm"},
            {"verdict": "wrong_dish", "corrected_dish_key": "eru"},
            {"verdict": "wrong_dish", "corrected_dish_key": "eru"},
            {"verdict": "wrong_dish", "corrected_dish_key": "soya"},
            {"verdict": "unusable", "unusable_reason": "ambiguous"},
        ):
            _, client = make_annotator()
            assert client.put(review_url(item.analysis_id), body, format="json").status_code == 200
        item.refresh_from_db()
        assert (item.status, item.reviews_count) == (ItemStatus.DISPUTED, 6)

    def test_other_country_annotator_gets_404(
        self, item: AnnotationItem, make_annotator: Callable[..., tuple[User, APIClient]]
    ) -> None:
        _, client = make_annotator("SN")
        assert client.put(review_url(item.analysis_id), {"verdict": "confirm"}, format="json").status_code == 404
