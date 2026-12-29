"""Accès aux opérations de l'annotateur : compte actif rattaché à un pays, sinon 403 `not_annotator`."""

from __future__ import annotations

from django.utils.translation import gettext_lazy as _
from rest_framework.permissions import BasePermission
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.annotation import payroll
from apps.annotation.selectors import active_annotator
from apps.core.errors import Forbidden, NotAuthenticated


class NotAnnotator(Forbidden):
    code = "not_annotator"
    title = _("Ce compte n'est pas annotateur")


class IsActiveAnnotator(BasePermission):
    """Place l'annotateur sur la requête (`request.annotator`) pour éviter une seconde lecture."""

    def has_permission(self, request: Request, view: APIView) -> bool:
        if not request.user or not request.user.is_authenticated:
            raise NotAuthenticated()
        annotator = active_annotator(request.user)
        if annotator is None:
            raise NotAnnotator()
        request.annotator = annotator  # type: ignore[attr-defined]
        return True


class NotValidator(Forbidden):
    code = "not_validator"
    title = _("Ce compte n'est pas validateur")


class IsValidator(IsActiveAnnotator):
    """Annotateur actif nommé validateur de son pays (F8)."""

    def has_permission(self, request: Request, view: APIView) -> bool:
        super().has_permission(request, view)
        if not request.annotator.is_validator:
            raise NotValidator()
        return True


class HasPayoutMethod(IsActiveAnnotator):
    """Annotateur actif au profil de paiement vérifié (F15) : sans lui, pas d'avis à payer."""

    def has_permission(self, request: Request, view: APIView) -> bool:
        super().has_permission(request, view)
        payroll.require_payout(request.annotator)
        return True
