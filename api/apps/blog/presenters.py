"""Sorties publiques du blog, textes résolus dans la langue demandée (repli anglais puis français)."""

from __future__ import annotations

import math
import re
from typing import Any, Final

from apps.blog.models import Article, Pillar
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
    }
    return body


def article_detail_out(article: Article, *, related: list[Article]) -> dict[str, Any]:
    locale = content_locale(article)
    written = written_locales(article)
    key_points = article.key_points.get(locale) or []
    return {
        **article_summary_out(article),
        "locales": written,
        "slugs": {loc: article.slug[loc] for loc in written if article.slug.get(loc)},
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
    }


def sitemap_entry_out(article: Article) -> dict[str, Any]:
    written = written_locales(article)
    return {
        "pillar": article.pillar.slug,
        "slugs": {loc: article.slug[loc] for loc in written if article.slug.get(loc)},
        "updated_at": article.updated_at,
    }
