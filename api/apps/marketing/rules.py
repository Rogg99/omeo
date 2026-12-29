"""
Règles pures du moteur marketing (aucun ORM) : plafonds, cycle de vie, score de risque, rétention, temps forts,
partenaires, publicité et garde-fous. Chaque seuil a une valeur par défaut, réglable dans l'admin (`marketing.*`).
"""

from __future__ import annotations

import re
import unicodedata
from collections.abc import Mapping, Sequence
from dataclasses import dataclass, field
from datetime import date, datetime, time, timedelta
from typing import Final

# ───────────────────────── Plafonds de sollicitation (§ 5.3) ─────────────────────────

DEFAULT_CAPS: Final[dict[str, tuple[int, int]]] = {
    # canal : (nombre, fenêtre en jours)
    "push": (3, 7),
    "email": (1, 7),
    "whatsapp": (2, 30),
}
MARKETING_QUIET_START: Final = time(21, 0)
MARKETING_QUIET_END: Final = time(8, 0)


def cap_for(channel: str, overrides: Mapping[str, Sequence[int]] | None = None) -> tuple[int, int]:
    if overrides and channel in overrides:
        count, days = overrides[channel]
        return int(count), int(days)
    return DEFAULT_CAPS[channel]


def may_touch(*, sent_in_window: int, limit: int) -> bool:
    return sent_in_window < limit


def in_marketing_quiet_hours(now: time) -> bool:
    """Pas de sollicitation marketing entre 21 h et 8 h, heure locale (en plus des heures calmes de l'usager)."""
    return now >= MARKETING_QUIET_START or now < MARKETING_QUIET_END


# ───────────────────────── Cycle de vie (§ 4) ─────────────────────────


@dataclass(frozen=True, slots=True)
class LifecycleFacts:
    hours_since_signup: float
    meals_total: int
    days_since_last_meal: int | None  # None : aucun repas
    tier: str  # trial, free, plus
    trial_hours_left: float | None
    days_active: int  # jours distincts avec un repas
    referrals: int
    is_subscriber: bool
    subscription_days: int  # ancienneté de l'abonnement en cours
    account_days: int
    progress_locked_hit: bool  # a ouvert la progression au-delà de 7 jours en Free
    days_since_expired: int | None  # abonnement Plus expiré depuis N jours


# Étape : (code, catégorie de notification). L'ordre fixe la priorité : une seule étape par jour.
LIFECYCLE_ORDER: Final[tuple[str, ...]] = (
    "first_scan_nudge",
    "trial_recap",
    "progress_locked",
    "weekly_anchor",
    "referral_invite",
    "month_recap",
    "inactive_5",
    "inactive_21",
    "winback_30",
    "winback_90",
    "anniversary",
)


def lifecycle_steps(facts: LifecycleFacts) -> list[str]:  # noqa: PLR0912 - une condition par étape, lisible
    """Étapes dues aujourd'hui, par priorité. La déduplication (une fois par compte) est faite par l'appelant."""
    due: list[str] = []
    if facts.meals_total == 0 and facts.hours_since_signup >= 4:
        due.append("first_scan_nudge")
    if facts.tier == "trial" and facts.trial_hours_left is not None and 24 < facts.trial_hours_left <= 48:
        due.append("trial_recap")
    if facts.tier == "free" and facts.progress_locked_hit and facts.days_active >= 7:
        due.append("progress_locked")
    if facts.days_active >= 7 and facts.account_days <= 10:
        due.append("weekly_anchor")
    if facts.account_days >= 14 and facts.referrals == 0 and facts.days_active >= 8:
        due.append("referral_invite")
    if 30 <= facts.account_days <= 33 and facts.days_active >= 10:
        due.append("month_recap")
    if facts.days_since_last_meal is not None:
        if 5 <= facts.days_since_last_meal < 21:
            due.append("inactive_5")
        elif facts.days_since_last_meal >= 21:
            due.append("inactive_21")
    if facts.days_since_expired is not None:
        if 30 <= facts.days_since_expired < 37:
            due.append("winback_30")
        elif 90 <= facts.days_since_expired < 97:
            due.append("winback_90")
    if facts.account_days > 0 and facts.account_days % 365 == 0:
        due.append("anniversary")
    return sorted(due, key=LIFECYCLE_ORDER.index)


def lifecycle_dedupe(step: str, *, account_days: int, days_since_last_meal: int | None) -> str:
    """Clé : une fois par compte, sauf l'inactivité (une fois par période d'inactivité) et l'anniversaire (par an)."""
    if step in {"inactive_5", "inactive_21"} and days_since_last_meal is not None:
        return f"lifecycle:{step}:{account_days - days_since_last_meal}"
    if step == "anniversary":
        return f"lifecycle:anniversary:{account_days // 365}"
    return f"lifecycle:{step}"


