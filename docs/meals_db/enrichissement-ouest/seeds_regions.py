"""Seeds des plats d'Afrique de l'Ouest, du Nord, de l'Est et australe (api/seeds/catalog/dishes/<ISO>.yaml).

Même méthode que ../enrichissement/seeds.py : grammes crus des ingrédients, puis eau de cuisson jusqu'au poids servi.
Un fichier par pays ; le Burkina Faso est COMPLÉTÉ (BF.yaml contient déjà les recettes pesées de la WAFCT 2019) :
un plat dont le nom y figure déjà est laissé à la version pesée.

À relancer après ../enrichissement/seeds.py, qui réécrit BF.yaml. Usage (depuis la racine du dépôt) :
    python -I docs/meals_db/enrichissement-ouest/seeds_regions.py api/seeds/catalog
"""

import csv
import importlib
import os
import re
import sys
from decimal import Decimal
from pathlib import Path

import yaml

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(1, os.path.join(HERE, "..", "enrichissement"))
from build_region import REGIONS  # noqa: E402
from seeds import NON_NUTRITIVE, SOURCE, WATER, english, slug, strip_country  # noqa: E402
from vocab_afrique import V  # noqa: E402

ISO = {
    "Sénégal": "SN", "Mali": "ML", "Burkina Faso": "BF", "Niger": "NE", "Côte d'Ivoire": "CI", "Ghana": "GH",
    "Togo": "TG", "Bénin": "BJ", "Nigeria": "NG", "Guinée": "GN", "Sierra Leone": "SL", "Libéria": "LR",
    "Gambie": "GM", "Guinée-Bissau": "GW", "Cap-Vert": "CV", "Mauritanie": "MR",
    "Maroc": "MA", "Algérie": "DZ", "Tunisie": "TN", "Libye": "LY", "Égypte": "EG", "Soudan": "SD",
    "Éthiopie": "ET", "Érythrée": "ER", "Djibouti": "DJ", "Somalie": "SO", "Soudan du Sud": "SS", "Kenya": "KE",
    "Ouganda": "UG", "Tanzanie": "TZ", "Rwanda": "RW", "Burundi": "BI", "Madagascar": "MG", "Maurice": "MU",
    "Seychelles": "SC", "Comores": "KM",
    "Afrique du Sud": "ZA", "Namibie": "NA", "Botswana": "BW", "Lesotho": "LS", "Eswatini": "SZ", "Zimbabwe": "ZW",
    "Zambie": "ZM", "Malawi": "MW", "Mozambique": "MZ", "Angola": "AO",
}
WORKBOOK = {"ouest": "Plats-Afrique-ouest.xlsx", "nord": "Plats-Afrique-nord.xlsx", "est": "Plats-Afrique-est.xlsx",
            "australe": "Plats-Afrique-australe.xlsx"}


def csv_codes(foods: Path) -> dict[str, set[str]]:
    return {src: {r["Code"] for r in csv.DictReader((foods / f"{src}.csv").open(encoding="utf-8"))}
            for src in ("wafct2019", "fctcb2023")}


