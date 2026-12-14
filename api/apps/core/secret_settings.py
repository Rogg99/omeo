"""
Réglages secrets (clés d'API des fournisseurs) saisis dans l'admin.

Ils sont stockés chiffrés (Fernet, `apps.core.crypto`) dans `Setting`, ne sont jamais renvoyés par l'API ni écrits
dans le journal d'audit : l'admin ne voit que `<nom>_set` (booléen) et `<nom>_hint` (4 derniers caractères).
"""

from __future__ import annotations

from typing import Any, Final

from apps.core import crypto, settings_store
from apps.core.models import Setting

SECRET_KEYS: Final = frozenset({"ai.unsplash_access_key"})  # clés des fournisseurs IA : apps.core.integrations
MIN_LENGTH: Final = 10
MAX_LENGTH: Final = 300
MASK: Final = "***"


def is_secret(key: str) -> bool:
    return key in SECRET_KEYS


def read(key: str) -> str:
    """Valeur en clair, ou "" si absente ou illisible (clé de chiffrement changée)."""
    token = settings_store.get(key, "")
    if not isinstance(token, str) or not token:
        return ""
    try:
        return crypto.decrypt(token)
    except ValueError:
        return ""


def write(key: str, value: str | None, *, updated_by_id: Any = None) -> None:
    """Enregistre la valeur chiffrée ; None ou "" l'efface."""
    if not value:
        Setting.objects.filter(key=key).delete()
        settings_store.invalidate()
        return
    settings_store.set_value(key, crypto.encrypt(value), updated_by_id=updated_by_id)


def validate(value: Any) -> str | None:
    """Valeur reçue de l'admin, nettoyée. Lève ValueError si elle est invalide."""
    if value is None:
        return None
    if not isinstance(value, str):
        raise ValueError("must be a string or null")
    cleaned = value.strip()
    if cleaned and not (MIN_LENGTH <= len(cleaned) <= MAX_LENGTH and cleaned.isprintable() and " " not in cleaned):
        raise ValueError(f"{MIN_LENGTH}..{MAX_LENGTH} printable characters, no spaces")
    return cleaned or None


def public_view(key: str) -> dict[str, Any]:
    """Ce que l'admin peut voir : présence et 4 derniers caractères."""
    name = key.partition(".")[2]
    value = read(key)
    return {f"{name}_set": bool(value), f"{name}_hint": f"…{value[-4:]}" if value else None}
