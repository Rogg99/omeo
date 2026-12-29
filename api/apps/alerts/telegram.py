"""Client minimal de l'API Bot Telegram : envoi seul, aucune commande reçue."""

from __future__ import annotations

import html

import httpx
from django.conf import settings

API_URL = "https://api.telegram.org/bot{token}/sendMessage"
MAX_LENGTH = 4096  # limite de Telegram par message
TIMEOUT = 10.0


class TelegramError(Exception):
    """Refus définitif de Telegram (4xx hors 429) : inutile de réessayer."""


def esc(value: object) -> str:
    """Échappe toute donnée insérée dans un message HTML."""
    return html.escape(str(value), quote=False)


def is_configured() -> bool:
    return bool(settings.TELEGRAM_BOT_TOKEN and settings.TELEGRAM_CHAT_IDS)


def truncate(text: str) -> str:
    if len(text) <= MAX_LENGTH:
        return text
    return text[: MAX_LENGTH - 2] + " …"


def send(text: str, *, chat_ids: list[str] | None = None) -> None:
    """Envoie à chaque conversation autorisée. Lève httpx.HTTPError si à réessayer, TelegramError sinon."""
    url = API_URL.format(token=settings.TELEGRAM_BOT_TOKEN)
    for chat_id in chat_ids or settings.TELEGRAM_CHAT_IDS:
        response = httpx.post(
            url,
            json={
                "chat_id": chat_id,
                "text": truncate(text),
                "parse_mode": "HTML",
                "link_preview_options": {"is_disabled": True},
            },
            timeout=TIMEOUT,
        )
        if response.status_code == 429 or response.status_code >= 500:
            response.raise_for_status()
        if response.status_code >= 400:
            # Jamais l'URL (elle contient le token) : seulement la description de Telegram.
            description = response.json().get("description", "") if response.content else ""
            raise TelegramError(f"{response.status_code} {description}"[:300])
