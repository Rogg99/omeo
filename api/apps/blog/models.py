"""Blog : piliers, articles, citations et sources. Seuls les articles `published` et déjà parus sont visibles."""

from __future__ import annotations

from typing import ClassVar

from django.conf import settings
from django.db import models
from django.db.models.fields.json import KT

from apps.core.i18n import I18nTextField
from apps.core.models import BaseModel, ContentStatus


class Pillar(BaseModel):
    """Rubrique du blog (page centrale `/blog/<slug>`), dans l'ordre de la rotation de publication."""

    slug = models.SlugField(max_length=40, unique=True)
    name = I18nTextField()
    description = I18nTextField()
    color = models.CharField(max_length=7)  # #RRGGBB, pastille et couverture de repli
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering: ClassVar[list[str]] = ["order"]

    def __str__(self) -> str:
        return self.slug


class Source(BaseModel):
    """Référence citée (étude, recommandation officielle), réutilisable entre articles."""

    title = models.CharField(max_length=300)
    publisher = models.CharField(max_length=160)  # revue ou organisme
    url = models.URLField(max_length=500, unique=True)
    doi = models.CharField(max_length=120, blank=True)
    year = models.PositiveSmallIntegerField(null=True, blank=True)
    # Veille du bot : résumé, pertinence (0 à 1), rubrique pressentie, date de découverte
    summary = models.TextField(blank=True)
    score = models.FloatField(default=0)
    pillar = models.ForeignKey("Pillar", on_delete=models.SET_NULL, null=True, blank=True, related_name="+")
    found_at = models.DateTimeField(null=True, blank=True, db_index=True)

    def __str__(self) -> str:
        return self.title


class Article(BaseModel):
    """
    Article traduit : chaque texte est un `I18nText`. `slug` a une valeur par langue (mot-clé dans l'adresse) ;
    les langues présentes dans `body` sont les langues réellement rédigées.

    `key_points` : `{"fr": ["…"], "en": ["…"]}`. `faq` : `[{"question": I18nText, "answer": I18nText}]`.
    """

    pillar = models.ForeignKey(Pillar, on_delete=models.PROTECT, related_name="articles")
    slug = I18nTextField()
    title = I18nTextField()
    excerpt = I18nTextField()  # chapô, sert aussi de description par défaut
    body = I18nTextField()  # Markdown, titres à partir de ##
    key_points = models.JSONField(default=dict, blank=True)
    faq = models.JSONField(default=list, blank=True)
    seo_title = I18nTextField(blank=True)
    seo_description = I18nTextField(blank=True)
    keyword = I18nTextField(blank=True)
    cover_key = models.CharField(max_length=255, blank=True)
    cover_alt = I18nTextField(blank=True)
    cover_credit = models.JSONField(default=dict, blank=True)  # {name, url} : photographe (Unsplash)
    author_name = models.CharField(max_length=120)
    reviewed_by_name = models.CharField(max_length=120, blank=True)
    sources = models.ManyToManyField(Source, blank=True, related_name="articles")
    status = models.CharField(max_length=10, choices=ContentStatus.choices, default=ContentStatus.DRAFT)
    published_at = models.DateTimeField(null=True, blank=True)
    # Compteurs dénormalisés, tenus à jour dans la transaction de chaque écriture (services.py)
    likes_count = models.PositiveIntegerField(default=0)
    comments_count = models.PositiveIntegerField(default=0)  # commentaires et réponses visibles

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(fields=["status", "-published_at"], name="blog_article_listing"),
        ]
        constraints: ClassVar[list[models.BaseConstraint]] = [
            # Une adresse ne désigne qu'un article, dans chacune des deux langues rédigées
            models.UniqueConstraint(KT("slug__fr"), name="blog_article_slug_fr_uniq"),
            models.UniqueConstraint(KT("slug__en"), name="blog_article_slug_en_uniq"),
        ]

    def __str__(self) -> str:
        return self.slug.get("fr") or self.slug.get("en") or str(self.pk)


class Quote(BaseModel):
    """Citation réelle et sourcée, affichée en exergue. Jamais inventée : la source est obligatoire."""

    article = models.ForeignKey(Article, on_delete=models.CASCADE, related_name="quotes")
    text = I18nTextField()
    author = models.CharField(max_length=160)
    source = models.ForeignKey(Source, on_delete=models.PROTECT, related_name="+")
    order = models.PositiveSmallIntegerField(default=0)

    class Meta:
        ordering: ClassVar[list[str]] = ["order"]


class ArticleLike(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    article = models.ForeignKey(Article, on_delete=models.CASCADE, related_name="likes")

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["user", "article"], name="blog_article_like_uniq"),
        ]


class CommentStatus(models.TextChoices):
    VISIBLE = "visible"
    PENDING = "pending"  # filtre automatique : visible de son auteur seulement, en attente de modération
    HIDDEN = "hidden"  # masqué (signalements ou modération)
    DELETED = "deleted"  # supprimé par son auteur ou avec son compte, gardé pour ne pas casser le fil


