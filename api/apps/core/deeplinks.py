"""Liens profonds que l'app sait ouvrir : liste fermée, seule autorisée dans les contenus choisis par l'équipe."""

from __future__ import annotations

from typing import Final

# Chemins de l'app mobile (go_router). Toute autre valeur est refusée par l'admin.
APP_DEEPLINKS: Final[tuple[str, ...]] = (
    "omeo://home",
    "omeo://journal",
    "omeo://meals/camera",
    "omeo://meals/catalog",
    "omeo://progress",
    "omeo://progress/weight",
    "omeo://programs",
    "omeo://challenges",
    "omeo://recipes",
    "omeo://training",
    "omeo://sport",
    "omeo://rewards",
    "omeo://referral",
    "omeo://plus",
    "omeo://subscription",
    "omeo://weekly-card",
    "omeo://year-review",
    "omeo://help",
    "omeo://blog",
    "omeo://profile",
)
