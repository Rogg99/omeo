"""Back-office du socle : validations à quatre yeux, journal d'audit, réglages de l'application."""

from __future__ import annotations

import json
from typing import Any, ClassVar, Final

from django.core.serializers.json import DjangoJSONEncoder
from django.db import transaction
from django.db.models import Q
from drf_spectacular.utils import extend_schema
from rest_framework import serializers
from rest_framework.permissions import IsAuthenticated
from rest_framework.request import Request
from rest_framework.response import Response

from apps.core import access, audit, integrations, secret_settings, settings_store
from apps.core.approvals import ApprovalService, is_enabled
from apps.core.errors import ForbiddenRole, NotFound, ValidationFailed
from apps.core.models import ApprovalKind, ApprovalRequest, AuditLog
from apps.core.pagination import apply_ordering, page_body, page_paginate
from apps.core.permissions import AUTHENTICATED_STAFF, HasPermission, RequiresStepUp
from apps.core.presenters import approval_out, staff_name
from apps.core.views import AdminAPIView, authenticated_user, validated

SETTING_SECTIONS: Final = (
    "four_eyes",
    "billing",
    "nutrition",
    "ai",
    "app",
    "trial",
    "referral",
    "challenges",
    "notifications",
    "beta",
)
SUPERADMIN_ONLY_SECTIONS: Final = frozenset({"four_eyes"})


class ApprovalFilterSerializer(serializers.Serializer[Any]):
    status = serializers.ChoiceField(choices=["pending", "approved", "rejected", "expired", "canceled"], required=False)
    mine = serializers.BooleanField(required=False, default=False)


class DecisionSerializer(serializers.Serializer[Any]):
    decision = serializers.ChoiceField(choices=["approve", "reject"])
    comment = serializers.CharField(max_length=500, required=False, allow_blank=True, default="")


class ApprovalsView(AdminAPIView):
    required_permission = "approvals.decide"

    @extend_schema(operation_id="adminListApprovals")
    def get(self, request: Request) -> Response:
        params = validated(ApprovalFilterSerializer, request.query_params)
        user = authenticated_user(request)
        domains = [d for d in ("content", "finance", "settings") if access.can_decide_domain(user, d)]
        queryset = ApprovalRequest.objects.select_related("requested_by", "decided_by")
        queryset = (
            queryset.filter(requested_by=user)
            if params["mine"]
            else queryset.filter(Q(domain__in=domains) | Q(requested_by=user))
        )
        if params.get("status"):
            queryset = queryset.filter(status=params["status"])
        rows, meta = page_paginate(request, queryset.order_by("-created_at"))
        return Response(page_body([approval_out(a) for a in rows], meta))


class ApprovalDecisionView(AdminAPIView):
    permission_classes = (IsAuthenticated, HasPermission, RequiresStepUp)
    required_permission = "approvals.decide"

    @extend_schema(operation_id="adminDecideApproval", request=DecisionSerializer)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002 - nom imposé par le contrat
        data = validated(DecisionSerializer, request.data)
        if not ApprovalRequest.objects.filter(pk=id).exists():
            raise NotFound()
        if data["decision"] == "approve":
            approval = ApprovalService.approve(
                approval_id=id, decider=request.user, comment=data["comment"], request=request
            )
        else:
            approval = ApprovalService.reject(
                approval_id=id, decider=request.user, comment=data["comment"], request=request
            )
        return Response(approval_out(approval))


class ApprovalCancelView(AdminAPIView):
    required_permission = AUTHENTICATED_STAFF

    @extend_schema(operation_id="adminCancelApproval", request=None)
    def post(self, request: Request, id: Any) -> Response:  # noqa: A002
        if not ApprovalRequest.objects.filter(pk=id).exists():
            raise NotFound()
        return Response(approval_out(ApprovalService.cancel(approval_id=id, actor=request.user, request=request)))


class AuditFilterSerializer(serializers.Serializer[Any]):
    actor_id = serializers.UUIDField(required=False)
    action = serializers.CharField(max_length=80, required=False)
    target_type = serializers.CharField(max_length=60, required=False)
    target_id = serializers.CharField(max_length=64, required=False)
    to = serializers.DateTimeField(required=False)


