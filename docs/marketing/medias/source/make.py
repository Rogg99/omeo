"""Génère les visuels et les vidéos de lancement Omeo (Cameroun) à partir des photos libres de Commons."""

import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

import video
from brand import C, cover, font, gradient, logo, pill, qr, soft_shadow, text_block, text_height

HERE = Path(__file__).parent
SRC = HERE / "photos"
OUT = Path(sys.argv[1])
ONLY = set(sys.argv[2:])
URL = "https://my-omeo.app"
used: dict[str, list[str]] = {}

# Valeurs calculées depuis api/seeds/demo (dishes.yaml × foods.yaml), pour la portion de la fiche du plat.
NUTRI = json.loads((HERE / "nutri.json").read_text(encoding="utf-8"))


def photo(name: str, w: int, h: int, focus=(0.5, 0.5), piece: str = "") -> Image.Image:
    used.setdefault(name, []).append(piece)
    return cover(SRC / name, w, h, focus)


def save(im: Image.Image, rel: str) -> None:
    path = OUT / rel
    path.parent.mkdir(parents=True, exist_ok=True)
    if path.suffix == ".pdf":
        im.convert("RGB").save(path, resolution=150)
    else:
        im.convert("RGB").save(path, quality=92, optimize=True)
    print("ok", rel, flush=True)


def want(code: str) -> bool:
    return not ONLY or any(code.startswith(o) for o in ONLY)


# ───────────────────────── Mises en page ─────────────────────────


def photo_hero(*, size, img, focus, kicker, headline, body, cta, piece, dark=C["ink"], accent=C["orange"],
               start=0.38, cta_fill=None, extra=None) -> Image.Image:
    """Photo plein cadre, dégradé sombre en bas, texte crème."""
    w, h = size
    im = photo(img, w, h, focus, piece)
    gradient(im, start, dark)
    gradient(im, 0.82, dark, 150, top=True)
    d = ImageDraw.Draw(im)
    m = round(w * 0.075)
    logo(im, (m, round(m * 0.9)), round(w * 0.045), C["cream"])
    hs, bs = round(w * (0.083 if h > w else 0.068)), round(w * (0.036 if h > w else 0.032))
    fh, fb, fk = font(hs, "ExtraBold"), font(bs), font(round(bs * 0.82), "Bold")
    tw = w - 2 * m
    block = text_height(d, headline, fh, tw, 1.05) + text_height(d, body, fb, tw, 1.35) + round(bs * 5.2)
    y = h - m - block - (round(bs * 1.2) if kicker else 0)
    if kicker:
        pill(d, (m, y), kicker.upper(), fk, accent, C["ink"] if accent == C["orange"] else C["cream"], (22, 10))
        y += round(bs * 2.2)
    y = text_block(d, (m, y), headline, fh, C["cream"], tw, 1.05) + round(bs * 0.5)
    y = text_block(d, (m, y), body, fb, C["cream"], tw, 1.35) + round(bs * 0.9)
    if cta:
        pill(d, (m, y), cta, font(bs, "ExtraBold"), cta_fill or accent, C["ink"], (34, 18))
    if extra:
        extra(im, d)
    return im


def split_card(*, size, img, focus, headline, body, cta, piece, panel=C["cream"], head=C["brown"], ink=C["ink"],
               accent=C["orange"], ratio=0.56, chips=None, note="", kicker="") -> Image.Image:
    """Photo en haut, panneau uni en bas avec le texte."""
    w, h = size
    ph = round(h * ratio)
    im = Image.new("RGB", size, panel)
    im.paste(photo(img, w, ph, focus, piece), (0, 0))
    d = ImageDraw.Draw(im)
    m = round(w * 0.075)
    d.rectangle([0, ph - 10, w, ph], fill=accent)
    bs = round(w * 0.032)
    fh, fb = font(round(w * 0.072), "ExtraBold"), font(bs)
    y = ph + round(m * 0.7)
    if kicker:
        d.text((m, y), kicker.upper(), font=font(round(bs * 0.85), "ExtraBold"), fill=accent)
        y += round(bs * 1.6)
    y = text_block(d, (m, y), headline, fh, head, w - 2 * m, 1.05) + round(bs * 0.4)
    if chips:
        x = m
        for label in chips:
            x2, y2 = pill(d, (x, y), label, font(round(bs * 0.95), "ExtraBold"), head, panel, (24, 12))
            x = x2 + 16
        y = y2 + round(bs * 0.7)
    y = text_block(d, (m, y), body, fb, ink, w - 2 * m, 1.32)
    fc = font(bs, "ExtraBold")
    if cta:
        d.text((m, h - m * 0.9), cta + "", font=fc, fill=accent if accent != C["orange"] or panel != C["cream"]
               else C["brown"], anchor="ls")
    if note:
        d.text((m, h - m * 0.9 - bs * 1.5), note, font=font(round(bs * 0.62)), fill=ink, anchor="ls")
    logo(im, (w - m, round(h - m * 0.9 - bs * 0.95)), round(bs * 1.05), head, anchor="r")
    return im


