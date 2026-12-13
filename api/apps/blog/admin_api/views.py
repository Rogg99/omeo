"""Back-office du blog : file de modération des commentaires (en attente, masqués, signalés)."""

from __future__ import annotations

from typing import Any, ClassVar, Final

from django.db import transaction
from django.db.models import Count, Q, QuerySet
from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.request import Request
from rest_framework.response import Response

from apps.blog import services
from apps.blog.models import Comment, CommentReport, CommentStatus
from apps.core import audit
from apps.core.errors import NotFound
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
