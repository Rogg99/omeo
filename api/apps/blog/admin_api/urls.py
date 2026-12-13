"""Routes admin du blog (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.blog.admin_api import views

urlpatterns = [
    path("admin/blog/comments", views.ModerationQueueView.as_view()),
    path("admin/blog/comments/<uuid:id>/moderate", views.ModerateCommentView.as_view()),
    path("admin/blog/topics", views.TopicListView.as_view()),
    path("admin/blog/topics/<uuid:id>/action", views.TopicActionView.as_view()),
]
