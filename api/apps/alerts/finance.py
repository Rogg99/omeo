"""Rapport financier quotidien : chiffres de la journée UTC, regroupés par devise, jamais convertis."""

from __future__ import annotations

from collections import defaultdict
from dataclasses import dataclass, field
from datetime import date, datetime, time, timedelta
from typing import Any

from django.db.models import Count, F, Q, QuerySet, Sum

from apps.alerts.services import SEPARATOR, admin_url
from apps.alerts.telegram import esc
from apps.billing.models import (
    Channel,
    Interval,
    Payment,
    PaymentStatus,
    PromoRedemption,
    Refund,
    Subscription,
    SubscriptionStatus,
    Trial,
)

# Un paiement remboursé plus tard a bien été encaissé le jour où il a été payé.
COLLECTED_STATUSES = (PaymentStatus.SUCCEEDED, PaymentStatus.REFUNDED)
PAYING_STATUSES = (SubscriptionStatus.ACTIVE, SubscriptionStatus.GRACE, SubscriptionStatus.CANCELED)
CHANNEL_LABELS: dict[str, str] = {
    Channel.GOOGLE_PLAY: "Google Play",
    Channel.APP_STORE: "App Store",
    Channel.WEB: "Web",
    Channel.GRANT: "Offert",
}

Amounts = dict[str, int]  # devise -> centimes


@dataclass
class FinanceReport:
    day: date
    collected: Amounts = field(default_factory=dict)
    collected_week_ago: Amounts = field(default_factory=dict)
    collected_by_channel: dict[str, Amounts] = field(default_factory=dict)
    payments_count: int = 0
    refunded: Amounts = field(default_factory=dict)
    refunds_count: int = 0
    failed_count: int = 0
    new_subscriptions: int = 0
    trials_started: int = 0
    canceled: int = 0
    expired: int = 0
    in_grace: int = 0
    paying: int = 0
    month_to_date: Amounts = field(default_factory=dict)
    mrr: Amounts = field(default_factory=dict)
    promo_redemptions: int = 0


def _sum_by_currency(queryset: QuerySet[Any], amount_field: str, currency_field: str) -> Amounts:
    rows = queryset.values(currency_field).annotate(total=Sum(amount_field))
    return {row[currency_field]: row["total"] or 0 for row in rows}


def build_report(now: datetime) -> FinanceReport:
    """Chiffres du jour UTC de `now`, de minuit jusqu'à `now`."""
    start = datetime.combine(now.date(), time.min, tzinfo=now.tzinfo)
    window = Q(paid_at__gte=start, paid_at__lt=now)
    week_ago = Q(paid_at__gte=start - timedelta(days=7), paid_at__lt=now - timedelta(days=7))
    collected = Payment.objects.filter(status__in=COLLECTED_STATUSES)
    report = FinanceReport(day=now.date())

    report.collected = _sum_by_currency(collected.filter(window), "amount_cents", "currency")
    report.collected_week_ago = _sum_by_currency(collected.filter(week_ago), "amount_cents", "currency")
    report.payments_count = collected.filter(window).count()
    by_channel: dict[str, Amounts] = defaultdict(dict)
    for row in collected.filter(window).values("channel", "currency").annotate(total=Sum("amount_cents")):
        by_channel[row["channel"]][row["currency"]] = row["total"] or 0
    report.collected_by_channel = dict(by_channel)
    report.failed_count = Payment.objects.filter(window, status=PaymentStatus.FAILED).count()

    refunds = Refund.objects.filter(created_at__gte=start, created_at__lt=now)
    report.refunded = _sum_by_currency(refunds, "amount_cents", "payment__currency")
    report.refunds_count = refunds.count()

    paid_subscriptions = Subscription.objects.exclude(channel=Channel.GRANT)
    today = Q(updated_at__gte=start, updated_at__lt=now)
    report.new_subscriptions = (
        paid_subscriptions.filter(created_at__gte=start, created_at__lt=now)
        .exclude(status=SubscriptionStatus.TRIAL)
        .count()
    )
    report.trials_started = Trial.objects.filter(starts_at__gte=start, starts_at__lt=now).count()
    report.canceled = paid_subscriptions.filter(today, status=SubscriptionStatus.CANCELED).count()
    report.expired = paid_subscriptions.filter(today, status=SubscriptionStatus.EXPIRED).count()
    paying = paid_subscriptions.filter(status__in=PAYING_STATUSES, current_period_end__gt=now)
    report.in_grace = paying.filter(status=SubscriptionStatus.GRACE).count()
    report.paying = paying.count()

    month_start = start.replace(day=1)
    report.month_to_date = _sum_by_currency(
        collected.filter(paid_at__gte=month_start, paid_at__lt=now), "amount_cents", "currency"
    )
    # MRR : abonnements qui se renouvellent, prix du forfait ramené au mois.
    mrr: Amounts = defaultdict(int)
    renewing = paying.exclude(status=SubscriptionStatus.CANCELED).filter(auto_renew=True)
    rows = renewing.values(currency=F("plan__currency"), interval=F("plan__interval")).annotate(
        total=Sum("plan__price_cents"), n=Count("id")
    )
    for row in rows:
        if row["interval"] == Interval.MONTH:
            mrr[row["currency"]] += row["total"] or 0
        elif row["interval"] == Interval.YEAR:
            mrr[row["currency"]] += round((row["total"] or 0) / 12)
    report.mrr = dict(mrr)
    report.promo_redemptions = PromoRedemption.objects.filter(created_at__gte=start, created_at__lt=now).count()
    return report


