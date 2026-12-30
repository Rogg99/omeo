"""Enrichit Plats-Afrique-centrale.xlsx : compositions en grammes + croisement avec les tables officielles.

Usage : python -I build.py <xlsx entrée> <fctcb2023.csv> <wafct2019.csv> <xlsx sortie>
"""

import csv
import sys
from collections import Counter, defaultdict
from decimal import Decimal, InvalidOperation

import openpyxl
from openpyxl.styles import Alignment, Font, PatternFill
from openpyxl.utils import get_column_letter

import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from dishes import D  # noqa: E402
from vocab import V  # noqa: E402

SOURCES = {
    "P": "Ponka R. et al. (2016) Nutrient content of some Cameroonian traditional dishes, Food Sci Nutr 4(5):696-705 — https://pmc.ncbi.nlm.nih.gov/articles/PMC5011377/",
    "AF2": "Afrik.com, Ndolé de Miss Africa / Ndolé à la viande — https://www.afrik.com/ndole-de-miss-africa",
    "AF3": "Afrik.com, Niemboue, le poulet à la gabonaise (1 kg de sauce graine pour 6) — https://www.afrik.com/niemboue-le-poulet-a-la-gabonaise",
    "AF4": "Afrik.com, Pondu (saka-saka) — https://www.afrik.com/pondu-saka-saka",
    "NK": "Nkosi Agro, recettes ndolé et pondu — https://www.nkosiagro.com/en/blogs/blog-and-recipes/pondu-saka-saka",
    "CA": "Cuisine Atlas, maboké et saka-saka (Congo-Brazzaville) — https://cuisineatlas.com/african-cuisine/congolese-brazzaville/maboke/",
    "CR": "CountryReports, recettes du Gabon — https://countryreports.org/fr/country/Gabon/recipes/496",
    "CC": "Congo Cookbook, moambe et nyembwe — https://www.congocookbook.com/sauce-recipes/moambe-sauce-and-nyembwe-sauce/",
    "SK": "Optimisation de la qualité sensorielle du saka-saka, African Journal of Biotechnology 23(5), 2024 — https://www.researchgate.net/publication/381041632",
    "MO": "Moutoula et al. (2023) Plats les plus consommés à Brazzaville, J. Appl. Biosci. — https://www.m.elewa.org/journals/wp-content/uploads/2023/10/5.Moutoula-1.pdf",
    "AB": "Macronutriments des repas courants d'Abéché (Tchad), Am. J. Public Health Res. 13(4), 2025 — https://pubs.sciepub.com/ajphr/13/4/3/",
    "PSF": "Portal São Francisco, calulu de peixe à moda de São Tomé — https://www.portalsaofrancisco.com.br/culinaria-sao-tome-e-principe/",
    "WP": "Wikipédia (Ndolé, Cameroonian cuisine, Moambe, Calulu) — https://en.wikipedia.org/wiki/Cameroonian_cuisine",
    "C": "Estimation : recettes types croisées, portion adulte standard (méthode docs/technique/seeding-plats.md)",
}
CONF = {"A": "A – proportions pesées publiées", "B": "B – recette publiée avec quantités", "C": "C – estimation (recettes types)"}
PRIO = {"Q": "Quotidien", "C": "Courant", "F": "Fête / occasionnel", "B": "Boisson", "X": "Condiment"}
NUTR = ["ENERC(kcal)", "PROCNT(g)", "FAT(g)", "CHOAVLDF(g)", "FIBTG(g)", "NA(mg)"]


def num(raw: str) -> Decimal:
    cleaned = (raw or "").strip().strip("[]()").replace(",", ".")
    try:
        return Decimal(cleaned)
    except InvalidOperation:
        return Decimal(0)


def load(path: str, source: str) -> dict[str, dict]:
    """Index code → ligne. Les codes en double reçoivent -b, -c… dans l'ordre d'apparition."""
    seen: Counter = Counter()
    index = {}
    for row in csv.DictReader(open(path, encoding="utf-8")):
        code = row["Code"].strip()
        seen[code] += 1
        key = code if seen[code] == 1 else f"{code}-{'abcdefgh'[seen[code] - 1]}"
        index[f"{source}:{key}"] = row
    return index


