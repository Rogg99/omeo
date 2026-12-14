"""
Programme bêta :

    site ─► inscription (pending) ─► email de confirmation ─► confirmed ─► validation par l'équipe ─► approved
                                                                                                    │
                       nouvelle version publiée (réglages beta.*) ─► « envoyer la version » ─► emails ◄┘

Une inscription répond toujours pareil, que l'adresse soit connue ou non (aucune énumération d'emails).
"""

from __future__ import annotations

from typing import Any

from django.core import signing
from django.db import transaction
from django.utils import timezone

from apps.beta import emails
from apps.beta.models import BetaStatus, BetaTester
from apps.core import audit, settings_store
from apps.core.errors import Conflict, ValidationFailed


def _invalid_token() -> ValidationFailed:
    return ValidationFailed(errors={"token": [{"code": "invalid", "message": "invalid or expired token"}]})


def signup_open() -> bool:
    return bool(settings_store.get("beta.enabled", False))


@transaction.atomic
def register(*, email: str, name: str, platform: str, locale: str, country: str) -> None:
    if not signup_open():
        raise Conflict(code="beta_closed", detail="beta signup is closed")
    tester = BetaTester.objects.select_for_update().filter(email__iexact=email).first()
    if tester is None:
        tester = BetaTester.objects.create(
            email=email, name=name, platform=platform, locale=locale, country=country.upper()[:2]
        )
    elif tester.status in (BetaStatus.PENDING, BetaStatus.UNSUBSCRIBED):
        # Nouvelle demande : on repart de zéro (choix de plateforme compris)
        tester.name, tester.platform, tester.locale = name or tester.name, platform, locale
        tester.status, tester.confirmed_at = BetaStatus.PENDING, None
        tester.save()
    else:
        return  # déjà confirmé, validé ou refusé : rien à renvoyer
    transaction.on_commit(lambda: emails.send(tester, "confirm"))


def _tester_from(token: str, salt: str, max_age: int | None = None) -> BetaTester:
    try:
        tester_id = signing.loads(token, salt=salt, max_age=max_age)
    except signing.BadSignature:
        raise _invalid_token() from None
    tester = BetaTester.objects.select_for_update().filter(pk=tester_id).first()
    if tester is None:
        raise _invalid_token()
    return tester


@transaction.atomic
def confirm(*, token: str) -> BetaTester:
    tester = _tester_from(token, emails.CONFIRM_SALT, emails.CONFIRM_MAX_AGE_S)
    if tester.status == BetaStatus.PENDING:
        tester.status, tester.confirmed_at = BetaStatus.CONFIRMED, timezone.now()
        tester.save(update_fields=["status", "confirmed_at", "updated_at"])
        transaction.on_commit(lambda: emails.send(tester, "received"))
    return tester


@transaction.atomic
def unsubscribe(*, token: str) -> None:
    tester = _tester_from(token, emails.UNSUBSCRIBE_SALT)
    tester.status = BetaStatus.UNSUBSCRIBED
    tester.save(update_fields=["status", "updated_at"])


def _version() -> str:
    return str(settings_store.get("beta.latest_version", "") or "")


def _require_download_link(tester: BetaTester) -> None:
    if not emails.download_url(tester):
        raise Conflict(
            code="beta_link_missing",
            detail=f"set beta.{tester.platform}_url in the settings before approving",
        )


@transaction.atomic
def decide(*, tester_id: Any, approve: bool, actor: Any, request: Any = None) -> BetaTester:
    tester = BetaTester.objects.select_for_update().get(pk=tester_id)
    if tester.status not in (BetaStatus.CONFIRMED, BetaStatus.REJECTED, BetaStatus.APPROVED):
        raise Conflict(code="beta_not_confirmed", detail="the email address is not confirmed")
    before = {"status": tester.status}
    if approve:
        _require_download_link(tester)
        tester.status = BetaStatus.APPROVED
        tester.last_version_sent, tester.last_sent_at = _version(), timezone.now()
    else:
        tester.status = BetaStatus.REJECTED
    tester.decided_at, tester.decided_by = timezone.now(), actor
    tester.save()
    audit.record(
        actor=actor,
        action="beta.approve" if approve else "beta.reject",
        target_type="beta_tester",
        target_id=tester.pk,
        before=before,
        after={"status": tester.status},
        request=request,
    )
    transaction.on_commit(lambda: emails.send(tester, "approved" if approve else "rejected"))
    return tester


def release(*, actor: Any, request: Any = None) -> int:
    """Envoie la version bêta courante aux testeurs validés qui ne l'ont pas encore reçue. Idempotent."""
    version = _version()
    if not version:
        raise Conflict(code="beta_version_missing", detail="set beta.latest_version in the settings first")
    count = 0
    testers = BetaTester.objects.filter(status=BetaStatus.APPROVED).exclude(last_version_sent=version)
    for tester in testers.iterator():
        if not emails.download_url(tester):
            continue
        with transaction.atomic():
            updated = (
                BetaTester.objects.filter(pk=tester.pk, status=BetaStatus.APPROVED)
                .exclude(last_version_sent=version)
                .update(last_version_sent=version, last_sent_at=timezone.now())
            )
            if updated:
                emails.send(tester, "release")
                count += 1
    audit.record(
        actor=actor,
        action="beta.release",
        target_type="beta",
        target_id=version,
        after={"version": version, "sent": count},
        request=request,
    )
    return count


def tester_out(tester: BetaTester) -> dict[str, Any]:
    return {
        "id": tester.pk,
        "email": tester.email,
        "name": tester.name,
        "platform": tester.platform,
        "locale": tester.locale,
        "country": tester.country or None,
        "status": tester.status,
        "created_at": tester.created_at,
        "confirmed_at": tester.confirmed_at,
        "decided_at": tester.decided_at,
        "last_version_sent": tester.last_version_sent or None,
        "last_sent_at": tester.last_sent_at,
    }
