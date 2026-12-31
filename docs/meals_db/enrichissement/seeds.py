"""Produit les seeds prêts à importer depuis les tables d'origine et l'enrichissement des plats.

Sorties (versionnées) :
- api/seeds/catalog/foods/wafct2019.csv : FAO WAFCT 2019, feuille « 05 NV_sum_57 », SANS les 99 aliments calculés
  par recette (plats composés : ils captaient la correspondance des ingrédients, ex. « huile » → une sauce).
- api/seeds/catalog/foods/fctcb2023.csv : CIFOR 2023, feuille « UserDB_Abbrev », codes en double suffixés -b, -c.
- api/seeds/catalog/dishes/<ISO>.yaml : un fichier par pays, plats de Plats-Afrique-centrale.xlsx (dishes.py).

Usage (depuis la racine du dépôt, openpyxl et pyyaml requis) :
    python -I docs/meals_db/enrichissement/seeds.py docs/meals_db/raws api/seeds/catalog
"""

import csv
import os
import re
import sys
import unicodedata
from collections import Counter
from decimal import Decimal
from pathlib import Path

import openpyxl
import yaml

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dishes import D  # noqa: E402
from vocab import V  # noqa: E402

HEADER = ["Code", "Nom du produit en Français", "Nom local", "Food name in English", "Group",
          "ENERC(kcal)", "PROCNT(g)", "FAT(g)", "CHOAVLDF(g)", "FIBTG(g)", "NA(mg)", "FASAT(g)", "SUGAR(g)"]
SOURCE = {"c": "fctcb2023", "w": "wafct2019"}
WATER = "wafct2019:12_019"  # Eau du robinet : complète la recette jusqu'au poids servi (rendement FAO/INFOODS)
NON_NUTRITIVE = {"sel", "cube", "eau", "poivre", "citronnelle"}
COUNTRIES = [  # (premier #, dernier #, code ISO, nom) dans Plats-Afrique-centrale.xlsx
    (1, 50, "GA", "Gabon"), (51, 100, "CM", "Cameroun"), (101, 150, "CG", "République du Congo"),
    (151, 200, "CD", "République démocratique du Congo"), (201, 250, "CF", "République centrafricaine"),
    (251, 300, "TD", "Tchad"), (301, 350, "GQ", "Guinée équatoriale"), (351, 400, "ST", "São Tomé-et-Príncipe"),
]
EN = [  # traduction par mots des noms descriptifs ; les noms propres de plats restent tels quels
    ("poulet", "chicken"), ("poisson", "fish"), ("boeuf", "beef"), ("bœuf", "beef"), ("viande", "meat"),
    ("chèvre", "goat"), ("mouton", "mutton"), ("porc", "pork"), ("crevettes", "prawns"), ("crabes", "crabs"),
    ("crabe", "crab"), ("langouste", "lobster"), ("sardines", "sardines"), ("feuilles", "leaves"),
    ("feuille", "leaf"), ("manioc", "cassava"), ("banane", "banana"), ("bananes", "bananas"), ("plantains", "plantains"),
    ("plantain", "plantain"), ("igname", "yam"), ("ignames", "yams"), ("taro", "taro"), ("patates douces", "sweet potatoes"),
    ("patate douce", "sweet potato"), ("riz", "rice"), ("maïs", "maize"), ("mil", "millet"), ("sorgho", "sorghum"),
    ("haricots", "beans"), ("haricot", "bean"), ("arachides", "peanuts"), ("arachide", "peanut"), ("sauce", "sauce"),
    ("bouillon", "broth"), ("bouillie", "porridge"), ("beignets", "fritters"), ("gâteau", "cake"), ("ragoût", "stew"),
    ("ragout", "stew"), ("braisé", "grilled"), ("braisés", "grilled"), ("braisées", "grilled"), ("grillé", "grilled"),
    ("grillés", "grilled"), ("grillées", "grilled"), ("grillée", "grilled"), ("bouilli", "boiled"), ("bouillie", "boiled"),
    ("frites", "fries"), ("frit", "fried"), ("sautée", "sautéed"), ("sautées", "sautéed"), ("sautés", "sautéed"),
    ("sauté", "sautéed"), ("fumé", "smoked"), ("salé", "salted"), ("aubergines", "eggplants"), ("gombo", "okra"),
    ("oseille", "sorrel"), ("amarante", "amaranth"), ("champignons", "mushrooms"), ("courge", "squash"),
    ("tomate", "tomato"), ("huile rouge", "red palm oil"), ("noix de palme", "palm nut"), ("vin de palme", "palm wine"),
    ("jus", "juice"), ("lait caillé", "curdled milk"), ("thé", "tea"), ("café", "coffee"), ("pâte", "paste"),
    ("boulettes", "balls"), ("galettes", "flatbreads"), ("salade", "salad"), ("avocat", "avocado"), ("bâton", "stick"),
    ("batons", "sticks"), ("tête", "head"), ("tripes", "tripe"), ("pieds", "feet"), ("foie", "liver"), ("couscous", "couscous"),
    ("chenilles", "caterpillars"), ("termites", "termites"), ("sauterelles", "grasshoppers"), ("larves de palmier", "palm weevil larvae"),
    ("escargots", "snails"), ("aux", "with"), ("au", "with"), ("à la", "with"), ("à l'", "with"), ("de", "of"),
    ("d'", "of "), ("en", "in"), ("et", "and"), ("local", "local"), ("locales", "local"), ("gabonais", "Gabonese"),
    ("congolais", "Congolese"), ("centrafricain", "Central African"), ("centrafricaine", "Central African"),
    ("tchadien", "Chadian"), ("tchadiens", "Chadian"), ("santoméenne", "São Tomé"),
]


