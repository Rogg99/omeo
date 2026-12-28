"""Lectures de l'app d'annotation : file de l'annotateur, plats proposés pour une correction."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

from django.db.models import Exists, OuterRef, Q, QuerySet

from apps.annotation import quality
from apps.annotation.models import AnnotationItem, Annotator, AnnotatorStatus, ItemStatus, Tier
from apps.core import storage
from apps.foodscan.models import DishKnowledge, ScanReview
from apps.foodscan.regions import region_of

FAMILY_ORDER: tuple[str, ...] = tuple(DishKnowledge.Family.values)


def active_annotator(user: Any) -> Annotator | None:
    if not getattr(user, "is_authenticated", False):
        return None
    return Annotator.objects.filter(user=user, status=AnnotatorStatus.ACTIVE).first()


def annotator_of(user: Any) -> Annotator | None:
    """Annotateur quel que soit son statut : un compte suspendu voit son écran de suspension."""
    if not getattr(user, "is_authenticated", False):
        return None
    return Annotator.objects.filter(user=user).first()


def visible_items(*, annotator: Annotator) -> QuerySet[AnnotationItem]:
    """Analyses ouvertes du pays de l'annotateur, photo prête, hors ses propres scans."""
    return AnnotationItem.objects.filter(country=annotator.country, status=ItemStatus.OPEN, media_ready=True).exclude(
        owner_id=annotator.user_id
    )


def queue(*, annotator: Annotator, dish: str | None, limit: int) -> list[AnnotationItem]:
    """
    Prochaines cartes (F9) : jamais une analyse déjà notée par l'annotateur. Les votes des autres ne sont
    pas exposés (pas d'effet de suivisme). Environ une carte sur dix est une photo de contrôle, que rien
    ne distingue ; en remise à niveau, la file ne contient que des contrôles (cartes guidées).
    """
    if annotator.tier == Tier.RETRAIN:
        return quality.pick_controls(annotator, dish=dish, count=limit)
    already = ScanReview.objects.filter(user_id=annotator.user_id, analysis_id=OuterRef("analysis_id"))
    queryset = visible_items(annotator=annotator).exclude(Exists(already))
    if dish:
        queryset = queryset.filter(predicted_key=dish)
    cards = list(queryset.order_by("-priority", "created_at")[:limit])
    controls = quality.pick_controls(annotator, dish=dish, count=quality.controls_count(len(cards)))
    return quality.mix(cards[: max(0, limit - len(controls))], controls)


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
    retrain = None
    if annotator.tier == Tier.RETRAIN:
        retrain = {"passed": quality.retrain_progress(annotator), "required": quality.retrain_cards()}
    return {
        "country": annotator.country,
        "status": annotator.status,
        "since": annotator.created_at,
        "is_validator": annotator.is_validator,
        "reliability": {
            "tier": annotator.tier,
            "score_percent": None if annotator.reliability is None else round(annotator.reliability * 100),
            "judged_count": annotator.judged_count,
            "calibration_min": quality.calibration_min(),
            "retrain": retrain,
        },
    }


def _percent(value: float | None) -> int | None:
    return None if value is None else round(value * 100)


def disputed_items(*, validator: Annotator, dish: str | None, limit: int) -> list[dict[str, Any]]:
    """Analyses à trancher du pays, avec les votes regroupés et la fiabilité de chaque votant (anonyme)."""
    queryset = AnnotationItem.objects.filter(
        country=validator.country, status=ItemStatus.DISPUTED, media_ready=True
    ).exclude(owner_id=validator.user_id)
    if dish:
        queryset = queryset.filter(predicted_key=dish)
    items = list(queryset.order_by("decided_at", "created_at")[:limit])
    rows = list(
        ScanReview.objects.filter(
            analysis_id__in=[item.analysis_id for item in items],
            source=ScanReview.Source.ANNOTATION,
            is_control=False,
            user__isnull=False,
        )
        .exclude(verdict=ScanReview.Verdict.SKIP)
        .values_list("analysis_id", "user_id", "verdict", "correct_key", "correct_label")
    )
    voters = {
        a.user_id: {"tier": a.tier, "reliability_percent": _percent(a.reliability)}
        for a in Annotator.objects.filter(user_id__in={r[1] for r in rows})
    }
    by_item: dict[Any, dict[str, dict[str, Any]]] = {}
    for analysis_id, user_id, verdict, key, label in rows:
        answer = quality.answer_of(verdict, key)
        if answer is None:
            continue
        unusable = answer == quality.UNUSABLE_ANSWER
        vote = by_item.setdefault(analysis_id, {}).setdefault(
            answer,
            {
                "dish": None if unusable else {"key": key, "label": label or key},
                "unusable": unusable,
                "count": 0,
                "voters": [],
            },
        )
        vote["count"] += 1
        vote["voters"].append(voters.get(user_id, {"tier": Tier.CALIBRATING, "reliability_percent": None}))
    out = []
    for item in items:
        votes = sorted(by_item.get(item.analysis_id, {}).values(), key=lambda v: -v["count"])
        out.append(
            {**card_out(item), "reviews_count": item.reviews_count, "disputed_at": item.decided_at, "votes": votes}
        )
    return out
