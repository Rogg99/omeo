"""
Panneau admin des annotateurs (F16, lot 8).

    moderation : liste, fiche, remise à niveau, suspension, réactivation, validateurs, régularisations
    finance    : relevés de la semaine, enregistrement « payé » (référence + preuve), annulation motivée,
                 renvoi du rapport Telegram

Aucune fonction de paiement : l'admin enregistre un paiement fait ailleurs. Les numéros mobile money
restent masqués dans l'admin ; seul le rapport Telegram finance les porte en clair.
"""

from __future__ import annotations

import io
import statistics
from collections import Counter
from dataclasses import dataclass
from datetime import date, timedelta
from typing import Any, Final

from django.db import IntegrityError, transaction
from django.db.models import Q, QuerySet
from django.utils import timezone
from PIL import Image, UnidentifiedImageError

from apps.annotation import payroll, vigilance
from apps.annotation.models import (
    Annotator,
    AnnotatorStatus,
    PayoutMethod,
    PayrollAdjustment,
    PayrollPayment,
    PayrollReport,
    PayrollStatement,
    StatementStatus,
    Tier,
    WarningKind,
)
from apps.annotation.motivation import display_name
from apps.core import audit, storage
from apps.core.errors import Conflict, NotFound, ValidationFailed
from apps.core.models import AuditLog
from apps.foodscan.models import ScanReview
from apps.meals.models import Upload, UploadKind, UploadStatus

PROOF_TYPES: Final = {"image/jpeg": "jpg", "image/png": "png", "image/webp": "webp"}
PROOF_MAX_BYTES: Final = 5 * 1024 * 1024
PROOF_FORMATS: Final = {"JPEG", "PNG", "WEBP"}
ACTIONS: Final = ("retrain", "suspend", "reactivate", "grant_validator", "revoke_validator")


# ───────────────────────── Liste et fiche ─────────────────────────


def annotators(
    *, country: str | None, tier: str | None, status: str | None, q: str | None, ordering: str
) -> QuerySet[Annotator]:
    queryset = Annotator.objects.select_related("user__profile")
    if country:
        queryset = queryset.filter(country=country.upper())
    if tier:
        queryset = queryset.filter(tier=tier)
    if status:
        queryset = queryset.filter(status=status)
    if q:
        queryset = queryset.filter(
            Q(user__email__icontains=q)
            | Q(user__profile__first_name__icontains=q)
            | Q(user__profile__last_name__icontains=q)
        )
    order = {"score": ("-reliability", "-judged_count"), "volume": ("-judged_count",), "recent": ("-created_at",)}
    return queryset.order_by(*order.get(ordering, order["score"]), "id")


def _percent(value: float | None) -> int | None:
    return None if value is None else round(value * 100)


def _trend(annotator: Annotator) -> int | None:
    """Écart de score en points avec l'instantané d'il y a 7 jours."""
    past = annotator.snapshots.filter(day__lte=timezone.localdate() - timedelta(days=7)).order_by("-day").first()
    if past is None or past.reliability is None or annotator.reliability is None:
        return None
    return round((annotator.reliability - past.reliability) * 100)


def annotator_row(annotator: Annotator) -> dict[str, Any]:
    week = payroll.current_week_start(annotator)
    counts = payroll.week_counts(annotator, week)
    start, _ = payroll.week_bounds(annotator, week)
    week_reviews = ScanReview.objects.filter(
        user_id=annotator.user_id, source=ScanReview.Source.ANNOTATION, created_at__gte=start
    ).count()
    return {
        "id": annotator.pk,
        "name": display_name(annotator),
        "email": annotator.user.email,
        "country": annotator.country,
        "status": annotator.status,
        "tier": annotator.tier,
        "score_percent": _percent(annotator.reliability),
        "trend_points": _trend(annotator),
        "judged_count": annotator.judged_count,
        "week_reviews": week_reviews,
        "week_correct": counts.correct,
        "week_earned_cents": counts.correct * payroll.rate_cents(),
        "is_validator": annotator.is_validator,
        "suspended_reason": annotator.suspended_reason or None,
        "since": annotator.created_at,
    }


def _payout_summary(annotator: Annotator) -> dict[str, Any] | None:
    method = PayoutMethod.objects.filter(annotator=annotator).first()
    if method is None:
        return None
    return {
        "operator": method.operator or None,
        "phone_masked": payroll.mask(payroll._clear(method.phone)) if method.phone else None,
        "verified": method.verified_at is not None,
        "changed_at": method.changed_at,
    }


