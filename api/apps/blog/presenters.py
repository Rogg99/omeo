"""Sorties publiques du blog, textes résolus dans la langue demandée (repli anglais puis français)."""

from __future__ import annotations

import math
import re
from typing import Any, Final

from django.utils import timezone

from apps.blog.models import Article, Comment, CommentStatus, Pillar
from apps.core.i18n import LOCALES, active_locale, resolve
from apps.core.presenters import image_from_key

WORDS_PER_MINUTE: Final = 220
_WORD = re.compile(r"\w+")


def written_locales(article: Article) -> list[str]:
    """Langues dans lesquelles l'article est rédigé (pas seulement traduit par repli)."""
    return [locale for locale in LOCALES if article.body.get(locale)]


def content_locale(article: Article) -> str:
    """Langue du texte réellement servi : celle demandée si elle est rédigée, sinon le repli."""
    wanted = active_locale()
    written = written_locales(article)
    for candidate in (wanted, "en", "fr"):
        if candidate in written:
            return candidate
    return written[0] if written else wanted


def reading_minutes(markdown: str) -> int:
    return max(1, math.ceil(len(_WORD.findall(markdown)) / WORDS_PER_MINUTE))


def pillar_ref_out(pillar: Pillar) -> dict[str, Any]:
    return {"slug": pillar.slug, "name": resolve(pillar.name), "color": pillar.color}


def pillar_out(pillar: Pillar) -> dict[str, Any]:
    return {
        **pillar_ref_out(pillar),
        "description": resolve(pillar.description),
        "articles_count": int(getattr(pillar, "articles_count", 0)),
    }


def article_summary_out(article: Article) -> dict[str, Any]:
    locale = content_locale(article)
    body: dict[str, Any] = {
        "id": article.id,
        "slug": resolve(article.slug, locale),
        "locale": locale,
        "pillar": pillar_ref_out(article.pillar),
        "title": resolve(article.title, locale),
        "excerpt": resolve(article.excerpt, locale),
        "cover": image_from_key(article.cover_key),
        "cover_alt": resolve(article.cover_alt, locale),
        "reading_minutes": reading_minutes(resolve(article.body, locale)),
        "published_at": article.published_at,
        "updated_at": article.updated_at,
        "likes_count": article.likes_count,
        "comments_count": article.comments_count,
    }
    return body


def article_detail_out(article: Article, *, related: list[Article], liked: bool = False) -> dict[str, Any]:
    locale = content_locale(article)
    written = written_locales(article)
    key_points = article.key_points.get(locale) or []
    return {
        **article_summary_out(article),
        "locales": written,
        "slugs": {loc: article.slug[loc] for loc in written if article.slug.get(loc)},
        "cover_credit": article.cover_credit if article.cover_key and article.cover_credit.get("name") else None,
        "body": resolve(article.body, locale),
        "key_points": [str(point) for point in key_points],
        "faq": [
            {"question": resolve(item.get("question"), locale), "answer": resolve(item.get("answer"), locale)}
            for item in article.faq
        ],
        "quotes": [
            {"text": resolve(q.text, locale), "author": q.author, "source_url": q.source.url}
            for q in article.quotes.all()
        ],
        "sources": [
            {"title": s.title, "publisher": s.publisher, "url": s.url, "doi": s.doi or None, "year": s.year}
            for s in sorted(article.sources.all(), key=lambda s: s.title)
        ],
        "seo": {
            "title": resolve(article.seo_title, locale) or resolve(article.title, locale),
            "description": resolve(article.seo_description, locale) or resolve(article.excerpt, locale),
            "keyword": resolve(article.keyword, locale),
        },
        "author_name": article.author_name,
        "reviewed_by_name": article.reviewed_by_name or None,
        "related": [article_summary_out(r) for r in related],
        "liked": liked,
    }


def sitemap_entry_out(article: Article) -> dict[str, Any]:
    written = written_locales(article)
    return {
        "pillar": article.pillar.slug,
        "slugs": {loc: article.slug[loc] for loc in written if article.slug.get(loc)},
        "updated_at": article.updated_at,
    }


def _person(user: Any) -> dict[str, str] | None:
    """Prénom et initiale du nom : jamais l'identifiant ni le nom complet d'un utilisateur."""
    profile = getattr(user, "profile", None) if user else None
    if profile is None:
        return None
    last = f" {profile.last_name[:1].upper()}." if profile.last_name else ""
    return {"name": f"{profile.first_name}{last}", "initials": profile.initials}


def comment_out(comment: Comment, *, viewer: Any, replies: list[Comment] | None = None) -> dict[str, Any]:
    from apps.blog.services import EDIT_WINDOW  # noqa: PLC0415 - évite un import circulaire

    deleted = comment.status == CommentStatus.DELETED
    mine = bool(viewer and viewer.is_authenticated and comment.user_id == viewer.pk)
    reply_to = _person(comment.reply_to)
    body: dict[str, Any] = {
        "id": comment.id,
        "parent_id": comment.parent_id,
        "author": None if deleted else _person(comment.user),
        "body": "" if deleted else comment.body,
        "status": comment.status,
        "is_mine": mine,
        "liked": bool(getattr(comment, "liked", False)),
        "likes_count": comment.likes_count,
        "replies_count": comment.replies_count,
        "reply_to_name": reply_to["name"] if reply_to else None,
        "edited": comment.edited_at is not None,
        "can_edit": mine and not deleted and timezone.now() - comment.created_at <= EDIT_WINDOW,
        "created_at": comment.created_at,
    }
    if replies is not None:
        body["replies"] = [comment_out(r, viewer=viewer) for r in replies]
    return body
