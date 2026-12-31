"""
Moteur marketing (docs/produit/marketing.md) : attribution, cycle de vie, rétention, calendrier des temps forts,
studio (visuels, vidéos), diffusion, partenaires, écoute des usagers et publicité payante.

Aucune donnée de santé ni de repas n'entre ici : seulement des agrégats, des segments et des identifiants.
"""

from __future__ import annotations

from typing import ClassVar

from django.conf import settings
from django.db import models
from django.db.models import Q

from apps.core.i18n import I18nTextField
from apps.core.models import BaseModel

# ───────────────────────── M1 : attribution et sollicitations ─────────────────────────


class Attribution(BaseModel):
    """D'où vient l'usager : lien suivi, code d'invitation, code partenaire, référent du store. Une ligne par compte."""

    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="attribution")
    source = models.CharField(max_length=60, blank=True)
    medium = models.CharField(max_length=60, blank=True)
    campaign = models.CharField(max_length=80, blank=True)
    link = models.ForeignKey("TrackedLink", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    partner = models.ForeignKey("Partner", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    invite_code = models.CharField(max_length=10, blank=True)
    promo_code = models.CharField(max_length=40, blank=True)
    store_referrer = models.CharField(max_length=255, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["source", "medium", "campaign"])]


class TouchChannel(models.TextChoices):
    PUSH = "push"
    EMAIL = "email"
    WHATSAPP = "whatsapp"


class Touch(BaseModel):
    """Une sollicitation marketing envoyée à un usager : sert aux plafonds (§ 5.3) et à la mesure."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="marketing_touches")
    channel = models.CharField(max_length=8, choices=TouchChannel.choices)
    kind = models.CharField(max_length=40)  # lifecycle:j2, moment:ramadan, retention:offer…
    ref = models.CharField(max_length=120, blank=True)
    dedupe_key = models.CharField(max_length=160)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["user", "channel", "-created_at"])]
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["user", "dedupe_key"], name="marketing_touch_dedupe_uniq"),
        ]


class TrackedLink(BaseModel):
    """Lien court suivi (`/l/{slug}`) : redirige vers la cible avec les paramètres UTM, compte les clics."""

    slug = models.SlugField(max_length=40, unique=True)
    target_url = models.URLField(max_length=500)
    source = models.CharField(max_length=60)
    medium = models.CharField(max_length=60)
    campaign = models.CharField(max_length=80, blank=True)
    partner = models.ForeignKey("Partner", null=True, blank=True, on_delete=models.SET_NULL, related_name="links")
    publication = models.ForeignKey(
        "Publication", null=True, blank=True, on_delete=models.SET_NULL, related_name="links"
    )
    clicks = models.PositiveIntegerField(default=0)
    signups = models.PositiveIntegerField(default=0)


# ───────────────────────── M2 : cycle de vie ─────────────────────────


class Engagement(BaseModel):
    """État marketing calculé chaque jour par usager : score de risque, paliers atteints, offres déjà utilisées."""

    user = models.OneToOneField(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="engagement")
    risk_score = models.PositiveSmallIntegerField(default=0)  # 0 à 100
    risk_factors = models.JSONField(default=list)
    computed_at = models.DateTimeField(null=True, blank=True)
    retention_offer_at = models.DateTimeField(null=True, blank=True)  # une offre de rétention par an au plus
    winback_attempts = models.PositiveSmallIntegerField(default=0)
    last_surprise_at = models.DateTimeField(null=True, blank=True)
    is_founder = models.BooleanField(default=False)  # prix fondateur (§ 4.2)
    is_ambassador = models.BooleanField(default=False)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["-risk_score"])]


# ───────────────────────── M2 bis : rétention ─────────────────────────


class CancelReason(models.TextChoices):
    TOO_EXPENSIVE = "too_expensive"
    NOT_USED = "not_used"
    SCAN_WRONG = "scan_wrong"
    GOAL_REACHED = "goal_reached"
    OTHER = "other"


class OfferKind(models.TextChoices):
    DISCOUNT = "discount"  # code promo à usage unique (pourcentage, N mois)
    PAUSE = "pause"  # mois offerts sur l'App Store et le site, pause native sur Google Play
    FREE_DAYS = "free_days"  # jours de Plus offerts
    PROGRAM = "program"  # programme « maintien » suggéré
    NONE = "none"


class OfferStatus(models.TextChoices):
    OFFERED = "offered"
    ACCEPTED = "accepted"
    DECLINED = "declined"
    EXPIRED = "expired"


class RetentionCase(BaseModel):
    """Parcours « avant de partir » : motif, offre proposée, réponse de l'usager. Ne bloque jamais la résiliation."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="retention_cases")
    subscription = models.ForeignKey(
        "billing.Subscription", null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )
    trigger = models.CharField(max_length=16)  # cancel_flow, store_cancel, refund_request, winback
    reason = models.CharField(max_length=14, choices=CancelReason.choices, blank=True)
    offer_kind = models.CharField(max_length=10, choices=OfferKind.choices, default=OfferKind.NONE)
    offer = models.JSONField(default=dict)  # {"percent": 50, "months": 3, "code": "…"} ou {"days": 30}
    status = models.CharField(max_length=9, choices=OfferStatus.choices, default=OfferStatus.OFFERED)
    decided_at = models.DateTimeField(null=True, blank=True)
    expires_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["user", "-created_at"])]


