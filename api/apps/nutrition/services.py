"""
Écritures nutritionnelles :
- objectifs (à chaque nouveau poids retenu ou modification du profil) ;
- projection `DailySummary` (`recompute_day`, appelée dans la transaction de chaque écriture) ;
- eau, favoris, catalogue (texte de recherche, nutriments des plats) ;
- rapprochement d'un libellé d'ingrédient avec `Food` (trigram + unaccent).
"""

from __future__ import annotations

from dataclasses import asdict
from datetime import date
from decimal import Decimal
from typing import Any, Final

from django.contrib.postgres.search import TrigramSimilarity, TrigramWordSimilarity
from django.db import transaction
from django.db.models import Case, IntegerField, Q, Sum, Value, When

from apps.core import events
from apps.core.errors import NotFound, ValidationFailed
from apps.core.localtime import local_today
from apps.core.models import ContentStatus
from apps.nutrition import calculations, projection, search, selectors
from apps.nutrition.constants import nutrition_constants
from apps.nutrition.models import DailySummary, Dish, FavoriteDish, Food, NutritionTarget, WaterEntry

MATCH_THRESHOLD: Final = 0.45
# Un plat du pays de l'utilisateur l'emporte s'il est presque aussi proche que le meilleur résultat.
LOCAL_PREFERENCE_MARGIN: Final = 0.05
# Fiches examinées, des plus proches aux moins proches, pour en trouver une qui contient le libellé.
CANDIDATE_POOL: Final = 40


# ───────────────────────── Objectifs ─────────────────────────


@transaction.atomic
def recompute_targets(*, user: Any, valid_from: date | None = None) -> NutritionTarget:
    profile = user.profile
    day = valid_from or local_today(user)
    constants = nutrition_constants()
    body = calculations.BodyInput(
        sex=profile.sex,
        birth_date=profile.birth_date,
        height_cm=float(profile.height_cm),
        weight_kg=float(profile.current_weight_kg),
        target_weight_kg=float(profile.target_weight_kg),
        goals=list(profile.goals),
    )
    result = calculations.compute_targets(body, today=day, c=constants)
    computed_from = {
        "sex": body.sex,
        "age": calculations.age_on(body.birth_date, day),
        "height_cm": body.height_cm,
        "weight_kg": body.weight_kg,
        "goals": list(body.goals),
        "primary_goal": result.primary_goal,
        "constants": asdict(constants),
    }
    target, _ = NutritionTarget.objects.update_or_create(
        user=user,
        valid_from=day,
        defaults={
            "bmr_kcal": result.bmr_kcal,
            "tdee_kcal": result.tdee_kcal,
            "base_kcal": result.base_kcal,
            "protein_g": result.protein_g,
            "carbs_g": result.carbs_g,
            "fat_g": result.fat_g,
            "fiber_g": result.fiber_g,
            "salt_max_g": result.salt_max_g,
            "water_ml": result.water_ml,
            "warning": result.warning or "",
            "computed_from": computed_from,
        },
    )
    if DailySummary.objects.filter(user=user, date=day).exists():
        recompute_day(user=user, day=day)
    return target


# ───────────────────────── Projection du jour ─────────────────────────


def _water_ml(user: Any, day: date) -> int:
    total = WaterEntry.objects.filter(user=user, date=day).aggregate(total=Sum("amount_ml"))["total"] or 0
    return max(int(total), 0)


def _grams(value: Any) -> Decimal:
    """Grammes à un décimale, en Decimal comme le champ : l'objet renvoyé a les mêmes types qu'en base."""
    return Decimal(str(calculations.round_1(float(value))))


