"""Fixtures communes de l'app d'annotation : stockage en mémoire, fiches de plats, scans, annotateurs."""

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
from apps.annotation.models import Annotator, PayoutMethod, Tier
from apps.core import storage
from apps.core.models import ContentStatus
from apps.foodscan import services as foodscan
from apps.foodscan.models import DishKnowledge
from apps.foodscan.schemas import ScanOutput
from apps.meals import services as meals
from apps.meals.models import Analysis, AnalysisKind, AnalysisStatus, Upload, UploadKind, UploadStatus
from apps.nutrition import services as nutrition
from apps.nutrition.models import Food
from conftest import login_client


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
        # Un ingrédient au catalogue : sans aucun, l'analyse serait low_confidence quelle que soit la confiance.
        if not Food.objects.exists():
            nutrition.save_food(
                food=Food(name={"fr": "Feuilles de ndolé"}, kcal=50, protein_g=4, status=ContentStatus.PUBLISHED)
            )
        output = ScanOutput.model_validate(
            {
                "contains_food": True,
                "dishes": [
                    {
                        "label": label,
                        "confidence": confidence,
                        "alternatives": [{"label": "Eru", "confidence": 0.3}, {"label": label, "confidence": 0.1}],
                        "visible_components": ["Feuilles de ndolé"],
                    }
                ],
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
    # Fiable par défaut : un avis pèse 1 dans le consensus (le calibrage est testé à part).
    def _make(country: str = "CM", *, tier: str = Tier.GOOD, validator: bool = False) -> tuple[User, APIClient]:
        member = make_user()
        member.profile.country = country
        member.profile.save(update_fields=["country"])
        annotator = Annotator.objects.create(user=member, country=country, tier=tier, is_validator=validator)
        # Profil de paiement vérifié par défaut : la file l'exige (F15), testé à part.
        PayoutMethod.objects.create(annotator=annotator, operator="mtn_momo", verified_at=timezone.now())
        return member, login_client(member)

    return _make


@pytest.fixture
def moderator(make_staff: Callable[..., Any]) -> APIClient:
    member, _ = make_staff("moderation")
    return login_client(member)
