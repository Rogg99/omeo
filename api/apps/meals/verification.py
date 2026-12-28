"""
Verdict des annotateurs sur une analyse, côté usager (F13).

    annotation (consensus ou validateur) ─► record_verification ─► Analysis.review_status
                                                                 └► notification (selon le cas)
    usager ─► apply_verification (refait le repas sur la fiche vérifiée) | keep_verification

Le repas n'est jamais modifié sans l'accord de l'usager, et l'offre expire après
ANNOTATION_USER_APPLY_DAYS jours.
"""

from __future__ import annotations

from dataclasses import dataclass
from datetime import timedelta
from typing import Any, Final

from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.core.errors import Conflict, NotFound
from apps.core.i18n import resolve
from apps.foodscan.models import ScanReview
from apps.foodscan.schemas import normalize_key
from apps.meals import services
from apps.meals.models import Analysis, Meal, ReviewStatus, VerificationOutcome
from apps.notifications.models import Category
from apps.notifications.services import notify
from apps.nutrition import services as nutrition

VERIFIED_BY: Final = ("consensus", "validator")


def apply_days() -> int:
    return int(getattr(settings, "ANNOTATION_USER_APPLY_DAYS", 7))


def mark_pending(analysis_id: Any) -> None:
    """L'analyse entre dans la file des annotateurs : « en cours de vérification »."""
    Analysis.objects.filter(pk=analysis_id, review_status="").update(review_status=ReviewStatus.PENDING)


def clear_pending(user_id: Any) -> None:
    """Consentement retiré : les vérifications en attente n'aboutiront plus."""
    Analysis.objects.filter(user_id=user_id, review_status=ReviewStatus.PENDING).update(review_status="")


def clear_pending_for(analysis_ids: list[Any]) -> None:
    """Analyses fermées sans verdict : plus de vérification annoncée à l'usager."""
    if analysis_ids:
        Analysis.objects.filter(pk__in=analysis_ids, review_status=ReviewStatus.PENDING).update(review_status="")


def _shown_key(analysis: Analysis) -> str:
    return normalize_key(analysis.corrected_dish_label or analysis.dish_label)


def _notification(analysis: Analysis, meal: Meal) -> tuple[dict[str, str], dict[str, str]] | None:
    """Textes selon le cas F13 ; None quand le verdict ne mérite pas d'interrompre l'usager."""
    shown = _shown_key(analysis)
    corrected = bool(analysis.corrected_dish_label)
    if analysis.verified_dish_key == shown:
        if not corrected:
            return None  # l'IA avait raison et l'usager l'a gardée : simple badge
        return (
            {"fr": "Merci !", "en": "Thank you!"},
            {"fr": "Votre correction a été confirmée.", "en": "Your correction was confirmed."},
        )
    if corrected and analysis.verified_dish_key == normalize_key(analysis.dish_label):
        return None  # l'IA avait raison : offre discrète dans le journal, sans notification
    label = analysis.verified_dish_label
    return (
        {"fr": "Repas vérifié", "en": "Meal checked"},
        {
            "fr": f"Votre repas a été vérifié : c'était plutôt {label}.",
            "en": f"Your meal was checked: it was more likely {label}.",
        },
    )


