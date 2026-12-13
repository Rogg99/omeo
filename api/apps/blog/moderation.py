"""Filtre automatique des commentaires (module pur, sans ORM) : mots interdits, liens, spam évident."""

from __future__ import annotations

import re
import unicodedata
from collections.abc import Iterable
from typing import Final

LINK: Final = re.compile(r"(https?://|www\.|\b[\w-]+\.(com|net|org|io|xyz|ru|top|shop|info)\b)", re.IGNORECASE)
REPEATED: Final = re.compile(r"(.)\1{9,}")  # « !!!!!!!!!! », « aaaaaaaaaa »
MAX_NEWLINES: Final = re.compile(r"\n{3,}")


def normalize_body(body: str) -> str:
    """Texte brut nettoyé : espaces de bord retirés, deux lignes vides au plus, caractères de contrôle supprimés."""
    cleaned = "".join(c for c in body if c in "\n\t" or unicodedata.category(c)[0] != "C")
    return MAX_NEWLINES.sub("\n\n", cleaned.replace("\r\n", "\n")).strip()


def _fold(text: str) -> str:
    return "".join(c for c in unicodedata.normalize("NFKD", text.lower()) if not unicodedata.combining(c))


def review(body: str, *, banned_words: Iterable[str]) -> str | None:
    """Motif de mise en attente (`banned_word`, `link`, `spam`), ou None si le commentaire peut paraître."""
    folded = _fold(body)
    words = set(re.findall(r"\w+", folded))
    for banned in banned_words:
        term = _fold(banned.strip())
        if term and ((" " in term and term in folded) or term in words):
            return "banned_word"
    if LINK.search(body):
        return "link"
    letters = [c for c in body if c.isalpha()]
    if REPEATED.search(body) or (len(letters) >= 20 and sum(c.isupper() for c in letters) / len(letters) > 0.8):
        return "spam"
    return None
