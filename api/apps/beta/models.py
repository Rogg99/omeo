"""Testeurs bêta inscrits depuis le site : confirmation de l'email, validation par l'équipe, envoi des versions."""

from __future__ import annotations

from typing import ClassVar

from django.conf import settings
from django.db import models
from django.db.models.functions import Lower

from apps.core.models import BaseModel


class BetaPlatform(models.TextChoices):
    ANDROID = "android"
    IOS = "ios"


class BetaStatus(models.TextChoices):
    PENDING = "pending"  # email pas encore confirmé
    CONFIRMED = "confirmed"  # email confirmé, en attente de validation par l'équipe
    APPROVED = "approved"  # reçoit les versions bêta
    REJECTED = "rejected"
    UNSUBSCRIBED = "unsubscribed"


class BetaTester(BaseModel):
    email = models.EmailField()
    name = models.CharField(max_length=80, blank=True)
    platform = models.CharField(max_length=7, choices=BetaPlatform.choices)
    locale = models.CharField(max_length=5, default="fr")
    country = models.CharField(max_length=2, blank=True)
    status = models.CharField(max_length=12, choices=BetaStatus.choices, default=BetaStatus.PENDING)
    confirmed_at = models.DateTimeField(null=True, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)
    decided_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )
    last_version_sent = models.CharField(max_length=40, blank=True)
    last_sent_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(Lower("email"), name="beta_tester_email_ci_uniq"),
        ]
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["status", "-created_at"])]
