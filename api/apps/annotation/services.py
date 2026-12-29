"""
Écritures de l'app d'annotation (lot 1 : invitation, file, avis).

    analyse photo (meals) ─► AnalysisCompleted (peu sûre) ─┐
    avis 👎 de l'usager   ─► FeedbackGiven (down) ────────┴► enqueue_analysis ─► prepare_media ─► file
                                                                                                   │
    règles du pays ◄── rebuild_rules ◄── foodscan.submit_review ◄── record_review (annotateur) ◄────┘

Une analyse n'entre dans la file que si son auteur a consenti à la conservation de ses photos
(`photo_training`). Les annotateurs ne voient qu'une copie ré-encodée de la photo, sans métadonnées
ni lien vers l'usager, et seulement dans leur pays.
"""

from __future__ import annotations

import hashlib
import io
import logging
import secrets
from collections.abc import Mapping
from dataclasses import dataclass
from datetime import timedelta
from typing import Any, Final

from celery import current_app
from django.conf import settings
from django.db import transaction
from django.db.models import Q
from django.utils import timezone
from PIL import Image
from rest_framework.request import Request

from apps.accounts.models import ConsentKind
from apps.accounts.selectors import consent_granted
from apps.annotation import quality, selectors
from apps.annotation.models import (
    AnnotationItem,
    Annotator,
    AnnotatorInvitation,
    ControlOrigin,
    FieldPhoto,
    ItemReason,
    ItemStatus,
)
from apps.annotation.quality import UNUSABLE_ANSWER
from apps.core import audit, storage
from apps.core.errors import Conflict, NotFound, ValidationFailed
from apps.core.models import ContentStatus
from apps.foodscan import services as foodscan
from apps.foodscan.images import UnsupportedImageError, prepare_image
from apps.foodscan.models import ScanReview
from apps.foodscan.regions import normalize_country
from apps.foodscan.schemas import clean_label, normalize_key
from apps.meals import services as meals
from apps.meals.presenters import annotation_source
from apps.meals.verification import clear_pending as clear_review_pending
from apps.meals.verification import mark_pending as mark_review_pending
from apps.nutrition.models import Food

logger = logging.getLogger(__name__)

ENQUEUE_TASK: Final = "apps.annotation.tasks.enqueue_analysis"
PREPARE_MEDIA_TASK: Final = "apps.annotation.tasks.prepare_media"
REBUILD_RULES_TASK: Final = "apps.annotation.tasks.rebuild_rules"
WITHDRAW_TASK: Final = "apps.annotation.tasks.withdraw_user_items"

# Sans 0/O ni 1/I : un code se recopie sans ambiguïté.
CODE_ALPHABET: Final = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
CODE_LENGTH: Final = 10
THUMB_SIDE: Final = 320
MAX_SOURCE_BYTES: Final = 8 * 1024 * 1024


def _setting(name: str, default: Any) -> Any:
    return getattr(settings, name, default)


def verdict_min_agree() -> int:
    return int(_setting("ANNOTATION_VERDICT_MIN_AGREE", 3))


def arbitration_after() -> int:
    return int(_setting("ANNOTATION_ARBITRATION_AFTER", 6))


# ───────────────────────── Invitations ─────────────────────────


def code_hash(code: str) -> str:
    normalized = "".join(code.split()).upper().replace("-", "")
    return hashlib.sha256(normalized.encode("ascii", "ignore")).hexdigest()


def _new_code() -> str:
    return "".join(secrets.choice(CODE_ALPHABET) for _ in range(CODE_LENGTH))


@dataclass(frozen=True, slots=True)
class InvitationCreated:
    invitation: AnnotatorInvitation
    code: str  # montré une seule fois


@transaction.atomic
def create_invitation(*, country: str, note: str, actor: Any, request: Request | None = None) -> InvitationCreated:
    code_country = normalize_country(country)
    if not code_country:
        raise ValidationFailed(errors={"country": [{"code": "invalid", "message": "unknown country"}]})
    code = _new_code()
    invitation = AnnotatorInvitation.objects.create(
        code_hash=code_hash(code),
        country=code_country,
        note=clean_label(note),
        invited_by=actor,
        expires_at=timezone.now() + timedelta(days=int(_setting("ANNOTATION_INVITATION_TTL_DAYS", 14))),
    )
    audit.record(
        actor=actor,
        action="annotation.invite",
        target_type="annotator_invitation",
        target_id=invitation.pk,
        after={"country": invitation.country},
        request=request,
    )
    return InvitationCreated(invitation=invitation, code=code)


