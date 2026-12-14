"""Back-office du programme bêta : liste des testeurs, validation, envoi de la dernière version."""

from __future__ import annotations

from typing import Any

from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.request import Request
from rest_framework.response import Response

from apps.beta import services
from apps.beta.models import BetaPlatform, BetaStatus, BetaTester
from apps.core.errors import NotFound
from apps.core.pagination import page_body, page_paginate
from apps.core.views import AdminAPIView, validated


class FilterSerializer(serializers.Serializer[Any]):
    status = serializers.ChoiceField(choices=BetaStatus.choices, required=False)
    platform = serializers.ChoiceField(choices=BetaPlatform.choices, required=False)
    q = serializers.CharField(max_length=120, required=False, allow_blank=True)


class DecisionSerializer(serializers.Serializer[Any]):
    decision = serializers.ChoiceField(choices=["approve", "reject"])


class BetaTestersView(AdminAPIView):
    required_permission = "beta.view"

    @extend_schema(operation_id="adminListBetaTesters")
    def get(self, request: Request) -> Response:
        filters = validated(FilterSerializer, request.query_params)
        queryset = BetaTester.objects.order_by("-created_at")
        if filters.get("status"):
            queryset = queryset.filter(status=filters["status"])
        if filters.get("platform"):
            queryset = queryset.filter(platform=filters["platform"])
        if filters.get("q"):
            queryset = queryset.filter(email__icontains=filters["q"])
        rows, meta = page_paginate(request, queryset)
        return Response(page_body([services.tester_out(t) for t in rows], meta))


class BetaTesterDecisionView(AdminAPIView):
    required_permission = "beta.manage"

    @extend_schema(operation_id="adminDecideBetaTester", request=DecisionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(DecisionSerializer, request.data)
        if not BetaTester.objects.filter(pk=id).exists():
            raise NotFound()
        tester = services.decide(
            tester_id=id, approve=data["decision"] == "approve", actor=request.user, request=request
        )
        return Response(services.tester_out(tester))


class BetaReleaseView(AdminAPIView):
    required_permission = "beta.manage"

    @extend_schema(operation_id="adminSendBetaRelease")
    def post(self, request: Request) -> Response:
        sent = services.release(actor=request.user, request=request)
        return Response({"sent": sent})
