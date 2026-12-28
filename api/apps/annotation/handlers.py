"""Abonnés aux événements des autres applications : ils ne font que planifier une tâche après le commit."""

from __future__ import annotations

from celery import current_app
from django.db import transaction

from apps.accounts.models import ConsentKind
from apps.annotation import services
from apps.annotation.models import ItemReason
from apps.core import events


def on_analysis_completed(event: events.AnalysisCompleted) -> None:
    if services.is_field_photo(event.analysis_id):
        services.queue_enqueue(analysis_id=event.analysis_id, reason=ItemReason.FIELD)
    elif event.low_confidence:
        services.queue_enqueue(analysis_id=event.analysis_id, reason=ItemReason.LOW_CONFIDENCE)


def on_feedback_given(event: events.FeedbackGiven) -> None:
    if event.rating == "down":
        services.queue_enqueue(analysis_id=event.analysis_id, reason=ItemReason.REFUSED)


def on_consent_changed(event: events.ConsentChanged) -> None:
    if event.kind == ConsentKind.PHOTO_TRAINING and not event.granted:
        user_id = str(event.user_id)
        transaction.on_commit(lambda: current_app.send_task(services.WITHDRAW_TASK, args=[user_id]))
