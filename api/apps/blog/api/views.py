"""Vues minces et publiques du blog : lecture seule, limitées par IP."""

from __future__ import annotations

from typing import Any

from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.request import Request
from rest_framework.response import Response

from apps.blog import selectors
from apps.blog.presenters import article_detail_out, article_summary_out, pillar_out, sitemap_entry_out
from apps.core.errors import NotFound
from apps.core.pagination import cursor_body, cursor_paginate
from apps.core.throttles import PublicReadThrottle
from apps.core.views import PublicAPIView, validated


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


class ArticleDetailView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="getBlogArticle")
    def get(self, request: Request, slug: str) -> Response:
        article = selectors.article_by_slug(slug=slug)
        if article is None:
            raise NotFound()
        return Response(article_detail_out(article, related=selectors.related_articles(article)))


class SitemapView(PublicAPIView):
    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="getBlogSitemap")
    def get(self, request: Request) -> Response:
        return Response([sitemap_entry_out(a) for a in selectors.sitemap_articles()])
