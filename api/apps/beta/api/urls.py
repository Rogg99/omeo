"""Routes publiques du programme bêta (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.beta.api import views

urlpatterns = [
    path("beta/testers", views.BetaSignupView.as_view()),
    path("beta/testers/confirm", views.BetaConfirmView.as_view()),
    path("beta/testers/unsubscribe", views.BetaUnsubscribeView.as_view()),
]
