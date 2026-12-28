"""
Qualité de l'annotation (lot 3) : fiabilité des annotateurs (F10), photos de contrôle, arbitrage (F8).

    avis ─► verdict de l'analyse (consensus pondéré, ou validateur) ─► jugement des avis ─► score_annotator
    photo de contrôle ─► jugement immédiat ──────────────────────────────────────────────┘

- Un avis est **jugé** quand la bonne réponse est connue : photo de contrôle, ou analyse tranchée.
  « Je ne sais pas » n'est jamais jugé.
- Score = avis corrects / avis jugés sur une fenêtre glissante ; un contrôle compte double.
- Le poids d'un avis dans le consensus suit le palier de son auteur : plein (🟢 🟡), moitié en
  calibrage, nul en remise à niveau ou suspendu.
- Les photos de contrôle sont des analyses tranchées (unanimité ou validateur), remises dans la file
  sans marque distinctive.
"""

from __future__ import annotations

import logging
import random
from collections import Counter
from collections.abc import Iterable
from dataclasses import dataclass
from typing import Any, Final

from celery import current_app
from django.conf import settings
from django.db import transaction
from django.db.models import Exists, OuterRef, QuerySet
from django.utils import timezone

from apps.annotation.models import (
    AnnotationItem,
    Annotator,
    AnnotatorStatus,
    ControlOrigin,
    ControlSample,
    ItemStatus,
    Tier,
)
from apps.core import audit
from apps.core.errors import NotFound, ValidationFailed
from apps.foodscan import services as foodscan
from apps.foodscan.models import ScanReview
from apps.foodscan.schemas import normalize_key

logger = logging.getLogger(__name__)

SCORE_TASK: Final = "apps.annotation.tasks.score_annotator"
UNUSABLE_ANSWER: Final = "__unusable__"
CONTROL_WEIGHT: Final = 2
_WEIGHTS: Final[dict[str, float]] = {Tier.GOOD: 1.0, Tier.WATCH: 1.0, Tier.CALIBRATING: 0.5}
_random = random.SystemRandom()


def _setting(name: str, default: Any) -> Any:
    return getattr(settings, name, default)


# ───────────────────────── Réponses et poids ─────────────────────────


def answer_of(verdict: str, correct_key: str) -> str | None:
    """Réponse portée par un avis : un plat, « inexploitable », ou rien (« je ne sais pas »)."""
    if verdict == ScanReview.Verdict.SKIP:
        return None
    if verdict == ScanReview.Verdict.UNUSABLE:
        return UNUSABLE_ANSWER
    return correct_key or None


def weight_of(tier: str) -> float:
    return _WEIGHTS.get(tier, 0.0)


def _item_reviews(item: AnnotationItem) -> QuerySet[ScanReview]:
    return ScanReview.objects.filter(
        analysis_id=item.analysis_id, source=ScanReview.Source.ANNOTATION, is_control=False, user__isnull=False
    )


@dataclass(frozen=True, slots=True)
class Answers:
    weighted: Counter[str]  # poids cumulé par réponse
    raw: Counter[str]  # nombre d'avis par réponse, quel que soit le palier


def answers(item: AnnotationItem) -> Answers:
    rows = list(_item_reviews(item).values_list("user_id", "verdict", "correct_key"))
    tiers = dict(Annotator.objects.filter(user_id__in={r[0] for r in rows}).values_list("user_id", "tier"))
    weighted: Counter[str] = Counter()
    raw: Counter[str] = Counter()
    for user_id, verdict, key in rows:
        answer = answer_of(verdict, key)
        if answer is None:
            continue
        raw[answer] += 1
        weighted[answer] += weight_of(tiers.get(user_id, Tier.CALIBRATING))
    return Answers(weighted=weighted, raw=raw)


# ───────────────────────── Jugement et score ─────────────────────────


def _schedule_scores(user_ids: Iterable[Any]) -> None:
    ids = [str(pk) for pk in Annotator.objects.filter(user_id__in=set(user_ids)).values_list("pk", flat=True)]
    if ids:
        transaction.on_commit(lambda: [current_app.send_task(SCORE_TASK, args=[pk]) for pk in ids])


def judge_item(item: AnnotationItem, *, expected: str) -> None:
    """Analyse tranchée : chaque avis (hors « je ne sais pas ») devient juste ou faux, puis les scores suivent."""
    now = timezone.now()
    judged: list[ScanReview] = []
    for review in _item_reviews(item).exclude(verdict=ScanReview.Verdict.SKIP):
        review.is_correct = answer_of(review.verdict, review.correct_key) == expected
        review.judged_at = now
        judged.append(review)
    ScanReview.objects.bulk_update(judged, ["is_correct", "judged_at"])
    _schedule_scores(review.user_id for review in judged)


