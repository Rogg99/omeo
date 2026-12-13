"""Lectures du blog : articles publiés et parus (date passée), sans N+1."""

from __future__ import annotations

from django.db.models import Count, Prefetch, Q, QuerySet
from django.utils import timezone

from apps.blog.models import Article, Pillar, Quote
from apps.core.models import ContentStatus

HOME_LIMIT = 8
RELATED_LIMIT = 3


def _visible() -> Q:
    return Q(status=ContentStatus.PUBLISHED, published_at__lte=timezone.now())


def published_articles(*, pillar: str | None = None) -> QuerySet[Article]:
    queryset = Article.objects.filter(_visible()).select_related("pillar")
    if pillar:
        queryset = queryset.filter(pillar__slug=pillar)
    return queryset


def home_articles() -> list[Article]:
    return list(published_articles().order_by("-published_at", "-id")[:HOME_LIMIT])


def article_by_slug(*, slug: str) -> Article | None:
    """Article dont l'adresse, dans l'une ou l'autre langue, vaut `slug`."""
    return (
        published_articles()
        .filter(Q(slug__fr=slug) | Q(slug__en=slug))
        .prefetch_related(Prefetch("quotes", queryset=Quote.objects.select_related("source")), "sources")
        .first()
    )


def related_articles(article: Article) -> list[Article]:
    return list(
        published_articles(pillar=article.pillar.slug)
        .exclude(pk=article.pk)
        .order_by("-published_at", "-id")[:RELATED_LIMIT]
    )


def pillars() -> QuerySet[Pillar]:
    visible = Q(articles__status=ContentStatus.PUBLISHED, articles__published_at__lte=timezone.now())
    return Pillar.objects.annotate(articles_count=Count("articles", filter=visible))


def sitemap_articles() -> QuerySet[Article]:
    return published_articles().order_by("-published_at", "-id")
