"""
Fournisseurs externes configurés depuis l'admin (table `IntegrationProvider`) : paiement web et IA.

Rien n'est figé dans le code ni dans l'environnement :
- paiement web : UN seul agrégateur actif à la fois (Stripe ou Chariow). Tant qu'il n'est pas complètement
  configuré, aucun paiement web n'est proposé (boutons masqués sur le site) ;
- IA : tous les fournisseurs actifs et complets, essayés par priorité croissante (OpenRouter, puis RodiumAI…).

Les secrets sont chiffrés au repos (Fernet) et ne sortent jamais en clair : l'admin ne voit que « défini » et les
4 derniers caractères.
"""

from __future__ import annotations

import json
from dataclasses import dataclass, field
from typing import Any, Final

from django.core.cache import cache
from django.db import transaction

from apps.core import crypto
from apps.core.models import IntegrationKind, IntegrationProvider


@dataclass(frozen=True, slots=True)
class ProviderSpec:
    kind: str
    code: str
    label: str
    secrets: tuple[str, ...]
    required_secrets: tuple[str, ...]
    config: tuple[str, ...] = ()
    required_config: tuple[str, ...] = ()
    defaults: dict[str, Any] = field(default_factory=dict)
    default_priority: int = 100


AI_MODEL_FIELDS: Final = ("vision_model", "text_model", "translation_model")

SPECS: Final[tuple[ProviderSpec, ...]] = (
    ProviderSpec(
        kind=IntegrationKind.PAYMENT,
        code="chariow",
        label="Chariow",
        secrets=("secret_key", "webhook_secret"),
        required_secrets=("secret_key", "webhook_secret"),
        default_priority=1,
    ),
    ProviderSpec(
        kind=IntegrationKind.PAYMENT,
        code="stripe",
        label="Stripe",
        secrets=("secret_key", "webhook_secret"),
        required_secrets=("secret_key", "webhook_secret"),
        default_priority=2,
    ),
    ProviderSpec(
        kind=IntegrationKind.AI,
        code="openrouter",
        label="OpenRouter",
        secrets=("api_key",),
        required_secrets=("api_key",),
        config=("base_url", *AI_MODEL_FIELDS),
        required_config=("base_url",),
        defaults={"base_url": "https://openrouter.ai/api/v1"},
        default_priority=1,
    ),
    ProviderSpec(
        kind=IntegrationKind.AI,
        code="rodiumai",
        label="RodiumAI",
        secrets=("api_key",),
        required_secrets=("api_key",),
        config=("base_url", *AI_MODEL_FIELDS),
        required_config=("base_url",),  # API compatible OpenAI : URL fournie par RodiumAI
        default_priority=2,
    ),
)
_BY_KEY: Final = {(spec.kind, spec.code): spec for spec in SPECS}
_CACHE_KEY: Final = "integrations:v1"
_CACHE_TTL_S: Final = 300


def spec_for(kind: str, code: str) -> ProviderSpec | None:
    return _BY_KEY.get((kind, code))


@dataclass(frozen=True, slots=True)
class ActiveProvider:
    """Fournisseur résolu (secrets déchiffrés) : ne jamais le journaliser ni le renvoyer."""

    kind: str
    code: str
    priority: int
    config: dict[str, Any]
    secrets: dict[str, str]

    def secret(self, name: str) -> str:
        return self.secrets.get(name, "")


def _decrypt(token: str) -> dict[str, str]:
    if not token:
        return {}
    try:
        data = json.loads(crypto.decrypt(token))
    except ValueError:
        return {}
    return {str(k): str(v) for k, v in data.items() if v}


def _encrypt(values: dict[str, str]) -> str:
    clean = {k: v for k, v in values.items() if v}
    return crypto.encrypt(json.dumps(clean)) if clean else ""


def _resolved(row: IntegrationProvider) -> ActiveProvider | None:
    spec = spec_for(row.kind, row.code)
    if spec is None:
        return None
    return ActiveProvider(
        kind=row.kind,
        code=row.code,
        priority=row.priority,
        config={**spec.defaults, **{k: v for k, v in (row.config or {}).items() if v not in (None, "")}},
        secrets=_decrypt(row.secrets),
    )


def is_complete(provider: ActiveProvider) -> bool:
    spec = spec_for(provider.kind, provider.code)
    if spec is None:
        return False
    return all(provider.secret(n) for n in spec.required_secrets) and all(
        provider.config.get(n) for n in spec.required_config
    )


def invalidate() -> None:
    cache.delete(_CACHE_KEY)