# ───────────────────────── Pièces ─────────────────────────


def visuals() -> None:
    nd, er = NUTRI["ndole"], NUTRI["eru"]
    if want("post-dish-truth"):
        for key, img, focus, body in (
            ("ndole", "ndole_3.jpg", (0.5, 0.62),
             "Les feuilles de ndolé apportent des légumes verts. Le plantain, c'est l'énergie : ajuste la portion à ta journée."),
            ("eru", "eru_2.jpg", (0.5, 0.45),
             "Plein de légumes. Pour un repas plus léger, un peu moins d'huile dans la sauce."),
        ):
            n = NUTRI[key]
            for loc, head, note, cta in (
                ("fr", f"Ton {n['name_fr']}, en vrai", "Estimation pour une portion moyenne, d'après la photo.",
                 "Scanne le tien sur Omeo"),
                ("en", f"Your {n['name_en']}, for real", "Estimate for an average portion, from the photo.",
                 "Scan yours with Omeo"),
            ):
                b = body if loc == "fr" else n["tip_en"]
                chips = [f"{n['kcal']} kcal", f"{n['protein']} g {'protéines' if loc == 'fr' else 'protein'}"]
                im = split_card(size=(1080, 1350), img=img, focus=focus, headline=head, body=b, cta=cta,
                                piece=f"post-dish-truth-{key}", chips=chips, note=note,
                                kicker="Ce que contient ton plat" if loc == "fr" else "What's in your plate")
                save(im, f"visuels/post-dish-truth_{key}_{loc}.jpg")

    if want("post-waitlist"):
        for loc, k, hl, body, cta in (
            ("fr", "Bientôt au Cameroun", "L'appli qui connaît enfin ton ndolé",
             "Une photo de ton assiette, et Omeo te dit ce que tu manges vraiment.", "Rejoins la liste d'attente"),
            ("en", "Coming soon to Cameroon", "The app that finally knows your ndolé",
             "One photo of your plate, and Omeo tells you what you really eat.", "Join the waitlist"),
        ):
            save(photo_hero(size=(1080, 1350), img="ndole_4.jpg", focus=(0.5, 0.35), kicker=k, headline=hl,
                            body=body, cta=cta, piece="post-waitlist", start=0.3),
                 f"visuels/post-waitlist_{loc}.jpg")
            save(photo_hero(size=(1080, 1920), img="eru_2.jpg", focus=(0.42, 0.5), kicker=k,
                            headline="Bientôt : Omeo" if loc == "fr" else "Soon: Omeo",
                            body="Pensée pour nos plats. Sois parmi les premiers à l'essayer." if loc == "fr"
                            else "Made for our food. Be among the first to try it.",
                            cta="Lien en bio" if loc == "fr" else "Link in bio", piece="story-waitlist", start=0.4),
                 f"visuels/story-waitlist_{loc}.jpg")

    if want("post-true-false"):
        q = ("Le plantain fait grossir.", "Faux.",
             "C'est une bonne source d'énergie et de fibres. Tout dépend de la portion et de la cuisson : bouilli ou braisé, il est plus léger que frit.")
        im = split_card(size=(1080, 1350), img="plantain_2.jpg", focus=(0.5, 0.45), headline=f"« {q[0]} »",
                        body="Vrai ou faux ? Réponse sur l'image suivante.", cta="Glisse pour la réponse",
                        piece="post-true-false", panel=C["sage"], head=C["cream"], ink=C["cream"],
                        kicker="Vrai ou faux ?", ratio=0.5)
        save(im, "visuels/post-true-false_plantain_1.jpg")
        im = Image.new("RGB", (1080, 1350), C["sage"])
        d = ImageDraw.Draw(im)
        d.text((80, 300), q[1], font=font(200, "Black"), fill=C["cream"])
        text_block(d, (80, 560), q[2], font(46, "SemiBold"), C["cream"], 920, 1.35)
        d.text((80, 1250), "Le quiz est dans Omeo", font=font(40, "ExtraBold"), fill=C["cream"], anchor="ls")
        logo(im, (1000, 1215), 42, C["cream"], anchor="r")
        d.rectangle([0, 0, 1080, 14], fill=C["orange"])
        save(im, "visuels/post-true-false_plantain_2.jpg")

    if want("post-referral"):
        save(split_card(size=(1080, 1350), img="eru_4.jpg", focus=(0.5, 0.5),
                        headline="Mieux manger, c'est mieux à deux",
                        body="Invite un ami sur Omeo : vous gagnez chacun des jours de Plus.",
                        cta="Ton lien est dans l'appli", piece="post-referral", accent=C["sage"],
                        kicker="Parrainage"), "visuels/post-referral_fr.jpg")

    if want("story-moment"):
        save(photo_hero(size=(1080, 1920), img="ndole_3.jpg", focus=(0.5, 0.5), kicker="1er janvier",
                        headline="Nouvelle année, nouveaux réflexes",
                        body="21 jours, un repas scanné par jour. C'est tout.", cta="Je relève le défi",
                        piece="story-moment-new-year", dark=C["brown"]), "visuels/story-moment_new-year_fr.jpg")
        save(photo_hero(size=(1080, 1920), img="baton_manioc_1.jpg", focus=(0.5, 0.5), kicker="20 mai",
                        headline="Le Cameroun dans l'assiette",
                        body="Ndolé, eru, koki, bâton de manioc : cette semaine, on célèbre nos plats.",
                        cta="Bonne fête nationale !", piece="story-moment-cm-national-day", dark=C["sage"],
                        start=0.35), "visuels/story-moment_cm-national-day_fr.jpg")
        save(photo_hero(size=(1080, 1920), img="sauce_arachide_1.jpg", focus=(0.5, 0.5), kicker="Black Friday",
                        headline="Notre plus belle offre de l'année",
                        body="Omeo Plus, à prix doux, pour quelques jours seulement.", cta="Bientôt dans l'appli",
                        piece="story-promo-black-friday", dark=C["ink"]), "visuels/story-promo_black-friday_fr.jpg")

    if want("banner"):
        for name, size in (("banner-store_play_1024x500", (1024, 500)), ("banner-store_1500x500", (1500, 500))):
            w, h = size
            im = Image.new("RGB", size, C["cream"])
            pw = round(w * 0.48)
            im.paste(photo("ndole_3.jpg", pw, h, (0.5, 0.6), name), (w - pw, 0))
            d = ImageDraw.Draw(im)
            d.rectangle([w - pw - 8, 0, w - pw, h], fill=C["orange"])
            m = round(h * 0.15)
            logo(im, (m, m), round(h * 0.09), C["brown"])
            y = text_block(d, (m, round(h * 0.36)), "Scanne. Comprends.\nMange mieux.",
                           font(round(h * 0.11), "ExtraBold"), C["brown"], w - pw - 2 * m, 1.08)
            text_block(d, (m, y + 14), "L'appli qui connaît nos plats.", font(round(h * 0.055)), C["ink"],
                       w - pw - 2 * m)
            save(im, f"visuels/{name}_fr.jpg")

    if want("poster"):
        posters()


