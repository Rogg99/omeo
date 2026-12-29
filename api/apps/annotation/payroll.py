"""
Rémunération hebdomadaire des annotateurs (F15, lot 7).

    PUT payout-method ─► code SMS ─► POST verify ─► profil vérifié (obligatoire pour annoter)
    close_payroll_week (chaque heure) ─► PayrollStatement figé, semaine du lundi au dimanche local
    send_payroll_report (lundi 08:00 Douala) ─► rapport Telegram finance, un par semaine

Omeo ne fait aucun virement et n'est relié à aucun service de paiement : l'équipe paie à la main à
partir du rapport. Montants en centimes de dollar entiers, arrondis au centime inférieur.
"""

from __future__ import annotations

import hashlib
import hmac
import logging
import re
import secrets
from dataclasses import dataclass
from datetime import date, datetime, time, timedelta
from typing import Any, Final
from zoneinfo import ZoneInfo

from django.conf import settings
from django.db import transaction
from django.db.models import Q, QuerySet
from django.utils import timezone

from apps.alerts import telegram
from apps.alerts.models import AlertCategory, Severity
from apps.alerts.services import notify as alert_admins
from apps.annotation.models import (
    Annotator,
    AnnotatorStatus,
    PayoutMethod,
    PayrollAdjustment,
    PayrollReport,
    PayrollStatement,
    StatementStatus,
    Tier,
)
from apps.annotation.motivation import display_name
from apps.core import crypto, sms
from apps.core.errors import ApiError, ValidationFailed
from apps.core.localtime import user_zone
from apps.foodscan.models import ScanReview

logger = logging.getLogger(__name__)

PAID_TIERS: Final = (Tier.GOOD, Tier.WATCH)
CODE_TTL: Final = timedelta(minutes=10)
CODE_MAX_ATTEMPTS: Final = 5
CODES_PER_DAY: Final = 5
PHONE_RE: Final = re.compile(r"^\+[1-9]\d{7,14}$")
DOUALA: Final = "Africa/Douala"


def _setting(name: str, default: Any) -> Any:
    return getattr(settings, name, default)


def rate_cents() -> int:
    return int(_setting("ANNOTATION_PAYROLL_RATE_CENTS", 2))


def min_payout_cents() -> int:
    return int(_setting("ANNOTATION_PAYROLL_MIN_PAYOUT_CENTS", 100))


def cap_cents() -> int:
    return int(_setting("ANNOTATION_PAYROLL_WEEKLY_CAP_CENTS", 5000))


def operators_for(country: str) -> list[str]:
    table: dict[str, list[str]] = _setting("ANNOTATION_PAYOUT_OPERATORS", {})
    return list(table.get(country, []))


# ───────────────────────── Profil de paiement ─────────────────────────


class PayoutMethodRequired(ApiError):
    status_code = 403
    code = "payout_method_required"
    title = "Profil de paiement à compléter"


class InvalidCode(ApiError):
    status_code = 400
    code = "invalid_code"
    title = "Code invalide ou expiré"


class TooManyCodes(ApiError):
    status_code = 429
    code = "too_many_codes"
    title = "Trop de codes envoyés aujourd'hui"


def _hash(code: str) -> str:
    return hashlib.sha256(code.encode()).hexdigest()


def _clear(token: str) -> str:
    return crypto.decrypt(token) if token else ""


def is_ready(annotator: Annotator) -> bool:
    method = PayoutMethod.objects.filter(annotator=annotator).first()
    return method is not None and method.verified_at is not None


def require_payout(annotator: Annotator) -> None:
    if not is_ready(annotator):
        raise PayoutMethodRequired()


def mask(phone: str) -> str:
    """« +237 ••• ••• 412 » : assez pour reconnaître son numéro, jamais en entier."""
    return f"{phone[:4]} ••• ••• {phone[-3:]}" if len(phone) > 7 else "•••"


def payout_out(annotator: Annotator) -> dict[str, Any]:
    method = PayoutMethod.objects.filter(annotator=annotator).first()
    base: dict[str, Any] = {"operators": operators_for(annotator.country), "country": annotator.country}
    if method is None:
        return {
            **base,
            "operator": None,
            "phone_masked": None,
            "holder_name": None,
            "legal_name": None,
            "verified": False,
            "pending_verification": False,
        }
    return {
        **base,
        "operator": method.operator or None,
        "phone_masked": mask(_clear(method.phone)) if method.phone else None,
        "holder_name": _clear(method.holder_name) or None,
        "legal_name": _clear(method.legal_name) or None,
        "verified": method.verified_at is not None,
        "pending_verification": bool(method.code_hash),
    }


