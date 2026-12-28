"""
Motivation de l'annotateur (lot 4, F11) : objectif du jour, série de jours, plats maîtrisés, plats à revoir,
corrections devenues règles, classement hebdomadaire du pays pondéré par la fiabilité.

Les jours et la semaine (du lundi 00:00) sont ceux du fuseau du téléphone (`tz`). Le classement ne montre
que le prénom et l'initiale du nom des autres annotateurs.
"""

from __future__ import annotations

from collections import Counter, defaultdict
from datetime import date, datetime, time, timedelta
from typing import Any
from zoneinfo import ZoneInfo

from django.conf import settings
from django.db.models import Count, Q
from django.db.models.functions import TruncDate
from django.utils import timezone

from apps.annotation import vigilance
from apps.annotation.models import Annotator, AnnotatorStatus
from apps.foodscan.models import ConfusionRule, ScanReview

STREAK_LOOKBACK_DAYS = 400
WEAK_DISHES_MAX = 3


def _setting(name: str, default: Any) -> Any:
    return getattr(settings, name, default)


def _reviews(user_id: Any) -> Any:
    return ScanReview.objects.filter(user_id=user_id, source=ScanReview.Source.ANNOTATION)


def _streak(days: set[date], today: date) -> int:
    """Jours consécutifs avec au moins un avis, jusqu'à aujourd'hui (ou hier, si rien encore aujourd'hui)."""
    cursor = today if today in days else today - timedelta(days=1)
    count = 0
    while cursor in days:
        count += 1
        cursor -= timedelta(days=1)
    return count


def display_name(annotator: Annotator) -> str:
    profile = getattr(annotator.user, "profile", None)
    first = (getattr(profile, "first_name", "") or "").strip()
    last = (getattr(profile, "last_name", "") or "").strip()
    if not first:
        return "?"
    return f"{first} {last[:1]}." if last else first


def _leaderboard(annotator: Annotator, week_start: datetime) -> dict[str, Any]:
    """Points = avis jugés corrects de la semaine × fiabilité (0,5 en calibrage)."""
    peers = list(
        Annotator.objects.filter(country=annotator.country, status=AnnotatorStatus.ACTIVE).select_related(
            "user__profile"
        )
    )
    correct = dict(
        ScanReview.objects.filter(
            user_id__in=[p.user_id for p in peers],
            source=ScanReview.Source.ANNOTATION,
            is_correct=True,
            judged_at__gte=week_start,
        )
        .values("user_id")
        .annotate(n=Count("id"))
        .values_list("user_id", "n")
    )
    scored = sorted(
        ((round(correct.get(p.user_id, 0) * (p.reliability if p.reliability is not None else 0.5)), p) for p in peers),
        key=lambda pair: (-pair[0], pair[1].created_at),
    )
    rank = next((i + 1 for i, (_, p) in enumerate(scored) if p.pk == annotator.pk), None)
    size = int(_setting("ANNOTATION_LEADERBOARD_SIZE", 10))
    return {
        "rank": rank,
        "total": len(scored),
        "points": next((points for points, p in scored if p.pk == annotator.pk), 0),
        "top": [
            {"rank": i + 1, "name": display_name(p), "points": points, "me": p.pk == annotator.pk}
            for i, (points, p) in enumerate(scored[:size])
        ],
    }


def me_stats(*, annotator: Annotator, tz: ZoneInfo, now: datetime | None = None) -> dict[str, Any]:
    local_now = (now or timezone.now()).astimezone(tz)
    today = local_now.date()
    today_start = datetime.combine(today, time.min, tzinfo=tz)
    week_start = datetime.combine(today - timedelta(days=today.weekday()), time.min, tzinfo=tz)
    reviews = _reviews(annotator.user_id)

    days = set(
        reviews.filter(created_at__gte=today_start - timedelta(days=STREAK_LOOKBACK_DAYS))
        .annotate(day=TruncDate("created_at", tzinfo=tz))
        .values_list("day", flat=True)
        .distinct()
    )

    # Plats maîtrisés et plats à revoir, sur les avis jugés hors photos de contrôle de remise à niveau.
    judged = list(
        reviews.filter(is_correct__isnull=False)
        .exclude(predicted_key="")
        .values_list("predicted_key", "predicted_label", "is_correct")
    )
    totals: Counter[str] = Counter()
    good: Counter[str] = Counter()
    labels: dict[str, str] = {}
    for key, label, correct in judged:
        totals[key] += 1
        good[key] += 1 if correct else 0
        labels.setdefault(key, label)
    mastery_min = int(_setting("ANNOTATION_MASTERY_MIN", 20))
    mastery_score = float(_setting("ANNOTATION_MASTERY_SCORE", 0.9))
    mastered = sorted(
        ((key, n) for key, n in totals.items() if n >= mastery_min and good[key] / n >= mastery_score),
        key=lambda pair: (-pair[1], labels[pair[0]]),
    )
    badges = [{"key": key, "label": labels[key], "reviews": n} for key, n in mastered]
    wrong = Counter({key: totals[key] - good[key] for key in totals if totals[key] > good[key]})
    weak = [{"key": key, "label": labels[key], "mistakes": n} for key, n in wrong.most_common(WEAK_DISHES_MAX)]

    # Corrections de l'annotateur devenues des règles actives cette semaine.
    pairs = defaultdict(set)
    for predicted, correct_key in (
        reviews.filter(verdict=ScanReview.Verdict.WRONG_DISH, is_control=False)
        .values_list("predicted_key", "correct_key")
        .distinct()
    ):
        pairs[predicted].add(correct_key)
    rules = (
        ConfusionRule.objects.filter(
            country=annotator.country,
            status=ConfusionRule.Status.ACTIVE,
            predicted_key__in=list(pairs),
        )
        .filter(Q(created_at__gte=week_start) | Q(updated_at__gte=week_start))
        .values_list("predicted_key", "correct_key")
    )
    rules_this_week = sum(1 for predicted, correct_key in rules if correct_key in pairs[predicted])

    return {
        "today_count": reviews.filter(created_at__gte=today_start).count(),
        "daily_goal": int(_setting("ANNOTATION_DAILY_GOAL", 30)),
        "streak_days": _streak(days, today),
        "week_count": reviews.filter(created_at__gte=week_start).count(),
        "week_correct": reviews.filter(is_correct=True, judged_at__gte=week_start).count(),
        "rules_this_week": rules_this_week,
        "badges": badges,
        "weak_dishes": weak,
        "leaderboard": _leaderboard(annotator, week_start),
        "reliability_history": vigilance.history(annotator),
    }
