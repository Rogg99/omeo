"""
Délai croissant après des échecs de connexion répétés (conventions-api.md : « 5 par minute, puis délai croissant »).

Au-delà de `FREE_ATTEMPTS` échecs consécutifs pour un même compte, chaque nouvel essai est bloqué pendant
30 s, puis 60 s, 120 s… jusqu'à 15 minutes. Un succès remet le compteur à zéro. La clé est une empreinte de l'email :
aucune adresse n'est stockée en clair dans Redis.

Le même mécanisme, avec `scope="mfa"` et l'identifiant de l'utilisateur, freine la recherche du code de
double authentification (docs/technique/securite-force-brute.md, F1). Ce compteur est distinct de celui du
mot de passe : une connexion réussie ne le remet pas à zéro.
"""

from __future__ import annotations

import hashlib
import time
from typing import Final

from django.core.cache import cache

from apps.core.errors import RateLimited

FREE_ATTEMPTS: Final = 5
BASE_DELAY_S: Final = 30
MAX_DELAY_S: Final = 15 * 60
WINDOW_S: Final = 24 * 3600


def _key(identifier: str, scope: str) -> str:
    return f"{scope}-fail:" + hashlib.sha256(identifier.strip().lower().encode()).hexdigest()[:32]


def delay_for(failures: int) -> int:
    """Délai imposé après `failures` échecs (module pur)."""
    if failures < FREE_ATTEMPTS:
        return 0
    return min(BASE_DELAY_S * 2 ** (failures - FREE_ATTEMPTS), MAX_DELAY_S)  # type: ignore[no-any-return]


def check(identifier: str, *, scope: str = "login") -> None:
    key = _key(identifier, scope)
    state = cache.get_many([key, key + ":at"])
    failures, last_failure = state.get(key), state.get(key + ":at")
    if not failures or last_failure is None:
        return
    remaining = int(last_failure + delay_for(int(failures)) - time.time())
    if remaining > 0:
        raise RateLimited(headers={"Retry-After": str(remaining)}, meta={"retry_after": remaining})


def record_failure(identifier: str, *, scope: str = "login") -> None:
    """Compte un échec avec `add` puis `incr`, atomiques dans Redis : des requêtes parallèles sont
    toutes comptées (securite-force-brute.md, F3)."""
    key = _key(identifier, scope)
    cache.add(key, 0, WINDOW_S)
    try:
        cache.incr(key)
    except ValueError:  # clé expirée entre add et incr
        cache.add(key, 1, WINDOW_S)
    cache.touch(key, WINDOW_S)
    cache.set(key + ":at", time.time(), WINDOW_S)


def reset(identifier: str, *, scope: str = "login") -> None:
    key = _key(identifier, scope)
    cache.delete_many([key, key + ":at"])
