"""Vues de l'app d'annotation (préfixe /api/v1/annotation) : invitation, file, plats proposés, avis."""

from __future__ import annotations

from typing import Any
from zoneinfo import ZoneInfo, ZoneInfoNotFoundError

from django.conf import settings
from drf_spectacular.utils import extend_schema
from rest_framework import serializers, status
from rest_framework.request import Request
from rest_framework.response import Response

from apps.annotation import motivation, payroll, quality, selectors, services, stats, vigilance
from apps.annotation.permissions import HasPayoutMethod, IsActiveAnnotator, IsValidator, NotAnnotator
from apps.core.errors import NotFound
from apps.core.throttles import AnnotationInviteThrottle, AnnotationReviewThrottle, UserThrottle
from apps.core.views import AppAPIView, authenticated_user, validated
from apps.foodscan.models import ScanReview
from apps.foodscan.schemas import normalize_key


class AcceptSerializer(serializers.Serializer[Any]):
    code = serializers.RegexField(r"^[A-Za-z0-9 -]{6,20}$")


class QueueSerializer(serializers.Serializer[Any]):
    dish = serializers.RegexField(r"^[a-z0-9_]{1,80}$", required=False)
    limit = serializers.IntegerField(min_value=1, max_value=50, required=False)


class PeriodSerializer(serializers.Serializer[Any]):
    period = serializers.ChoiceField(choices=["day", "week"], required=False, default="day")
    tz = serializers.CharField(max_length=64, required=False, default="UTC")

    def validate_tz(self, value: str) -> ZoneInfo:
        try:
            return ZoneInfo(value)
        except (ZoneInfoNotFoundError, ValueError) as exc:
            raise serializers.ValidationError("unknown time zone", code="invalid") from exc


PORTIONS = ["small", "normal", "large"]


class ReviewItemSerializer(serializers.Serializer[Any]):
    food_id = serializers.UUIDField()
    grams = serializers.IntegerField(min_value=1, max_value=2000)


class TimezoneSerializer(serializers.Serializer[Any]):
    tz = serializers.CharField(max_length=64, required=False, default="UTC")

    def validate_tz(self, value: str) -> ZoneInfo:
        try:
            return ZoneInfo(value)
        except (ZoneInfoNotFoundError, ValueError) as exc:
            raise serializers.ValidationError("unknown time zone", code="invalid") from exc


class FieldPhotoSerializer(serializers.Serializer[Any]):
    upload_id = serializers.UUIDField()
    dish_key = serializers.RegexField(r"^[a-z0-9_]{1,80}$")
    portion = serializers.ChoiceField(choices=PORTIONS, required=False, allow_null=True)


class ReviewSerializer(serializers.Serializer[Any]):
    verdict = serializers.ChoiceField(choices=ScanReview.Verdict.choices)
    corrected_dish_key = serializers.RegexField(r"^[a-z0-9_]{1,80}$", required=False, allow_null=True)
    unusable_reason = serializers.ChoiceField(
        choices=ScanReview.UnusableReason.choices, required=False, allow_null=True
    )
    duration_ms = serializers.IntegerField(min_value=0, max_value=3_600_000, required=False, allow_null=True)
    items = serializers.ListField(child=ReviewItemSerializer(), max_length=15, required=False, allow_null=True)
    portion = serializers.ChoiceField(choices=PORTIONS, required=False, allow_null=True)

    def validate(self, attrs: dict[str, Any]) -> dict[str, Any]:
        if attrs["verdict"] == ScanReview.Verdict.WRONG_DISH and not attrs.get("corrected_dish_key"):
            raise serializers.ValidationError(
                {"corrected_dish_key": serializers.ErrorDetail("required for wrong_dish", code="required")}
            )
        return attrs


class ArbitrationQuerySerializer(serializers.Serializer[Any]):
    dish = serializers.RegexField(r"^[a-z0-9_]{1,80}$", required=False)


class DecisionSerializer(serializers.Serializer[Any]):
    decision = serializers.ChoiceField(choices=["dish", "unusable"])
    dish_key = serializers.RegexField(r"^[a-z0-9_]{1,80}$", required=False)

    def validate(self, attrs: dict[str, Any]) -> dict[str, Any]:
        if attrs["decision"] == "dish" and not attrs.get("dish_key"):
            raise serializers.ValidationError(
                {"dish_key": serializers.ErrorDetail("required for dish", code="required")}
            )
        return attrs