class Comment(BaseModel):
    """
    Commentaire ou réponse (un seul niveau : `parent` est toujours un commentaire racine). `reply_to` est la
    personne mentionnée quand on répond à une réponse. `user` devient nul quand le compte est supprimé.
    """

    article = models.ForeignKey(Article, on_delete=models.CASCADE, related_name="comments")
    user = models.ForeignKey(settings.AUTH_USER_MODEL, null=True, on_delete=models.SET_NULL, related_name="+")
    parent = models.ForeignKey("self", null=True, blank=True, on_delete=models.CASCADE, related_name="replies")
    reply_to = models.ForeignKey(
        settings.AUTH_USER_MODEL, null=True, blank=True, on_delete=models.SET_NULL, related_name="+"
    )
    body = models.TextField(max_length=1000)
    status = models.CharField(max_length=8, choices=CommentStatus.choices, default=CommentStatus.VISIBLE)
    moderation_reason = models.CharField(max_length=40, blank=True)
    likes_count = models.PositiveIntegerField(default=0)
    replies_count = models.PositiveIntegerField(default=0)  # réponses visibles
    reports_count = models.PositiveIntegerField(default=0)
    edited_at = models.DateTimeField(null=True, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(fields=["article", "parent", "-created_at"], name="blog_comment_thread"),
            models.Index(fields=["status", "-created_at"], name="blog_comment_moderation"),
        ]


class CommentLike(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    comment = models.ForeignKey(Comment, on_delete=models.CASCADE, related_name="likes")

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["user", "comment"], name="blog_comment_like_uniq"),
        ]


class ReportReason(models.TextChoices):
    SPAM = "spam"
    ABUSE = "abuse"  # insulte, harcèlement
    MISINFORMATION = "misinformation"  # conseil de santé dangereux
    OTHER = "other"


class CommentReport(BaseModel):
    user = models.ForeignKey(settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name="+")
    comment = models.ForeignKey(Comment, on_delete=models.CASCADE, related_name="reports")
    reason = models.CharField(max_length=16, choices=ReportReason.choices)

    class Meta:
        constraints: ClassVar[list[models.BaseConstraint]] = [
            models.UniqueConstraint(fields=["user", "comment"], name="blog_comment_report_uniq"),
        ]


class TopicStatus(models.TextChoices):
    IDEA = "idea"  # réserve d'idées (bot ou équipe)
    DRAFTING = "drafting"  # choisi pour la semaine, rédaction à venir
    REVIEW = "review"  # brouillon écrit, à relire dans l'admin
    PUBLISHED = "published"
    REJECTED = "rejected"


class Topic(BaseModel):
    """Sujet d'article : choisi par le bot (rotation des rubriques, veille) ou ajouté par l'équipe."""

    title = models.CharField(max_length=200)
    keyword = models.CharField(max_length=120, blank=True)
    pillar = models.ForeignKey(Pillar, on_delete=models.PROTECT, related_name="topics")
    status = models.CharField(max_length=10, choices=TopicStatus.choices, default=TopicStatus.IDEA)
    sources = models.ManyToManyField(Source, blank=True, related_name="topics")
    article = models.OneToOneField(Article, on_delete=models.SET_NULL, null=True, blank=True, related_name="topic")
    # Suggestion de mise à jour d'un article publié (Search Console) : traitée par l'équipe, jamais par le bot.
    refresh_of = models.ForeignKey(Article, on_delete=models.CASCADE, null=True, blank=True, related_name="refreshes")
    attempts = models.PositiveSmallIntegerField(default=0)
    rejection_reason = models.CharField(max_length=300, blank=True)

    class Meta:
        indexes: ClassVar[list[models.Index]] = [
            models.Index(fields=["status", "created_at"], name="blog_topic_status")
        ]

    def __str__(self) -> str:
        return self.title


class GenerationLog(BaseModel):
    """Trace de chaque génération : modèle, version du prompt, coût, motif d'échec (pour améliorer les prompts)."""

    topic = models.ForeignKey(Topic, on_delete=models.CASCADE, related_name="generations")
    article = models.ForeignKey(Article, on_delete=models.SET_NULL, null=True, blank=True, related_name="generations")
    step = models.CharField(max_length=20)  # draft, translate
    model = models.CharField(max_length=120, blank=True)
    prompt_version = models.CharField(max_length=20)
    ok = models.BooleanField(default=False)
    error = models.CharField(max_length=500, blank=True)
    tokens_in = models.PositiveIntegerField(default=0)
    tokens_out = models.PositiveIntegerField(default=0)
    cost_usd_micros = models.PositiveBigIntegerField(null=True, blank=True)


class ArticleSearchStat(BaseModel):
    """Performance Google d'un article sur 28 jours glissants (Search Console), une ligne par fin de période."""

    article = models.ForeignKey(Article, on_delete=models.CASCADE, related_name="search_stats")
    period_end = models.DateField()
    clicks = models.PositiveIntegerField(default=0)
    impressions = models.PositiveIntegerField(default=0)
    position = models.FloatField(default=0)

    class Meta:
        constraints: ClassVar = [
            models.UniqueConstraint(fields=["article", "period_end"], name="blog_search_stat_unique"),
        ]
