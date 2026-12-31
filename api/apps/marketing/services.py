"""
Moteur marketing : envoi plafonné, attribution, cycle de vie, moments qui marquent, rétention et journal des décisions.

Tout envoi passe par `send` : consentement, pays suspendu, demande de support ouverte, heures calmes marketing et
plafonds par canal y sont contrôlés, puis la notification part par `notifications.notify` (dédoublonnée).
"""

from __future__ import annotations

import logging
import secrets
from datetime import date, datetime, timedelta
from typing import Any, Final

from django.db import IntegrityError, transaction
from django.db.models import Count, F, Q
from django.utils import timezone

from apps.accounts.models import Referral, ReferralCode, ReferralStatus
from apps.accounts.selectors import latest_consents
from apps.alerts import services as alerts
from apps.billing.models import (
    ENTITLING_STATUSES,
    PromoCode,
    PromoKind,
    Subscription,
    SubscriptionStatus,
)
from apps.billing.services import entitlement_for
from apps.billing.subscriptions import active_subscription, grant_days
from apps.core import settings_store
from apps.core.errors import NotFound, ValidationFailed
from apps.core.localtime import local_now, local_today
from apps.marketing import rules
from apps.marketing.messages import MESSAGES
from apps.marketing.models import (
    Attribution,
    CancelReason,
    CountryFreeze,
    Decision,
    Engagement,
    OfferKind,
    OfferStatus,
    RetentionCase,
    Touch,
    TrackedLink,
)
from apps.meals.models import Analysis, AnalysisStatus, Meal
from apps.notifications.services import notify
from apps.support.models import Ticket, TicketStatus

logger = logging.getLogger(__name__)

# Messages de service (accompagnement) : pas de consentement marketing, mais comptés dans les plafonds.
GUIDANCE: Final = frozenset(
    {
        "first_scan_nudge",
        "trial_recap",
        "weekly_anchor",
        "month_recap",
        "inactive_5",
        "anniversary",
        "surprise",
        "seniority",
        "weekly_card",
        "value_reminder",
        "scan_help",
        "survey",
        "release",
        "moment_eve",
        "moment_recap",
    }
)
# Messages de service stricts : ni plafond ni consentement (paiement, abonnement, réponse à une action de l'usager).
SERVICE: Final = frozenset({"payment_update", "renewal_reminder", "retention_offer"})
DEEPLINKS: Final[dict[str, str]] = {
    "first_scan_nudge": "omeo://meals/camera",
    "trial_recap": "omeo://subscription",
    "progress_locked": "omeo://progress",
    "weekly_anchor": "omeo://progress",
    "referral_invite": "omeo://referral",
    "month_recap": "omeo://programs",
    "inactive_5": "omeo://recipes",
    "inactive_21": "omeo://home",
    "winback_30": "omeo://subscription",
    "winback_90": "omeo://home",
    "anniversary": "omeo://year-review",
    "surprise": "omeo://subscription",
    "seniority": "omeo://rewards",
    "weekly_card": "omeo://weekly-card",
    "value_reminder": "omeo://programs",
    "scan_help": "omeo://help",
    "payment_update": "omeo://subscription",
    "renewal_reminder": "omeo://year-review",
    "retention_offer": "omeo://subscription/offer",
    "survey": "omeo://survey",
}


# ───────────────────────── Textes ─────────────────────────


def message(code: str) -> dict[str, dict[str, str]]:
    """Texte d'un message : le réglage `marketing.messages.<code>` de l'admin complète le défaut, par langue."""
    default = MESSAGES[code]
    override = settings_store.get(f"marketing.messages.{code}", None) or {}
    return {part: {**default[part], **(override.get(part) or {})} for part in ("title", "body")}


# ───────────────────────── Envoi plafonné ─────────────────────────


def _country(user: Any) -> str:
    profile = getattr(user, "profile", None)
    return (getattr(profile, "country", "") or "").upper()


def _first_name(user: Any) -> str:
    profile = getattr(user, "profile", None)
    return getattr(profile, "first_name", "") or ""