class AnnotatorView(AppAPIView):
    @extend_schema(operation_id="getAnnotator")
    def get(self, request: Request) -> Response:
        annotator = selectors.annotator_of(request.user)
        if annotator is None:
            raise NotAnnotator()
        return Response(selectors.annotator_out(annotator))


class AcceptInvitationView(AppAPIView):
    throttle_classes = (UserThrottle, AnnotationInviteThrottle)

    @extend_schema(operation_id="acceptAnnotatorInvitation", request=AcceptSerializer)
    def post(self, request: Request) -> Response:
        data = validated(AcceptSerializer, request.data)
        annotator = services.accept_invitation(user=authenticated_user(request), code=data["code"])
        return Response(selectors.annotator_out(annotator), status=status.HTTP_201_CREATED)


class QueueView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, HasPayoutMethod)

    @extend_schema(operation_id="getAnnotationQueue")
    def get(self, request: Request) -> Response:
        params = validated(QueueSerializer, request.query_params)
        limit = min(params.get("limit") or settings.ANNOTATION_QUEUE_MAX, settings.ANNOTATION_QUEUE_MAX)
        items = selectors.queue(annotator=request.annotator, dish=params.get("dish"), limit=limit)
        return Response({"items": [selectors.card_out(item) for item in items]})


class CandidatesView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="listAnnotationDishCandidates")
    def get(self, request: Request, key: str) -> Response:
        predicted_key = normalize_key(key)
        if not predicted_key:
            raise NotFound()
        country = request.annotator.country
        return Response(selectors.candidates_for(country=country, predicted_key=predicted_key))


class DishesView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="listAnnotationDishes")
    def get(self, request: Request) -> Response:
        params = validated(PeriodSerializer, request.query_params)
        return Response(stats.dishes_overview(annotator=request.annotator, period=params["period"], tz=params["tz"]))


class DishDetailView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="getAnnotationDish")
    def get(self, request: Request, key: str) -> Response:
        params = validated(PeriodSerializer, request.query_params)
        dish_key = normalize_key(key)
        detail = (
            stats.dish_detail(annotator=request.annotator, key=dish_key, period=params["period"], tz=params["tz"])
            if dish_key
            else None
        )
        if detail is None:
            raise NotFound()
        return Response(detail)


class ReviewView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, HasPayoutMethod)
    throttle_classes = (UserThrottle, AnnotationReviewThrottle)

    @extend_schema(operation_id="putAnnotationReview", request=ReviewSerializer)
    def put(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(ReviewSerializer, request.data)
        recorded = services.record_review(
            annotator=request.annotator,
            analysis_id=id,
            verdict=data["verdict"],
            corrected_dish_key=data.get("corrected_dish_key"),
            unusable_reason=data.get("unusable_reason"),
            duration_ms=data.get("duration_ms"),
            items=[dict(i) for i in data.get("items") or []],
            portion=data.get("portion"),
        )
        control = recorded.control
        return Response(
            {
                "analysis_id": recorded.item.analysis_id,
                "verdict": recorded.review.verdict,
                "corrected_dish_key": recorded.review.correct_key
                if recorded.review.verdict == ScanReview.Verdict.WRONG_DISH
                else None,
                "control": None
                if control is None
                else {
                    "correct": control.correct,
                    "expected": {"key": control.expected_key, "label": control.expected_label}
                    if control.expected_key
                    else None,
                },
            }
        )


class ArbitrationView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsValidator)

    @extend_schema(operation_id="listAnnotationArbitration")
    def get(self, request: Request) -> Response:
        params = validated(ArbitrationQuerySerializer, request.query_params)
        items = selectors.disputed_items(validator=request.annotator, dish=params.get("dish"), limit=50)
        return Response({"items": items})