def annotator_detail(annotator: Annotator) -> dict[str, Any]:
    reviews = ScanReview.objects.filter(user_id=annotator.user_id, source=ScanReview.Source.ANNOTATION)
    judged = reviews.filter(is_correct__isnull=False)
    breakdown = {
        "correct": judged.filter(is_correct=True).count(),
        "wrong": judged.filter(is_correct=False).count(),
        "skip": reviews.filter(verdict=ScanReview.Verdict.SKIP).count(),
    }
    controls = judged.filter(is_control=True)
    control_total = controls.count()
    wrong = Counter(judged.filter(is_correct=False).exclude(predicted_key="").values_list("predicted_label", flat=True))
    durations = [
        d
        for d in reviews.exclude(duration_ms__isnull=True)
        .order_by("-created_at")
        .values_list("duration_ms", flat=True)[:200]
        if d is not None
    ]
    tier_changes = AuditLog.objects.filter(
        target_type="annotator",
        target_id=str(annotator.pk),
        action__in=("annotation.tier", "annotation.status", "annotation.suspend"),
    ).order_by("-created_at")[:20]
    statements = PayrollStatement.objects.filter(annotator=annotator).order_by("-week_start")[:12]
    return {
        **annotator_row(annotator),
        "history": vigilance.history(annotator),
        "breakdown": breakdown,
        "control_rate_percent": round(controls.filter(is_correct=True).count() * 100 / control_total)
        if control_total
        else None,
        "weak_dishes": [{"label": label, "mistakes": n} for label, n in wrong.most_common(5)],
        "median_review_ms": int(statistics.median(durations)) if durations else None,
        "warnings": [
            {"kind": w.kind, "params": w.params, "read": w.read_at is not None, "created_at": w.created_at}
            for w in vigilance.warnings_for(annotator)
        ],
        "events": [
            {"action": e.action, "after": e.after or {}, "reason": e.reason, "created_at": e.created_at}
            for e in tier_changes
        ],
        "statements": [statement_row(s) for s in statements],
        "adjustments": [
            {"cents": a.cents, "reason": a.reason, "applied": a.statement_id is not None, "created_at": a.created_at}
            for a in annotator.adjustments.order_by("-created_at")[:20]
        ],
        "payout": _payout_summary(annotator),
    }


def get_annotator(annotator_id: Any, *, for_update: bool = False) -> Annotator:
    queryset = Annotator.objects.select_related("user__profile")
    if for_update:
        queryset = queryset.select_for_update(of=("self",))
    annotator = queryset.filter(pk=annotator_id).first()
    if annotator is None:
        raise NotFound()
    return annotator


# ───────────────────────── Actions de modération ─────────────────────────


@transaction.atomic
def change_status(*, annotator_id: Any, action: str, reason: str, actor: Any, request: Any = None) -> Annotator:
    """Motif obligatoire et journal d'audit pour toute action ; rien n'est silencieux pour l'annotateur."""
    annotator = get_annotator(annotator_id, for_update=True)
    before = {"status": annotator.status, "tier": annotator.tier, "is_validator": annotator.is_validator}
    now = timezone.now()
    if action == "retrain":
        if annotator.status == AnnotatorStatus.SUSPENDED:
            raise Conflict(detail="reactivate the account first", code="annotator_suspended")
        annotator.tier, annotator.tier_changed_at = Tier.RETRAIN, now
        vigilance.issue(annotator, WarningKind.RETRAIN, score_percent=_percent(annotator.reliability))
    elif action == "suspend":
        annotator.status, annotator.tier, annotator.tier_changed_at = AnnotatorStatus.SUSPENDED, Tier.SUSPENDED, now
        annotator.suspended_reason = "team"
        vigilance.issue(annotator, WarningKind.SUSPENDED, reason="team")
    elif action == "reactivate":
        if annotator.status != AnnotatorStatus.SUSPENDED:
            raise Conflict(detail="account is not suspended", code="annotator_active")
        # Nouveau départ : le score repart du calibrage, sur les avis donnés après la réactivation.
        annotator.status, annotator.tier, annotator.suspended_reason = AnnotatorStatus.ACTIVE, Tier.CALIBRATING, ""
        annotator.reliability, annotator.judged_count = None, 0
        annotator.window_start = annotator.tier_changed_at = now
    elif action in ("grant_validator", "revoke_validator"):
        annotator.is_validator = action == "grant_validator"
    else:
        raise ValidationFailed(errors={"action": [{"code": "invalid_choice", "message": action}]})
    annotator.save()
    audit.record(
        actor=actor,
        action="annotation.status",
        target_type="annotator",
        target_id=annotator.pk,
        before=before,
        after={
            "action": action,
            "status": annotator.status,
            "tier": annotator.tier,
            "is_validator": annotator.is_validator,
        },
        reason=reason,
        request=request,
    )
    return annotator