def _enabled() -> list[ActiveProvider]:
    """Fournisseurs actifs ET complets, triés par priorité. Mis en cache chiffré (secrets jamais en clair)."""
    rows = cache.get(_CACHE_KEY)
    if rows is None:
        rows = list(
            IntegrationProvider.objects.filter(enabled=True)
            .order_by("priority", "code")
            .values("kind", "code", "priority", "config", "secrets")
        )
        cache.set(_CACHE_KEY, rows, _CACHE_TTL_S)
    out = []
    for values in rows:
        provider = _resolved(IntegrationProvider(**values))
        if provider is not None and is_complete(provider):
            out.append(provider)
    return out


def active_payment() -> ActiveProvider | None:
    """L'agrégateur de paiement web en service, ou None : le paiement web est alors indisponible."""
    return next((p for p in _enabled() if p.kind == IntegrationKind.PAYMENT), None)


def ai_providers() -> list[ActiveProvider]:
    return [p for p in _enabled() if p.kind == IntegrationKind.AI]


# ───────────────────────── Back-office ─────────────────────────


def _mask(value: str) -> dict[str, Any]:
    return {"set": bool(value), "last4": value[-4:] if len(value) >= 8 else None}


def provider_out(spec: ProviderSpec, row: IntegrationProvider | None) -> dict[str, Any]:
    resolved = _resolved(row) if row is not None else None
    secrets = resolved.secrets if resolved else {}
    config = resolved.config if resolved else dict(spec.defaults)
    return {
        "kind": spec.kind,
        "code": spec.code,
        "label": spec.label,
        "enabled": bool(row and row.enabled),
        "priority": row.priority if row else spec.default_priority,
        "configured": bool(resolved and is_complete(resolved)),
        "config": {name: config.get(name) or None for name in spec.config},
        "secrets": {name: _mask(secrets.get(name, "")) for name in spec.secrets},
        "required": {"config": list(spec.required_config), "secrets": list(spec.required_secrets)},
        "updated_at": row.updated_at if row else None,
    }


def list_out() -> list[dict[str, Any]]:
    rows = {(r.kind, r.code): r for r in IntegrationProvider.objects.all()}
    return [provider_out(spec, rows.get((spec.kind, spec.code))) for spec in SPECS]


def ensure_rows() -> list[str]:
    """Crée les lignes manquantes (désactivées, sans secret) : utilisé par `seed_reference`."""
    created = []
    for spec in SPECS:
        _, was_created = IntegrationProvider.objects.get_or_create(
            kind=spec.kind,
            code=spec.code,
            defaults={"priority": spec.default_priority, "config": dict(spec.defaults)},
        )
        if was_created:
            created.append(f"{spec.kind}:{spec.code}")
    if created:
        transaction.on_commit(invalidate)
    return created


class IncompleteProvider(ValueError):
    def __init__(self, missing: list[str]) -> None:
        super().__init__(", ".join(missing))
        self.missing = missing


@transaction.atomic
def update(
    *,
    spec: ProviderSpec,
    enabled: bool | None,
    priority: int | None,
    config: dict[str, Any] | None,
    secrets: dict[str, str | None] | None,
    updated_by: Any,
) -> tuple[dict[str, Any], dict[str, Any]]:
    """Applique une modification ; renvoie (avant, après) sans aucun secret, pour l'audit.

    `secrets` : clé absente = inchangé, chaîne vide ou null = supprimé. Activer un fournisseur incomplet est
    refusé ; activer un agrégateur de paiement désactive les autres (un seul encaisse)."""
    row, _ = IntegrationProvider.objects.select_for_update().get_or_create(
        kind=spec.kind,
        code=spec.code,
        defaults={"priority": spec.default_priority, "config": dict(spec.defaults)},
    )
    before = provider_out(spec, row)
    if config is not None:
        merged = dict(row.config or {})
        for name, value in config.items():
            if name in spec.config:
                merged[name] = str(value).strip() if value not in (None, "") else ""
        row.config = merged
    if secrets is not None:
        current = _decrypt(row.secrets)
        for name, value in secrets.items():
            if name in spec.secrets:
                current[name] = (value or "").strip()
        row.secrets = _encrypt(current)
    if priority is not None:
        row.priority = priority
    if enabled is not None:
        row.enabled = enabled
    resolved = _resolved(row)
    if row.enabled and resolved is not None and not is_complete(resolved):
        missing = [n for n in spec.required_secrets if not resolved.secret(n)]
        missing += [n for n in spec.required_config if not resolved.config.get(n)]
        raise IncompleteProvider(missing)
    row.updated_by = updated_by if getattr(updated_by, "pk", None) else None
    row.save()
    if row.enabled and spec.kind == IntegrationKind.PAYMENT:
        IntegrationProvider.objects.filter(kind=IntegrationKind.PAYMENT).exclude(pk=row.pk).update(enabled=False)
    transaction.on_commit(invalidate)
    return before, provider_out(spec, row)
