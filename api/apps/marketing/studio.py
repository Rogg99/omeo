"""
M3 / M4 : studio. Les pièces sont produites à partir de modèles de marque versionnés et des contenus de l'app.

- Visuels : SVG rendu ici (couleurs du design system, texte échappé, arabe en RTL, QR code vers un lien suivi).
  La conversion en PNG ou PDF est faite par le moteur de rendu (worker de rendu), à partir de ce SVG.
- Vidéos : storyboard (scènes, durées, textes) et sous-titres SRT incrustés obligatoirement ; le rendu MP4
  (voix de synthèse, musique libre de droits) est fait par le worker de rendu, qui renseigne `file_key`.

Chaque pièce passe le contrôle des garde-fous (§ 2) avant toute diffusion. Deux refus : décision de l'opérateur.
"""

from __future__ import annotations

from typing import Any, Final
from xml.sax.saxutils import escape

from django.db import transaction
from django.utils import timezone

from apps.core.errors import NotFound, ValidationFailed
from apps.core.i18n import LOCALES, resolve
from apps.marketing import rules, services
from apps.marketing.models import Asset, AssetKind, AssetStatus, Moment, Template

# Couleurs du design system (shared/tokens/base.json).
BRAND: Final[dict[str, str]] = {
    "cream": "#fbf8f2",
    "brown": "#5b3f2c",
    "ink": "#151411",
    "sage": "#56694d",
    "orange": "#e07b39",
}
SIZES: Final[dict[str, tuple[int, int]]] = {
    "poster": (1191, 1684),  # A3 à 100 dpi (impression : rendu à 300 dpi)
    "post": (1080, 1080),
    "story": (1080, 1920),
    "banner": (1500, 500),
    "video": (1080, 1920),
}
RTL_LOCALES: Final = frozenset({"ar"})
MIN_CONTRAST: Final = 4.5

# Modèles de départ. Chacun doit être validé une fois par l'opérateur (🔴) avant de servir seul (🟢).
DEFAULT_TEMPLATES: Final[tuple[dict[str, Any], ...]] = (
    {
        "code": "post-dish-truth",
        "kind": AssetKind.POST,
        "series": "ce_que_contient_ton_plat",
        "spec": {"background": "cream", "headline": "brown", "body": "ink", "accent": "orange"},
    },
    {
        "code": "story-recipe-30s",
        "kind": AssetKind.VIDEO,
        "series": "recette_30s",
        "spec": {"scenes": [["hook", 3], ["ingredients", 8], ["steps", 14], ["cta", 5]]},
    },
    {
        "code": "story-exercise",
        "kind": AssetKind.VIDEO,
        "series": "exercice_du_jour",
        "spec": {"scenes": [["hook", 3], ["demo", 15], ["cta", 4]]},
    },
    {
        "code": "post-true-false",
        "kind": AssetKind.POST,
        "series": "vrai_ou_faux",
        "spec": {"background": "sage", "headline": "cream", "body": "cream", "accent": "orange"},
    },
    {
        "code": "story-whats-new",
        "kind": AssetKind.VIDEO,
        "series": "nouveau_dans_omeo",
        "spec": {"scenes": [["hook", 3], ["feature", 10], ["cta", 4]]},
    },
    {
        "code": "poster-partner-qr",
        "kind": AssetKind.POSTER,
        "series": "affiche_partenaire",
        "spec": {"background": "cream", "headline": "brown", "body": "ink", "accent": "sage", "qr": True},
    },
    {
        "code": "story-moment",
        "kind": AssetKind.STORY,
        "series": "temps_fort",
        "spec": {"background": "brown", "headline": "cream", "body": "cream", "accent": "orange"},
    },
    # Contenus de lancement : docs/marketing/02-videos.md et 03-visuels.md.
    {
        "code": "story-dish-truth",
        "kind": AssetKind.VIDEO,
        "series": "ce_que_contient_ton_plat",
        "spec": {"scenes": [["hook", 3], ["scan", 5], ["facts", 8], ["cta", 4]]},
    },
    {
        "code": "story-true-false",
        "kind": AssetKind.VIDEO,
        "series": "vrai_ou_faux",
        "spec": {"scenes": [["hook", 3], ["answer", 8], ["cta", 4]]},
    },
    {
        "code": "post-waitlist",
        "kind": AssetKind.POST,
        "series": "liste_attente",
        "spec": {"background": "ink", "headline": "cream", "body": "cream", "accent": "orange"},
    },
    {
        "code": "story-waitlist",
        "kind": AssetKind.STORY,
        "series": "liste_attente",
        "spec": {"background": "ink", "headline": "cream", "body": "cream", "accent": "orange"},
    },
    {
        "code": "poster-waitlist-qr",
        "kind": AssetKind.POSTER,
        "series": "liste_attente",
        "spec": {"background": "ink", "headline": "cream", "body": "cream", "accent": "orange", "qr": True},
    },
    {
        "code": "post-referral",
        "kind": AssetKind.POST,
        "series": "parrainage",
        "spec": {"background": "cream", "headline": "brown", "body": "ink", "accent": "sage"},
    },
    {
        "code": "story-promo",
        "kind": AssetKind.STORY,
        "series": "promo",
        "spec": {"background": "brown", "headline": "cream", "body": "cream", "accent": "orange"},
    },
    {
        "code": "banner-store",
        "kind": AssetKind.BANNER,
        "series": "store",
        "spec": {"background": "cream", "headline": "brown", "body": "ink", "accent": "orange"},
    },
)


