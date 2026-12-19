"""Envoi d'une alerte en file vers Telegram, avec relances en cas d'erreur réseau ou de limite de débit."""

from __future__ import annotations

import httpx
from celery import shared_task
from django.utils import timezone

from apps.alerts import telegram
from apps.alerts.models import AdminAlert, DeliveryStatus


@shared_task(
    acks_late=True,
    ignore_result=True,
    autoretry_for=(httpx.HTTPError,),
    retry_backoff=True,
    retry_backoff_max=600,
    retry_kwargs={"max_retries": 6},
)
def send_alert(alert_id: str) -> None:
    """Idempotent : une alerte déjà envoyée ou abandonnée n'est jamais renvoyée."""
    alert = AdminAlert.objects.filter(id=alert_id, status=DeliveryStatus.PENDING).first()
    if alert is None:
        return
    if not telegram.is_configured():
        alert.status = DeliveryStatus.SKIPPED
        alert.save(update_fields=["status", "updated_at"])
        return
    alert.attempts += 1
    try:
        telegram.send(alert.text)
    except telegram.TelegramError as error:
        alert.status = DeliveryStatus.FAILED
        alert.last_error = str(error)
        alert.save(update_fields=["status", "attempts", "last_error", "updated_at"])
        return
    except httpx.HTTPError as error:
        alert.last_error = type(error).__name__
        alert.save(update_fields=["attempts", "last_error", "updated_at"])
        raise
    alert.status = DeliveryStatus.SENT
    alert.sent_at = timezone.now()
    alert.last_error = ""
    alert.save(update_fields=["status", "attempts", "last_error", "sent_at", "updated_at"])
