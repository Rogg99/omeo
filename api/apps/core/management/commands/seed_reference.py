"""
`manage.py seed_reference [--dry-run]` : données de référence sans lesquelles l'API ne fonctionne pas.

Lancée à chaque démarrage, après `migrate`. Idempotente : crée ce qui manque et n'écrase JAMAIS une valeur existante
(l'admin fait foi après la première installation). Source : api/seeds/reference/ (docs/technique/seeders.md).

Chaque module ajoute sa section dans `SECTIONS` (offres, quotas, points, niveaux, badges…).
"""

from __future__ import annotations

import logging
import re
from collections.abc import Callable
from pathlib import Path
from typing import Any, Final

import yaml
from django.conf import settings
from django.core.management.base import BaseCommand, CommandError, CommandParser
from django.db import transaction
from django.utils import timezone

from apps.accounts.models import LEGAL_TITLES, City, LegalDocument, LegalKind
from apps.accounts.selectors import invalidate_legal_documents
from apps.billing.models import Plan, QuotaRule
from apps.billing.services import invalidate_quota_rules
from apps.core import integrations, settings_store
from apps.core.i18n import fill_missing_locales
from apps.core.models import Setting
from apps.gamification.models import Badge, Level, PointRule
from apps.gamification.services import invalidate_levels

logger = logging.getLogger(__name__)
SEED_DIR: Final = Path(settings.BASE_DIR) / "seeds" / "reference"
_HTML_COMMENT: Final = re.compile(r"<!--.*?-->", re.DOTALL)
# Mention à compléter : [texte] qui n'est pas un lien Markdown [texte](url).
_PLACEHOLDER: Final = re.compile(r"\[[^\]\n]+\](?!\()")


def _load(name: str) -> Any:
    with (SEED_DIR / name).open(encoding="utf-8") as handle:
        return yaml.safe_load(handle)


def clean_legal_markdown(raw: str) -> str:
    return _HTML_COMMENT.sub("", raw).strip()


def placeholders_in(text: str) -> list[str]:
    return _PLACEHOLDER.findall(text)


