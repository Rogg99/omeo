"""
`manage.py seed_blog [--folder seeds/blog]`

Crée les piliers et les articles de départ du blog (FR et EN), relus dans le dépôt puis publiés. Sans appel
réseau ni à l'IA. Idempotent : un pilier (slug) ou un article (slug français) déjà présent n'est jamais modifié,
pour ne pas écraser une correction faite depuis l'admin.

Les dates de parution sont échelonnées d'une semaine en remontant depuis le dernier mardi 7 h passé (rythme de
publication du blog), dans l'ordre des fichiers : le plus récent est le premier de `articles/`.

Fichiers : `pillars.yaml`, `sources.yaml` (clé → source) et `articles/*.yaml` (un article par fichier).
"""

from __future__ import annotations

from datetime import datetime, timedelta
from pathlib import Path
from typing import Any, Final

import yaml
from django.conf import settings
from django.core.exceptions import ValidationError
from django.core.management.base import BaseCommand, CommandError, CommandParser
from django.db import transaction
from django.utils import timezone

from apps.blog.models import Article, Pillar, Quote, Source
from apps.core.i18n import LOCALES, fill_missing_locales, with_missing_locales
from apps.core.models import ContentStatus

DEFAULT_FOLDER: Final = Path(settings.BASE_DIR) / "seeds" / "blog"
PUBLISH_WEEKDAY: Final = 1  # mardi (lundi = 0), comme la publication hebdomadaire
PUBLISH_HOUR: Final = 7
I18N_FIELDS: Final = ("slug", "title", "excerpt", "body", "seo_title", "seo_description", "keyword", "cover_alt")
REQUIRED_LOCALES: Final = ("fr", "en")


def _yaml(path: Path) -> Any:
    return yaml.safe_load(path.read_text(encoding="utf-8"))


def last_publication_slot(now: datetime) -> datetime:
    """Dernier mardi 7 h (heure locale) déjà passé : l'article le plus récent est visible tout de suite."""
    slot = now.replace(hour=PUBLISH_HOUR, minute=0, second=0, microsecond=0)
    slot -= timedelta(days=(slot.weekday() - PUBLISH_WEEKDAY) % 7)
    return slot if slot <= now else slot - timedelta(weeks=1)


def _check_article(name: str, data: dict[str, Any], sources: dict[str, Source]) -> None:
    """Refuse un fichier incomplet : chaque texte existe en français et en anglais, chaque citation est sourcée."""
    for field in I18N_FIELDS:
        missing = [loc for loc in REQUIRED_LOCALES if not data.get(field, {}).get(loc)]
        if missing:
            raise CommandError(f"{name} : {field} manque en {', '.join(missing)}")
    unknown = [key for key in data.get("sources", []) if key not in sources]
    unknown += [q["source"] for q in data.get("quotes", []) if q["source"] not in sources]
    if unknown:
        raise CommandError(f"{name} : sources inconnues {sorted(set(unknown))}")
    if not data.get("sources"):
        raise CommandError(f"{name} : au moins une source est obligatoire")


