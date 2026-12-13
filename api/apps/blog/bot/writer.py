"""
Rédaction d'un brouillon par l'IA : français d'abord, puis anglais. Le JSON rendu est validé strictement
(citations rattachées aux sources fournies, formules interdites, FAQ, longueur) ; en cas d'échec on réessaie,
puis le sujet repasse en idée. L'article créé est en relecture : il ne sera publié qu'après validation humaine.
"""

from __future__ import annotations

import json
import logging
import re
from dataclasses import dataclass
from datetime import datetime, timedelta
from typing import Any, Final

from django.conf import settings
from django.db import transaction
from django.utils import timezone
from django.utils.text import slugify
from pydantic import BaseModel, Field, ValidationError

from apps.blog.models import Article, GenerationLog, Quote, Source, Topic, TopicStatus
from apps.core import secret_settings, settings_store
from apps.core.models import ContentStatus
from apps.foodscan.client import CircuitBreaker, Completion, OpenRouterClient, ProviderError, VisionClient

log = logging.getLogger(__name__)

PROMPT_VERSION: Final = "blog-1"
AUTHOR: Final = "Omeo Fit"
MAX_ATTEMPTS: Final = 3
MIN_WORDS: Final = 700
MAX_WORDS: Final = 2200
BANNED: Final = (
    "guérit",
    "guérir",
    "miracle",
    "détox",
    "detox",
    "brûle-graisse",
    "garanti",
    "cure",
    "remplace votre médecin",
    "cures",
    "heals",
    "guaranteed",
    "fat-burning",
)
_breaker = CircuitBreaker(failure_threshold=3, cooldown_s=1800)


class Faq(BaseModel):
    question: str = Field(min_length=5, max_length=300)
    answer: str = Field(min_length=10, max_length=1500)


class QuoteOut(BaseModel):
    text: str = Field(min_length=10, max_length=500)
    author: str = Field(min_length=2, max_length=160)
    source_id: str = Field(max_length=40)


class Draft(BaseModel):
    title: str = Field(min_length=10, max_length=90)
    slug: str = Field(min_length=3, max_length=90)
    excerpt: str = Field(min_length=40, max_length=300)
    keyword: str = Field(min_length=2, max_length=120)
    seo_title: str = Field(min_length=10, max_length=70)
    seo_description: str = Field(min_length=50, max_length=170)
    cover_alt: str = Field(default="", max_length=200)
    body: str = Field(min_length=500)
    key_points: list[str] = Field(min_length=3, max_length=6)
    faq: list[Faq] = Field(min_length=4, max_length=6)
    quotes: list[QuoteOut] = Field(default_factory=list, max_length=3)


class DraftRejected(ValueError):
    pass


@dataclass(frozen=True)
class Result:
    article: Article | None
    error: str = ""


def model_name() -> str:
    for key in ("ai.blog_model", "ai.text_model"):
        value = str(settings_store.get(key, "") or "").strip()
        if value:
            return value
    return ""


def default_client() -> VisionClient:
    return OpenRouterClient(
        api_key=secret_settings.read("ai.openrouter_api_key") or str(getattr(settings, "OPENROUTER_API_KEY", "")),
        base_url=getattr(settings, "OPENROUTER_BASE_URL", "https://openrouter.ai/api/v1"),
        timeout_s=180.0,
        max_retries=1,
        breaker=_breaker,
        max_tokens=8000,
        temperature=0.4,
    )