@transaction.atomic
def add_adjustment(*, annotator_id: Any, cents: int, reason: str, actor: Any, request: Any = None) -> PayrollAdjustment:
    """Régularisation appliquée au prochain relevé (montants figés : jamais de modification rétroactive)."""
    annotator = get_annotator(annotator_id)
    if cents == 0 or abs(cents) > payroll.cap_cents():
        raise ValidationFailed(errors={"cents": [{"code": "invalid", "message": "non-zero, within the weekly cap"}]})
    adjustment = PayrollAdjustment.objects.create(annotator=annotator, cents=cents, reason=reason, created_by=actor)
    audit.record(
        actor=actor,
        action="annotation.adjustment",
        target_type="annotator",
        target_id=annotator.pk,
        after={"cents": cents},
        reason=reason,
        request=request,
    )
    return adjustment


# ───────────────────────── Paie ─────────────────────────


def _active_payment(statement: PayrollStatement) -> PayrollPayment | None:
    return next((p for p in statement.payments.all() if p.cancelled_at is None), None)


def statement_row(statement: PayrollStatement) -> dict[str, Any]:
    payment = _active_payment(statement)
    return {
        **payroll.statement_out(statement),
        "id": statement.pk,
        "over_cap": statement.over_cap,
        "payout_changed": statement.payout_changed,
        "payment": None
        if payment is None
        else {
            "reference": payment.reference,
            "paid_on": payment.paid_on,
            "recorded_at": payment.created_at,
            "recorded_by": payment.recorded_by.email,
        },
        "cancelled_payments": sum(1 for p in statement.payments.all() if p.cancelled_at is not None),
    }


def payroll_rows(*, week_start: date, status: str | None) -> QuerySet[PayrollStatement]:
    queryset = (
        PayrollStatement.objects.filter(week_start=week_start)
        .select_related("annotator__user__profile")
        .prefetch_related("payments__recorded_by")
    )
    if status:
        queryset = queryset.filter(status=status)
    return queryset.order_by("-total_cents", "id")


def payroll_summary(week_start: date) -> dict[str, Any]:
    rows = list(PayrollStatement.objects.filter(week_start=week_start).values_list("status", "total_cents"))
    counts = Counter(status for status, _ in rows)
    report = PayrollReport.objects.filter(week_start=week_start).first()
    return {
        "week_start": week_start,
        "week_end": week_start + timedelta(days=6),
        "to_pay_cents": sum(c for s, c in rows if s == StatementStatus.TO_PAY),
        "paid_cents": sum(c for s, c in rows if s == StatementStatus.PAID),
        "counts": {status: counts.get(status, 0) for status in StatementStatus.values},
        "report_sent_at": report.sent_at if report is not None else None,
    }


def payroll_row(statement: PayrollStatement) -> dict[str, Any]:
    annotator = statement.annotator
    return {
        **statement_row(statement),
        "annotator": {"id": annotator.pk, "name": display_name(annotator), "country": annotator.country},
        "payout": _payout_summary(annotator),
    }


def create_proof_upload(*, actor: Any, content_type: str, size: int) -> tuple[Upload, storage.PresignedUpload]:
    extension = PROOF_TYPES.get(content_type)
    errors: dict[str, list[dict[str, str]]] = {}
    if extension is None:
        errors["content_type"] = [{"code": "invalid_choice", "message": "JPEG, PNG or WebP"}]
    if not 0 < size <= PROOF_MAX_BYTES:
        errors["size"] = [{"code": "invalid", "message": "5 MB at most"}]
    if errors:
        raise ValidationFailed(errors=errors)
    key = storage.build_key(prefix="payment_proof_upload", owner_id=None, extension=str(extension))
    ticket = storage.presign_upload(key=key, content_type=content_type, size=size)
    upload = Upload.objects.create(
        user=actor,
        kind=UploadKind.PAYMENT_PROOF,
        storage_key=key,
        content_type=content_type,
        size=size,
        expires_at=ticket.expires_at,
    )
    return upload, ticket


def _clean_proof(raw: bytes) -> bytes:
    """Type réel vérifié (pas l'extension), image ré-encodée en JPEG sans métadonnées."""
    try:
        with Image.open(io.BytesIO(raw)) as probe:
            if probe.format not in PROOF_FORMATS:
                raise ValidationFailed(errors={"proof": [{"code": "invalid", "message": "JPEG, PNG or WebP"}]})
            probe.verify()
        with Image.open(io.BytesIO(raw)) as image:
            image.thumbnail((2400, 2400))
            output = io.BytesIO()
            image.convert("RGB").save(output, format="JPEG", quality=85)  # sans exif ni métadonnées
            return output.getvalue()
    except (UnidentifiedImageError, OSError, Image.DecompressionBombError) as exc:
        raise ValidationFailed(errors={"proof": [{"code": "invalid", "message": "unreadable image"}]}) from exc


@dataclass(frozen=True, slots=True)
class MarkPaid:
    statement_id: Any
    reference: str
    paid_on: date
    upload_id: Any


