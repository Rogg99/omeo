"""Back-office du blog : file de modération des commentaires, idées de sujets du bot."""

from __future__ import annotations

from typing import Any, ClassVar, Final

from django.db import transaction
from django.db.models import Count, Q, QuerySet
from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.request import Request
from rest_framework.response import Response

from apps.blog import services
from apps.blog.models import Article, Comment, CommentReport, CommentStatus, Pillar, Topic, TopicStatus
from apps.core import audit
from apps.core.errors import NotFound, ValidationFailed
from apps.core.i18n import resolve
from apps.core.pagination import page_body, page_paginate
from apps.core.views import AdminAPIView, validated

QUEUES: Final = ("pending", "reported", "hidden", "visible")


def _queue(name: str) -> QuerySet[Comment]:
    comments = Comment.objects.select_related("article", "user", "user__profile")
    if name == "reported":
        return comments.filter(status=CommentStatus.VISIBLE, reports_count__gt=0).order_by(
            "-reports_count", "-created_at"
        )
    return comments.filter(status=name).order_by("-created_at")


def moderation_row(comment: Comment, reasons: dict[str, int]) -> dict[str, Any]:
    user = comment.user
    profile = getattr(user, "profile", None) if user else None
    return {
        "id": comment.pk,
        "article": {
            "id": comment.article_id,
            "title": resolve(comment.article.title),
            "slug": comment.article.slug.get("fr") or comment.article.slug.get("en") or "",
        },
        "parent_id": comment.parent_id,
        "author": None
        if user is None
        else {"id": user.pk, "name": profile.first_name if profile else "", "email": user.email},
        "body": comment.body,
        "status": comment.status,
        "moderation_reason": comment.moderation_reason,
        "reports_count": comment.reports_count,
        "report_reasons": reasons,
        "likes_count": comment.likes_count,
        "created_at": comment.created_at,
    }


def _reasons(comment_ids: list[Any]) -> dict[Any, dict[str, int]]:
    counts: dict[Any, dict[str, int]] = {}
    rows = (
        CommentReport.objects.filter(comment_id__in=comment_ids).values("comment_id", "reason").annotate(n=Count("id"))
    )
    for row in rows:
        counts.setdefault(row["comment_id"], {})[row["reason"]] = row["n"]
    return counts


class ModerationQueueView(AdminAPIView):
    required_permission: ClassVar[str | None] = "feedback.view"

    @extend_schema(operation_id="adminListBlogComments")
    def get(self, request: Request) -> Response:
        queue = request.query_params.get("queue", "pending")
        if queue not in QUEUES:
            queue = "pending"
        queryset = _queue(queue)
        if q := request.query_params.get("q", "").strip()[:100]:
            queryset = queryset.filter(Q(body__icontains=q) | Q(user__email__icontains=q))
        rows, meta = page_paginate(request, queryset)
        reasons = _reasons([c.pk for c in rows])
        counts = {
            "pending": Comment.objects.filter(status=CommentStatus.PENDING).count(),
            "reported": Comment.objects.filter(status=CommentStatus.VISIBLE, reports_count__gt=0).count(),
            "hidden": Comment.objects.filter(status=CommentStatus.HIDDEN).count(),
        }
        body = page_body([moderation_row(c, reasons.get(c.pk, {})) for c in rows], meta)
        return Response({**body, "counts": counts})


class ModerateSerializer(serializers.Serializer[Any]):
    action = serializers.ChoiceField(choices=["approve", "hide", "delete"])
    reason = serializers.CharField(max_length=200, required=False, allow_blank=True, default="")


