"""Routes admin de l'annotation (préfixe /api/v1)."""

from __future__ import annotations

from django.urls import path

from apps.annotation.admin_api import views

urlpatterns = [
    path("admin/annotation/invitations", views.InvitationsView.as_view()),
    path("admin/annotation/invitations/<uuid:id>", views.InvitationView.as_view()),
    path("admin/annotation/annotators", views.AnnotatorsView.as_view()),
    path("admin/annotation/annotators/<uuid:id>", views.AnnotatorDetailView.as_view()),
    path("admin/annotation/annotators/<uuid:id>/status", views.AnnotatorStatusView.as_view()),
    path("admin/annotation/annotators/<uuid:id>/adjustments", views.AnnotatorAdjustmentView.as_view()),
    path("admin/annotation/payroll", views.PayrollView.as_view()),
    path("admin/annotation/payroll/proof-uploads", views.ProofUploadView.as_view()),
    path("admin/annotation/payroll/report", views.ReportView.as_view()),
    path("admin/annotation/payroll/<uuid:id>/mark-paid", views.MarkPaidView.as_view()),
    path("admin/annotation/payroll/<uuid:id>/cancel-paid", views.CancelPaidView.as_view()),
    path("admin/annotation/payroll/<uuid:id>/proof", views.ProofView.as_view()),
]
