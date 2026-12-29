"""Back-office de l'annotation (lot 1) : invitations des annotateurs."""

from __future__ import annotations

from datetime import timedelta
from typing import Any, ClassVar

from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.permissions import IsAuthenticated
from rest_framework.request import Request
from rest_framework.response import Response

from apps.annotation import backoffice, services
from apps.annotation.models import AnnotatorInvitation, AnnotatorStatus, StatementStatus, Tier
from apps.core.pagination import page_body, page_paginate
from apps.core.permissions import HasPermission, RequiresStepUp
from apps.core.views import AdminAPIView, validated


class InvitationInput(serializers.Serializer[Any]):
    country = serializers.RegexField(r"^[A-Za-z]{2}$")
    note = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")


def invitation_out(invitation: AnnotatorInvitation) -> dict[str, Any]:
    if invitation.accepted_at is not None:
        state = "accepted"
    elif invitation.revoked_at is not None:
        state = "revoked"
    elif invitation.expires_at <= timezone.now():
        state = "expired"
    else:
        state = "pending"
    return {
        "id": invitation.pk,
        "country": invitation.country,
        "note": invitation.note,
        "state": state,
        "invited_by": invitation.invited_by.email if invitation.invited_by_id else None,
        "accepted_by": invitation.accepted_by.email if invitation.accepted_by else None,
        "expires_at": invitation.expires_at,
        "accepted_at": invitation.accepted_at,
        "created_at": invitation.created_at,
    }


class InvitationsView(AdminAPIView):
    permission_map: ClassVar[dict[str, str] | None] = {"GET": "annotation.view", "POST": "annotation.manage"}

    @extend_schema(operation_id="adminListAnnotatorInvitations")
    def get(self, request: Request) -> Response:
        queryset = AnnotatorInvitation.objects.select_related("invited_by", "accepted_by").order_by("-created_at")
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([invitation_out(row) for row in rows], meta))

    @extend_schema(operation_id="adminCreateAnnotatorInvitation", request=InvitationInput)
    def post(self, request: Request) -> Response:
        data = validated(InvitationInput, request.data)
        created = services.create_invitation(
            country=data["country"], note=data["note"], actor=request.user, request=request
        )
        return Response({**invitation_out(created.invitation), "code": created.code}, status=status.HTTP_201_CREATED)


class InvitationView(AdminAPIView):
    required_permission = "annotation.manage"

    @extend_schema(operation_id="adminRevokeAnnotatorInvitation")
    def delete(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        services.revoke_invitation(invitation_id=id, actor=request.user, request=request)
        return Response(status=status.HTTP_204_NO_CONTENT)


# ───────────────────────── Annotateurs (F16, lot 8) ─────────────────────────


class AnnotatorsQuery(serializers.Serializer[Any]):
    country = serializers.RegexField(r"^[A-Za-z]{2}$", required=False)
    tier = serializers.ChoiceField(choices=Tier.choices, required=False)
    status = serializers.ChoiceField(choices=AnnotatorStatus.choices, required=False)
    q = serializers.CharField(max_length=80, required=False)
    ordering = serializers.ChoiceField(choices=["score", "volume", "recent"], required=False, default="score")


class AnnotatorsView(AdminAPIView):
    required_permission = "annotation.view"

    @extend_schema(operation_id="adminListAnnotators")
    def get(self, request: Request) -> Response:
        params = validated(AnnotatorsQuery, request.query_params)
        queryset = backoffice.annotators(
            country=params.get("country"),
            tier=params.get("tier"),
            status=params.get("status"),
            q=params.get("q"),
            ordering=params["ordering"],
        )
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([backoffice.annotator_row(row) for row in rows], meta))


