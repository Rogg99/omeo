"""
Arrimage déterministe d'un scan aux fiches du catalogue.

L'IA reconnaît (plats, taille de portion, ingrédients visibles, aliments à
part) ; ce module calcule. À scan identique, résultat identique :

1. Plat : les fiches proches du libellé, celles du pays de l'utilisateur en
   tête sauf si une fiche d'ailleurs est nettement plus proche
   (`nutrition.dish_candidates`). L'origine d'un plat étranger est celle de sa
   fiche, jamais une supposition de l'IA.
2. Variante : parmi les fiches presque aussi proches que la meilleure, celle
   dont la composition recouvre le plus d'ingrédients vus.
3. Grammes : composition de la fiche × facteur de portion (sans l'eau de
   cuisson, inerte). La fiche fait foi : rien ne s'y ajoute. Un plat introuvable
   garde ses ingrédients vus, au forfait.
4. Aliment à part : portion par défaut de l'aliment × facteur de portion.

Ce qui ne se retrouve pas part dans `unmatched`, pour que l'utilisateur corrige.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from decimal import Decimal
from typing import Any, Final

from apps.core import settings_store
from apps.core.i18n import resolve
from apps.foodscan.schemas import ScanDish, ScanExtra, ScanOutput
from apps.nutrition import services as nutrition
from apps.nutrition.calculations import NUTRIENT_KEYS
from apps.nutrition.models import Dish, Food
from apps.nutrition.search import normalize

PORTION_FACTORS: Final = {"petite": 0.6, "normale": 1.0, "grande": 1.5, "tres_grande": 2.0}
# Deux fiches à moins de cet écart de similarité sont des variantes : la composition départage.
VARIANT_MARGIN: Final = 0.1
# Ingrédient vu d'un plat introuvable, pour une portion normale.
ADDED_COMPONENT_G: Final = 30
# Aliment sans portion par défaut renseignée.
FALLBACK_PORTION_G: Final = 100
# Aliment servi comme plat (« attiéké », « boule de manioc ») sans portion par défaut renseignée.
MAIN_FOOD_PORTION_G: Final = 250
# Part du poids au-delà de laquelle ce qu'une fiche ajoute à un aliment en fait un autre plat.
SIGNIFICANT_SHARE: Final = Decimal("0.2")


@dataclass(slots=True)
class Matched:
    items: list[dict[str, Any]] = field(default_factory=list)
    unmatched: list[dict[str, Any]] = field(default_factory=list)
    dishes: list[dict[str, Any]] = field(default_factory=list)  # détail par plat, pour la traçabilité
    primary: Dish | None = None


def portion_factor(portion: str) -> Decimal:
    factors = {**PORTION_FACTORS, **(settings_store.get("meals.portion_factors", {}) or {})}
    return Decimal(str(factors.get(portion, 1.0)))


def _grams(value: Decimal) -> Decimal:
    return value.quantize(Decimal("0.1"))


def _named_after(dish: Dish, label: str) -> bool:
    """Le libellé est le nom propre du plat (dans une langue), pas un de ses autres noms."""
    term = normalize(label)
    return any(normalize(name) == term for name in (dish.name or {}).values())


def _added_to(dish: Dish, food: Food) -> Decimal | None:
    """Grammes de l'aliment dans la fiche si elle lui ajoute d'autres aliments significatifs, sinon None."""
    own, other = Decimal(0), Decimal(0)
    for component in dish.components.select_related("food"):
        if component.food_id == food.pk:
            own += component.grams
        elif not _is_inert(component.food):
            other += component.grams
    return own if own and other > (own + other) * SIGNIFICANT_SHARE else None


def _is_inert(food: Food) -> bool:
    return all(not getattr(food, key) for key in NUTRIENT_KEYS)


def _payload(food: Food, grams: Decimal, confidence: float | None, *, estimated: bool = False) -> dict[str, Any]:
    payload: dict[str, Any] = {"food_id": str(food.pk), "label": resolve(food.name), "grams": float(_grams(grams))}
    if confidence is not None:
        payload["confidence"] = round(confidence, 2)
    if estimated:
        payload["estimated"] = True
    return payload


class _Matcher:
    def __init__(self, *, country: str | None, food_threshold: float) -> None:
        self.country = country
        self.food_threshold = food_threshold
        self._foods: dict[str, Food | None] = {}

    def food(self, label: str) -> Food | None:
        key = label.casefold()
        if key not in self._foods:
            self._foods[key] = nutrition.match_food(label=label, threshold=self.food_threshold)
        return self._foods[key]

    def pick_dish(self, scanned: ScanDish, seen: set[Any]) -> Dish | None:
        candidates = nutrition.dish_candidates(label=scanned.label, country=self.country)
        if not any(d.exact for d in candidates) and nutrition.food_by_name(label=scanned.label) is None:
            candidates = self.named_alternative(scanned, candidates) or candidates
        if not candidates:
            return None
        best: Dish = candidates[0]
        near: list[Dish] = [
            d
            for d in candidates
            if d.exact == best.exact and d.similarity >= best.similarity - VARIANT_MARGIN  # type: ignore[attr-defined]
        ]
        if len(near) == 1 or not seen:
            return best
        # Tri stable : à recouvrement égal, l'ordre de `dish_candidates` (pays d'abord) tient.
        overlap = {d.pk: len(seen & {c.food_id for c in d.components.all()}) for d in near}
        return sorted(near, key=lambda d: -overlap[d.pk])[0]

    def named_alternative(self, scanned: ScanDish, candidates: list[Any]) -> list[Any]:
        """
        Fiches portant exactement le nom d'une alternative, quand le libellé n'en nomme aucune.

        « wat » ne nomme aucune fiche, son alternative « tibs » si : l'IA a mis le nom précis en second.
        Un libellé sans aucune fiche (« sauté de poulet », « paella ») ne cède qu'à un plat du pays :
        une paella n'est pas un riz gras parce que l'IA les a rapprochés.
        """
        for alternative in scanned.alternatives:
            named = [
                d
                for d in nutrition.dish_candidates(label=alternative.label, country=self.country)
                if d.exact and (candidates or d.country == self.country)
            ]
            if named:
                return named
        return []

    def named_food_alternative(self, scanned: ScanDish) -> Food | None:
        for alternative in scanned.alternatives:
            food = nutrition.food_by_name(label=alternative.label)
            if food is not None:
                return food
        return None

    def dish(self, scanned: ScanDish, result: Matched) -> Dish | None:
        factor = portion_factor(scanned.portion)
        seen_foods: list[Food] = []
        for label in scanned.visible_components:
            found = self.food(label)
            if found is None:
                result.unmatched.append({"label": label, "dish": scanned.label})
            elif found not in seen_foods:
                seen_foods.append(found)
        seen_ids = {f.pk for f in seen_foods}
        dish = self.pick_dish(scanned, seen_ids)
        trace: dict[str, Any] = {"label": scanned.label, "portion": scanned.portion, "factor": float(factor)}
        named = nutrition.food_by_name(label=scanned.label)
        base: Decimal | None = None
        if named is not None and dish is not None and not _named_after(dish, scanned.label):
            # « attiéké » : l'aliment de ce nom, pas le plat « Attiéké poisson » qui l'a en autre nom et y
            # ajoute du poisson. Sa quantité dans la fiche donne la portion. « riz » garde la fiche « Vary »
            # (riz et eau de cuisson) : elle n'ajoute rien, et dit combien de riz cru fait une assiette.
            # Si l'IA a vu ce que la fiche ajoute (le poisson), c'est bien le plat.
            added = {c.food_id for c in dish.components.all()} - {named.pk}
            base = None if added & seen_ids else _added_to(dish, named)
            if base is not None:
                dish = None
        if dish is None:
            # Pas de fiche : « boule de manioc » est un aliment, servi comme plat. Une alternative qui nomme
            # exactement un aliment passe avant une ressemblance (« couscous de semoule », alternative
            # « attiéké ») : un aliment n'a pas d'origine, aucun plat étranger ne s'impose ainsi.
            as_food = named or self.named_food_alternative(scanned) or self.food(scanned.label)
            if as_food is not None:
                base = base or Decimal(str(as_food.default_portion_g or MAIN_FOOD_PORTION_G))
                result.items.append(_payload(as_food, base * factor, scanned.confidence, estimated=True))
                result.dishes.append({**trace, "dish_id": None, "food_id": str(as_food.pk)})
                return None
            # Plat inconnu : ses ingrédients vus, au forfait, valent mieux qu'un repas à 0.
            result.unmatched.append({"label": scanned.label, "portion": scanned.portion})
            for food in seen_foods:
                if _is_inert(food):
                    continue  # « bouillon » : de l'eau, rien à compter
                result.items.append(_payload(food, ADDED_COMPONENT_G * factor, scanned.confidence, estimated=True))
            result.dishes.append({**trace, "dish_id": None})
            return None
        # Fiche retrouvée : elle fait foi. Les ingrédients vus ont servi à choisir la variante, rien n'est ajouté
        # (un « vu » imprécis, comme « peau » ou « épices », tomberait sur un aliment au hasard).
        self.add_dish(dish, scanned, factor, result, trace=trace)
        return dish

    def add_dish(
        self,
        dish: Dish,
        scanned: ScanDish | ScanExtra,
        factor: Decimal,
        result: Matched,
        *,
        trace: dict[str, Any] | None = None,
    ) -> None:
        """Composition de la fiche × facteur de portion, sans l'eau de cuisson."""
        for component in dish.components.select_related("food"):
            if _is_inert(component.food):
                continue  # eau de cuisson : aucun nutriment, une ligne inutile pour l'utilisateur
            result.items.append(_payload(component.food, component.grams * factor, scanned.confidence))
        trace = trace or {"label": scanned.label, "portion": scanned.portion, "factor": float(factor), "extra": True}
        result.dishes.append(
            {
                **trace,
                "dish_id": str(dish.pk),
                "country": dish.country,
                "foreign": bool(self.country and dish.country and dish.country != self.country),
            }
        )

    def side_food(self, scanned: ScanExtra, result: Matched, *, skip: set[str] = frozenset()) -> None:  # type: ignore[assignment]
        food = self.food(scanned.label)
        if food is not None and str(food.pk) in skip:
            return
        if food is None:
            # « koki », « salade de crudités » servis à côté : pas un aliment, un plat de ce nom.
            named = [d for d in nutrition.dish_candidates(label=scanned.label, country=self.country) if d.exact]
            if named:
                self.add_dish(named[0], scanned, portion_factor(scanned.portion), result)
                return
            result.unmatched.append({"label": scanned.label, "portion": scanned.portion})
            return
        base = Decimal(str(food.default_portion_g or FALLBACK_PORTION_G))
        result.items.append(_payload(food, base * portion_factor(scanned.portion), scanned.confidence))


def match_scan(output: ScanOutput, *, country: str | None, food_threshold: float) -> Matched:
    """Items en grammes, plats retrouvés et libellés introuvables pour un scan."""
    matcher = _Matcher(country=country, food_threshold=food_threshold)
    result = Matched()
    for index, scanned in enumerate(output.dishes):
        dish = matcher.dish(scanned, result)
        if index == 0:
            result.primary = dish  # la fiche du plat qui domine l'assiette, s'il est retrouvé
    # Un extra déjà dans la composition d'un plat retrouvé (les carottes du thiéboudienne) y est compté.
    in_dishes = {item["food_id"] for item in result.items if not item.get("estimated")}
    for side in output.extras:
        matcher.side_food(side, result, skip=in_dishes)
    return result
