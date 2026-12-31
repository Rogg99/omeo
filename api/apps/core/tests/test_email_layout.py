"""Gabarit HTML des emails : échappement, versions texte et HTML cohérentes, envoi multipart."""

from __future__ import annotations

import pytest
from django.core import mail

from apps.accounts import emails
from apps.accounts.models import User
from apps.core.email_layout import Button, Email, Para, Poster, render


def test_text_and_html_share_content_and_escape() -> None:
    email = Email(
        subject="Sujet",
        eyebrow="Promo",
        heading="Titre <b>",
        blocks=(Para("Bonjour <script>", strong=("Bonjour",)), Button("Ouvrir", "https://my-omeo.app/a?x=1&y=2")),
        poster=Poster(url="https://cdn.example/p.jpg", alt="Affiche"),
        footer_link=("Se désinscrire", "https://my-omeo.app/u"),
    )
    text, html = render(email)
    assert "<script>" not in html
    assert "&lt;script&gt;" in html
    assert "Titre &lt;b&gt;" in html
    assert 'href="https://my-omeo.app/a?x=1&amp;y=2"' in html
    assert 'src="https://cdn.example/p.jpg"' in html
    assert "Ouvrir : https://my-omeo.app/a?x=1&y=2" in text
    assert "Se désinscrire : https://my-omeo.app/u" in text


@pytest.mark.django_db
@pytest.mark.parametrize("kind", ["verify_email", "password_reset", "email_change", "account_deletion", "staff_invite"])
def test_account_emails_are_multipart(user: User, kind: str) -> None:
    emails.send(user=user, kind=kind, token="tok123")
    message = mail.outbox[-1]
    assert "tok123" in message.body
    html, mime = message.alternatives[0]  # type: ignore[attr-defined]
    assert mime == "text/html"
    assert "tok123" in str(html)


@pytest.mark.django_db
def test_rtl_for_arabic(user: User) -> None:
    user.locale = "ar"
    emails.send_welcome(user)
    html, _mime = mail.outbox[-1].alternatives[0]  # type: ignore[attr-defined]
    assert 'dir="rtl"' in str(html)
