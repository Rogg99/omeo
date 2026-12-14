"""Offres, quotas, essai, jours offerts, abonnements, paiements, codes promo et événements des stores."""

from __future__ import annotations

from typing import ClassVar

from django.conf import settings
from django.db import models
from django.db.models import Q

from apps.core.i18n import I18nTextField
from apps.core.models import BaseModel


class PlanTier(models.TextChoices):
    TRIAL = "trial"
    FREE = "free"
    PLUS = "plus"


class Interval(models.TextChoices):
    MONTH = "month"
    YEAR = "year"
    NONE = "none"


class Plan(BaseModel):
    code = models.CharField(max_length=24, unique=True)
    name = I18nTextField()
    price_cents = models.PositiveIntegerField(default=0)
    currency = models.CharField(max_length=3, default="USD")
    interval = models.CharField(max_length=5, choices=Interval.choices, default=Interval.NONE)
    is_featured = models.BooleanField(default=False)
    is_public = models.BooleanField(default=False)  # affichée dans le catalogue public (site, app)
    store_product_ids = models.JSONField(default=dict)
    # Produit du forfait chez chaque agrégateur web : {"chariow": "prd_… ou lien de paiement", "stripe": "price_…"}
    web_product_ids = models.JSONField(default=dict, blank=True)
    active = models.BooleanField(default=True)

    @property
    def tier(self) -> str:
        if self.code.startswith("plus"):
            return PlanTier.PLUS
        return self.code


class QuotaFeature(models.TextChoices):
    PHOTO_ANALYSIS = "photo_analysis"
    TEXT_ANALYSIS = "text_analysis"
    CHALLENGES_ACTIVE = "challenges_active"


class QuotaPeriod(models.TextChoices):
    DAY = "day"
    MONTH = "month"
    TRIAL = "trial"


class QuotaRule(BaseModel):
    plan_tier = models.CharField(max_length=5, choices=PlanTier.choices)
    feature = models.CharField(max_length=20, choices=QuotaFeature.choices)
    limit = models.PositiveIntegerField(null=True, blank=True)  # vide = illimité
    period = models.CharField(max_length=5, choices=QuotaPeriod.choices)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["plan_tier", "feature"], name="quota_rule_tier_feature_uniq"),
        ]