def ensure_templates() -> int:
    """Crée les modèles de départ manquants (non validés) et ouvre une décision 🔴 pour chacun."""
    created = 0
    for row in DEFAULT_TEMPLATES:
        template, was_created = Template.objects.get_or_create(code=row["code"], defaults=row)
        if was_created:
            services.decide(action="new_template", target_type="template", target_id=template.pk, detail=row)
            created += 1
    return created


@transaction.atomic
def approve_template(*, template_id: Any, actor: Any) -> Template:
    template = Template.objects.select_for_update().filter(pk=template_id).first()
    if template is None:
        raise NotFound()
    template.approved_at, template.approved_by = timezone.now(), actor
    template.save(update_fields=["approved_at", "approved_by", "updated_at"])
    return template


# ───────────────────────── Rendu des visuels ─────────────────────────


def _wrap(text: str, width: int) -> list[str]:
    lines: list[str] = []
    current = ""
    for word in text.split():
        if current and len(current) + 1 + len(word) > width:
            lines.append(current)
            current = word
        else:
            current = f"{current} {word}".strip()
    if current:
        lines.append(current)
    return lines


def qr_placeholder(x: int, y: int, size: int, url: str) -> str:
    """Emplacement du QR code : le worker de rendu y dessine le code de `url` (lien suivi)."""
    return (
        f'<g id="qr" data-url="{escape(url, {chr(34): "&quot;"})}">'
        f'<rect x="{x}" y="{y}" width="{size}" height="{size}" fill="#ffffff" stroke="{BRAND["ink"]}"/></g>'
    )


def check_visual(spec: dict[str, Any]) -> list[str]:
    """Contraste WCAG AA entre le fond et chaque texte."""
    background = BRAND[spec.get("background", "cream")]
    problems = []
    for part in ("headline", "body"):
        color = BRAND[spec.get(part, "ink")]
        if rules.contrast_ratio(color, background) < MIN_CONTRAST:
            problems.append(f"contrast:{part}")
    return problems