@transaction.atomic
def revoke_invitation(*, invitation_id: Any, actor: Any, request: Request | None = None) -> None:
    invitation = AnnotatorInvitation.objects.select_for_update().filter(pk=invitation_id).first()
    if invitation is None:
        raise NotFound()
    if invitation.accepted_at is not None:
        raise Conflict(code="invitation_used", detail="invitation already accepted")
    if invitation.revoked_at is None:
        invitation.revoked_at = timezone.now()
        invitation.save(update_fields=["revoked_at", "updated_at"])
        audit.record(
            actor=actor,
            action="annotation.revoke_invitation",
            target_type="annotator_invitation",
            target_id=invitation.pk,
            request=request,
        )


def _invalid_code() -> ValidationFailed:
    # Même réponse que le code soit inconnu, expiré, révoqué ou déjà utilisé.
    return ValidationFailed(errors={"code": [{"code": "invalid", "message": "invalid or expired code"}]})


@transaction.atomic
def accept_invitation(*, user: Any, code: str) -> Annotator:
    if Annotator.objects.filter(user=user).exists():
        raise Conflict(code="already_annotator", detail="this account is already an annotator")
    invitation = AnnotatorInvitation.objects.select_for_update().filter(code_hash=code_hash(code)).first()
    now = timezone.now()
    if (
        invitation is None
        or invitation.accepted_at is not None
        or invitation.revoked_at is not None
        or invitation.expires_at <= now
    ):
        raise _invalid_code()
    invitation.accepted_by, invitation.accepted_at = user, now
    invitation.save(update_fields=["accepted_by", "accepted_at", "updated_at"])
    return Annotator.objects.create(user=user, country=invitation.country, invitation=invitation)


# ───────────────────────── Entrée dans la file ─────────────────────────


def _clean_alternatives(alternatives: list[dict[str, Any]], predicted_key: str) -> list[dict[str, Any]]:
    cleaned: list[dict[str, Any]] = []
    seen = {predicted_key}
    for alternative in alternatives:
        label = clean_label(str(alternative.get("label") or ""))
        key = normalize_key(label)
        if not key or key in seen:
            continue
        seen.add(key)
        cleaned.append({"key": key, "label": label, "probability_percent": alternative.get("probability_percent")})
    return cleaned


def queue_enqueue(*, analysis_id: Any, reason: str) -> None:
    """Appelé dans la transaction de meals : la tâche part après l'écriture de l'analyse ou de l'avis."""
    transaction.on_commit(lambda: current_app.send_task(ENQUEUE_TASK, args=[str(analysis_id), reason]))


@transaction.atomic
def enqueue_analysis(*, analysis_id: Any, reason: str) -> AnnotationItem | None:
    """Idempotent : une analyse n'entre qu'une fois ; un refus de l'usager remonte sa priorité."""
    existing = AnnotationItem.objects.select_for_update().filter(analysis_id=analysis_id).first()
    if existing is not None:
        if reason == ItemReason.REFUSED and existing.reason != ItemReason.REFUSED:
            existing.reason = ItemReason.REFUSED
            existing.priority = _priority(existing, {})
            existing.save(update_fields=["reason", "priority", "updated_at"])
        return existing

    source = annotation_source(analysis_id)
    if source is None or not source.country or not source.dish_label:
        return None
    if not consent_granted(user_id=source.user_id, kind=ConsentKind.PHOTO_TRAINING):
        return None  # sans consentement, seule la correction de l'usager compte (déjà dans foodscan)
    predicted_label = clean_label(source.dish_label)
    predicted_key = normalize_key(predicted_label)
    item = AnnotationItem(
        analysis_id=source.analysis_id,
        owner_id=source.user_id,
        country=source.country,
        reason=reason,
        predicted_key=predicted_key,
        predicted_label=predicted_label,
        confidence=source.confidence,
        low_confidence=source.low_confidence,
        alternatives=_clean_alternatives(source.alternatives, predicted_key),
        items=source.items,
    )
    item.priority = _priority(item, {})
    item.save()
    mark_review_pending(item.analysis_id)
    if reason == ItemReason.FIELD:
        _record_author_label(item)
    transaction.on_commit(lambda: current_app.send_task(PREPARE_MEDIA_TASK, args=[str(item.pk)]))
    return item


