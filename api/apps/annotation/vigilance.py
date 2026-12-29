"""
Avertissements et anomalies des annotateurs (F14, lot 6).

    score_annotator ─► changement de palier ─► on_tier_change ─► AnnotatorWarning
    detect_anomalies (chaque heure) ─► trop rapide | réponses identiques ─► AnnotatorWarning
                                   └► rafale ─► suspension + alerte modération
    snapshot_reliability (chaque jour) ─► ReliabilitySnapshot (courbe sur 4 semaines)
    expire_items (chaque jour) ─► analyses sans verdict fermées, copies de photo supprimées

Un avertissement est expliqué (ses chiffres sont dans `params`) et n'est jamais bloquant, sauf la
suspension. Au plus un par jour et par annotateur, sauf la suspension.
"""

from __future__ import annotations

import logging
from datetime import date, timedelta
from typing import Any, Final

from django.conf import settings
from django.db import transaction
from django.db.models import Count, Q
from django.utils import timezone

from apps.alerts.models import AlertCategory, Severity
from apps.alerts.services import notify as alert_admins
from apps.annotation.models import (
    AnnotationItem,
    Annotator,
    AnnotatorStatus,
    AnnotatorWarning,
    ItemStatus,
    ReliabilitySnapshot,
    Tier,
    WarningKind,
)
from apps.core import audit, storage
from apps.foodscan.models import ScanReview
from apps.meals.verification import clear_pending_for

logger = logging.getLogger(__name__)

# Rang des paliers : plus haut = plus fiable. Le calibrage n'est ni une baisse ni une hausse.
TIER_RANK: Final[dict[str, int]] = {Tier.SUSPENDED: 0, Tier.RETRAIN: 1, Tier.WATCH: 2, Tier.GOOD: 3}
SUSPENDED_ANOMALY: Final = "anomaly"
SUSPENDED_RELIABILITY: Final = "reliability"


def _setting(name: str, default: Any) -> Any:
    return getattr(settings, name, default)


def min_review_ms() -> int:
    return int(_setting("ANNOTATION_MIN_REVIEW_MS", 2000))


def _percent(value: float | None) -> int | None:
    return None if value is None else round(value * 100)


# ───────────────────────── Avertissements ─────────────────────────


def issue(annotator: Annotator, kind: str, **params: Any) -> AnnotatorWarning | None:
    """Crée l'avertissement, sauf si l'annotateur en a déjà reçu un depuis 24 h (la suspension passe)."""
    since = timezone.now() - timedelta(days=1)
    if kind != WarningKind.SUSPENDED and annotator.warnings.filter(created_at__gte=since).exists():
        return None
    return AnnotatorWarning.objects.create(annotator=annotator, kind=kind, params=params)


def on_tier_change(annotator: Annotator, before: str) -> None:
    """Appelé par score_annotator quand le palier change."""
    after = annotator.tier
    score = _percent(annotator.reliability)
    if after == Tier.SUSPENDED:
        annotator.suspended_reason = SUSPENDED_RELIABILITY
        annotator.save(update_fields=["suspended_reason", "updated_at"])
        issue(annotator, WarningKind.SUSPENDED, reason=SUSPENDED_RELIABILITY, score_percent=score)
        _alert_moderation(annotator, f"🔴 Annotateur suspendu (fiabilité {score} %)")
    elif after == Tier.RETRAIN:
        issue(annotator, WarningKind.RETRAIN, score_percent=score)
        _alert_moderation(annotator, f"🟠 Annotateur en remise à niveau (fiabilité {score} %)")
    elif after == Tier.WATCH and TIER_RANK.get(before, 3) > TIER_RANK[Tier.WATCH]:
        issue(annotator, WarningKind.TIER_WATCH, score_percent=score)
    elif (after == Tier.GOOD and before == Tier.WATCH) or (after == Tier.CALIBRATING and before == Tier.RETRAIN):
        issue(annotator, WarningKind.TIER_UP, score_percent=score)


def _alert_moderation(annotator: Annotator, text: str, *, key: str = "") -> None:
    alert_admins(
        category=AlertCategory.MODERATION,
        severity=Severity.MEDIUM,
        text=f"{text} · pays {annotator.country} · id {annotator.pk}",
        dedup_key=key or f"annotation-tier:{annotator.pk}:{annotator.tier}",
    )


