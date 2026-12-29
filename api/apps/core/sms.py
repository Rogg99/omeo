"""
Envoi de SMS (codes de vérification). Aucun fournisseur n'est encore branché : `SMS_BACKEND` vaut
`console` (le code part dans le journal, développement et tests) ou `disabled` (refus, 503). Le texte
envoyé n'est jamais journalisé hors du mode console.
"""

from __future__ import annotations

import logging

from django.conf import settings

from apps.core.errors import ApiError

logger = logging.getLogger(__name__)


class SmsUnavailable(ApiError):
    status_code = 503
    code = "sms_unavailable"
    title = "SMS indisponible"


def send(*, phone: str, text: str) -> None:
    backend = getattr(settings, "SMS_BACKEND", "disabled")
    if backend == "console":
        logger.info("sms to …%s: %s", phone[-4:], text)
        return
    raise SmsUnavailable()