def _record_author_label(item: AnnotationItem) -> None:
    """Photo de terrain : le plat donné par l'auteur compte comme son avis sur l'analyse."""
    field = FieldPhoto.objects.select_related("annotator__user").filter(analysis_id=item.analysis_id).first()
    if field is None:
        return
    confirm = field.dish_key == item.predicted_key
    foodscan.submit_review(
        user=field.annotator.user,
        country=item.country,
        analysis_id=item.analysis_id,
        predicted_key=item.predicted_key,
        predicted_label=item.predicted_label,
        correct_key="" if confirm else field.dish_key,
        correct_label="" if confirm else field.dish_label,
        source=ScanReview.Source.ANNOTATION,
        verdict=ScanReview.Verdict.CONFIRM if confirm else ScanReview.Verdict.WRONG_DISH,
        portion=field.portion,
        rebuild=False,
    )
    # Le plat de l'auteur n'a pas de palier : il n'est jamais payé (F15).
    field.enqueued_at = timezone.now()
    field.save(update_fields=["enqueued_at", "updated_at"])
    _refresh_item(item)
    if not confirm:
        country = item.country
        transaction.on_commit(lambda: current_app.send_task(REBUILD_RULES_TASK, args=[country]))


@transaction.atomic
def create_field_photo(*, annotator: Annotator, upload_id: Any, dish_key: str, portion: str) -> FieldPhoto:
    """
    Photo de terrain (F7). Exige le consentement à la conservation des photos (409 `photo_consent_required`),
    un plat connu du pays, et au plus ANNOTATION_FIELD_PHOTOS_PER_DAY photos par jour.
    """
    if not consent_granted(user_id=annotator.user_id, kind=ConsentKind.PHOTO_TRAINING):
        raise Conflict(code="photo_consent_required", detail="photo_training consent required")
    since = timezone.now() - timedelta(days=1)
    if annotator.field_photos.filter(created_at__gte=since).count() >= int(
        _setting("ANNOTATION_FIELD_PHOTOS_PER_DAY", 20)
    ):
        raise Conflict(code="field_photo_limit", detail="daily field photo limit reached")
    key = normalize_key(dish_key)
    dish = next((c for c in selectors.dish_candidates(country=annotator.country) if c.key == key), None)
    if dish is None:
        raise ValidationFailed(errors={"dish_key": [{"code": "invalid", "message": "unknown dish for this country"}]})
    analysis = meals.create_field_analysis(user=annotator.user, upload_id=upload_id)
    field = FieldPhoto.objects.create(
        annotator=annotator, analysis_id=analysis.pk, dish_key=dish.key, dish_label=dish.name, portion=portion
    )
    meals.schedule_analysis(analysis.pk)  # après la photo de terrain : la fin du scan la retrouve
    return field


def is_field_photo(analysis_id: Any) -> bool:
    return FieldPhoto.objects.filter(analysis_id=analysis_id).exists()


def _thumbnail(jpeg: bytes) -> bytes:
    with Image.open(io.BytesIO(jpeg)) as image:
        image.thumbnail((THUMB_SIDE, THUMB_SIDE), Image.Resampling.LANCZOS)
        output = io.BytesIO()
        image.convert("RGB").save(output, format="JPEG", quality=80, optimize=True)
        return output.getvalue()


def prepare_media(*, item_id: Any) -> None:
    """Copie anonymisée de la photo (ré-encodée sans métadonnées, 1 280 px + vignette 320 px). Idempotent."""
    item = AnnotationItem.objects.filter(pk=item_id, status=ItemStatus.OPEN, media_ready=False).first()
    if item is None:
        return
    source = annotation_source(item.analysis_id)
    if source is None:
        _close(item, ItemStatus.WITHDRAWN)
        return
    try:
        jpeg = prepare_image(storage.read_bytes(key=source.photo_key, max_bytes=MAX_SOURCE_BYTES))
        thumb = _thumbnail(jpeg)
    except UnsupportedImageError:
        _close(item, ItemStatus.UNUSABLE)
        return
    photo_key = storage.build_key(prefix="annotation", owner_id=None, extension="jpg")
    thumb_key = storage.build_key(prefix="annotation", owner_id=None, extension="jpg")
    storage.put_bytes(key=photo_key, data=jpeg, content_type="image/jpeg")
    storage.put_bytes(key=thumb_key, data=thumb, content_type="image/jpeg")
    with transaction.atomic():
        locked = AnnotationItem.objects.select_for_update().get(pk=item.pk)
        if locked.media_ready or locked.status != ItemStatus.OPEN:
            # Traité entre-temps (tâche rejouée, consentement retiré) : la copie est en trop.
            transaction.on_commit(lambda: _delete_media(photo_key, thumb_key))
            return
        locked.photo_key, locked.thumb_key, locked.media_ready = photo_key, thumb_key, True
        locked.save(update_fields=["photo_key", "thumb_key", "media_ready", "updated_at"])


