"""Lectures du blog : articles publiés et parus (date passée), sans N+1."""

from __future__ import annotations

from typing import Any

from django.db.models import Count, Exists, OuterRef, Prefetch, Q, QuerySet, Value
from django.utils import timezone

from apps.blog.models import Article, ArticleLike, Comment, CommentLike, CommentStatus, Pillar, Quote
from apps.core.i18n import LOCALES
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
    """Article dont l'adresse, dans l'une des langues du contrat, vaut `slug`."""
    matches = Q()
    for locale in LOCALES:
        matches |= Q(**{f"slug__{locale}": slug})
    return (
        published_articles()
        .filter(matches)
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


# ───────────────────────── Interactions ─────────────────────────

REPLIES_PREVIEW = 2
REPLIES_MAX = 200


def article_liked(*, user: Any, article: Article) -> bool:
    return bool(user and user.is_authenticated) and ArticleLike.objects.filter(user=user, article=article).exists()


def _visible_comments(user: Any) -> Q:
    """Visibles, racines supprimées qui gardent des réponses, et commentaires en attente du lecteur lui-même."""
    rule = Q(status=CommentStatus.VISIBLE) | Q(status=CommentStatus.DELETED, replies_count__gt=0)
    if user and user.is_authenticated:
        rule |= Q(status=CommentStatus.PENDING, user=user)
    return rule


def _with_viewer(queryset: QuerySet[Comment], user: Any) -> QuerySet[Comment]:
    queryset = queryset.select_related("user__profile", "reply_to__profile")
    if user and user.is_authenticated:
        return queryset.annotate(liked=Exists(CommentLike.objects.filter(user=user, comment=OuterRef("pk"))))
    return queryset.annotate(liked=Value(False))


def root_comments(*, user: Any, article: Article) -> QuerySet[Comment]:
    return _with_viewer(Comment.objects.filter(_visible_comments(user), article=article, parent__isnull=True), user)


def replies_preview(*, user: Any, roots: list[Comment]) -> dict[Any, list[Comment]]:
    """Premières réponses de chaque racine de la page (ordre chronologique), en une requête."""
    if not roots:
        return {}
    queryset = Comment.objects.filter(_visible_comments(user), parent__in=[r.pk for r in roots])
    rows = _with_viewer(queryset.order_by("created_at", "id"), user)
    grouped: dict[Any, list[Comment]] = {}
    for row in rows:
        bucket = grouped.setdefault(row.parent_id, [])
        if len(bucket) < REPLIES_PREVIEW:
            bucket.append(row)
    return grouped


def replies(*, user: Any, root: Comment) -> list[Comment]:
    queryset = Comment.objects.filter(_visible_comments(user), parent=root).order_by("created_at", "id")
    return list(_with_viewer(queryset, user)[:REPLIES_MAX])


def comment_for(*, user: Any, comment_id: Any) -> Comment | None:
    """Commentaire d'un article paru, que le lecteur a le droit de voir."""
    return (
        _with_viewer(Comment.objects.filter(_visible_comments(user), pk=comment_id), user)
        .select_related("article")
        .filter(article__in=published_articles())
        .first()
    )