class AuditView(AdminAPIView):
    required_permission = "audit.view"

    @extend_schema(operation_id="adminListAudit")
    def get(self, request: Request) -> Response:
        params = validated(AuditFilterSerializer, request.query_params)
        queryset = AuditLog.objects.select_related("actor")
        for field in ("actor_id", "target_type", "target_id"):
            if params.get(field):
                queryset = queryset.filter(**{field: params[field]})
        if params.get("action"):
            queryset = queryset.filter(action__startswith=params["action"])
        if request.query_params.get("from"):
            queryset = queryset.filter(
                created_at__gte=serializers.DateTimeField().to_internal_value(request.query_params["from"])
            )
        if params.get("to"):
            queryset = queryset.filter(created_at__lte=params["to"])
        rows, meta = page_paginate(
            request, apply_ordering(request, queryset, allowed=["created_at"], default="-created_at")
        )
        return Response(
            page_body(
                [
                    {
                        "id": e.id,
                        "actor": staff_name(e.actor),
                        "action": e.action,
                        "target_type": e.target_type,
                        "target_id": e.target_id,
                        "before": e.before,
                        "after": e.after,
                        "ip": e.ip or "",
                        "created_at": e.created_at,
                    }
                    for e in rows
                ],
                meta,
            )
        )


def settings_out() -> dict[str, Any]:
    values = settings_store.all_values()
    out: dict[str, Any] = {section: {} for section in SETTING_SECTIONS}
    for key, value in values.items():
        section, _, name = key.partition(".")
        if section in out and name and not secret_settings.is_secret(key):
            out[section][name] = value
    for key in secret_settings.SECRET_KEYS:
        out[key.partition(".")[0]].update(secret_settings.public_view(key))
    return out


# Champs en lecture seule renvoyés à la place des secrets : ignorés en écriture.
_SECRET_VIEW_KEYS: Final = frozenset(
    f"{k}{suffix}" for k in secret_settings.SECRET_KEYS for suffix in ("_set", "_hint")
)


def _split_secrets(changes: dict[str, Any]) -> dict[str, str | None]:
    """Retire des changements les secrets (null efface, "" ne change rien) et leurs champs en lecture seule."""
    secrets: dict[str, str | None] = {}
    for key in list(changes):
        if key in _SECRET_VIEW_KEYS:
            del changes[key]
        elif secret_settings.is_secret(key):
            raw = changes.pop(key)
            if raw == "":
                continue
            try:
                secrets[key] = secret_settings.validate(raw)
            except ValueError as exc:
                raise ValidationFailed(errors={key: [{"code": "invalid", "message": str(exc)}]}) from exc
    return secrets


class SettingsView(AdminAPIView):
    permission_classes = (IsAuthenticated, HasPermission, RequiresStepUp)
    permission_map: ClassVar[dict[str, str] | None] = {"GET": "settings.view", "PATCH": "settings.edit"}
    step_up_actions: ClassVar[set[str]] = {"PATCH"}

    @extend_schema(operation_id="adminGetSettings")
    def get(self, request: Request) -> Response:
        return Response(settings_out())

    @extend_schema(operation_id="adminUpdateSettings")
    def patch(self, request: Request) -> Response:
        data = dict(request.data) if isinstance(request.data, dict) else {}
        reason = str(data.pop("reason", "")).strip()
        if not 3 <= len(reason) <= 500:
            raise ValidationFailed(errors={"reason": [{"code": "required", "message": "3..500 characters"}]})
        unknown = set(data) - set(SETTING_SECTIONS)
        if unknown or not all(isinstance(v, dict) for v in data.values()):
            raise ValidationFailed(errors={"settings": [{"code": "invalid", "message": f"unknown {sorted(unknown)}"}]})
        if SUPERADMIN_ONLY_SECTIONS & set(data) and "superadmin" not in _roles(request.user):
            raise ForbiddenRole(meta={"section": "four_eyes"})
        current = settings_store.all_values()
        changes = {f"{section}.{name}": value for section, values in data.items() for name, value in values.items()}
        secrets = _split_secrets(changes)
        secrets_before = {k: secret_settings.MASK if secret_settings.read(k) else None for k in secrets}
        nutrition = {k: v for k, v in changes.items() if k.startswith("nutrition.")}
        direct = {k: v for k, v in changes.items() if k not in nutrition}
        with transaction.atomic():
            for key, secret in secrets.items():
                secret_settings.write(key, secret, updated_by_id=request.user.pk)
            if secrets:
                audit.record(
                    actor=request.user,
                    action="settings.secret_update",
                    target_type="setting",
                    target_id=",".join(sorted(secrets)),
                    before=secrets_before,
                    after={k: secret_settings.MASK if v else None for k, v in secrets.items()},
                    reason=reason,
                    request=request,
                )
            for key, value in direct.items():
                settings_store.set_value(key, value, updated_by_id=request.user.pk)
            if direct:
                audit.record(
                    actor=request.user,
                    action="settings.update",
                    target_type="setting",
                    target_id=",".join(sorted(direct)),
                    before={k: current.get(k) for k in direct},
                    after=direct,
                    reason=reason,
                    request=request,
                )
            if nutrition and is_enabled("settings"):
                approval = ApprovalService.create(
                    kind=ApprovalKind.SETTINGS_NUTRITION,
                    payload={"changes": nutrition},
                    diff={"before": {k: current.get(k) for k in nutrition}, "after": nutrition},
                    target_type="setting",
                    target_id="nutrition",
                    reason=reason,
                    requested_by=request.user,
                    request=request,
                )
                return Response(approval_out(approval), status=202)
            for key, value in nutrition.items():
                settings_store.set_value(key, value, updated_by_id=request.user.pk)
        return Response(settings_out())


