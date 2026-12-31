"""Fixtures partagées : réglages de référence, comptes, client authentifié, staff avec TOTP."""

from __future__ import annotations

import os
from collections.abc import Callable, Iterator
from datetime import date
from typing import Any

import pyotp
import pytest
from django.conf import settings as django_settings
from django.core.cache import cache
from django.core.management import call_command
from django.db import transaction
from django.utils import timezone
from rest_framework.test import APIClient

from apps.accounts import mfa, services
from apps.accounts.models import Role, StaffRole, User
from apps.accounts.tokens import open_session
from apps.core import integrations
from apps.core.audit import RequestMeta
from config.celery import app as celery_app

celery_app.autodiscover_tasks(force=True)

PASSWORD = "Sup3r-Secret!"  # noqa: S105 - mot de passe de test
META = RequestMeta(ip="127.0.0.1", user_agent="pytest")
CONSENTS = [
    {"kind": "terms", "granted": True},
    {"kind": "privacy", "granted": True},
    {"kind": "health_data", "granted": True},
]


def profile_payload(**overrides: Any) -> dict[str, Any]:
    data: dict[str, Any] = {
        "first_name": "Awa",
        "last_name": "Diallo",
        "birth_date": date(1996, 3, 14),
        "sex": "female",
        "height_cm": 175,
        "weight_kg": 78.4,
        "target_weight_kg": 74,
        "goals": ["lose_weight", "eat_balanced"],
        "timezone": "Africa/Douala",
    }
    data.update(overrides)
    return data


def pytest_configure(config: pytest.Config) -> None:
    """Isole chaque lancement : plusieurs sessions peuvent tester en même temps sur la même machine.

    - cache en mémoire du processus : `cache.clear()` ne vide plus le Redis partagé (dev, autres lancements) ;
    - pas d'appel au site pour invalider son cache (le conteneur web n'est pas démarré pendant les tests) ;
    - aucun message au vrai bot Telegram (le `.env` local porte son jeton) : un test qui l'exerce pose le sien.
    """
    django_settings.CACHES = {"default": {"BACKEND": "django.core.cache.backends.locmem.LocMemCache"}}
    django_settings.TELEGRAM_BOT_TOKEN = ""
    django_settings.TELEGRAM_CHAT_IDS = []
    django_settings.TELEGRAM_FINANCE_CHAT_IDS = []
    django_settings.REVALIDATE_SECRET = ""
    django_settings.WEB_INTERNAL_URL = ""


@pytest.fixture(scope="session")
def django_db_modify_db_settings(django_db_modify_db_settings_parallel_suffix: None) -> None:
    """Base de test propre au lancement (`test_omeo_<pid>`) : deux lancements simultanés ne se bloquent plus.

    `OMEO_TEST_DB_SUFFIX` fixe le suffixe, pour réutiliser une base avec `--reuse-db`.
    """
    suffix = os.environ.get("OMEO_TEST_DB_SUFFIX") or str(os.getpid())
    db = django_settings.DATABASES["default"]
    db.setdefault("TEST", {})["NAME"] = f"test_{db['NAME']}_{suffix}"


@pytest.fixture(autouse=True)
def _clear_cache() -> Iterator[None]:
    cache.clear()
    yield
    cache.clear()


@pytest.fixture(autouse=True)
def _email_backend(settings: Any) -> None:
    settings.EMAIL_BACKEND = "django.core.mail.backends.locmem.EmailBackend"


@pytest.fixture(autouse=True)
def _eager_tasks(monkeypatch: pytest.MonkeyPatch) -> None:
    """Exécute immédiatement les tâches envoyées par nom (`send_task`), comme le ferait le worker."""

    def run(name: str, args: Any = None, kwargs: Any = None, **_options: Any) -> Any:
        return celery_app.tasks[name].apply(args=args or (), kwargs=kwargs or {})

    monkeypatch.setattr(celery_app, "send_task", run)
    monkeypatch.setattr(celery_app.conf, "task_always_eager", True)


@pytest.fixture(autouse=True)
def _run_on_commit(monkeypatch: pytest.MonkeyPatch) -> None:
    """La transaction d'un test n'est jamais validée : on exécute les callbacks `on_commit` tout de suite."""

    def run(func: Callable[[], Any], using: str | None = None, robust: bool = False) -> None:
        func()

    monkeypatch.setattr(transaction, "on_commit", run)


@pytest.fixture
def reference(db: Any) -> None:
    call_command("seed_reference", verbosity=0)


@pytest.fixture
def make_user(reference: None) -> Callable[..., User]:
    counter = {"n": 0}

    def _make(*, email: str | None = None, verified: bool = True, **profile: Any) -> User:
        counter["n"] += 1
        user, _ = services.create_account(
            email=email or f"user{counter['n']}@example.com",
            password=PASSWORD,
            profile=profile_payload(**profile),
            consents=CONSENTS,
            invite_code=None,
            device=None,
            meta=META,
        )
        if verified:
            user.email_verified_at = timezone.now()
            user.save(update_fields=["email_verified_at"])
        return user

    return _make


@pytest.fixture
def user(make_user: Callable[..., User]) -> User:
    return make_user(email="awa@example.com")


def login_client(user: User, *, mfa_verified: bool = False) -> APIClient:
    _, pair = open_session(
        user=user, device={"name": "pytest", "platform": "android"}, ip="127.0.0.1", mfa_verified=mfa_verified
    )
    client = APIClient()
    client.credentials(HTTP_AUTHORIZATION=f"Bearer {pair.access}")
    client.refresh_token = pair.refresh  # type: ignore[attr-defined]
    return client


@pytest.fixture
def api(user: User) -> APIClient:
    return login_client(user)


@pytest.fixture
def anon() -> APIClient:
    return APIClient()


@pytest.fixture
def make_staff(reference: None) -> Callable[..., tuple[User, str]]:
    def _make(*roles: str, email: str | None = None) -> tuple[User, str]:
        staff = User.objects.create_user(
            email=email or f"{'-'.join(roles) or 'none'}-{User.objects.count()}@staff.my-omeo.app",
            password=PASSWORD,
            is_staff=True,
        )
        for role in roles:
            StaffRole.objects.create(user=staff, role=role)
        secret, _, _ = mfa.enroll(staff)
        return staff, secret

    return _make


@pytest.fixture
def superadmin(make_staff: Callable[..., tuple[User, str]]) -> tuple[User, str]:
    return make_staff(Role.SUPERADMIN)


def totp_now(secret: str) -> str:
    return pyotp.TOTP(secret).now()


def configure_provider(kind: str, code: str, *, enabled: bool = True, **values: str) -> None:
    """Configure un fournisseur comme le ferait l'admin (secrets chiffrés en base, aucun réglage d'environnement)."""
    spec = integrations.spec_for(kind, code)
    if spec is None:
        raise ValueError(f"unknown provider {kind}:{code}")
    integrations.update(
        spec=spec,
        enabled=enabled,
        priority=None,
        config={k: v for k, v in values.items() if k in spec.config},
        secrets={k: v for k, v in values.items() if k in spec.secrets},
        updated_by=None,
    )
    integrations.invalidate()
