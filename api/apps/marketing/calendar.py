"""
M5 : calendrier des temps forts par pays (§ 8), déroulé de J-30 à J+7, suspension en cas de crise, annonces de version.

Le calendrier est une donnée de l'admin. `seed_year` pose les dates fixes et les dates lunaires indicatives d'une
année ; l'admin les corrige quand le pays annonce la date réelle.
"""

from __future__ import annotations

import logging
from datetime import date, timedelta
from typing import Any, Final

from django.db import transaction
from django.utils import timezone

from apps.accounts.models import User
from apps.billing import subscriptions
from apps.billing.services import entitlement_for
from apps.core import storage
from apps.core.errors import NotFound, ValidationFailed
from apps.core.i18n import resolve
from apps.marketing import partners, promo_email, rules, services, studio
from apps.marketing.models import Announcement, CountryFreeze, Moment, MomentAudience, MomentKind, MomentStatus

logger = logging.getLogger(__name__)

PILOT_COUNTRIES: Final = ("CM", "SN", "CI", "TG")

# code : (genre, pays, mois, jour, durée en jours, poids, religieux, titre fr, titre en)
FIXED: Final[tuple[tuple[str, str, tuple[str, ...], int, int, int, int, bool, str, str], ...]] = (
    (
        "new_year",
        MomentKind.COMMERCIAL,
        (),
        1,
        1,
        3,
        60,
        False,
        "Nouvelle année, nouvelle série",
        "New year, new streak",
    ),
    (
        "world_cancer_day",
        MomentKind.HEALTH_DAY,
        (),
        2,
        4,
        1,
        40,
        False,
        "Journée mondiale contre le cancer",
        "World Cancer Day",
    ),
    ("cm_youth_day", MomentKind.NATIONAL, ("CM",), 2, 11, 1, 50, False, "Fête de la jeunesse", "Youth Day"),
    (
        "valentine",
        MomentKind.COMMERCIAL,
        (),
        2,
        14,
        1,
        30,
        False,
        "Saint-Valentin : l'offre duo",
        "Valentine's Day duo offer",
    ),
    (
        "world_obesity_day",
        MomentKind.HEALTH_DAY,
        (),
        3,
        4,
        1,
        45,
        False,
        "Journée mondiale de l'obésité",
        "World Obesity Day",
    ),
    (
        "womens_day",
        MomentKind.HEALTH_DAY,
        (),
        3,
        8,
        1,
        45,
        False,
        "Journée internationale des femmes",
        "International Women's Day",
    ),
    (
        "world_water_day",
        MomentKind.HEALTH_DAY,
        (),
        3,
        22,
        7,
        50,
        False,
        "Défi hydratation de 7 jours",
        "7-day hydration challenge",
    ),
    ("sn_independence", MomentKind.NATIONAL, ("SN",), 4, 4, 1, 70, False, "Fête de l'indépendance", "Independence Day"),
    (
        "sport_day",
        MomentKind.SPORT,
        (),
        4,
        6,
        1,
        45,
        False,
        "Journée internationale du sport",
        "International Day of Sport",
    ),
    (
        "world_health_day",
        MomentKind.HEALTH_DAY,
        (),
        4,
        7,
        1,
        50,
        False,
        "Journée mondiale de la santé",
        "World Health Day",
    ),
    (
        "tg_independence",
        MomentKind.NATIONAL,
        ("TG",),
        4,
        27,
        1,
        70,
        False,
        "Fête de l'indépendance",
        "Independence Day",
    ),
    (
        "hypertension_day",
        MomentKind.HEALTH_DAY,
        (),
        5,
        17,
        1,
        55,
        False,
        "Le sel caché dans nos plats",
        "The hidden salt in our dishes",
    ),
    ("cm_national_day", MomentKind.NATIONAL, ("CM",), 5, 20, 1, 70, False, "Fête nationale", "National Day"),
    (
        "environment_day",
        MomentKind.HEALTH_DAY,
        (),
        6,
        5,
        1,
        30,
        False,
        "Manger local et de saison",
        "Eat local and seasonal",
    ),
    ("ci_independence", MomentKind.NATIONAL, ("CI",), 8, 7, 1, 70, False, "Fête de l'indépendance", "Independence Day"),
    ("back_to_school", MomentKind.SEASON, (), 9, 7, 7, 40, False, "La rentrée", "Back to school"),
    ("world_heart_day", MomentKind.HEALTH_DAY, (), 9, 29, 1, 55, False, "Journée mondiale du cœur", "World Heart Day"),
    ("pink_october", MomentKind.HEALTH_DAY, (), 10, 1, 31, 40, False, "Octobre rose", "Pink October"),
    (
        "world_food_day",
        MomentKind.HEALTH_DAY,
        (),
        10,
        16,
        1,
        55,
        False,
        "Nos plats et leurs vraies valeurs",
        "Our dishes, their true values",
    ),
    (
        "movember",
        MomentKind.HEALTH_DAY,
        (),
        11,
        1,
        30,
        30,
        False,
        "Movember : la santé des hommes",
        "Movember: men's health",
    ),
    (
        "world_diabetes_day",
        MomentKind.HEALTH_DAY,
        (),
        11,
        14,
        1,
        80,
        False,
        "Journée mondiale du diabète",
        "World Diabetes Day",
    ),
    ("christmas", MomentKind.RELIGIOUS, (), 12, 25, 1, 70, True, "Joyeux Noël", "Merry Christmas"),
)

