"""Emails du programme bêta, rendus dans la langue du testeur et envoyés par Celery (tâche des emails du compte)."""

from __future__ import annotations

from typing import Final

from celery import current_app
from django.conf import settings
from django.core import signing
from django.utils import translation
from django.utils.translation import gettext as _

from apps.accounts.emails import SEND_ACCOUNT_EMAIL_TASK
from apps.beta.models import BetaTester
from apps.core import settings_store
from apps.core.i18n import to_django_locale

CONFIRM_SALT: Final = "beta.confirm"
UNSUBSCRIBE_SALT: Final = "beta.unsubscribe"
CONFIRM_MAX_AGE_S: Final = 7 * 24 * 3600


def token_for(tester: BetaTester, salt: str) -> str:
    return signing.dumps(str(tester.pk), salt=salt)


def _link(tester: BetaTester, path: str, salt: str) -> str:
    base = settings.WEB_BASE_URL.rstrip("/")
    return f"{base}/{tester.locale}/beta/{path}?token={token_for(tester, salt)}"


def download_url(tester: BetaTester) -> str:
    key = "beta.android_url" if tester.platform == "android" else "beta.ios_url"
    return str(settings_store.get(key, "") or "")


def _footer(tester: BetaTester) -> str:
    return "\n\n" + _("Pour ne plus recevoir les versions bêta : %(link)s") % {
        "link": _link(tester, "unsubscribe", UNSUBSCRIBE_SALT)
    }


def _render(tester: BetaTester, kind: str) -> tuple[str, str]:
    with translation.override(to_django_locale(tester.locale)):
        if kind == "confirm":
            return _("Confirme ton inscription à la bêta Omeo"), _(
                "Merci de vouloir tester Omeo ! Confirme ton adresse en ouvrant ce lien (valable 7 jours) : %(link)s\n"
                "Si tu n'es pas à l'origine de cette demande, ignore ce message."
            ) % {"link": _link(tester, "confirm", CONFIRM_SALT)}
        if kind == "received":
            return _("Ton inscription à la bêta Omeo est enregistrée"), _(
                "Ton adresse est confirmée. L'équipe valide les testeurs au fil de l'eau : tu recevras un email avec "
                "le lien de la dernière version dès que ton inscription sera acceptée."
            ) + _footer(tester)
        if kind == "rejected":
            return _("Ton inscription à la bêta Omeo"), _(
                "Merci pour ton intérêt ! Toutes les places de testeurs sont prises pour le moment. "
                "L'application sera bientôt disponible pour tout le monde."
            )
        if kind in ("approved", "release"):
            version = str(settings_store.get("beta.latest_version", "") or "")
            subject = (
                _("Bienvenue dans la bêta Omeo")
                if kind == "approved"
                else _("Nouvelle version bêta d'Omeo : %(version)s") % {"version": version}
            )
            intro = (
                _("Ton inscription est acceptée, merci de nous aider à améliorer Omeo !")
                if kind == "approved"
                else _("Une nouvelle version bêta est disponible.")
            )
            body = (
                intro
                + "\n\n"
                + _("Installe la dernière version (%(version)s) : %(link)s")
                % {
                    "version": version or "-",
                    "link": download_url(tester),
                }
            )
            body += "\n" + _("Tes retours sont précieux : réponds à cet email ou écris-nous depuis l'application.")
            return subject, body + _footer(tester)
    raise ValueError(f"Unknown beta email kind: {kind}")


def send(tester: BetaTester, kind: str) -> None:
    subject, body = _render(tester, kind)
    current_app.send_task(SEND_ACCOUNT_EMAIL_TASK, kwargs={"to": tester.email, "subject": subject, "body": body})