def _roles(user: Any) -> list[str]:
    return list(user.staff_roles.values_list("role", flat=True))


def apply_settings_nutrition(approval: ApprovalRequest, decider: Any) -> dict[str, Any]:
    """Exécuteur à quatre yeux : applique les constantes nutritionnelles approuvées."""
    changes: dict[str, Any] = approval.payload["changes"]
    for key, value in changes.items():
        settings_store.set_value(key, value, updated_by_id=decider.pk)
    return changes


# ───────────────────────── Fournisseurs (paiement web, IA) ─────────────────────────


class IntegrationUpdateSerializer(serializers.Serializer[Any]):
    enabled = serializers.BooleanField(required=False)
    priority = serializers.IntegerField(min_value=1, max_value=1000, required=False)
    config = serializers.DictField(
        child=serializers.CharField(max_length=500, allow_blank=True, allow_null=True), required=False
    )
    # Clé absente = inchangée ; chaîne vide ou null = supprimée. Jamais renvoyées en clair.
    secrets = serializers.DictField(
        child=serializers.CharField(max_length=4000, allow_blank=True, allow_null=True, trim_whitespace=True),
        required=False,
    )
    reason = serializers.CharField(min_length=3, max_length=500)


class IntegrationsView(AdminAPIView):
    required_permission = "settings.view"

    @extend_schema(operation_id="adminListIntegrations")
    def get(self, request: Request) -> Response:
        return Response(integrations.list_out())


class IntegrationDetailView(AdminAPIView):
    permission_classes = (IsAuthenticated, HasPermission, RequiresStepUp)
    required_permission = "settings.edit"

    @extend_schema(operation_id="adminUpdateIntegration", request=IntegrationUpdateSerializer)
    def patch(self, request: Request, kind: str, code: str) -> Response:
        spec = integrations.spec_for(kind, code)
        if spec is None:
            raise NotFound()
        data = validated(IntegrationUpdateSerializer, request.data)
        try:
            before, after = integrations.update(
                spec=spec,
                enabled=data.get("enabled"),
                priority=data.get("priority"),
                config=data.get("config"),
                secrets=data.get("secrets"),
                updated_by=request.user,
            )
        except integrations.IncompleteProvider as exc:
            raise ValidationFailed(
                errors={name: [{"code": "required", "message": "required to enable"}] for name in exc.missing}
            ) from None
        audit.record(
            actor=request.user,
            action="integration.update",
            target_type="integration",
            target_id=f"{kind}:{code}",
            # secrets masqués (défini / 4 derniers caractères) ; dates sérialisées pour le JSON du journal
            before=json.loads(json.dumps(before, cls=DjangoJSONEncoder)),
            after=json.loads(json.dumps(after, cls=DjangoJSONEncoder)),
            reason=data["reason"],
            request=request,
        )
        return Response(after)