# Dates lunaires indicatives (début, durée) : à confirmer chaque année dans l'admin selon l'observation.
LUNAR: Final[dict[int, tuple[tuple[str, date, int, int, str, str], ...]]] = {
    2027: (
        ("ramadan", date(2027, 2, 8), 30, 90, "Ramadan", "Ramadan"),
        ("eid_al_fitr", date(2027, 3, 10), 1, 85, "Bonne fête de Korité", "Happy Eid al-Fitr"),
        ("easter", date(2027, 3, 28), 1, 60, "Joyeuses Pâques", "Happy Easter"),
        ("tabaski", date(2027, 5, 16), 2, 85, "Bonne fête de Tabaski", "Happy Eid al-Adha"),
        ("mawlid", date(2027, 8, 14), 1, 50, "Bonne fête du Maouloud", "Happy Mawlid"),
    ),
}
# Black Friday : dernier vendredi de novembre, calculé.


def _black_friday(year: int) -> date:
    day = date(year, 11, 30)
    while day.weekday() != 4:
        day -= timedelta(days=1)
    return day


def _greeting(title_fr: str, title_en: str) -> tuple[dict[str, str], dict[str, str]]:
    return (
        {"fr": title_fr, "en": title_en},
        {
            "fr": f"{title_fr} ! Un défi spécial et des recettes de saison t'attendent dans Omeo.",
            "en": f"{title_en}! A special challenge and seasonal recipes await you in Omeo.",
        },
    )


@transaction.atomic
def seed_year(year: int) -> int:
    """Pose les temps forts d'une année sans rien écraser (l'admin fait foi). Renvoie le nombre de créations."""
    created = 0
    rows: list[dict[str, Any]] = []
    for code, kind, countries, month, day, length, weight, religious, fr, en in FIXED:
        start = date(year, month, day)
        rows.append(
            {
                "code": code,
                "kind": kind,
                "countries": list(countries),
                "starts_on": start,
                "ends_on": start + timedelta(days=length - 1),
                "weight": weight,
                "religious": religious,
                "is_lunar": False,
                "texts": _greeting(fr, en),
            }
        )
    for code, start, length, weight, fr, en in LUNAR.get(year, ()):
        rows.append(
            {
                "code": code,
                "kind": MomentKind.RELIGIOUS,
                "countries": [],
                "starts_on": start,
                "ends_on": start + timedelta(days=length - 1),
                "weight": weight,
                "religious": True,
                "is_lunar": True,
                "texts": _greeting(fr, en),
            }
        )
    friday = _black_friday(year)
    rows.append(
        {
            "code": "black_friday",
            "kind": MomentKind.COMMERCIAL,
            "countries": [],
            "starts_on": friday,
            "ends_on": friday + timedelta(days=3),
            "weight": 75,
            "religious": False,
            "is_lunar": False,
            "texts": ({"fr": "Black Friday", "en": "Black Friday"}, _greeting("Black Friday", "Black Friday")[1]),
        }
    )
    for row in rows:
        title, message = row.pop("texts")
        _moment, was_created = Moment.objects.get_or_create(
            code=row["code"], starts_on=row["starts_on"], defaults={**row, "title": title, "message": message}
        )
        created += int(was_created)
    return created


# ───────────────────────── Suspension en cas de crise ─────────────────────────