SYSTEM_FR: Final = (
    "Tu es la rédaction santé d'Omeo, application de suivi nutrition et activité pour l'Afrique francophone. "
    "Écris un article de blog fiable, chaleureux et concret, sans promesse médicale ni jargon. "
    "Appuie-toi UNIQUEMENT sur les sources fournies ; ne cite jamais une source absente de la liste. "
    "Le corps est en Markdown, titres à partir de ##, sans lien ni image, 900 à 1500 mots, avec des exemples "
    "de la vie quotidienne (plats locaux, marche, budget). Termine par un rappel : consulter un professionnel "
    "de santé en cas de doute. Réponds par un seul objet JSON avec les clés : title, slug, excerpt, keyword, "
    "seo_title, seo_description, cover_alt, body, key_points (3 à 6 phrases), faq (4 à 6 objets question/answer), "
    "quotes (0 à 3 objets text/author/source_id, phrases réellement présentes dans le résumé de la source)."
)
SYSTEM_EN: Final = (
    "Translate this Omeo blog article from French to natural, idiomatic English for the same readers. "
    "Keep the Markdown structure, the meaning and the caution exactly; adapt the slug and SEO fields to English. "
    "Keep each quote's source_id. Reply with one JSON object with the same keys."
)


def _sources_block(sources: list[Source]) -> str:
    return "\n".join(
        f"- id={s.pk} | {s.title} | {s.publisher}{f' ({s.year})' if s.year else ''} | {s.url}\n"
        f"  résumé : {s.summary[:1200]}"
        for s in sources
    )


def _parse(content: str) -> dict[str, Any]:
    text = content.strip()
    fenced = re.search(r"```(?:json)?\s*(\{.*\})\s*```", text, re.DOTALL)
    if fenced:
        text = fenced.group(1)
    start, end = text.find("{"), text.rfind("}")
    if start == -1 or end <= start:
        raise DraftRejected("no_json")
    try:
        data = json.loads(text[start : end + 1])
    except json.JSONDecodeError as exc:
        raise DraftRejected("bad_json") from exc
    if not isinstance(data, dict):
        raise DraftRejected("bad_json")
    return data


def validate(data: dict[str, Any], source_ids: set[str], *, check_length: bool = True) -> Draft:
    try:
        draft = Draft.model_validate(data)
    except ValidationError as exc:
        raise DraftRejected(f"schema:{exc.errors()[0]['loc']}") from exc
    if re.search(r"\]\(|<[a-zA-Z/]|!\[", draft.body):
        raise DraftRejected("links_or_html")
    text = " ".join([draft.title, draft.excerpt, draft.body, *draft.key_points]).lower()
    banned = next((w for w in BANNED if re.search(rf"\b{re.escape(w)}\b", text)), None)
    if banned:
        raise DraftRejected(f"banned:{banned}")
    if any(q.source_id not in source_ids for q in draft.quotes):
        raise DraftRejected("unknown_source")
    words = len(draft.body.split())
    if check_length and not MIN_WORDS <= words <= MAX_WORDS:
        raise DraftRejected(f"length:{words}")
    return draft


def _call(client: VisionClient, topic: Topic, step: str, messages: list[dict[str, Any]], model: str) -> Completion:
    try:
        completion = client.complete(messages=messages, model=model)
    except ProviderError as exc:
        GenerationLog.objects.create(
            topic=topic, step=step, model=model, prompt_version=PROMPT_VERSION, error=str(exc)[:500]
        )
        raise
    return completion


def _generate(
    client: VisionClient,
    topic: Topic,
    step: str,
    messages: list[dict[str, Any]],
    model: str,
    source_ids: set[str],
    check_length: bool,
) -> tuple[Draft, GenerationLog]:
    last = "unknown"
    for _ in range(MAX_ATTEMPTS):
        completion = _call(client, topic, step, messages, model)
        entry = GenerationLog(
            topic=topic,
            step=step,
            model=completion.model or model,
            prompt_version=PROMPT_VERSION,
            tokens_in=completion.tokens_in,
            tokens_out=completion.tokens_out,
            cost_usd_micros=completion.cost_usd_micros,
        )
        try:
            draft = validate(_parse(completion.content), source_ids, check_length=check_length)
        except DraftRejected as exc:
            last = str(exc)
            entry.error = last[:500]
            entry.save()
            messages = [
                *messages,
                {"role": "assistant", "content": completion.content[:20000]},
                {"role": "user", "content": f"Réponse refusée ({last}). Corrige et renvoie tout le JSON."},
            ]
            continue
        entry.ok = True
        entry.save()
        return draft, entry
    raise DraftRejected(last)


