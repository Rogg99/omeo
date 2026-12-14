"""
Boucle de suivi (Search Console, chaque dimanche) :
- performance de chaque article sur 28 jours, conservée pour comparer les périodes ;
- article en perte de vitesse (clics en baisse de 30 % ou plus, publié depuis 90 jours) : suggestion de mise à jour
  pour l'équipe (`Topic.refresh_of`), le bot ne réécrit jamais un article publié ;
- requêtes vues souvent mais mal classées et sans article : idées de sujets pour `topic_pick`.
Google publie les données avec environ 3 jours de retard : la période s'arrête 3 jours avant la date du calcul.
"""

from __future__ import annotations

import json
import logging
from collections.abc import Callable
from datetime import date, timedelta
from typing import Any, Final
from urllib.parse import quote, urlsplit

import httpx
from django.conf import settings
from django.db import transaction
from django.utils import timezone

from apps.blog.bot.topics import used_keywords
from apps.blog.bot.veille import best_pillar
from apps.blog.models import Article, ArticleSearchStat, Pillar, Topic, TopicStatus
from apps.core.models import ContentStatus

log = logging.getLogger(__name__)

SCOPE: Final = "https://www.googleapis.com/auth/webmasters.readonly"
API: Final = "https://searchconsole.googleapis.com/webmasters/v3/sites"
LAG_DAYS: Final = 3
WINDOW_DAYS: Final = 28
DECLINE_RATIO: Final = 0.7
DECLINE_MIN_CLICKS: Final = 20
DECLINE_MIN_AGE_DAYS: Final = 90
IDEA_MIN_IMPRESSIONS: Final = 100
IDEA_MIN_POSITION: Final = 8.0
IDEAS_PER_RUN: Final = 5

Fetch = Callable[[dict[str, Any]], list[dict[str, Any]]]


def _token() -> str:
    from google.auth.transport.requests import Request as GoogleRequest  # noqa: PLC0415 - seulement si configuré
    from google.oauth2 import service_account  # noqa: PLC0415

    info = json.loads(settings.SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON)
    credentials = service_account.Credentials.from_service_account_info(info, scopes=[SCOPE])  # type: ignore[no-untyped-call]
    credentials.refresh(GoogleRequest())  # type: ignore[no-untyped-call]
    return str(credentials.token)


def default_fetch() -> Fetch | None:
    if not settings.SEARCH_CONSOLE_SERVICE_ACCOUNT_JSON:
        return None
    token = _token()
    url = f"{API}/{quote(settings.SEARCH_CONSOLE_PROPERTY, safe='')}/searchAnalytics/query"

    def fetch(body: dict[str, Any]) -> list[dict[str, Any]]:
        response = httpx.post(url, json=body, headers={"Authorization": f"Bearer {token}"}, timeout=30.0)
        response.raise_for_status()
        return list(response.json().get("rows") or [])

    return fetch


def _window(end: date) -> tuple[str, str]:
    return (end - timedelta(days=WINDOW_DAYS - 1)).isoformat(), end.isoformat()


def _by_page(fetch: Fetch, end: date) -> dict[str, dict[str, float]]:
    start, stop = _window(end)
    rows = fetch(
        {
            "startDate": start,
            "endDate": stop,
            "dimensions": ["page"],
            "rowLimit": 5000,
            "dimensionFilterGroups": [
                {"filters": [{"dimension": "page", "operator": "contains", "expression": "/blog/"}]}
            ],
        }
    )
    return {r["keys"][0]: r for r in rows if r.get("keys")}


def _article_for(url: str) -> Article | None:
    parts = urlsplit(url).path.strip("/").split("/")
    if len(parts) != 4 or parts[1] != "blog":
        return None
    lang, _, _, slug = parts
    return Article.objects.filter(**{f"slug__{lang}": slug}).first()


def _aggregate(pages: dict[str, dict[str, float]]) -> dict[Article, dict[str, float]]:
    """Une ligne par article, toutes langues confondues (position moyenne pondérée par les impressions)."""
    out: dict[Article, dict[str, float]] = {}
    for url, row in pages.items():
        article = _article_for(url)
        if article is None:
            continue
        acc = out.setdefault(article, {"clicks": 0.0, "impressions": 0.0, "weighted": 0.0})
        acc["clicks"] += float(row.get("clicks", 0))
        acc["impressions"] += float(row.get("impressions", 0))
        acc["weighted"] += float(row.get("position", 0)) * float(row.get("impressions", 0))
    return out


def sync(*, fetch: Fetch | None = None, today: date | None = None) -> dict[str, int]:
    fetch = fetch or default_fetch()
    if fetch is None:
        return {"stats": 0, "refreshes": 0, "ideas": 0}
    end = (today or timezone.localdate()) - timedelta(days=LAG_DAYS)
    current = _aggregate(_by_page(fetch, end))
    previous = _aggregate(_by_page(fetch, end - timedelta(days=WINDOW_DAYS)))
    queries = fetch(
        {"startDate": _window(end)[0], "endDate": end.isoformat(), "dimensions": ["query"], "rowLimit": 1000}
    )
    with transaction.atomic():
        stats = _save_stats(current, end)
        refreshes = _flag_declines(current, previous)
        ideas = _ideas(queries)
    return {"stats": stats, "refreshes": refreshes, "ideas": ideas}


def _save_stats(current: dict[Article, dict[str, float]], end: date) -> int:
    for article, acc in current.items():
        position = acc["weighted"] / acc["impressions"] if acc["impressions"] else 0.0
        ArticleSearchStat.objects.update_or_create(
            article=article,
            period_end=end,
            defaults={
                "clicks": int(acc["clicks"]),
                "impressions": int(acc["impressions"]),
                "position": round(position, 2),
            },
        )
    return len(current)


def _flag_declines(current: dict[Article, dict[str, float]], previous: dict[Article, dict[str, float]]) -> int:
    cutoff = timezone.now() - timedelta(days=DECLINE_MIN_AGE_DAYS)
    flagged = 0
    for article, before in previous.items():
        clicks_now = current.get(article, {}).get("clicks", 0.0)
        if (
            article.status != ContentStatus.PUBLISHED
            or not article.published_at
            or article.published_at > cutoff
            or before["clicks"] < DECLINE_MIN_CLICKS
            or clicks_now >= before["clicks"] * DECLINE_RATIO
            or Topic.objects.filter(refresh_of=article, status=TopicStatus.IDEA).exists()
        ):
            continue
        title = (article.title or {}).get("fr") or next(iter((article.title or {}).values()), "")
        Topic.objects.create(
            title=f"Mettre à jour : {title}"[:200],
            pillar=article.pillar,
            refresh_of=article,
            rejection_reason=f"clics {int(before['clicks'])} → {int(clicks_now)} sur 28 jours"[:300],
        )
        flagged += 1
    return flagged


def _ideas(rows: list[dict[str, Any]]) -> int:
    pillars = list(Pillar.objects.all())
    used = used_keywords()
    created = 0
    for row in sorted(rows, key=lambda r: -float(r.get("impressions", 0))):
        if created >= IDEAS_PER_RUN:
            break
        query = str((row.get("keys") or [""])[0]).strip().lower()[:120]
        if (
            not query
            or query in used
            or float(row.get("impressions", 0)) < IDEA_MIN_IMPRESSIONS
            or float(row.get("position", 0)) < IDEA_MIN_POSITION
        ):
            continue
        pillar, _ = best_pillar(query, pillars)
        if pillar is None:
            continue
        Topic.objects.create(title=query.capitalize()[:200], keyword=query, pillar=pillar)
        used.add(query)
        created += 1
    return created