@transaction.atomic
def recompute_day(*, user: Any, day: date) -> DailySummary:
    """Recalcule entièrement et de façon idempotente le résumé d'un jour à partir des données brutes."""
    constants = nutrition_constants()
    target = selectors.target_on(user=user, day=day)
    values = projection.collect(user, day)
    values["water_ml"] = _water_ml(user, day)

    base_kcal = target.base_kcal if target else 0
    tdee_kcal = target.tdee_kcal if target else 0
    burned = values.get("burned_kcal")
    active_minutes = int(values.get("active_minutes", 0))
    adjust = bool(getattr(user.profile, "activity_adjustment", True))
    meals_count = int(values.get("meals_count", 0))

    defaults: dict[str, Any] = {
        "base_kcal": base_kcal,
        "target_kcal": calculations.activity_adjusted_kcal(
            base_kcal=base_kcal, tdee_kcal=tdee_kcal, burned_kcal=burned, enabled=adjust, c=constants
        ),
        "target_protein_g": target.protein_g if target else 0,
        "target_carbs_g": target.carbs_g if target else 0,
        "target_fat_g": target.fat_g if target else 0,
        "target_fiber_g": target.fiber_g if target else 0,
        "target_salt_max_g": target.salt_max_g if target else Decimal(0),
        "target_water_ml": calculations.adjusted_water_ml(
            base_water_ml=target.water_ml, active_minutes=active_minutes, c=constants
        )
        if target
        else 0,
        "consumed_kcal": calculations.round_int(float(values.get("consumed_kcal", 0))),
        "protein_g": _grams(values.get("protein_g", 0)),
        "carbs_g": _grams(values.get("carbs_g", 0)),
        "fat_g": _grams(values.get("fat_g", 0)),
        "fiber_g": _grams(values.get("fiber_g", 0)),
        "salt_g": Decimal(str(round(float(values.get("salt_g", 0)), 2))),
        "sugars_g": _grams(values.get("sugars_g", 0)),
        "water_ml": values["water_ml"],
        "burned_kcal": burned,
        "active_kcal": int(values.get("active_kcal", 0)),
        "steps": int(values.get("steps", 0)),
        "distance_m": int(values.get("distance_m", 0)),
        "active_minutes": active_minutes,
        "workouts_completed": int(values.get("workouts_completed", 0)),
        "weight_logged": bool(values.get("weight_logged", False)),
        "meals_count": meals_count,
        "is_complete": meals_count >= calculations.MEALS_FOR_COMPLETE_DAY,
    }
    summary, _ = DailySummary.objects.update_or_create(user=user, date=day, defaults=defaults)
    events.publish(events.DayRecomputed(user_id=user.pk, day=day))
    return summary


def resolve_day(*, user: Any, day: date | None) -> date:
    """Journée locale demandée (défaut : aujourd'hui). Une date future est refusée."""
    today = local_today(user)
    if day is None:
        return today
    if day > today:
        raise ValidationFailed(errors={"date": [{"code": "future_date", "message": "date in the future"}]})
    return day


# ───────────────────────── Eau ─────────────────────────


@transaction.atomic
def add_water(*, user: Any, amount_ml: int, day: date | None = None) -> DailySummary:
    if amount_ml == 0:
        raise ValidationFailed(errors={"amount_ml": [{"code": "invalid", "message": "must not be 0"}]})
    day = resolve_day(user=user, day=day)
    if amount_ml < 0 and _water_ml(user, day) + amount_ml < 0:
        raise ValidationFailed(errors={"amount_ml": [{"code": "below_zero", "message": "cannot go below 0"}]})
    entry = WaterEntry.objects.create(user=user, date=day, amount_ml=amount_ml)
    summary = recompute_day(user=user, day=day)
    events.publish(events.WaterLogged(user_id=user.pk, entry_id=entry.pk, day=day))
    return summary


# ───────────────────────── Favoris ─────────────────────────


def _published_dish(dish_id: Any) -> Dish:
    dish = Dish.objects.filter(pk=dish_id, status=ContentStatus.PUBLISHED).first()
    if dish is None:
        raise NotFound()
    return dish


def favorite_dish(*, user: Any, dish_id: Any) -> None:
    FavoriteDish.objects.get_or_create(user=user, dish=_published_dish(dish_id))


def unfavorite_dish(*, user: Any, dish_id: Any) -> None:
    FavoriteDish.objects.filter(user=user, dish=_published_dish(dish_id)).delete()


# ───────────────────────── Catalogue ─────────────────────────


@transaction.atomic
def save_food(*, food: Food) -> Food:
    food.search_text = search.search_text(food.name, food.aliases)
    food.save()
    return food


