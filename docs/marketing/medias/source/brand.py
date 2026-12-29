"""Primitives de mise en page Omeo : couleurs, police Nunito, photo en cover, dégradé, logo, QR, texte."""

from pathlib import Path

import segno
from PIL import Image, ImageDraw, ImageFilter, ImageFont

HERE = Path(__file__).parent
FONT = str(HERE / "fonts" / "Nunito.ttf")
C = {
    "cream": (251, 248, 242),
    "brown": (91, 63, 44),
    "ink": (21, 20, 17),
    "sage": (86, 105, 77),
    "orange": (224, 123, 57),
}


def font(size: int, weight: str = "Regular") -> ImageFont.FreeTypeFont:
    f = ImageFont.truetype(FONT, size)
    f.set_variation_by_name(weight)
    return f


def cover(path: Path, w: int, h: int, focus: tuple[float, float] = (0.5, 0.5)) -> Image.Image:
    im = Image.open(path).convert("RGB")
    scale = max(w / im.width, h / im.height)
    im = im.resize((round(im.width * scale), round(im.height * scale)), Image.LANCZOS)
    x = round((im.width - w) * focus[0])
    y = round((im.height - h) * focus[1])
    return im.crop((x, y, x + w, y + h))


def gradient(im: Image.Image, start: float, color=C["ink"], max_alpha: int = 235, top: bool = False) -> None:
    """Dégradé vers le bas (ou le haut) pour garantir la lisibilité du texte sur la photo."""
    w, h = im.size
    mask = Image.new("L", (1, h))
    for y in range(h):
        t = (1 - y / h) if top else y / h
        a = 0 if t < start else min(max_alpha, int(max_alpha * ((t - start) / (1 - start)) ** 0.8 * 1.25))
        mask.putpixel((0, y), a)
    im.paste(Image.new("RGB", (w, h), color), (0, 0), mask.resize((w, h)))


def wrap(draw: ImageDraw.ImageDraw, text: str, f: ImageFont.FreeTypeFont, width: int) -> list[str]:
    lines: list[str] = []
    for para in text.split("\n"):
        line = ""
        for word in para.split():
            test = f"{line} {word}".strip()
            if draw.textlength(test, font=f) <= width:
                line = test
            else:
                if line:
                    lines.append(line)
                line = word
        lines.append(line)
    return lines


def text_block(draw, xy, text, f, fill, width, spacing=1.12, anchor="la") -> int:
    """Écrit un paragraphe ; renvoie le y sous le dernier trait."""
    x, y = xy
    for line in wrap(draw, text, f, width):
        draw.text((x, y), line, font=f, fill=fill, anchor=anchor)
        y += round(f.size * spacing)
    return y


def text_height(draw, text, f, width, spacing=1.12) -> int:
    return len(wrap(draw, text, f, width)) * round(f.size * spacing)


def mark(size: int, color, bg) -> Image.Image:
    """Marque Omeo (docs/brand/omeo-mark.svg) : un disque entamé en haut à droite."""
    s = 4
    im = Image.new("RGBA", (64 * s, 64 * s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([8 * s, 9 * s, 56 * s, 57 * s], fill=color)
    d.ellipse([39.5 * s, 6 * s, 58 * s, 24.5 * s], fill=(0, 0, 0, 0))
    return im.resize((size, size), Image.LANCZOS)


def logo(im: Image.Image, xy, height: int, color, anchor="l") -> None:
    """Marque et mot « omeo » en Nunito ExtraBold."""
    d = ImageDraw.Draw(im)
    f = font(round(height * 0.95), "ExtraBold")
    tw = d.textlength("omeo", font=f)
    total = height + round(height * 0.25) + tw
    x, y = xy
    if anchor == "r":
        x -= total
    elif anchor == "m":
        x -= total / 2
    m = mark(height, color, None)
    im.paste(m, (round(x), round(y)), m)
    d.text((x + height * 1.25, y + height * 0.5), "omeo", font=f, fill=color, anchor="lm")


def pill(draw, xy, text, f, fill, text_fill, pad=(28, 14)) -> tuple[int, int]:
    x, y = xy
    tw = draw.textlength(text, font=f)
    h = f.size + pad[1] * 2
    draw.rounded_rectangle([x, y, x + tw + pad[0] * 2, y + h], radius=h // 2, fill=fill)
    draw.text((x + pad[0], y + h / 2), text, font=f, fill=text_fill, anchor="lm")
    return round(x + tw + pad[0] * 2), y + h


def qr(url: str, size: int, dark=C["ink"], light=C["cream"]) -> Image.Image:
    q = segno.make(url, error="m")
    path = HERE / "_qr.png"
    q.save(path, scale=10, border=2, dark=dark, light=light)
    return Image.open(path).convert("RGB").resize((size, size), Image.NEAREST)


def soft_shadow(im: Image.Image, box, radius=40, blur=30, alpha=90) -> None:
    w, h = im.size
    sh = Image.new("L", (w, h), 0)
    ImageDraw.Draw(sh).rounded_rectangle(box, radius=radius, fill=alpha)
    sh = sh.filter(ImageFilter.GaussianBlur(blur))
    im.paste(Image.new("RGB", (w, h), (0, 0, 0)), (0, 0), sh)