def _send_code(method: PayoutMethod, phone: str) -> None:
    today = timezone.localdate()
    if method.codes_sent_on != today:
        method.codes_sent_on, method.codes_sent = today, 0
    if method.codes_sent >= CODES_PER_DAY:
        raise TooManyCodes()
    code = f"{secrets.randbelow(10**6):06d}"
    method.code_hash, method.code_expires_at, method.code_attempts = _hash(code), timezone.now() + CODE_TTL, 0
    method.codes_sent += 1
    method.save()
    # Après l'écriture : un échec d'envoi annule tout (503), rien n'est gardé.
    sms.send(phone=phone, text=f"Omeo : votre code de vérification est {code}. Il expire dans 10 minutes.")


@transaction.atomic
def set_payout_method(
    *, annotator: Annotator, operator: str, phone: str, holder_name: str, legal_name: str, owner_confirmed: bool
) -> dict[str, Any]:
    """Noms appliqués tout de suite ; un nouveau numéro ou opérateur attend le code SMS."""
    errors: dict[str, list[dict[str, str]]] = {}
    current = PayoutMethod.objects.filter(annotator=annotator, verified_at__isnull=False).first()
    if not phone.strip() and current is not None:
        phone = _clear(current.phone)  # modification des noms ou de l'opérateur : numéro vérifié gardé
    if operator not in operators_for(annotator.country):
        errors["operator"] = [{"code": "invalid_choice", "message": "operator not available in this country"}]
    phone = re.sub(r"[\s.\-()]", "", phone)
    if not PHONE_RE.match(phone):
        errors["phone"] = [{"code": "invalid", "message": "international format required (+237…)"}]
    holder_name, legal_name = holder_name.strip(), legal_name.strip()
    for field, value in (("holder_name", holder_name), ("legal_name", legal_name)):
        if not 2 <= len(value) <= 120:
            errors[field] = [{"code": "invalid", "message": "2 to 120 characters"}]
    if not owner_confirmed:
        errors["owner_confirmed"] = [{"code": "required", "message": "the account must belong to you"}]
    if errors:
        raise ValidationFailed(errors=errors)

    method, _ = PayoutMethod.objects.select_for_update().get_or_create(annotator=annotator)
    method.holder_name, method.legal_name = crypto.encrypt(holder_name), crypto.encrypt(legal_name)
    method.owner_confirmed = True
    same = method.verified_at is not None and method.operator == operator and _clear(method.phone) == phone
    if same:
        method.pending_operator, method.pending_phone, method.code_hash = "", "", ""
        method.save()
    else:
        method.pending_operator, method.pending_phone = operator, crypto.encrypt(phone)
        _send_code(method, phone)
    return payout_out(annotator)


@transaction.atomic
def resend_code(*, annotator: Annotator) -> dict[str, Any]:
    method = PayoutMethod.objects.select_for_update().filter(annotator=annotator).first()
    if method is None or not method.pending_phone:
        raise InvalidCode()
    _send_code(method, _clear(method.pending_phone))
    return payout_out(annotator)


def verify_code(*, annotator: Annotator, code: str) -> dict[str, Any]:
    with transaction.atomic():
        method = PayoutMethod.objects.select_for_update().filter(annotator=annotator).first()
        if method is None or not method.code_hash or method.code_expires_at is None:
            raise InvalidCode()
        if method.code_expires_at < timezone.now() or method.code_attempts >= CODE_MAX_ATTEMPTS:
            method.code_hash = ""
            method.save(update_fields=["code_hash", "updated_at"])
            failure = InvalidCode()
        elif not hmac.compare_digest(method.code_hash, _hash(code.strip())):
            method.code_attempts += 1
            method.save(update_fields=["code_attempts", "updated_at"])
            failure = InvalidCode()
        else:
            failure = None
            now = timezone.now()
            if method.verified_at is not None:
                method.changed_at = now  # « ⚠️ coordonnées modifiées cette semaine »
            method.operator, method.phone = method.pending_operator, method.pending_phone
            method.phone_last4 = _clear(method.phone)[-4:]
            method.pending_operator, method.pending_phone, method.code_hash = "", "", ""
            method.verified_at = now
            method.save()
    if failure is not None:
        raise failure  # hors de la transaction : le compteur d'essais reste écrit
    return payout_out(annotator)


