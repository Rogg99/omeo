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
from apps.annotation.models import AnnotationItem, Annotator, AnnotatorInvitation, ItemReason, ItemStatus
from apps.core import storage
from apps.core.models import AuditLog
from apps.foodscan import services as foodscan
from apps.foodscan.models import ConfusionRule, DishKnowledge, ScanReview
from apps.foodscan.schemas import ScanOutput
from apps.meals import services as meals
from apps.meals.models import Analysis, AnalysisKind, AnalysisStatus, Upload, UploadKind, UploadStatus
from conftest import login_client

pytestmark = pytest.mark.django_db
QUEUE = "/api/v1/annotation/queue"


def review_url(analysis_id: Any) -> str:
    return f"/api/v1/annotation/analyses/{analysis_id}/review"


def jpeg_with_exif() -> bytes:
    buffer = io.BytesIO()
    exif = Image.Exif()
    exif[0x010F] = "PhoneMaker"  # Make
    Image.new("RGB", (2000, 1500), "orange").save(buffer, format="JPEG", exif=exif)
    return buffer.getvalue()


@pytest.fixture
def bucket(monkeypatch: pytest.MonkeyPatch) -> dict[str, bytes]:
    files: dict[str, bytes] = {}
    monkeypatch.setattr(storage, "read_bytes", lambda **kw: files[kw["key"]])
    monkeypatch.setattr(storage, "put_bytes", lambda **kw: files.__setitem__(kw["key"], kw["data"]))
    monkeypatch.setattr(storage, "delete", lambda **kw: files.pop(kw["key"], None))
    monkeypatch.setattr(storage, "presign_download", lambda **kw: f"https://s3.test/{kw['key']}?sig=1")
    return files


@pytest.fixture
def knowledge(db: Any) -> None:
    for key, name, family in [("ndole", "Ndolé", "sauce"), ("eru", "Eru", "sauce"), ("soya", "Soya", "grill")]:
        DishKnowledge.objects.create(
            key=key, name=name, family=family, country="CM", region="central_africa", visual_description="…"
        )
    DishKnowledge.objects.create(
        key="foufou", name="Foufou", family="starch", country="FR", region="x", visual_description="…"
    )


@pytest.fixture
def make_scanner(make_user: Callable[..., User]) -> Callable[..., User]:
    def _make(*, consent: bool = True, country: str = "CM") -> User:
        scanner = make_user()
        scanner.profile.country = country
        scanner.profile.save(update_fields=["country"])
        if consent:
            Consent.objects.create(user=scanner, kind=ConsentKind.PHOTO_TRAINING, granted=True)
        return scanner

    return _make


@pytest.fixture
def make_analysis(bucket: dict[str, bytes]) -> Callable[..., Analysis]:
    def _make(owner: User, *, label: str = "Ndolé", confidence: float = 0.4) -> Analysis:
        key = storage.build_key(prefix="meal_photo", owner_id=owner.pk, extension="jpg")
        bucket[key] = jpeg_with_exif()
        upload = Upload.objects.create(
            user=owner,
            kind=UploadKind.MEAL_PHOTO,
            storage_key=key,
            content_type="image/jpeg",
            size=len(bucket[key]),
            status=UploadStatus.READY,
            expires_at=timezone.now() + timedelta(days=1),
        )
        analysis = Analysis.objects.create(
            user=owner, kind=AnalysisKind.PHOTO, upload=upload, status=AnalysisStatus.PROCESSING
        )
        output = ScanOutput.model_validate(
            {
                "contains_food": True,
                "dish_label": label,
                "confidence": confidence,
                "alternatives": [{"dish_label": "Eru", "confidence": 0.3}, {"dish_label": label, "confidence": 0.1}],
                "items": [],
            }
        )
        result = foodscan.ScanResult(
            succeeded=True,
            failure_reason=None,
            output=output,
            low_confidence=confidence < 0.6,
            model="test",
            prompt_version="test",
        )
        return meals.store_result(analysis_id=analysis.pk, result=result)

    return _make


@pytest.fixture
def make_annotator(make_user: Callable[..., User]) -> Callable[..., tuple[User, APIClient]]:
    def _make(country: str = "CM") -> tuple[User, APIClient]:
        member = make_user()
        member.profile.country = country
        member.profile.save(update_fields=["country"])
        Annotator.objects.create(user=member, country=country)
        return member, login_client(member)

    return _make


@pytest.fixture
def moderator(make_staff: Callable[..., Any]) -> APIClient:
    member, _ = make_staff("moderation")
    return login_client(member)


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
        # Tranchée : plus dans la file, plus d'avis possible
        _, late = make_annotator()
        assert late.get(QUEUE).json()["items"] == []
        assert late.put(review_url(item.analysis_id), {"verdict": "confirm"}, format="json").status_code == 404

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