# ───────────────────────── Score de risque de départ ─────────────────────────


@dataclass(frozen=True, slots=True)
class RiskFacts:
    meals_last_7: int
    meals_prev_7: int
    streak_broken_recently: bool
    quota_unused_days: int  # jours sans aucune analyse alors que le quota est disponible
    scan_failures_7: int
    open_support: bool
    days_since_last_meal: int | None
    payment_failed: bool


RISK_WEIGHTS: Final[dict[str, int]] = {
    "usage_drop": 25,
    "streak_broken": 10,
    "quota_unused": 15,
    "scan_failures": 15,
    "open_support": 10,
    "inactive": 30,
    "payment_failed": 20,
}


def risk_score(facts: RiskFacts) -> tuple[int, list[str]]:
    """Score de 0 à 100 et facteurs retenus. Oriente le choix d'un message, jamais une sanction."""
    factors: list[str] = []
    if facts.meals_prev_7 >= 4 and facts.meals_last_7 <= facts.meals_prev_7 // 2:
        factors.append("usage_drop")
    if facts.streak_broken_recently:
        factors.append("streak_broken")
    if facts.quota_unused_days >= 3:
        factors.append("quota_unused")
    if facts.scan_failures_7 >= 3:
        factors.append("scan_failures")
    if facts.open_support:
        factors.append("open_support")
    if facts.days_since_last_meal is not None and facts.days_since_last_meal >= 4:
        factors.append("inactive")
    if facts.payment_failed:
        factors.append("payment_failed")
    return min(sum(RISK_WEIGHTS[f] for f in factors), 100), factors


def risk_action(score: int, factors: Sequence[str], *, is_subscriber: bool) -> str | None:
    """Réaction préventive pour un abonné à risque : rappel de valeur, aide, ou rien (§ 4.2)."""
    if not is_subscriber or score < 40:
        return None
    if "payment_failed" in factors:
        return "payment_update"
    if "scan_failures" in factors:
        return "scan_help"
    return "value_reminder"


# ───────────────────────── Moments qui marquent (§ 4.1) ─────────────────────────

SENIORITY_MONTHS: Final[tuple[int, ...]] = (3, 6, 12, 24)


def seniority_milestone(subscription_days: int) -> int | None:
    """Palier d'ancienneté atteint aujourd'hui (en mois), à 30 jours près par mois."""
    for months in SENIORITY_MONTHS:
        if subscription_days == months * 30:
            return months
    return None


def surprise_eligible(
    *,
    last_surprise_at: datetime | None,
    now: datetime,
    effort_days: int,
    min_effort_days: int = 14,
    every_days: int = 30,
) -> bool:
    """Une surprise après un vrai effort (14 jours actifs sur les 21 derniers), une fois par mois au plus."""
    if effort_days < min_effort_days:
        return False
    return last_surprise_at is None or now - last_surprise_at >= timedelta(days=every_days)


# ───────────────────────── Rétention (§ 4.2) ─────────────────────────


@dataclass(frozen=True, slots=True)
class Offer:
    kind: str
    percent: int = 0
    months: int = 0
    days: int = 0
    data: dict[str, object] = field(default_factory=dict)


DEFAULT_OFFERS: Final[dict[str, Offer]] = {
    "too_expensive": Offer(kind="discount", percent=50, months=3),
    "not_used": Offer(kind="pause", months=1),
    "scan_wrong": Offer(kind="free_days", days=30),
    "goal_reached": Offer(kind="program"),
    "other": Offer(kind="none"),
}


def retention_offer(
    reason: str, *, offer_used_at: datetime | None, now: datetime, channel: str, floor_percent: int = 50
) -> Offer:
    """Une offre adaptée au motif, une fois par an et par abonné. Au-delà, aucune offre : on dit merci.

    La pause n'existe que sur Google Play ; ailleurs elle devient un mois offert. Une réduction au-delà du plafond
    réglé (`floor_percent`) est ramenée au plafond : l'opérateur seul peut aller plus loin.
    """
    if offer_used_at is not None and now - offer_used_at < timedelta(days=365):
        return Offer(kind="none")
    offer = DEFAULT_OFFERS.get(reason, DEFAULT_OFFERS["other"])
    if offer.kind == "pause" and channel != "google_play":
        return Offer(kind="free_days", days=30 * max(offer.months, 1))
    if offer.kind == "discount" and offer.percent > floor_percent:
        return Offer(kind="discount", percent=floor_percent, months=offer.months)
    return offer


