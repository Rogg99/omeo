"""
M6 : diffusion programmée des pièces approuvées, avec un lien suivi par publication et un test A/B.

La publication vers un réseau passe par un webhook réglé dans l'admin (`marketing.publish_webhooks.<canal>`), vers
l'outil choisi (Make, Zapier, Buffer…) qui détient les accès des comptes de marque : Omeo ne stocke aucun mot de passe
de réseau social. Sans webhook, la pièce part dans la file « à publier à la main » et l'opérateur la reçoit au résumé.
"""

from __future__ import annotations

import hashlib
import hmac
import json
import logging
from datetime import datetime, timedelta
from typing import Any, Final

import httpx
from django.conf import settings
from django.db import transaction
from django.db.models import Sum
from django.utils import timezone

from apps.core import settings_store
from apps.core.errors import NotFound, ValidationFailed
from apps.marketing import render, services
from apps.marketing.models import Asset, AssetStatus, Publication, PublicationChannel, PublicationStatus

logger = logging.getLogger(__name__)
WEBHOOK_TIMEOUT_S: Final = 15.0
WITHOUT_FILE: Final = frozenset({PublicationChannel.IN_APP, PublicationChannel.BLOG})
MAX_ATTEMPTS_AGE: Final = timedelta(hours=6)
UNDERPERFORM_MIN_IMPRESSIONS: Final = 1000
UNDERPERFORM_CTR: Final = 0.002


def _store_url() -> str:
    return str(settings_store.get("marketing.store_url", "") or f"{settings.WEB_PUBLIC_URL.rstrip('/')}/download")


@transaction.atomic
def schedule(
    *, asset_id: Any, channel: str, scheduled_at: datetime, caption: str = "", country: str = "", variant: str = "a"
) -> Publication:
    asset = Asset.objects.filter(pk=asset_id).first()
    if asset is None:
        raise NotFound()
    if asset.status != AssetStatus.APPROVED:
        raise ValidationFailed(errors={"asset": [{"code": "not_approved", "message": "asset not approved"}]})
    if channel not in PublicationChannel.values:
        raise ValidationFailed(errors={"channel": [{"code": "invalid", "message": "unknown channel"}]})
    if country and services.country_frozen(country.upper()):
        raise ValidationFailed(errors={"country": [{"code": "frozen", "message": "country campaigns suspended"}]})
    publication = Publication.objects.create(
        asset=asset,
        channel=channel,
        scheduled_at=scheduled_at,
        caption=caption[:2200],
        country=country.upper(),
        variant=variant[:1] or "a",
    )
    services.create_link(
        target_url=_store_url(),
        source=channel,
        medium="social",
        campaign=f"{asset.template.series or asset.template.code}-{variant}",
        publication=publication,
    )
    services.decide(action="scheduled_post", target_type="publication", target_id=publication.pk, detail={})
    return publication


def _payload(publication: Publication) -> dict[str, Any]:
    link = publication.links.first()
    asset = publication.asset
    return {
        "id": str(publication.pk),
        "channel": publication.channel,
        "country": publication.country,
        "caption": publication.caption,
        "link": f"{settings.WEB_PUBLIC_URL.rstrip('/')}/l/{link.slug}" if link else "",
        "asset": {
            "kind": asset.kind,
            "locale": asset.locale,
            "file_key": asset.file_key,
            "file_url": render.download_url(asset),
            "svg": bool(asset.svg),
            "subtitles": asset.subtitles,
        },
    }


def _sign(body: bytes) -> str:
    secret = str(settings_store.get("marketing.webhook_secret", "") or settings.SECRET_KEY).encode()
    return hmac.new(secret, body, hashlib.sha256).hexdigest()


