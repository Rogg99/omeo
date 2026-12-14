"""Routes admin du programme bêta (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.beta.admin_api import views

urlpatterns = [
    path("admin/beta-testers", views.BetaTestersView.as_view()),
    path("admin/beta-testers/<uuid:id>/decision", views.BetaTesterDecisionView.as_view()),
    path("admin/beta/release", views.BetaReleaseView.as_view()),
]
