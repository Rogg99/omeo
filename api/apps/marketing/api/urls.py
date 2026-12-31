"""Routes de l'app et du site pour le marketing (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.marketing.api import views

urlpatterns = [
    path("me/attribution", views.AttributionView.as_view()),
    path("me/weekly-card", views.WeeklyCardView.as_view()),
    path("me/year-review", views.YearReviewView.as_view()),
    path("me/subscription/cancel-flow", views.CancelFlowView.as_view()),
    path("me/retention-offer", views.CurrentOfferView.as_view()),
    path("me/retention-offers/<uuid:id>", views.OfferAnswerView.as_view()),
    path("me/survey", views.SurveyView.as_view()),
    path("links/<slug:slug>", views.LinkView.as_view()),
    path("me/promo", views.CurrentPromoView.as_view()),
    path("marketing/unsubscribe", views.MarketingUnsubscribeView.as_view()),
    path("partners/unsubscribe", views.PartnerUnsubscribeView.as_view()),
]
