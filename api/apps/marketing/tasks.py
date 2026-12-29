"""Tâches Celery du moteur marketing (toutes idempotentes : clés de déduplication et étapes déjà faites)."""

from __future__ import annotations

import logging
from datetime import timedelta

from celery import shared_task
from django.db.models import Count, Q
from django.utils import timezone

from apps.accounts.models import User
from apps.alerts import services as alerts
from apps.core.localtime import local_now, local_today
from apps.marketing import ads, calendar, diffusion, listening, partners, render, services, studio
from apps.marketing.models import Decision, Publication, PublicationStatus

logger = logging.getLogger(__name__)
DAILY_HOUR = 10  # heure locale du passage quotidien de chaque usager


@shared_task(acks_late=True, ignore_result=True)
def lifecycle_tick() -> int:
    """Toutes les heures : chaque usager dont il est 10 h chez lui a son passage quotidien (une fois par jour)."""
    sent = 0
    users = User.objects.filter(is_active=True, is_staff=False, deletion_requested_at__isnull=True).select_related(
        "profile", "stats"
    )
    for user in users.iterator(chunk_size=500):
        if local_now(user).hour != DAILY_HOUR:
            continue
        try:
            sent += len(services.run_daily(user))
            if listening.survey_due(user, today=local_today(user)):
                sent += services.send(
                    user=user, code="survey", dedupe_key=f"survey:{local_today(user).isoformat()[:7]}"
                )
        except Exception:
            logger.exception("lifecycle failed", extra={"user_id": str(user.pk)})
    return sent


@shared_task(acks_late=True, ignore_result=True)
def store_cancellations() -> int:
    """Résiliations faites dans les stores ou sur le site depuis 2 heures : parcours « avant de partir », une fois."""
    since = timezone.now() - timedelta(hours=2)
    return sum(services.handle_store_cancel(s) for s in services.subscriptions_canceled_since(since))


@shared_task(acks_late=True, ignore_result=True)
def moments_advance() -> int:
    return sum(calendar.advance().values())


@shared_task(acks_late=True, ignore_result=True)
def calendar_seed() -> int:
    """1er décembre : pose les temps forts de l'année suivante (dates lunaires à confirmer dans l'admin)."""
    return calendar.seed_year(timezone.localdate().year + 1)


@shared_task(acks_late=True, ignore_result=True)
def publications_due() -> int:
    return diffusion.publish_due()


@shared_task(acks_late=True, ignore_result=True)
def variants_rotate() -> int:
    return diffusion.rotate_variants()


@shared_task(acks_late=True, ignore_result=True)
def partners_outreach() -> int:
    return partners.send_outreach()


@shared_task(acks_late=True, ignore_result=True)
def ads_check() -> int:
    return ads.check_all()


@shared_task(acks_late=True, ignore_result=True)
def listening_report() -> str:
    return str(listening.monthly_report().pk)


@shared_task(acks_late=True, ignore_result=True)
def ambassadors_refresh() -> int:
    return listening.refresh_ambassadors()


@shared_task(acks_late=True, ignore_result=True)
def templates_ensure() -> int:
    return studio.ensure_templates()


@shared_task(acks_late=True, ignore_result=True)
def weekly_digest() -> None:
    """Résumé hebdomadaire à l'opérateur : décisions prises seul, décisions en attente, file manuelle."""

    week = timezone.now() - timedelta(days=7)
    by_level = dict(
        Decision.objects.filter(created_at__gte=week)
        .values_list("level")
        .annotate(n=Count("pk"))
        .values_list("level", "n")
    )
    pending = Decision.objects.filter(outcome="pending").count()
    manual = Publication.objects.filter(
        Q(status=PublicationStatus.SCHEDULED) & Q(scheduled_at__lte=timezone.now())
    ).count()
    alerts.notify(
        category="system",
        severity="low",
        text=alerts.render(
            severity="low",
            title="Marketing : la semaine",
            fields=[
                ("Décisions 🟢", by_level.get("simple", 0)),
                ("Décisions 🟡", by_level.get("warning", 0)),
                ("Décisions 🟠", by_level.get("medium", 0)),
                ("En attente 🔴", pending),
                ("À publier à la main", manual),
            ],
            path="/marketing",
        ),
        dedup_key=f"marketing-weekly:{timezone.localdate().isocalendar().week}",
    )


@shared_task(acks_late=True, ignore_result=True)
def render_assets() -> int:
    """Worker de rendu : PNG, PDF et MP4 des pièces approuvées, par lots."""
    return render.render_pending()
