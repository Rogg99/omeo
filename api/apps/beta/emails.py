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
from apps.core.email_layout import Block, Box, Button, Email, Para, Small, render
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


def _unsubscribe(tester: BetaTester) -> dict[str, object]:
    url = _link(tester, "unsubscribe", UNSUBSCRIBE_SALT)
    return {
        "footer": (_("Tu reçois cet email parce que tu t'es inscrit à la bêta Omeo."),),
        "footer_link": (_("Ne plus recevoir les versions bêta"), url),
        "extra_headers": {"List-Unsubscribe": f"<{url}>"},
    }


def _build(tester: BetaTester, kind: str) -> Email:  # noqa: PLR0911 - un gabarit par type
    lang = tester.locale.split("-")[0]
    if kind == "confirm":
        return Email(
            subject=_("Confirme ton inscription à la bêta Omeo"),
            preheader=_("Un clic pour rejoindre la liste des testeurs."),
            eyebrow=_("Bêta"),
            heading=_("Confirme ton inscription à la bêta"),
            blocks=(
                Para(_("Merci de vouloir tester Omeo ! Confirme ton adresse pour rejoindre la liste des testeurs.")),
                Button(_("Confirmer mon inscription"), _link(tester, "confirm", CONFIRM_SALT)),
                Small(_("Ce lien est valable 7 jours.")),
                Small(_("Si tu n'es pas à l'origine de cette demande, ignore ce message : rien ne changera.")),
            ),
            footer=(_("Tu reçois cet email parce que ton adresse a été inscrite à la bêta Omeo."),),
            lang=lang,
        )
    if kind == "received":
        return Email(
            subject=_("Ton inscription à la bêta Omeo est enregistrée"),
            preheader=_("Ton adresse est confirmée, on revient vers toi très vite."),
            eyebrow=_("Bêta"),
            heading=_("Ton inscription est enregistrée"),
            blocks=(
                Para(
                    _(
                        "Ton adresse est confirmée. L'équipe valide les testeurs au fil de l'eau : tu recevras un "
                        "email avec le lien de la dernière version dès que ton inscription sera acceptée."
                    )
                ),
            ),
            lang=lang,
            **_unsubscribe(tester),  # type: ignore[arg-type]
        )
    if kind == "rejected":
        return Email(
            subject=_("Ton inscription à la bêta Omeo"),
            preheader=_("Merci pour ton intérêt."),
            eyebrow=_("Bêta"),
            eyebrow_tone="neutral",
            heading=_("Merci pour ton intérêt"),
            blocks=(
                Para(
                    _(
                        "Toutes les places de testeurs sont prises pour le moment. "
                        "L'application sera bientôt disponible pour tout le monde."
                    )
                ),
            ),
            footer=(_("Tu reçois cet email parce que tu t'es inscrit à la bêta Omeo."),),
            lang=lang,
        )
    if kind in ("approved", "release"):
        version = str(settings_store.get("beta.latest_version", "") or "")
        approved = kind == "approved"
        url = download_url(tester)
        blocks: tuple[Block, ...] = (
            Para(
                _("Ton inscription est acceptée, merci de nous aider à améliorer Omeo !")
                if approved
                else _("Une nouvelle version bêta est disponible.")
            ),
            *((Button(_("Installer la version %(version)s") % {"version": version or "-"}, url),) if url else ()),
            Box(_("Tes retours sont précieux : réponds à cet email ou écris-nous depuis l'application."), tone="sage"),
        )
        return Email(
            subject=_("Bienvenue dans la bêta Omeo")
            if approved
            else _("Nouvelle version bêta d'Omeo : %(version)s") % {"version": version},
            preheader=_("Installe la dernière version d'Omeo."),
            eyebrow=_("Bêta"),
            eyebrow_tone="orange",
            heading=_("Bienvenue dans la bêta") if approved else _("Nouvelle version disponible"),
            blocks=blocks,
            lang=lang,
            **_unsubscribe(tester),  # type: ignore[arg-type]
        )
    raise ValueError(f"Unknown beta email kind: {kind}")


def _render(tester: BetaTester, kind: str) -> tuple[str, str, str, dict[str, str]]:
    with translation.override(to_django_locale(tester.locale)):
        email = _build(tester, kind)
        text, html = render(email)
    return email.subject, text, html, email.extra_headers


def send(tester: BetaTester, kind: str) -> None:
    subject, body, html, headers = _render(tester, kind)
    current_app.send_task(
        SEND_ACCOUNT_EMAIL_TASK,
        kwargs={"to": tester.email, "subject": subject, "body": body, "html": html, "headers": headers},
    )