def posters() -> None:
    w, h = 2480, 3508  # A4 à 300 dpi (imprimable en A3 par mise à l'échelle)
    for code, img, focus, kicker, hl, body, url in (
        ("poster-waitlist-qr", "ndole_3.jpg", (0.5, 0.55), "Bientôt au Cameroun", "Ton plat, en une photo",
         "Omeo reconnaît les plats camerounais et t'aide à mieux manger, sans jugement. Scanne le QR pour être prévenu du lancement.",
         f"{URL}/?utm_source=affiche&utm_campaign=waitlist"),
        ("poster-partner-qr_salle", "eru_2.jpg", (0.5, 0.45), "Offert par ta salle",
         "Ton entraînement commence dans l'assiette",
         "Scanne tes repas avec Omeo. Demande le code à l'accueil : des jours de Plus t'attendent.",
         f"{URL}/?utm_source=partenaire&utm_campaign=salle"),
        ("poster-partner-qr_pharmacie", "eru_4.jpg", (0.5, 0.5), "En pharmacie", "Mieux manger, au quotidien",
         "Omeo t'aide à connaître ce que tu manges, plat local après plat local. Demande le code au comptoir.",
         f"{URL}/?utm_source=partenaire&utm_campaign=pharmacie"),
    ):
        im = Image.new("RGB", (w, h), C["ink"])
        ph = round(h * 0.5)
        im.paste(photo(img, w, ph, focus, code), (0, 0))
        g = Image.new("RGB", (w, ph))
        g.paste(im.crop((0, 0, w, ph)))
        gradient(g, 0.6, C["ink"], 255)
        gradient(g, 0.8, C["ink"], 170, top=True)
        im.paste(g, (0, 0))
        d = ImageDraw.Draw(im)
        m = 200
        logo(im, (m, 170), 120, C["cream"])
        y = ph + 40
        pill(d, (m, y), kicker.upper(), font(64, "ExtraBold"), C["orange"], C["ink"], (48, 22))
        y += 200
        y = text_block(d, (m, y), hl, font(210, "ExtraBold"), C["cream"], w - 2 * m, 1.04) + 40
        text_block(d, (m, y), body, font(86), C["cream"], w - 2 * m - 820, 1.38)
        q = qr(url, 680, C["ink"], C["cream"])
        qx, qy = w - m - 680, h - m - 680 - 120
        d.rounded_rectangle([qx - 40, qy - 40, qx + 720, qy + 720], radius=40, fill=C["cream"])
        im.paste(q, (qx, qy))
        d.text((qx + 340, qy + 790), "Scanne-moi", font=font(72, "ExtraBold"), fill=C["orange"], anchor="mm")
        d.text((m, h - m), "my-omeo.app", font=font(72, "Bold"), fill=C["cream"], anchor="ls")
        d.rectangle([0, h - 40, w, h], fill=C["orange"])
        save(im, f"affiches/{code}_fr.pdf")
        prev = im.copy()
        prev.thumbnail((1240, 1754))
        save(prev, f"affiches/{code}_fr_apercu.jpg")


