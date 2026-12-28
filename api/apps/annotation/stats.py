"""
Vues « Plats du jour » et « Plats de la semaine » (F1, F2) et détail d'un plat (F3).

Tout est calculé à partir des avis des annotateurs (`ScanReview`, source `annotation`) du pays de
l'annotateur. Le jour est celui du fuseau du téléphone : « aujourd'hui » commence à minuit local.
Aucune donnée d'usager n'est exposée : seules les copies anonymisées des photos sont montrées, jamais
celles de l'annotateur lui-même.
"""

from __future__ import annotations

from collections import Counter, defaultdict
from dataclasses import dataclass, field
from datetime import date, datetime, time, timedelta
from typing import Any, Literal
from zoneinfo import ZoneInfo

from django.db.models import QuerySet
from django.utils import timezone

from apps.annotation.models import AnnotationItem, Annotator, ItemStatus
from apps.core import storage
from apps.foodscan.models import ConfusionRule, ScanReview

Period = Literal["day", "week"]
PERIOD_DAYS: dict[str, int] = {"day": 1, "week": 7}
CONFUSIONS_MAX = 5
GALLERY_MAX = 20
DECIDED = frozenset({ItemStatus.VERIFIED, ItemStatus.UNUSABLE})


@dataclass(frozen=True, slots=True)
class Window:
    """Période demandée et période précédente de même durée (tendance), bornées à minuit local."""

    start: datetime
    end: datetime
    days: tuple[date, ...]

    @property
    def previous_start(self) -> datetime:
        return self.start - (self.end - self.start)


def window(*, period: Period, tz: ZoneInfo, now: datetime | None = None) -> Window:
    local_now = (now or timezone.now()).astimezone(tz)
    today = local_now.date()
    first = today - timedelta(days=PERIOD_DAYS[period] - 1)
    start = datetime.combine(first, time.min, tzinfo=tz)
    return Window(
        start=start,
        end=datetime.combine(today + timedelta(days=1), time.min, tzinfo=tz),
        days=tuple(first + timedelta(days=i) for i in range(PERIOD_DAYS[period])),
    )


def _reviews(annotator: Annotator) -> QuerySet[ScanReview]:
    return ScanReview.objects.filter(
        source=ScanReview.Source.ANNOTATION, country=annotator.country, is_control=False
    ).exclude(
        predicted_key=""
    )


def _percent(part: int, whole: int) -> int | None:
    return round(part * 100 / whole) if whole else None


def _thumbs(*, annotator: Annotator, analysis_ids: set[Any]) -> dict[Any, AnnotationItem]:
    """Copies anonymisées prêtes, hors photos de l'annotateur et photos retirées."""
    items = (
        AnnotationItem.objects.filter(analysis_id__in=analysis_ids, media_ready=True)
        .exclude(status=ItemStatus.WITHDRAWN)
        .exclude(owner_id=annotator.user_id)
    )
    return {item.analysis_id: item for item in items}


def _state(statuses: list[str]) -> str:
    if ItemStatus.DISPUTED in statuses:
        return "disputed"
    if statuses and all(s in DECIDED for s in statuses):
        return "consensus"
    return "in_progress"


@dataclass(slots=True)
class _Dish:
    key: str
    label: str = ""
    reviews: int = 0
    confirmed: int = 0
    corrected: int = 0
    unusable: int = 0
    skipped: int = 0
    latest: datetime | None = None
    latest_analysis: Any = None
    analyses: set[Any] = field(default_factory=set)
    per_day: Counter[date] = field(default_factory=Counter)
    corrections: Counter[tuple[str, str]] = field(default_factory=Counter)

    def add(self, review: ScanReview, *, day: date) -> None:
        self.label = self.label or review.predicted_label or review.predicted_key
        self.reviews += 1
        self.per_day[day] += 1
        self.analyses.add(review.analysis_id)
        match review.verdict:
            case ScanReview.Verdict.CONFIRM:
                self.confirmed += 1
            case ScanReview.Verdict.WRONG_DISH:
                self.corrected += 1
                self.corrections[(review.correct_key, review.correct_label or review.correct_key)] += 1
            case ScanReview.Verdict.UNUSABLE:
                self.unusable += 1
            case _:
                self.skipped += 1
        if self.latest is None or review.created_at > self.latest:
            self.latest, self.latest_analysis = review.created_at, review.analysis_id


def _collect(
    *, annotator: Annotator, win: Window, tz: ZoneInfo, key: str | None = None
) -> tuple[dict[str, _Dish], list[ScanReview]]:
    queryset = _reviews(annotator).filter(created_at__gte=win.start, created_at__lt=win.end)
    if key:
        queryset = queryset.filter(predicted_key=key)
    rows = list(
        queryset.only(
            "analysis_id",
            "predicted_key",
            "predicted_label",
            "correct_key",
            "correct_label",
            "verdict",
            "created_at",
        )
    )
    dishes: dict[str, _Dish] = {}
    for review in rows:
        dish = dishes.setdefault(review.predicted_key, _Dish(key=review.predicted_key))
        dish.add(review, day=review.created_at.astimezone(tz).date())
    return dishes, rows


def _summary(
    dish: _Dish,
    *,
    win: Window,
    statuses: dict[Any, str],
    thumbs: dict[Any, AnnotationItem],
    new_keys: set[str],
    with_daily: bool,
) -> dict[str, Any]:
    # Vignette : la photo la plus récente encore visible pour ce plat.
    thumb = thumbs.get(dish.latest_analysis) or next((thumbs[a] for a in dish.analyses if a in thumbs), None)
    return {
        "key": dish.key,
        "label": dish.label,
        "thumb_url": storage.presign_download(key=thumb.thumb_key) if thumb else None,
        "reviews_count": dish.reviews,
        "confirmed_count": dish.confirmed,
        "corrected_count": dish.corrected,
        "agreement_percent": _percent(dish.confirmed, dish.confirmed + dish.corrected),
        "state": _state([statuses[a] for a in dish.analyses if a in statuses]),
        "is_new": dish.key in new_keys,
        "daily": [dish.per_day[d] for d in win.days] if with_daily else [],
    }


