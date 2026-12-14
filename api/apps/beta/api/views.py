"""Vues publiques du programme bêta (site) : inscription avec captcha, confirmation, désinscription."""

from __future__ import annotations

from typing import Any

from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.request import Request
from rest_framework.response import Response

from apps.beta import services
from apps.beta.models import BetaPlatform
from apps.core.audit import client_ip
from apps.core.captcha import verify_turnstile
from apps.core.i18n import active_locale
from apps.core.throttles import PublicFormThrottle
from apps.core.views import PublicAPIView, validated


class SignupSerializer(serializers.Serializer[Any]):
    email = serializers.EmailField(max_length=254)
    name = serializers.CharField(max_length=80, required=False, allow_blank=True, default="")
    platform = serializers.ChoiceField(choices=BetaPlatform.choices)
    country = serializers.RegexField(r"^[A-Za-z]{2}$", required=False, allow_blank=True, default="")
    consent = serializers.BooleanField()
    captcha = serializers.CharField(max_length=2048, required=False, allow_blank=True)

    def validate_consent(self, value: bool) -> bool:
        if not value:
            raise serializers.ValidationError("consent required", code="required")
        return value


class TokenSerializer(serializers.Serializer[Any]):
    token = serializers.CharField(max_length=500)


class BetaSignupView(PublicAPIView):
    throttle_classes = (PublicFormThrottle,)

    @extend_schema(operation_id="createBetaSignup", request=SignupSerializer)
    def post(self, request: Request) -> Response:
        data = validated(SignupSerializer, request.data)
        verify_turnstile(data.get("captcha"), remote_ip=client_ip(request))
        services.register(
            email=data["email"].strip(),
            name=data["name"].strip(),
            platform=data["platform"],
            locale=active_locale(),
            country=data["country"],
        )
        # Même réponse que l'adresse soit nouvelle ou déjà inscrite
        return Response(status=status.HTTP_202_ACCEPTED)


class BetaConfirmView(PublicAPIView):
    throttle_classes = (PublicFormThrottle,)

    @extend_schema(operation_id="confirmBetaSignup", request=TokenSerializer)
    def post(self, request: Request) -> Response:
        tester = services.confirm(token=validated(TokenSerializer, request.data)["token"])
        return Response({"status": tester.status})


class BetaUnsubscribeView(PublicAPIView):
    throttle_classes = (PublicFormThrottle,)

    @extend_schema(operation_id="unsubscribeBeta", request=TokenSerializer)
    def post(self, request: Request) -> Response:
        services.unsubscribe(token=validated(TokenSerializer, request.data)["token"])
        return Response(status=status.HTTP_204_NO_CONTENT)
