"""Effet d'une décision 🔴 approuvée par l'opérateur : l'exécuteur rejoue l'action déjà écrite, rien d'autre."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any, Final

from django.db import transaction

from apps.marketing import ads, partners, services, studio
from apps.marketing.models import AdCampaignStatus, Decision, OfferStatus, RetentionCase


def _template(decision: Decision, actor: Any) -> None:
    studio.approve_template(template_id=decision.target_id, actor=actor)


def _asset(decision: Decision, actor: Any) -> None:
    studio.decide_asset(asset_id=decision.target_id, approve=True)


def _partner(decision: Decision, actor: Any) -> None:
    partners.conclude(partner_id=decision.target_id, reward=str(decision.detail.get("reward", "")))


def _ad(decision: Decision, actor: Any) -> None:
    ads.set_status(campaign_id=decision.target_id, status=AdCampaignStatus.ACTIVE)


def _refund_alternative(decision: Decision, actor: Any) -> None:
    """L'opérateur choisit de proposer l'alternative : l'usager la voit dans l'app, libre de la refuser."""
    case = RetentionCase.objects.filter(pk=decision.target_id).select_related("user").first()
    if case is not None and case.status == OfferStatus.OFFERED:
        services.send(user=case.user, code="retention_offer", dedupe_key=f"refund_alt:{case.pk}")


ON_APPROVED: Final[dict[str, Callable[[Decision, Any], None]]] = {
    "new_template": _template,
    "custom_asset": _asset,
    "health_topic": _asset,
    "testimonial": _asset,
    "partner_agreement": _partner,
    "ad_over_cap": _ad,
    "country_opening": _ad,
    "refund_alternative": _refund_alternative,
}


@transaction.atomic
def resolve(*, decision_id: Any, approve: bool, actor: Any) -> Decision:
    decision = services.resolve_decision(decision_id=decision_id, approve=approve, actor=actor)
    if approve and decision.target_type != "country":
        handler = ON_APPROVED.get(decision.action)
        if handler is not None:
            handler(decision, actor)
    if not approve and decision.action in {"custom_asset", "health_topic", "testimonial"}:
        studio.decide_asset(asset_id=decision.target_id, approve=False)
    return decision


def decision_out(decision: Decision) -> dict[str, Any]:
    return {
        "id": str(decision.pk),
        "level": decision.level,
        "decider": decision.decider,
        "action": decision.action,
        "target_type": decision.target_type,
        "target_id": decision.target_id,
        "detail": decision.detail,
        "outcome": decision.outcome,
        "created_at": decision.created_at.isoformat(),
        "resolved_at": decision.resolved_at.isoformat() if decision.resolved_at else None,
    }
