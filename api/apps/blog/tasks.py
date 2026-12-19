"""
Tâches du bot de blog (planifiées dans CELERY_BEAT_SCHEDULE) : veille lundi 06:00, sujet 08:00, brouillon 09:00,
publication mardi 07:00. La publication ne concerne que les articles validés par l'équipe (statut publié dans
l'admin, date venue) : elle rafraîchit le cache du site. Un brouillon du bot non validé glisse d'une semaine.
"""

from __future__ import annotations

import logging
from datetime import timedelta

import httpx
from celery import shared_task
from django.db import transaction
from django.utils import timezone

from apps.blog import indexnow
from apps.blog.bot import cover, search, topics, veille, writer
from apps.blog.models import Article, Topic, TopicStatus
from apps.core import settings_store
from apps.core.models import ContentStatus
from apps.core.tasks import revalidate_web

log = logging.getLogger(__name__)


def _enabled() -> bool:
    return bool(settings_store.get("blog.bot_enabled", True))


@shared_task(ignore_result=True)
def veille_scan() -> int:
    if not _enabled():
        return 0
    created = veille.scan()
    log.info("blog veille: %s new sources", created)
    return created


@shared_task(ignore_result=True)
def topic_pick() -> str | None:
    if not _enabled():
        return None
    topic = topics.pick()
    return str(topic.pk) if topic else None


@shared_task(ignore_result=True, soft_time_limit=900)
def draft_generate() -> str | None:
    if not _enabled():
        return None
    topic = Topic.objects.filter(status=TopicStatus.DRAFTING).select_related("pillar").first()
    if topic is None:
        return None
    result = writer.write(topic)
    if result.article is None:
        return None
    cover.attach(result.article, (result.article.keyword or {}).get("en") or topic.title)
    return str(result.article.pk)


@shared_task(ignore_result=True)
def publish() -> int:
    """Rafraîchit le site pour les articles validés dont l'heure est venue ; décale les brouillons du bot en attente."""
    now = timezone.now()
    with transaction.atomic():
        live = Topic.objects.filter(
            status=TopicStatus.REVIEW, article__status=ContentStatus.PUBLISHED, article__published_at__lte=now
        )
        count = live.update(status=TopicStatus.PUBLISHED, updated_at=now)
        pending = Article.objects.filter(author_name=writer.AUTHOR, status=ContentStatus.REVIEW, published_at__lte=now)
        for article in pending:
            article.published_at = (article.published_at or now) + timedelta(days=7)
            article.save(update_fields=["published_at", "updated_at"])
    if count:
        transaction.on_commit(lambda: revalidate_web.delay(["blog"]))
    return count


@shared_task(ignore_result=True)
def search_sync() -> dict[str, int]:
    """Search Console (dimanche) : statistiques, suggestions de mise à jour, idées de sujets."""
    try:
        result = search.sync()
    except (httpx.HTTPError, ValueError) as exc:
        log.warning("blog search console: %s", exc.__class__.__name__)
        return {}
    log.info("blog search console: %s", result)
    return result


@shared_task(ignore_result=True, autoretry_for=(httpx.HTTPError,), retry_backoff=True, retry_kwargs={"max_retries": 3})
def indexnow_ping(article_id: str) -> bool:
    """Programmé à la publication (heure de parution) ; ne fait rien si l'article n'est pas, ou plus, en ligne."""
    article = Article.objects.select_related("pillar").filter(pk=article_id).first()
    if article is None or article.status != ContentStatus.PUBLISHED or not article.published_at:
        return False
    if article.published_at > timezone.now():
        return False
    return indexnow.ping(indexnow.article_urls(article))


def schedule_indexnow(article: Article) -> None:
    """À appeler après la validation : ping à l'heure de parution (tout de suite si elle est passée)."""
    eta = max(article.published_at or timezone.now(), timezone.now())
    article_id = str(article.pk)
    transaction.on_commit(lambda: indexnow_ping.apply_async(args=(article_id,), eta=eta))
