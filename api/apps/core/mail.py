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
    # Remplace le cached_property de Django (absent des stubs), avec le même certificat client.
    @cached_property
    def ssl_context(self) -> ssl.SSLContext:
        context = ssl.create_default_context()
        if self.ssl_certfile:
            context.load_cert_chain(self.ssl_certfile, self.ssl_keyfile)
        if not settings.EMAIL_SSL_VERIFY:
            context.check_hostname = False
            context.verify_mode = ssl.CERT_NONE
        return context
