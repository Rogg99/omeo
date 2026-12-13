"""Blog : piliers, articles, citations et sources. Seuls les articles `published` et déjà parus sont visibles."""

from __future__ import annotations

from typing import ClassVar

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
    author_name = models.CharField(max_length=120)
    reviewed_by_name = models.CharField(max_length=120, blank=True)
    sources = models.ManyToManyField(Source, blank=True, related_name="articles")
    status = models.CharField(max_length=10, choices=ContentStatus.choices, default=ContentStatus.DRAFT)
    published_at = models.DateTimeField(null=True, blank=True)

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