WINBACK_SCHEDULE: Final[tuple[int, ...]] = (30, 90)
WINBACK_MAX_ATTEMPTS: Final = 3


def winback_due(*, days_since_expired: int, attempts: int) -> bool:
    return attempts < WINBACK_MAX_ATTEMPTS and days_since_expired in WINBACK_SCHEDULE


def renewal_reminder_due(*, days_to_renewal: int, interval: str) -> bool:
    """Rappel 7 jours avant le renouvellement annuel : une surprise sur la carte bancaire mène au remboursement."""
    return interval == "year" and days_to_renewal == 7


# ───────────────────────── Temps forts (§ 8.4) ─────────────────────────

MOMENT_STEPS: Final[tuple[tuple[str, int], ...]] = (
    ("prepare", -30),
    ("partners", -14),
    ("announce", -7),
    ("eve", -1),
    ("day", 0),
    ("recap", 1),
    ("measure", 7),
)


def moment_steps_due(*, today: date, starts_on: date, ends_on: date, done: Sequence[str]) -> list[str]:
    """Étapes du déroulé échues et pas encore faites. Le bilan part le lendemain de la fin, la mesure 7 jours après."""
    due: list[str] = []
    for step, offset in MOMENT_STEPS:
        anchor = ends_on if step in {"recap", "measure"} else starts_on
        if step not in done and today >= anchor + timedelta(days=offset):
            due.append(step)
    return due


def moment_status(*, today: date, starts_on: date, ends_on: date) -> str:
    if today < starts_on - timedelta(days=30):
        return "planned"
    if today < starts_on - timedelta(days=7):
        return "preparing"
    if today <= ends_on + timedelta(days=3):
        return "running"
    return "done"


@dataclass(frozen=True, slots=True)
class MomentRef:
    code: str
    weight: int
    religious: bool


def moments_for_user(active: Sequence[MomentRef], *, religious_opt_out: bool, max_active: int = 2) -> list[MomentRef]:
    """Au plus 2 temps forts actifs pour un usager ; on garde les plus lourds. Vœux religieux coupables."""
    kept = [m for m in active if not (religious_opt_out and m.religious)]
    return sorted(kept, key=lambda m: (-m.weight, m.code))[:max_active]


# ───────────────────────── Partenaires (§ 5.2) ─────────────────────────

KIND_FIT: Final[dict[str, int]] = {
    "gym": 30,
    "nutritionist": 30,
    "clinic": 25,
    "company": 25,
    "insurer": 25,
    "pharmacy": 20,
    "creator": 20,
    "school": 15,
    "restaurant": 15,
    "ngo": 15,
    "event": 15,
}
FOLLOWUP_DAYS: Final[tuple[int, ...]] = (5, 10)  # relances après le premier contact, puis on s'arrête


def partner_score(*, kind: str, audience_size: int, country_open: bool, has_email: bool, has_website: bool) -> int:
    """Adéquation de 0 à 100 : type de partenaire, taille de l'audience, pays ouvert, joignable."""
    score = KIND_FIT.get(kind, 10)
    if audience_size >= 5000:
        score += 30
    elif audience_size >= 500:
        score += 20
    elif audience_size >= 50:
        score += 10
    score += 25 if country_open else 0
    score += 10 if has_email else 0
    score += 5 if has_website else 0
    return min(score, 100)


def next_followup(*, followups_done: int, last_contact_at: datetime) -> datetime | None:
    if followups_done >= len(FOLLOWUP_DAYS):
        return None
    return last_contact_at + timedelta(days=FOLLOWUP_DAYS[followups_done])


# ───────────────────────── Publicité payante (M9) ─────────────────────────


def ad_pause_reason(
    *,
    spent_cents: int,
    total_budget_cents: int,
    spent_today_cents: int,
    daily_budget_cents: int,
    installs: int,
    subscribers: int,
    subscriber_value_cents: int,
    min_spend_for_judgement_cents: int = 5000,
) -> str | None:
    """Pause automatique : budget épuisé, plafond du jour dépassé, ou coût d'un abonné > 40 % de sa valeur."""
    if spent_cents >= total_budget_cents:
        return "budget_exhausted"
    if spent_today_cents > daily_budget_cents:
        return "daily_cap"
    if spent_cents >= min_spend_for_judgement_cents:
        if installs == 0:
            return "no_installs"
        if subscriber_value_cents > 0 and (
            subscribers == 0 or spent_cents / subscribers > 0.4 * subscriber_value_cents
        ):
            return "cac_too_high"
    return None


