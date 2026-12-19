"""Création des alertes : mise en forme commune, dédoublonnage, envoi différé après la transaction."""

from __future__ import annotations

from datetime import timedelta

from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.alerts.models import AdminAlert, AlertCategory, Severity
from apps.alerts.telegram import esc

SEVERITY_ICONS = {
    Severity.LOW: "🟡",
    Severity.MEDIUM: "🟠",
    Severity.HIGH: "🔴",
    Severity.CRITICAL: "🚨",
}
SEPARATOR = "━━━━━━━━━━━━"
DEDUP_WINDOW = timedelta(hours=1)


def admin_url(path: str) -> str:
    return f"{settings.ADMIN_PUBLIC_URL.rstrip('/')}/{path.lstrip('/')}"


def mask_email(email: str) -> str:
    """j***@gmail.com : assez pour reconnaître, pas assez pour divulguer."""
    local, _, domain = email.partition("@")
    if not domain:
        return "***"
    return f"{local[:1]}***@{domain}"


def render(
    *,
    severity: str,
    title: str,
    fields: list[tuple[str, object]] | None = None,
    actions: list[str] | None = None,
    path: str = "",
) -> str:
    """Message standard : titre, détails, actions numérotées, lien vers l'admin. Toute valeur est échappée."""
    lines = [f"{SEVERITY_ICONS[Severity(severity)]} <b>{esc(title)}</b>", SEPARATOR]
    lines += [f"{esc(label)} : {esc(value)}" for label, value in fields or []]
    if actions:
        lines += ["", "<b>À faire :</b>"]
        lines += [f"{index}. {esc(action)}" for index, action in enumerate(actions, start=1)]
    if path:
        lines += ["", f"🔗 {esc(admin_url(path))}"]
    return "\n".join(lines)


def notify(*, category: str, severity: str, text: str, dedup_key: str = "") -> AdminAlert | None:
    """Met l'alerte en file ; l'envoi part après la validation de la transaction en cours.

    Une même `dedup_key` n'est envoyée qu'une fois par heure.
    """
    if dedup_key and AdminAlert.objects.filter(
        dedup_key=dedup_key, created_at__gte=timezone.now() - DEDUP_WINDOW
    ).exists():
        return None
    alert = AdminAlert.objects.create(
        category=AlertCategory(category), severity=Severity(severity), text=text, dedup_key=dedup_key
    )
    from apps.alerts.tasks import send_alert  # import tardif : tasks importe ce module

    transaction.on_commit(lambda: send_alert.delay(str(alert.id)))
    return alert
