"""
M8 : écoute des usagers. Question de satisfaction (0 à 10) à J30 puis tous les 3 mois, rapport mensuel agrégé
« ce que disent les usagers » envoyé à l'opérateur, et ambassadeurs (parrains fidèles).
"""

from __future__ import annotations

from collections import Counter
from datetime import date, timedelta
from typing import Any, Final

from django.db import transaction
from django.db.models import Avg, Count, Q, QuerySet
from django.utils import timezone

from apps.accounts.models import Referral, ReferralStatus
from apps.alerts import services as alerts
from apps.billing.services import entitlement_for
from apps.core.errors import ValidationFailed
from apps.marketing import services
from apps.marketing.models import CancelReason, Engagement, ListeningReport, RetentionCase, SurveyResponse
from apps.meals.models import AnalysisFeedback
from apps.support.models import Ticket

SURVEY_FIRST_DAY: Final = 30
SURVEY_EVERY_DAYS: Final = 90
AMBASSADOR_MIN_REFERRALS: Final = 3


def survey_due(user: Any, *, today: date) -> bool:
    account_days = (today - timezone.localdate(user.created_at)).days
    if account_days < SURVEY_FIRST_DAY:
        return False
    last = SurveyResponse.objects.filter(user=user).order_by("-created_at").first()
    return last is None or (timezone.now() - last.created_at).days >= SURVEY_EVERY_DAYS


@transaction.atomic
def answer_survey(*, user: Any, score: int, comment: str = "") -> SurveyResponse:
    if not 0 <= score <= 10:
        raise ValidationFailed(errors={"score": [{"code": "invalid", "message": "0 to 10"}]})
    if not survey_due(user, today=timezone.localdate()):
        raise ValidationFailed(errors={"survey": [{"code": "not_due", "message": "survey not due"}]})
    return SurveyResponse.objects.create(
        user=user,
        score=score,
        comment=comment.strip()[:500],
        country=services._country(user),
        tier=entitlement_for(user).tier,
    )


def nps(responses: QuerySet[SurveyResponse]) -> int | None:
    total = responses.count()
    if not total:
        return None
    promoters: int = responses.filter(score__gte=9).count()
    detractors: int = responses.filter(score__lte=6).count()
    return round(100 * (promoters - detractors) / total)


WORDS: Final = frozenset(
    {"scan", "prix", "cher", "lent", "bug", "plat", "photo", "notification", "langue", "abonnement", "price", "slow"}
)


def _themes(texts: list[str]) -> list[tuple[str, int]]:
    counter: Counter[str] = Counter()
    for text in texts:
        lowered = text.casefold()
        counter.update(word for word in WORDS if word in lowered)
    return counter.most_common(5)


def monthly_report(month: date | None = None) -> ListeningReport:
    """Rapport du mois précédent : NPS, motifs de départ, thèmes du support et des avis, plats mal reconnus."""
    first = (month or timezone.localdate()).replace(day=1)
    start = (first - timedelta(days=1)).replace(day=1) if month is None else first
    end = (start + timedelta(days=32)).replace(day=1)
    period = Q(created_at__date__gte=start, created_at__date__lt=end)
    responses = SurveyResponse.objects.filter(period)
    reasons = dict(
        RetentionCase.objects.filter(period, trigger="cancel_flow")
        .values_list("reason")
        .annotate(n=Count("pk"))
        .values_list("reason", "n")
    )
    comments = list(responses.exclude(comment="").values_list("comment", flat=True)[:500])
    subjects = list(Ticket.objects.filter(period).values_list("subject", flat=True)[:500])
    feedback = AnalysisFeedback.objects.filter(period)
    body = {
        "period": [start.isoformat(), end.isoformat()],
        "survey": {
            "responses": responses.count(),
            "nps": nps(responses),
            "average": round(responses.aggregate(v=Avg("score"))["v"] or 0, 1),
            "by_country": {
                row["country"] or "??": nps(responses.filter(country=row["country"]))
                for row in responses.values("country").distinct()
            },
        },
        "cancel_reasons": {reason: reasons.get(reason, 0) for reason in CancelReason.values},
        "retention": {
            "offered": RetentionCase.objects.filter(period).exclude(offer_kind="none").count(),
            "accepted": RetentionCase.objects.filter(period, status="accepted").count(),
        },
        "themes": {"survey": _themes(comments), "support": _themes(subjects)},
        "scan_feedback": dict(feedback.values_list("rating").annotate(n=Count("pk")).values_list("rating", "n")),
    }
    report, _ = ListeningReport.objects.update_or_create(month=start, defaults={"body": body})
    _send_report(report)
    return report


def _send_report(report: ListeningReport) -> None:
    survey = report.body["survey"]
    reasons = report.body["cancel_reasons"]
    alerts.notify(
        category="system",
        severity="low",
        text=alerts.render(
            severity="low",
            title=f"Ce que disent les usagers ({report.month:%m/%Y})",
            fields=[
                ("Réponses", survey["responses"]),
                ("NPS", survey["nps"] if survey["nps"] is not None else "—"),
                ("Motifs de départ", ", ".join(f"{k} {v}" for k, v in reasons.items() if v) or "—"),
                ("Offres acceptées", f"{report.body['retention']['accepted']}/{report.body['retention']['offered']}"),
            ],
            path="/marketing/listening",
        ),
        dedup_key=f"marketing-listening:{report.month}",
    )


def refresh_ambassadors() -> int:
    """Les parrains fidèles (3 filleuls validés ou plus) deviennent ambassadeurs : accès anticipé, jours offerts."""
    top = (
        Referral.objects.filter(status=ReferralStatus.VALIDATED)
        .values("referrer_id")
        .annotate(n=Count("pk"))
        .filter(n__gte=AMBASSADOR_MIN_REFERRALS)
        .values_list("referrer_id", flat=True)
    )
    marked = 0
    for user_id in top:
        engagement, _ = Engagement.objects.get_or_create(user_id=user_id)
        if not engagement.is_ambassador:
            engagement.is_ambassador = True
            engagement.save(update_fields=["is_ambassador", "updated_at"])
            marked += 1
    return marked
