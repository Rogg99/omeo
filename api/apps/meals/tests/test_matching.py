"""Arrimage déterministe d'un scan aux fiches : les cas relevés au banc d'essai photo du 2026-12-31."""

from __future__ import annotations

from typing import Any

import pytest

from apps.core.models import ContentStatus
from apps.foodscan.schemas import ScanOutput
from apps.meals import matching
from apps.nutrition import services as nutrition
from apps.nutrition.models import Dish, DishComponent, Food

pytestmark = pytest.mark.django_db


def food(name: str, *aliases: str, kcal: float = 100) -> Food:
    return nutrition.save_food(
        food=Food(name={"fr": name}, aliases=list(aliases), kcal=kcal, status=ContentStatus.PUBLISHED)
    )


def dish(name: str, country: str, *parts: tuple[Food, int], aliases: tuple[str, ...] = ()) -> Dish:
    item = Dish.objects.create(
        name={"fr": name}, aliases=list(aliases), country=country, standard_portion_g=300, status="published"
    )
    for part, grams in parts:
        DishComponent.objects.create(dish=item, food=part, grams=grams)
    return nutrition.refresh_dish(dish=item)


def scan(*dishes: dict[str, Any], extras: tuple[dict[str, Any], ...] = ()) -> matching.Matched:
    output = ScanOutput.model_validate(
        {
            "contains_food": True,
            "dishes": [{"confidence": 0.9, **d} for d in dishes],
            "extras": [{"confidence": 0.9, **e} for e in extras],
        }
    )
    return matching.match_scan(output, country="CM", food_threshold=nutrition.MATCH_THRESHOLD)


def labels(result: matching.Matched) -> list[tuple[str, float]]:
    return [(i["label"], i["grams"]) for i in result.items]


@pytest.fixture
def catalog() -> dict[str, Any]:
    attieke = food("Attiéké", "attiéké")
    fish = food("Poisson braisé", "poisson")
    rice = food("Riz blanc cru", "riz")
    water = nutrition.save_food(
        food=Food(name={"fr": "Eau du robinet"}, aliases=["eau", "bouillon"], status=ContentStatus.PUBLISHED)
    )
    return {
        "attieke": attieke,
        "fish": fish,
        "rice": rice,
        "water": water,
        "attieke_poisson": dish("Attiéké poisson", "CI", (attieke, 250), (fish, 150), aliases=("attiéké",)),
        "vary": dish("Vary", "MG", (rice, 110), (water, 190), aliases=("riz",)),
        "poulet_dg": dish("Poulet DG", "CM", (food("Poulet", "poulet"), 200)),
        "riz_gras": dish("Riz gras", "CI", (rice, 100)),
        "ramanonaka": dish("Ramanonaka", "MG", (rice, 50)),
    }


class TestLookalikes:
    def test_a_dish_must_carry_every_word_of_the_label(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "ramen", "visible_components": ["bouillon"]})
        assert result.primary is None
        assert result.items == []  # le bouillon est de l'eau : rien à compter
        assert {"label": "ramen", "portion": "normale"} in result.unmatched

    def test_a_food_must_be_headed_by_the_label(self, catalog: dict[str, Any]) -> None:
        food("Chenille de bambou")
        food("Sel", "sel")
        result = scan({"label": "Riz gras"}, extras=({"label": "bambou"}, {"label": "salsa"}))
        assert [u["label"] for u in result.unmatched] == ["bambou", "salsa"]


class TestFoodOrDish:
    def test_a_food_of_that_name_beats_a_dish_that_adds_to_it(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "attiéké", "portion": "grande"})
        # L'attiéké de la fiche (250 g) en grande portion, sans le poisson de « Attiéké poisson ».
        assert labels(result) == [("Attiéké", 375.0)]
        assert result.primary is None

    def test_a_dish_that_adds_nothing_keeps_its_recipe(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "riz"})
        assert result.primary == catalog["vary"]
        assert labels(result) == [("Riz blanc cru", 110.0)]  # riz cru d'une assiette, sans l'eau de cuisson

    def test_an_unknown_dish_named_after_a_food_is_that_food(self, catalog: dict[str, Any]) -> None:
        food("Plantain bouilli", "plantain bouilli")
        result = scan({"label": "plantain bouilli"})
        assert labels(result) == [("Plantain bouilli", 250.0)]


class TestAlternatives:
    def test_a_generic_label_yields_to_a_named_alternative(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "sauté de poulet", "alternatives": [{"label": "Poulet DG", "confidence": 0.4}]})
        assert result.primary == catalog["poulet_dg"]

    def test_a_foreign_dish_never_comes_from_an_alternative(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "paella", "alternatives": [{"label": "riz gras", "confidence": 0.3}]})
        assert result.primary is None

    def test_an_alternative_naming_a_food_is_that_food(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "couscous de semoule", "portion": "grande", "alternatives": [{"label": "attiéké"}]})
        assert labels(result) == [("Attiéké", 375.0)]


class TestExtras:
    def test_an_extra_already_in_a_dish_is_not_counted_twice(self, catalog: dict[str, Any]) -> None:
        result = scan({"label": "Attiéké poisson"}, extras=({"label": "poisson braisé"},))
        assert labels(result) == [("Attiéké", 250.0), ("Poisson braisé", 150.0)]

    def test_an_extra_that_is_a_dish_takes_its_recipe(self, catalog: dict[str, Any]) -> None:
        dish("Koki", "CM", (food("Niébé"), 150))
        result = scan({"label": "Poulet DG"}, extras=({"label": "koki", "portion": "petite"},))
        assert labels(result)[-1] == ("Niébé", 90.0)