# Gentilés retirés des noms de plats (« Riz au gras congolais » → « Riz au gras ») : le pays est déjà celui de
# la fiche. Le nom complet reste en autre nom, pour la recherche.
NATIONALITIES = (
    "congolais", "gabonais", "camerounais", "ivoirien", "sénégalais", "malien", "burkinabè", "nigérian", "ghanéen",
    "togolais", "béninois", "équato-guinéen", "bissau-guinéen", "guinéen", "tchadien", "centrafricain", "santoméen",
    "marocain", "algérien", "tunisien", "libyen", "égyptien", "sud-soudanais", "soudanais", "éthiopien", "érythréen",
    "djiboutien", "somalien", "kényan", "ougandais", "tanzanien", "rwandais", "burundais", "malgache", "mauricien",
    "seychellois", "comorien", "sud-africain", "namibien", "botswanais", "zimbabwéen", "zambien", "malawite",
    "mozambicain", "angolais", "nigérien", "mauritanien", "cap-verdien", "capverdien", "gambien", "libérien",
    "sierra-léonais", "swazi", "lesothan",
)
_GENTILE = "(?:" + "|".join(re.escape(n) for n in NATIONALITIES) + ")(?:ne|nes|e|es|s)?"
_COUNTRY_WORDS = re.compile(rf"\s*(?:à la |à l'|à l’)?(?<![\w-]){_GENTILE}(?![\w-])", re.IGNORECASE)


def strip_country(name: str) -> str:
    """Nom du plat sans gentilé ; inchangé s'il ne resterait rien d'utile."""
    out = _COUNTRY_WORDS.sub("", name)
    out = re.sub(r"\(\s*\)", "", out)
    out = re.sub(r"\s+([),])", r"\1", out)
    out = re.sub(r"\s{2,}", " ", out).strip(" /-–,")
    return out if len(out) >= 3 else name


def slug(text: str) -> str:
    ascii_ = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "_", ascii_.lower()).strip("_")[:60]


def english(name: str) -> str:
    out = name
    for fr, en in sorted(EN, key=lambda p: -len(p[0])):
        out = re.sub(rf"(?<![\w']){re.escape(fr)}(?![\w])", en, out, flags=re.IGNORECASE)
    return out[:1].upper() + out[1:]


def cell(v) -> str:
    return "" if v is None else str(v).strip()


