"""
M7 : partenaires. Fiche, score d'adéquation, premier message et relances rédigés par le Gestionnaire (IA), envoi
dans un plafond quotidien, code promo et lien suivi dédiés, tableau de bord agrégé.

Règles : coordonnées professionnelles publiques seulement ; jamais d'écriture au nom d'une personne réelle (le
message est signé « L'équipe Omeo ») ; un lien de désinscription dans chaque message ; un accord, une commission ou
un contrat sont des décisions de l'opérateur (🔴).
"""

from __future__ import annotations

import json
import logging
import secrets
from typing import Any, Final

from celery import current_app
from django.conf import settings
from django.core import signing
from django.db import transaction
from django.db.models import Count, Sum
from django.db.models.functions import TruncMonth
from django.utils import timezone

from apps.accounts.emails import SEND_ACCOUNT_EMAIL_TASK
from apps.billing.models import PromoCode, PromoKind
from apps.blog.bot.writer import default_client, model_name
from apps.core import settings_store
from apps.core.errors import NotFound, ValidationFailed
from apps.core.i18n import resolve
from apps.marketing import rules, services
from apps.marketing.models import (
    Attribution,
    Moment,
    Outreach,
    OutreachStatus,
    Partner,
    PartnerStage,
)

logger = logging.getLogger(__name__)
UNSUBSCRIBE_SALT: Final = "marketing.partner.unsubscribe"
DEFAULT_DAILY_CAP: Final = 20
CONTACTABLE: Final = (PartnerStage.SPOTTED, PartnerStage.CONTACTED)

SYSTEM: Final = (
    "Tu écris pour Omeo, application de suivi nutrition et activité qui reconnaît les plats africains en photo. "
    "Rédige un email de prise de contact professionnel, court (120 mots au plus), chaleureux et concret, pour proposer "
    "un partenariat : code promo dédié pour son public, affiche avec QR code, tableau de bord des inscrits apportés. "
    "Aucune promesse médicale ni chiffre inventé. Ne te fais passer pour personne : signe « L'équipe Omeo ». "
    'Réponds par un objet JSON : {"subject": "…", "body": "…"}.'
)


def country_open(country: str) -> bool:
    rates = settings_store.get("marketing.scan_success_rates", None) or {}
    threshold = float(settings_store.get("marketing.country_open_threshold", 0.85))
    return rules.country_open(scan_success_rate=rates.get(country.upper()), threshold=threshold)


def rescore(partner: Partner) -> int:
    partner.score = rules.partner_score(
        kind=partner.kind,
        audience_size=partner.audience_size,
        country_open=country_open(partner.country),
        has_email=bool(partner.contact_email),
        has_website=bool(partner.website),
    )
    return partner.score


@transaction.atomic
def create(*, data: dict[str, Any]) -> Partner:
    partner = Partner(
        **{
            key: data[key]
            for key in data
            if key in {"name", "kind", "country", "city", "website", "contact_email", "audience_size", "notes"}
        }
    )
    partner.country = partner.country.upper()
    rescore(partner)
    partner.save()
    return partner


@transaction.atomic
def update(*, partner_id: Any, data: dict[str, Any]) -> Partner:
    partner = Partner.objects.select_for_update().filter(pk=partner_id).first()
    if partner is None:
        raise NotFound()
    for key in ("name", "kind", "country", "city", "website", "contact_email", "audience_size", "notes"):
        if key in data:
            setattr(partner, key, data[key])
    if "stage" in data:
        if data["stage"] == PartnerStage.AGREED:
            # Un accord se décide chez l'opérateur : on ouvre la décision, l'étape change à son approbation.
            services.decide(
                action="partner_agreement",
                target_type="partner",
                target_id=partner.pk,
                detail={"reward": data.get("reward", "")},
            )
        else:
            partner.stage = data["stage"]
    rescore(partner)
    partner.save()
    return partner