@transaction.atomic
def record_verification(*, analysis_id: Any, dish_key: str, dish_label: str, country: str, by: str) -> None:
    """Pose le verdict (dish_key vide : photo inexploitable) puis prévient l'usager s'il y a lieu."""
    analysis = Analysis.objects.select_for_update().filter(pk=analysis_id).first()
    if analysis is None or analysis.review_status in (ReviewStatus.VERIFIED, ReviewStatus.UNUSABLE):
        return
    analysis.verified_at, analysis.verified_by = timezone.now(), by if by in VERIFIED_BY else "consensus"
    if not dish_key:
        analysis.review_status = ReviewStatus.UNUSABLE  # rien ne change pour l'usager
    else:
        analysis.review_status = ReviewStatus.VERIFIED
        analysis.verified_dish_key, analysis.verified_dish_label = dish_key[:80], dish_label[:80]
        analysis.verified_dish = nutrition.match_dish(label=dish_label, country=country or None)
    analysis.save(
        update_fields=[
            "review_status",
            "verified_dish_key",
            "verified_dish_label",
            "verified_dish",
            "verified_by",
            "verified_at",
            "updated_at",
        ]
    )
    meal = Meal.objects.filter(analysis=analysis).select_related("user").first()
    if meal is None or analysis.review_status != ReviewStatus.VERIFIED:
        return
    texts = _notification(analysis, meal)
    if texts is None:
        return
    title, body = texts
    transaction.on_commit(
        lambda: notify(
            user=meal.user,
            category=Category.ANALYSIS_VERIFIED,
            title=title,
            body=body,
            params={"meal_id": str(meal.pk), "date": meal.date.isoformat()},
            deeplink=f"omeo://journal?date={meal.date.isoformat()}&meal={meal.pk}",
            dedupe_key=f"analysis-verified:{analysis.pk}",  # une seule par repas
        )
    )


# ───────────────────────── Côté usager ─────────────────────────


@dataclass(frozen=True, slots=True)
class Verification:
    status: str  # pending | verified | unusable
    dish_key: str
    dish_label: str
    apply_available: bool


def apply_available(analysis: Analysis, meal: Meal | None) -> bool:
    return bool(
        meal is not None
        and analysis.review_status == ReviewStatus.VERIFIED
        and not analysis.verification_outcome
        and analysis.verified_dish_id
        and analysis.verified_dish_key != _shown_key(analysis)
        and meal.dish_id != analysis.verified_dish_id
        and analysis.verified_at
        and timezone.now() - analysis.verified_at <= timedelta(days=apply_days())
    )


def verification_of(analysis: Analysis | None, meal: Meal | None = None) -> Verification | None:
    if analysis is None or not analysis.review_status:
        return None
    return Verification(
        status=analysis.review_status,
        dish_key=analysis.verified_dish_key,
        dish_label=analysis.verified_dish_label,
        apply_available=apply_available(analysis, meal),
    )


def _offer(*, user: Any, meal_id: Any) -> tuple[Meal, Analysis]:
    meal = Meal.objects.select_for_update().filter(pk=meal_id, user=user).first()
    analysis = (
        Analysis.objects.select_for_update().filter(pk=meal.analysis_id).first()
        if meal is not None and meal.analysis_id
        else None
    )
    if meal is None or analysis is None:
        raise NotFound()
    if not apply_available(analysis, meal):
        raise Conflict(detail="verification not applicable")
    return meal, analysis


def _resolve(analysis: Analysis, outcome: str) -> None:
    analysis.verification_outcome, analysis.verification_resolved_at = outcome, timezone.now()
    analysis.save(update_fields=["verification_outcome", "verification_resolved_at", "updated_at"])


@transaction.atomic
def apply_verification(*, user: Any, meal_id: Any) -> Any:
    """Refait le repas sur la fiche vérifiée, à la même portion ; renvoie le MealWrite."""
    meal, analysis = _offer(user=user, meal_id=meal_id)
    dish, base = services._dish_rows(analysis.verified_dish_id)
    meal.dish, meal.title = dish, resolve(dish.name)[:120]
    meal.save(update_fields=["dish", "title", "updated_at"])
    services._write_items(meal, services._scaled(base, meal.portions))
    _resolve(analysis, VerificationOutcome.APPLIED)
    return services.MealWrite(meal=meal, day=nutrition.recompute_day(user=user, day=meal.date))


@transaction.atomic
def keep_verification(*, user: Any, meal_id: Any) -> Meal:
    meal, analysis = _offer(user=user, meal_id=meal_id)
    _resolve(analysis, VerificationOutcome.KEPT)
    return meal


def contributions_count(user: Any) -> int:
    """Corrections de l'usager confirmées par les annotateurs : « N de vos corrections améliorent Omeo »."""
    return ScanReview.objects.filter(
        user=user, source=ScanReview.Source.APP, status=ScanReview.Status.VALIDATED, is_control=False
    ).count()
