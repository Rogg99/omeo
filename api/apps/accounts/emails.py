"""Emails transactionnels du compte, rendus dans la langue de l'utilisateur et envoyés par Celery."""

from __future__ import annotations

from celery import current_app
from django.conf import settings
from django.utils import translation
from django.utils.translation import gettext as _

from apps.accounts.models import User
from apps.core.email_layout import Box, Button, Email, Hero, Para, Rows, Small, Steps, render
from apps.core.i18n import to_django_locale

SEND_ACCOUNT_EMAIL_TASK = "apps.accounts.tasks.send_account_email"
# Mise en file pendant une requête HTTP : une seule nouvelle tentative, rapide, pour ne jamais la bloquer.
_PUBLISH_RETRY = {"max_retries": 1, "interval_start": 0, "interval_step": 0.5, "interval_max": 0.5}


def _link(path: str, token: str) -> str:
    return f"{settings.WEB_BASE_URL.rstrip('/')}/{path}?token={token}"


def _ignore() -> Small:
    return Small(_("Si tu n'es pas à l'origine de cette demande, ignore ce message : rien ne changera."))


def _build(user: User, kind: str, token: str) -> Email:
    lang = (user.locale or "fr").split("-")[0]
    if kind == "verify_email":
        return Email(
            subject=_("Confirme ton adresse email"),
            preheader=_("Un clic pour activer ton compte Omeo."),
            eyebrow=_("Bienvenue"),
            heading=_("Confirme ton adresse email"),
            blocks=(
                Para(_("Bienvenue sur Omeo ! Confirme ton adresse pour sécuriser ton compte et recevoir tes bilans.")),
                Button(_("Confirmer mon adresse"), _link("verify-email", token)),
                Small(_("Ce lien est valable 7 jours.")),
                _ignore(),
            ),
            lang=lang,
        )
    if kind == "password_reset":
        return Email(
            subject=_("Réinitialise ton mot de passe"),
            preheader=_("Choisis un nouveau mot de passe, le lien est valable 1 heure."),
            eyebrow=_("Sécurité"),
            eyebrow_tone="warn",
            heading=_("Choisis un nouveau mot de passe"),
            blocks=(
                Para(_("Tu as demandé à réinitialiser ton mot de passe Omeo.")),
                Button(_("Choisir un mot de passe"), _link("reset-password", token)),
                Box(_("Ce lien est valable 1 heure et ne sert qu'une fois."), tone="warn"),
                _ignore(),
            ),
            lang=lang,
        )
    if kind == "email_change":
        return Email(
            subject=_("Confirme ta nouvelle adresse email"),
            preheader=_("Confirme ta nouvelle adresse pour l'utiliser avec Omeo."),
            eyebrow=_("Compte"),
            heading=_("Confirme ta nouvelle adresse"),
            blocks=(
                Para(_("Tu as demandé à utiliser cette adresse pour ton compte Omeo.")),
                Button(_("Confirmer cette adresse"), _link("verify-email", token)),
                Small(_("Ce lien est valable 24 heures.")),
                _ignore(),
            ),
            lang=lang,
        )
    if kind == "account_deletion":
        return Email(
            subject=_("Confirme la suppression de ton compte"),
            preheader=_("Une dernière confirmation avant de supprimer ton compte."),
            eyebrow=_("Suppression"),
            eyebrow_tone="danger",
            heading=_("Confirme la suppression de ton compte"),
            blocks=(
                Para(_("Tu as demandé à supprimer ton compte Omeo.")),
                Button(_("Supprimer mon compte"), _link("delete-account/confirm", token), tone="danger"),
                Box(
                    _("Tes données seront supprimées définitivement 30 jours après la confirmation."),
                    tone="danger",
                ),
                _ignore(),
            ),
            lang=lang,
        )
    if kind == "staff_invite":
        return Email(
            subject=_("Ton accès à l'administration Omeo"),
            preheader=_("Choisis ton mot de passe pour rejoindre l'équipe."),
            eyebrow=_("Équipe"),
            eyebrow_tone="ink",
            heading=_("Bienvenue dans l'équipe Omeo"),
            blocks=(
                Para(_("Un compte d'administration a été créé pour toi. Choisis ton mot de passe pour l'activer.")),
                Button(_("Choisir mon mot de passe"), _link("reset-password", token)),
                Small(_("Ce lien est valable 1 heure. Tu configureras ensuite la double authentification.")),
            ),
            footer=(_("Tu reçois cet email parce qu'un administrateur t'a invité."),),
            lang=lang,
        )
    raise ValueError(f"Unknown email kind: {kind}")