def render_svg(*, kind: str, spec: dict[str, Any], texts: dict[str, str], locale: str, qr_url: str = "") -> str:
    width, height = SIZES[kind]
    rtl = locale in RTL_LOCALES
    anchor, x = ("end", width - 80) if rtl else ("start", 80)
    headline_size, body_size = (int(width / 12), int(width / 26))
    parts = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}"'
        f' direction="{"rtl" if rtl else "ltr"}" lang="{locale}">',
        f'<rect width="100%" height="100%" fill="{BRAND[spec.get("background", "cream")]}"/>',
        f'<rect x="0" y="{height - 24}" width="{width}" height="24" fill="{BRAND[spec.get("accent", "orange")]}"/>',
    ]
    y = int(height * 0.22)
    for line in _wrap(texts.get("headline", ""), 18):
        parts.append(
            f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="Nunito, sans-serif" font-weight="800"'
            f' font-size="{headline_size}" fill="{BRAND[spec.get("headline", "brown")]}">{escape(line)}</text>'
        )
        y += int(headline_size * 1.15)
    y += body_size
    for line in _wrap(texts.get("body", ""), 38):
        parts.append(
            f'<text x="{x}" y="{y}" text-anchor="{anchor}" font-family="Nunito, sans-serif"'
            f' font-size="{body_size}" fill="{BRAND[spec.get("body", "ink")]}">{escape(line)}</text>'
        )
        y += int(body_size * 1.4)
    if texts.get("cta"):
        parts.append(
            f'<text x="{x}" y="{height - 120}" text-anchor="{anchor}" font-family="Nunito, sans-serif"'
            f' font-weight="700" font-size="{body_size}" fill="{BRAND[spec.get("accent", "orange")]}">'
            f"{escape(texts['cta'])}</text>"
        )
    if spec.get("qr") and qr_url:
        size = int(width / 4)
        parts.append(qr_placeholder(width - size - 80 if not rtl else 80, height - size - 200, size, qr_url))
    parts.append(
        f'<text x="{width - 80 if not rtl else 80}" y="{height - 60}" text-anchor="{"end" if not rtl else "start"}"'
        f' font-family="Nunito, sans-serif" font-weight="800" font-size="{body_size}"'
        f' fill="{BRAND[spec.get("headline", "brown")]}">omeo</text>'
    )
    parts.append("</svg>")
    return "".join(parts)


# ───────────────────────── Vidéos ─────────────────────────


def _srt_time(seconds: float) -> str:
    millis = round(seconds * 1000)
    hours, rest = divmod(millis, 3_600_000)
    minutes, rest = divmod(rest, 60_000)
    secs, millis = divmod(rest, 1000)
    return f"{hours:02}:{minutes:02}:{secs:02},{millis:03}"


def storyboard(spec: dict[str, Any], texts: dict[str, str]) -> tuple[list[dict[str, Any]], str]:
    """Scènes (durée, texte) et sous-titres SRT. Une vidéo se regarde souvent sans le son : sous-titres partout."""
    scenes: list[dict[str, Any]] = []
    cues: list[str] = []
    start = 0.0
    for index, (name, seconds) in enumerate(spec.get("scenes", []), start=1):
        text = texts.get(name) or (texts.get("headline") if name == "hook" else texts.get("cta", "")) or ""
        scenes.append({"scene": name, "seconds": seconds, "text": text})
        if text:
            cues.append(f"{index}\n{_srt_time(start)} --> {_srt_time(start + seconds)}\n{text}\n")
        start += seconds
    return scenes, "\n".join(cues)


# ───────────────────────── Production et contrôle ─────────────────────────


@transaction.atomic
def produce(
    *,
    template_code: str,
    texts: dict[str, str],
    locale: str,
    country: str = "",
    moment: Moment | None = None,
    source_ref: str = "",
    qr_url: str = "",
    custom: bool = False,
) -> Asset:
    """Produit une pièce et la contrôle. Modèle validé et contenu conforme : approuvée (🟢). Sinon le niveau monte."""
    template = Template.objects.filter(code=template_code).first()
    if template is None:
        raise NotFound()
    if locale not in LOCALES:
        raise ValidationFailed(errors={"locale": [{"code": "invalid", "message": "unknown locale"}]})
    asset = Asset(
        template=template,
        kind=template.kind,
        locale=locale,
        country=country,
        moment=moment,
        texts=texts,
        source_ref=source_ref,
    )
    if template.kind == AssetKind.VIDEO:
        asset.storyboard, asset.subtitles = storyboard(template.spec, texts)
    else:
        asset.svg = render_svg(kind=template.kind, spec=template.spec, texts=texts, locale=locale, qr_url=qr_url)
    asset.save()
    return review(asset, custom=custom)


