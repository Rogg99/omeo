"""Email d'une promotion de temps fort : affiche, code, lien d'achat ; seulement aux usagers qui l'acceptent."""

from __future__ import annotations

from typing import Any, Final

from django.conf import settings
from django.core import signing
from django.db import IntegrityError, transaction
from django.utils import translation
from django.utils.translation import gettext as _

from apps.accounts import emails
from apps.accounts.models import User
from apps.accounts.services import record_consents
from apps.billing import subscriptions
from apps.core import storage
from apps.core.audit import RequestMeta
from apps.core.email_layout import Box, Button, Code, Email, Para, Poster
from apps.core.errors import ValidationFailed
from apps.core.i18n import resolve, to_django_locale
from apps.marketing import services
from apps.marketing.models import Moment, Touch

UNSUBSCRIBE_SALT: Final = "marketing.unsubscribe"


def unsubscribe_url(user: User, lang: str) -> str:
    token = signing.dumps(str(user.pk), salt=UNSUBSCRIBE_SALT)
    return f"{settings.WEB_BASE_URL.rstrip('/')}/{lang}/unsubscribe?token={token}"


def unsubscribe(token: str, *, meta: RequestMeta) -> None:
    """Retire le consentement marketing (lien de l'email, sans connexion). Idempotent, sans durée de validité."""
    try:
        user_id = signing.loads(token, salt=UNSUBSCRIBE_SALT)
    except signing.BadSignature:
        raise ValidationFailed(errors={"token": [{"code": "invalid", "message": "invalid token"}]}) from None
    user = User.objects.filter(pk=user_id).first()
    if user is not None and services.marketing_consent(user):
        record_consents(user=user, consents=[{"kind": "marketing", "granted": False}], meta=meta)


def build(moment: Moment, user: User) -> Email:
    """À appeler dans la langue de l'usager."""
    promo = moment.promo
    assert promo is not None  # noqa: S101 - appelé seulement pour un temps fort avec code
    locale = user.locale or "fr"
    lang = locale.split("-")[0]
    title = resolve(moment.title, locale)
    discount = subscriptions.promo_discount(promo, locale)["label"]
    site = settings.WEB_BASE_URL.rstrip("/")
    url = f"{site}/{lang}/pricing?promo={promo.code}"
    return Email(
        subject=f"{title} : {discount}",
        preheader=resolve(moment.message, locale)[:120],
        eyebrow=_("Offre limitée"),
        eyebrow_tone="orange",
        heading=title,
        poster=Poster(url=storage.public_url(moment.poster_key), alt=title) if moment.poster_key else None,
        blocks=(
            Para(resolve(moment.message, locale)),
            Code(_("Ton code :"), promo.code),
            Button(_("J'en profite"), url, tone="orange"),
            Box(
                _("Offre valable jusqu'au %(date)s, une fois par compte.") % {"date": moment.ends_on.strftime("%d/%m")},
                tone="orange",
            ),
        ),
        footer=(_("Tu reçois cet email parce que tu as accepté les offres d'Omeo."),),
        footer_link=(_("Ne plus recevoir les offres"), unsubscribe_url(user, lang)),
        extra_headers={
            "List-Unsubscribe": f"<{unsubscribe_url(user, lang)}>",
        },
        lang=lang,
    )


def send(*, moment: Moment, user: Any, dedupe_key: str) -> bool:
    """Un seul email par usager et par temps fort, soumis aux mêmes contrôles que les autres sollicitations."""
    if not user.email or user.email_verified_at is None or moment.promo is None:
        return False
    if services.blocked_reason(user, "moment_day", channel="email") is not None:
        return False
    if not subscriptions.promo_open_to(moment.promo, user):
        return False
    try:
        with transaction.atomic():
            Touch.objects.create(user=user, channel="email", kind=f"moment:{moment.code}", dedupe_key=dedupe_key)
    except IntegrityError:
        return False
    with translation.override(to_django_locale(user.locale)):
        email = build(moment, user)
        emails.send_rendered(to=user.email, email=email)
    return True
