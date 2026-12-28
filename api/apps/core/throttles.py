"""
Limites de débit (conventions-api.md) :
- `/auth/login`, `/auth/password/forgot`, `/auth/mfa/verify` : 5/min par IP ET par compte ;
- `/auth/register` : 10/h par IP ;
- formulaires publics : 5/h par IP (plus captcha) ; lectures publiques : 60/min par IP ;
- utilisateur connecté : 120/min ; staff : 600/min.
"""

from __future__ import annotations

import hashlib
from typing import TYPE_CHECKING, Any

from rest_framework.request import Request
from rest_framework.throttling import SimpleRateThrottle

if TYPE_CHECKING:
    # Annotations seulement : ce module est chargé par DEFAULT_THROTTLE_CLASSES pendant l'import de
    # rest_framework.views, qui ne peut donc pas être importé ici à l'exécution.
    from rest_framework.views import APIView


class IpThrottle(SimpleRateThrottle):
    def get_cache_key(self, request: Request, view: APIView) -> str | None:
        return self.cache_format % {"scope": self.scope, "ident": self.get_ident(request)}


class AuthIpThrottle(IpThrottle):
    scope = "auth"


class AuthAccountThrottle(SimpleRateThrottle):
    """Par compte visé, pour freiner le bourrage d'identifiants réparti sur plusieurs IP.

    Pour un jeton MFA, la clé est l'utilisateur qu'il désigne, pas le jeton : chaque connexion en émet un
    nouveau, qui ne doit pas ouvrir un nouveau compteur (docs/technique/securite-force-brute.md, F1).
    """

    scope = "auth"

    def get_cache_key(self, request: Request, view: APIView) -> str | None:
        from apps.accounts.mfa import uid_from_mfa_token  # noqa: PLC0415 - ce module est chargé avant les apps

        data: Any = request.data if isinstance(request.data, dict) else {}
        token = str(data.get("mfa_token") or "")
        uid = uid_from_mfa_token(token) if token else None
        ident = f"user:{uid}" if uid else str(data.get("email") or token).strip().lower()
        if not ident:
            return None
        digest = hashlib.sha256(ident.encode()).hexdigest()[:32]
        return self.cache_format % {"scope": f"{self.scope}_account", "ident": digest}


class AuthUserThrottle(SimpleRateThrottle):
    """Par utilisateur connecté, pour le code redemandé avant une action sensible
    (docs/technique/securite-force-brute.md, F4). Ignore les requêtes anonymes."""

    scope = "auth"

    def get_cache_key(self, request: Request, view: APIView) -> str | None:
        user = getattr(request, "user", None)
        if not (user and user.is_authenticated):
            return None
        return self.cache_format % {"scope": f"{self.scope}_user", "ident": user.pk}


class RegisterThrottle(IpThrottle):
    scope = "register"


class PublicFormThrottle(IpThrottle):
    scope = "public_form"


class PublicReadThrottle(IpThrottle):
    """Lectures publiques (configuration, villes, contenus légaux)."""

    scope = "public_read"


class UserThrottle(SimpleRateThrottle):
    """120/min pour l'app, 600/min pour le staff. Ignore les requêtes anonymes (gérées par les throttles d'IP)."""

    scope = "user"

    def allow_request(self, request: Request, view: APIView) -> bool:
        user = request.user
        if user and user.is_authenticated and getattr(user, "is_staff", False):
            self.scope = "staff"
        else:
            self.scope = "user"
        self.rate = self.get_rate()
        self.num_requests, self.duration = self.parse_rate(self.rate)
        return super().allow_request(request, view)

    def get_cache_key(self, request: Request, view: APIView) -> str | None:
        if not request.user or not request.user.is_authenticated:
            return None
        return self.cache_format % {"scope": self.scope, "ident": request.user.pk}


class _PerUserThrottle(SimpleRateThrottle):
    """Par utilisateur connecté, sur une action précise (anonymes ignorés : l'authentification les refuse)."""

    def get_cache_key(self, request: Request, view: APIView) -> str | None:
        if not request.user or not request.user.is_authenticated:
            return None
        return self.cache_format % {"scope": self.scope, "ident": request.user.pk}


class BlogCommentThrottle(_PerUserThrottle):
    """Commentaires du blog : 5 par minute."""

    scope = "blog_comment"


class BlogCommentDailyThrottle(_PerUserThrottle):
    """Commentaires du blog : 50 par jour."""

    scope = "blog_comment_day"


class BlogReportThrottle(_PerUserThrottle):
    scope = "blog_report"


class AnnotationInviteThrottle(_PerUserThrottle):
    """Saisie d'un code d'invitation annotateur : 10 par heure (anti force brute)."""

    scope = "annotation_invite"


class AnnotationReviewThrottle(_PerUserThrottle):
    """Avis d'annotation : 60 par minute (un avis prend environ 5 s)."""

    scope = "annotation_review"