def judge_control(review: ScanReview, control: ControlSample) -> None:
    answer = answer_of(review.verdict, review.correct_key)
    review.is_correct = None if answer is None else answer == (control.expected_key or UNUSABLE_ANSWER)
    review.judged_at = timezone.now() if answer is not None else None
    review.save(update_fields=["is_correct", "judged_at"])
    if answer is not None:
        _schedule_scores([review.user_id])


def _tier_for(reliability: float | None, judged: int) -> str:
    if reliability is None or judged < calibration_min():
        return Tier.CALIBRATING
    if reliability >= float(_setting("ANNOTATION_RELIABILITY_GOOD", 0.85)):
        return Tier.GOOD
    if reliability >= float(_setting("ANNOTATION_RELIABILITY_MIN", 0.7)):
        return Tier.WATCH
    if reliability >= float(_setting("ANNOTATION_RELIABILITY_SUSPEND", 0.6)):
        return Tier.RETRAIN
    return Tier.SUSPENDED


def retrain_progress(annotator: Annotator) -> int:
    """Cartes guidées réussies depuis l'entrée en remise à niveau."""
    if annotator.tier != Tier.RETRAIN or annotator.tier_changed_at is None:
        return 0
    return ScanReview.objects.filter(
        user_id=annotator.user_id, is_control=True, is_correct=True, judged_at__gte=annotator.tier_changed_at
    ).count()


def calibration_min() -> int:
    return int(_setting("ANNOTATION_CALIBRATION_MIN", 30))


def retrain_cards() -> int:
    return int(_setting("ANNOTATION_RETRAIN_CARDS", 20))


@transaction.atomic
def score_annotator(*, annotator_id: Any) -> Annotator | None:
    """Recalcule score et palier (F10). Idempotent ; un compte suspendu ne bouge plus sans l'équipe."""
    annotator = Annotator.objects.select_for_update().filter(pk=annotator_id).first()
    if annotator is None or annotator.status == AnnotatorStatus.SUSPENDED or annotator.tier == Tier.SUSPENDED:
        return annotator
    now = timezone.now()
    before = annotator.tier

    if annotator.tier == Tier.RETRAIN:
        # En remise à niveau, seules les cartes guidées comptent ; réussies, le score repart de zéro.
        if retrain_progress(annotator) < retrain_cards():
            return annotator
        annotator.tier, annotator.reliability, annotator.judged_count = Tier.CALIBRATING, None, 0
        annotator.window_start = annotator.tier_changed_at = now
    else:
        judged = ScanReview.objects.filter(
            user_id=annotator.user_id, source=ScanReview.Source.ANNOTATION, is_correct__isnull=False
        )
        if annotator.window_start is not None:
            judged = judged.filter(judged_at__gte=annotator.window_start)
        window = int(_setting("ANNOTATION_RELIABILITY_WINDOW", 200))
        rows = list(judged.order_by("-judged_at").values_list("is_correct", "is_control")[:window])
        total = sum(CONTROL_WEIGHT if control else 1 for _, control in rows)
        good = sum(CONTROL_WEIGHT if control else 1 for correct, control in rows if correct)
        annotator.reliability = good / total if total else None
        annotator.judged_count = len(rows)
        annotator.tier = _tier_for(annotator.reliability, annotator.judged_count)
        if annotator.tier != before:
            annotator.tier_changed_at = now
        if annotator.tier == Tier.SUSPENDED:
            annotator.status = AnnotatorStatus.SUSPENDED

    annotator.save(
        update_fields=[
            "tier",
            "reliability",
            "judged_count",
            "tier_changed_at",
            "window_start",
            "status",
            "updated_at",
        ]
    )
    if annotator.tier != before:
        audit.record(
            actor=None,
            action="annotation.tier",
            target_type="annotator",
            target_id=annotator.pk,
            before={"tier": before},
            after={"tier": annotator.tier, "reliability": annotator.reliability},
        )
    return annotator


# ───────────────────────── Photos de contrôle ─────────────────────────


def add_control(item: AnnotationItem, *, expected: str, origin: str) -> None:
    """Une analyse tranchée devient photo de contrôle (une décision de validateur prime sur l'unanimité)."""
    expected_key = "" if expected == UNUSABLE_ANSWER else expected
    label = ""
    if expected_key:
        label = (
            _item_reviews(item).filter(correct_key=expected_key).values_list("correct_label", flat=True).first()
            or (item.predicted_label if expected_key == item.predicted_key else expected_key)
        )
    ControlSample.objects.update_or_create(
        item=item,
        defaults={
            "country": item.country,
            "expected_key": expected_key,
            "expected_label": label,
            "origin": origin,
            "is_active": True,
        },
    )


def _available_controls(annotator: Annotator, dish: str | None) -> QuerySet[ControlSample]:
    already = ScanReview.objects.filter(user_id=annotator.user_id, analysis_id=OuterRef("item__analysis_id"))
    queryset = (
        ControlSample.objects.filter(country=annotator.country, is_active=True, item__media_ready=True)
        .exclude(item__status=ItemStatus.WITHDRAWN)
        .exclude(item__owner_id=annotator.user_id)
        .exclude(Exists(already))
    )
    if dish:
        queryset = queryset.filter(item__predicted_key=dish)
    return queryset