def country_frozen(country: str) -> bool:
    return bool(country) and CountryFreeze.objects.filter(country=country, lifted_at__isnull=True).exists()


def marketing_consent(user: Any) -> bool:
    consent = latest_consents(user).get("marketing")
    return bool(consent and consent.granted)


def _sent_in_window(user: Any, channel: str, days: int) -> int:
    return Touch.objects.filter(
        user=user, channel=channel, created_at__gte=timezone.now() - timedelta(days=days)
    ).count()


def _open_support(user: Any) -> bool:
    return Ticket.objects.filter(
        user=user, status__in=[TicketStatus.NEW, TicketStatus.OPEN, TicketStatus.WAITING_USER]
    ).exists()


def blocked_reason(user: Any, code: str, *, channel: str = "push") -> str | None:  # noqa: PLR0911 - un motif par contrôle
    """Pourquoi un message ne peut pas partir maintenant (None : il peut partir)."""
    if code in SERVICE:
        return None
    if code not in GUIDANCE and not marketing_consent(user):
        return "no_consent"
    if country_frozen(_country(user)):
        return "country_frozen"
    if _open_support(user):
        return "open_support"
    if rules.in_marketing_quiet_hours(local_now(user).time()):
        return "quiet_hours"
    limit, days = rules.cap_for(channel, settings_store.get("marketing.caps", None))
    if not rules.may_touch(sent_in_window=_sent_in_window(user, channel, days), limit=limit):
        return "cap_reached"
    return None


def already_sent(user: Any, dedupe_key: str) -> bool:
    return Touch.objects.filter(user=user, dedupe_key=dedupe_key).exists()


def send(
    *,
    user: Any,
    code: str,
    dedupe_key: str,
    params: dict[str, Any] | None = None,
    kind: str = "",
    deeplink: str | None = None,
    title: dict[str, str] | None = None,
    body: dict[str, str] | None = None,
) -> bool:
    """Envoie un message du moteur s'il passe tous les contrôles. Idempotent par `dedupe_key`."""
    if Touch.objects.filter(user=user, dedupe_key=dedupe_key).exists():
        return False
    if blocked_reason(user, code) is not None:
        return False
    text = message(code) if code in MESSAGES else {"title": title or {}, "body": body or {}}
    values = {"first_name": _first_name(user), **(params or {})}
    category = "campaign" if code not in GUIDANCE | SERVICE else ("subscription" if code in SERVICE else "lifecycle")
    try:
        with transaction.atomic():
            Touch.objects.create(user=user, channel="push", kind=kind or code, dedupe_key=dedupe_key)
            notification = notify(
                user=user,
                category=category,
                title=title or text["title"],
                body=body or text["body"],
                params=values,
                deeplink=DEEPLINKS.get(code, "") if deeplink is None else deeplink,
                dedupe_key=f"mkt:{dedupe_key}"[:120],
            )
            if notification is None:
                raise _NotSent
    except (_NotSent, IntegrityError):
        return False
    return True


class _NotSent(Exception):
    """Notification refusée par les préférences : la sollicitation n'est pas comptée."""


# ───────────────────────── Journal des décisions ─────────────────────────


def decide(
    *,
    action: str,
    target_type: str = "",
    target_id: Any = "",
    detail: dict[str, Any] | None = None,
    rejections: int = 0,
) -> Decision:
    """Classe une action selon la politique (§ 6) et la journalise. Le critique attend l'opérateur."""
    level = rules.level_for(action, rejections=rejections)
    decision = Decision.objects.create(
        level=level,
        decider={"simple": "rule", "warning": "rule", "medium": "gestionnaire"}.get(level, "operator"),
        action=action,
        target_type=target_type,
        target_id=str(target_id or ""),
        detail=detail or {},
        outcome="pending" if level == "critical" else "done",
        resolved_at=None if level == "critical" else timezone.now(),
    )
    if level == "critical":
        transaction.on_commit(lambda: _alert_operator(decision))
    return decision