# ───────────────────────── Vidéos ─────────────────────────


def bg(img, size, focus=(0.5, 0.5), dim=0, color=C["ink"], piece=""):
    w, h = size
    b = photo(img, round(w * 1.12), round(h * 1.12), focus, piece)
    if dim:
        b = Image.blend(b, Image.new("RGB", b.size, color), dim)
    return b


def caption_overlay(size, text, *, kicker="", pos="bottom", sizek=1.0, sub="", plate=True, lg=True):
    w, h = size
    ov = video.overlay_canvas(size)
    d = ImageDraw.Draw(ov)
    m = round(min(w, h) * 0.075)
    fs = round(min(w, h) * 0.085 * sizek)
    fh, fsb = font(fs, "ExtraBold"), font(round(fs * 0.45), "SemiBold")
    tw = w - 2 * m - 60
    th = text_height(d, text, fh, tw, 1.06) + (text_height(d, sub, fsb, tw, 1.3) + 20 if sub else 0)
    th += round(fs * 1.1) if kicker else 0
    y0 = {"bottom": h - m * 2.6 - th, "center": (h - th) / 2, "top": m * 3}[pos]
    if plate:
        soft_shadow_rgba(ov, [m - 30, y0 - 40, w - m + 30, y0 + th + 40])
        d.rounded_rectangle([m - 30, y0 - 40, w - m + 30, y0 + th + 40], radius=36, fill=(*C["ink"], 205))
    y = y0
    if kicker:
        d.text((m + 10, y), kicker.upper(), font=font(round(fs * 0.42), "ExtraBold"), fill=C["orange"])
        y += round(fs * 1.1) - round(fs * 0.4)
    y = text_block(d, (m + 10, y), text, fh, C["cream"], tw, 1.06)
    if sub:
        text_block(d, (m + 10, y + 20), sub, fsb, C["cream"], tw, 1.3)
    if lg:
        logo(ov, (w - m, h - m * 1.4), round(min(w, h) * 0.04), C["cream"], anchor="r")
    return ov