@transaction.atomic
def conclude(*, partner_id: Any, reward: str) -> Partner:
    """Accord approuvé par l'opérateur : code promo et lien suivi dédiés."""
    partner = Partner.objects.select_for_update().filter(pk=partner_id).first()
    if partner is None:
        raise NotFound()
    partner.stage, partner.reward = PartnerStage.AGREED, reward[:120]
    if partner.promo is None:
        partner.promo = PromoCode.objects.create(
            code=f"P{secrets.token_hex(3).upper()}",
            kind=PromoKind.FREE_DAYS,
            value=int(settings_store.get("marketing.partner_free_days", 14)),
        )
    partner.save()
    if not partner.links.exists():
        services.create_link(
            target_url=str(settings_store.get("marketing.store_url", "") or f"{settings.WEB_PUBLIC_URL}/download"),
            source="partner",
            medium=partner.kind,
            campaign=partner.name[:80],
            partner=partner,
        )
    return partner


def unsubscribe_token(partner: Partner) -> str:
    return signing.dumps(str(partner.pk), salt=UNSUBSCRIBE_SALT)


@transaction.atomic
def unsubscribe(token: str) -> None:
    try:
        partner_id = signing.loads(token, salt=UNSUBSCRIBE_SALT)
    except signing.BadSignature as exc:
        raise ValidationFailed(errors={"token": [{"code": "invalid", "message": "invalid token"}]}) from exc
    Partner.objects.filter(pk=partner_id).update(stage=PartnerStage.UNSUBSCRIBED, next_followup_at=None)


# ───────────────────────── Rédaction ─────────────────────────


def _fallback(partner: Partner, step: int) -> dict[str, str]:
    if step == 0:
        return {
            "subject": f"Omeo x {partner.name} : un partenariat santé pour votre public",
            "body": (
                "Bonjour,\n\nOmeo aide à mieux manger à partir de ce qu'on mange vraiment : on photographie son "
                "assiette, l'app reconnaît les plats locaux et calcule les apports. Nous proposons à "
                f"{partner.name} un code dédié pour votre public, une affiche avec QR code et un tableau de bord "
                "des inscrits apportés.\n\nSeriez-vous disponible pour un échange de 15 minutes ?\n\nL'équipe Omeo"
            ),
        }
    return {
        "subject": f"Re : Omeo x {partner.name}",
        "body": "Bonjour,\n\nJe me permets de revenir vers vous au sujet de notre proposition. Un court échange "
        "vous conviendrait-il cette semaine ?\n\nL'équipe Omeo",
    }


def draft(partner: Partner, *, step: int, client: Any = None) -> Outreach:
    """Message rédigé par le Gestionnaire (IA), contrôlé par les garde-fous ; repli sur un modèle fixe."""
    text = _fallback(partner, step)
    if step == 0:
        try:
            ai = client or default_client()
            completion = ai.complete(
                model=model_name(),
                messages=[
                    {"role": "system", "content": SYSTEM},
                    {
                        "role": "user",
                        "content": json.dumps(
                            {
                                "name": partner.name,
                                "kind": partner.kind,
                                "city": partner.city,
                                "country": partner.country,
                                "notes": partner.notes[:500],
                            },
                            ensure_ascii=False,
                        ),
                    },
                ],
            )
            candidate = json.loads(completion.content.strip().removeprefix("```json").removesuffix("```"))
            if (
                rules.check_texts({"headline": str(candidate["subject"])[:60], "body": ""}).ok
                and len(str(candidate["body"])) <= 1500
            ):
                text = {"subject": str(candidate["subject"])[:160], "body": str(candidate["body"])}
        except Exception:  # noqa: BLE001 - toute panne de l'IA retombe sur le modèle fixe
            logger.warning("partner draft fell back to template", extra={"partner": str(partner.pk)})
    if rules.check_texts({"headline": text["subject"][:60], "body": text["body"][:240]}).problems:
        text = _fallback(partner, step)
    return Outreach.objects.create(partner=partner, step=step, subject=text["subject"], body=text["body"])


def _send_email(partner: Partner, outreach: Outreach) -> None:
    link = f"{settings.WEB_BASE_URL.rstrip('/')}/partners/unsubscribe?token={unsubscribe_token(partner)}"
    body = f"{outreach.body}\n\n—\nPour ne plus recevoir nos messages : {link}"
    current_app.send_task(
        SEND_ACCOUNT_EMAIL_TASK,
        kwargs={
            "to": partner.contact_email,
            "subject": outreach.subject,
            "body": body,
            "headers": {"List-Unsubscribe": f"<{link}>"},
        },
    )


