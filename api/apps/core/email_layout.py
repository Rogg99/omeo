"""Gabarit des emails Omeo : HTML compatible messageries (tableaux, styles en ligne) et version texte.

Un email se décrit par une liste de blocs ; `render` produit le HTML et le texte brut à partir des mêmes
blocs, pour que les deux versions disent toujours la même chose. Tout texte est échappé : seuls les blocs
`Para` acceptent un gras explicite via `strong`.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from html import escape
from typing import Literal

from django.conf import settings
from django.utils.translation import gettext as _

Tone = Literal["sage", "warn", "danger", "orange", "neutral", "ink"]

CREAM = "#f6f1e7"
CARD = "#fffdf9"
LINE = "#e7dfd1"
INK = "#151411"
TEXT2 = "#5f5549"
TEXT3 = "#7a7064"
SAGE = "#43553c"
SAGE_DARK = "#33422f"
ORANGE = "#e2742b"
RED = "#b9422e"
FONT = "'DM Sans',Helvetica,Arial,sans-serif"
DISPLAY = "'Space Grotesk','DM Sans',Helvetica,Arial,sans-serif"

TONES: dict[Tone, tuple[str, str]] = {
    "sage": ("#e2e8da", SAGE_DARK),
    "warn": ("#f9efd9", "#8a5f0c"),
    "danger": ("#fbe9e5", RED),
    "orange": ("#fdf0e4", "#a4521a"),
    "neutral": (CREAM, TEXT2),
    "ink": ("#26241f", "#f4efe6"),
}
BUTTONS: dict[str, str] = {"sage": SAGE, "danger": RED, "orange": ORANGE}


@dataclass(frozen=True)
class Para:
    text: str
    strong: tuple[str, ...] = ()  # passages mis en gras (échappés comme le reste)


@dataclass(frozen=True)
class Button:
    label: str
    url: str
    tone: str = "sage"


@dataclass(frozen=True)
class Box:
    text: str
    tone: Tone = "neutral"


@dataclass(frozen=True)
class Rows:
    pairs: tuple[tuple[str, str], ...]


@dataclass(frozen=True)
class Steps:
    items: tuple[str, ...]


@dataclass(frozen=True)
class Small:
    text: str


@dataclass(frozen=True)
class Code:
    """Code à recopier (parrainage, promo), mis en évidence."""

    label: str
    value: str


Block = Para | Button | Box | Rows | Steps | Small | Code


@dataclass(frozen=True)
class Hero:
    big: str
    sub: str
    tone: Literal["sage", "orange"] = "sage"


@dataclass(frozen=True)
class Poster:
    """Affiche photo en tête (promotion). L'image est servie par une URL publique d'Omeo."""

    url: str
    alt: str


@dataclass(frozen=True)
class Email:
    subject: str
    eyebrow: str
    heading: str
    blocks: tuple[Block, ...]
    preheader: str = ""
    eyebrow_tone: Tone = "sage"
    hero: Hero | None = None
    poster: Poster | None = None
    footer: tuple[str, ...] = ()
    footer_link: tuple[str, str] | None = None  # (libellé, URL) : désinscription
    lang: str = "fr"
    extra_headers: dict[str, str] = field(default_factory=dict)


def _bold(text: str, strong: tuple[str, ...]) -> str:
    out = escape(text)
    for part in strong:
        safe = escape(part)
        out = out.replace(safe, f'<strong style="color:{INK};font-weight:600">{safe}</strong>', 1)
    return out


def _block_html(block: Block) -> str:  # noqa: PLR0911 - un rendu par bloc
    if isinstance(block, Para):
        return (
            f'<p style="margin:0;font-family:{FONT};font-size:16px;line-height:1.6;color:{TEXT2}">'
            f"{_bold(block.text, block.strong)}</p>"
        )
    if isinstance(block, Button):
        color = BUTTONS.get(block.tone, SAGE)
        url = escape(block.url, quote=True)
        return (
            '<table role="presentation" cellpadding="0" cellspacing="0" border="0"><tr>'
            f'<td style="border-radius:999px;background:{color}">'
            f'<a href="{url}" target="_blank" style="display:inline-block;padding:15px 28px;font-family:{FONT};'
            f'font-size:16px;font-weight:600;color:#fffdf9;text-decoration:none;border-radius:999px">'
            f"{escape(block.label)}</a></td></tr></table>"
        )
    if isinstance(block, Box):
        bg, fg = TONES[block.tone]
        return (
            f'<div style="background:{bg};color:{fg};border-radius:12px;padding:16px 18px;'
            f'font-family:{FONT};font-size:14px;line-height:1.55">{escape(block.text)}</div>'
        )
    if isinstance(block, Rows):
        cells = "".join(
            f'<tr><td style="padding:12px 16px;font-family:{FONT};font-size:15px;color:{TEXT3};'
            f'{"border-top:1px solid " + LINE + ";" if i else ""}">{escape(k)}</td>'
            f'<td align="right" style="padding:12px 16px;font-family:{FONT};font-size:15px;font-weight:600;'
            f'color:{INK};{"border-top:1px solid " + LINE + ";" if i else ""}">{escape(v)}</td></tr>'
            for i, (k, v) in enumerate(block.pairs)
        )
        return (
            f'<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" '
            f'style="border:1px solid {LINE};border-radius:12px;border-collapse:separate">{cells}</table>'
        )
    if isinstance(block, Steps):
        rows = "".join(
            '<tr><td valign="top" width="40" style="padding:0 12px 12px 0">'
            f'<div style="width:28px;height:28px;line-height:28px;border-radius:999px;background:#e2e8da;'
            f'color:{SAGE_DARK};text-align:center;font-family:{FONT};font-size:14px;font-weight:600">{i}</div></td>'
            f'<td valign="top" style="padding:4px 0 12px;font-family:{FONT};font-size:15px;line-height:1.55;'
            f'color:{TEXT2}">{escape(item)}</td></tr>'
            for i, item in enumerate(block.items, start=1)
        )
        return f'<table role="presentation" cellpadding="0" cellspacing="0" border="0">{rows}</table>'
    if isinstance(block, Code):
        return (
            f'<div style="background:#e2e8da;border-radius:12px;padding:16px 18px;font-family:{FONT};'
            f'font-size:14px;color:{SAGE_DARK}">{escape(block.label)} '
            f'<strong style="font-size:17px;letter-spacing:0.08em">{escape(block.value)}</strong></div>'
        )
    return (
        f'<p style="margin:0;font-family:{FONT};font-size:13px;line-height:1.55;color:{TEXT3}">'
        f"{escape(block.text)}</p>"
    )


def _block_text(block: Block) -> str:  # noqa: PLR0911 - un rendu par bloc
    if isinstance(block, Para | Box | Small):
        return block.text
    if isinstance(block, Button):
        return f"{block.label} : {block.url}"
    if isinstance(block, Rows):
        return "\n".join(f"{k} : {v}" for k, v in block.pairs)
    if isinstance(block, Steps):
        return "\n".join(f"{i}. {item}" for i, item in enumerate(block.items, start=1))
    return f"{block.label} {block.value}"


def _fallback_link(blocks: tuple[Block, ...]) -> str:
    button = next((b for b in blocks if isinstance(b, Button)), None)
    if button is None:
        return ""
    url = escape(button.url, quote=True)
    return (
        f'<p style="margin:0;font-family:{FONT};font-size:13px;line-height:1.55;color:{TEXT3}">'
        f"{escape(_('Le bouton ne marche pas ? Copie ce lien dans ton navigateur :'))}<br>"
        f'<a href="{url}" style="color:{SAGE};word-break:break-all">{escape(button.url)}</a></p>'
    )


def _site() -> str:
    return settings.WEB_BASE_URL.rstrip("/")


def render(email: Email) -> tuple[str, str]:
    """(texte brut, HTML) de l'email."""
    eb, ef = TONES[email.eyebrow_tone]
    top = ""
    if email.poster is not None:
        top += (
            f'<tr><td><img src="{escape(email.poster.url, quote=True)}" alt="{escape(email.poster.alt, quote=True)}" '
            f'width="600" style="display:block;width:100%;max-width:600px;height:auto;border:0"></td></tr>'
        )
    if email.hero is not None:
        bg = SAGE_DARK if email.hero.tone == "sage" else ORANGE
        top += (
            f'<tr><td style="background:{bg};padding:28px 40px;color:#f4efe6">'
            f'<div style="font-family:{DISPLAY};font-size:40px;font-weight:700;line-height:1;letter-spacing:-0.03em">'
            f"{escape(email.hero.big)}</div>"
            f'<div style="font-family:{FONT};font-size:15px;padding-top:6px">{escape(email.hero.sub)}</div></td></tr>'
        )
    body = "".join(
        f'<tr><td style="padding-top:20px">{_block_html(b)}</td></tr>' for b in (*email.blocks,)
    )
    fallback = _fallback_link(email.blocks)
    if fallback:
        body += f'<tr><td style="padding-top:20px">{fallback}</td></tr>'
    footer_lines = email.footer or (_("Tu reçois cet email parce que tu as un compte Omeo."),)
    footer = "<br>".join(escape(line) for line in footer_lines)
    if email.footer_link is not None:
        label, url = email.footer_link
        footer += f'<br><a href="{escape(url, quote=True)}" style="color:{TEXT3}">{escape(label)}</a>'
    footer += (
        f'<br>Omeo · <a href="{_site()}" style="color:{TEXT3}">my-omeo.app</a>'
        f' · <a href="{_site()}/{email.lang}/faq" style="color:{TEXT3}">{escape(_("Aide"))}</a>'
    )
    direction = "rtl" if email.lang == "ar" else "ltr"
    html = f"""<!doctype html>
<html lang="{escape(email.lang)}" dir="{direction}"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1"><meta name="color-scheme" content="light">
<title>{escape(email.subject)}</title></head>
<body style="margin:0;padding:0;background:{CREAM}">
<div style="display:none;max-height:0;overflow:hidden;opacity:0">{escape(email.preheader)}</div>
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="background:{CREAM}">
<tr><td align="center" style="padding:32px 16px">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0" style="max-width:600px">
<tr><td style="padding:0 8px 18px;font-family:{DISPLAY};font-size:22px;font-weight:700;color:{INK};letter-spacing:-0.02em">\
&#9790; omeo</td></tr>
<tr><td style="background:{CARD};border:1px solid {LINE};border-radius:20px;overflow:hidden">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">{top}
<tr><td style="padding:32px 40px 40px">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" border="0">
<tr><td><span style="display:inline-block;background:{eb};color:{ef};font-family:{FONT};font-size:12px;font-weight:600;\
letter-spacing:0.06em;text-transform:uppercase;padding:6px 12px;border-radius:999px">{escape(email.eyebrow)}</span></td></tr>
<tr><td style="padding-top:18px;font-family:{DISPLAY};font-size:28px;line-height:1.2;font-weight:600;color:{INK};\
letter-spacing:-0.02em">{escape(email.heading)}</td></tr>
{body}
</table></td></tr></table></td></tr>
<tr><td style="padding:18px 8px 0;font-family:{FONT};font-size:12px;line-height:1.6;color:{TEXT3}">{footer}</td></tr>
</table></td></tr></table></body></html>"""
    text_parts = [email.heading, *(_block_text(b) for b in email.blocks), "—", *footer_lines]
    if email.footer_link is not None:
        text_parts.append(f"{email.footer_link[0]} : {email.footer_link[1]}")
    return "\n\n".join(text_parts), html