def mark_paid(*, data: MarkPaid, actor: Any, request: Any = None) -> PayrollStatement:
    upload = Upload.objects.filter(
        pk=data.upload_id, user=actor, kind=UploadKind.PAYMENT_PROOF, status=UploadStatus.PENDING
    ).first()
    if upload is None:
        raise ValidationFailed(errors={"upload_id": [{"code": "not_found", "message": "unknown proof upload"}]})
    if data.paid_on > timezone.localdate():
        raise ValidationFailed(errors={"paid_on": [{"code": "invalid", "message": "cannot be in the future"}]})
    try:
        raw = storage.read_bytes(key=upload.storage_key, max_bytes=PROOF_MAX_BYTES + 1)
    except Exception as exc:  # objet absent : le téléversement n'a pas eu lieu
        raise ValidationFailed(errors={"upload_id": [{"code": "not_uploaded", "message": "file missing"}]}) from exc
    if len(raw) > PROOF_MAX_BYTES:
        raise ValidationFailed(errors={"proof": [{"code": "too_large", "message": "5 MB at most"}]})
    clean = _clean_proof(raw)
    key = storage.build_key(prefix="payment_proof", owner_id=None, extension="jpg")
    storage.put_bytes(key=key, data=clean, content_type="image/jpeg")

    try:
        with transaction.atomic():
            statement = PayrollStatement.objects.select_for_update().filter(pk=data.statement_id).first()
            if statement is None:
                raise NotFound()
            if statement.status != StatementStatus.TO_PAY:
                raise Conflict(detail="only a statement to pay can be marked paid", code="statement_not_payable")
            PayrollPayment.objects.create(
                statement=statement, reference=data.reference, paid_on=data.paid_on, proof_key=key, recorded_by=actor
            )
            statement.status = StatementStatus.PAID
            statement.save(update_fields=["status", "updated_at"])
            upload.status = UploadStatus.READY  # preuve consommée : jamais réutilisée
            upload.save(update_fields=["status", "updated_at"])
            audit.record(
                actor=actor,
                action="annotation.payroll.mark_paid",
                target_type="payroll_statement",
                target_id=statement.pk,
                after={
                    "reference": data.reference,
                    "paid_on": data.paid_on.isoformat(),
                    "cents": statement.total_cents,
                },
                request=request,
            )
    except IntegrityError as exc:
        storage.delete(key=key)
        raise Conflict(detail="this reference is already used", code="payment_reference_used") from exc
    except Exception:
        storage.delete(key=key)
        raise
    storage.delete(key=upload.storage_key)
    return statement


@transaction.atomic
def cancel_paid(*, statement_id: Any, reason: str, actor: Any, request: Any = None) -> PayrollStatement:
    """L'enregistrement et sa preuve restent dans l'historique ; le relevé redevient à payer."""
    statement = PayrollStatement.objects.select_for_update().filter(pk=statement_id).first()
    if statement is None:
        raise NotFound()
    payment = statement.payments.filter(cancelled_at__isnull=True).first()
    if statement.status != StatementStatus.PAID or payment is None:
        raise Conflict(detail="statement is not paid", code="statement_not_paid")
    payment.cancelled_at, payment.cancelled_by, payment.cancel_reason = timezone.now(), actor, reason
    payment.save(update_fields=["cancelled_at", "cancelled_by", "cancel_reason", "updated_at"])
    statement.status = StatementStatus.TO_PAY
    statement.save(update_fields=["status", "updated_at"])
    audit.record(
        actor=actor,
        action="annotation.payroll.cancel_paid",
        target_type="payroll_statement",
        target_id=statement.pk,
        before={"reference": payment.reference},
        reason=reason,
        request=request,
    )
    return statement


def proof_url(*, statement_id: Any, actor: Any, request: Any = None) -> str:
    payment = PayrollPayment.objects.filter(statement_id=statement_id).order_by("cancelled_at", "-created_at").first()
    if payment is None:
        raise NotFound()
    audit.record(
        actor=actor,
        action="annotation.payroll.view_proof",
        target_type="payroll_statement",
        target_id=statement_id,
        request=request,
    )
    return storage.presign_download(key=payment.proof_key, ttl=120)


def resend_report(*, week_start: date, actor: Any, request: Any = None) -> bool:
    sent = payroll.send_payroll_report(week_start=week_start, force=True)
    audit.record(
        actor=actor,
        action="annotation.payroll.resend_report",
        target_type="payroll_report",
        target_id=week_start.isoformat(),
        after={"sent": sent},
        request=request,
    )
    return sent


def statement_detail(statement_id: Any) -> PayrollStatement:
    statement = (
        PayrollStatement.objects.select_related("annotator__user__profile")
        .prefetch_related("payments__recorded_by")
        .filter(pk=statement_id)
        .first()
    )
    if statement is None:
        raise NotFound()
    return statement


def default_week() -> date:
    return payroll.last_closed_week()
