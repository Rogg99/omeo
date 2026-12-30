"""
`manage.py seed_catalog [--force]`

Charge le catalogue de référence versionné (`seeds/catalog`) en PUBLIÉ, au démarrage de l'API (décision du
2026-12-30 : catalogue importé en bloc, relu après coup dans l'admin) :
1. aliments `foods/wafct2019.csv` puis `foods/fctcb2023.csv` (`import_foods --publish`) ;
2. plats `dishes/<PAYS>.yaml` (`import_dishes --publish`).

Idempotent et sans effet sur ce qui a été relu : un plat existant n'est jamais modifié, un aliment garde ses noms.
L'empreinte des fichiers est gardée en réglage : tant qu'ils ne changent pas, le démarrage ne refait rien.
"""

from __future__ import annotations

import hashlib
from pathlib import Path
from typing import Any, Final

from django.conf import settings
from django.core.management import call_command
from django.core.management.base import BaseCommand, CommandParser

from apps.core import settings_store

FOOD_SOURCES: Final = ("wafct2019", "fctcb2023")  # la WAFCT d'abord : table prioritaire
FINGERPRINT_KEY: Final = "catalog.seed_fingerprint"


def catalog_dir() -> Path:
    return Path(settings.BASE_DIR) / "seeds" / "catalog"


def fingerprint(root: Path) -> str:
    digest = hashlib.sha256()
    for path in sorted(p for p in root.rglob("*") if p.is_file() and not p.name.startswith("_")):
        digest.update(path.relative_to(root).as_posix().encode())
        digest.update(path.read_bytes())
    return digest.hexdigest()


class Command(BaseCommand):
    help = "Charge le catalogue de référence (aliments et plats) en publié, si les seeds ont changé."

    def add_arguments(self, parser: CommandParser) -> None:
        parser.add_argument("--force", action="store_true", help="Réimporte même si les seeds n'ont pas changé.")

    def handle(self, *args: Any, **options: Any) -> None:
        root = catalog_dir()
        current = fingerprint(root)
        if not options["force"] and settings_store.get(FINGERPRINT_KEY, None) == current:
            self.stdout.write("Catalogue à jour.")
            return
        for source in FOOD_SOURCES:
            call_command("import_foods", str(root / "foods" / f"{source}.csv"), source=source, publish=True)
        call_command("import_dishes", str(root / "dishes"), publish=True)
        settings_store.set_value(FINGERPRINT_KEY, current)
        self.stdout.write(self.style.SUCCESS("Catalogue chargé."))
