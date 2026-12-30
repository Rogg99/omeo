"""Écrit un classeur de plats par région (50 plats par pays), compositions en grammes et croisement avec les
tables officielles, sur le modèle de Plats-Afrique-centrale.xlsx (../enrichissement/build.py).

Usage : python -I build_region.py <ouest|nord|est|australe> <wafct2019.csv> <fctcb2023.csv> <xlsx sortie>
"""

import importlib
import os
import sys
from collections import Counter, defaultdict
from decimal import Decimal

import openpyxl
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, "..", "enrichissement"))
from build import CONF, PRIO, load, num  # noqa: E402
from vocab_afrique import V  # noqa: E402

WP = "Wikipédia, articles des cuisines nationales et des plats cités — "
REGIONS = {
    "ouest": ("l'Afrique de l'Ouest", ["dishes_sahel", "dishes_golfe", "dishes_atlantique", "dishes_cotes"],
              ["Sénégal", "Mali", "Burkina Faso", "Niger", "Côte d'Ivoire", "Ghana", "Togo", "Bénin", "Nigeria",
               "Guinée", "Sierra Leone", "Libéria", "Gambie", "Guinée-Bissau", "Cap-Vert", "Mauritanie"],
              "https://fr.wikipedia.org/wiki/Cuisine_ouest-africaine"),
    "nord": ("l'Afrique du Nord", ["dishes_nord"],
             ["Maroc", "Algérie", "Tunisie", "Libye", "Égypte", "Soudan"],
             "https://fr.wikipedia.org/wiki/Cuisine_maghr%C3%A9bine"),
    "est": ("l'Afrique de l'Est", ["dishes_est_corne", "dishes_est_grands_lacs", "dishes_est_iles"],
            ["Éthiopie", "Érythrée", "Djibouti", "Somalie", "Soudan du Sud", "Kenya", "Ouganda", "Tanzanie",
             "Rwanda", "Burundi", "Madagascar", "Maurice", "Seychelles", "Comores"],
            "https://en.wikipedia.org/wiki/East_African_cuisine"),
    "australe": ("l'Afrique australe", ["dishes_australe_sud", "dishes_australe_nord"],
                 ["Afrique du Sud", "Namibie", "Botswana", "Lesotho", "Eswatini", "Zimbabwe", "Zambie", "Malawi",
                  "Mozambique", "Angola"],
                 "https://en.wikipedia.org/wiki/Southern_African_cuisine"),
}
D: dict = {}
COUNTRIES: list[str] = []
LABEL = ""
SOURCES: dict[str, str] = {}
TABLE = {"w": ("FAO WAFCT 2019", "FAO WAFCT 2019"), "c": ("CIFOR 2023", "CIFOR 2023 (repli)")}


def select(region: str) -> None:
    global D, COUNTRIES, LABEL, SOURCES
    LABEL, modules, COUNTRIES, wp = REGIONS[region]
    D = {}
    for m in modules:
        D.update(importlib.import_module(m).D)
    SOURCES = {
        "WA": "FAO/INFOODS (2019) West African Food Composition Table, feuille « 09 Mixed dishes » (recettes pesées du Burkina Faso, facteurs de rendement) — https://www.fao.org/infoods/infoods/tables-and-databases/africa/en/",
        "WP": WP + wp,
        "C": "Estimation : recettes types croisées, portion adulte standard (méthode docs/technique/seeding-plats.md)",
    }


def check() -> None:
    per = Counter(d[0] for d in D.values())
    assert sorted(D) == list(range(1, 50 * len(COUNTRIES) + 1)), "numérotation continue attendue"
    assert set(per) == set(COUNTRIES) and set(per.values()) == {50}, per
    missing = sorted({t.split(":")[0] for d in D.values() for t in d[6].split()} - set(V))
    assert not missing, f"ingrédients absents du vocabulaire : {missing}"
    names = Counter((d[0], d[1]) for d in D.values())
    dup = [k for k, n in names.items() if n > 1]
    assert not dup, f"plats en double : {dup}"