def soft_shadow_rgba(ov, box):
    pass  # l'ombre est inutile sur un calque translucide ; gardé pour la lisibilité du code.


def end_card(size, line1, line2, color=C["brown"]):
    w, h = size
    b = Image.new("RGB", (round(w * 1.12), round(h * 1.12)), color)
    ov = video.overlay_canvas(size)
    d = ImageDraw.Draw(ov)
    s = min(w, h)
    logo(ov, (w / 2, h * 0.36), round(s * 0.12), C["cream"], anchor="m")
    text_block(d, (w / 2, h * 0.36 + s * 0.24), line1, font(round(s * 0.07), "ExtraBold"), C["cream"], w * 0.85,
               1.1, anchor="ma")
    pill_center(d, (w / 2, h * 0.36 + s * 0.48), line2, font(round(s * 0.042), "ExtraBold"))
    return b, ov


def pill_center(d, xy, text, f):
    x, y = xy
    tw = d.textlength(text, font=f)
    hh = f.size + 40
    d.rounded_rectangle([x - tw / 2 - 40, y, x + tw / 2 + 40, y + hh], radius=hh // 2, fill=C["orange"])
    d.text((x, y + hh / 2), text, font=f, fill=C["ink"], anchor="mm")


def scan_overlay(size, label):
    """Viseur de scan stylisé (repères d'angle) et étiquette du plat reconnu."""
    w, h = size
    ov = video.overlay_canvas(size)
    d = ImageDraw.Draw(ov)
    s = round(min(w, h) * 0.62)
    x0, y0 = (w - s) / 2, (h - s) / 2 - h * 0.04
    L, t = s * 0.16, 12
    for cx, cy, dx, dy in ((x0, y0, 1, 1), (x0 + s, y0, -1, 1), (x0, y0 + s, 1, -1), (x0 + s, y0 + s, -1, -1)):
        d.line([(cx, cy), (cx + dx * L, cy)], fill=C["cream"], width=t)
        d.line([(cx, cy), (cx, cy + dy * L)], fill=C["cream"], width=t)
    f = font(round(min(w, h) * 0.05), "ExtraBold")
    tw = d.textlength(label, font=f)
    py = y0 + s + 50
    d.rounded_rectangle([w / 2 - tw / 2 - 40, py, w / 2 + tw / 2 + 40, py + f.size + 44], radius=40,
                        fill=C["cream"])
    d.text((w / 2, py + (f.size + 44) / 2), label, font=f, fill=C["brown"], anchor="mm")
    return ov


def facts_overlay(size, n, loc):
    w, h = size
    ov = video.overlay_canvas(size)
    d = ImageDraw.Draw(ov)
    s = min(w, h)
    m = round(s * 0.075)
    cw = w - 2 * m
    p = round(s * 0.06)
    tip = n["tip_fr" if loc == "fr" else "tip_en"]
    tw = (w - 2 * m if h > w else round(s * 0.8)) - 2 * p
    ch = round(p + s * 0.2 + 4 * s * 0.085 + s * 0.01
               + text_height(d, tip, font(round(s * 0.036), "SemiBold"), tw, 1.3) + s * 0.07 + p * 0.7)
    y0 = round(h * 0.5 - ch / 2) if h > w else round((h - ch) / 2)
    x0 = m if h > w else round(w - m - s * 0.8)
    cw = cw if h > w else round(s * 0.8)
    d.rounded_rectangle([x0, y0, x0 + cw, y0 + ch], radius=44, fill=(*C["cream"], 245))
    d.text((x0 + p, y0 + p), n["name_fr" if loc == "fr" else "name_en"], font=font(round(s * 0.07), "ExtraBold"),
           fill=C["brown"])
    d.text((x0 + p, y0 + p + s * 0.11), "Pour une portion" if loc == "fr" else "Per portion",
           font=font(round(s * 0.034)), fill=C["ink"])
    rows = [("Calories", f"{n['kcal']} kcal"),
            ("Protéines" if loc == "fr" else "Protein", f"{n['protein']} g"),
            ("Glucides" if loc == "fr" else "Carbs", f"{n['carbs']} g"),
            ("Lipides" if loc == "fr" else "Fat", f"{n['fat']} g")]
    y = y0 + p + s * 0.2
    for label, val in rows:
        d.text((x0 + p, y), label, font=font(round(s * 0.045), "SemiBold"), fill=C["ink"])
        d.text((x0 + cw - p, y), val, font=font(round(s * 0.045), "ExtraBold"), fill=C["brown"], anchor="ra")
        y += s * 0.085
        d.line([(x0 + p, y - s * 0.02), (x0 + cw - p, y - s * 0.02)], fill=(*C["brown"], 50), width=3)
    text_block(d, (x0 + p, y + s * 0.01), tip, font(round(s * 0.036), "SemiBold"), C["sage"], cw - 2 * p, 1.3)
    note = ("Estimation pour une portion moyenne, d'après la photo." if loc == "fr"
            else "Estimate for an average portion, from the photo.")
    d.text((x0 + p, y0 + ch - p * 0.7), note, font=font(round(s * 0.025)), fill=C["ink"], anchor="ls")
    return ov


def videos() -> None:
    V = (1080, 1920)
    if want("video-dish-truth"):
        for key, img, focus in (("ndole", "ndole_3.jpg", (0.5, 0.6)), ("eru", "eru_2.jpg", (0.5, 0.45))):
            n = NUTRI[key]
            for loc in ("fr", "en"):
                hook = f"Ton {n['name_fr']}, en vrai ?" if loc == "fr" else f"Your {n['name_en']}, for real?"
                scan = "Une photo. Omeo le reconnaît." if loc == "fr" else "One photo. Omeo recognises it."
                cta1, cta2 = (("Scanne ton plat sur Omeo", "Bientôt sur Android") if loc == "fr"
                              else ("Scan your dish with Omeo", "Coming soon on Android"))
                piece = f"video-dish-truth-{key}"
                b_end, ov_end = end_card(V, cta1, cta2)
                scenes = [
                    {"bg": bg(img, V, focus, piece=piece), "seconds": 3.5, "caption": hook,
                     "overlay": caption_overlay(V, hook, kicker="Ce que contient ton plat" if loc == "fr"
                                                else "What's in your plate", pos="center", sizek=1.15)},
                    {"bg": bg(img, V, focus, dim=0.25, piece=piece), "seconds": 4.5, "caption": scan, "zoom": "out",
                     "overlay": composite(scan_overlay(V, f"{n['name_fr' if loc == 'fr' else 'name_en'].capitalize()} : {'reconnu' if loc == 'fr' else 'recognised'}"),
                                          caption_overlay(V, scan, pos="top", sizek=0.8, lg=False))},
                    {"bg": bg(img, V, focus, dim=0.55, piece=piece), "seconds": 8,
                     "caption": f"{n['kcal']} kcal · {n['protein']} g", "overlay": facts_overlay(V, n, loc)},
                    {"bg": b_end, "overlay": ov_end, "seconds": 4, "caption": f"{cta1}. {cta2}."},
                ]
                video.build(scenes, OUT / f"videos/video-dish-truth_{key}_{loc}.mp4", V, HERE / "_work" / piece)
                print("ok video", key, loc, flush=True)

    if want("video-true-false"):
        piece = "video-true-false-plantain"
        b_end, ov_end = end_card(V, "Teste tes connaissances dans Omeo", "Bientôt sur Android", C["sage"])
        scenes = [
            {"bg": bg("plantain_2.jpg", V, (0.3, 0.5), piece=piece), "seconds": 4,
             "caption": "« Le plantain fait grossir. » Vrai ou faux ?",
             "overlay": caption_overlay(V, "« Le plantain fait grossir. »", kicker="Vrai ou faux ?", pos="center")},
            {"bg": bg("plantain_2.jpg", V, (0.3, 0.5), dim=0.84, color=C["sage"], piece=piece), "seconds": 7,
             "zoom": "out", "caption": "Faux. Tout dépend de la portion et de la cuisson.",
             "overlay": caption_overlay(V, "Faux.", pos="center", sizek=1.6, plate=False,
                                        sub="C'est une bonne source d'énergie et de fibres. Tout dépend de la portion et de la cuisson : bouilli ou braisé, il est plus léger que frit.")},
            {"bg": b_end, "overlay": ov_end, "seconds": 4, "caption": "Teste tes connaissances dans Omeo."},
        ]
        video.build(scenes, OUT / "videos/video-true-false_plantain_fr.mp4", V, HERE / "_work" / piece)
        print("ok video vrai-faux", flush=True)

    if want("video-launch"):
        for fmt, size in (("9x16", V), ("16x9", (1920, 1080))):
            for loc in ("fr", "en"):
                piece = f"video-launch-{fmt}-{loc}"
                fr = loc == "fr"
                lines = [
                    ("ndole_3.jpg", (0.5, 0.6), "Ton ndolé, les autres applis ne le connaissent pas." if fr
                     else "Other apps don't know your ndolé.", 4),
                    ("eru_2.jpg", (0.5, 0.45), "Omeo le reconnaît en une photo." if fr
                     else "Omeo recognises it from one photo.", 4),
                    ("ndole_4.jpg", (0.5, 0.4), "Tu vois ce que tu manges vraiment." if fr
                     else "See what you really eat.", 4),
                    ("baton_manioc_1.jpg", (0.5, 0.5), "Pensée ici, pour nos plats." if fr
                     else "Made here, for our food.", 3.5),
                    ("sauce_arachide_1.jpg", (0.5, 0.5), "Ndolé, eru, sauce d'arachide…" if fr
                     else "Ndolé, eru, groundnut soup…", 3.5),
                ]
                scenes = []
                for i, (img, focus, text, sec) in enumerate(lines):
                    ov = caption_overlay(size, text, pos="bottom" if i % 2 == 0 else "center",
                                         sizek=0.95 if size[0] > size[1] else 1.0)
                    if i == 1:
                        ov = composite(scan_overlay(size, "Eru : reconnu" if fr else "Eru: recognised"), ov)
                    scenes.append({"bg": bg(img, size, focus, piece=piece), "overlay": ov, "seconds": sec,
                                   "caption": text, "zoom": "in" if i % 2 == 0 else "out"})
                if True:
                    n = NUTRI["ndole"]
                    scenes.insert(3, {"bg": bg("ndole_3.jpg", size, (0.5, 0.6), dim=0.55, piece=piece),
                                      "overlay": facts_overlay(size, n, loc), "seconds": 5,
                                      "caption": f"{n['kcal']} kcal · {n['protein']} g"})
                b_end, ov_end = end_card(size, "Scanne. Comprends. Mange mieux." if fr
                                         else "Scan it. Get it. Eat better.",
                                         "Bientôt sur Android" if fr else "Coming soon on Android")
                scenes.append({"bg": b_end, "overlay": ov_end, "seconds": 4.5,
                               "caption": "Omeo. Scanne. Comprends. Mange mieux." if fr
                               else "Omeo. Scan it. Get it. Eat better."})
                video.build(scenes, OUT / f"videos/video-launch_{fmt}_{loc}.mp4", size, HERE / "_work" / piece)
                print("ok video launch", fmt, loc, flush=True)


def composite(a, b):
    out = a.copy()
    out.alpha_composite(b)
    return out


if __name__ == "__main__":
    visuals()
    videos()
    (OUT / "_used.json").write_text(json.dumps(used, indent=2), encoding="utf-8")
