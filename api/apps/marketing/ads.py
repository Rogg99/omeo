"""
M9 : publicité payante. Une campagne vise un segment agrégé (pays, langue, objectif), jamais une liste de personnes.

- Créer une campagne : elle démarre en attente. Dans le plafond mensuel et dans un pays déjà ouvert, elle s'active
  seule (🟠) ; au-delà du plafond ou dans un nouveau pays, l'opérateur décide (🔴).
- Pause automatique : budget épuisé, plafond du jour dépassé, aucune installation, ou coût d'un abonné supérieur
  à 40 % de sa valeur sur 12 mois (§ 3).
- Les dépenses sont importées de la régie (webhook) ou saisies.
"""

from __future__ import annotations

from datetime import date
from typing import Any

from django.db import transaction
from django.db.models import Sum
from django.utils import timezone

from apps.billing.models import ENTITLING_STATUSES, Subscription
from apps.core import settings_store
from apps.core.errors import NotFound, ValidationFailed
from apps.marketing import rules, services
from apps.marketing.models import AdCampaign, AdCampaignStatus, AdSpend
from apps.marketing.partners import country_open

ALLOWED_SEGMENT_KEYS = frozenset({"locales", "goals", "age_min", "age_max", "sex"})


def monthly_cap_cents() -> int:
    return int(settings_store.get("marketing.ads_monthly_cap_cents", 0))


def month_committed_cents(today: date) -> int:
    active = AdCampaign.objects.filter(
        status__in=[AdCampaignStatus.ACTIVE, AdCampaignStatus.PAUSED], starts_on__lte=today, ends_on__gte=today
    )
    return int(active.aggregate(total=Sum("total_budget_cents"))["total"] or 0)


@transaction.atomic
def create(*, data: dict[str, Any]) -> AdCampaign:
    unknown = set(data.get("segment", {})) - ALLOWED_SEGMENT_KEYS
    if unknown:
        raise ValidationFailed(errors={"segment": [{"code": "invalid", "message": f"unknown keys {sorted(unknown)}"}]})
    if data["daily_budget_cents"] > data["total_budget_cents"] or data["ends_on"] < data["starts_on"]:
        raise ValidationFailed(errors={"budget": [{"code": "invalid", "message": "inconsistent budget or dates"}]})
    campaign = AdCampaign.objects.create(
        name=data["name"],
        platform=data["platform"],
        country=data["country"].upper(),
        segment=data.get("segment", {}),
        daily_budget_cents=data["daily_budget_cents"],
        total_budget_cents=data["total_budget_cents"],
        starts_on=data["starts_on"],
        ends_on=data["ends_on"],
    )
    campaign.link = services.create_link(
        target_url=str(settings_store.get("marketing.store_url", "") or "https://my-omeo.app/download"),
        source=campaign.platform,
        medium="paid",
        campaign=campaign.name[:80],
    )
    campaign.save(update_fields=["link", "updated_at"])
    today = timezone.localdate()
    over_cap = month_committed_cents(today) + campaign.total_budget_cents > monthly_cap_cents()
    if services.country_frozen(campaign.country):
        raise ValidationFailed(errors={"country": [{"code": "frozen", "message": "country campaigns suspended"}]})
    if not country_open(campaign.country):
        services.decide(
            action="country_opening",
            target_type="ad_campaign",
            target_id=campaign.pk,
            detail={"country": campaign.country},
        )
    elif over_cap:
        services.decide(
            action="ad_over_cap",
            target_type="ad_campaign",
            target_id=campaign.pk,
            detail={"budget_cents": campaign.total_budget_cents, "cap_cents": monthly_cap_cents()},
        )
    else:
        campaign.status = AdCampaignStatus.ACTIVE
        campaign.save(update_fields=["status", "updated_at"])
        services.decide(action="promo_within_limits", target_type="ad_campaign", target_id=campaign.pk, detail={})
    return campaign


