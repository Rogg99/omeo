"""
Formats échangés par le moteur de scan (module pur, sans Django).

- `ScanOutput` : la réponse de l'IA, validée strictement. Tout ce qui sort du
  cadre fait échouer l'analyse en `provider_error` plutôt que d'être deviné.
- `DishHint` / `ConfusionHint` : ce que la base des avis validés injecte dans
  le prompt.

L'IA ne renvoie AUCUN nutriment ni AUCUNE masse : elle nomme les plats, leur
taille de portion et ce qu'elle y voit. Les grammes et les valeurs viennent
toujours des fiches (`nutrition.Dish`, `nutrition.Food`).
"""

from __future__ import annotations

import re
import unicodedata
from dataclasses import dataclass
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, field_validator

MAX_LABEL_LENGTH = 80


def normalize_key(value: str | None) -> str:
    """Clé stable d'un plat : « Ndolé aux crevettes » -> « ndole_aux_crevettes »."""
    if not value:
        return ""
    text = unicodedata.normalize("NFKD", value).encode("ascii", "ignore").decode("ascii").lower()
    text = re.sub(r"[^a-z0-9]+", "_", text).strip("_")
    return text[:MAX_LABEL_LENGTH]


def clean_label(value: str | None) -> str:
    """Libellé sûr à réinjecter dans un prompt : une ligne, sans balisage, longueur bornée."""
    if not value:
        return ""
    # « maf\x00e9 », « b\x0153uf » : un « \u00e9 », un « \u0153 » mal échappés par l'IA (octet de poids fort
    # devenu caractère de contrôle), réparés avant de retirer les caractères de contrôle.
    text = re.sub(r"([\x00-\x08])([0-9a-fA-F]{2})", lambda m: chr(ord(m.group(1)) * 256 + int(m.group(2), 16)), value)
    text = re.sub(r"[\x00-\x1f\x7f`{}<>\[\]]", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    return text[:MAX_LABEL_LENGTH]


class _Strict(BaseModel):
    model_config = ConfigDict(extra="ignore", str_strip_whitespace=True)


Portion = Literal["petite", "normale", "grande", "tres_grande"]
MAX_DISHES = 4
MAX_EXTRAS = 10
MAX_COMPONENTS = 15


class _Labelled(_Strict):
    @field_validator("label", check_fields=False)
    @classmethod
    def _clean(cls, value: str) -> str:
        return clean_label(value)


class ScanAlternative(_Labelled):
    label: str = Field(min_length=1, max_length=MAX_LABEL_LENGTH)
    key: str | None = None
    confidence: float = Field(default=0.0, ge=0, le=1)

    @field_validator("key")
    @classmethod
    def _normalize_key(cls, value: str | None) -> str | None:
        return normalize_key(value) or None


class ScanDish(_Labelled):
    """Un plat reconnu : son nom, sa taille de portion et ce qu'on y voit, jamais de grammes."""

    label: str = Field(min_length=1, max_length=MAX_LABEL_LENGTH)
    # Clé d'une fiche connue quand le plat en fait partie, sinon null.
    key: str | None = Field(default=None, max_length=MAX_LABEL_LENGTH)
    portion: Portion = "normale"
    confidence: float = Field(default=0.0, ge=0, le=1)
    # Ingrédients visibles : servent à choisir la bonne variante, pas à peser.
    visible_components: list[str] = Field(default_factory=list, max_length=MAX_COMPONENTS)
    alternatives: list[ScanAlternative] = Field(default_factory=list, max_length=3)

    @field_validator("key")
    @classmethod
    def _normalize_key(cls, value: str | None) -> str | None:
        return normalize_key(value) or None

    @field_validator("visible_components")
    @classmethod
    def _clean_components(cls, value: list[str]) -> list[str]:
        return [c for c in (clean_label(v) for v in value) if c]


class ScanExtra(_Labelled):
    """Un aliment à part du plat (pain, boisson, fruit), avec sa taille de portion."""

    label: str = Field(min_length=1, max_length=MAX_LABEL_LENGTH)
    portion: Portion = "normale"
    confidence: float = Field(default=0.5, ge=0, le=1)


class ScanOutput(_Strict):
    """
    Ce que l'IA reconnaît, sans aucune masse ni origine : les grammes sont
    calculés de façon déterministe à partir des fiches (`meals.matching`).
    """

    contains_food: bool
    image_quality: Literal["ok", "blurry"] = "ok"
    # Du plus présent au moins présent : le premier domine l'assiette.
    dishes: list[ScanDish] = Field(default_factory=list, max_length=MAX_DISHES)
    extras: list[ScanExtra] = Field(default_factory=list, max_length=MAX_EXTRAS)
    # Une règle de confusion apprise a-t-elle fait changer d'avis ? (traçabilité)
    applied_rules: list[str] = Field(default_factory=list, max_length=20)

    @property
    def primary(self) -> ScanDish | None:
        return self.dishes[0] if self.dishes else None

    @property
    def dish_label(self) -> str | None:
        return self.primary.label if self.primary else None

    @property
    def dish_key(self) -> str | None:
        return self.primary.key if self.primary else None

    @property
    def confidence(self) -> float:
        """Certitude sur le plat principal ; sans plat, sur l'aliment le plus sûr."""
        if self.primary:
            return self.primary.confidence
        return max((e.confidence for e in self.extras), default=0.0)

    @property
    def is_empty(self) -> bool:
        return not self.dishes and not self.extras


@dataclass(frozen=True, slots=True)
class DishHint:
    """Fiche d'un plat local, rédigée ou validée par l'équipe."""

    key: str
    name: str
    visual_description: str
    distinguishing_tips: str = ""
    aliases: tuple[str, ...] = ()
    scope: Literal["country", "region"] = "country"


@dataclass(frozen=True, slots=True)
class ConfusionHint:
    """Erreur déjà corrigée par plusieurs utilisateurs, puis validée."""

    predicted_key: str
    predicted_label: str
    correct_key: str
    correct_label: str
    support: int
    hint: str = ""
