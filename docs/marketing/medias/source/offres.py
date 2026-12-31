"""Affiches des offres Omeo Plus : forfaits mensuel et annuel, promos de -5 % à gratuit, forfaits offerts.

Usage : python offres.py <dossier_sortie> [--code CODE] [--fin "31 janvier"] [--plafond 500] [filtre ...]
Sans --fin, la mention de promo reste générique : ajoute la date et le plafond avant une diffusion payante.
Les prix viennent de PRICES (docs/produit/02-offres-quotas.md) : à aligner sur l'admin s'ils changent.
"""

import argparse
import json
import random
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

from brand import C, cover, font, gradient, logo, pill, text_block

HERE = Path(__file__).parent
PRICES = {"month": 4.49, "year": 46.99}
DISCOUNTS = [5, 10, 15, 20, 25, 30, 40, 50, 60, 75, 100]
GIFTS = ["7d", "1m", "1y"]
SIZES = {"post": (1080, 1350), "story": (1080, 1920)}
PHOTO = "ndole_3.jpg"  # CC0 : utilisable en publicité payante sans crédit
# Écran du téléphone des promos : un plat scanné par Omeo, un par palier (en boucle).
# Le crédit des photos CC BY-SA est inscrit en bas de l'image.
SCANS = [
    ("ndole_3.jpg", (0.5, 0.55), "ndole", ""),
    ("eru_2.jpg", (0.5, 0.5), "eru", "Photo : Étienne Talla, CC BY-SA 4.0"),
    ("ndole_4.jpg", (0.5, 0.5), "ndole", "Photo : Giftcup, CC BY-SA 4.0"),
    ("eru_4.jpg", (0.5, 0.5), "eru", "Photo : Giftcup, CC BY-SA 4.0"),
]
NUTRI = json.loads((HERE / "nutri.json").read_text(encoding="utf-8"))

T = {
    "fr": {
        "plus": "Omeo Plus",
        "month": "Mensuel", "year": "Annuel",
        "per_month": "/ mois", "per_year": "/ an",
        "month_hl": "Tout Omeo, mois après mois",
        "year_hl": "Une année pour mieux manger",
        "year_eq": "soit {p} par mois",
        "save": "Économise {n} %",
        "best": "Le plus avantageux",
        "flex": "Sans engagement",
        "perks": ["140 analyses photo par mois", "140 saisies vocales ou texte", "Recettes, exercices et programmes",
                  "Challenges sans limite", "Ta progression, sur toute la durée"],
        "cta_plan": "Passe à Plus",
        "found": "Plat reconnu", "macros": ("Protéines", "Glucides", "Lipides"),
        "chips": ("Scan photo", "Recettes", "Programmes"),
        "promo": "Promo", "promo_on": "sur Omeo Plus", "free_big": "Gratuit", "free_on": "Omeo Plus offert",
        "offered": "Offert",
        "code": "Code {c}",
        "cta_promo": "J'en profite",
        "mention": "Offre valable jusqu'au {fin}, dans la limite de {plafond} utilisations.",
        "mention_generic": "Offre à durée limitée. Conditions dans l'appli.",
        "gift_kicker": "Un cadeau pour toi",
        "gift_hl": {"7d": "7 jours de Plus, offerts", "1m": "1 mois de Plus, offert", "1y": "1 an de Plus, offert"},
        "gift_body": "Toutes les analyses, les recettes et les programmes. Sans payer, sans carte bancaire.",
        "gift_tag": {"7d": "7 jours", "1m": "1 mois", "1y": "1 an"},
        "cta_gift": "J'ouvre mon cadeau",
        "promise": "Scanne. Comprends. Mange mieux.",
    },
    "en": {
        "plus": "Omeo Plus",
        "month": "Monthly", "year": "Yearly",
        "per_month": "/ month", "per_year": "/ year",
        "month_hl": "All of Omeo, month after month",
        "year_hl": "One year to eat better",
        "year_eq": "that's {p} a month",
        "save": "Save {n}%",
        "best": "Best value",
        "flex": "Cancel anytime",
        "perks": ["140 photo scans a month", "140 voice or text entries", "Recipes, workouts and programs",
                  "Unlimited challenges", "Your progress, all the way"],
        "cta_plan": "Go Plus",
        "found": "Dish found", "macros": ("Protein", "Carbs", "Fat"),
        "chips": ("Photo scan", "Recipes", "Programs"),
        "promo": "Sale", "promo_on": "on Omeo Plus", "free_big": "Free", "free_on": "Omeo Plus on us",
        "offered": "Free",
        "code": "Code {c}",
        "cta_promo": "Grab it",
        "mention": "Offer valid until {fin}, limited to {plafond} uses.",
        "mention_generic": "Limited-time offer. Terms in the app.",
        "gift_kicker": "A gift for you",
        "gift_hl": {"7d": "7 days of Plus, on us", "1m": "1 month of Plus, on us", "1y": "1 year of Plus, on us"},
        "gift_body": "Every scan, recipe and program. Nothing to pay, no card needed.",
        "gift_tag": {"7d": "7 days", "1m": "1 month", "1y": "1 year"},
        "cta_gift": "Open my gift",
        "promise": "Scan it. Get it. Eat better.",
    },
}