class QuotaUsage(BaseModel):
    """Consommation d'un quota sur une période. Verrouillée (`SELECT … FOR UPDATE`) à chaque décompte."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="quota_usages")
    feature = models.CharField(max_length=20, choices=QuotaFeature.choices)
    period_start = models.DateField()
    used = models.PositiveIntegerField(default=0)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["user", "feature", "period_start"], name="quota_usage_uniq"),
        ]


class TrialSource(models.TextChoices):
    SIGNUP = "signup"
    REFERRAL = "referral"


class Trial(BaseModel):
    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="trial")
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    extended_by_days = models.PositiveSmallIntegerField(default=0)
    source = models.CharField(max_length=8, choices=TrialSource.choices, default=TrialSource.SIGNUP)


class GrantReason(models.TextChoices):
    REFERRAL = "referral"
    SUPPORT = "support"
    PROMO = "promo"


class GrantedDays(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="granted_days")
    days = models.PositiveSmallIntegerField()
    reason = models.CharField(max_length=8, choices=GrantReason.choices)
    ref_id = models.CharField(max_length=64, blank=True)
    starts_at = models.DateTimeField()
    ends_at = models.DateTimeField()
    created_by = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["user", "-ends_at"])]


class Channel(models.TextChoices):
    GOOGLE_PLAY = "google_play"
    APP_STORE = "app_store"
    WEB = "web"
    GRANT = "grant"


class SubscriptionStatus(models.TextChoices):
    TRIAL = "trial"
    ACTIVE = "active"
    GRACE = "grace"
    CANCELED = "canceled"
    EXPIRED = "expired"
    REFUNDED = "refunded"


ENTITLING_STATUSES: tuple[str, ...] = (
    SubscriptionStatus.TRIAL,
    SubscriptionStatus.ACTIVE,
    SubscriptionStatus.GRACE,
    SubscriptionStatus.CANCELED,  # résilié : l'accès court jusqu'à la fin de la période payée
)


class Subscription(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="subscriptions")
    plan = models.ForeignKey(Plan, on_delete=models.PROTECT, related_name="+")
    channel = models.CharField(max_length=12, choices=Channel.choices)
    status = models.CharField(max_length=10, choices=SubscriptionStatus.choices)
    current_period_start = models.DateTimeField()
    current_period_end = models.DateTimeField(db_index=True)
    auto_renew = models.BooleanField(default=True)
    external_id = models.CharField(max_length=255)
    raw = models.JSONField(default=dict)
    last_event_at = models.DateTimeField(null=True, blank=True)  # ignore les notifications plus anciennes (désordre)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["channel", "external_id"], name="subscription_channel_external_uniq"),
        ]
        indexes: ClassVar[list[models.Index]] = [
            models.Index(
                fields=["user", "current_period_end"],
                condition=Q(status__in=["trial", "active", "grace", "canceled"]),
                name="subscription_entitling_idx",
            ),
        ]


class PaymentStatus(models.TextChoices):
    SUCCEEDED = "succeeded"
    FAILED = "failed"
    REFUNDED = "refunded"
    PENDING = "pending"


class Payment(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="payments")
    subscription = models.ForeignKey(
        Subscription, null=True, blank=True, on_delete=models.SET_NULL, related_name="payments"
    )
    channel = models.CharField(max_length=12, choices=Channel.choices)
    amount_cents = models.IntegerField()
    currency = models.CharField(max_length=3, default="USD")
    status = models.CharField(max_length=10, choices=PaymentStatus.choices)
    external_id = models.CharField(max_length=255, unique=True)
    paid_at = models.DateTimeField()
    receipt_url = models.URLField(blank=True)
    description = models.CharField(max_length=120, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["user", "-paid_at"])]


class Refund(BaseModel):
    payment = models.ForeignKey(Payment, on_delete=models.PROTECT, related_name="refunds")
    amount_cents = models.PositiveIntegerField()
    reason = models.CharField(max_length=500)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.PROTECT, related_name="+")
    external_id = models.CharField(max_length=255, blank=True)


class PromoKind(models.TextChoices):
    PERCENT = "percent"
    AMOUNT = "amount"
    FREE_DAYS = "free_days"


class PromoCode(BaseModel):
    """Utilisable sur le paiement web uniquement."""

    code = models.CharField(max_length=40, unique=True)
    kind = models.CharField(max_length=9, choices=PromoKind.choices)
    value = models.PositiveIntegerField()
    plans = models.ManyToManyField(Plan, blank=True, related_name="+")
    max_redemptions = models.PositiveIntegerField(null=True, blank=True)
    redeemed_count = models.PositiveIntegerField(default=0)
    valid_from = models.DateTimeField(null=True, blank=True)
    valid_until = models.DateTimeField(null=True, blank=True)
    active = models.BooleanField(default=True)


class PromoRedemption(BaseModel):
    promo = models.ForeignKey(PromoCode, on_delete=models.PROTECT, related_name="redemptions")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    payment = models.ForeignKey(Payment, null=True, blank=True, on_delete=models.SET_NULL, related_name="+")

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["promo", "user"], name="promo_redemption_uniq"),
        ]


class WebhookProvider(models.TextChoices):
    GOOGLE_PLAY = "google_play"
    APP_STORE = "app_store"
    PAYMENTS = "payments"


class WebhookEvent(BaseModel):
    """Garantit l'idempotence : un événement déjà reçu n'est jamais retraité."""

    provider = models.CharField(max_length=12, choices=WebhookProvider.choices)
    event_id = models.CharField(max_length=255)
    type = models.CharField(max_length=80)
    payload = models.JSONField()
    occurred_at = models.DateTimeField(null=True, blank=True)
    processed_at = models.DateTimeField(null=True, blank=True)
    error = models.TextField(blank=True)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["provider", "event_id"], name="webhook_event_uniq"),
        ]