def _render(user: User, kind: str, token: str) -> tuple[str, str, str]:
    """(sujet, texte, HTML) dans la langue de l'utilisateur."""
    with translation.override(to_django_locale(user.locale)):
        email = _build(user, kind, token)
        text, html = render(email)
    return email.subject, text, html


def send_rendered(*, to: str, email: Email) -> None:
    """Met en file un email déjà construit (la langue doit être active pendant la construction)."""
    text, html = render(email)
    current_app.send_task(
        SEND_ACCOUNT_EMAIL_TASK,
        kwargs={"to": to, "subject": email.subject, "body": text, "html": html, "headers": email.extra_headers},
        retry_policy=_PUBLISH_RETRY,
    )


def send(*, user: User, kind: str, token: str, to: str | None = None) -> None:
    subject, body, html = _render(user, kind, token)
    current_app.send_task(
        SEND_ACCOUNT_EMAIL_TASK,
        kwargs={"to": to or user.email, "subject": subject, "body": body, "html": html},
        retry_policy=_PUBLISH_RETRY,
    )


def _app_link(path: str = "") -> str:
    return f"{settings.WEB_BASE_URL.rstrip('/')}/{path}"


def send_welcome(user: User) -> None:
    """Après la première vérification de l'adresse."""
    with translation.override(to_django_locale(user.locale)):
        email = Email(
            subject=_("Bienvenue sur Omeo"),
            preheader=_("Trois gestes pour bien démarrer."),
            eyebrow=_("Bienvenue"),
            heading=_("Ton compte est prêt"),
            blocks=(
                Para(_("Ton adresse est confirmée. Voici comment tirer le meilleur d'Omeo dès aujourd'hui :")),
                Steps(
                    (
                        _("Photographie ton prochain repas : Omeo estime les calories et les nutriments."),
                        _("Note ton eau et ton poids pour suivre ta progression."),
                        _("Consulte ton bilan chaque soir pour ajuster le lendemain."),
                    )
                ),
                Button(_("Ouvrir Omeo"), _app_link("app")),
            ),
            lang=(user.locale or "fr").split("-")[0],
        )
        send_rendered(to=user.email, email=email)


def send_subscription_confirmed(user: User, *, plan_name: str, ends_at: str, amount: str) -> None:
    """Après l'activation d'un forfait payé."""
    with translation.override(to_django_locale(user.locale)):
        email = Email(
            subject=_("Ton forfait Omeo Plus est actif"),
            preheader=_("Merci ! Toutes les fonctions Plus sont débloquées."),
            eyebrow=_("Abonnement"),
            heading=_("Merci, ton forfait est actif"),
            hero=Hero(big="Plus", sub=plan_name),
            blocks=(
                Para(_("Ton paiement est confirmé : toutes les fonctions Plus sont débloquées sur tes appareils.")),
                Rows(((_("Forfait"), plan_name), (_("Montant"), amount), (_("Accès jusqu'au"), ends_at))),
                Button(_("Ouvrir Omeo"), _app_link("app")),
                Small(_("Un souci avec ton paiement ? Réponds simplement à cet email.")),
            ),
            lang=(user.locale or "fr").split("-")[0],
        )
        send_rendered(to=user.email, email=email)