@transaction.atomic
def freeze_country(*, country: str, reason: str, actor: Any) -> CountryFreeze:
    """Suspend toute campagne du pays, tout de suite. La reprise est une décision de l'opérateur (🔴)."""
    country = country.upper()
    existing = CountryFreeze.objects.filter(country=country, lifted_at__isnull=True).first()
    if existing is not None:
        return existing
    freeze = CountryFreeze.objects.create(country=country, reason=reason[:200], created_by=actor)
    # Un temps fort propre au pays s'arrête ; un temps fort commun continue ailleurs (`send` filtre le pays gelé).
    Moment.objects.filter(
        status__in=[MomentStatus.PLANNED, MomentStatus.PREPARING, MomentStatus.RUNNING], countries=[country]
    ).update(status=MomentStatus.SUSPENDED, updated_at=timezone.now())
    services.decide(action="crisis", target_type="country", target_id=country, detail={"reason": reason[:200]})
    return freeze


@transaction.atomic
def lift_freeze(*, country: str, actor: Any) -> None:
    updated = CountryFreeze.objects.filter(country=country.upper(), lifted_at__isnull=True).update(
        lifted_at=timezone.now()
    )
    if not updated:
        raise NotFound()


# ───────────────────────── Déroulé des temps forts ─────────────────────────


def _audience(moment: Moment) -> Any:
    users = User.objects.filter(is_active=True, is_staff=False).select_related("profile")
    if moment.countries:
        users = users.filter(profile__country__in=moment.countries)
    return users


def _religious_opt_out(user: Any) -> bool:
    preference = getattr(user, "notification_preference", None)
    return bool(preference and preference.categories.get("religious_greetings") is False)


def _active_refs_for(user: Any, today: date) -> list[rules.MomentRef]:
    country = services._country(user)
    active = Moment.objects.filter(
        status=MomentStatus.RUNNING, starts_on__lte=today + timedelta(days=7), ends_on__gte=today - timedelta(days=3)
    )
    return [
        rules.MomentRef(code=m.code, weight=m.weight, religious=m.religious)
        for m in active
        if not m.countries or country in m.countries
    ]


# Une étape retenue par les heures calmes d'une partie du public reste à faire : la tâche horaire la reprend
# quand ces usagers entrent dans leur fenêtre locale. Au-delà de ce délai, l'étape est close quoi qu'il arrive.
STEP_GRACE_DAYS: Final = 1


def _in_audience(moment: Moment, user: Any) -> bool:
    return moment.audience != MomentAudience.FREE or entitlement_for(user).tier != "plus"


def run_step(moment: Moment, step: str, *, today: date) -> tuple[int, int]:
    """Exécute une étape du déroulé. Renvoie (messages envoyés, usagers en attente de leur fenêtre locale)."""
    title = resolve(moment.title, "fr")
    if step == "prepare":
        studio.prepare_moment(moment)
        return 0, 0
    if step == "partners":
        return partners.send_moment_kit(moment), 0
    if step == "measure":
        services.decide(action="campaign_underperforming", target_type="moment", target_id=moment.pk, detail={})
        return 0, 0
    code = {"announce": "moment_announce", "eve": "moment_eve", "recap": "moment_recap", "day": "moment_day"}[step]
    sent = waiting = 0
    for user in _audience(moment).iterator():
        if services.country_frozen(services._country(user)) or not _in_audience(moment, user):
            continue
        kept = {
            m.code
            for m in rules.moments_for_user(_active_refs_for(user, today), religious_opt_out=_religious_opt_out(user))
        }
        if moment.code not in kept:
            continue
        key = f"moment:{moment.code}:{moment.starts_on.isoformat()}:{step}"
        if services.blocked_reason(user, code) == "quiet_hours":
            if not services.already_sent(user, key):
                waiting += 1
            continue
        if step == "day":
            sent += services.send(
                user=user,
                code=code,
                dedupe_key=key,
                title=moment.title,
                body=moment.message,
                deeplink=moment.deeplink,
                kind=f"moment:{moment.code}",
            )
            if moment.promo_id is not None:
                sent += promo_email.send(moment=moment, user=user, dedupe_key=f"{key}:email")
        else:
            sent += services.send(
                user=user, code=code, dedupe_key=key, params={"title": title}, kind=f"moment:{moment.code}"
            )
    return sent, waiting


def _step_late(moment: Moment, step: str, today: date) -> bool:
    anchor = moment.ends_on if step in {"recap", "measure"} else moment.starts_on
    offset = dict(rules.MOMENT_STEPS)[step]
    return today > anchor + timedelta(days=offset + STEP_GRACE_DAYS)


