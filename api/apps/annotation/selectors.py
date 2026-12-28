"""Lectures de l'app d'annotation : file de l'annotateur, plats proposés pour une correction."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from django.db.models import Exists, OuterRef, Q, QuerySet

from apps.annotation.models import AnnotationItem, Annotator, AnnotatorStatus, ItemStatus
from apps.core import storage
from apps.foodscan.models import DishKnowledge, ScanReview
from apps.foodscan.regions import region_of

FAMILY_ORDER: tuple[str, ...] = tuple(DishKnowledge.Family.values)


def active_annotator(user: Any) -> Annotator | None:
    if not getattr(user, "is_authenticated", False):
        return None
    return Annotator.objects.filter(user=user, status=AnnotatorStatus.ACTIVE).first()


def visible_items(*, annotator: Annotator) -> QuerySet[AnnotationItem]:
    """Analyses ouvertes du pays de l'annotateur, photo prête, hors ses propres scans."""
    return AnnotationItem.objects.filter(country=annotator.country, status=ItemStatus.OPEN, media_ready=True).exclude(
        owner_id=annotator.user_id
    )


def queue(*, annotator: Annotator, dish: str | None, limit: int) -> list[AnnotationItem]:
    """
    Prochaines cartes (F9) : jamais une analyse déjà notée par l'annotateur. Les votes des autres ne sont
    pas exposés (pas d'effet de suivisme).
    """
    already = ScanReview.objects.filter(user_id=annotator.user_id, analysis_id=OuterRef("analysis_id"))
    queryset = visible_items(annotator=annotator).exclude(Exists(already))
    if dish:
        queryset = queryset.filter(predicted_key=dish)
    return list(queryset.order_by("-priority", "created_at")[:limit])


@dataclass(frozen=True, slots=True)
class DishCandidate:
    key: str
    name: str
    family: str
    scope: str


def dish_candidates(*, country: str) -> list[DishCandidate]:
    """Fiches actives du pays, puis de sa région (une fiche du pays remplace la fiche régionale du même plat)."""
    region = region_of(country)
    scope = Q(scope=DishKnowledge.Scope.COUNTRY, country=country)
    if region:
        scope |= Q(scope=DishKnowledge.Scope.REGION, region=region)
    rows = (
        DishKnowledge.objects.filter(scope, is_active=True)
        .order_by("scope", "name")  # "country" < "region"
        .values_list("key", "name", "family", "scope")
    )
    seen: set[str] = set()
    candidates: list[DishCandidate] = []
    for key, name, family, row_scope in rows:
        if key in seen:
            continue
        seen.add(key)
        candidates.append(DishCandidate(key=key, name=name, family=family, scope=row_scope))
    return candidates


def candidates_for(*, country: str, predicted_key: str) -> dict[str, Any]:
    """
    Plats proches pour F5 (étapes 2 et 3) : ceux de la même famille que le plat prédit d'abord, puis les
    autres par nom ; familles présentes dans l'ordre du parcours par icônes.
    """
    candidates = dish_candidates(country=country)
    predicted_family = next((c.family for c in candidates if c.key == predicted_key), None)
    others = [c for c in candidates if c.key != predicted_key]
    others.sort(key=lambda c: (c.family != predicted_family, c.scope != DishKnowledge.Scope.COUNTRY, c.name.lower()))
    present = {c.family for c in others}
    return {
        "items": [{"key": c.key, "name": c.name, "family": c.family} for c in others],
        "families": [family for family in FAMILY_ORDER if family in present],
    }


def card_out(item: AnnotationItem) -> dict[str, Any]:
    """Carte de la file : photo par URL signée de courte durée, prédiction de l'IA, alternatives."""
    return {
        "analysis_id": item.analysis_id,
        "photo_url": storage.presign_download(key=item.photo_key),
        "thumb_url": storage.presign_download(key=item.thumb_key),
        "predicted": {
            "key": item.predicted_key,
            "label": item.predicted_label,
            "confidence_percent": round(max(0.0, min(1.0, item.confidence)) * 100),
        },
        "alternatives": [
            {
                "key": a["key"],
                "label": a["label"],
                "probability_percent": a.get("probability_percent"),
            }
            for a in item.alternatives
        ],
    }


def annotator_out(annotator: Annotator) -> dict[str, Any]:
    return {"country": annotator.country, "status": annotator.status, "since": annotator.created_at}