class ArbitrationDecisionView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsValidator)
    throttle_classes = (UserThrottle, AnnotationReviewThrottle)

    @extend_schema(operation_id="decideAnnotationArbitration", request=DecisionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(DecisionSerializer, request.data)
        item = quality.arbitrate(
            validator=request.annotator,
            analysis_id=id,
            decision=data["decision"],
            dish_key=data.get("dish_key"),
            request=request,
        )
        return Response(
            {"analysis_id": item.analysis_id, "status": item.status, "verdict_key": item.verdict_key or None}
        )


class FoodsView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="listAnnotationFoods")
    def get(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        item = selectors.reviewable_item(annotator=request.annotator, analysis_id=id)
        if item is None:
            raise NotFound()
        return Response({"items": selectors.foods_for(item)})


class StatsView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="getAnnotatorStats")
    def get(self, request: Request) -> Response:
        params = validated(TimezoneSerializer, request.query_params)
        return Response(motivation.me_stats(annotator=request.annotator, tz=params["tz"]))


def warning_out(warning: Any) -> dict[str, Any]:
    return {
        "id": warning.pk,
        "kind": warning.kind,
        "params": warning.params,
        "read": warning.read_at is not None,
        "created_at": warning.created_at,
    }


class WarningsView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="listAnnotatorWarnings")
    def get(self, request: Request) -> Response:
        rows = vigilance.warnings_for(request.annotator)
        return Response(
            {"warnings": [warning_out(w) for w in rows], "unread_count": sum(1 for w in rows if w.read_at is None)}
        )


class WarningsReadView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="markAnnotatorWarningsRead", request=None)
    def post(self, request: Request) -> Response:
        vigilance.mark_read(request.annotator)
        return Response(status=status.HTTP_204_NO_CONTENT)


class PayoutMethodSerializer(serializers.Serializer[Any]):
    operator = serializers.CharField(max_length=20)
    phone = serializers.CharField(max_length=24, allow_blank=True)  # vide : numéro vérifié gardé
    holder_name = serializers.CharField(max_length=120)
    legal_name = serializers.CharField(max_length=120)
    owner_confirmed = serializers.BooleanField()


class PayoutCodeSerializer(serializers.Serializer[Any]):
    code = serializers.RegexField(r"^\d{6}$")


class PayoutMethodView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="getAnnotatorPayoutMethod")
    def get(self, request: Request) -> Response:
        return Response(payroll.payout_out(request.annotator))

    @extend_schema(operation_id="setAnnotatorPayoutMethod", request=PayoutMethodSerializer)
    def put(self, request: Request) -> Response:
        data = validated(PayoutMethodSerializer, request.data)
        return Response(payroll.set_payout_method(annotator=request.annotator, **data))


class PayoutVerifyView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)
    throttle_classes = (UserThrottle, AnnotationInviteThrottle)

    @extend_schema(operation_id="verifyAnnotatorPayoutMethod", request=PayoutCodeSerializer)
    def post(self, request: Request) -> Response:
        data = validated(PayoutCodeSerializer, request.data)
        return Response(payroll.verify_code(annotator=request.annotator, code=data["code"]))


class PayoutResendView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)
    throttle_classes = (UserThrottle, AnnotationInviteThrottle)

    @extend_schema(operation_id="resendAnnotatorPayoutCode", request=None)
    def post(self, request: Request) -> Response:
        return Response(payroll.resend_code(annotator=request.annotator))


class PayrollView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, IsActiveAnnotator)

    @extend_schema(operation_id="getAnnotatorPayroll")
    def get(self, request: Request) -> Response:
        return Response(payroll.payroll_out(request.annotator))


class FieldPhotosView(AppAPIView):
    permission_classes = (*AppAPIView.permission_classes, HasPayoutMethod)
    throttle_classes = (UserThrottle, AnnotationReviewThrottle)

    @extend_schema(operation_id="createAnnotationFieldPhoto", request=FieldPhotoSerializer)
    def post(self, request: Request) -> Response:
        data = validated(FieldPhotoSerializer, request.data)
        field = services.create_field_photo(
            annotator=request.annotator,
            upload_id=data["upload_id"],
            dish_key=data["dish_key"],
            portion=data.get("portion") or "",
        )
        return Response(
            {"analysis_id": field.analysis_id, "dish_key": field.dish_key, "dish_label": field.dish_label},
            status=status.HTTP_201_CREATED,
        )