# ───────────────────────── M5 : calendrier et annonces ─────────────────────────


class MomentKind(models.TextChoices):
    RELIGIOUS = "religious"
    HEALTH_DAY = "health_day"
    NATIONAL = "national"
    SPORT = "sport"
    SEASON = "season"
    COMMERCIAL = "commercial"


class MomentStatus(models.TextChoices):
    PLANNED = "planned"
    PREPARING = "preparing"  # J-30 à J-8 : pièces prêtes, en attente
    RUNNING = "running"  # J-7 à J+3
    DONE = "done"
    SUSPENDED = "suspended"  # crise dans le pays


class MomentAudience(models.TextChoices):
    ALL = "all"
    FREE = "free"  # sans forfait Plus en cours (les abonnés n'ont rien à acheter)


class Moment(BaseModel):
    """Temps fort du calendrier (§ 8), pour une liste de pays (vide = tous)."""

    code = models.SlugField(max_length=60)
    kind = models.CharField(max_length=10, choices=MomentKind.choices)
    title = I18nTextField()
    message = I18nTextField()  # vœux ou message du jour J
    countries = models.JSONField(default=list)
    starts_on = models.DateField()
    ends_on = models.DateField()
    is_lunar = models.BooleanField(default=False)  # date à confirmer chaque année
    religious = models.BooleanField(default=False)  # coupable dans les réglages de l'usager
    weight = models.PositiveSmallIntegerField(default=50)  # arbitre deux temps forts simultanés
    deeplink = models.CharField(max_length=200, blank=True)
    promo = models.ForeignKey("billing.PromoCode", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    poster_key = models.CharField(max_length=255, blank=True)  # affiche (bucket public), dans l'app et l'email
    audience = models.CharField(max_length=4, choices=MomentAudience.choices, default=MomentAudience.ALL)
    status = models.CharField(max_length=10, choices=MomentStatus.choices, default=MomentStatus.PLANNED)
    steps_done = models.JSONField(default=list)  # étapes du déroulé déjà exécutées (j-30, j-14…)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["code", "starts_on"], name="marketing_moment_code_day_uniq"),
        ]
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["status", "starts_on"])]


class CountryFreeze(BaseModel):
    """Suspension de toute campagne d'un pays (deuil, catastrophe, crise) : levée par l'opérateur seulement."""

    country = models.CharField(max_length=2)
    reason = models.CharField(max_length=200)
    lifted_at = models.DateTimeField(null=True, blank=True)
    created_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, on_delete=models.SET_NULL, related_name="+")

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(
                fields=["country"], condition=Q(lifted_at__isnull=True), name="marketing_freeze_active_uniq"
            ),
        ]


class Announcement(BaseModel):
    """Annonce d'une version : notes du store, message « Nouveau dans Omeo », post et vidéo tirés des notes."""

    version = models.CharField(max_length=20, unique=True)
    notes = I18nTextField()
    countries = models.JSONField(default=list)
    status = models.CharField(max_length=10, default="draft")  # draft, approved, sent
    sent_at = models.DateTimeField(null=True, blank=True)


# ───────────────────────── M3 / M4 : studio ─────────────────────────


class AssetKind(models.TextChoices):
    POSTER = "poster"
    POST = "post"
    STORY = "story"
    BANNER = "banner"
    VIDEO = "video"


class AssetStatus(models.TextChoices):
    DRAFT = "draft"
    REJECTED = "rejected"  # refusé par le contrôle des garde-fous
    PENDING = "pending"  # attend l'opérateur (🔴)
    APPROVED = "approved"
    ARCHIVED = "archived"


