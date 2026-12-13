from __future__ import annotations

from typing import Any

from django.apps import AppConfig
from django.conf import settings
from django.db.models.signals import pre_delete


def _forget_user(sender: Any, instance: Any, **_kwargs: Any) -> None:
    from apps.blog.services import forget_user

    forget_user(instance)


class BlogConfig(AppConfig):
    name = "apps.blog"

    def ready(self) -> None:
        # RGPD : les commentaires d'un compte supprimé sont effacés, ses likes retirés des compteurs
        pre_delete.connect(_forget_user, sender=settings.AUTH_USER_MODEL, dispatch_uid="blog.forget_user")
