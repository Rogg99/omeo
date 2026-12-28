"""Routes admin de l'annotation (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.annotation.admin_api import views

urlpatterns = [
    path("admin/annotation/invitations", views.InvitationsView.as_view()),
    path("admin/annotation/invitations/<uuid:id>", views.InvitationView.as_view()),
]
