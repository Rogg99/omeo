"""Sorties publiques de meals (repas), réutilisées par l'accueil et le journal du jour."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from apps.core.presenters import image_out
from apps.meals.models import Analysis, AnalysisKind, AnalysisStatus, Meal, UploadStatus
from apps.nutrition import calculations
from apps.nutrition.presenters import nutrients_out


def verification_out(analysis: Analysis | None, meal: Meal | None = None) -> dict[str, Any] | None:
    """Vérification par les annotateurs (F13) : None tant que l'analyse n'est pas proposée."""
    from apps.meals.verification import verification_of  # noqa: PLC0415  (verification importe services)

    found = verification_of(analysis, meal)
    if found is None:
        return None
    return {
        "status": found.status,
        "dish": {"key": found.dish_key, "label": found.dish_label} if found.dish_key else None,
        "apply_available": found.apply_available,
    }


def meal_out(meal: Meal) -> dict[str, Any]:
    items = [
        {
            "food_id": item.food_id,
            "label": item.label,
            "grams": float(item.grams),
            "nutrients": nutrients_out({key: float(getattr(item, key)) for key in calculations.NUTRIENT_KEYS}),
        }
        for item in meal.items.all()
    ]
    return {
        "id": meal.id,
        "date": meal.date,
        "eaten_at": meal.eaten_at,
        "meal_type": meal.meal_type,
        "source": meal.source,
        "title": meal.title,
        "photo": image_out(meal.photo),
        "nutrients": nutrients_out({key: float(getattr(meal, key)) for key in calculations.NUTRIENT_KEYS}),
        "items": items,
        "analysis_id": meal.analysis_id,
        "feedback_given": bool(getattr(meal, "feedback_given", False)),
        "verification": verification_out(meal.analysis, meal) if meal.analysis_id else None,
        "created_at": meal.created_at,
    }


@dataclass(frozen=True, slots=True)
class AnnotationSource:
    """Ce dont la file d'annotation a besoin d'une analyse photo réussie (sans rien sur l'usager)."""

    analysis_id: Any
    user_id: Any
    country: str
    dish_label: str
    confidence: float
    low_confidence: bool
    alternatives: list[dict[str, Any]]
    photo_key: str
    items: list[dict[str, Any]]  # [{food_id, label, grams}] reconnus par le scan


def annotation_source(analysis_id: Any) -> AnnotationSource | None:
    """Analyse photo réussie avec sa photo vérifiée, sinon None."""
    analysis = (
        Analysis.objects.select_related("upload", "user__profile")
        .filter(pk=analysis_id, kind=AnalysisKind.PHOTO, status=AnalysisStatus.SUCCEEDED)
        .first()
    )
    if analysis is None or analysis.upload is None or analysis.upload.status != UploadStatus.READY:
        return None
    return AnnotationSource(
        analysis_id=analysis.pk,
        user_id=analysis.user_id,
        country=(analysis.user.profile.country or "").upper(),
        dish_label=analysis.dish_label,
        confidence=float(analysis.confidence or 0.0),
        low_confidence=analysis.low_confidence,
        alternatives=list(analysis.alternatives or []),
        photo_key=analysis.upload.storage_key,
        items=[
            {"food_id": i.get("food_id"), "label": i.get("label"), "grams": i.get("grams")}
            for i in (analysis.items or [])
            if i.get("food_id")
        ],
    )
