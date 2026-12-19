"""Tâches planifiées du bot d'administration (l'envoi lui-même est dans delivery.py)."""

from __future__ import annotations

from celery import shared_task
from django.utils import timezone

from apps.alerts import finance
from apps.alerts.models import AlertCategory, Severity
from apps.alerts.services import notify


@shared_task(acks_late=True, ignore_result=True)
def daily_finance_report() -> None:
    """Rapport de la journée UTC écoulée jusqu'à l'heure d'exécution (23 h UTC)."""
    now = timezone.now()
    report = finance.build_report(now)
    notify(
        category=AlertCategory.FINANCE,
        severity=Severity.LOW,
        text=finance.render_report(report),
        dedup_key=f"finance-report:{report.day.isoformat()}",
    )