# Autres noms usuels des aliments de base : les libellés courts que renvoie l'analyse photo
# (« huile », « poulet ») doivent tomber sur l'aliment brut courant, pas sur une variante.
EXTRA_ALIASES: dict[str, str] = {
    "11_003": "huile; huile de cuisson; huile de friture; huile végétale",
    "11_004": "huile rouge",
    "04_018": "oignon; oignons",
    "04_021": "tomate; tomates; tomate fraîche",
    "07_030": "poulet; viande de poulet; morceaux de poulet",
    "07_014": "boeuf; bœuf; viande de boeuf; viande",
    "120040": "poisson; poisson frais; morceaux de poisson",
    "120041": "poisson fumé",
    "06_026": "pâte d'arachide; sauce aux arachides; beurre de cacahuète",
    "01_036": "riz; riz blanc",
    "02_042": "plantain; banane plantain",
    "02_021": "manioc",
    "13_015": "sel",
    "04_015": "ail",
    "04_046": "piment",
    "70102": "œuf; oeuf; œufs; oeufs",
    "70103": "œuf dur; oeuf dur; œuf bouilli; oeuf bouilli; œufs durs",
    "70109": "œuf frit; oeuf frit; œuf au plat; oeuf au plat",
    "60043": "citron; citron vert; quartier de citron; quartier de citron vert",
    "05_048": "banane douce; banane douce bouillie; banane verte bouillie",
    "11009": "coriandre; herbes fraîches",
    "20030": "boule de manioc; foufou de manioc",
    "02_041": "attiéké; attieke; attiéké nature",
    "70180": "porc; viande de porc",
    "01_043": "semoule; semoule de blé; couscous de blé",
    "05_051": "raisins; raisins secs",
    "12_019": "eau; bouillon; bouillon clair",
}