def warnings_for(annotator: Annotator, limit: int = 20) -> list[AnnotatorWarning]:
    return list(annotator.warnings.order_by("-created_at")[:limit])


def mark_read(annotator: Annotator) -> int:
    return annotator.warnings.filter(read_at__isnull=True).update(read_at=timezone.now())


# ───────────────────────── Anomalies ─────────────────────────


def _suspend_for_anomaly(annotator: Annotator, *, count: int) -> None:
    before = annotator.tier
    annotator.status, annotator.tier = AnnotatorStatus.SUSPENDED, Tier.SUSPENDED
    annotator.suspended_reason, annotator.tier_changed_at = SUSPENDED_ANOMALY, timezone.now()
    annotator.save(update_fields=["status", "tier", "suspended_reason", "tier_changed_at", "updated_at"])
    audit.record(
        actor=None,
        action="annotation.suspend",
        target_type="annotator",
        target_id=annotator.pk,
        before={"tier": before},
        after={"tier": Tier.SUSPENDED, "reason": SUSPENDED_ANOMALY, "burst": count},
    )
    issue(annotator, WarningKind.SUSPENDED, reason=SUSPENDED_ANOMALY)
    alert_admins(
        category=AlertCategory.MODERATION,
        severity=Severity.HIGH,
        text=(
            f"🔴 Rafale d'avis ({count} en 10 min) : annotateur suspendu · pays {annotator.country} · id {annotator.pk}"
        ),
        dedup_key=f"annotation-burst:{annotator.pk}",
    )


@transaction.atomic
def check_annotator(annotator_id: Any) -> str | None:
    """Cherche une anomalie sur l'heure écoulée ; renvoie le type d'avertissement émis, s'il y en a un."""
    annotator = Annotator.objects.select_for_update().filter(pk=annotator_id).first()
    if annotator is None or annotator.status == AnnotatorStatus.SUSPENDED:
        return None
    now = timezone.now()
    reviews = ScanReview.objects.filter(user_id=annotator.user_id, source=ScanReview.Source.ANNOTATION)

    burst = reviews.filter(created_at__gte=now - timedelta(minutes=10)).count()
    if burst >= int(_setting("ANNOTATION_BURST_MAX", 150)):
        _suspend_for_anomaly(annotator, count=burst)
        return WarningKind.SUSPENDED

    recent = reviews.filter(created_at__gte=now - timedelta(hours=1))
    fast = (
        recent.exclude(verdict=ScanReview.Verdict.SKIP)
        .filter(duration_ms__isnull=False, duration_ms__lt=min_review_ms())
        .count()
    )
    if fast >= int(_setting("ANNOTATION_TOO_FAST_COUNT", 5)):
        return WarningKind.TOO_FAST if issue(annotator, WarningKind.TOO_FAST, count=fast) else None

    streak = int(_setting("ANNOTATION_SAME_ANSWERS_STREAK", 30))
    last = list(
        reviews.exclude(verdict=ScanReview.Verdict.SKIP)
        .order_by("-created_at")
        .values_list("verdict", "correct_key", "created_at")[:streak]
    )
    if len(last) == streak and len({(v, k) for v, k, _ in last}) == 1 and last[0][2] >= now - timedelta(hours=1):
        return WarningKind.SAME_ANSWERS if issue(annotator, WarningKind.SAME_ANSWERS, count=streak) else None
    return None


def active_annotator_ids(*, since: timedelta = timedelta(hours=1)) -> list[Any]:
    users = (
        ScanReview.objects.filter(source=ScanReview.Source.ANNOTATION, created_at__gte=timezone.now() - since)
        .values("user_id")
        .annotate(n=Count("id"))
        .values_list("user_id", flat=True)
    )
    return list(Annotator.objects.filter(user_id__in=users, status=AnnotatorStatus.ACTIVE).values_list("pk", flat=True))


def detect_anomalies() -> int:
    """Tâche horaire : chaque annotateur actif de l'heure, dans sa propre transaction."""
    return sum(1 for annotator_id in active_annotator_ids() if check_annotator(annotator_id))


# ───────────────────────── Instantanés et expiration ─────────────────────────


