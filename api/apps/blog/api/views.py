"""Vues minces et publiques du blog : lecture seule, limitées par IP."""

from __future__ import annotations

from collections.abc import Sequence
from typing import Any, ClassVar

from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.permissions import AllowAny, BasePermission, IsAuthenticated
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.throttling import BaseThrottle
from rest_framework.views import APIView

from apps.blog import selectors, services
from apps.blog.models import Article, Comment, ReportReason
from apps.blog.presenters import (
    article_detail_out,
    article_summary_out,
    comment_out,
    pillar_out,
    sitemap_entry_out,
)
from apps.core.errors import NotFound
from apps.core.pagination import cursor_body, cursor_paginate
from apps.core.permissions import RequiresVerifiedEmail
from apps.core.throttles import (
    BlogCommentDailyThrottle,
    BlogCommentThrottle,
    BlogReportThrottle,
    PublicReadThrottle,
    UserThrottle,
)
from apps.core.views import AppAPIView, PublicAPIView, validated


class ArticleFilterSerializer(serializers.Serializer[Any]):
    pillar = serializers.SlugField(max_length=40, required=False)


class PillarsView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="listBlogPillars")
    def get(self, request: Request) -> Response:
        return Response([pillar_out(p) for p in selectors.pillars()])


class ArticlesView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="listBlogArticles")
    def get(self, request: Request) -> Response:
        params = validated(ArticleFilterSerializer, request.query_params)
        queryset = selectors.published_articles(pillar=params.get("pillar"))
        rows, next_cursor = cursor_paginate(request, queryset, order_field="published_at")
        return Response(cursor_body([article_summary_out(a) for a in rows], next_cursor))


class HomeArticlesView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="listHomeBlogArticles")
    def get(self, request: Request) -> Response:
        return Response([article_summary_out(a) for a in selectors.home_articles()])


class OptionalAuthAPIView(APIView):
    """Lecture publique qui tient compte du lecteur s'il est connecté (`liked`, ses commentaires en attente)."""

    permission_classes: Sequence[type[BasePermission]] = (AllowAny,)
    throttle_classes: Sequence[type[BaseThrottle]] = (PublicReadThrottle,)


def _article(slug: str) -> Article:
    article = selectors.article_by_slug(slug=slug)
    if article is None:
        raise NotFound()
    return article


def _comment(request: Request, comment_id: Any) -> Comment:
    comment = selectors.comment_for(user=request.user, comment_id=comment_id)
    if comment is None:
        raise NotFound()
    return comment


class ArticleDetailView(OptionalAuthAPIView):
    @extend_schema(operation_id="getBlogArticle")
    def get(self, request: Request, slug: str) -> Response:
        article = _article(slug)
        liked = selectors.article_liked(user=request.user, article=article)
        return Response(article_detail_out(article, related=selectors.related_articles(article), liked=liked))


class ArticleLikeView(AppAPIView):
    @extend_schema(operation_id="likeBlogArticle", request=None)
    def put(self, request: Request, slug: str) -> Response:
        count = services.like_article(user=request.user, article=_article(slug), liked=True)
        return Response({"liked": True, "likes_count": count})

    @extend_schema(operation_id="unlikeBlogArticle")
    def delete(self, request: Request, slug: str) -> Response:
        count = services.like_article(user=request.user, article=_article(slug), liked=False)
        return Response({"liked": False, "likes_count": count})


class CommentInputSerializer(serializers.Serializer[Any]):
    body = serializers.CharField(max_length=1000, trim_whitespace=True)
    parent_id = serializers.UUIDField(required=False, allow_null=True)


class CommentEditSerializer(serializers.Serializer[Any]):
    body = serializers.CharField(max_length=1000, trim_whitespace=True)


class ReportSerializer(serializers.Serializer[Any]):
    reason = serializers.ChoiceField(choices=ReportReason.choices)


