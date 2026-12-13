"""
Couverture des brouillons du bot : photo Unsplash (clé saisie dans l'admin, `blog.unsplash_access_key`), copiée dans
le bucket public, crédit du photographe conservé et affiché. Sans clé, ou en cas d'échec, l'article garde l'aplat de
sa rubrique : l'équipe peut choisir une image à la relecture.
"""

from __future__ import annotations

import logging
import uuid
from typing import Final

import httpx

from apps.blog.models import Article
from apps.core import secret_settings, storage

log = logging.getLogger(__name__)

API: Final = "https://api.unsplash.com"
MAX_BYTES: Final = 5 * 1024 * 1024
TYPES: Final = {"image/jpeg": "jpg", "image/webp": "webp", "image/png": "png"}
UTM: Final = "utm_source=omeo&utm_medium=referral"


def _download(http: httpx.Client, url: str) -> tuple[bytes, str]:
    if not url.startswith("https://images.unsplash.com/"):
        raise ValueError("unexpected image host")
    with http.stream("GET", url) as response:
        response.raise_for_status()
        content_type = response.headers.get("content-type", "").split(";")[0].strip()
        if content_type not in TYPES:
            raise ValueError("unexpected content type")
        data = bytearray()
        for chunk in response.iter_bytes():
            data += chunk
            if len(data) > MAX_BYTES:
                raise ValueError("image too large")
    return bytes(data), content_type


def attach(article: Article, query: str, *, http: httpx.Client | None = None) -> bool:
    """Cherche une photo paysage pour `query` (en anglais) et l'attache ; ne lève pas."""
    key = secret_settings.read("blog.unsplash_access_key")
    if not key or article.cover_key or not query.strip():
        return False
    client = http or httpx.Client(timeout=20.0)
    try:
        auth = {"Authorization": f"Client-ID {key}", "Accept-Version": "v1"}
        search = client.get(
            f"{API}/search/photos",
            headers=auth,
            params={"query": query[:100], "orientation": "landscape", "content_filter": "high", "per_page": 1},
        )
        search.raise_for_status()
        results = search.json().get("results") or []
        if not results:
            return False
        photo = results[0]
        data, content_type = _download(client, f"{photo['urls']['raw']}&w=1600&fm=jpg&q=80&fit=crop&ar=16:9")
        storage_key = f"blog/covers/{uuid.uuid4()}.{TYPES[content_type]}"
        storage.put_bytes(key=storage_key, data=data, content_type=content_type, bucket="public")
        # Règle de l'API Unsplash : signaler le téléchargement.
        location = photo.get("links", {}).get("download_location", "")
        if location.startswith(f"{API}/"):
            client.get(location, headers=auth)
        user = photo.get("user") or {}
        article.cover_key = storage_key
        if not article.cover_alt:
            article.cover_alt = {"en": str(photo.get("alt_description") or query)[:200]}
        article.cover_credit = {
            "name": str(user.get("name") or "Unsplash")[:120],
            "url": f"https://unsplash.com/@{user.get('username', '')}?{UTM}"
            if user.get("username")
            else f"https://unsplash.com/?{UTM}",
        }
        article.save(update_fields=["cover_key", "cover_alt", "cover_credit", "updated_at"])
        return True
    except (httpx.HTTPError, ValueError, KeyError, TypeError) as exc:
        log.warning("blog cover %s: %s", article.pk, exc.__class__.__name__)
        return False
    finally:
        if http is None:
            client.close()
