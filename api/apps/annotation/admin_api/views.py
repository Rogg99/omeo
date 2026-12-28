"""Back-office de l'annotation (lot 1) : invitations des annotateurs."""

from __future__ import annotations

from typing import Any, ClassVar

from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.request import Request
from rest_framework.response import Response

from apps.annotation import services
from apps.annotation.models import AnnotatorInvitation
from apps.core.pagination import page_body, page_paginate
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
