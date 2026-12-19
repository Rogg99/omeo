"""File d'envoi des alertes d'administration (bot Telegram) : une ligne par message, rejouable."""

from __future__ import annotations

from typing import ClassVar

from django.db import models

from apps.core.models import BaseModel


class AlertCategory(models.TextChoices):
    MODERATION = "moderation"
    SECURITY = "security"
    FINANCE = "finance"
    SYSTEM = "system"


class Severity(models.TextChoices):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"


class DeliveryStatus(models.TextChoices):
    PENDING = "pending"
    SENT = "sent"
    FAILED = "failed"
    SKIPPED = "skipped"  # bot non configuré


class AdminAlert(BaseModel):
    category = models.CharField(max_length=12, choices=AlertCategory.choices)
    severity = models.CharField(max_length=8, choices=Severity.choices)
    dedup_key = models.CharField(max_length=160, blank=True, db_index=True)
    text = models.TextField()  # message déjà rendu en HTML Telegram, sans donnée personnelle en clair
    status = models.CharField(max_length=8, choices=DeliveryStatus.choices, default=DeliveryStatus.PENDING)
    attempts = models.PositiveSmallIntegerField(default=0)
    last_error = models.CharField(max_length=300, blank=True)
    sent_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(fields=["status", "created_at"], name="admin_alert_status_idx"),
        ]

    def __str__(self) -> str:
        return f"{self.category}/{self.severity} {self.status}"