def _alert_operator(decision: Decision) -> None:
    alerts.notify(
        category="system",
        severity="high",
        text=alerts.render(
            severity="high",
            title=f"Marketing : décision à prendre ({decision.action})",
            fields=[("Cible", f"{decision.target_type} {decision.target_id}")],
            actions=["Ouvrir le dossier", "Approuver ou refuser"],
            path=f"/marketing/decisions/{decision.pk}",
        ),
        dedup_key=f"marketing-decision:{decision.pk}",
    )


@transaction.atomic
def resolve_decision(*, decision_id: Any, approve: bool, actor: Any) -> Decision:
    decision = Decision.objects.select_for_update().filter(pk=decision_id).first()
    if decision is None:
        raise NotFound()
    if decision.outcome != "pending":
        raise ValidationFailed(errors={"decision": [{"code": "already_resolved", "message": "already resolved"}]})
    decision.outcome = "approved" if approve else "refused"
    decision.resolved_at = timezone.now()
    decision.detail = {**decision.detail, "resolved_by": str(actor.pk)}
    decision.save(update_fields=["outcome", "resolved_at", "detail", "updated_at"])
    return decision


# ───────────────────────── M1 : attribution ─────────────────────────


@transaction.atomic
def record_attribution(
    *, user: Any, source: str = "", medium: str = "", campaign: str = "", link_slug: str = "", referrer: str = ""
) -> Attribution:
    """Enregistre la provenance une seule fois (premier contact). Un lien suivi connu compte une inscription."""
    existing = Attribution.objects.filter(user=user).first()
    if existing is not None:
        return existing
    link = TrackedLink.objects.select_for_update().filter(slug=link_slug).first() if link_slug else None
    referral = Referral.objects.filter(referee=user).select_related("referrer").first()
    invite_code = ""
    if referral is not None:
        invite_code = ReferralCode.objects.filter(user=referral.referrer).values_list("code", flat=True).first() or ""
    attribution = Attribution.objects.create(
        user=user,
        source=(source or (link.source if link else ""))[:60],
        medium=(medium or (link.medium if link else ""))[:60],
        campaign=(campaign or (link.campaign if link else ""))[:80],
        link=link,
        partner=link.partner if link else None,
        invite_code=invite_code,
        store_referrer=referrer[:255],
    )
    if link is not None:
        TrackedLink.objects.filter(pk=link.pk).update(signups=F("signups") + 1)
    return attribution


def new_link_slug() -> str:
    return secrets.token_urlsafe(6).replace("_", "").replace("-", "")[:8].lower()


@transaction.atomic
def create_link(
    *, target_url: str, source: str, medium: str, campaign: str = "", partner: Any = None, publication: Any = None
) -> TrackedLink:
    for _ in range(5):
        slug = new_link_slug()
        if not TrackedLink.objects.filter(slug=slug).exists():
            return TrackedLink.objects.create(
                slug=slug,
                target_url=target_url,
                source=source,
                medium=medium,
                campaign=campaign,
                partner=partner,
                publication=publication,
            )
    raise RuntimeError("could not allocate a link slug")


def resolve_link(slug: str) -> str:
    """URL de destination avec les paramètres UTM ; compte le clic."""
    link = TrackedLink.objects.filter(slug=slug).first()
    if link is None:
        raise NotFound()
    TrackedLink.objects.filter(pk=link.pk).update(clicks=F("clicks") + 1)
    separator = "&" if "?" in link.target_url else "?"
    utm = f"utm_source={link.source}&utm_medium={link.medium}&utm_campaign={link.campaign or link.slug}"
    referrer = f"&referrer=omeo_link%3D{link.slug}" if "play.google.com" in link.target_url else ""
    return f"{link.target_url}{separator}{utm}{referrer}"


# ───────────────────────── M2 : cycle de vie et score de risque ─────────────────────────


def engagement_for(user: Any, *, for_update: bool = False) -> Engagement:
    queryset = Engagement.objects.select_for_update() if for_update else Engagement.objects
    engagement, _ = queryset.get_or_create(user=user)
    return engagement


