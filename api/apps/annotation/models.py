"""
App d'annotation des scans (docs/produit/features/11-app-annotation.md).

- AnnotatorInvitation : code à usage unique remis par l'équipe, rattaché à un pays.
- Annotator : compte Omeo devenu annotateur, n'annote que les scans de son pays.
- AnnotationItem : une analyse photo proposée aux annotateurs, avec sa copie de photo
  anonymisée et ses compteurs. Les avis eux-mêmes sont des `foodscan.ScanReview`
  (source `annotation`) : consensus et garde-fous de foodscan s'appliquent tels quels.
"""

from __future__ import annotations

from typing import ClassVar

from django.conf import settings
from django.db import models
from django.db.models import Q

from apps.core.models import BaseModel


class AnnotatorStatus(models.TextChoices):
    ACTIVE = "active"
    SUSPENDED = "suspended"


class AnnotatorInvitation(BaseModel):
    # Seule l'empreinte SHA-256 du code est stockée : le code n'est montré qu'une fois, à la création.
    code_hash = models.CharField(max_length=64, unique=True)
    country = models.CharField(max_length=2)
    note = models.CharField(max_length=80, blank=True)
    invited_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    expires_at = models.DateTimeField()
    accepted_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )
    accepted_at = models.DateTimeField(null=True, blank=True)
    revoked_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["-created_at"])]


class Annotator(BaseModel):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="annotator")
    country = models.CharField(max_length=2)
    status = models.CharField(max_length=10, choices=AnnotatorStatus.choices, default=AnnotatorStatus.ACTIVE)
    invitation = models.ForeignKey(
        AnnotatorInvitation, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["country", "status"])]


class ItemReason(models.TextChoices):
    REFUSED = "refused"  # l'usager a refusé le résultat de l'IA
    LOW_CONFIDENCE = "low_confidence"  # l'IA était peu sûre


class ItemStatus(models.TextChoices):
    OPEN = "open"  # dans la file
    VERIFIED = "verified"  # assez d'annotateurs d'accord sur le plat
    UNUSABLE = "unusable"  # assez d'annotateurs jugent la photo inexploitable
    DISPUTED = "disputed"  # trop d'avis sans accord : à trancher par un validateur (lot 3)
    WITHDRAWN = "withdrawn"  # consentement retiré par l'usager : photo supprimée


class AnnotationItem(BaseModel):
    # Une seule entrée par analyse ; pas de clé étrangère vers meals (lu par ses présentateurs).
    analysis_id = models.UUIDField(unique=True)
    # Auteur du scan : jamais exposé, sert à ne pas lui montrer sa propre photo. Supprimé avec son compte.
    owner = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    country = models.CharField(max_length=2)
    reason = models.CharField(max_length=14, choices=ItemReason.choices)
    predicted_key = models.CharField(max_length=80)
    predicted_label = models.CharField(max_length=80)
    confidence = models.FloatField(default=0.0)
    low_confidence = models.BooleanField(default=False)
    alternatives = models.JSONField(default=list, blank=True)  # [{key, label, probability_percent}]
    # Copie anonymisée (JPEG ré-encodé, sans métadonnées) dans le bucket privé, prête quand media_ready.
    photo_key = models.CharField(max_length=255, blank=True)
    thumb_key = models.CharField(max_length=255, blank=True)
    media_ready = models.BooleanField(default=False)
    status = models.CharField(max_length=10, choices=ItemStatus.choices, default=ItemStatus.OPEN)
    priority = models.IntegerField(default=0)
    reviews_count = models.PositiveIntegerField(default=0)
    verdict_key = models.CharField(max_length=80, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(
                fields=["country", "-priority", "created_at"],
                condition=Q(status="open", media_ready=True),
                name="annotation_queue_idx",
            ),
            models.Index(fields=["country", "predicted_key"]),
        ]
