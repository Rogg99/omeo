"""
App d'annotation des scans (docs/produit/features/11-app-annotation.md).

- AnnotatorInvitation : code à usage unique remis par l'équipe, rattaché à un pays.
- Annotator : compte Omeo devenu annotateur, n'annote que les scans de son pays.
- AnnotationItem : une analyse photo proposée aux annotateurs, avec sa copie de photo
  anonymisée et ses compteurs. Les avis eux-mêmes sont des `foodscan.ScanReview`
  (source `annotation`) : consensus et garde-fous de foodscan s'appliquent tels quels.
- ControlSample : analyse tranchée dont la réponse est connue, glissée dans la file pour mesurer
  la fiabilité des annotateurs (F10).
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


class Tier(models.TextChoices):
    """Palier de fiabilité (F10). Le poids d'un avis dans le consensus en dépend."""

    CALIBRATING = "calibrating"  # moins de ANNOTATION_CALIBRATION_MIN avis jugés : avis à moitié
    GOOD = "good"  # 🟢
    WATCH = "watch"  # 🟡 avis comptés, avertissement
    RETRAIN = "retrain"  # 🟠 avis exclus, cartes guidées à réussir
    SUSPENDED = "suspended"  # 🔴 file fermée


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
    # Fiabilité (F10), recalculée par `score_annotator` à chaque avis jugé.
    tier = models.CharField(max_length=12, choices=Tier.choices, default=Tier.CALIBRATING)
    reliability = models.FloatField(null=True, blank=True)  # avis corrects / avis jugés, pondérés
    judged_count = models.PositiveIntegerField(default=0)
    tier_changed_at = models.DateTimeField(null=True, blank=True)
    # Après une remise à niveau réussie, le score repart de zéro : seuls les avis jugés après comptent.
    window_start = models.DateTimeField(null=True, blank=True)
    # Validateur du pays : tranche les analyses en désaccord (F8). Nommé par l'équipe.
    is_validator = models.BooleanField(default=False)
    # Motif montré sur l'écran de suspension (F14) : anomaly | reliability | team.
    suspended_reason = models.CharField(max_length=12, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["country", "status"])]


class ItemReason(models.TextChoices):
    REFUSED = "refused"  # l'usager a refusé le résultat de l'IA
    LOW_CONFIDENCE = "low_confidence"  # l'IA était peu sûre
    FIELD = "field"  # photo de terrain d'un annotateur (F7)


class ItemStatus(models.TextChoices):
    OPEN = "open"  # dans la file
    VERIFIED = "verified"  # assez d'annotateurs d'accord sur le plat
    UNUSABLE = "unusable"  # assez d'annotateurs jugent la photo inexploitable
    DISPUTED = "disputed"  # trop d'avis sans accord : à trancher par un validateur (lot 3)
    WITHDRAWN = "withdrawn"  # consentement retiré par l'usager : photo supprimée
    EXPIRED = "expired"  # sans verdict après ANNOTATION_EXPIRE_DAYS jours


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
    items = models.JSONField(default=list, blank=True)  # ingrédients du scan : [{food_id, label, grams}] (F6)
    # Copie anonymisée (JPEG ré-encodé, sans métadonnées) dans le bucket privé, prête quand media_ready.
    photo_key = models.CharField(max_length=255, blank=True)
    thumb_key = models.CharField(max_length=255, blank=True)
    media_ready = models.BooleanField(default=False)
    status = models.CharField(max_length=10, choices=ItemStatus.choices, default=ItemStatus.OPEN)
    priority = models.IntegerField(default=0)
    reviews_count = models.PositiveIntegerField(default=0)
    verdict_key = models.CharField(max_length=80, blank=True)
    decided_at = models.DateTimeField(null=True, blank=True)
    # Validateur qui a tranché (F8) ; vide pour un verdict de consensus.
    decided_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(
                fields=["country", "-priority", "created_at"],
                condition=Q(status="open", media_ready=True),
                name="annotation_queue_idx",
            ),
            models.Index(fields=["country", "predicted_key"]),
        ]


class ControlOrigin(models.TextChoices):
    CONSENSUS = "consensus"  # verdict unanime des annotateurs
    VALIDATOR = "validator"  # décision d'un validateur


class ControlSample(BaseModel):
    """
    Photo de contrôle : une analyse tranchée, dont la réponse est connue, remise dans la file sans
    marque distinctive. La copie de photo est celle de l'analyse : un retrait du consentement la retire.
    """

    item = models.OneToOneField(AnnotationItem, on_delete=models.CASCADE, related_name="control")
    country = models.CharField(max_length=2)
    # Plat attendu ; vide quand la bonne réponse est « photo inexploitable ».
    expected_key = models.CharField(max_length=80, blank=True)
    expected_label = models.CharField(max_length=80, blank=True)
    origin = models.CharField(max_length=10, choices=ControlOrigin.choices)
    is_active = models.BooleanField(default=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["country", "is_active"])]


class FieldPhoto(BaseModel):
    """
    Photo de terrain (F7) : un annotateur photographie son propre repas et donne le plat. L'analyse passe
    par le scan habituel ; une fois faite, elle entre dans la file et le plat de l'auteur y compte comme
    un avis (il sait ce qu'il mange).
    """

    annotator = models.ForeignKey(Annotator, on_delete=models.CASCADE, related_name="field_photos")
    analysis_id = models.UUIDField(unique=True)
    dish_key = models.CharField(max_length=80)
    dish_label = models.CharField(max_length=80)
    portion = models.CharField(max_length=6, blank=True)
    enqueued_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["annotator", "-created_at"])]


class WarningKind(models.TextChoices):
    """Avertissements de l'annotateur (F14) : expliqués, jamais bloquants sauf suspension."""

    TIER_WATCH = "tier_watch"  # passage en 🟡
    TOO_FAST = "too_fast"  # avis sous ANNOTATION_MIN_REVIEW_MS
    SAME_ANSWERS = "same_answers"  # réponses toutes identiques
    RETRAIN = "retrain"  # passage en 🟠
    SUSPENDED = "suspended"  # 🔴
    TIER_UP = "tier_up"  # remontée de palier (message positif)


class AnnotatorWarning(BaseModel):
    annotator = models.ForeignKey(Annotator, on_delete=models.CASCADE, related_name="warnings")
    kind = models.CharField(max_length=14, choices=WarningKind.choices)
    # Chiffres de l'explication (score, nombre d'avis trop rapides…) ; jamais de donnée d'un autre usager.
    params = models.JSONField(default=dict, blank=True)
    read_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["annotator", "-created_at"])]


class ReliabilitySnapshot(models.Model):
    """Score et palier figés chaque jour (courbe sur 4 semaines, F14 et F16)."""

    annotator = models.ForeignKey(Annotator, on_delete=models.CASCADE, related_name="snapshots")
    day = models.DateField()
    reliability = models.FloatField(null=True, blank=True)
    tier = models.CharField(max_length=12, choices=Tier.choices)
    judged_count = models.PositiveIntegerField(default=0)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["annotator", "day"], name="annotation_snapshot_unique_day")
        ]

    def __str__(self) -> str:
        return f"{self.annotator_id} {self.day} {self.tier}"
