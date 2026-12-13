"""Routes publiques du blog (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.blog.api import views

urlpatterns = [
    path("blog/pillars", views.PillarsView.as_view()),
    path("blog/articles", views.ArticlesView.as_view()),
    path("blog/articles/home", views.HomeArticlesView.as_view()),
    path("blog/articles/<slug:slug>", views.ArticleDetailView.as_view()),
    path("blog/sitemap", views.SitemapView.as_view()),
]