def next_publication(now: datetime | None = None) -> datetime:
    """Mardi suivant, 07:00 heure locale."""
    local = timezone.localtime(now or timezone.now())
    days = (1 - local.weekday()) % 7 or 7
    return (local + timedelta(days=days)).replace(hour=7, minute=0, second=0, microsecond=0)


def _unique_slug(value: str, lang: str) -> str:
    base = slugify(value)[:80] or "article"
    slug, n = base, 2
    while Article.objects.filter(**{f"slug__{lang}": slug}).exists():
        slug, n = f"{base}-{n}", n + 1
    return slug


def write(topic: Topic, *, client: VisionClient | None = None, now: datetime | None = None) -> Result:
    """Rédige le brouillon d'un sujet ; ne lève pas, renvoie l'erreur pour le journal de la tâche."""
    model = model_name()
    client = client or default_client()
    sources = list(topic.sources.all())
    if not sources:
        return _fail(topic, "no_sources")
    ids = {str(s.pk) for s in sources}
    prompt = (
        f"Rubrique : {topic.pillar.slug}\nSujet : {topic.title}\nMot-clé visé : {topic.keyword or 'à choisir'}\n"
        f"Sources :\n{_sources_block(sources)}"
    )
    topic.attempts += 1
    topic.save(update_fields=["attempts", "updated_at"])
    try:
        fr, fr_log = _generate(
            client,
            topic,
            "draft",
            [{"role": "system", "content": SYSTEM_FR}, {"role": "user", "content": prompt}],
            model,
            ids,
            True,
        )
        en, en_log = _generate(
            client,
            topic,
            "translate",
            [{"role": "system", "content": SYSTEM_EN}, {"role": "user", "content": fr.model_dump_json()}],
            model,
            ids,
            False,
        )
    except (ProviderError, DraftRejected) as exc:
        return _fail(topic, str(exc)[:300])
    with transaction.atomic():
        drafts = {"fr": fr, "en": en}
        article = Article.objects.create(
            pillar=topic.pillar,
            slug={lang: _unique_slug(d.slug, lang) for lang, d in drafts.items()},
            title={lang: d.title for lang, d in drafts.items()},
            excerpt={lang: d.excerpt for lang, d in drafts.items()},
            body={lang: d.body for lang, d in drafts.items()},
            key_points={lang: d.key_points for lang, d in drafts.items()},
            faq=[
                {"question": {"fr": f.question, "en": e.question}, "answer": {"fr": f.answer, "en": e.answer}}
                for f, e in zip(fr.faq, en.faq, strict=False)
            ],
            seo_title={lang: d.seo_title for lang, d in drafts.items()},
            seo_description={lang: d.seo_description for lang, d in drafts.items()},
            keyword={lang: d.keyword for lang, d in drafts.items()},
            cover_alt={lang: d.cover_alt for lang, d in drafts.items() if d.cover_alt},
            author_name=AUTHOR,
            status=ContentStatus.REVIEW,
            published_at=next_publication(now),
        )
        article.sources.set(sources)
        en_quotes = {q.source_id: q.text for q in en.quotes}
        for order, q in enumerate(fr.quotes):
            Quote.objects.create(
                article=article,
                text={"fr": q.text, "en": en_quotes.get(q.source_id, q.text)},
                author=q.author,
                source_id=q.source_id,
                order=order,
            )
        GenerationLog.objects.filter(pk__in=[fr_log.pk, en_log.pk]).update(article=article)
        topic.article = article
        topic.keyword = fr.keyword[:120]
        topic.status = TopicStatus.REVIEW
        topic.save(update_fields=["article", "keyword", "status", "updated_at"])
    return Result(article=article)


def _fail(topic: Topic, error: str) -> Result:
    topic.status = TopicStatus.IDEA if topic.attempts < MAX_ATTEMPTS else TopicStatus.REJECTED
    topic.rejection_reason = error[:300]
    topic.save(update_fields=["status", "rejection_reason", "updated_at"])
    log.warning("blog draft failed topic=%s: %s", topic.pk, error)
    return Result(article=None, error=error)