class Command(BaseCommand):
    help = "Crée les piliers et les articles de départ du blog (idempotent)."

    def add_arguments(self, parser: CommandParser) -> None:
        parser.add_argument("--folder", type=Path, default=DEFAULT_FOLDER)

    @transaction.atomic
    def handle(self, *args: Any, **options: Any) -> None:
        folder: Path = options["folder"]
        if not (folder / "pillars.yaml").is_file():
            raise CommandError(f"{folder} ne contient pas pillars.yaml")

        pillars = self._pillars(_yaml(folder / "pillars.yaml"))
        sources = self._sources(_yaml(folder / "sources.yaml") or {})
        files = sorted((folder / "articles").glob("*.yaml"))
        latest = last_publication_slot(timezone.localtime())
        created = 0
        slug_owner: dict[str, str] = {}
        for index, path in enumerate(files):
            data = _yaml(path)
            _check_article(path.name, data, sources)
            # L'API retrouve un article par son slug dans n'importe quelle langue : il ne doit désigner qu'un article.
            for slug in set(data["slug"].values()):
                if slug_owner.setdefault(slug, path.name) != path.name:
                    raise CommandError(f"{path.name} : slug « {slug} » déjà pris par {slug_owner[slug]}")
            existing = Article.objects.filter(slug__fr=data["slug"]["fr"]).first()
            if existing is not None:
                self._complete_locales(existing, data)
                continue
            pillar = pillars.get(data["pillar"])
            if pillar is None:
                raise CommandError(f"{path.name} : pilier inconnu « {data['pillar']} »")
            self._article(data, pillar=pillar, sources=sources, published_at=latest - timedelta(weeks=index))
            created += 1
        self.stdout.write(f"blog : {len(pillars)} piliers, {created} article(s) créé(s) sur {len(files)}")

    def _pillars(self, rows: list[dict[str, Any]]) -> dict[str, Pillar]:
        out: dict[str, Pillar] = {}
        for order, row in enumerate(rows):
            pillar, created = Pillar.objects.get_or_create(
                slug=row["slug"],
                defaults={
                    "name": row["name"],
                    "description": row["description"],
                    "color": row["color"],
                    "order": order,
                },
            )
            if not created:
                fill_missing_locales(pillar, {"name": row["name"], "description": row["description"]})
            out[pillar.slug] = pillar
        return out

    def _sources(self, rows: dict[str, dict[str, Any]]) -> dict[str, Source]:
        out: dict[str, Source] = {}
        for key, row in rows.items():
            source, _ = Source.objects.get_or_create(
                url=row["url"],
                defaults={
                    "title": row["title"],
                    "publisher": row["publisher"],
                    "doi": row.get("doi", ""),
                    "year": row.get("year"),
                },
            )
            out[key] = source
        return out

    def _complete_locales(self, article: Article, data: dict[str, Any]) -> None:
        """Article déjà en base : ajoute les langues absentes, sans remplacer un texte existant."""
        fill_missing_locales(article, {field: data[field] for field in I18N_FIELDS})
        changed: list[str] = []
        key_points = dict(article.key_points or {})
        for locale, points in (data.get("key_points") or {}).items():
            if locale in LOCALES and points and not key_points.get(locale):
                key_points[locale] = points
                changed.append("key_points")
        faq = [dict(item) for item in article.faq or []]
        for item, seed in zip(faq, data.get("faq") or [], strict=False):
            for part in ("question", "answer"):
                merged = with_missing_locales(item.get(part), seed.get(part))
                if merged is not None:
                    item[part] = merged
                    changed.append("faq")
        if changed:
            article.key_points, article.faq = key_points, faq
            article.save(update_fields=[*dict.fromkeys(changed), "updated_at"])
        quotes = list(article.quotes.order_by("order"))
        for quote, seed in zip(quotes, data.get("quotes") or [], strict=False):
            fill_missing_locales(quote, {"text": seed["text"]})

    def _article(self, data: dict[str, Any], *, pillar: Pillar, sources: dict[str, Source], published_at: Any) -> None:
        article = Article(
            pillar=pillar,
            **{field: data[field] for field in I18N_FIELDS},
            key_points=data.get("key_points", {}),
            faq=data.get("faq", []),
            author_name=data["author_name"],
            reviewed_by_name=data.get("reviewed_by_name", ""),
            status=ContentStatus.PUBLISHED,
            published_at=published_at,
        )
        try:
            article.full_clean(exclude=["sources"])
        except ValidationError as exc:
            raise CommandError(f"{data['slug']['fr']} : {exc}") from exc
        article.save()
        article.sources.set([sources[key] for key in data["sources"]])
        for order, quote in enumerate(data.get("quotes", [])):
            Quote.objects.create(
                article=article,
                text=quote["text"],
                author=quote["author"],
                source=sources[quote["source"]],
                order=order,
            )