class Template(BaseModel):
    """Modèle de marque versionné. Un nouveau modèle est validé une fois par l'opérateur, puis réutilisé seul."""

    code = models.SlugField(max_length=60, unique=True)
    kind = models.CharField(max_length=6, choices=AssetKind.choices)
    series = models.CharField(max_length=40, blank=True)  # vrai_ou_faux, recette_30s…
    spec = models.JSONField(default=dict)  # dimensions, zones de texte, scènes d'une vidéo
    approved_at = models.DateTimeField(null=True, blank=True)
    approved_by = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, on_delete=models.SET_NULL, related_name="+")


class Asset(BaseModel):
    """Pièce produite par le studio : un visuel SVG, ou une vidéo (storyboard, sous-titres, rendu)."""

    template = models.ForeignKey(Template, on_delete=models.PROTECT, related_name="assets")
    kind = models.CharField(max_length=6, choices=AssetKind.choices)
    locale = models.CharField(max_length=2)
    country = models.CharField(max_length=2, blank=True)
    moment = models.ForeignKey(Moment, null=True, blank=True, on_delete=models.SET_NULL, related_name="assets")
    texts = models.JSONField(default=dict)  # headline, body, cta…
    source_ref = models.CharField(max_length=80, blank=True)  # recipe:<id>, dish:<id>, release:<version>
    svg = models.TextField(blank=True)
    storyboard = models.JSONField(default=list)  # vidéos : scènes (durée, texte, visuel)
    subtitles = models.TextField(blank=True)  # SRT
    file_key = models.CharField(max_length=255, blank=True)  # rendu final (PNG, PDF, MP4) dans le stockage
    status = models.CharField(max_length=8, choices=AssetStatus.choices, default=AssetStatus.DRAFT)
    check_report = models.JSONField(default=dict)
    rejections = models.PositiveSmallIntegerField(default=0)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["status", "-created_at"])]


# ───────────────────────── M6 : diffusion ─────────────────────────


class PublicationChannel(models.TextChoices):
    TIKTOK = "tiktok"
    INSTAGRAM = "instagram"
    FACEBOOK = "facebook"
    YOUTUBE = "youtube"
    WHATSAPP_STATUS = "whatsapp"
    STORE = "store"
    BLOG = "blog"
    IN_APP = "in_app"


class PublicationStatus(models.TextChoices):
    SCHEDULED = "scheduled"
    PUBLISHED = "published"
    FAILED = "failed"
    CANCELED = "canceled"


class Publication(BaseModel):
    """Diffusion programmée d'une pièce sur un canal, avec son lien suivi et ses mesures."""

    asset = models.ForeignKey(Asset, on_delete=models.PROTECT, related_name="publications")
    channel = models.CharField(max_length=10, choices=PublicationChannel.choices)
    country = models.CharField(max_length=2, blank=True)
    caption = models.TextField(blank=True)
    variant = models.CharField(max_length=1, default="a")  # test A/B
    scheduled_at = models.DateTimeField()
    published_at = models.DateTimeField(null=True, blank=True)
    external_id = models.CharField(max_length=255, blank=True)
    status = models.CharField(max_length=9, choices=PublicationStatus.choices, default=PublicationStatus.SCHEDULED)
    error = models.CharField(max_length=300, blank=True)
    impressions = models.PositiveIntegerField(default=0)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["status", "scheduled_at"])]


# ───────────────────────── M7 : partenaires ─────────────────────────


class PartnerKind(models.TextChoices):
    GYM = "gym"
    NUTRITIONIST = "nutritionist"
    CLINIC = "clinic"
    PHARMACY = "pharmacy"
    COMPANY = "company"
    INSURER = "insurer"
    SCHOOL = "school"
    RESTAURANT = "restaurant"
    CREATOR = "creator"
    NGO = "ngo"
    EVENT = "event"


class PartnerStage(models.TextChoices):
    SPOTTED = "spotted"
    CONTACTED = "contacted"
    REPLIED = "replied"
    MEETING = "meeting"
    AGREED = "agreed"  # accord signé (🔴, opérateur)
    DECLINED = "declined"
    UNSUBSCRIBED = "unsubscribed"


class Partner(BaseModel):
    """Partenaire ou prospect. Coordonnées professionnelles publiques seulement ; désinscription respectée."""

    name = models.CharField(max_length=120)
    kind = models.CharField(max_length=12, choices=PartnerKind.choices)
    country = models.CharField(max_length=2)
    city = models.CharField(max_length=80, blank=True)
    website = models.URLField(blank=True)
    contact_email = models.EmailField(blank=True)
    audience_size = models.PositiveIntegerField(default=0)  # membres, salariés, abonnés
    notes = models.TextField(blank=True)
    score = models.PositiveSmallIntegerField(default=0)
    stage = models.CharField(max_length=12, choices=PartnerStage.choices, default=PartnerStage.SPOTTED)
    promo = models.ForeignKey("billing.PromoCode", null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    reward = models.CharField(max_length=120, blank=True)  # commission, mois offerts… (décidé par l'opérateur)
    last_contact_at = models.DateTimeField(null=True, blank=True)
    next_followup_at = models.DateTimeField(null=True, blank=True)
    followups = models.PositiveSmallIntegerField(default=0)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(fields=["stage", "-score"]),
            models.Index(fields=["next_followup_at"]),
        ]


