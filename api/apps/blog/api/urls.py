"""Routes publiques du blog (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.blog.api import views

urlpatterns = [
    path("blog/pillars", views.PillarsView.as_view()),
    path("blog/articles", views.ArticlesView.as_view()),
    path("blog/articles/home", views.HomeArticlesView.as_view()),
    path("blog/articles/<slug:slug>", views.ArticleDetailView.as_view()),
    path("blog/articles/<slug:slug>/like", views.ArticleLikeView.as_view()),
    path("blog/articles/<slug:slug>/comments", views.ArticleCommentsView.as_view()),
    path("blog/comments/<uuid:id>", views.CommentView.as_view()),
    path("blog/comments/<uuid:id>/replies", views.CommentRepliesView.as_view()),
    path("blog/comments/<uuid:id>/like", views.CommentLikeView.as_view()),
    path("blog/comments/<uuid:id>/report", views.CommentReportView.as_view()),
    path("blog/sitemap", views.SitemapView.as_view()),
]