# ───────────────────────── Semaine et retours corrects ─────────────────────────


def week_bounds(annotator: Annotator, week_start: date) -> tuple[datetime, datetime]:
    zone = user_zone(annotator.user)
    start = datetime.combine(week_start, time.min, tzinfo=zone)
    return start, start + timedelta(days=7)


def current_week_start(annotator: Annotator, now: datetime | None = None) -> date:
    today = (now or timezone.now()).astimezone(user_zone(annotator.user)).date()
    return today - timedelta(days=today.weekday())


def _judged(annotator: Annotator, start: datetime, end: datetime) -> QuerySet[ScanReview]:
    return ScanReview.objects.filter(
        user_id=annotator.user_id,
        source=ScanReview.Source.ANNOTATION,
        judged_at__gte=start,
        judged_at__lt=end,
    )


def payable(queryset: QuerySet[ScanReview]) -> QuerySet[ScanReview]:
    """Corrects, donnés en 🟢 ou 🟡, pas trop rapides ; « je ne sais pas » n'est jamais jugé."""
    minimum = int(_setting("ANNOTATION_MIN_REVIEW_MS", 2000))
    return queryset.filter(is_correct=True, reviewer_tier__in=PAID_TIERS).filter(
        Q(duration_ms__isnull=True) | Q(duration_ms__gte=minimum)
    )


@dataclass(frozen=True, slots=True)
class WeekCounts:
    correct: int
    pending: int
    not_counted: int


def week_counts(annotator: Annotator, week_start: date) -> WeekCounts:
    start, end = week_bounds(annotator, week_start)
    judged = _judged(annotator, start, end)
    correct = payable(judged).count()
    pending = (
        ScanReview.objects.filter(
            user_id=annotator.user_id, source=ScanReview.Source.ANNOTATION, is_correct__isnull=True
        )
        .exclude(verdict=ScanReview.Verdict.SKIP)
        .count()
    )
    return WeekCounts(correct=correct, pending=pending, not_counted=judged.count() - correct)


# ───────────────────────── Clôture ─────────────────────────


def _status(annotator: Annotator, total: int) -> tuple[str, int]:
    """Statut et montant reporté : gelé (suspendu), sous le minimum (cumulé), vide ou à payer."""
    if annotator.status == AnnotatorStatus.SUSPENDED:
        return StatementStatus.FROZEN, 0
    if total == 0:
        return StatementStatus.EMPTY, 0
    if total < min_payout_cents():
        return StatementStatus.BELOW_MINIMUM, total
    return StatementStatus.TO_PAY, 0


@transaction.atomic
def close_week(annotator: Annotator, week_start: date) -> PayrollStatement:
    """Idempotent : un relevé déjà figé est renvoyé tel quel."""
    existing = PayrollStatement.objects.filter(annotator=annotator, week_start=week_start).first()
    if existing is not None:
        return existing
    previous = (
        PayrollStatement.objects.filter(annotator=annotator, week_start__lt=week_start).order_by("-week_start").first()
    )
    start, end = week_bounds(annotator, week_start)
    correct = payable(_judged(annotator, start, end)).count()
    earned = correct * rate_cents()
    carried = previous.carry_out_cents if previous is not None else 0
    pending = list(PayrollAdjustment.objects.select_for_update().filter(annotator=annotator, statement__isnull=True))
    adjustment = sum(a.cents for a in pending)
    total = earned + carried + adjustment
    remainder = min(total, 0)  # retrait plus grand que le gain : le reste passe au relevé suivant
    total = max(total, 0)
    status, carry_out = _status(annotator, total)
    method = PayoutMethod.objects.filter(annotator=annotator).first()
    statement = PayrollStatement.objects.create(
        annotator=annotator,
        week_start=week_start,
        correct_count=correct,
        earned_cents=earned,
        carried_in_cents=carried,
        adjustment_cents=adjustment,
        total_cents=total,
        carry_out_cents=carry_out,
        status=status,
        over_cap=total > cap_cents(),
        payout_changed=bool(method and method.changed_at and start <= method.changed_at < end),
    )
    PayrollAdjustment.objects.filter(pk__in=[a.pk for a in pending]).update(statement=statement)
    if remainder and pending:
        PayrollAdjustment.objects.create(
            annotator=annotator,
            cents=remainder,
            reason=f"Report de la régularisation du relevé du {week_start:%d/%m/%Y}",
            created_by=pending[-1].created_by,
        )
    if statement.over_cap or (status == StatementStatus.FROZEN and total):
        reason = "au-dessus du plafond" if statement.over_cap else "gelé (compte suspendu)"
        alert_admins(
            category=AlertCategory.FINANCE,
            severity=Severity.MEDIUM,
            text=f"💰 Relevé {reason} : {_usd(total)} · semaine du {week_start:%d/%m} · id {annotator.pk}",
            dedup_key=f"annotation-statement:{statement.pk}",
        )
    return statement


