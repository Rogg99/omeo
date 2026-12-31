"""Vues de l'app et du site : attribution, cartes de la semaine et de l'année, avant de partir, satisfaction, liens."""

from __future__ import annotations

from typing import Any

from django.utils import timezone
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.request import Request
from rest_framework.response import Response

from apps.core.throttles import PublicFormThrottle, PublicReadThrottle
from apps.core.views import AppAPIView, PublicAPIView, authenticated_user, request_meta, validated
from apps.marketing import calendar, listening, partners, promo_email, services
from apps.marketing.models import CancelReason, OfferStatus, RetentionCase


class AttributionSerializer(serializers.Serializer[Any]):
    utm_source = serializers.CharField(max_length=60, required=False, allow_blank=True, default="")
    utm_medium = serializers.CharField(max_length=60, required=False, allow_blank=True, default="")
    utm_campaign = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")
    link = serializers.SlugField(max_length=40, required=False, allow_blank=True, default="")
    referrer = serializers.CharField(max_length=255, required=False, allow_blank=True, default="")


class CancelFlowSerializer(serializers.Serializer[Any]):
    reason = serializers.ChoiceField(choices=CancelReason.choices)


class OfferAnswerSerializer(serializers.Serializer[Any]):
    accept = serializers.BooleanField()


class SurveySerializer(serializers.Serializer[Any]):
    score = serializers.IntegerField(min_value=0, max_value=10)
    comment = serializers.CharField(max_length=500, required=False, allow_blank=True, default="")


class TokenSerializer(serializers.Serializer[Any]):
    token = serializers.CharField(max_length=500)


class AttributionView(AppAPIView):
    @extend_schema(operation_id="recordAttribution", request=AttributionSerializer)
    def post(self, request: Request) -> Response:
        data = validated(AttributionSerializer, request.data)
        services.record_attribution(
            user=authenticated_user(request),
            source=data["utm_source"],
            medium=data["utm_medium"],
            campaign=data["utm_campaign"],
            link_slug=data["link"],
            referrer=data["referrer"],
        )
        return Response(status=status.HTTP_204_NO_CONTENT)


class WeeklyCardView(AppAPIView):
    @extend_schema(operation_id="getWeeklyCard")
    def get(self, request: Request) -> Response:
        return Response(services.weekly_card(authenticated_user(request)))


class YearReviewView(AppAPIView):
    @extend_schema(operation_id="getYearReview")
    def get(self, request: Request) -> Response:
        year = request.query_params.get("year")
        current = timezone.localdate().year
        target = int(year) if year and year.isdigit() and 2025 <= int(year) <= current else None
        return Response(services.year_review(authenticated_user(request), year=target))


class CancelFlowView(AppAPIView):
    """Avant de partir : une offre selon le motif. La résiliation reste toujours possible (`can_cancel`)."""

    @extend_schema(operation_id="startCancelFlow", request=CancelFlowSerializer)
    def post(self, request: Request) -> Response:
        data = validated(CancelFlowSerializer, request.data)
        return Response(services.cancel_flow(user=authenticated_user(request), reason=data["reason"]))


class CurrentOfferView(AppAPIView):
    @extend_schema(operation_id="getRetentionOffer")
    def get(self, request: Request) -> Response:
        case = (
            RetentionCase.objects.filter(
                user=authenticated_user(request), status=OfferStatus.OFFERED, expires_at__gt=timezone.now()
            )
            .exclude(offer_kind="none")
            .order_by("-created_at")
            .first()
        )
        return Response({"offer": services.offer_out(case) if case else None})


class OfferAnswerView(AppAPIView):
    @extend_schema(operation_id="answerRetentionOffer", request=OfferAnswerSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(OfferAnswerSerializer, request.data)
        return Response(services.answer_offer(user=authenticated_user(request), case_id=id, accept=data["accept"]))


class SurveyView(AppAPIView):
    @extend_schema(operation_id="getSurvey")
    def get(self, request: Request) -> Response:
        return Response({"due": listening.survey_due(authenticated_user(request), today=timezone.localdate())})

    @extend_schema(operation_id="answerSurvey", request=SurveySerializer)
    def post(self, request: Request) -> Response:
        data = validated(SurveySerializer, request.data)
        listening.answer_survey(user=authenticated_user(request), score=data["score"], comment=data["comment"])
        return Response(status=status.HTTP_204_NO_CONTENT)


class LinkView(PublicAPIView):
    """Lien suivi : le site redirige vers l'URL renvoyée (clic compté)."""

    throttle_classes = (PublicReadThrottle,)

    @extend_schema(operation_id="resolveTrackedLink")
    def get(self, request: Request, slug: str) -> Response:
        return Response({"url": services.resolve_link(slug)})


class PartnerUnsubscribeView(PublicAPIView):
    throttle_classes = (PublicFormThrottle,)

    @extend_schema(operation_id="unsubscribePartner", request=TokenSerializer)
    def post(self, request: Request) -> Response:
        partners.unsubscribe(validated(TokenSerializer, request.data)["token"])
        return Response(status=status.HTTP_204_NO_CONTENT)


class CurrentPromoView(AppAPIView):
    @extend_schema(operation_id="getCurrentPromo")
    def get(self, request: Request) -> Response:
        """Promotion d'un temps fort en cours qui vise l'usager (bannière, prix barré du paywall), ou null."""
        return Response({"promo": calendar.current_promo(authenticated_user(request))})


class MarketingUnsubscribeView(PublicAPIView):
    throttle_classes = (PublicFormThrottle,)

    @extend_schema(operation_id="unsubscribeMarketing", request=TokenSerializer)
    def post(self, request: Request) -> Response:
        promo_email.unsubscribe(validated(TokenSerializer, request.data)["token"], meta=request_meta(request))
        return Response(status=status.HTTP_204_NO_CONTENT)
