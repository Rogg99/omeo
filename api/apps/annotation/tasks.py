"""Tâches Celery de l'annotation (file « annot »). Toutes idempotentes : les rejouer ne change rien."""

from __future__ import annotations

import httpx
from celery import shared_task

from apps.annotation import payroll, quality, services, vigilance
from apps.foodscan import services as foodscan


@shared_task(name=services.ENQUEUE_TASK, acks_late=True, ignore_result=True)
def enqueue_analysis(analysis_id: str, reason: str) -> None:
    services.enqueue_analysis(analysis_id=analysis_id, reason=reason)


@shared_task(name=services.PREPARE_MEDIA_TASK, acks_late=True, ignore_result=True)
def prepare_media(item_id: str) -> None:
    services.prepare_media(item_id=item_id)


@shared_task(name=services.REBUILD_RULES_TASK, acks_late=True, ignore_result=True)
def rebuild_rules(country: str) -> None:
    foodscan.rebuild_confusion_rules(country=country)


@shared_task(name=services.WITHDRAW_TASK, acks_late=True, ignore_result=True)
def withdraw_user_items(user_id: str) -> None:
    services.withdraw_user_items(user_id=user_id)


@shared_task(name=quality.SCORE_TASK, acks_late=True, ignore_result=True)
def score_annotator(annotator_id: str) -> None:
    quality.score_annotator(annotator_id=annotator_id)


@shared_task(name="apps.annotation.tasks.detect_anomalies", acks_late=True, ignore_result=True)
def detect_anomalies() -> None:
    vigilance.detect_anomalies()


@shared_task(name="apps.annotation.tasks.snapshot_reliability", acks_late=True, ignore_result=True)
def snapshot_reliability() -> None:
    vigilance.snapshot_reliability()


@shared_task(name="apps.annotation.tasks.expire_items", acks_late=True, ignore_result=True)
def expire_items() -> None:
    vigilance.expire_items()


@shared_task(name="apps.annotation.tasks.close_payroll_week", acks_late=True, ignore_result=True)
def close_payroll_week() -> None:
    payroll.close_payroll_week()


@shared_task(
    name="apps.annotation.tasks.send_payroll_report",
    acks_late=True,
    ignore_result=True,
    autoretry_for=(httpx.HTTPError,),
    retry_backoff=True,
    retry_backoff_max=600,
    retry_kwargs={"max_retries": 6},
)
def send_payroll_report() -> None:
    payroll.send_payroll_report()