class AnnotatorDetailView(AdminAPIView):
    required_permission = "annotation.view"

    @extend_schema(operation_id="adminGetAnnotator")
    def get(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        return Response(backoffice.annotator_detail(backoffice.get_annotator(id)))


class StatusInput(serializers.Serializer[Any]):
    action = serializers.ChoiceField(choices=list(backoffice.ACTIONS))
    reason = serializers.CharField(min_length=3, max_length=500)


class AnnotatorStatusView(AdminAPIView):
    required_permission = "annotation.manage"

    @extend_schema(operation_id="adminSetAnnotatorStatus", request=StatusInput)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(StatusInput, request.data)
        annotator = backoffice.change_status(
            annotator_id=id, action=data["action"], reason=data["reason"], actor=request.user, request=request
        )
        return Response(backoffice.annotator_detail(annotator))


class AdjustmentInput(serializers.Serializer[Any]):
    cents = serializers.IntegerField()
    reason = serializers.CharField(min_length=3, max_length=300)


class AnnotatorAdjustmentView(AdminAPIView):
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminCreateAnnotatorAdjustment", request=AdjustmentInput)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(AdjustmentInput, request.data)
        backoffice.add_adjustment(
            annotator_id=id, cents=data["cents"], reason=data["reason"], actor=request.user, request=request
        )
        return Response(backoffice.annotator_detail(backoffice.get_annotator(id)), status=status.HTTP_201_CREATED)


# ───────────────────────── Paie (F15, F16) ─────────────────────────


class PayrollQuery(serializers.Serializer[Any]):
    week = serializers.DateField(required=False)
    status = serializers.ChoiceField(choices=StatementStatus.choices, required=False)


class PayrollView(AdminAPIView):
    required_permission = "annotation.payroll_view"

    @extend_schema(operation_id="adminListAnnotatorPayroll")
    def get(self, request: Request) -> Response:
        params = validated(PayrollQuery, request.query_params)
        week = params.get("week") or backoffice.default_week()
        week -= timedelta(days=week.weekday())  # toujours un lundi
        rows, meta = page_paginate(request, backoffice.payroll_rows(week_start=week, status=params.get("status")))
        return Response(
            {**page_body([backoffice.payroll_row(r) for r in rows], meta), "summary": backoffice.payroll_summary(week)}
        )


class ProofUploadInput(serializers.Serializer[Any]):
    content_type = serializers.CharField(max_length=40)
    size = serializers.IntegerField(min_value=1)


class ProofUploadView(AdminAPIView):
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminCreatePaymentProofUpload", request=ProofUploadInput)
    def post(self, request: Request) -> Response:
        data = validated(ProofUploadInput, request.data)
        upload, ticket = backoffice.create_proof_upload(
            actor=request.user, content_type=data["content_type"], size=data["size"]
        )
        return Response(
            {
                "id": upload.pk,
                "upload_url": ticket.url,
                "method": ticket.method,
                "headers": ticket.headers,
                "expires_at": ticket.expires_at,
            },
            status=status.HTTP_201_CREATED,
        )


class MarkPaidInput(serializers.Serializer[Any]):
    reference = serializers.RegexField(r"^[A-Za-z0-9._\-/]{4,80}$")
    paid_on = serializers.DateField()
    upload_id = serializers.UUIDField()


class MarkPaidView(AdminAPIView):
    permission_classes = (IsAuthenticated, HasPermission, RequiresStepUp)
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminMarkPayrollPaid", request=MarkPaidInput)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(MarkPaidInput, request.data)
        backoffice.mark_paid(
            data=backoffice.MarkPaid(
                statement_id=id, reference=data["reference"], paid_on=data["paid_on"], upload_id=data["upload_id"]
            ),
            actor=request.user,
            request=request,
        )
        return Response(backoffice.payroll_row(backoffice.statement_detail(id)))


class CancelPaidInput(serializers.Serializer[Any]):
    reason = serializers.CharField(min_length=3, max_length=300)


class CancelPaidView(AdminAPIView):
    permission_classes = (IsAuthenticated, HasPermission, RequiresStepUp)
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminCancelPayrollPaid", request=CancelPaidInput)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        data = validated(CancelPaidInput, request.data)
        backoffice.cancel_paid(statement_id=id, reason=data["reason"], actor=request.user, request=request)
        return Response(backoffice.payroll_row(backoffice.statement_detail(id)))


class ProofView(AdminAPIView):
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminGetPayrollProof")
    def get(self, request: Request, id: Any) -> Response:  # noqa: A002
        url = backoffice.proof_url(statement_id=id, actor=request.user, request=request)
        return Response({"url": url, "expires_in": 120})


class ReportInput(serializers.Serializer[Any]):
    week = serializers.DateField()


class ReportView(AdminAPIView):
    required_permission = "annotation.payroll_manage"

    @extend_schema(operation_id="adminResendPayrollReport", request=ReportInput)
    def post(self, request: Request) -> Response:
        data = validated(ReportInput, request.data)
        week = data["week"] - timedelta(days=data["week"].weekday())
        sent = backoffice.resend_report(week_start=week, actor=request.user, request=request)
        return Response({"sent": sent})