class ModerateCommentView(AdminAPIView):
    required_permission: ClassVar[str | None] = "feedback.resolve"

    @extend_schema(operation_id="adminModerateBlogComment", request=ModerateSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(ModerateSerializer, request.data)
        with transaction.atomic():
            comment = Comment.objects.select_for_update().filter(pk=id).exclude(status=CommentStatus.DELETED).first()
            if comment is None:
                raise NotFound()
            before = {"status": comment.status, "reports_count": comment.reports_count}
            action = data["action"]
            if action == "approve":
                # Validé par l'équipe : les signalements passés sont soldés.
                CommentReport.objects.filter(comment=comment).delete()
                Comment.objects.filter(pk=comment.pk).update(reports_count=0)
                services.set_status(comment, CommentStatus.VISIBLE)
            elif action == "hide":
                services.set_status(comment, CommentStatus.HIDDEN, reason=data["reason"] or "moderation")
            else:
                services.erase(comment)
            audit.record(
                actor=request.user,
                action=f"blog.comment_{action}",
                target_type="blog_comment",
                target_id=id,
                before=before,
                after={"status": "deleted" if action == "delete" else comment.status},
                reason=data["reason"],
                request=request,
            )
        if action == "delete" and not Comment.objects.filter(pk=id).exists():
            return Response(status=204)
        comment = Comment.objects.select_related("article", "user", "user__profile").get(pk=id)
        return Response(moderation_row(comment, _reasons([comment.pk]).get(comment.pk, {})))


# ───────────────────────── Idées de sujets du bot ─────────────────────────

TOPIC_VIEWS: Final = ("ideas", "refresh", "drafting", "review", "published", "rejected")


def _topics(view: str) -> QuerySet[Topic]:
    topics = Topic.objects.select_related("pillar", "refresh_of", "article").annotate(sources_count=Count("sources"))
    if view == "ideas":
        return topics.filter(status=TopicStatus.IDEA, refresh_of__isnull=True).order_by("created_at")
    if view == "refresh":
        return topics.filter(status=TopicStatus.IDEA, refresh_of__isnull=False).order_by("-created_at")
    return topics.filter(status=view).order_by("-updated_at")


def _article_ref(article: Article | None) -> dict[str, Any] | None:
    if article is None:
        return None
    return {
        "id": article.pk,
        "title": resolve(article.title),
        "slug": article.slug.get("fr") or article.slug.get("en") or "",
    }


def topic_row(topic: Topic) -> dict[str, Any]:
    return {
        "id": topic.pk,
        "title": topic.title,
        "keyword": topic.keyword,
        "pillar": {"id": topic.pillar_id, "slug": topic.pillar.slug, "name": resolve(topic.pillar.name)},
        "status": topic.status,
        "note": topic.rejection_reason,
        "attempts": topic.attempts,
        "sources_count": getattr(topic, "sources_count", None) or topic.sources.count(),
        "refresh_of": _article_ref(topic.refresh_of),
        "article": _article_ref(topic.article),
        "created_at": topic.created_at,
    }


def _topic(pk: Any) -> Topic:
    topic = Topic.objects.select_related("pillar", "refresh_of", "article").filter(pk=pk).first()
    if topic is None:
        raise NotFound()
    return topic


class TopicInSerializer(serializers.Serializer[Any]):
    title = serializers.CharField(min_length=5, max_length=200)
    keyword = serializers.CharField(max_length=120, required=False, allow_blank=True, default="")
    pillar_id = serializers.UUIDField()


class TopicListView(AdminAPIView):
    permission_map: ClassVar[dict[str, str] | None] = {"GET": "content.view", "POST": "content.edit"}

    @extend_schema(operation_id="adminListBlogTopics")
    def get(self, request: Request) -> Response:
        view = request.query_params.get("view", "ideas")
        if view not in TOPIC_VIEWS:
            view = "ideas"
        queryset = _topics(view)
        if q := request.query_params.get("q", "").strip()[:100]:
            queryset = queryset.filter(Q(title__icontains=q) | Q(keyword__icontains=q))
        rows, meta = page_paginate(request, queryset)
        idea = Topic.objects.filter(status=TopicStatus.IDEA)
        counts = {
            "ideas": idea.filter(refresh_of__isnull=True).count(),
            "refresh": idea.filter(refresh_of__isnull=False).count(),
            "rejected": Topic.objects.filter(status=TopicStatus.REJECTED).count(),
        }
        pillars = [
            {"id": p.pk, "slug": p.slug, "name": resolve(p.name)} for p in Pillar.objects.order_by("order", "slug")
        ]
        return Response({**page_body([topic_row(t) for t in rows], meta), "counts": counts, "pillars": pillars})

    @extend_schema(operation_id="adminCreateBlogTopic", request=TopicInSerializer)
    def post(self, request: Request) -> Response:
        data = validated(TopicInSerializer, request.data)
        pillar = Pillar.objects.filter(pk=data["pillar_id"]).first()
        if pillar is None:
            raise ValidationFailed(errors={"pillar_id": [{"code": "not_found", "message": "Rubrique introuvable"}]})
        topic = Topic.objects.create(title=data["title"], keyword=data.get("keyword", ""), pillar=pillar)
        audit.record(
            actor=request.user,
            action="blog.topic_create",
            target_type="blog_topic",
            target_id=topic.pk,
            after={"title": topic.title},
            request=request,
        )
        return Response(topic_row(_topic(topic.pk)), status=201)


class TopicActionSerializer(serializers.Serializer[Any]):
    action = serializers.ChoiceField(choices=["reject", "restore", "done", "delete"])
    reason = serializers.CharField(max_length=300, required=False, allow_blank=True, default="")


class TopicActionView(AdminAPIView):
    required_permission: ClassVar[str | None] = "content.edit"

    @extend_schema(operation_id="adminBlogTopicAction", request=TopicActionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        """reject : écarter une idée ; restore : la remettre en idée ; done : mise à jour faite ; delete : supprimer."""
        data = validated(TopicActionSerializer, request.data)
        action = data["action"]
        with transaction.atomic():
            topic = Topic.objects.select_for_update().filter(pk=id).first()
            if topic is None:
                raise NotFound()
            allowed = {
                "reject": topic.status == TopicStatus.IDEA,
                "restore": topic.status == TopicStatus.REJECTED,
                "done": topic.status == TopicStatus.IDEA and topic.refresh_of_id is not None,
                "delete": topic.status in (TopicStatus.IDEA, TopicStatus.REJECTED) and topic.article_id is None,
            }[action]
            if not allowed:
                raise ValidationFailed(errors={"action": [{"code": "invalid_state", "message": "Action impossible"}]})
            before = {"status": topic.status}
            if action == "delete":
                topic.delete()
            else:
                topic.status = {
                    "reject": TopicStatus.REJECTED,
                    "restore": TopicStatus.IDEA,
                    "done": TopicStatus.PUBLISHED,
                }[action]
                if action == "restore":
                    topic.attempts = 0
                topic.rejection_reason = data["reason"] or ("" if action == "restore" else topic.rejection_reason)
                topic.save(update_fields=["status", "attempts", "rejection_reason", "updated_at"])
            audit.record(
                actor=request.user,
                action=f"blog.topic_{action}",
                target_type="blog_topic",
                target_id=id,
                before=before,
                after={"status": "deleted" if action == "delete" else topic.status},
                reason=data["reason"],
                request=request,
            )
        if action == "delete":
            return Response(status=204)
        return Response(topic_row(_topic(id)))