def _send_on_commit(partner: Partner, outreach: Outreach) -> None:
    transaction.on_commit(lambda: _send_email(partner, outreach))


def send_outreach(*, client: Any = None) -> int:
    """Premier contact des meilleurs prospects et relances échues, dans le plafond quotidien (🟠)."""
    cap = int(settings_store.get("marketing.partner_daily_cap", DEFAULT_DAILY_CAP))
    today = timezone.localdate()
    already = Outreach.objects.filter(status=OutreachStatus.SENT, sent_at__date=today).count()
    budget = max(cap - already, 0)
    now = timezone.now()
    followups = list(
        Partner.objects.filter(stage=PartnerStage.CONTACTED, next_followup_at__lte=now).exclude(contact_email="")
    )
    fresh = list(
        Partner.objects.filter(stage=PartnerStage.SPOTTED, score__gte=50).exclude(contact_email="").order_by("-score")
    )
    sent = 0
    for partner in [*followups, *fresh]:
        if sent >= budget:
            break
        if services.country_frozen(partner.country):
            continue
        step = partner.followups + 1 if partner.stage == PartnerStage.CONTACTED else 0
        with transaction.atomic():
            outreach = draft(partner, step=step, client=client)
            outreach.status, outreach.sent_at = OutreachStatus.SENT, now
            outreach.save(update_fields=["status", "sent_at", "updated_at"])
            partner.last_contact_at = now
            if step > 0:
                partner.followups += 1
            partner.stage = PartnerStage.CONTACTED
            partner.next_followup_at = rules.next_followup(followups_done=partner.followups, last_contact_at=now)
            partner.save()
            services.decide(
                action="partner_outreach", target_type="partner", target_id=partner.pk, detail={"step": step}
            )
            _send_on_commit(partner, outreach)
        sent += 1
    return sent


def send_moment_kit(moment: Moment) -> int:
    """J-14 d'un temps fort : les partenaires actifs du pays reçoivent le kit (affiche, code, textes)."""
    partners = Partner.objects.filter(stage=PartnerStage.AGREED).exclude(contact_email="")
    if moment.countries:
        partners = partners.filter(country__in=moment.countries)
    sent = 0
    title = resolve(moment.title, "fr")
    for partner in partners:
        outreach = Outreach.objects.create(
            partner=partner,
            step=99,
            subject=f"Kit Omeo : {title}",
            body=(
                f"Bonjour,\n\n{title} approche. Votre kit est prêt : affiche avec votre QR code, textes à partager"
                f"{' et votre code ' + partner.promo.code if partner.promo else ''}.\n\nL'équipe Omeo"
            ),
            status=OutreachStatus.SENT,
            sent_at=timezone.now(),
        )
        _send_on_commit(partner, outreach)
        sent += 1
    return sent


def dashboard(partner: Partner) -> dict[str, Any]:
    """Tableau de bord du partenaire : chiffres agrégés seulement, jamais une personne."""
    links = partner.links.aggregate(clicks=Sum("clicks"), signups=Sum("signups"))
    attributed = Attribution.objects.filter(partner=partner)
    return {
        "clicks": links["clicks"] or 0,
        "signups": max(links["signups"] or 0, attributed.count()),
        "promo_code": partner.promo.code if partner.promo else None,
        "promo_redemptions": partner.promo.redeemed_count if partner.promo else 0,
        "by_month": list(
            attributed.annotate(month=TruncMonth("created_at"))
            .values("month")
            .annotate(n=Count("pk"))
            .order_by("month")
            .values_list("n", flat=True)
        ),
    }


def partner_out(partner: Partner) -> dict[str, Any]:
    return {
        "id": str(partner.pk),
        "name": partner.name,
        "kind": partner.kind,
        "country": partner.country,
        "city": partner.city,
        "website": partner.website,
        "contact_email": partner.contact_email,
        "audience_size": partner.audience_size,
        "notes": partner.notes,
        "score": partner.score,
        "stage": partner.stage,
        "reward": partner.reward,
        "promo_code": partner.promo.code if partner.promo else None,
        "last_contact_at": partner.last_contact_at.isoformat() if partner.last_contact_at else None,
        "next_followup_at": partner.next_followup_at.isoformat() if partner.next_followup_at else None,
        "followups": partner.followups,
    }