def advance(today: date | None = None) -> dict[str, int]:
    """Tâche horaire : met à jour l'état de chaque temps fort et exécute les étapes échues.

    Une étape n'est close qu'une fois tout son public servi : chacun reçoit le message dans sa fenêtre locale
    (hors heures calmes), l'envoi reste idempotent par usager.
    """
    today = today or timezone.localdate()
    counts: dict[str, int] = {}
    window = Moment.objects.exclude(status__in=[MomentStatus.DONE, MomentStatus.SUSPENDED]).filter(
        starts_on__lte=today + timedelta(days=30)
    )
    for moment in window:
        status = rules.moment_status(today=today, starts_on=moment.starts_on, ends_on=moment.ends_on)
        due = rules.moment_steps_due(
            today=today, starts_on=moment.starts_on, ends_on=moment.ends_on, done=moment.steps_done
        )
        if status != moment.status:
            moment.status = status
            moment.save(update_fields=["status", "updated_at"])
        for step in due:
            try:
                sent, waiting = run_step(moment, step, today=today)
            except Exception:
                logger.exception("moment step failed", extra={"moment": moment.code, "step": step})
                break
            counts[f"{moment.code}:{step}"] = sent
            if waiting and not _step_late(moment, step, today):
                continue
            moment.steps_done = [*moment.steps_done, step]
            moment.save(update_fields=["steps_done", "updated_at"])
    return counts


# ───────────────────────── Promotion en cours pour un usager ─────────────────────────


def current_promo(user: Any, *, today: date | None = None) -> dict[str, Any] | None:
    """La promotion d'un temps fort en cours qui vise cet usager, ou None. Ce que l'app affiche en bannière."""
    today = today or timezone.localdate()
    country = services._country(user)
    if services.country_frozen(country):
        return None
    moments = (
        Moment.objects.filter(
            status=MomentStatus.RUNNING, promo__isnull=False, starts_on__lte=today, ends_on__gte=today
        )
        .select_related("promo")
        .order_by("-weight", "starts_on")
    )
    for moment in moments:
        promo = moment.promo
        if promo is None or (moment.countries and country not in moment.countries):
            continue
        if not _in_audience(moment, user) or (moment.religious and _religious_opt_out(user)):
            continue
        if not subscriptions.promo_open_to(promo, user):
            continue
        locale = getattr(user, "locale", "fr") or "fr"
        return {
            "moment_id": str(moment.pk),
            "code": promo.code,
            "title": resolve(moment.title, locale),
            "message": resolve(moment.message, locale),
            "discount": subscriptions.promo_discount(promo, locale),
            "plan_codes": sorted(p.code for p in promo.plans.all()),
            "ends_on": moment.ends_on.isoformat(),
            "poster_url": storage.public_url(moment.poster_key) if moment.poster_key else None,
            "deeplink": moment.deeplink or "omeo://plus",
        }
    return None


# ───────────────────────── Annonces de version ─────────────────────────


@transaction.atomic
def create_announcement(*, version: str, notes: dict[str, str], countries: list[str]) -> Announcement:
    if Announcement.objects.filter(version=version).exists():
        raise ValidationFailed(errors={"version": [{"code": "unique", "message": "already announced"}]})
    report = rules.check_texts({"headline": "Nouveau dans Omeo", "body": notes.get("fr", "")[:240]})
    announcement = Announcement.objects.create(version=version, notes=notes, countries=countries)
    if not report.ok:
        services.decide(
            action="custom_asset",
            target_type="announcement",
            target_id=announcement.pk,
            detail=report.as_dict(),
            rejections=2,
        )
    return announcement


def send_announcement(announcement_id: Any) -> int:
    """« Nouveau dans Omeo » aux usagers des pays concernés. Seulement ce qui est livré et activé pour eux."""
    announcement = Announcement.objects.filter(pk=announcement_id).first()
    if announcement is None:
        raise NotFound()
    if announcement.status == "sent":
        return 0
    users = User.objects.filter(is_active=True, is_staff=False).select_related("profile")
    if announcement.countries:
        users = users.filter(profile__country__in=announcement.countries)
    sent = 0
    for user in users.iterator():
        sent += services.send(
            user=user,
            code="release",
            dedupe_key=f"release:{announcement.version}",
            params={"notes": resolve(announcement.notes, user.locale)[:400]},
            deeplink="omeo://whats-new",
        )
    Announcement.objects.filter(pk=announcement.pk).update(status="sent", sent_at=timezone.now())
    return sent