def main(region: str, wafct: str, fctcb: str, out: str) -> None:
    select(region)
    check()
    foods = {**load(fctcb, "c"), **load(wafct, "w")}
    wb = openpyxl.Workbook()
    ws = wb.active
    ws.title = "Plats"
    bold, wrap = Font(bold=True), Alignment(wrap_text=True, vertical="top")
    fill = PatternFill("solid", fgColor="FFF2CC")
    head = ["#", "Pays", "Plat", "Composition principale", "Priorité", "Portion servie estimée (g)",
            "Ingrédients pour 1 portion (g, crus)", "Variante retenue / remarque", "Autres noms (reconnaissance)",
            "kcal / portion", "Protéines (g)", "Lipides (g)", "Glucides (g)", "Fibres (g)", "Sel (g)",
            "kcal / 100 g servis", "Ingrédients trouvés", "Confiance", "Sources"]
    ws.append(head)
    for i, c in enumerate(ws[1]):
        c.font, c.alignment = bold, wrap
        if i >= 4:
            c.fill = fill

    cross = wb.create_sheet("Croisement tables")
    cross.append(["#", "Pays", "Plat", "Ingrédient", "Grammes", "Table", "Code", "Aliment officiel", "Statut",
                  "kcal/100 g", "kcal apportées", "Protéines (g)", "Lipides (g)", "Glucides (g)"])
    usage: dict[str, list] = defaultdict(list)
    totals = []

    for n in sorted(D):
        pays, plat, compo, prio, conf, portion, ingr, note, aliases, srcs = D[n]
        t = defaultdict(Decimal)
        found = total = 0
        parts = []
        for token in ingr.split():
            key, grams = token.split(":")
            g = Decimal(grams)
            code, label = V[key]
            usage[key].append(n)
            parts.append(f"{label} {grams}")
            total += 1
            if code is None:
                cross.append([n, pays, plat, label, float(g), "—", "", "", "absent des tables", None, None, None, None, None])
                continue
            ref = code.rstrip("~")
            food = foods[ref]
            found += 1
            k = num(food["ENERC(kcal)"]) * g / 100
            p, f, ch = (num(food[x]) * g / 100 for x in ("PROCNT(g)", "FAT(g)", "CHOAVLDF(g)"))
            t["kcal"] += k; t["p"] += p; t["f"] += f; t["c"] += ch
            t["fib"] += num(food["FIBTG(g)"]) * g / 100
            t["na"] += num(food["NA(mg)"]) * g / 100
            if key == "sel":
                t["sel"] += g
            cross.append([n, pays, plat, label, float(g), TABLE[ref[0]][1], ref.split(":", 1)[1],
                          food["Nom du produit en Français"], "approché" if code.endswith("~") else "exact",
                          float(num(food["ENERC(kcal)"])), round(float(k), 1), round(float(p), 1), round(float(f), 1),
                          round(float(ch), 1)])
        salt = t["na"] * Decimal("2.5") / 1000 + t["sel"]
        ws.append([n, pays, plat, compo, PRIO[prio], portion, " ; ".join(parts), note, aliases, round(float(t["kcal"])),
                   round(float(t["p"]), 1), round(float(t["f"]), 1), round(float(t["c"]), 1), round(float(t["fib"]), 1),
                   round(float(salt), 1), round(float(t["kcal"]) * 100 / portion) if portion else None,
                   f"{found}/{total}", CONF[conf], " | ".join(srcs.split())])
        totals.append((n, pays, plat, round(float(t["kcal"])), portion))

    for row in ws.iter_rows(min_row=2):
        for c in row:
            c.alignment = wrap
    for col, w in {1: 6, 2: 16, 3: 30, 4: 60, 5: 12, 6: 12, 7: 70, 8: 35, 9: 35, 18: 22, 19: 12}.items():
        ws.column_dimensions[get_column_letter(col)].width = w
    ws.freeze_panes = "D2"
    ws.auto_filter.ref = ws.dimensions

    for c in cross[1]:
        c.font, c.fill = bold, fill
    cross.freeze_panes = "D2"
    cross.auto_filter.ref = cross.dimensions
    for col, w in zip("ABCDEFGHIJKLMN", (6, 16, 28, 40, 9, 30, 10, 60, 16, 10, 12, 12, 12, 12)):
        cross.column_dimensions[col].width = w

    cov = wb.create_sheet("Ingrédients")
    cov.append(["Ingrédient", "Table", "Code", "Aliment officiel", "Statut", "Nb de plats", "Plats (#)"])
    for key, (code, label) in sorted(V.items(), key=lambda kv: -len(usage[kv[0]])):
        if not usage[key]:
            continue
        ref = (code or "").rstrip("~")
        food = foods.get(ref)
        cov.append([label, TABLE[ref[0]][0] if food else "—", ref.split(":", 1)[1] if food else "",
                    food["Nom du produit en Français"] if food else "",
                    "absent" if code is None else ("approché" if code.endswith("~") else "exact"),
                    len(set(usage[key])), ", ".join(str(x) for x in sorted(set(usage[key]))[:60])])
    for c in cov[1]:
        c.font, c.fill = bold, fill
    for col, w in zip("ABCDEFG", (45, 16, 10, 60, 10, 10, 60)):
        cov.column_dimensions[col].width = w
    cov.freeze_panes = "B2"
    cov.auto_filter.ref = cov.dimensions

    src_ws = wb.create_sheet("Sources")
    src_ws.append(["Code", "Référence"])
    for k, v in SOURCES.items():
        src_ws.append([k, v])
    src_ws.column_dimensions["B"].width = 150
    for c in src_ws[1]:
        c.font = bold

    absent = sum(1 for r in cross.iter_rows(min_row=2, values_only=True) if r[8] == "absent des tables")
    approx = sum(1 for r in cross.iter_rows(min_row=2, values_only=True) if r[8] == "approché")
    lines = cross.max_row - 1
    readme = wb.create_sheet("Lisez-moi", 0)
    for line in [
        f"Plats de {LABEL} – compositions enrichies (version du 2026-12-30)",
        "",
        f"Feuille « Plats » : {len(D)} plats, 50 par pays pour {len(COUNTRIES)} pays ({', '.join(COUNTRIES)}). Colonnes A–D : identification ; colonnes jaunes : enrichissement, comme pour l'Afrique centrale.",
        "• Ingrédients : grammes CRUS et comestibles pour UNE portion adulte (méthode FAO/INFOODS des recettes) ; l'accompagnement (riz, foufou, tô…) est un plat à part, sauf mention « inclus ».",
        "• Exception : tô, kenkey, ogi, fura, foufou humide et attiéké sont comptés au poids CUIT, car la WAFCT 2019 les décrit cuits.",
        "• Tables : seules la FAO WAFCT 2019 et la CIFOR 2023 sont dans le dépôt. Hors Afrique de l'Ouest et centrale, beaucoup d'aliments sont donc « approchés » ; une table régionale (Kenya KFCT 2018, Tanzanie TFCT, Afrique du Sud SAFOODS, Maroc…) affinerait les valeurs.",
        "• Huile, bouillon cube et sel sont comptés à part : ce sont les premières sources d'erreur sur les kcal et le sel.",
        "• kcal, macronutriments et sel sont CALCULÉS depuis les tables officielles (feuille « Croisement tables »), jamais saisis.",
        "• Sucres et graisses saturées : non calculés, comme pour l'Afrique centrale.",
        "• Confiance : B = recette pesée publiée (WAFCT 2019, feuille 09, plats du Burkina Faso), C = estimation à partir de recettes types. Tout est à valider par un nutritionniste ou un référent pays avant publication (règle des quatre yeux).",
        "",
        "Feuille « Croisement tables » : une ligne par ingrédient, avec le code de l'aliment officiel.",
        "• Table prioritaire : FAO WAFCT 2019 (docs/meals_db/wafct2019.csv). Repli : CIFOR 2023 (fctcb2023.csv) pour les aliments que la WAFCT n'a pas.",
        f"• {lines} lignes : {approx} approchées (aliment voisin, à confirmer), {absent} absentes des tables (épices, aromates et produits locaux sans équivalent) ; les absents ne comptent pas dans les kcal.",
        "",
        "Feuille « Ingrédients » : couverture de chaque ingrédient par les tables, du plus utilisé au moins utilisé.",
        "Feuille « Sources » : références consultées.",
        "",
        f"Régénérer : python -I docs/meals_db/enrichissement-ouest/build_region.py {sys.argv[1]} docs/meals_db/wafct2019.csv docs/meals_db/fctcb2023.csv docs/meals_db/{os.path.basename(out)}",
    ]:
        readme.append([line])
    readme["A1"].font = Font(bold=True, size=14)
    readme.column_dimensions["A"].width = 160

    wb.save(out)
    print("plats", len(totals), "| croisement", lines, "absent", absent, "approché", approx)
    k100 = sorted(((round(k * 100 / p), n, pays, plat) for n, pays, plat, k, p in totals if p), reverse=True)
    print("kcal/100 g max", k100[:5])
    print("kcal/100 g min", k100[-5:])


if __name__ == "__main__":
    main(*sys.argv[1:5])