def dish_entry(n: int, row: tuple, region: str, codes: dict[str, set[str]]) -> dict | None:
    _, original, _, prio, conf, portion, ingr, note, aliases, srcs = row
    name = strip_country(original)
    components: dict[str, Decimal] = {}
    nutritive = Decimal(0)
    for token in ingr.split():
        key, grams = token.split(":")
        code, _ = V[key]
        if code is None:
            continue
        prefix, ref = code.rstrip("~").split(":", 1)
        source = SOURCE[prefix]
        if ref not in codes[source]:
            raise SystemExit(f"{region} #{n} {name} : {source}:{ref} absent du CSV importable")
        full = f"{source}:{ref}"
        components[full] = components.get(full, Decimal(0)) + Decimal(grams)
        if key not in NON_NUTRITIVE:
            nutritive += Decimal(grams)
    if nutritive == 0:
        return None
    water = Decimal(portion) - sum(components.values(), Decimal(0))
    if water >= 5:
        components[WATER] = components.get(WATER, Decimal(0)) + water
    alias_list = [a.strip() for a in aliases.split(",") if a.strip()]
    if original != name:
        alias_list.append(original)
    for part in re.split(r"[()/]", name):  # « Kumu (Okok) » → kumu, okok
        if part.strip() and part.strip().casefold() != name.casefold():
            alias_list.append(part.strip())
    sources = [f"confiance {conf} ; priorité {prio} ; ligne #{n} de docs/meals_db/{WORKBOOK[region]}"]
    if note:
        sources.append(f"remarque : {note}")
    sources.append("composition : grammes crus d'ingrédients + eau de cuisson jusqu'au poids servi (méthode FAO/INFOODS)")
    sources += [f"référence : {s}" for s in srcs.split() if s != "C"] or ["référence : estimation à partir de recettes types"]
    return {
        "name": {"fr": name, "en": english(name)},
        "aliases": sorted({a for a in alias_list if a.casefold() != name.casefold()}, key=lambda a: (a.casefold(), a)),
        "portion_g": portion,
        "components": {k: float(v) if v % 1 else int(v) for k, v in components.items()},
        "sources": sources,
    }


def main(catalog: str) -> None:
    out = Path(catalog) / "dishes"
    codes = csv_codes(Path(catalog) / "foods")
    for region, (_, modules, countries, _) in REGIONS.items():
        rows: dict[int, tuple] = {}
        for m in modules:
            rows.update(importlib.import_module(m).D)
        for country in countries:
            iso = ISO[country]
            path = out / f"{iso}.yaml"
            header = (
                f"# {country} – plats générés par docs/meals_db/enrichissement-ouest/seeds_regions.py, NE PAS éditer à la\n"
                "# main : corriger dishes_*.py / vocab_*.py puis regénérer. Noms anglais traduits par règle : à relire.\n"
                f"# Import publié directement (décision du 2026-12-30) : manage.py import_dishes seeds/catalog/dishes/{iso}.yaml --publish\n"
            )
            dishes: dict[str, dict] = {}
            if iso == "BF":  # compléter les recettes pesées, jamais les remplacer
                text = path.read_text(encoding="utf-8")
                header = "".join(line + "\n" for line in text.splitlines() if line.startswith("#") and "seeds_regions" not in line)
                header += "# Complété par docs/meals_db/enrichissement-ouest/seeds_regions.py (plats de Plats-Afrique-ouest.xlsx).\n"
                dishes = {k: v for k, v in yaml.safe_load(text)["dishes"].items() if "Plats-Afrique-ouest" not in str(v["sources"])}
            names = {d["name"]["fr"].casefold(): k for k, d in dishes.items()}
            skipped = []
            for n in sorted(k for k, r in rows.items() if r[0] == country):
                entry = dish_entry(n, rows[n], region, codes)
                if entry is None:
                    skipped.append(f"{rows[n][1]} (aucun ingrédient nutritif dans les tables)")
                    continue
                name = entry["name"]["fr"]
                if name.casefold() in names:  # même nom : une seule fiche, autres noms fusionnés
                    target = dishes[names[name.casefold()]]
                    target["aliases"] = sorted(set(target["aliases"]) | set(entry["aliases"]), key=lambda a: (a.casefold(), a))
                    continue
                key = slug(name)
                while key in dishes:
                    key += "_2"
                names[name.casefold()] = key
                dishes[key] = entry
            if skipped and iso != "BF":
                header += "# Non générés : " + " ; ".join(skipped) + "\n"
            body = yaml.safe_dump({"country": iso, "dishes": dishes}, allow_unicode=True, sort_keys=False, width=120)
            path.write_text(header + body, encoding="utf-8", newline="\n")
            print(f"{iso}.yaml : {len(dishes)} plats ({len(skipped)} non générés)")


if __name__ == "__main__":
    main(sys.argv[1])
