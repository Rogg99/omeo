"""Ping IndexNow à la publication d'un article : Bing, Yandex, Seznam… découvrent l'adresse de chaque langue."""

from __future__ import annotations

import logging
from typing import Final
from urllib.parse import urlsplit

import httpx
from django.conf import settings

from apps.blog.models import Article

log = logging.getLogger(__name__)

ENDPOINT: Final = "https://api.indexnow.org/indexnow"


def article_urls(article: Article) -> list[str]:
    base = settings.WEB_PUBLIC_URL.rstrip("/")
    return [
        f"{base}/{lang}/blog/{article.pillar.slug}/{slug}"
        for lang, slug in sorted((article.slug or {}).items())
        if slug
    ]


def ping(urls: list[str], *, transport: httpx.BaseTransport | None = None) -> bool:
    key = settings.INDEXNOW_KEY
    if not key or not urls:
        return False
    base = settings.WEB_PUBLIC_URL.rstrip("/")
    body = {
        "host": urlsplit(base).hostname,
        "key": key,
        "keyLocation": f"{base}/.well-known/indexnow.txt",
        "urlList": urls[:10_000],
    }
    with httpx.Client(timeout=10.0, transport=transport) as http:
        response = http.post(ENDPOINT, json=body)
    if response.status_code >= 400:
        log.warning("indexnow: HTTP %s", response.status_code)
        response.raise_for_status()
    return True
