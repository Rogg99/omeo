"""Routes admin du marketing (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.marketing.admin_api import views

urlpatterns = [
    path("admin/marketing/overview", views.OverviewView.as_view()),
    path("admin/marketing/decisions", views.DecisionsView.as_view()),
    path("admin/marketing/decisions/<uuid:id>", views.DecisionDetailView.as_view()),
    path("admin/marketing/moments", views.MomentsView.as_view()),
    path("admin/marketing/moments/seed", views.MomentSeedView.as_view()),
    path("admin/marketing/moments/<uuid:id>", views.MomentDetailView.as_view()),
    path("admin/marketing/freezes", views.FreezesView.as_view()),
    path("admin/marketing/freezes/<str:country>", views.FreezeDetailView.as_view()),
    path("admin/marketing/announcements", views.AnnouncementsView.as_view()),
    path("admin/marketing/announcements/<uuid:id>/send", views.AnnouncementSendView.as_view()),
    path("admin/marketing/templates", views.TemplatesView.as_view()),
    path("admin/marketing/assets", views.AssetsView.as_view()),
    path("admin/marketing/assets/<uuid:id>", views.AssetDetailView.as_view()),
    path("admin/marketing/publications", views.PublicationsView.as_view()),
    path("admin/marketing/publications/<uuid:id>", views.PublicationActionView.as_view()),
    path("admin/marketing/links", views.LinksView.as_view()),
    path("admin/marketing/partners", views.PartnersView.as_view()),
    path("admin/marketing/partners/<uuid:id>", views.PartnerDetailView.as_view()),
    path("admin/marketing/ads", views.AdsView.as_view()),
    path("admin/marketing/ads/<uuid:id>", views.AdActionView.as_view()),
    path("admin/marketing/retention", views.RetentionView.as_view()),
    path("admin/marketing/listening", views.ListeningView.as_view()),
]
