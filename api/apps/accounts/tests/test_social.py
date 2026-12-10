"""Connexion sociale : compte lié, rattachement par email vérifié, création et refus."""

from __future__ import annotations

from typing import Any

import pytest
from django.core import mail

from apps.accounts import services, social
from apps.accounts.models import SocialAccount, User
from apps.core.errors import Conflict, InvalidCredentials, ValidationFailed
from conftest import CONSENTS, META, profile_payload

pytestmark = pytest.mark.django_db


@pytest.fixture
def identity(monkeypatch: pytest.MonkeyPatch) -> dict[str, Any]:
    current: dict[str, Any] = {"subject": "sub-1", "email": "awa@example.com", "email_verified": True}

    def verify(provider: str, token: str, *, nonce: str | None) -> social.SocialIdentity:
        return social.SocialIdentity(provider=provider, **current)

    monkeypatch.setattr(social, "verify", verify)
    return current


def auth(**overrides: Any) -> services.AuthOutcome:
    kwargs: dict[str, Any] = {
        "provider": "google",
        "id_token": "tok",
        "nonce": None,
        "invite_code": None,
        "profile": None,
        "consents": None,
        "device": None,
        "meta": META,
    }
    kwargs.update(overrides)
    return services.social_auth(**kwargs)


class TestSocialAuth:
    def test_links_verified_email_then_reuses_link(self, user: User, identity: dict[str, Any]) -> None:
        first = auth()
        assert first.user.pk == user.pk
        assert first.created is False
        assert SocialAccount.objects.filter(user=user, provider="google").exists()
        assert auth().user.pk == user.pk

    def test_unverified_email_never_links(self, user: User, identity: dict[str, Any]) -> None:
        identity["email_verified"] = False
        with pytest.raises(Conflict):
            auth()

    def test_staff_cannot_use_social(self, user: User, identity: dict[str, Any]) -> None:
        auth()
        User.objects.filter(pk=user.pk).update(is_staff=True)
        with pytest.raises(InvalidCredentials):
            auth()

    def test_signup_requires_profile_and_consents(self, reference: None, identity: dict[str, Any]) -> None:
        identity["email"] = "new@example.com"
        with pytest.raises(ValidationFailed):
            auth()

    def test_signup_creates_account(self, reference: None, identity: dict[str, Any]) -> None:
        identity.update(email="new@example.com", email_verified=False)
        outcome = auth(profile=profile_payload(), consents=CONSENTS)
        assert outcome.created is True
        assert outcome.user.email_verified_at is None
        assert len(mail.outbox) == 1