def _delete_media(*keys: str) -> None:
    for key in keys:
        if key:
            try:
                storage.delete(key=key)
            except Exception:  # le stockage ne doit pas bloquer un retrait ; la purge rattrapera
                logger.exception("annotation media delete failed")


def _close(item: AnnotationItem, status: str) -> None:
    item.status = status
    item.decided_at = timezone.now()
    item.save(update_fields=["status", "decided_at", "updated_at"])


@transaction.atomic
def withdraw_user_items(*, user_id: Any) -> int:
    """Consentement retiré : les analyses de l'usager quittent la file et leur copie de photo est supprimée."""
    items = list(
        AnnotationItem.objects.select_for_update()
        .filter(owner_id=user_id)
        .filter(Q(status=ItemStatus.OPEN) | ~Q(photo_key=""))
    )
    keys = [key for item in items for key in (item.photo_key, item.thumb_key)]
    for item in items:
        if item.status == ItemStatus.OPEN:
            item.status, item.decided_at = ItemStatus.WITHDRAWN, timezone.now()
        item.photo_key, item.thumb_key, item.media_ready = "", "", False
        item.save(update_fields=["status", "decided_at", "photo_key", "thumb_key", "media_ready", "updated_at"])
    clear_review_pending(user_id)
    transaction.on_commit(lambda: _delete_media(*keys))
    return len(items)


# ───────────────────────── Avis ─────────────────────────


def _priority(item: AnnotationItem, answers: Mapping[str, float]) -> int:
    """
    Ordre de la file (F9) : analyses peu sûres, puis proches du consensus (poids d'avis manquant),
    puis en désaccord. Un refus de l'usager passe devant à confiance égale. Les photos de contrôle
    sont mêlées à part (`quality.mix`).
    """
    score = 0
    if item.low_confidence:
        score += 100
    if item.reason == ItemReason.REFUSED:
        score += 20
    top = max(answers.values(), default=0)
    missing = verdict_min_agree() - top
    if top and 0 < missing <= 2:
        score += 40 if missing <= 1 else 30
    if len(answers) > 1:
        score += 10
    return score


def _refresh_item(item: AnnotationItem) -> None:
    """
    Consensus pondéré par la fiabilité (F10) : un avis pèse 1 (🟢 🟡), 0,5 en calibrage, 0 en remise à
    niveau. Verdict quand une réponse atteint ANNOTATION_VERDICT_MIN_AGREE ; arbitrage quand le poids
    total atteint ANNOTATION_ARBITRATION_AFTER sans accord. Tranchée, l'analyse juge ses avis, et une
    réponse unanime en fait une photo de contrôle.
    """
    answers = quality.answers(item)
    item.reviews_count = sum(answers.raw.values())
    answer, top = max(answers.weighted.items(), key=lambda pair: pair[1], default=("", 0.0))
    if top >= verdict_min_agree():
        item.status = ItemStatus.UNUSABLE if answer == UNUSABLE_ANSWER else ItemStatus.VERIFIED
        item.verdict_key = "" if answer == UNUSABLE_ANSWER else answer
        item.decided_at = timezone.now()
    elif sum(answers.weighted.values()) >= arbitration_after():
        item.status, item.decided_at = ItemStatus.DISPUTED, timezone.now()
    item.priority = _priority(item, answers.weighted)
    item.save(update_fields=["reviews_count", "status", "verdict_key", "decided_at", "priority", "updated_at"])
    if item.status in (ItemStatus.VERIFIED, ItemStatus.UNUSABLE):
        quality.judge_item(item, expected=answer)
        quality.publish_verdict(item, by="consensus")
        if len(answers.raw) == 1:
            quality.add_control(item, expected=answer, origin=ControlOrigin.CONSENSUS)