def _context(
    *, annotator: Annotator, dishes: dict[str, _Dish], win: Window
) -> tuple[dict[Any, str], dict[Any, AnnotationItem], set[str]]:
    analyses = {a for dish in dishes.values() for a in dish.analyses}
    statuses = dict(AnnotationItem.objects.filter(analysis_id__in=analyses).values_list("analysis_id", "status"))
    thumbs = _thumbs(annotator=annotator, analysis_ids=analyses)
    seen_before = set(
        _reviews(annotator)
        .filter(created_at__lt=win.start, predicted_key__in=list(dishes))
        .values_list("predicted_key", flat=True)
        .distinct()
    )
    return statuses, thumbs, set(dishes) - seen_before


def _accuracy(rows: list[ScanReview]) -> int | None:
    confirmed = sum(1 for r in rows if r.verdict == ScanReview.Verdict.CONFIRM)
    corrected = sum(1 for r in rows if r.verdict == ScanReview.Verdict.WRONG_DISH)
    return _percent(confirmed, confirmed + corrected)


def dishes_overview(*, annotator: Annotator, period: Period, tz: ZoneInfo) -> dict[str, Any]:
    """F1 et F2 : plats ayant reçu au moins un avis sur la période, les plus discutés d'abord."""
    win = window(period=period, tz=tz)
    dishes, rows = _collect(annotator=annotator, win=win, tz=tz)
    statuses, thumbs, new_keys = _context(annotator=annotator, dishes=dishes, win=win)
    week = period == "week"
    items = [
        _summary(d, win=win, statuses=statuses, thumbs=thumbs, new_keys=new_keys, with_daily=week)
        for d in sorted(dishes.values(), key=lambda d: (-d.reviews, d.label.lower()))
    ]

    accuracy = _accuracy(rows)
    previous = _accuracy(
        list(_reviews(annotator).filter(created_at__gte=win.previous_start, created_at__lt=win.start).only("verdict"))
    )
    confusions: Counter[tuple[str, str]] = Counter()
    labels: dict[str, str] = {}
    for dish in dishes.values():
        labels[dish.key] = dish.label
        for (correct_key, correct_label), count in dish.corrections.items():
            confusions[(dish.key, correct_key)] += count
            labels.setdefault(correct_key, correct_label)

    def ref(key: str) -> dict[str, Any]:
        return {
            "key": key,
            "label": labels.get(key, key),
            "thumb_url": next((i["thumb_url"] for i in items if i["key"] == key), None),
        }

    return {
        "period": period,
        "items": items,
        "ai_accuracy_percent": accuracy,
        "ai_accuracy_trend": accuracy - previous if week and accuracy is not None and previous is not None else None,
        "confusions": [
            {"predicted": ref(p), "correct": ref(c), "count": n} for (p, c), n in confusions.most_common(CONFUSIONS_MAX)
        ]
        if week
        else [],
    }


def dish_detail(*, annotator: Annotator, key: str, period: Period, tz: ZoneInfo) -> dict[str, Any] | None:
    """F3 : galerie, répartition des avis et règles actives d'un plat ; None sans avis sur la période."""
    win = window(period=period, tz=tz)
    dishes, rows = _collect(annotator=annotator, win=win, tz=tz, key=key)
    dish = dishes.get(key)
    if dish is None:
        return None
    statuses, thumbs, new_keys = _context(annotator=annotator, dishes=dishes, win=win)
    gallery: list[AnnotationItem] = []
    seen: set[Any] = set()
    for review in sorted(rows, key=lambda r: r.created_at, reverse=True):
        item = thumbs.get(review.analysis_id)
        if item and item.analysis_id not in seen:
            seen.add(item.analysis_id)
            gallery.append(item)
    by_correction: defaultdict[str, int] = defaultdict(int)
    correction_labels: dict[str, str] = {}
    for (correct_key, correct_label), count in dish.corrections.items():
        by_correction[correct_key] += count
        correction_labels.setdefault(correct_key, correct_label)
    rules = ConfusionRule.objects.filter(
        country=annotator.country, predicted_key=key, status=ConfusionRule.Status.ACTIVE
    ).order_by("-support", "correct_label")
    return {
        **_summary(dish, win=win, statuses=statuses, thumbs=thumbs, new_keys=new_keys, with_daily=period == "week"),
        "photos": [
            {
                "analysis_id": item.analysis_id,
                "thumb_url": storage.presign_download(key=item.thumb_key),
                "photo_url": storage.presign_download(key=item.photo_key),
            }
            for item in gallery[:GALLERY_MAX]
        ],
        "breakdown": {
            "confirmed": dish.confirmed,
            "unusable": dish.unusable,
            "skipped": dish.skipped,
            "corrections": [
                {"key": k, "label": correction_labels[k], "count": n}
                for k, n in sorted(by_correction.items(), key=lambda kv: (-kv[1], kv[0]))
            ],
        },
        "rules": [
            {
                "correct_key": rule.correct_key,
                "correct_label": rule.correct_label,
                "support": rule.support,
                "agreement_percent": round(max(0.0, min(1.0, rule.agreement)) * 100),
            }
            for rule in rules
        ],
    }
