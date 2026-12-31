"""Backend SMTP dont la vérification du certificat du serveur peut être coupée.

Le serveur mail partagé (Stalwart) présente un certificat autosigné : avec la vérification
active, Django refuse de s'y connecter et aucun email ne part. `EMAIL_SSL_VERIFY=False` garde
le chiffrement mais accepte ce certificat. À remettre à True dès qu'un vrai certificat est servi.
"""

from __future__ import annotations

import ssl
from functools import cached_property

from django.conf import settings
from django.core.mail.backends.smtp import EmailBackend as SmtpEmailBackend


class EmailBackend(SmtpEmailBackend):
    @cached_property
    def ssl_context(self) -> ssl.SSLContext:
        context = super().ssl_context
        if not settings.EMAIL_SSL_VERIFY:
            context.check_hostname = False
            context.verify_mode = ssl.CERT_NONE
        return context