class Command(BaseCommand):
    help = "Crée les données de référence manquantes, sans jamais écraser l'existant."

    def add_arguments(self, parser: CommandParser) -> None:
        parser.add_argument("--dry-run", action="store_true", help="Affiche ce qui serait créé, sans rien écrire.")

    def handle(self, *args: Any, **options: Any) -> None:
        self.dry_run: bool = options["dry_run"]
        self.created: list[str] = []
        sections: list[tuple[str, Callable[[], None]]] = [
            ("settings", self.seed_settings),
            ("plans", self.seed_plans),
            ("integrations", self.seed_integrations),
            ("quotas", self.seed_quotas),
            ("point_rules", self.seed_point_rules),
            ("levels", self.seed_levels),
            ("badges", self.seed_badges),
            ("cities", self.seed_cities),
            ("legal", self.seed_legal),
        ]
        with transaction.atomic():
            for _name, seeder in sections:
                seeder()
            if self.dry_run:
                transaction.set_rollback(True)
        if not self.dry_run:
            settings_store.invalidate()
            invalidate_legal_documents()
            invalidate_quota_rules()
            invalidate_levels()
        verb = "serait créé" if self.dry_run else "créé"
        for line in self.created:
            self.stdout.write(f"  + {line} ({verb})")
        self.stdout.write(self.style.SUCCESS(f"seed_reference : {len(self.created)} élément(s) {verb}(s)."))

    def _mark(self, label: str) -> None:
        self.created.append(label)

    def seed_settings(self) -> None:
        existing = set(Setting.objects.values_list("key", flat=True))
        for key, value in settings_store.flatten(_load("settings.yaml")).items():
            if key not in existing:
                Setting.objects.create(key=key, value=value)
                self._mark(f"setting {key}")

    def seed_plans(self) -> None:
        for row in _load("plans.yaml"):
            plan, created = Plan.objects.get_or_create(
                code=row["code"],
                defaults={
                    "name": row["name"],
                    "price_cents": row.get("price_cents", 0),
                    "interval": row.get("interval", "none"),
                    "is_featured": row.get("is_featured", False),
                    "is_public": row.get("is_public", False),
                    "store_product_ids": row.get("store_product_ids", {}),
                    "web_product_ids": {k: v for k, v in (row.get("web_product_ids") or {}).items() if v},
                },
            )
            if created:
                self._mark(f"plan {row['code']}")
                continue
            if fill_missing_locales(plan, {"name": row["name"]}):
                self._mark(f"plan {row['code']} : langues complétées")
            # Plan existant : seuls les produits web encore vides sont complétés (jamais d'écrasement)
            current = dict(plan.web_product_ids or {})
            missing = {k: v for k, v in (row.get("web_product_ids") or {}).items() if v and not current.get(k)}
            if missing:
                plan.web_product_ids = {**current, **missing}
                plan.save(update_fields=["web_product_ids", "updated_at"])
                self._mark(f"plan {row['code']} web_product_ids {sorted(missing)}")

    def seed_integrations(self) -> None:
        """Fournisseurs de paiement et d'IA, désactivés et sans secret : à configurer dans l'admin."""
        for label in integrations.ensure_rows():
            self._mark(f"provider {label}")

    def seed_quotas(self) -> None:
        for row in _load("quotas.yaml"):
            _, created = QuotaRule.objects.get_or_create(
                plan_tier=row["plan_tier"],
                feature=row["feature"],
                defaults={"limit": row["limit"], "period": row["period"]},
            )
            if created:
                self._mark(f"quota {row['plan_tier']}.{row['feature']}")

    def seed_point_rules(self) -> None:
        for row in _load("point_rules.yaml"):
            _, created = PointRule.objects.get_or_create(
                action=row["action"],
                defaults={"points": row["points"], "cap": row["cap"], "cap_period": row["cap_period"]},
            )
            if created:
                self._mark(f"point_rule {row['action']}")

    def seed_levels(self) -> None:
        for row in _load("levels.yaml"):
            level, created = Level.objects.get_or_create(
                rank=row["rank"], defaults={"name": row["name"], "min_points": row["min_points"]}
            )
            if created:
                self._mark(f"level {row['rank']}")
            elif fill_missing_locales(level, {"name": row["name"]}):
                self._mark(f"level {row['rank']} : langues complétées")

    def seed_badges(self) -> None:
        for row in _load("badges.yaml"):
            badge, created = Badge.objects.get_or_create(
                code=row["code"],
                defaults={
                    "family": row["family"],
                    "name": row["name"],
                    "description": row.get("description", {}),
                    "condition": row["condition"],
                    "bonus_points": row.get("bonus_points", 0),
                },
            )
            if created:
                self._mark(f"badge {row['code']}")
            elif fill_missing_locales(badge, {"name": row["name"], "description": row.get("description")}):
                self._mark(f"badge {row['code']} : langues complétées")

    def seed_cities(self) -> None:
        existing = {(c.country, c.name.get("fr")): c for c in City.objects.all()}
        for row in _load("cities.yaml"):
            city = existing.get((row["country"], row["name"]["fr"]))
            if city is not None:
                if fill_missing_locales(city, {"name": row["name"]}):
                    self._mark(f"city {row['country']} {row['name']['fr']} : langues complétées")
                continue
            City.objects.create(name=row["name"], country=row["country"], timezone=row["timezone"], is_suggested=True)
            self._mark(f"city {row['country']} {row['name']['fr']}")

    def seed_legal(self) -> None:
        for kind in LegalKind.values:
            for document in LegalDocument.objects.filter(kind=kind):
                if fill_missing_locales(document, {"title": LEGAL_TITLES[kind]}):
                    self._mark(f"legal {kind} v{document.version} : langues du titre complétées")
            if LegalDocument.objects.filter(kind=kind, version=1).exists():
                continue
            bodies: dict[str, str] = {}
            for path in sorted((SEED_DIR / "legal").glob(f"{kind}.*.md")):
                locale = path.stem.split(".")[1]
                bodies[locale] = clean_legal_markdown(path.read_text(encoding="utf-8"))
            if not bodies:
                raise CommandError(f"Missing legal text for {kind}")
            remaining = sorted({p for text in bodies.values() for p in placeholders_in(text)})
            if remaining:
                # Mentions à compléter (forme juridique, capital, RCCM…) : publiées telles quelles, jamais
                # bloquantes ; une version suivante du document les remplira.
                logger.warning("legal %s : mentions à compléter %s", kind, remaining)
                self.stderr.write(self.style.WARNING(f"legal {kind} : mentions à compléter {remaining}"))
            LegalDocument.objects.create(
                kind=kind,
                version=1,
                title=LEGAL_TITLES[kind],
                body=bodies,
                published_at=timezone.now(),
                requires_reaccept=False,
            )
            self._mark(f"legal {kind} v1")