def publish(publication: Publication, *, http: httpx.Client | None = None) -> str:
    """Envoie une publication échue à son webhook. Renvoie le nouvel état."""
    if publication.country and services.country_frozen(publication.country):
        publication.status, publication.error = PublicationStatus.CANCELED, "country_frozen"
        publication.save(update_fields=["status", "error", "updated_at"])
        return publication.status
    url = str((settings_store.get("marketing.publish_webhooks", None) or {}).get(publication.channel, "") or "")
    if not url:
        return PublicationStatus.SCHEDULED  # file manuelle : visible dans l'admin et au résumé de l'opérateur
    if not publication.asset.file_key and publication.channel not in WITHOUT_FILE:
        publication.error = "awaiting_render"  # le worker de rendu n'a pas encore produit le fichier
        publication.save(update_fields=["error", "updated_at"])
        return PublicationStatus.SCHEDULED
    body = json.dumps(_payload(publication)).encode()
    client = http or httpx.Client(timeout=WEBHOOK_TIMEOUT_S)
    try:
        response = client.post(
            url, content=body, headers={"Content-Type": "application/json", "X-Omeo-Signature": _sign(body)}
        )
        response.raise_for_status()
        external = str((response.json() if response.content else {}).get("id", ""))[:255]
    except (httpx.HTTPError, ValueError) as exc:
        publication.error = str(exc)[:300]
        if timezone.now() - publication.scheduled_at > MAX_ATTEMPTS_AGE:
            publication.status = PublicationStatus.FAILED
        publication.save(update_fields=["status", "error", "updated_at"])
        return publication.status
    finally:
        if http is None:
            client.close()
    publication.status, publication.published_at, publication.external_id = (
        PublicationStatus.PUBLISHED,
        timezone.now(),
        external,
    )
    publication.error = ""
    publication.save(update_fields=["status", "published_at", "external_id", "error", "updated_at"])
    return publication.status


def publish_due(*, http: httpx.Client | None = None) -> int:
    published = 0
    for publication in Publication.objects.filter(
        status=PublicationStatus.SCHEDULED, scheduled_at__lte=timezone.now()
    ).select_related("asset", "asset__template"):
        published += int(publish(publication, http=http) == PublicationStatus.PUBLISHED)
    return published


@transaction.atomic
def mark_published(*, publication_id: Any, external_id: str = "") -> Publication:
    """Publication faite à la main par l'opérateur."""
    publication = Publication.objects.select_for_update().filter(pk=publication_id).first()
    if publication is None:
        raise NotFound()
    publication.status, publication.published_at, publication.external_id = (
        PublicationStatus.PUBLISHED,
        timezone.now(),
        external_id[:255],
    )
    publication.save(update_fields=["status", "published_at", "external_id", "updated_at"])
    return publication


def record_metrics(*, publication_id: Any, impressions: int) -> Publication:
    """Mesures remontées par l'outil de publication (webhook retour ou saisie)."""
    updated = Publication.objects.filter(pk=publication_id).update(impressions=max(impressions, 0))
    if not updated:
        raise NotFound()
    return Publication.objects.get(pk=publication_id)


def performance(publication: Publication) -> dict[str, Any]:
    totals = publication.links.aggregate(clicks=Sum("clicks"), signups=Sum("signups"))
    clicks, signups = totals["clicks"] or 0, totals["signups"] or 0
    return {
        "impressions": publication.impressions,
        "clicks": clicks,
        "signups": signups,
        "ctr": round(clicks / publication.impressions, 4) if publication.impressions else None,
    }


def rotate_variants() -> int:
    """Test A/B : quand une variante sous-performe nettement, ses publications programmées sont annulées (🟡)."""
    canceled = 0
    published = Publication.objects.filter(
        status=PublicationStatus.PUBLISHED, impressions__gte=UNDERPERFORM_MIN_IMPRESSIONS
    )
    for publication in published.select_related("asset"):
        stats = performance(publication)
        if stats["ctr"] is not None and stats["ctr"] < UNDERPERFORM_CTR:
            same = Publication.objects.filter(
                asset=publication.asset, variant=publication.variant, status=PublicationStatus.SCHEDULED
            )
            count = same.update(status=PublicationStatus.CANCELED, error="variant_underperforming")
            if count:
                services.decide(
                    action="campaign_underperforming",
                    target_type="publication",
                    target_id=publication.pk,
                    detail={"ctr": stats["ctr"], "canceled": count},
                )
            canceled += count
    return canceled


def publication_out(publication: Publication) -> dict[str, Any]:
    return {
        "id": str(publication.pk),
        "asset_id": str(publication.asset_id),
        "channel": publication.channel,
        "country": publication.country,
        "caption": publication.caption,
        "variant": publication.variant,
        "scheduled_at": publication.scheduled_at.isoformat(),
        "published_at": publication.published_at.isoformat() if publication.published_at else None,
        "status": publication.status,
        "error": publication.error,
        **performance(publication),
    }
