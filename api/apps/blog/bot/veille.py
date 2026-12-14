"""
Veille hebdomadaire : PubMed (E-utilities) et flux RSS d'organismes sérieux, configurables dans l'admin
(`blog.veille_feeds`, `blog.pubmed_terms`). Chaque référence est enregistrée une fois (URL unique) avec un résumé,
une rubrique pressentie et un score de pertinence. Les contenus distants sont des données : jamais exécutés,
taille bornée, XML avec DOCTYPE refusé (entités).
"""

from __future__ import annotations

import json
import logging
import re
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from datetime import datetime
from typing import Any, Final

import httpx
from django.db import IntegrityError, transaction
from django.utils import timezone

from apps.blog.models import Pillar, Source
from apps.core import settings_store

log = logging.getLogger(__name__)

TIMEOUT_S: Final = 20.0
MAX_BYTES: Final = 2 * 1024 * 1024
PER_FEED: Final = 15
USER_AGENT: Final = "OmeoBlogBot/1.0 (+https://my-omeo.app)"
PUBMED: Final = "https://eutils.ncbi.nlm.nih.gov/entrez/eutils"

# Mots-clés de pertinence par rubrique (fr et en), aussi utilisés pour classer les entrées des flux.
KEYWORDS: Final[dict[str, tuple[str, ...]]] = {
    "nutrition": (
        "nutrition",
        "diet",
        "alimentation",
        "fiber",
        "fibre",
        "sugar",
        "sucre",
        "salt",
        "sel",
        "protein",
        "vegetable",
        "légume",
        "obesity",
        "obésité",
        "diabetes",
        "diabète",
    ),
    "cardio": (
        "cardiovascular",
        "cardio",
        "heart",
        "cœur",
        "coeur",
        "blood pressure",
        "hypertension",
        "tension",
        "cholesterol",
        "cholestérol",
        "stroke",
        "avc",
    ),
    "sport": (
        "exercise",
        "physical activity",
        "activité physique",
        "sport",
        "walking",
        "marche",
        "steps",
        "pas",
        "strength",
        "musculation",
        "fitness",
    ),
    "tracking": ("tracking", "self-monitoring", "wearable", "app", "suivi", "weight", "poids", "glucose", "sleep"),
    "wellbeing": ("sleep", "sommeil", "stress", "mental health", "santé mentale", "mindfulness", "anxiety", "anxiété"),
    "research": ("trial", "essai", "cohort", "cohorte", "meta-analysis", "méta-analyse", "randomized", "study"),
}
DEFAULT_FEEDS: Final = [
    {"url": "https://www.who.int/rss-feeds/news-english.xml", "publisher": "WHO"},
    {"url": "https://presse.inserm.fr/feed/", "publisher": "Inserm"},
    {"url": "https://www.anses.fr/fr/rss.xml", "publisher": "ANSES"},
]
DEFAULT_PUBMED_TERMS: Final = {
    "nutrition": "(diet[Title] OR nutrition[Title]) AND (africa OR adults) AND humans[MeSH]",
    "cardio": "(hypertension[Title] OR cardiovascular[Title]) AND prevention",
    "sport": "(physical activity[Title] OR walking[Title] OR exercise[Title]) AND health",
    "wellbeing": "(sleep[Title] OR stress[Title]) AND lifestyle",
    "tracking": "(self-monitoring[Title] OR mobile app[Title]) AND (diet OR weight)",
    "research": "(meta-analysis[Title]) AND (diet OR exercise)",
}


@dataclass(frozen=True)
class Found:
    title: str
    url: str
    publisher: str
    summary: str
    doi: str = ""
    year: int | None = None


def _get(http: httpx.Client, url: str, **params: Any) -> bytes:
    with http.stream("GET", url, params=params or None) as response:
        response.raise_for_status()
        chunks: list[bytes] = []
        size = 0
        for chunk in response.iter_bytes():
            size += len(chunk)
            if size > MAX_BYTES:
                raise ValueError("response too large")
            chunks.append(chunk)
    return b"".join(chunks)


def _clean(text: str | None, limit: int) -> str:
    plain = re.sub(r"<[^>]+>", " ", text or "")
    return re.sub(r"\s+", " ", plain).strip()[:limit]