def pick_controls(annotator: Annotator, *, dish: str | None, count: int) -> list[AnnotationItem]:
    if count <= 0:
        return []
    rows = _available_controls(annotator, dish).select_related("item").order_by("?")[:count]
    return [row.item for row in rows]


def controls_count(cards: int) -> int:
    """Environ une carte sur dix : partie entière, plus un tirage pour le reste."""
    expected = cards * float(_setting("ANNOTATION_CONTROL_RATIO", 0.1))
    whole = int(expected)
    return whole + (1 if _random.random() < expected - whole else 0)


def mix(cards: list[AnnotationItem], controls: list[AnnotationItem]) -> list[AnnotationItem]:
    mixed = list(cards)
    for control in controls:
        mixed.insert(_random.randint(0, len(mixed)), control)
    return mixed


def reviewable_control(annotator: Annotator, analysis_id: Any) -> ControlSample | None:
    """Contrôle que l'annotateur peut noter. Re-noter son propre avis (annulation dans l'app) reste permis."""
    return (
        ControlSample.objects.filter(
            country=annotator.country, is_active=True, item__media_ready=True, item__analysis_id=analysis_id
        )
        .exclude(item__status=ItemStatus.WITHDRAWN)
        .exclude(item__owner_id=annotator.user_id)
        .select_related("item")
        .first()
    )


def show_feedback(annotator: Annotator) -> bool:
    """Retour ✅/❌ : toujours en remise à niveau (cartes guidées), sinon une fois sur deux environ (F14)."""
    if annotator.tier == Tier.RETRAIN:
        return True
    return _random.random() < float(_setting("ANNOTATION_CONTROL_FEEDBACK_RATE", 0.5))


# ───────────────────────── Arbitrage (F8) ─────────────────────────


def _percent(value: float | None) -> int | None:
    return None if value is None else round(value * 100)


def disputed_items(*, validator: Annotator, dish: str | None, limit: int) -> list[dict[str, Any]]:
    """Analyses à trancher du pays, avec les votes regroupés et la fiabilité de chaque votant (anonyme)."""
    from apps.annotation.selectors import card_out  # import local : selectors dépend de ce module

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
        answer = answer_of(verdict, key)
        if answer is None:
            continue
        unusable = answer == UNUSABLE_ANSWER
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
        out.append({**card_out(item), "reviews_count": item.reviews_count, "disputed_at": item.decided_at, "votes": votes})
    return out


@transaction.atomic
def arbitrate(*, validator: Annotator, analysis_id: Any, decision: str, dish_key: str | None, request: Any = None) -> AnnotationItem:
    """
    Décision d'un validateur sur une analyse en désaccord. Le plat retenu doit être le plat de l'IA ou
    l'un des plats votés. Une correction approuvée crée sa règle tout de suite ; les autres sont rejetées.
    """
    item = (
        AnnotationItem.objects.select_for_update()
        .filter(analysis_id=analysis_id, country=validator.country, status=ItemStatus.DISPUTED)
        .exclude(owner_id=validator.user_id)
        .first()
    )
    if item is None:
        raise NotFound()
    reviews = list(_item_reviews(item))
    if decision == "unusable":
        expected, item.status, item.verdict_key = UNUSABLE_ANSWER, ItemStatus.UNUSABLE, ""
    else:
        key = normalize_key(dish_key or "")
        allowed = {item.predicted_key} | {r.correct_key for r in reviews if r.correct_key}
        if not key or key not in allowed:
            raise ValidationFailed(
                errors={"dish_key": [{"code": "invalid", "message": "must be the AI dish or a voted dish"}]}
            )
        expected, item.status, item.verdict_key = key, ItemStatus.VERIFIED, key
    item.decided_at, item.decided_by = timezone.now(), validator.user
    item.save(update_fields=["status", "verdict_key", "decided_at", "decided_by", "updated_at"])

    approved = False
    for review in reviews:
        if not review.is_correction or review.status == ScanReview.Status.REJECTED:
            continue
        if review.correct_key != expected:
            foodscan.moderate_review(review=review, moderator=validator.user, approve=False)
        elif not approved:  # une seule approbation suffit à créer la règle
            foodscan.moderate_review(review=review, moderator=validator.user, approve=True)
            approved = True

    judge_item(item, expected=expected)
    add_control(item, expected=expected, origin=ControlOrigin.VALIDATOR)
    audit.record(
        actor=validator.user,
        action="annotation.arbitrate",
        target_type="annotation_item",
        target_id=item.pk,
        after={"status": item.status, "verdict_key": item.verdict_key},
        request=request,
    )
    return item
