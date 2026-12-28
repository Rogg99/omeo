from __future__ import annotations

from django.apps import AppConfig


class AnnotationConfig(AppConfig):
    name = "apps.annotation"

    def ready(self) -> None:
        from apps.annotation import handlers
        from apps.core import events

        events.subscribe(events.AnalysisCompleted, handlers.on_analysis_completed)
        events.subscribe(events.FeedbackGiven, handlers.on_feedback_given)
        events.subscribe(events.ConsentChanged, handlers.on_consent_changed)