@transaction.atomic
def refresh_dish(*, dish: Dish) -> Dish:
    """
    Texte de recherche et nutriments pour 100 g SERVIS, recalculés depuis la composition.

    La composition est celle d'UNE portion standard : ses nutriments rapportés au poids servi
    (`standard_portion_g`). Une recette en grammes crus perd du poids à la cuisson (eau évaporée,
    friture) : diviser par la somme des ingrédients sous-estimerait le plat. Sans portion, la somme.
    """
    components = list(dish.components.select_related("food"))
    parts = [
        calculations.scale_nutrients({k: getattr(c.food, k) for k in calculations.NUTRIENT_KEYS}, c.grams)
        for c in components
    ]
    served = float(dish.standard_portion_g or 0) or float(sum((c.grams for c in components), Decimal(0)))
    dish.nutrients_per_100g = calculations.per_100g(calculations.sum_nutrients(parts), served)
    dish.search_text = search.search_text(dish.name, dish.aliases)
    dish.save(update_fields=["nutrients_per_100g", "search_text", "updated_at"])
    return dish


def _exact(term: str) -> Q:
    """Un nom ou un autre nom identique au terme, dans un texte de recherche « nom | alias | … »."""
    return (
        Q(search_text=term)
        | Q(search_text__startswith=f"{term} | ")
        | Q(search_text__endswith=f" | {term}")
        | Q(search_text__contains=f" | {term} | ")
    )


def _ranked(queryset: Any, term: str) -> Any:
    # Nom identique d'abord, puis la similarité de mot, puis celle du texte entier : à mots égaux,
    # le nom le plus court l'emporte (« riz » : le riz blanc, pas le riz cantonnais au poisson).
    return queryset.annotate(
        similarity=TrigramWordSimilarity(term, "search_text"),
        whole=TrigramSimilarity("search_text", term),
        exact=Case(When(_exact(term), then=Value(1)), default=Value(0), output_field=IntegerField()),
    ).order_by("-exact", "-similarity", "-whole", "id")


def food_by_name(*, label: str) -> Food | None:
    """Aliment publié dont un nom est exactement le libellé (sans accents ni casse)."""
    term = search.normalize(label)
    if not term:
        return None
    return Food.objects.filter(_exact(term), status=ContentStatus.PUBLISHED).order_by("id").first()


def match_food(*, label: str, threshold: float = MATCH_THRESHOLD) -> Food | None:
    """
    Aliment publié correspondant à un libellé (noms et autres noms, sans accents), ou None.

    Un nom identique d'abord ; sinon le plus proche dont les noms contiennent TOUS les mots du
    libellé ; sinon l'aliment nommé dans le libellé (« morceau de poulet » : le poulet courant,
    pas le foie de poulet). Jamais un aliment qui ne fait que ressembler (« salsa » n'est pas du sel).
    """
    term = search.normalize(label)
    if not term:
        return None
    rows = _ranked(Food.objects.filter(status=ContentStatus.PUBLISHED), term).filter(similarity__gte=threshold)
    for food in rows[:CANDIDATE_POOL]:
        if food.exact or (search.covers(food.search_text, term) and search.headed_by(food.search_text, term)):
            return food  # type: ignore[no-any-return]
    words = term.split()
    for size in range(len(words) - 1, 0, -1):
        for start in range(len(words) - size + 1):
            named = food_by_name(label=" ".join(words[start : start + size]))
            if named is not None:
                return named
    return None


def dish_candidates(
    *, label: str, country: str | None, threshold: float = MATCH_THRESHOLD, limit: int = 5
) -> list[Any]:
    """
    Plats publiés correspondant à un libellé, le meilleur en tête (attributs `similarity`, `exact`).

    Un plat n'est candidat que si son nom est le libellé ou contient tous ses mots : « ramen » ne
    devient pas « Ramanonaka ». Un plat du pays de l'utilisateur passe devant s'il est presque aussi
    proche que le meilleur et pas moins exact : un plat étranger ne l'emporte que s'il est nettement
    plus proche, jamais parce que l'IA aurait deviné son origine.
    """
    term = search.normalize(label)
    if not term:
        return []
    queryset = _ranked(Dish.objects.filter(status=ContentStatus.PUBLISHED), term).filter(similarity__gte=threshold)
    rows: list[Any] = [d for d in queryset[:CANDIDATE_POOL] if d.exact or search.covers(d.search_text, term)][:limit]
    if country and rows:
        top = rows[0]
        floor = top.similarity - LOCAL_PREFERENCE_MARGIN
        local = [d for d in rows if d.country == country and d.exact >= top.exact and d.similarity >= floor]
        rows = local + [d for d in rows if d not in local]
    return rows


def match_dish(*, label: str, country: str | None, threshold: float = MATCH_THRESHOLD) -> Dish | None:
    rows = dish_candidates(label=label, country=country, threshold=threshold)
    return rows[0] if rows else None