def snapshot_reliability(day: date | None = None) -> int:
    """Fige score et palier du jour (idempotent : un second passage met la ligne à jour)."""
    day = day or timezone.localdate() - timedelta(days=1)  # lancé à 00:30 : fige la veille
    count = 0
    for annotator in Annotator.objects.only("pk", "reliability", "tier", "judged_count").iterator():
        ReliabilitySnapshot.objects.update_or_create(
            annotator=annotator,
            day=day,
            defaults={
                "reliability": annotator.reliability,
                "tier": annotator.tier,
                "judged_count": annotator.judged_count,
            },
        )
        count += 1
    alert_score_drops(day)
    alert_country_agreement(day)
    return count


def alert_score_drops(day: date) -> int:
    """Chute brutale : au moins ANNOTATION_SCORE_DROP_POINTS de moins qu'il y a 7 jours (F16)."""
    drop = float(_setting("ANNOTATION_SCORE_DROP_POINTS", 15)) / 100
    past = {
        s.annotator_id: s.reliability
        for s in ReliabilitySnapshot.objects.filter(day=day - timedelta(days=7), reliability__isnull=False)
    }
    alerted = 0
    for snap in ReliabilitySnapshot.objects.filter(day=day, reliability__isnull=False).select_related("annotator"):
        before = past.get(snap.annotator_id)
        if before is not None and snap.reliability is not None and before - snap.reliability >= drop:
            _alert_moderation(
                snap.annotator,
                f"📉 Score en chute ({_percent(before)} % → {_percent(snap.reliability)} % en 7 jours)",
                key=f"annotation-drop:{snap.annotator_id}:{day.isoformat()}",
            )
            alerted += 1
    return alerted


def alert_country_agreement(day: date) -> list[str]:
    """Accord d'un pays sur les photos de contrôle sous 80 % sur 7 jours (au moins 20 contrôles jugés)."""
    since = timezone.now() - timedelta(days=7)
    rows = (
        ScanReview.objects.filter(
            source=ScanReview.Source.ANNOTATION, is_control=True, is_correct__isnull=False, judged_at__gte=since
        )
        .values("country")
        .annotate(total=Count("id"), good=Count("id", filter=Q(is_correct=True)))
    )
    low = []
    for row in rows:
        rate = row["good"] / row["total"]
        if row["total"] >= 20 and rate < float(_setting("ANNOTATION_COUNTRY_AGREEMENT_MIN", 0.8)):
            low.append(row["country"])
            alert_admins(
                category=AlertCategory.MODERATION,
                severity=Severity.MEDIUM,
                text=f"🌍 Accord des annotateurs {row['country']} sur les contrôles : {round(rate * 100)} % (7 jours)",
                dedup_key=f"annotation-country:{row['country']}:{day.isoformat()}",
            )
    return low


def history(annotator: Annotator, *, days: int = 28) -> list[dict[str, Any]]:
    start = timezone.localdate() - timedelta(days=days - 1)
    rows = annotator.snapshots.filter(day__gte=start).order_by("day")
    return [{"day": row.day, "score_percent": _percent(row.reliability), "tier": row.tier} for row in rows]


def expire_days() -> int:
    return int(_setting("ANNOTATION_EXPIRE_DAYS", 14))


def expire_items() -> int:
    """Ferme les analyses restées sans verdict ; leurs copies de photo sont supprimées."""
    cutoff = timezone.now() - timedelta(days=expire_days())
    with transaction.atomic():
        items = list(
            AnnotationItem.objects.select_for_update(skip_locked=True).filter(
                status=ItemStatus.OPEN, created_at__lt=cutoff
            )
        )
        keys = [key for item in items for key in (item.photo_key, item.thumb_key) if key]
        now = timezone.now()
        for item in items:
            item.status, item.decided_at = ItemStatus.EXPIRED, now
            item.photo_key, item.thumb_key, item.media_ready = "", "", False
            item.updated_at = now  # bulk_update ne pose pas auto_now
        AnnotationItem.objects.bulk_update(
            items, ["status", "decided_at", "photo_key", "thumb_key", "media_ready", "updated_at"]
        )
        clear_pending_for([item.analysis_id for item in items])
        transaction.on_commit(lambda: _delete(keys))
    return len(items)


def _delete(keys: list[str]) -> None:
    for key in keys:
        try:
            storage.delete(key=key)
        except Exception:  # la purge quotidienne rattrapera
            logger.exception("annotation media delete failed")