class ArticleCommentsView(OptionalAuthAPIView):
    # Lecture publique ; commenter exige un compte à l'email vérifié (x-email-verified sur POST)
    permission_classes: Sequence[type[BasePermission]] = (AllowAny, RequiresVerifiedEmail)
    email_verified_methods: ClassVar[set[str]] = {"POST"}

    def get_permissions(self) -> list[BasePermission]:
        if self.request.method == "POST":
            return [IsAuthenticated(), RequiresVerifiedEmail()]
        return [permission() for permission in self.permission_classes]

    def get_throttles(self) -> list[BaseThrottle]:
        if self.request.method == "POST":
            return [UserThrottle(), BlogCommentThrottle(), BlogCommentDailyThrottle()]
        return super().get_throttles()

    @extend_schema(operation_id="listBlogComments")
    def get(self, request: Request, slug: str) -> Response:
        article = _article(slug)
        rows, next_cursor = cursor_paginate(request, selectors.root_comments(user=request.user, article=article))
        preview = selectors.replies_preview(user=request.user, roots=rows)
        results = [comment_out(c, viewer=request.user, replies=preview.get(c.pk, [])) for c in rows]
        return Response({**cursor_body(results, next_cursor), "comments_count": article.comments_count})

    @extend_schema(operation_id="createBlogComment", request=CommentInputSerializer)
    def post(self, request: Request, slug: str) -> Response:
        data = validated(CommentInputSerializer, request.data)
        comment = services.create_comment(
            user=request.user, article=_article(slug), body=data["body"], parent_id=data.get("parent_id")
        )
        fresh = selectors.comment_for(user=request.user, comment_id=comment.pk)
        return Response(comment_out(fresh or comment, viewer=request.user), status=status.HTTP_201_CREATED)


class CommentRepliesView(OptionalAuthAPIView):
    @extend_schema(operation_id="listBlogCommentReplies")
    def get(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        root = _comment(request, id)
        if root.parent_id:
            raise NotFound()
        return Response([comment_out(r, viewer=request.user) for r in selectors.replies(user=request.user, root=root)])


class CommentView(AppAPIView):
    @extend_schema(operation_id="updateBlogComment", request=CommentEditSerializer)
    def patch(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(CommentEditSerializer, request.data)
        comment = services.edit_comment(user=request.user, comment=_comment(request, id), body=data["body"])
        fresh = selectors.comment_for(user=request.user, comment_id=comment.pk)
        return Response(comment_out(fresh or comment, viewer=request.user))

    @extend_schema(operation_id="deleteBlogComment")
    def delete(self, request: Request, id: Any) -> Response:  # noqa: A002
        services.delete_comment(user=request.user, comment=_comment(request, id))
        return Response(status=status.HTTP_204_NO_CONTENT)


class CommentLikeView(AppAPIView):
    @extend_schema(operation_id="likeBlogComment", request=None)
    def put(self, request: Request, id: Any) -> Response:  # noqa: A002
        count = services.like_comment(user=request.user, comment=_comment(request, id), liked=True)
        return Response({"liked": True, "likes_count": count})

    @extend_schema(operation_id="unlikeBlogComment")
    def delete(self, request: Request, id: Any) -> Response:  # noqa: A002
        count = services.like_comment(user=request.user, comment=_comment(request, id), liked=False)
        return Response({"liked": False, "likes_count": count})


class CommentReportView(AppAPIView):
    throttle_classes = (UserThrottle, BlogReportThrottle)

    @extend_schema(operation_id="reportBlogComment", request=ReportSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(ReportSerializer, request.data)
        services.report_comment(user=request.user, comment=_comment(request, id), reason=data["reason"])
        return Response(status=status.HTTP_204_NO_CONTENT)


class SitemapView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="getBlogSitemap")
    def get(self, request: Request) -> Response:
        return Response([sitemap_entry_out(a) for a in selectors.sitemap_articles()])