def parse_feed(content: bytes, publisher: str) -> list[Found]:
    """RSS 2.0 ou Atom. Un document avec DOCTYPE est refusé (entités XML)."""
    if b"<!DOCTYPE" in content[:2048].upper():
        return []
    root = ET.fromstring(content)  # noqa: S314 - DOCTYPE refusé ci-dessus, taille bornée
    atom = "{http://www.w3.org/2005/Atom}"
    items = root.findall(".//item") or root.findall(f".//{atom}entry")
    found: list[Found] = []
    for item in items[:PER_FEED]:
        title = _clean(item.findtext("title") or item.findtext(f"{atom}title"), 300)
        link = (item.findtext("link") or "").strip()
        if not link:
            node = item.find(f"{atom}link")
            link = node.get("href", "") if node is not None else ""
        summary = _clean(item.findtext("description") or item.findtext(f"{atom}summary"), 2000)
        if title and link.startswith("https://"):
            found.append(Found(title=title, url=link[:500], publisher=publisher[:160], summary=summary or title))
    return found


def fetch_pubmed(http: httpx.Client, term: str) -> list[Found]:
    """Articles de la semaine (date de publication) : titre, revue, DOI. Le résumé est le titre."""
    ids = json.loads(
        _get(
            http,
            f"{PUBMED}/esearch.fcgi",
            db="pubmed",
            term=term,
            reldate=7,
            datetype="pdat",
            retmax=PER_FEED,
            retmode="json",
        )
    )["esearchresult"]["idlist"]
    if not ids:
        return []
    summaries = json.loads(_get(http, f"{PUBMED}/esummary.fcgi", db="pubmed", id=",".join(ids), retmode="json"))
    found: list[Found] = []
    for pmid in ids:
        doc = summaries.get("result", {}).get(pmid) or {}
        title = _clean(doc.get("title"), 300)
        if not title:
            continue
        doi = next((a["value"] for a in doc.get("articleids", []) if a.get("idtype") == "doi"), "")
        year = re.match(r"\d{4}", doc.get("pubdate", ""))
        found.append(
            Found(
                title=title,
                url=f"https://pubmed.ncbi.nlm.nih.gov/{pmid}/",
                publisher=_clean(doc.get("fulljournalname") or doc.get("source") or "PubMed", 160),
                summary=title,
                doi=doi[:120],
                year=int(year.group()) if year else None,
            )
        )
    return found


def score(text: str, pillar_slug: str) -> float:
    """Part des mots-clés de la rubrique présents dans le texte, bornée à 1."""
    words = KEYWORDS.get(pillar_slug, ())
    if not words:
        return 0.0
    lowered = text.lower()
    hits = sum(1 for w in words if w in lowered)
    return min(1.0, hits / 3)


def best_pillar(text: str, pillars: list[Pillar]) -> tuple[Pillar | None, float]:
    ranked = sorted(((score(text, p.slug), p) for p in pillars), key=lambda x: -x[0])
    return (ranked[0][1], ranked[0][0]) if ranked and ranked[0][0] > 0 else (None, 0.0)


def save(found: Found, pillar: Pillar | None, relevance: float, now: datetime) -> bool:
    """Enregistre une nouvelle référence ; une URL déjà connue est ignorée."""
    try:
        with transaction.atomic():
            Source.objects.create(
                title=found.title,
                publisher=found.publisher,
                url=found.url,
                doi=found.doi,
                year=found.year,
                summary=found.summary,
                pillar=pillar,
                score=round(relevance, 3),
                found_at=now,
            )
    except IntegrityError:
        return False
    return True


def scan(*, http: httpx.Client | None = None) -> int:
    """Une passe de veille ; renvoie le nombre de nouvelles références. Une source en échec n'arrête pas les autres."""
    pillars = list(Pillar.objects.all())
    by_slug = {p.slug: p for p in pillars}
    feeds = settings_store.get("blog.veille_feeds", DEFAULT_FEEDS) or []
    terms = settings_store.get("blog.pubmed_terms", DEFAULT_PUBMED_TERMS) or {}
    now = timezone.now()
    created = 0
    client = http or httpx.Client(timeout=TIMEOUT_S, headers={"User-Agent": USER_AGENT}, follow_redirects=True)
    try:
        for slug, term in terms.items():
            pillar = by_slug.get(slug)
            if pillar is None:
                continue
            try:
                for found in fetch_pubmed(client, str(term)):
                    created += save(found, pillar, max(0.5, score(found.title, slug)), now)
            except (httpx.HTTPError, ValueError, KeyError) as exc:
                log.warning("veille pubmed %s: %s", slug, exc.__class__.__name__)
        for feed in feeds:
            url = str(feed.get("url", ""))
            if not url.startswith("https://"):
                continue
            try:
                for found in parse_feed(_get(client, url), str(feed.get("publisher", ""))):
                    pillar, relevance = best_pillar(f"{found.title} {found.summary}", pillars)
                    if pillar is not None:
                        created += save(found, pillar, relevance, now)
            except (httpx.HTTPError, ValueError, ET.ParseError) as exc:
                log.warning("veille feed %s: %s", url, exc.__class__.__name__)
    finally:
        if http is None:
            client.close()
    return created
