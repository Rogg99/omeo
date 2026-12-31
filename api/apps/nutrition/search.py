"""Normalisation des noms pour la recherche (minuscules, sans accents) : alimente `search_text` et les requêtes."""

from __future__ import annotations

import re
import unicodedata
from collections.abc import Iterable, Mapping
from typing import Final

_SPACES: Final = re.compile(r"\s+")


def normalize(text: str) -> str:
    decomposed = unicodedata.normalize("NFKD", text)
    stripped = "".join(ch for ch in decomposed if not unicodedata.combining(ch))
    return _SPACES.sub(" ", stripped.casefold()).strip()


def search_text(names: Mapping[str, str], aliases: Iterable[str]) -> str:
    """Tous les noms traduits et autres noms, normalisés, séparés par « | »."""
    values = [*names.values(), *aliases]
    return " | ".join(dict.fromkeys(normalize(v) for v in values if v))


# Mots sans contenu : « morceau de poulet » demande « morceau » et « poulet », pas « de ».
STOPWORDS: Final = frozenset(
    {"a", "au", "aux", "avec", "d", "de", "des", "du", "en", "et", "l", "la", "le", "les", "sur"}
)
_WORD = re.compile(r"[a-z0-9]+")


def _stem(word: str) -> str:
    return word[:-1] if len(word) > 3 and word[-1] in "sx" else word  # pluriel simple : « tomates », « gâteaux »


def significant_words(text: str) -> set[str]:
    return {_stem(w) for w in _WORD.findall(normalize(text)) if w not in STOPWORDS}


def _head(text: str) -> str | None:
    words = [_stem(w) for w in _WORD.findall(normalize(text)) if w not in STOPWORDS]
    return words[0] if words else None


def headed_by(text: str, label: str) -> bool:
    """Un des noms du texte commence par le mot de tête du libellé : « bambou » n'est pas « chenille de bambou »."""
    head = _head(label)
    return head is not None and any(_head(name) == head for name in text.split(" | "))


def covers(text: str, label: str) -> bool:
    """Tous les mots significatifs du libellé figurent dans le texte (noms et autres noms d'une fiche)."""
    needed = significant_words(label)
    return bool(needed) and needed <= significant_words(text)