def _clean_items(items: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Ingrédients corrigés (F6) : aliments publiés seulement, un par aliment, masse en grammes."""
    ids = [str(i["food_id"]) for i in items]
    published = {
        str(pk) for pk in Food.objects.filter(pk__in=ids, status=ContentStatus.PUBLISHED).values_list("pk", flat=True)
    }
    if len(set(ids)) != len(ids) or not set(ids) <= published:
        raise ValidationFailed(errors={"items": [{"code": "invalid", "message": "unknown or duplicated food"}]})
    return [{"food_id": str(i["food_id"]), "grams": int(i["grams"])} for i in items]


def _corrected_dish(*, item: AnnotationItem, key: str) -> tuple[str, str]:
    """Plat corrigé choisi parmi les alternatives de l'IA ou les fiches du pays : jamais de texte libre."""
    normalized = normalize_key(key)
    if normalized and normalized != item.predicted_key:
        for alternative in item.alternatives:
            if alternative.get("key") == normalized:
                return normalized, str(alternative.get("label") or normalized)
        for candidate in selectors.dish_candidates(country=item.country):
            if candidate.key == normalized:
                return candidate.key, candidate.name
    raise ValidationFailed(
        errors={"corrected_dish_key": [{"code": "invalid", "message": "unknown dish for this analysis"}]}
    )


@dataclass(frozen=True, slots=True)
class ControlFeedback:
    correct: bool
    expected_key: str  # vide : la bonne réponse était « photo inexploitable »
    expected_label: str


@dataclass(frozen=True, slots=True)
class ReviewRecorded:
    review: ScanReview
    item: AnnotationItem
    control: ControlFeedback | None = None  # retour immédiat sur une photo de contrôle (F14)


@transaction.atomic
def record_review(
    *,
    annotator: Annotator,
    analysis_id: Any,
    verdict: str,
    corrected_dish_key: str | None,
    unusable_reason: str | None,
    duration_ms: int | None,
    items: list[dict[str, Any]] | None = None,
    portion: str | None = None,
) -> ReviewRecorded:
    """
    Avis d'un annotateur. Un nouvel avis sur la même analyse remplace le précédent. Sur une photo de
    contrôle, l'avis est jugé tout de suite et ne touche ni au verdict ni aux règles.
    """
    item = (
        selectors.visible_items(annotator=annotator)
        .select_for_update(of=("self",))
        .filter(analysis_id=analysis_id)
        .first()
    )
    control = None
    if item is None:
        control = quality.reviewable_control(annotator, analysis_id)
        if control is None:
            raise NotFound()
        item = control.item
    correct_key, correct_label = "", ""
    if verdict == ScanReview.Verdict.WRONG_DISH:
        correct_key, correct_label = _corrected_dish(item=item, key=corrected_dish_key or "")
    if verdict == ScanReview.Verdict.UNUSABLE and not unusable_reason:
        raise ValidationFailed(errors={"unusable_reason": [{"code": "required", "message": "required for unusable"}]})
    names_dish = verdict in (ScanReview.Verdict.CONFIRM, ScanReview.Verdict.WRONG_DISH)
    clean_items = _clean_items(items) if names_dish and items else []

    review = foodscan.submit_review(
        user=annotator.user,
        country=item.country,
        analysis_id=item.analysis_id,
        predicted_key=item.predicted_key,
        predicted_label=item.predicted_label,
        correct_key=correct_key,
        correct_label=correct_label,
        source=ScanReview.Source.ANNOTATION,
        verdict=verdict,
        unusable_reason=unusable_reason or "",
        duration_ms=duration_ms,
        is_control=control is not None,
        items=clean_items,
        portion=(portion or "") if names_dish else "",
        rebuild=False,
    )
    # Palier au moment de l'avis : la paie ne compte que les avis donnés en 🟢 ou 🟡 (F15).
    review.reviewer_tier = annotator.tier
    ScanReview.objects.filter(pk=review.pk).update(reviewer_tier=annotator.tier)
    if control is not None:
        quality.judge_control(review, control)
        feedback = None
        if review.is_correct is not None and quality.show_feedback(annotator):
            feedback = ControlFeedback(
                correct=review.is_correct, expected_key=control.expected_key, expected_label=control.expected_label
            )
        return ReviewRecorded(review=review, item=item, control=feedback)
    _refresh_item(item)
    if review.is_correction:
        country = item.country
        transaction.on_commit(lambda: current_app.send_task(REBUILD_RULES_TASK, args=[country]))
    return ReviewRecorded(review=review, item=item)