def close_payroll_week(now: datetime | None = None) -> int:
    """Chaque heure : clôt la semaine écoulée de chaque annotateur dont le lundi local est commencé."""
    created = 0
    for annotator in Annotator.objects.select_related("user__profile").iterator():
        week = current_week_start(annotator, now) - timedelta(days=7)
        if annotator.created_at.astimezone(user_zone(annotator.user)).date() >= week + timedelta(days=7):
            continue  # arrivé après cette semaine : rien à clore
        if not PayrollStatement.objects.filter(annotator=annotator, week_start=week).exists():
            close_week(annotator, week)
            created += 1
    return created


# ───────────────────────── Côté annotateur ─────────────────────────


def _usd(cents: int) -> str:
    return f"{cents // 100},{cents % 100:02d} USD"


def statement_out(statement: PayrollStatement) -> dict[str, Any]:
    return {
        "week_start": statement.week_start,
        "week_end": statement.week_start + timedelta(days=6),
        "correct_count": statement.correct_count,
        "earned_cents": statement.earned_cents,
        "carried_in_cents": statement.carried_in_cents,
        "adjustment_cents": statement.adjustment_cents,
        "total_cents": statement.total_cents,
        "status": statement.status,
    }


def payroll_out(annotator: Annotator) -> dict[str, Any]:
    week = current_week_start(annotator)
    counts = week_counts(annotator, week)
    last = PayrollStatement.objects.filter(annotator=annotator).order_by("-week_start").first()
    carried = last.carry_out_cents if last is not None else 0
    statements = PayrollStatement.objects.filter(annotator=annotator).order_by("-week_start")[:12]
    return {
        "currency": "USD",
        "rate_cents": rate_cents(),
        "min_payout_cents": min_payout_cents(),
        "week": {
            "start": week,
            "end": week + timedelta(days=6),
            "correct": counts.correct,
            "pending": counts.pending,
            "not_counted": counts.not_counted,
            "earned_cents": counts.correct * rate_cents(),
        },
        "carried_cents": carried,
        "statements": [statement_out(s) for s in statements],
    }


# ───────────────────────── Rapport Telegram ─────────────────────────


def _finance_chats() -> list[str]:
    allowed = list(settings.TELEGRAM_CHAT_IDS)
    finance = [c for c in _setting("TELEGRAM_FINANCE_CHAT_IDS", []) if c in allowed]
    return finance or allowed


def _account_line(statement: PayrollStatement, index: int | None = None) -> str:
    annotator = statement.annotator
    head = f"{index}. " if index is not None else "- "
    line = (
        f"{head}{telegram.esc(display_name(annotator))} ({annotator.country}) · "
        f"{statement.correct_count} retours corrects · {_usd(statement.total_cents)}"
    )
    if statement.status == StatementStatus.TO_PAY:
        method = PayoutMethod.objects.filter(annotator=annotator).first()
        if method is not None and method.verified_at is not None:
            line += (
                f"\n   📱 Mobile money · {telegram.esc(method.operator)} · {telegram.esc(_clear(method.phone))}"
                f" · titulaire : {telegram.esc(_clear(method.holder_name))}"
            )
        else:
            line += "\n   ⚠️ profil de paiement non vérifié"
        if statement.payout_changed:
            line += "\n   ⚠️ coordonnées modifiées cette semaine"
        if statement.over_cap:
            line += "\n   🔎 au-dessus du plafond : examen manuel avant paiement"
    elif statement.status == StatementStatus.BELOW_MINIMUM:
        line += f" (cumul {_usd(statement.carry_out_cents)})"
    elif statement.status == StatementStatus.FROZEN:
        line += " · compte suspendu"
    return line


