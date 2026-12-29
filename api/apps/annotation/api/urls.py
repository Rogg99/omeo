"""Routes de l'app d'annotation (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.annotation.api import views

urlpatterns = [
    path("annotation/me", views.AnnotatorView.as_view()),
    path("annotation/me/stats", views.StatsView.as_view()),
    path("annotation/me/warnings", views.WarningsView.as_view()),
    path("annotation/me/payout-method", views.PayoutMethodView.as_view()),
    path("annotation/me/payout-method/verify", views.PayoutVerifyView.as_view()),
    path("annotation/me/payout-method/resend", views.PayoutResendView.as_view()),
    path("annotation/me/payroll", views.PayrollView.as_view()),
    path("annotation/me/warnings/read", views.WarningsReadView.as_view()),
    path("annotation/field-photos", views.FieldPhotosView.as_view()),
    path("annotation/invitations/accept", views.AcceptInvitationView.as_view()),
    path("annotation/queue", views.QueueView.as_view()),
    path("annotation/dishes", views.DishesView.as_view()),
    path("annotation/dishes/<str:key>", views.DishDetailView.as_view()),
    path("annotation/dishes/<str:key>/candidates", views.CandidatesView.as_view()),
    path("annotation/analyses/<uuid:id>/review", views.ReviewView.as_view()),
    path("annotation/analyses/<uuid:id>/foods", views.FoodsView.as_view()),
    path("annotation/arbitration", views.ArbitrationView.as_view()),
    path("annotation/arbitration/<uuid:id>/decision", views.ArbitrationDecisionView.as_view()),
]