def _meal_days(user: Any, since: date) -> list[date]:
    return list(Meal.objects.filter(user=user, date__gte=since).values_list("date", flat=True).distinct())


def lifecycle_facts(user: Any, *, today: date, now: datetime) -> rules.LifecycleFacts:
    entitlement = entitlement_for(user)
    trial = getattr(user, "trial", None)
    last_meal = Meal.objects.filter(user=user).order_by("-date").values_list("date", flat=True).first()
    subscription = active_subscription(user)
    expired = (
        Subscription.objects.filter(user=user, status__in=[SubscriptionStatus.EXPIRED, SubscriptionStatus.REFUNDED])
        .order_by("-current_period_end")
        .first()
    )
    signup_day = timezone.localdate(user.created_at)
    return rules.LifecycleFacts(
        hours_since_signup=(now - user.created_at).total_seconds() / 3600,
        meals_total=Meal.objects.filter(user=user).count(),
        days_since_last_meal=(today - last_meal).days if last_meal else None,
        tier=entitlement.tier,
        trial_hours_left=(trial.ends_at - now).total_seconds() / 3600 if trial and trial.ends_at > now else None,
        days_active=Meal.objects.filter(user=user).values("date").distinct().count(),
        referrals=Referral.objects.filter(referrer=user, status=ReferralStatus.VALIDATED).count(),
        is_subscriber=subscription is not None,
        subscription_days=(now - subscription.created_at).days if subscription else 0,
        account_days=(today - signup_day).days,
        progress_locked_hit=entitlement.tier == "free",
        days_since_expired=(now - expired.current_period_end).days
        if expired and subscription is None and expired.current_period_end <= now
        else None,
    )


def risk_facts(user: Any, *, today: date, now: datetime) -> rules.RiskFacts:
    week_ago, two_weeks_ago = today - timedelta(days=7), today - timedelta(days=14)
    meals = Meal.objects.filter(user=user, date__gte=two_weeks_ago).aggregate(
        last=Count("pk", filter=Q(date__gt=week_ago)), prev=Count("pk", filter=Q(date__lte=week_ago))
    )
    days = set(_meal_days(user, today - timedelta(days=10)))
    broken = bool(days) and today not in days and (today - timedelta(days=1)) not in days
    last_meal = Meal.objects.filter(user=user).order_by("-date").values_list("date", flat=True).first()
    analyses_days = set(
        Analysis.objects.filter(user=user, created_at__gte=now - timedelta(days=7))
        .values_list("created_at__date", flat=True)
        .distinct()
    )
    return rules.RiskFacts(
        meals_last_7=meals["last"] or 0,
        meals_prev_7=meals["prev"] or 0,
        streak_broken_recently=broken,
        quota_unused_days=7 - len(analyses_days),
        scan_failures_7=Analysis.objects.filter(
            user=user, status=AnalysisStatus.FAILED, created_at__gte=now - timedelta(days=7)
        ).count(),
        open_support=_open_support(user),
        days_since_last_meal=(today - last_meal).days if last_meal else None,
        payment_failed=Subscription.objects.filter(user=user, status=SubscriptionStatus.GRACE).exists(),
    )