def main(src: str, fctcb: str, wafct: str, out: str) -> None:
    foods = {**load(fctcb, "c"), **load(wafct, "w")}
    wb = openpyxl.load_workbook(src)
    ws = wb.worksheets[0]
    ws.title = "Plats"

    head = ["Priorité", "Portion servie estimée (g)", "Ingrédients pour 1 portion (g, crus)", "Variante retenue / remarque",
            "Autres noms (reconnaissance)", "kcal / portion", "Protéines (g)", "Lipides (g)", "Glucides (g)", "Fibres (g)",
            "Sel (g)", "kcal / 100 g servis", "Ingrédients trouvés", "Confiance", "Sources"]
    first = ws.max_column + 1
    bold, wrap = Font(bold=True), Alignment(wrap_text=True, vertical="top")
    fill = PatternFill("solid", fgColor="FFF2CC")
    for i, h in enumerate(head):
        c = ws.cell(row=1, column=first + i, value=h)
        c.font, c.fill, c.alignment = bold, fill, wrap

    cross = wb.create_sheet("Croisement tables")
    cross.append(["#", "Pays", "Plat", "Ingrédient", "Grammes", "Table", "Code", "Aliment officiel", "Statut",
                  "kcal/100 g", "kcal apportées", "Protéines (g)", "Lipides (g)", "Glucides (g)"])
    usage: dict[str, list] = defaultdict(list)
    totals_check = []

    for row in ws.iter_rows(min_row=2):
        if row[0].value is None or row[2].value is None:
            continue
        n = int(row[0].value)
        pays, plat = row[1].value, row[2].value
        prio, conf, portion, ingr, note, aliases, srcs = D[n]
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
            approx = code.endswith("~")
            ref = code.rstrip("~")
            food = foods[ref]
            found += 1
            k = num(food["ENERC(kcal)"]) * g / 100
            p, f, ch = (num(food[x]) * g / 100 for x in ("PROCNT(g)", "FAT(g)", "CHOAVLDF(g)"))
            t["kcal"] += k; t["p"] += p; t["f"] += f; t["c"] += ch
            t["fib"] += num(food["FIBTG(g)"]) * g / 100
            t["na"] += num(food["NA(mg)"]) * g / 100
            if key == "sel":
                t["sel_ajoute"] += g
            table = "CIFOR 2023 (bassin du Congo)" if ref.startswith("c:") else "FAO WAFCT 2019 (repli)"
            cross.append([n, pays, plat, label, float(g), table, ref.split(":", 1)[1], food["Nom du produit en Français"],
                          "approché" if approx else "exact", float(num(food["ENERC(kcal)"])), round(float(k), 1),
                          round(float(p), 1), round(float(f), 1), round(float(ch), 1)])
        salt = t["na"] * Decimal("2.5") / 1000 + t["sel_ajoute"]
        values = [PRIO[prio], portion, " ; ".join(parts), note, aliases, round(float(t["kcal"])), round(float(t["p"]), 1),
                  round(float(t["f"]), 1), round(float(t["c"]), 1), round(float(t["fib"]), 1), round(float(salt), 1),
                  round(float(t["kcal"]) * 100 / portion) if portion else None, f"{found}/{total}", CONF[conf],
                  " | ".join(s for s in srcs.split()) ]
        for i, v in enumerate(values):
            ws.cell(row=row[0].row, column=first + i, value=v).alignment = wrap
        totals_check.append((n, plat, round(float(t["kcal"])), portion))

    widths = {first: 12, first + 1: 12, first + 2: 70, first + 3: 35, first + 4: 35, first + 13: 22, first + 14: 18}
    for col, w in widths.items():
        ws.column_dimensions[get_column_letter(col)].width = w
    ws.freeze_panes = "D2"
    ws.auto_filter.ref = ws.dimensions

    for c in cross[1]:
        c.font, c.fill = bold, fill
    cross.freeze_panes = "D2"
    cross.auto_filter.ref = cross.dimensions
    for col, w in zip("ABCDEFGHIJKLMN", (6, 22, 28, 34, 9, 26, 10, 60, 16, 10, 12, 12, 12, 12)):
        cross.column_dimensions[col].width = w

    cov = wb.create_sheet("Ingrédients")
    cov.append(["Ingrédient", "Table", "Code", "Aliment officiel", "Statut", "Nb de plats", "Plats (#)"])
    for key, (code, label) in sorted(V.items(), key=lambda kv: -len(usage[kv[0]])):
        if not usage[key]:
            continue
        ref = (code or "").rstrip("~")
        food = foods.get(ref)
        cov.append([label, ("CIFOR 2023" if ref.startswith("c:") else "FAO WAFCT 2019") if food else "—",
                    ref.split(":", 1)[1] if food else "", food["Nom du produit en Français"] if food else "",
                    "absent" if code is None else ("approché" if code.endswith("~") else "exact"),
                    len(set(usage[key])), ", ".join(str(x) for x in sorted(set(usage[key]))[:60])])
    for c in cov[1]:
        c.font, c.fill = bold, fill
    for col, w in zip("ABCDEFG", (40, 16, 10, 60, 10, 10, 60)):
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

    readme = wb.create_sheet("Lisez-moi", 0)
    for line in [
        "Plats d'Afrique centrale – compositions enrichies (version du 2026-12-30)",
        "",
        "Feuille « Plats » : colonnes A–D d'origine, colonnes jaunes ajoutées.",
        "• Ingrédients : grammes CRUS et comestibles pour UNE portion adulte (méthode FAO/INFOODS des recettes) ; l'accompagnement (foufou, riz, plantain…) est un plat à part, sauf mention.",
        "• Huile, bouillon cube et sel sont comptés à part : ce sont les premières sources d'erreur sur les kcal et le sel.",
        "• kcal, macronutriments et sel sont CALCULÉS depuis les tables officielles (feuille « Croisement tables »), jamais saisis.",
        "• Sucres et graisses saturées : absents des deux tables, donc non calculés.",
        "• Confiance : A = proportions pesées publiées (Ponka 2016), B = recette publiée avec quantités, C = estimation à partir de recettes types. Tout est à valider par un nutritionniste ou un référent pays avant publication (règle des quatre yeux).",
        "",
        "Feuille « Croisement tables » : une ligne par ingrédient, avec le code de l'aliment officiel.",
        "• Table prioritaire : CIFOR 2023 (bassin du Congo, docs/meals_db/fctcb2023.csv). Repli : FAO WAFCT 2019 (wafct2019.csv).",
        "• Statut : exact, approché (aliment voisin, à confirmer) ou absent (aucun équivalent : épices locales, mbongo, djansang, écorce de nkui, larves, calices d'hibiscus, pourpier, crème…). Les ingrédients absents ne comptent pas dans les kcal.",
        "• Codes CIFOR en double dans la source : suffixés -b, -c dans l'ordre d'apparition (20041, 11018, 7024, 12024, 12029).",
        "",
        "Feuille « Ingrédients » : couverture de chaque ingrédient par les tables, du plus utilisé au moins utilisé.",
        "Feuille « Sources » : références consultées.",
        "",
        "Contrôle : Koki (#55) calculé ≈ 135 kcal/100 g servis, à comparer aux 135,2 kcal/100 g mesurés par Ponka et al. (2016).",
    ]:
        readme.append([line])
    readme["A1"].font = Font(bold=True, size=14)
    readme.column_dimensions["A"].width = 160

    wb.save(out)
    koki = next(x for x in totals_check if x[0] == 55)
    print("Koki : kcal/portion", koki[2], "→ kcal/100 g", round(koki[2] * 100 / koki[3]))
    absent = sum(1 for r in cross.iter_rows(min_row=2, values_only=True) if r[8] == "absent des tables")
    approx = sum(1 for r in cross.iter_rows(min_row=2, values_only=True) if r[8] == "approché")
    print("lignes de croisement", cross.max_row - 1, "absent", absent, "approché", approx)
    kc = sorted(totals_check, key=lambda x: x[2])
    print("kcal/portion min", kc[:3], "max", kc[-3:])


if __name__ == "__main__":
    main(*sys.argv[1:5])
