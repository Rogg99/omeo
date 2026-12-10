"""Lectures d'activity : pesées, connexion santé, activités, catalogue d'entraînement, analyses croisées."""

from __future__ import annotations

from datetime import date
from typing import Any

from django.db.models import Count, Prefetch, Q, QuerySet

from apps.activity.models import (
    Activity,
    Exercise,
    HealthConnection,
    Insight,
    WeightEntry,
    Workout,
    WorkoutSession,
    WorkoutStep,
)
from apps.core.models import ContentStatus


def effective_weights(*, user: Any, since: date | None) -> list[WeightEntry]:
    queryset = WeightEntry.objects.filter(user=user, is_effective=True)
    if since is not None:
        queryset = queryset.filter(date__gte=since)
    return list(queryset.order_by("date"))


def health_connection(*, user: Any) -> HealthConnection | None:
    return HealthConnection.objects.filter(user=user, disconnected_at__isnull=True).first()


def activities_for(*, user: Any) -> QuerySet[Activity]:
    return Activity.objects.filter(user=user, merged_into__isnull=True)


def activities_on(*, user: Any, day: date) -> list[Activity]:
    return list(activities_for(user=user).filter(date=day).order_by("started_at"))


def exercises(*, q: str | None, muscle: str | None, level: str | None, equipment: str | None) -> QuerySet[Exercise]:
    queryset = Exercise.objects.filter(status=ContentStatus.PUBLISHED)
    if q:
        queryset = queryset.filter(Q(name__fr__icontains=q) | Q(name__en__icontains=q))
    if muscle:
        queryset = queryset.filter(muscles__contains=[muscle])
    if level:
        queryset = queryset.filter(level=level)
    if equipment == "none":
        queryset = queryset.filter(equipment=[])
    return queryset


def exercise(*, exercise_id: Any) -> Exercise | None:
    return Exercise.objects.filter(pk=exercise_id, status=ContentStatus.PUBLISHED).first()


def workouts(*, goal: str | None, level: str | None, max_minutes: int | None) -> QuerySet[Workout]:
    queryset = Workout.objects.filter(status=ContentStatus.PUBLISHED).annotate(exercises_count=Count("steps"))
    if goal:
        queryset = queryset.filter(goal=goal)
    if level:
        queryset = queryset.filter(level=level)
    if max_minutes:
        queryset = queryset.filter(duration_s__lte=max_minutes * 60)
    return queryset


def workout(*, workout_id: Any) -> Workout | None:
    return (
        Workout.objects.filter(pk=workout_id, status=ContentStatus.PUBLISHED)
        .annotate(exercises_count=Count("steps"))
        .prefetch_related(Prefetch("steps", queryset=WorkoutStep.objects.select_related("exercise").order_by("order")))
        .first()
    )


def workouts_count_between(*, user: Any, start: date, end: date) -> int:
    return WorkoutSession.objects.filter(user=user, date__gte=start, date__lte=end).count()


def recommended_workouts(*, limit: int = 3) -> list[Workout]:
    return list(workouts(goal=None, level=None, max_minutes=None).order_by("-is_free", "duration_s")[:limit])


def insights_for(*, user: Any) -> QuerySet[Insight]:
    return Insight.objects.filter(user=user)


def latest_unread_insight(*, user: Any) -> Insight | None:
    return Insight.objects.filter(user=user, read_at__isnull=True).order_by("-week_start").first()


def export_weights(user: Any) -> list[dict[str, Any]]:
    """Poids déchiffrés pour l'export de l'utilisateur lui-même."""
    return [
        {"date": w.date, "weight_kg": w.weight_kg, "source": w.source} for w in WeightEntry.objects.filter(user=user)
    ]


def export_activities(user: Any) -> list[dict[str, Any]]:
    return list(Activity.objects.filter(user=user).values("date", "type", "duration_s", "kcal", "source"))  # type: ignore[arg-type]