def foods_csv(raws: Path, out: Path) -> dict[str, set[str]]:
    """Écrit les deux CSV ; renvoie les codes importables par source."""
    out.mkdir(parents=True, exist_ok=True)
    codes: dict[str, set[str]] = {"wafct2019": set(), "fctcb2023": set()}

    ws = openpyxl.load_workbook(raws / "WAFCT_2019.xlsx", read_only=True, data_only=True)["05 NV_sum_57 (per 100g EP)"]
    skipped = 0
    with (out / "wafct2019.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(HEADER)
        for r in ws.iter_rows(min_row=4, values_only=True):
            code = cell(r[0])
            if "_" not in code or not r[2]:
                continue
            if "recipe" in cell(r[4]).lower():
                skipped += 1
                continue
            w.writerow([code, cell(r[2]), EXTRA_ALIASES.get(code, ""), cell(r[1]), code[:2], cell(r[9]), cell(r[11]), cell(r[12]), cell(r[13]),
                        cell(r[14]), cell(r[22]), cell(r[52]), ""])
            codes["wafct2019"].add(code)
    print(f"wafct2019.csv : {len(codes['wafct2019'])} aliments, {skipped} plats calculés par recette écartés")

    ws = openpyxl.load_workbook(raws / "FCT_CBC_database.xlsx", read_only=True, data_only=True)["UserDB_Abbrev"]
    seen: Counter = Counter()
    with (out / "fctcb2023.csv").open("w", encoding="utf-8", newline="") as f:
        w = csv.writer(f, lineterminator="\n")
        w.writerow(HEADER)
        for r in list(ws.iter_rows(values_only=True))[2:]:
            if not (cell(r[0]).isdigit() and cell(r[1]).isdigit() and cell(r[3])):
                continue
            code = cell(r[1])
            seen[code] += 1
            if seen[code] > 1:
                code = f"{code}-{'abcdefgh'[seen[code] - 1]}"
            w.writerow([code, cell(r[3]), "; ".join(filter(None, (cell(r[4]), EXTRA_ALIASES.get(code, "")))), cell(r[5]), cell(r[8]).zfill(2), cell(r[13]), cell(r[15]),
                        cell(r[16]), cell(r[17]), cell(r[18]), cell(r[26]), "", ""])
            codes["fctcb2023"].add(code)
    print(f"fctcb2023.csv : {len(codes['fctcb2023'])} aliments, {sum(v - 1 for v in seen.values())} codes en double suffixés")
    return codes


def dish_names(xlsx: Path) -> dict[int, str]:
    ws = openpyxl.load_workbook(xlsx, read_only=True, data_only=True).worksheets[1]  # « Plats » après « Lisez-moi »
    return {int(r[0]): cell(r[2]) for r in ws.iter_rows(min_row=2, values_only=True) if r[0] and r[2]}


def dishes_yaml(names: dict[int, str], codes: dict[str, set[str]], out: Path) -> None:
    out.mkdir(parents=True, exist_ok=True)
    for first, last, iso, country in COUNTRIES:
        dishes: dict[str, dict] = {}
        by_name: dict[str, str] = {}
        skipped = []
        for n in range(first, last + 1):
            prio, conf, portion, ingr, note, aliases, srcs = D[n]
            original = names[n]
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
                    raise SystemExit(f"#{n} {name} : {source}:{ref} absent du CSV")
                full = f"{source}:{ref}"
                components[full] = components.get(full, Decimal(0)) + Decimal(grams)
                if key not in NON_NUTRITIVE:
                    nutritive += Decimal(grams)
            if nutritive == 0:
                skipped.append(f"{name} (aucun ingrédient nutritif dans les tables)")
                continue
            raw_total = sum(components.values(), Decimal(0))
            water = Decimal(portion) - raw_total
            if water >= 5:
                components[WATER] = components.get(WATER, Decimal(0)) + water
            alias_list = [a.strip() for a in aliases.split(",") if a.strip()]
            for part in re.split(r"[()/]", name):  # « Kumu (Okok gabonais) » → kumu, okok gabonais
                if part.strip() and part.strip().casefold() != name.casefold():
                    alias_list.append(part.strip())
            if original != name:
                alias_list.append(original)
            fold = name.casefold()
            if fold in by_name:  # même nom dans le pays : un seul plat, autres noms fusionnés
                target = dishes[by_name[fold]]
                target["aliases"] = sorted(set(target["aliases"]) | set(alias_list), key=lambda a: (a.casefold(), a))
                continue
            key = slug(name)
            while key in dishes:
                key += "_2"
            by_name[fold] = key
            src_lines = [f"confiance {conf} ; priorité {prio} ; ligne #{n} de docs/meals_db/Plats-Afrique-centrale.xlsx"]
            if note:
                src_lines.append(f"remarque : {note}")
            src_lines.append("composition : grammes crus d'ingrédients + eau de cuisson jusqu'au poids servi (méthode FAO/INFOODS)")
            src_lines += [f"référence : {s}" for s in srcs.split() if s != "C"] or ["référence : estimation à partir de recettes types"]
            dishes[key] = {
                "name": {"fr": name, "en": english(name)},
                "aliases": sorted({a for a in alias_list if a.casefold() != fold}, key=lambda a: (a.casefold(), a)),
                "portion_g": portion,
                "components": {k: float(v) if v % 1 else int(v) for k, v in components.items()},
                "sources": src_lines,
            }
        header = (
            f"# {country} – plats générés par docs/meals_db/enrichissement/seeds.py, NE PAS éditer à la main :\n"
            f"# corriger dishes.py / vocab.py puis regénérer. Noms anglais traduits par règle : à relire.\n"
            f"# Import publié directement (décision du 2026-12-30) : manage.py import_dishes seeds/catalog/dishes/{iso}.yaml --publish\n"
        )
        if skipped:
            header += "# Non générés : " + " ; ".join(skipped) + "\n"
        body = yaml.safe_dump({"country": iso, "dishes": dishes}, allow_unicode=True, sort_keys=False, width=120)
        (out / f"{iso}.yaml").write_text(header + body, encoding="utf-8", newline="\n")
        print(f"{iso}.yaml : {len(dishes)} plats ({len(skipped)} non générés)")


# Portion servie standard (g) par groupe du plat dans la WAFCT : tô, bouillies, riz / tubercules / légumineuses /
# fruits / sauces (une sauce accompagne une boule : portion plus petite).
WA_PORTION = {"01": 300, "02": 250, "03": 250, "05": 100, "14": 200}
WA_WATER = "12_019"


def _wa_name(text: str) -> tuple[str, str]:
    """« Baling béinré (nord du Burkina Faso)*: bouillie de sorgho… » → (« Baling béinré », « bouillie de sorgho… »)."""
    head, _, desc = text.partition(":")
    head = re.sub(r"\s*\([^()]*\)\*?", "", head).replace("*", "").strip(" ,")
    return head, desc.strip().replace("*", "")


def west_africa_yaml(raws: Path, codes: dict[str, set[str]], out: Path) -> None:
    """BF.yaml depuis la feuille « 09 Mixed dishes » de la WAFCT 2019 (recettes pesées, facteur de rendement)."""
    ws = openpyxl.load_workbook(raws / "WAFCT_2019.xlsx", read_only=True, data_only=True)["09 Mixed dishes"]
    observations: dict[str, list] = {}
    meta: dict[str, tuple[str, str]] = {}
    current = None
    for r in ws.iter_rows(min_row=2, values_only=True):
        if r[0] is not None and cell(r[0]).isdigit():  # en-tête d'un relevé : plat + facteur de rendement
            code = cell(r[1])
            meta[code] = (cell(r[3]), cell(r[2]))
            current = {"yield": Decimal(cell(r[5]) or "1"), "ingredients": {}}
            observations.setdefault(code, []).append(current)
        elif current is not None and r[1] and r[4] is not None:
            current["ingredients"][cell(r[1])] = current["ingredients"].get(cell(r[1]), Decimal(0)) + Decimal(cell(r[4]))

    dishes: dict[str, dict] = {}
    missing: set[str] = set()
    for code, obs in observations.items():
        fr_text, en_text = meta[code]
        portion = Decimal(WA_PORTION.get(code[:2], 250))
        per_portion: dict[str, Decimal] = {}
        for o in obs:  # chaque relevé ramené à une portion, puis moyenne des relevés
            total = sum(o["ingredients"].values(), Decimal(0))
            raw_for_portion = portion / o["yield"]
            for ref, g in o["ingredients"].items():
                per_portion[ref] = per_portion.get(ref, Decimal(0)) + g / total * raw_for_portion / len(obs)
        evaporated = sum(per_portion.values(), Decimal(0)) - portion  # perte à la cuisson = eau évaporée
        if evaporated > 0 and WA_WATER in per_portion:
            per_portion[WA_WATER] = max(Decimal(0), per_portion[WA_WATER] - evaporated)
        components = {}
        for ref, g in per_portion.items():
            grams = g.quantize(Decimal("1"))
            if grams < 1:
                continue
            if ref not in codes["wafct2019"]:
                missing.add(ref)
                continue
            components[f"wafct2019:{ref}"] = int(grams)
        name, desc = _wa_name(fr_text)
        en_name, en_desc = _wa_name(en_text)
        generic = "Burkina" not in fr_text
        aliases = sorted({a for a in (desc[:80], slug(name).replace("_", " ")) if a and a.casefold() != name.casefold()},
                         key=lambda a: (a.casefold(), a))
        name = name or desc
        if name.casefold() in {d["name"]["fr"].casefold() for d in dishes.values()}:
            name = f"{name} – {desc}"[:120]  # deux recettes au même nom local : le descriptif les distingue
        key = slug(name)
        while key in dishes:
            key += "_2"
        dishes[key] = {
            "name": {"fr": name, "en": en_name or english(name)},
            "aliases": aliases,
            "portion_g": int(portion),
            "components": components,
            "sources": [
                f"référence : FAO/INFOODS WAFCT 2019, feuille « 09 Mixed dishes », plat {code} ({len(obs)} relevé(s) pesé(s))",
                "composition : moyenne des relevés ramenée à une portion standard par le facteur de rendement ; "
                "perte à la cuisson retirée de l'eau",
                "confiance A (recettes pesées publiées) ; portion standard estimée",
            ] + (["remarque : plat générique, sans pays dans la source (classé au Burkina Faso)"] if generic else []),
        }
    if missing:
        raise SystemExit(f"Ingrédients de la feuille 09 absents de wafct2019.csv : {sorted(missing)}")
    header = (
        "# Burkina Faso (et fritures génériques d'Afrique de l'Ouest) – généré par docs/meals_db/enrichissement/seeds.py,\n"
        "# NE PAS éditer à la main. Source : recettes pesées de la FAO/INFOODS WAFCT 2019 (feuille 09).\n"
        "# Import publié directement (décision du 2026-12-30) : manage.py import_dishes seeds/catalog/dishes/BF.yaml --publish\n"
    )
    body = yaml.safe_dump({"country": "BF", "dishes": dishes}, allow_unicode=True, sort_keys=False, width=120)
    (out / "BF.yaml").write_text(header + body, encoding="utf-8", newline="\n")
    print(f"BF.yaml : {len(dishes)} plats (recettes pesées WAFCT)")


def main(raws: str, catalog: str) -> None:
    codes = foods_csv(Path(raws), Path(catalog) / "foods")
    names = dish_names(Path(raws).parent / "Plats-Afrique-centrale.xlsx")
    dishes_yaml(names, codes, Path(catalog) / "dishes")
    west_africa_yaml(Path(raws), codes, Path(catalog) / "dishes")


if __name__ == "__main__":
    main(*sys.argv[1:3])