# ───────────────────────── Ouverture d'un pays (§ 3) ─────────────────────────


def country_open(*, scan_success_rate: float | None, threshold: float = 0.85) -> bool:
    """Pas de campagne d'acquisition dans un pays où le scan est sous le seuil de qualité."""
    return scan_success_rate is not None and scan_success_rate >= threshold


# ───────────────────────── Niveaux de décision (§ 6) ─────────────────────────

POLICY: Final[dict[str, str]] = {
    "lifecycle_message": "simple",
    "series_asset": "simple",
    "scheduled_post": "simple",
    "retention_offer": "simple",
    "surprise": "simple",
    "campaign_underperforming": "warning",
    "custom_asset": "medium",
    "partner_outreach": "medium",
    "promo_within_limits": "medium",
    "refund_alternative": "critical",
    "new_template": "critical",
    "ad_over_cap": "critical",
    "country_opening": "critical",
    "partner_agreement": "critical",
    "testimonial": "critical",
    "health_topic": "critical",
    "crisis": "critical",
    "promo_over_limits": "critical",
}


def level_for(action: str, *, rejections: int = 0) -> str:
    """Niveau d'une action. Deux refus du contrôle des garde-fous font passer en critique ; inconnu = critique."""
    if rejections >= 2:
        return "critical"
    return POLICY.get(action, "critical")


# ───────────────────────── Garde-fous du contenu (§ 2) ─────────────────────────

# Promesses médicales et résultats garantis, interdits dans tout contenu (comparés sans accents ni casse).
FORBIDDEN_PATTERNS: Final[tuple[str, ...]] = (
    r"\bguerit\b",
    r"\bguerir\b",
    r"\bsoigne[rz]?\b",
    r"\btraite(ment)? (le|du|la) (diabete|cancer|hypertension)",
    r"\bfait baisser (la|ta|votre) tension",
    r"\bperd(s|ez)? \d+ ?kg\b",
    r"\bgaranti(e|s)?\b",
    r"\bmiracle\b",
    r"\bcure[sd]?\b",
    r"\bheals?\b",
    r"\blose \d+ ?(kg|lbs?|pounds)\b",
    r"\bguaranteed?\b",
    r"\bavant ?/ ?apres\b",
    r"\bbefore ?/ ?after\b",
)
HEALTH_TOPICS: Final[tuple[str, ...]] = (
    "diabete",
    "diabetes",
    "hypertension",
    "cancer",
    "cholesterol",
    "obesite",
    "obesity",
    "grossesse",
    "pregnancy",
)
MAX_HEADLINE: Final = 60
MAX_BODY: Final = 240


def _fold(text: str) -> str:
    normalized = unicodedata.normalize("NFKD", text.casefold())
    return "".join(ch for ch in normalized if not unicodedata.combining(ch))


@dataclass(frozen=True, slots=True)
class CheckReport:
    ok: bool
    problems: tuple[str, ...]
    health_topic: bool

    def as_dict(self) -> dict[str, object]:
        return {"ok": self.ok, "problems": list(self.problems), "health_topic": self.health_topic}


def check_texts(texts: Mapping[str, str]) -> CheckReport:
    """Contrôle déterministe : promesses interdites, longueurs, texte vide. Un sujet de santé est signalé (🔴)."""
    problems: list[str] = []
    joined = _fold(" ".join(texts.values()))
    problems.extend(f"forbidden:{pattern}" for pattern in FORBIDDEN_PATTERNS if re.search(pattern, joined))
    if not texts.get("headline", "").strip():
        problems.append("headline_missing")
    if len(texts.get("headline", "")) > MAX_HEADLINE:
        problems.append("headline_too_long")
    if len(texts.get("body", "")) > MAX_BODY:
        problems.append("body_too_long")
    health = any(topic in joined for topic in HEALTH_TOPICS)
    return CheckReport(ok=not problems, problems=tuple(problems), health_topic=health)


def contrast_ratio(foreground: str, background: str) -> float:
    """Rapport de contraste WCAG entre deux couleurs #rrggbb."""

    def luminance(hex_color: str) -> float:
        value = hex_color.lstrip("#")
        channels = [int(value[i : i + 2], 16) / 255 for i in (0, 2, 4)]
        linear = [c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4 for c in channels]
        return 0.2126 * linear[0] + 0.7152 * linear[1] + 0.0722 * linear[2]

    lighter, darker = sorted((luminance(foreground), luminance(background)), reverse=True)
    return (lighter + 0.05) / (darker + 0.05)