class OutreachStatus(models.TextChoices):
    DRAFT = "draft"
    SENT = "sent"
    FAILED = "failed"


class Outreach(BaseModel):
    """Message à un partenaire, rédigé par le Gestionnaire, envoyé dans le plafond quotidien."""

    partner = models.ForeignKey(Partner, on_delete=models.CASCADE, related_name="outreach")
    step = models.PositiveSmallIntegerField(default=0)  # 0 = premier contact, puis relances
    subject = models.CharField(max_length=160)
    body = models.TextField()
    status = models.CharField(max_length=6, choices=OutreachStatus.choices, default=OutreachStatus.DRAFT)
    sent_at = models.DateTimeField(null=True, blank=True)


# ───────────────────────── M8 : écoute ─────────────────────────


class SurveyResponse(BaseModel):
    """Question de satisfaction (0 à 10) à J30 puis tous les 3 mois, avec un commentaire facultatif."""

    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="survey_responses")
    score = models.PositiveSmallIntegerField()
    comment = models.CharField(max_length=500, blank=True)
    country = models.CharField(max_length=2, blank=True)
    tier = models.CharField(max_length=5, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["user", "-created_at"])]


class ListeningReport(BaseModel):
    """Rapport mensuel « ce que disent les usagers » (agrégé, sans donnée personnelle)."""

    month = models.DateField(unique=True)  # premier jour du mois
    body = models.JSONField(default=dict)


# ───────────────────────── M9 : publicité payante ─────────────────────────


class AdCampaignStatus(models.TextChoices):
    PENDING = "pending"  # attend l'opérateur (au-delà du plafond, ou nouveau pays)
    ACTIVE = "active"
    PAUSED = "paused"
    ENDED = "ended"


class AdCampaign(BaseModel):
    """Campagne publicitaire (Meta, TikTok) : audience par segment agrégé, budget plafonné, pause automatique."""

    name = models.CharField(max_length=120)
    platform = models.CharField(max_length=10)  # meta, tiktok, google
    country = models.CharField(max_length=2)
    segment = models.JSONField(default=dict)  # langue, objectif, âge : jamais une liste de personnes
    daily_budget_cents = models.PositiveIntegerField()
    total_budget_cents = models.PositiveIntegerField()
    spent_cents = models.PositiveIntegerField(default=0)
    installs = models.PositiveIntegerField(default=0)
    subscribers = models.PositiveIntegerField(default=0)
    status = models.CharField(max_length=7, choices=AdCampaignStatus.choices, default=AdCampaignStatus.PENDING)
    paused_reason = models.CharField(max_length=120, blank=True)
    link = models.ForeignKey(TrackedLink, null=True, blank=True, on_delete=models.SET_NULL, related_name="+")
    starts_on = models.DateField()
    ends_on = models.DateField()


class AdSpend(BaseModel):
    """Dépense déclarée d'un jour (import de la régie ou saisie)."""

    campaign = models.ForeignKey(AdCampaign, on_delete=models.CASCADE, related_name="spend")
    day = models.DateField()
    spent_cents = models.PositiveIntegerField()
    installs = models.PositiveIntegerField(default=0)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["campaign", "day"], name="marketing_adspend_day_uniq"),
        ]


# ───────────────────────── Journal des décisions ─────────────────────────


class Decision(BaseModel):
    """Chaque décision du moteur : niveau (🟢🟡🟠🔴), décideur, action, résultat (§ 6). Ajout seul."""

    level = models.CharField(max_length=8)  # simple, warning, medium, critical
    decider = models.CharField(max_length=12)  # rule, gestionnaire, operator
    action = models.CharField(max_length=60)
    target_type = models.CharField(max_length=40, blank=True)
    target_id = models.CharField(max_length=64, blank=True)
    detail = models.JSONField(default=dict)
    resolved_at = models.DateTimeField(null=True, blank=True)
    outcome = models.CharField(max_length=12, blank=True)  # done, approved, refused, pending

    class Meta:
        indexes: ClassVar[list[models.Index]] = [models.Index(fields=["level", "outcome", "-created_at"])]
