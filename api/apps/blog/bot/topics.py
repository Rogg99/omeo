"""Choix du sujet de la semaine : rubrique par rotation, idée de l'équipe en priorité, sinon meilleures sources."""

from __future__ import annotations

from datetime import date, timedelta

from django.db import transaction
from django.utils import timezone

from apps.blog.models import Article, Pillar, Source, Topic, TopicStatus

SOURCES_PER_TOPIC = 4
RECENT_DAYS = 21


def pillar_of_week(today: date | None = None) -> Pillar | None:
    pillars = list(Pillar.objects.order_by("order", "slug"))
    if not pillars:
        return None
    week = (today or timezone.localdate()).isocalendar().week
    return pillars[week % len(pillars)]


def used_keywords() -> set[str]:
    used: set[str] = set()
    for keywords in Article.objects.values_list("keyword", flat=True):
        used.update(str(v).strip().lower() for v in (keywords or {}).values() if v)
    used.update(
        k.strip().lower()
        for k in Topic.objects.exclude(status=TopicStatus.REJECTED).values_list("keyword", flat=True)
        if k
    )
    return used


@transaction.atomic
def pick(today: date | None = None) -> Topic | None:
    """Renvoie le sujet à rédiger, ou None s'il n'y a rien d'exploitable. Un sujet déjà en cours est repris."""
    current = Topic.objects.select_for_update().filter(status=TopicStatus.DRAFTING, refresh_of__isnull=True).first()
    if current is not None:
        return current
    pillar = pillar_of_week(today)
    if pillar is None:
        return None
    idea = (
        Topic.objects.select_for_update()
        .filter(status=TopicStatus.IDEA, pillar=pillar, refresh_of__isnull=True)
        .order_by("created_at")
        .first()
    )
    idea = (
        idea
        or Topic.objects.select_for_update()
        .filter(status=TopicStatus.IDEA, refresh_of__isnull=True)
        .order_by("created_at")
        .first()
    )
    since = timezone.now() - timedelta(days=RECENT_DAYS)
    if idea is not None:
        if not idea.sources.exists():
            best = Source.objects.filter(pillar=idea.pillar, found_at__gte=since).order_by("-score", "-found_at")
            idea.sources.set(best[:SOURCES_PER_TOPIC])
        idea.status = TopicStatus.DRAFTING
        idea.save(update_fields=["status", "updated_at"])
        return idea
    used = used_keywords()
    candidates = [
        s
        for s in Source.objects.filter(pillar=pillar, found_at__gte=since, topics__isnull=True).order_by(
            "-score", "-found_at"
        )[:20]
        if s.title.strip().lower() not in used
    ]
    if not candidates:
        return None
    lead = candidates[0]
    topic = Topic.objects.create(title=lead.title[:200], keyword="", pillar=pillar, status=TopicStatus.DRAFTING)
    topic.sources.set(candidates[:SOURCES_PER_TOPIC])
    return topic