@transaction.atomic
def set_status(*, campaign_id: Any, status: str, reason: str = "") -> AdCampaign:
    campaign = AdCampaign.objects.select_for_update().filter(pk=campaign_id).first()
    if campaign is None:
        raise NotFound()
    if status not in AdCampaignStatus.values:
        raise ValidationFailed(errors={"status": [{"code": "invalid", "message": "unknown status"}]})
    campaign.status, campaign.paused_reason = status, reason[:120]
    campaign.save(update_fields=["status", "paused_reason", "updated_at"])
    return campaign


@transaction.atomic
def record_spend(*, campaign_id: Any, day: date, spent_cents: int, installs: int = 0) -> AdCampaign:
    campaign = AdCampaign.objects.select_for_update().filter(pk=campaign_id).first()
    if campaign is None:
        raise NotFound()
    AdSpend.objects.update_or_create(
        campaign=campaign, day=day, defaults={"spent_cents": spent_cents, "installs": installs}
    )
    totals = campaign.spend.aggregate(spent=Sum("spent_cents"), installs=Sum("installs"))
    campaign.spent_cents, campaign.installs = totals["spent"] or 0, totals["installs"] or 0
    campaign.subscribers = _subscribers(campaign)
    campaign.save(update_fields=["spent_cents", "installs", "subscribers", "updated_at"])
    _maybe_pause(campaign, spent_today=spent_cents if day == timezone.localdate() else 0)
    return campaign


def _subscribers(campaign: AdCampaign) -> int:
    if campaign.link_id is None:
        return 0
    return (
        Subscription.objects.filter(user__attribution__link_id=campaign.link_id, status__in=ENTITLING_STATUSES)
        .exclude(channel="grant")
        .values("user_id")
        .distinct()
        .count()
    )


def _maybe_pause(campaign: AdCampaign, *, spent_today: int) -> str | None:
    if campaign.status != AdCampaignStatus.ACTIVE:
        return None
    reason = rules.ad_pause_reason(
        spent_cents=campaign.spent_cents,
        total_budget_cents=campaign.total_budget_cents,
        spent_today_cents=spent_today,
        daily_budget_cents=campaign.daily_budget_cents,
        installs=campaign.installs,
        subscribers=campaign.subscribers,
        subscriber_value_cents=int(settings_store.get("marketing.subscriber_value_cents", 0)),
    )
    if reason:
        campaign.status, campaign.paused_reason = AdCampaignStatus.PAUSED, reason
        campaign.save(update_fields=["status", "paused_reason", "updated_at"])
        services.decide(
            action="campaign_underperforming",
            target_type="ad_campaign",
            target_id=campaign.pk,
            detail={"reason": reason},
        )
    return reason


def check_all() -> int:
    """Tâche horaire : fin des campagnes échues, pauses automatiques, abonnés attribués à jour."""
    today = timezone.localdate()
    paused = 0
    AdCampaign.objects.filter(status__in=[AdCampaignStatus.ACTIVE, AdCampaignStatus.PAUSED], ends_on__lt=today).update(
        status=AdCampaignStatus.ENDED
    )
    for campaign in AdCampaign.objects.filter(status=AdCampaignStatus.ACTIVE):
        campaign.subscribers = _subscribers(campaign)
        campaign.save(update_fields=["subscribers", "updated_at"])
        spent_today = AdSpend.objects.filter(campaign=campaign, day=today).values_list("spent_cents", flat=True).first()
        paused += int(_maybe_pause(campaign, spent_today=spent_today or 0) is not None)
    return paused


def campaign_out(campaign: AdCampaign) -> dict[str, Any]:
    return {
        "id": str(campaign.pk),
        "name": campaign.name,
        "platform": campaign.platform,
        "country": campaign.country,
        "segment": campaign.segment,
        "daily_budget_cents": campaign.daily_budget_cents,
        "total_budget_cents": campaign.total_budget_cents,
        "spent_cents": campaign.spent_cents,
        "installs": campaign.installs,
        "subscribers": campaign.subscribers,
        "cost_per_subscriber_cents": campaign.spent_cents // campaign.subscribers if campaign.subscribers else None,
        "status": campaign.status,
        "paused_reason": campaign.paused_reason,
        "link": campaign.link.slug if campaign.link else None,
        "starts_on": campaign.starts_on.isoformat(),
        "ends_on": campaign.ends_on.isoformat(),
    }