def _lifecycle_params(user: Any, step: str, facts: rules.LifecycleFacts) -> dict[str, Any]:
    stats = getattr(user, "stats", None)
    params: dict[str, Any] = {
        "meals": facts.meals_total,
        "streak": getattr(stats, "current_streak", 0),
        "days": facts.days_active,
        "years": max(facts.account_days // 365, 1),
    }
    if step == "winback_30":
        params["code"] = winback_code(user=user).code
    return params


def winback_code(*, user: Any) -> PromoCode:
    """Code de retour à usage unique (-50 % le premier mois), valable 14 jours."""
    percent = int(settings_store.get("marketing.winback_percent", 50))
    code = f"BACK{secrets.token_hex(3).upper()}"
    return PromoCode.objects.create(
        code=code,
        kind=PromoKind.PERCENT,
        value=percent,
        max_redemptions=1,
        valid_from=timezone.now(),
        valid_until=timezone.now() + timedelta(days=14),
    )


def run_daily(user: Any) -> list[str]:
    """Passage quotidien d'un usager : score de risque, une étape du cycle de vie, moments qui marquent.

    Une seule sollicitation de cycle de vie par jour ; renvoie les codes envoyés.
    """
    now = timezone.now()
    today = local_today(user)
    sent: list[str] = []
    score, factors = rules.risk_score(risk_facts(user, today=today, now=now))
    with transaction.atomic():
        engagement = engagement_for(user, for_update=True)
        engagement.risk_score, engagement.risk_factors, engagement.computed_at = score, factors, now
        engagement.save(update_fields=["risk_score", "risk_factors", "computed_at", "updated_at"])
    facts = lifecycle_facts(user, today=today, now=now)
    for step in rules.lifecycle_steps(facts):
        if step.startswith("winback") and not rules.winback_due(
            days_since_expired=facts.days_since_expired or 0, attempts=engagement.winback_attempts
        ):
            continue
        key = rules.lifecycle_dedupe(
            step, account_days=facts.account_days, days_since_last_meal=facts.days_since_last_meal
        )
        if send(user=user, code=step, dedupe_key=key, params=_lifecycle_params(user, step, facts)):
            sent.append(step)
            if step == "inactive_21":
                grant_days(user=user, days=3, reason="promo", ref_id="marketing:inactive_21")
            if step.startswith("winback"):
                Engagement.objects.filter(pk=engagement.pk).update(winback_attempts=engagement.winback_attempts + 1)
            break
    action = rules.risk_action(score, factors, is_subscriber=facts.is_subscriber)
    if action and send(
        user=user,
        code=action,
        dedupe_key=f"risk:{action}:{today.isocalendar().year}-{today.isocalendar().week}",
        params={"analyses": _month_analyses(user, now), "days": facts.days_active},
    ):
        sent.append(action)
    sent += _memorable_moments(user, engagement=engagement, facts=facts, today=today, now=now)
    sent += _renewal_reminder(user, now=now)
    return sent


def _month_analyses(user: Any, now: datetime) -> int:
    return Analysis.objects.filter(
        user=user, status=AnalysisStatus.SUCCEEDED, created_at__gte=now - timedelta(days=30)
    ).count()


# ───────────────────────── M2 bis : moments qui marquent ─────────────────────────


def _memorable_moments(
    user: Any, *, engagement: Engagement, facts: rules.LifecycleFacts, today: date, now: datetime
) -> list[str]:
    sent: list[str] = []
    months = rules.seniority_milestone(facts.subscription_days) if facts.is_subscriber else None
    if months and send(user=user, code="seniority", dedupe_key=f"seniority:{months}", params={"months": months}):
        sent.append("seniority")
        if months == 12:
            grant_days(user=user, days=30, reason="promo", ref_id="marketing:seniority:12")
    effort = len(_meal_days(user, today - timedelta(days=21)))
    if rules.surprise_eligible(last_surprise_at=engagement.last_surprise_at, now=now, effort_days=effort):
        days = int(settings_store.get("marketing.surprise_days", 3))
        if send(user=user, code="surprise", dedupe_key=f"surprise:{today.isoformat()}", params={"days": days}):
            grant_days(user=user, days=days, reason="promo", ref_id=f"marketing:surprise:{today.isoformat()}")
            Engagement.objects.filter(pk=engagement.pk).update(last_surprise_at=now)
            decide(action="surprise", target_type="user", target_id=user.pk, detail={"days": days})
            sent.append("surprise")
    if (
        local_now(user).weekday() == 6
        and facts.days_active >= 3
        and send(user=user, code="weekly_card", dedupe_key=f"weekly_card:{today.isoformat()}")
    ):
        sent.append("weekly_card")
    return sent


def _renewal_reminder(user: Any, *, now: datetime) -> list[str]:
    subscription = active_subscription(user)
    if subscription is None or not subscription.auto_renew:
        return []
    days = (subscription.current_period_end - now).days
    if rules.renewal_reminder_due(days_to_renewal=days, interval=subscription.plan.interval) and send(
        user=user,
        code="renewal_reminder",
        dedupe_key=f"renewal:{subscription.pk}:{subscription.current_period_end.date()}",
    ):
        return ["renewal_reminder"]
    return []


def weekly_card(user: Any) -> dict[str, Any]:
    """Carte de la semaine (§ 4.1), partageable : aucun chiffre de santé détaillé, seulement l'usage."""
    today = local_today(user)
    start = today - timedelta(days=6)
    meals = Meal.objects.filter(user=user, date__gte=start, date__lte=today)
    per_day = dict(meals.values_list("date").annotate(n=Count("pk")).values_list("date", "n"))
    best_day = max(per_day, key=lambda d: (per_day[d], d)) if per_day else None
    top = meals.values("title").annotate(n=Count("pk")).order_by("-n", "title").first()
    stats = getattr(user, "stats", None)
    return {
        "week_start": start.isoformat(),
        "days_tracked": len(per_day),
        "meals": sum(per_day.values()),
        "best_day": best_day.isoformat() if best_day else None,
        "top_dish": (top or {}).get("title"),
        "streak": getattr(stats, "current_streak", 0),
        "first_name": _first_name(user),
    }


def year_review(user: Any, *, year: int | None = None) -> dict[str, Any]:
    """Bilan de l'année (§ 4.1) : repas, jours suivis, meilleure série, plats préférés."""
    target = year or local_today(user).year
    meals = Meal.objects.filter(user=user, date__year=target)
    stats = getattr(user, "stats", None)
    top = list(meals.values("title").annotate(n=Count("pk")).order_by("-n", "title")[:3])
    return {
        "year": target,
        "meals": meals.count(),
        "days_tracked": meals.values("date").distinct().count(),
        "best_streak": getattr(stats, "best_streak", 0),
        "badges": user.badges.filter(earned_at__year=target).count(),
        "top_dishes": [row["title"] for row in top],
        "first_name": _first_name(user),
    }


# ───────────────────────── M2 bis : rétention ─────────────────────────


def offer_out(case: RetentionCase) -> dict[str, Any]:
    return {
        "id": str(case.pk),
        "reason": case.reason,
        "offer_kind": case.offer_kind,
        "offer": case.offer,
        "status": case.status,
        "expires_at": case.expires_at.isoformat() if case.expires_at else None,
    }


def cancel_flow(*, user: Any, reason: str) -> dict[str, Any]:
    """« Avant de partir » : une offre adaptée au motif, une fois par an. Ne bloque jamais la résiliation."""
    if reason not in CancelReason.values:
        raise ValidationFailed(errors={"reason": [{"code": "invalid", "message": "unknown reason"}]})
    now = timezone.now()
    subscription = active_subscription(user)
    with transaction.atomic():
        engagement = engagement_for(user, for_update=True)
        offer = rules.retention_offer(
            reason,
            offer_used_at=engagement.retention_offer_at,
            now=now,
            channel=subscription.channel if subscription else "web",
            floor_percent=int(settings_store.get("marketing.max_retention_percent", 50)),
        )
        payload: dict[str, Any] = {}
        if offer.kind == "discount":
            promo = PromoCode.objects.create(
                code=f"STAY{secrets.token_hex(3).upper()}",
                kind=PromoKind.PERCENT,
                value=offer.percent,
                max_redemptions=1,
                valid_from=now,
                valid_until=now + timedelta(days=14),
            )
            payload = {"percent": offer.percent, "months": offer.months, "code": promo.code}
        elif offer.kind in {"free_days", "pause"}:
            payload = {"days": offer.days, "months": offer.months}
        case = RetentionCase.objects.create(
            user=user,
            subscription=subscription,
            trigger="cancel_flow",
            reason=reason,
            offer_kind=offer.kind,
            offer=payload,
            status=OfferStatus.OFFERED if offer.kind != OfferKind.NONE else OfferStatus.DECLINED,
            expires_at=now + timedelta(days=14) if offer.kind != OfferKind.NONE else None,
        )
        if offer.kind != OfferKind.NONE:
            engagement.retention_offer_at = now
            engagement.save(update_fields=["retention_offer_at", "updated_at"])
            decide(action="retention_offer", target_type="retention_case", target_id=case.pk, detail=payload)
    return {**offer_out(case), "can_cancel": True, "manage_url": _manage_url(subscription)}


def _manage_url(subscription: Subscription | None) -> str:
    if subscription is None:
        return ""
    return {
        "google_play": "https://play.google.com/store/account/subscriptions",
        "app_store": "https://apps.apple.com/account/subscriptions",
    }.get(subscription.channel, "")


@transaction.atomic
def answer_offer(*, user: Any, case_id: Any, accept: bool) -> dict[str, Any]:
    case = RetentionCase.objects.select_for_update().filter(pk=case_id, user=user).first()
    if case is None:
        raise NotFound()
    now = timezone.now()
    if case.status != OfferStatus.OFFERED or (case.expires_at and case.expires_at < now):
        raise ValidationFailed(errors={"offer": [{"code": "not_available", "message": "offer not available"}]})
    case.status = OfferStatus.ACCEPTED if accept else OfferStatus.DECLINED
    case.decided_at = now
    case.save(update_fields=["status", "decided_at", "updated_at"])
    if accept and case.offer_kind in {OfferKind.FREE_DAYS, OfferKind.PAUSE} and case.offer.get("days"):
        grant_days(user=user, days=int(case.offer["days"]), reason="promo", ref_id=f"marketing:retention:{case.pk}")
    return offer_out(case)


def refund_alternative(*, user: Any, payment_id: Any) -> RetentionCase:
    """Demande de remboursement : on prépare une alternative pour l'opérateur (🔴), jamais une condition."""
    case = RetentionCase.objects.create(
        user=user,
        subscription=active_subscription(user),
        trigger="refund_request",
        offer_kind=OfferKind.FREE_DAYS,
        offer={"days": 30, "payment_id": str(payment_id)},
        status=OfferStatus.OFFERED,
    )
    decide(action="refund_alternative", target_type="retention_case", target_id=case.pk, detail=case.offer)
    return case


def subscriptions_canceled_since(since: datetime) -> list[Subscription]:
    """Abonnements passés à « ne se renouvellera pas » (store ou site) : on leur propose le parcours une fois."""
    return list(
        Subscription.objects.filter(
            status__in=ENTITLING_STATUSES, auto_renew=False, updated_at__gte=since
        ).select_related("user", "user__profile")
    )


def handle_store_cancel(subscription: Subscription) -> bool:
    """Résiliation faite dans le store : on ne peut pas l'intercepter, on propose l'offre du motif « autre »."""
    if RetentionCase.objects.filter(subscription=subscription, trigger="store_cancel").exists():
        return False
    RetentionCase.objects.create(
        user=subscription.user, subscription=subscription, trigger="store_cancel", status=OfferStatus.OFFERED
    )
    return send(user=subscription.user, code="retention_offer", dedupe_key=f"store_cancel:{subscription.pk}")


def mark_founders(*, country: str, limit: int = 1000) -> int:
    """Prix fondateur : les `limit` premiers abonnés du pays (ordre d'abonnement), tant qu'ils restent abonnés."""
    already = Engagement.objects.filter(is_founder=True, user__profile__country=country).count()
    if already >= limit:
        return 0
    first = (
        Subscription.objects.filter(user__profile__country=country, status__in=ENTITLING_STATUSES)
        .exclude(channel="grant")
        .order_by("created_at")
        .values_list("user_id", flat=True)
        .distinct()[: limit - already]
    )
    marked = 0
    for user_id in first:
        engagement, _ = Engagement.objects.get_or_create(user_id=user_id)
        if not engagement.is_founder:
            engagement.is_founder = True
            engagement.save(update_fields=["is_founder", "updated_at"])
            marked += 1
    return marked