def money(v: float, lang: str) -> str:
    return f"{v:.2f}".replace(".", ",") + " $" if lang == "fr" else f"${v:.2f}"


def mix(a, b, t: float):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def strike(d, xy, text, f, fill, anchor="ls"):
    d.text(xy, text, font=f, fill=fill, anchor=anchor)
    x0, y0, x1, y1 = d.textbbox(xy, text, font=f, anchor=anchor)
    ym = (y0 + y1) / 2 + 2
    d.line([x0 - 4, ym, x1 + 4, ym], fill=C["orange"], width=max(3, f.size // 11))


def check(d, x, y, s, color, bg):
    d.ellipse([x, y, x + s, y + s], fill=color)
    d.line([(x + s * 0.27, y + s * 0.52), (x + s * 0.44, y + s * 0.69), (x + s * 0.74, y + s * 0.34)],
           fill=bg, width=max(3, s // 7), joint="curve")


def decor(im, color, seed, n=22, top=0.0, bottom=1.0):
    """Confettis discrets (ronds et pastilles) dans les marges, toujours les mêmes pour une pièce donnée."""
    w, h = im.size
    rnd = random.Random(seed)
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    for _ in range(n):
        x, y = rnd.uniform(0, w), rnd.uniform(h * top, h * bottom)
        if w * 0.06 < x < w * 0.92:
            continue
        s = rnd.uniform(10, 26)
        a = rnd.randint(70, 170)
        if rnd.random() < 0.5:
            d.ellipse([x, y, x + s, y + s], fill=color + (a,))
        else:
            d.rounded_rectangle([x, y, x + s * 2.2, y + s * 0.8], radius=s * 0.4, fill=color + (a,))
    im.paste(ov, (0, 0), ov)


def footer(im, d, lang, text_color, mention, mention_color=None):
    w, h = im.size
    m = 80
    if mention:
        text_block(d, (w / 2, h - 78), mention, font(22), mention_color or text_color, w - 2 * m, 1.3, anchor="ma")
    d.text((m, h - 110 if mention else h - 80), "my-omeo.app", font=font(30, "Bold"), fill=text_color, anchor="ls")
    d.text((w - m, h - 110 if mention else h - 80), T[lang]["promise"], font=font(30, "Bold"), fill=text_color,
           anchor="rs")


# ───────────────────────── Forfaits ─────────────────────────


def plan(kind: str, lang: str, size) -> Image.Image:
    t = T[lang]
    w, h = size
    story = h > 1500
    bgc, head, ink = (C["cream"], C["brown"], C["ink"]) if kind == "month" else (C["ink"], C["cream"], C["cream"])
    im = Image.new("RGB", size, bgc)
    decor(im, C["orange"] if kind == "year" else C["sage"], 3 if kind == "year" else 4, 18, 0.1, 0.7)
    m = 80
    pw, phh, py0 = (400, 820, 170) if story else (330, 640, 150)
    phone(im, (w - m - pw + 20, py0, w - m + 20, py0 + phh), PHOTO, (0.5, 0.55), "ndole", lang)
    d = ImageDraw.Draw(im)
    logo(im, (m, 70), 52, head)
    pill(d, (w - m - d.textlength(t["plus"].upper(), font=font(26, "ExtraBold")) - 48, 72), t["plus"].upper(),
         font(26, "ExtraBold"), C["orange"], C["ink"], (24, 12))

    col = w - 2 * m - pw - 10
    y = py0 + 30
    pill(d, (m, y), t[kind].upper(), font(30, "ExtraBold"), C["sage"] if kind == "month" else C["orange"],
         C["cream"] if kind == "month" else C["ink"], (26, 12))
    y += 74
    d.text((m, y), t["best"] if kind == "year" else t["flex"], font=font(30, "Bold"),
           fill=C["orange"] if kind == "year" else C["sage"], anchor="la")
    y += 60
    y = text_block(d, (m, y), t[f"{kind}_hl"], font(66 if story else 58, "ExtraBold"), head, col, 1.04) + 30
    acc = C["sage"] if kind == "month" else C["orange"]

    def perks(y, x, fs, gap, s):
        for perk in t["perks"]:
            check(d, x, y - s / 2 + 2, s, acc, bgc)
            d.text((x + s + 20, y + 2), perk, font=fs, fill=ink, anchor="lm")
            y += gap
        return y

    if not story:
        perks(y + 20, m, font(25, "Bold"), 50, 34)

    # Carte prix, pleine largeur sous le téléphone
    y = py0 + phh + (60 if story else 44)
    card_h = 210 if kind == "year" else 170
    d.rounded_rectangle([m, y, w - m, y + card_h], radius=36, fill=C["orange"] if kind == "year" else C["brown"])
    price = money(PRICES[kind], lang)
    fp = font(120, "ExtraBold")
    pc = C["ink"] if kind == "year" else C["cream"]
    d.text((m + 44, y + 138), price, font=fp, fill=pc, anchor="ls")
    d.text((m + 44 + d.textlength(price, font=fp) + 18, y + 132), t[f"per_{kind}"], font=font(40, "Bold"), fill=pc,
           anchor="ls")
    if kind == "year":
        d.text((m + 46, y + 186), t["year_eq"].format(p=money(PRICES["year"] / 12, lang)), font=font(32, "Bold"),
               fill=C["ink"], anchor="ls")
        save = round((1 - PRICES["year"] / (PRICES["month"] * 12)) * 100)
        sf = font(30, "ExtraBold")
        st = t["save"].format(n=save)
        sw = d.textlength(st, font=sf) + 52
        d.rounded_rectangle([w - m - 34 - sw, y + 34, w - m - 34, y + 98], radius=32, fill=C["ink"])
        d.text((w - m - 34 - sw / 2, y + 66), st, font=sf, fill=C["orange"], anchor="mm")
    y += card_h + (60 if story else 36)
    if story:
        y = perks(y + 20, m, font(34, "Bold"), 62, 42) + 10
    pill(d, (m, y), t["cta_plan"], font(40, "ExtraBold"), C["orange"], C["ink"], (40, 22))
    footer(im, d, lang, head, "")
    d.rectangle([0, h - 22, w, h], fill=C["orange"])
    return im


def phone(im, box, img, focus, dish, lang):
    """Téléphone qui montre Omeo en plein scan : photo du plat, viseur, fiche du résultat."""
    t = T[lang]
    x0, y0, x1, y1 = box
    pw, phh = x1 - x0, y1 - y0
    r = round(pw * 0.15)
    sh = Image.new("L", im.size, 0)
    ImageDraw.Draw(sh).rounded_rectangle([x0 + 20, y0 + 40, x1 + 20, y1 + 40], radius=r, fill=120)
    im.paste((0, 0, 0), (0, 0), sh.filter(ImageFilter.GaussianBlur(40)))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle(box, radius=r, fill=(30, 28, 25), outline=(70, 66, 60), width=4)
    bz = round(pw * 0.04)
    sx0, sy0, sx1, sy1 = x0 + bz, y0 + bz, x1 - bz, y1 - bz
    sw, shh = sx1 - sx0, sy1 - sy0
    scr = cover(HERE / "photos" / img, sw, shh, focus)
    gradient(scr, 0.55, C["ink"], 200)
    gradient(scr, 0.85, C["ink"], 150, top=True)
    sd = ImageDraw.Draw(scr)
    u = sw / 100
    sd.rounded_rectangle([sw / 2 - 14 * u, 3 * u, sw / 2 + 14 * u, 9 * u], radius=3 * u, fill=(30, 28, 25))
    logo(scr, (6 * u, 13 * u), round(6 * u), C["cream"])
    # Viseur
    v0, v1, vy = 14 * u, 86 * u, 26 * u
    L, th = 14 * u, max(4, round(1.6 * u))
    for cx, cy, dx, dy in ((v0, vy, 1, 1), (v1, vy, -1, 1), (v0, vy + 72 * u, 1, -1), (v1, vy + 72 * u, -1, -1)):
        sd.line([(cx, cy), (cx + dx * L, cy)], fill=C["cream"], width=th)
        sd.line([(cx, cy), (cx, cy + dy * L)], fill=C["cream"], width=th)
    ff = font(round(4.6 * u), "ExtraBold")
    fw = sd.textlength(t["found"], font=ff) + 9 * u
    sd.rounded_rectangle([sw / 2 - fw / 2, vy + 66 * u, sw / 2 + fw / 2, vy + 77 * u], radius=6 * u, fill=C["sage"])
    sd.text((sw / 2, vy + 71.5 * u), t["found"], font=ff, fill=C["cream"], anchor="mm")
    # Fiche du résultat
    n = NUTRI[dish]
    cy0 = shh - 62 * u
    sd.rounded_rectangle([5 * u, cy0, sw - 5 * u, shh - 5 * u], radius=7 * u, fill=C["cream"])
    name = n[f"name_{lang}"]
    sd.text((11 * u, cy0 + 13 * u), name[0].upper() + name[1:], font=font(round(8 * u), "Black"), fill=C["brown"],
            anchor="ls")
    sd.text((11 * u, cy0 + 29 * u), f"{n['kcal']} kcal", font=font(round(12 * u), "Black"), fill=C["orange"],
            anchor="ls")
    cols = (n["protein"], n["carbs"], n["fat"])
    cw = (sw - 22 * u) / 3
    for i, (lab, val) in enumerate(zip(t["macros"], cols)):
        cx = 11 * u + i * cw
        sd.rounded_rectangle([cx, cy0 + 35 * u, cx + cw - 3 * u, cy0 + 52 * u], radius=4 * u,
                             fill=mix(C["cream"], C["sage"], 0.16))
        sd.text((cx + 3 * u, cy0 + 44 * u), f"{val} g", font=font(round(6 * u), "Black"), fill=C["ink"], anchor="ls")
        sd.text((cx + 3 * u, cy0 + 49.5 * u), lab, font=font(round(3.6 * u), "Bold"), fill=C["brown"], anchor="ls")
    mask = Image.new("L", (sw, shh), 0)
    ImageDraw.Draw(mask).rounded_rectangle([0, 0, sw, shh], radius=r - bz, fill=255)
    im.paste(scr, (sx0, sy0), mask)


# ───────────────────────── Promos ─────────────────────────


def tier(p: int):
    """Plus la remise monte, plus l'affiche chauffe : sauge, brun, orange, puis encre et orange pour la gratuité."""
    if p <= 15:
        return C["sage"], C["cream"], C["orange"]
    if p <= 30:
        return C["brown"], C["cream"], C["orange"]
    if p <= 60:
        return C["orange"], C["ink"], C["cream"]
    return C["ink"], C["cream"], C["orange"]


def promo(p: int, lang: str, size, code: str, mention: str) -> Image.Image:
    t = T[lang]
    w, h = size
    story = h > 1500
    bg, fg, acc = tier(p)
    im = Image.new("RGB", size, bg)
    decor(im, acc if bg != C["orange"] else C["cream"], p, 30 if story else 22, 0.12, 0.7)
    img, focus, dish, credit = SCANS[DISCOUNTS.index(p) % len(SCANS)]
    m = 80
    pw, phh, py0 = (490, 1010, 170) if story else (360, 690, 160)
    phone(im, (w - m - pw + 20, py0, w - m + 20, py0 + phh), img, focus, dish, lang)
    d = ImageDraw.Draw(im)
    logo(im, (m, 70), 52, fg)
    kf = font(28, "ExtraBold")
    kt = (t["promo"] + " · " + t["plus"]).upper()
    pill(d, (w - m - d.textlength(kt, font=kf) - 48, 72), kt, kf, acc, bg if acc != C["cream"] else C["ink"],
         (24, 12))

    free = p == 100
    col = w - 2 * m - pw - 10
    big = t["free_big"].upper() if free else f"-{p}%"
    bf = font(300, "Black")
    while d.textlength(big, font=bf) > col:
        bf = font(bf.size - 6, "Black")
    y = py0 + (150 if story else 90)
    tb = d.textbbox((m, y), big, font=bf, anchor="la")
    d.text((m - (tb[0] - m), y - (tb[1] - y)), big, font=bf, fill=fg, anchor="la")
    y += tb[3] - tb[1] + 30
    sub = t["free_on"] if free else t["promo_on"]
    y = text_block(d, (m, y), sub, font(56 if story else 50, "ExtraBold"),
                   acc if bg != C["orange"] else C["cream"], col, 1.05) + (50 if story else 34)
    fc = font(40, "ExtraBold")
    cta_fill, cta_ink = (C["ink"], C["cream"]) if bg == C["orange"] else (C["orange"], C["ink"])
    _, y2 = pill(d, (m, y), t["cta_promo"], fc, cta_fill, cta_ink, (40, 22))
    if code:
        d.text((m + 4, y2 + 30), t["code"].format(c=code), font=font(36, "ExtraBold"), fill=fg, anchor="la")
    y = py0 + phh + (70 if story else 44)

    # Carte des deux forfaits, prix barré et prix remisé
    row_h = 170 if story else 132
    card = [m, y, w - m, y + row_h * 2 + 10]
    d.rounded_rectangle(card, radius=40, fill=C["cream"])
    for i, kind in enumerate(("month", "year")):
        ry = y + 5 + i * row_h
        if i:
            d.line([m + 40, ry, w - m - 40, ry], fill=mix(C["cream"], C["brown"], 0.18), width=3)
        ry += (row_h - 150) // 2 if story else -6
        d.text((m + 44, ry + 62), t[kind], font=font(42, "ExtraBold"), fill=C["brown"], anchor="ls")
        if kind == "year":
            d.text((m + 44, ry + 104), t["best"], font=font(27, "Bold"), fill=C["sage"], anchor="ls")
        else:
            d.text((m + 44, ry + 104), t["flex"], font=font(27, "Bold"), fill=C["sage"], anchor="ls")
        old = money(PRICES[kind], lang)
        new = t["offered"] if free else money(PRICES[kind] * (1 - p / 100), lang)
        fn = font(66, "Black")
        d.text((w - m - 44, ry + 96), new, font=fn, fill=C["ink"], anchor="rs")
        nx = w - m - 44 - d.textlength(new, font=fn) - 26
        strike(d, (nx, ry + 90), old, font(36, "Bold"), mix(C["ink"], C["cream"], 0.45), anchor="rs")
        if not free:
            d.text((w - m - 44, ry + 128), t[f"per_{kind}"], font=font(24, "Bold"), fill=C["brown"], anchor="rs")

    if story:
        x, cy = m, card[3] + 60
        for c in t["chips"]:
            x, _ = pill(d, (x, cy), c, font(32, "ExtraBold"), mix(bg, fg, 0.16), fg, (30, 16))
            x += 16
    footer(im, d, lang, fg, mention + (f"  ·  {credit if lang == 'fr' else credit.replace('Photo :', 'Photo:')}" if credit else ""))
    return im


# ───────────────────────── Forfaits offerts ─────────────────────────


def gift_box(im, cx, cy, s):
    """Paquet cadeau dessiné : boîte crème, ruban orange, nœud, ombre douce."""
    ov = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    bw, bh, lh = s, s * 0.72, s * 0.24
    x0, y0 = cx - bw / 2, cy - bh / 2 + lh / 2
    d.ellipse([x0 + bw * 0.05, y0 + bh - 10, x0 + bw * 0.95, y0 + bh + s * 0.12], fill=(0, 0, 0, 70))
    d.rounded_rectangle([x0 + bw * 0.04, y0, x0 + bw * 0.96, y0 + bh], radius=s * 0.05, fill=C["cream"] + (255,))
    d.rectangle([x0 + bw * 0.04, y0, x0 + bw * 0.96, y0 + bh * 0.14], fill=mix(C["cream"], C["brown"], 0.12) + (255,))
    d.rounded_rectangle([x0 - bw * 0.03, y0 - lh, x0 + bw * 1.03, y0 + 4], radius=s * 0.05, fill=C["cream"] + (255,))
    rb = bw * 0.16
    d.rectangle([cx - rb / 2, y0 - lh, cx + rb / 2, y0 + bh], fill=C["orange"] + (255,))
    d.rectangle([x0 - bw * 0.03, y0 - lh * 0.62, x0 + bw * 1.03, y0 - lh * 0.22], fill=C["orange"] + (255,))
    for sign in (-1, 1):
        ex = cx + sign * s * 0.2
        d.ellipse([ex - s * 0.2, y0 - lh - s * 0.3, ex + s * 0.2, y0 - lh + s * 0.02], fill=C["orange"] + (255,))
        d.ellipse([ex - s * 0.1, y0 - lh - s * 0.2, ex + s * 0.1, y0 - lh - s * 0.06],
                  fill=mix(C["orange"], C["brown"], 0.45) + (255,))
    d.ellipse([cx - s * 0.08, y0 - lh - s * 0.12, cx + s * 0.08, y0 - lh + s * 0.04], fill=C["orange"] + (255,))
    im.paste(ov, (0, 0), ov)


def gift(dur: str, lang: str, size) -> Image.Image:
    t = T[lang]
    w, h = size
    story = h > 1500
    im = Image.new("RGB", size, C["brown"])
    m = 80
    pw, phh, py0 = (480, 1000, 170) if story else (340, 660, 150)
    px0 = w - m - pw + 20
    halo = Image.new("RGBA", size, (0, 0, 0, 0))
    hd = ImageDraw.Draw(halo)
    hx, hy = px0 + pw / 2, py0 + phh / 2
    for r, a in ((560, 20), (430, 28), (320, 36)):
        hd.ellipse([hx - r, hy - r, hx + r, hy + r], fill=C["orange"] + (a,))
    im.paste(halo, (0, 0), halo)
    decor(im, C["orange"], 7 + len(dur), 40 if story else 30, 0.08, 0.7)
    decor(im, C["cream"], 99 + len(dur), 24 if story else 16, 0.08, 0.7)
    phone(im, (px0, py0, px0 + pw, py0 + phh), PHOTO, (0.5, 0.55), "ndole", lang)
    gs = 250 if story else 200
    gift_box(im, px0 - gs * 0.05, py0 + phh * 0.56, gs)
    d = ImageDraw.Draw(im)
    logo(im, (m, 70), 52, C["cream"])
    tg = t["gift_tag"][dur].upper()
    tf = font(30, "ExtraBold")
    pill(d, (w - m - d.textlength(tg, font=tf) - 48, 72), tg, tf, C["orange"], C["ink"], (24, 12))

    col = px0 - m - 30
    y = py0 + 40
    text_block(d, (m, y), t["gift_kicker"].upper(), font(32, "ExtraBold"), C["orange"], col, 1.2)
    y += 110
    hf = font(84 if story else 70, "Black")
    while max(d.textlength(wd, font=hf) for wd in t["gift_hl"][dur].split()) > col:
        hf = font(hf.size - 4, "Black")
    text_block(d, (m, y), t["gift_hl"][dur], hf, C["cream"], col, 1.04)

    y = py0 + phh + (90 if story else 60)
    y = text_block(d, (m, y), t["gift_body"], font(38 if story else 32), C["cream"], w - 2 * m, 1.35) + \
        (40 if story else 26)
    if story:
        x = m
        for c in t["chips"]:
            x, y2 = pill(d, (x, y), c, font(32, "ExtraBold"), mix(C["brown"], C["cream"], 0.16), C["cream"], (30, 16))
            x += 16
        y = y2 + 40
    pill(d, (m, y), t["cta_gift"], font(44, "ExtraBold"), C["orange"], C["ink"], (44, 24))
    footer(im, d, lang, C["cream"], "")
    d.rectangle([0, h - 22, w, h], fill=C["orange"])
    return im


# ───────────────────────── Sortie ─────────────────────────


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("out")
    ap.add_argument("--code", default="")
    ap.add_argument("--fin", default="")
    ap.add_argument("--plafond", default="")
    ap.add_argument("only", nargs="*")
    a = ap.parse_args()
    out = Path(a.out)

    def emit(im, name):
        if a.only and not any(name.startswith(o) for o in a.only):
            return
        path = out / name
        path.parent.mkdir(parents=True, exist_ok=True)
        im.convert("RGB").save(path, quality=93, optimize=True)
        print("ok", name, flush=True)

    for lang in ("fr", "en"):
        if a.fin and a.plafond:
            mention = T[lang]["mention"].format(fin=a.fin, plafond=a.plafond)
        else:
            mention = T[lang]["mention_generic"]
        for fmt, size in SIZES.items():
            for kind in ("month", "year"):
                emit(plan(kind, lang, size), f"forfaits/{fmt}-plan-{kind}_{lang}.jpg")
            for p in DISCOUNTS:
                tag = "gratuit" if p == 100 else f"{p:02d}"
                emit(promo(p, lang, size, a.code, mention), f"promos/{fmt}-promo-{tag}_{lang}.jpg")
            for dur in GIFTS:
                emit(gift(dur, lang, size), f"cadeaux/{fmt}-gift-{dur}_{lang}.jpg")


if __name__ == "__main__":
    main()
