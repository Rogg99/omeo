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


class PayoutMethod(BaseModel):
    """
    Profil de paiement mobile money de l'annotateur (F15), obligatoire avant d'annoter. Numéro et noms
    chiffrés au repos (Fernet, apps.core.crypto), jamais journalisés. Un nouveau numéro ou opérateur
    attend en `pending_*` jusqu'à la saisie du code SMS.
    """

    annotator = models.OneToOneField(Annotator, on_delete=models.CASCADE, related_name="payout_method")
    operator = models.CharField(max_length=20, blank=True)
    phone = models.TextField(blank=True)  # chiffré, format E.164
    phone_last4 = models.CharField(max_length=4, blank=True)
    holder_name = models.TextField(blank=True)  # chiffré
    legal_name = models.TextField(blank=True)  # chiffré
    owner_confirmed = models.BooleanField(default=False)
    verified_at = models.DateTimeField(null=True, blank=True)
    # Coordonnées vérifiées modifiées : signalé dans le rapport de paie de la semaine.
    changed_at = models.DateTimeField(null=True, blank=True)
    pending_operator = models.CharField(max_length=20, blank=True)
    pending_phone = models.TextField(blank=True)  # chiffré
    code_hash = models.CharField(max_length=64, blank=True)
    code_expires_at = models.DateTimeField(null=True, blank=True)
    code_attempts = models.PositiveSmallIntegerField(default=0)
    codes_sent_on = models.DateField(null=True, blank=True)
    codes_sent = models.PositiveSmallIntegerField(default=0)


class StatementStatus(models.TextChoices):
    TO_PAY = "to_pay"
    BELOW_MINIMUM = "below_minimum"  # cumulé sur le relevé suivant
    FROZEN = "frozen"  # compte suspendu : ne pas payer
    EMPTY = "empty"  # aucun retour correct ni cumul
    PAID = "paid"  # paiement fait hors Omeo, enregistré avec référence et preuve (F16)


class PayrollStatement(BaseModel):
    """
    Relevé hebdomadaire figé à la clôture (F15). Montants en centimes de dollar, jamais modifiés ensuite :
    une erreur se corrige par une régularisation sur le relevé suivant.
    """

    annotator = models.ForeignKey(Annotator, on_delete=models.PROTECT, related_name="statements")
    week_start = models.DateField()  # lundi, heure locale de l'annotateur
    correct_count = models.PositiveIntegerField(default=0)
    earned_cents = models.PositiveIntegerField(default=0)
    carried_in_cents = models.PositiveIntegerField(default=0)
    adjustment_cents = models.IntegerField(default=0)  # régularisation (fraude, erreur), visible
    total_cents = models.PositiveIntegerField(default=0)
    carry_out_cents = models.PositiveIntegerField(default=0)  # reporté sur le relevé suivant
    status = models.CharField(max_length=14, choices=StatementStatus.choices)
    over_cap = models.BooleanField(default=False)  # au-dessus du plafond : examen manuel avant paiement
    payout_changed = models.BooleanField(default=False)  # coordonnées modifiées pendant la semaine

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["annotator", "week_start"], name="annotation_statement_unique_week")
        ]
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["week_start", "status"])]


class PayrollReport(BaseModel):
    """Rapport Telegram du lundi : un seul par semaine (l'admin pourra le renvoyer, lot 8)."""

    week_start = models.DateField(unique=True)
    sent_at = models.DateTimeField(null=True, blank=True)
    messages = models.PositiveSmallIntegerField(default=0)


class PayrollPayment(BaseModel):
    """
    Enregistrement d'un paiement fait hors Omeo (F16) : jamais un transfert. Irréversible dans l'admin ;
    une erreur se corrige par une annulation motivée qui garde la ligne et sa preuve.
    """

    statement = models.ForeignKey(PayrollStatement, on_delete=models.PROTECT, related_name="payments")
    reference = models.CharField(max_length=80)
    paid_on = models.DateField()
    proof_key = models.CharField(max_length=255)  # bucket privé, image ré-encodée sans métadonnées
    recorded_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    cancelled_at = models.DateTimeField(null=True, blank=True)
    cancelled_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.PROTECT, related_name="+"
    )
    cancel_reason = models.CharField(max_length=300, blank=True)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            # Une même référence opérateur ne sert qu'à un seul paiement en cours.
            models.UniqueConstraint(
                fields=["reference"],
                condition=models.Q(cancelled_at__isnull=True),
                name="annotation_payment_ref_unique",
            )
        ]


class PayrollAdjustment(BaseModel):
    """Régularisation visible (avis frauduleux, erreur), appliquée au relevé suivant de l'annotateur."""

    annotator = models.ForeignKey(Annotator, on_delete=models.PROTECT, related_name="adjustments")
    cents = models.IntegerField()  # négatif : retrait
    reason = models.CharField(max_length=300)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    statement = models.ForeignKey(
        PayrollStatement, null=True, blank=True, on_delete=models.PROTECT, related_name="adjustments"
    )