def money(cents: int) -> str:
    """41230 -> « 412,30 » ; espace fine insécable pour les milliers."""
    units, rest = divmod(abs(cents), 100)
    sign = "-" if cents < 0 else ""
    return f"{sign}{units:,}".replace(",", " ") + f",{rest:02d}"


def amounts(values: Amounts) -> str:
    if not values:
        return "0"
    return " · ".join(f"{money(cents)} {esc(currency)}" for currency, cents in sorted(values.items()))


def trend(today: int, before: int) -> str:
    if before == 0:
        return "nouveau" if today else "="
    change = round((today - before) * 100 / before)
    if change == 0:
        return "="
    return f"{'▲' if change > 0 else '▼'} {abs(change)} %"


def render_report(report: FinanceReport) -> str:
    lines = [f"📊 <b>Rapport financier · {report.day.strftime('%d/%m/%Y')}</b>", SEPARATOR]
    lines.append(f"💰 <b>Encaissé</b> : {amounts(report.collected)} ({report.payments_count} paiements)")
    for currency, cents in sorted(report.collected.items()):
        before = report.collected_week_ago.get(currency, 0)
        lines.append(f"   {esc(currency)} vs J-7 : {trend(cents, before)}")
    for channel, values in sorted(report.collected_by_channel.items()):
        lines.append(f"   {esc(CHANNEL_LABELS.get(channel, channel))} : {amounts(values)}")
    lines.append(f"↩️ <b>Remboursé</b> : {amounts(report.refunded)} ({report.refunds_count})")
    lines.append(f"❌ <b>Paiements échoués</b> : {report.failed_count}")
    lines += [
        "",
        "👥 <b>Abonnements</b>",
        f"   Nouveaux : {report.new_subscriptions} · Essais démarrés : {report.trials_started}",
        f"   Résiliés : {report.canceled} · Expirés : {report.expired} · En grâce : {report.in_grace}",
        f"   Payants en cours : {report.paying}",
        "",
        f"📈 <b>Mois en cours</b> : {amounts(report.month_to_date)}",
        f"🔁 <b>MRR estimé</b> : {amounts(report.mrr)}",
        f"🎟️ <b>Codes promo utilisés</b> : {report.promo_redemptions}",
        "",
        f"🔗 {esc(admin_url('/billing'))}",
    ]
    return "\n".join(lines)