def review(asset: Asset, *, custom: bool = False) -> Asset:
    report = rules.check_texts(asset.texts)
    problems = list(report.problems)
    if asset.kind != AssetKind.VIDEO:
        problems += check_visual(asset.template.spec)
    asset.check_report = {**report.as_dict(), "problems": problems, "ok": not problems}
    if problems:
        asset.rejections += 1
        asset.status = AssetStatus.REJECTED
        if asset.rejections >= 2:
            asset.status = AssetStatus.PENDING
            services.decide(
                action="custom_asset", target_type="asset", target_id=asset.pk, detail=asset.check_report, rejections=2
            )
    elif asset.template.approved_at is None:
        asset.status = AssetStatus.PENDING  # modèle pas encore validé par l'opérateur
    elif report.health_topic:
        asset.status = AssetStatus.PENDING
        services.decide(action="health_topic", target_type="asset", target_id=asset.pk, detail=asset.check_report)
    else:
        level = rules.level_for("custom_asset" if custom else "series_asset")
        asset.status = AssetStatus.APPROVED
        services.decide(
            action="custom_asset" if custom else "series_asset",
            target_type="asset",
            target_id=asset.pk,
            detail={"level": level},
        )
    asset.save(update_fields=["check_report", "rejections", "status", "updated_at"])
    return asset


@transaction.atomic
def revise(*, asset_id: Any, texts: dict[str, str]) -> Asset:
    """Nouvelle version des textes d'une pièce refusée, recontrôlée (deux refus : opérateur)."""
    asset = Asset.objects.select_for_update().select_related("template").filter(pk=asset_id).first()
    if asset is None:
        raise NotFound()
    asset.texts = texts
    if asset.kind == AssetKind.VIDEO:
        asset.storyboard, asset.subtitles = storyboard(asset.template.spec, texts)
    else:
        asset.svg = render_svg(kind=asset.kind, spec=asset.template.spec, texts=texts, locale=asset.locale)
    asset.save()
    return review(asset)


@transaction.atomic
def decide_asset(*, asset_id: Any, approve: bool) -> Asset:
    asset = Asset.objects.select_for_update().filter(pk=asset_id).first()
    if asset is None:
        raise NotFound()
    asset.status = AssetStatus.APPROVED if approve else AssetStatus.ARCHIVED
    asset.save(update_fields=["status", "updated_at"])
    return asset


def prepare_moment(moment: Moment) -> list[Asset]:
    """J-30 : une story et une vidéo par langue utile du temps fort, à partir de son titre et de son message."""
    assets = []
    for locale in ("fr", "en", "ar") if not moment.countries else ("fr", "en"):
        texts = {
            "headline": resolve(moment.title, locale)[:60],
            "body": resolve(moment.message, locale)[:240],
            "cta": "omeo" if locale != "fr" else "Rejoins le défi dans Omeo",
        }
        if Template.objects.filter(code="story-moment").exists():
            assets.append(produce(template_code="story-moment", texts=texts, locale=locale, moment=moment))
    return assets


def asset_out(asset: Asset) -> dict[str, Any]:
    return {
        "id": str(asset.pk),
        "template": asset.template.code,
        "kind": asset.kind,
        "locale": asset.locale,
        "country": asset.country,
        "moment": asset.moment.code if asset.moment else None,
        "texts": asset.texts,
        "status": asset.status,
        "check_report": asset.check_report,
        "has_svg": bool(asset.svg),
        "storyboard": asset.storyboard,
        "subtitles": asset.subtitles,
        "file_key": asset.file_key,
        "created_at": asset.created_at.isoformat(),
    }