def _unpaid_before(week_start: date) -> list[PayrollStatement]:
    return list(
        PayrollStatement.objects.filter(week_start__lt=week_start, status=StatementStatus.TO_PAY)
        .select_related("annotator__user__profile")
        .order_by("week_start")
    )


def _unpaid_line(statement: PayrollStatement) -> str:
    return (
        f"- {telegram.esc(display_name(statement.annotator))} ({statement.annotator.country}) · "
        f"semaine du {statement.week_start:%d/%m} · {_usd(statement.total_cents)}"
    )


def build_report(week_start: date) -> list[str]:
    """Messages du rapport, en lots de ANNOTATION_PAYROLL_REPORT_CHUNK comptes, numérotés."""
    rows = list(
        PayrollStatement.objects.filter(week_start=week_start)
        .select_related("annotator__user__profile")
        .order_by("-total_cents", "annotator__created_at")
    )
    groups = {status: [r for r in rows if r.status == status] for status in StatementStatus.values}
    to_pay = groups[StatementStatus.TO_PAY]
    total = sum(r.total_cents for r in to_pay)
    end = week_start + timedelta(days=6)
    header = (
        f"💰 <b>Paie annotateurs — semaine du {week_start:%d/%m} au {end:%d/%m/%Y}</b>\n"
        f"Total à payer : {_usd(total)} · {len(to_pay)} comptes à payer · "
        f"{len(groups[StatementStatus.BELOW_MINIMUM])} sous le minimum · {len(groups[StatementStatus.FROZEN])} gelé(s)"
    )
    sections: list[tuple[str, list[str]]] = [
        ("À PAYER", [_account_line(r, i) for i, r in enumerate(to_pay, 1)]),
        ("SOUS LE MINIMUM (cumulé sur la semaine suivante)", [_account_line(r) for r in groups["below_minimum"]]),
        ("GELÉS (ne pas payer)", [_account_line(r) for r in groups[StatementStatus.FROZEN]]),
        ("SANS RETOUR CETTE SEMAINE", [_account_line(r) for r in groups[StatementStatus.EMPTY]]),
        ("SEMAINES PRÉCÉDENTES NON MARQUÉES PAYÉES", [_unpaid_line(r) for r in _unpaid_before(week_start)]),
    ]
    chunk = int(_setting("ANNOTATION_PAYROLL_REPORT_CHUNK", 30))
    blocks: list[list[str]] = [[]]
    count = 0
    for title, lines in sections:
        if not lines:
            continue
        blocks[-1].append(f"\n<b>{title}</b>")
        for line in lines:
            if count and count % chunk == 0:
                blocks.append([f"\n<b>{title} (suite)</b>"])
            blocks[-1].append(line)
            count += 1
    if not rows:
        blocks[-1].append("\nAucun compte annotateur.")
    pages = len(blocks)
    return [
        "\n".join([f"{header} · {n}/{pages}" if pages > 1 else header, *block]) for n, block in enumerate(blocks, 1)
    ]


def last_closed_week(now: datetime | None = None) -> date:
    today = (now or timezone.now()).astimezone(ZoneInfo(DOUALA)).date()
    return today - timedelta(days=today.weekday() + 7)


def send_payroll_report(now: datetime | None = None, *, week_start: date | None = None, force: bool = False) -> bool:
    """
    Lundi 08:00 à Douala : rapport de la semaine écoulée, un seul par semaine. `force` : renvoi manuel
    depuis l'admin (F16). Telegram absent : rien n'est envoyé.
    """
    now = now or timezone.now()
    week_start = week_start or last_closed_week(now)
    close_payroll_week(now)
    with transaction.atomic():
        report, _ = PayrollReport.objects.select_for_update().get_or_create(week_start=week_start)
        if (report.sent_at is not None and not force) or not telegram.is_configured():
            return False
        messages = build_report(week_start)
        # Les numéros partent en clair vers la conversation finance (nécessaires au transfert) ;
        # ils ne sont écrits nulle part ailleurs : pas d'AdminAlert, pas de journal.
        for text in messages:
            telegram.send(text, chat_ids=_finance_chats())
        report.sent_at, report.messages = timezone.now(), len(messages)
        report.save(update_fields=["sent_at", "messages", "updated_at"])
    return True
