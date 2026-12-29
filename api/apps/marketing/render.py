"""
Worker de rendu du studio : PNG (et PDF pour les affiches) à partir des textes et du modèle d'une pièce, MP4 pour
les vidéos à partir du storyboard.

- Le rendu suit la même mise en page que l'aperçu SVG (`studio.render_svg`) : couleurs du design system, texte en
  RTL pour l'arabe, QR code réel vers le lien suivi.
- Les vidéos sont une suite d'images (une par scène, sous-titre incrusté) assemblée par ffmpeg, avec les sous-titres
  SRT joints en piste. Sans ffmpeg, la vidéo reste en attente et le reste du rendu continue.
- Voix de synthèse et musique : non générées ici ; une piste audio libre de droits peut être jointe par le réglage
  `marketing.render_music_key` (clé du stockage privé).
- Le fichier final va dans le stockage privé ; `file_key` le désigne. Les webhooks de diffusion reçoivent une URL
  signée temporaire.
"""

from __future__ import annotations

import io
import logging
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
from typing import Any, Final

import qrcode
from PIL import Image, ImageDraw, ImageFont, features

from apps.core import settings_store, storage
from apps.marketing.models import Asset, AssetKind, AssetStatus
from apps.marketing.studio import BRAND, RTL_LOCALES, SIZES, _wrap

logger = logging.getLogger(__name__)

FONT_PATHS: Final = (
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
)
FFMPEG_TIMEOUT: Final = 300
BATCH: Final = 20
_QR_URL = re.compile(r'<g id="qr" data-url="([^"]*)"')


def _font(size: int, *, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    """Police du réglage `marketing.render_font`, sinon DejaVu (paquet système), sinon celle de Pillow."""
    custom = str(settings_store.get("marketing.render_font", "") or "")
    candidates = [custom] if custom else []
    candidates += list(FONT_PATHS if bold else FONT_PATHS[::-1])
    for path in candidates:
        if path and Path(path).is_file():
            return ImageFont.truetype(path, size, layout_engine=ImageFont.Layout.RAQM if _raqm() else None)
    return ImageFont.load_default(size)


def _raqm() -> bool:
    """Mise en forme de l'arabe (liaisons, sens d'écriture) : disponible si Pillow a libraqm."""
    return bool(features.check("raqm"))


def _qr(url: str, size: int) -> Image.Image:
    code = qrcode.QRCode(border=2, error_correction=qrcode.constants.ERROR_CORRECT_M)
    code.add_data(url)
    code.make(fit=True)
    image = code.make_image(fill_color=BRAND["ink"], back_color="#ffffff").get_image().convert("RGB")
    return image.resize((size, size), Image.Resampling.NEAREST)


def qr_url_of(asset: Asset) -> str:
    match = _QR_URL.search(asset.svg or "")
    return match.group(1).replace("&quot;", '"').replace("&amp;", "&") if match else ""


def draw_card(
    *, kind: str, spec: dict[str, Any], texts: dict[str, str], locale: str, qr_url: str = "", caption: str = ""
) -> Image.Image:
    """Image d'une pièce (ou d'une scène de vidéo quand `caption` est donné)."""
    width, height = SIZES[kind]
    rtl = locale in RTL_LOCALES
    direction = "rtl" if rtl and _raqm() else None
    margin = 80
    image = Image.new("RGB", (width, height), BRAND[spec.get("background", "brown" if kind == "video" else "cream")])
    draw = ImageDraw.Draw(image)
    accent = BRAND[spec.get("accent", "orange")]
    draw.rectangle((0, height - 24, width, height), fill=accent)
    headline_font = _font(int(width / 12), bold=True)
    body_font = _font(int(width / 26))

    def line(text: str, y: int, font: Any, fill: str) -> None:
        anchor = "ra" if rtl else "la"
        x = width - margin if rtl else margin
        draw.text((x, y), text, font=font, fill=fill, anchor=anchor, direction=direction)

    headline_color = BRAND[spec.get("headline", "cream" if kind == "video" else "brown")]
    body_color = BRAND[spec.get("body", "cream" if kind == "video" else "ink")]
    y = int(height * 0.18)
    for text in _wrap(caption or texts.get("headline", ""), 18):
        line(text, y, headline_font, headline_color)
        y += int(width / 12 * 1.15)
    y += int(width / 26)
    if not caption:
        for text in _wrap(texts.get("body", ""), 38):
            line(text, y, body_font, body_color)
            y += int(width / 26 * 1.4)
        if texts.get("cta"):
            line(texts["cta"], height - 160, body_font, accent)
    if spec.get("qr") and qr_url:
        size = int(width / 4)
        x = margin if rtl else width - size - margin
        image.paste(_qr(qr_url, size), (x, height - size - 200))
    logo_x = margin if rtl else width - margin
    draw.text((logo_x, height - 100), "omeo", font=body_font, fill=headline_color, anchor="la" if rtl else "ra")
    return image


def _png(image: Image.Image) -> bytes:
    buffer = io.BytesIO()
    image.save(buffer, format="PNG", optimize=True)
    return buffer.getvalue()


def _pdf(image: Image.Image) -> bytes:
    """Affiche imprimable : A3 à 100 dpi (dimension du modèle)."""
    buffer = io.BytesIO()
    image.save(buffer, format="PDF", resolution=100)
    return buffer.getvalue()


def render_still(asset: Asset) -> tuple[bytes, str, str]:
    """Contenu, type MIME et extension d'un visuel. Affiche : PDF ; autres : PNG."""
    image = draw_card(
        kind=asset.kind,
        spec=asset.template.spec,
        texts=asset.texts,
        locale=asset.locale,
        qr_url=qr_url_of(asset),
    )
    if asset.kind == AssetKind.POSTER:
        return _pdf(image), "application/pdf", "pdf"
    return _png(image), "image/png", "png"


def render_video(asset: Asset, *, ffmpeg: str) -> bytes:
    """Une image par scène (texte de la scène incrusté), assemblées en MP4 H.264 9:16 ; SRT en piste de sous-titres."""
    with tempfile.TemporaryDirectory(prefix="omeo-render-") as tmp:
        folder = Path(tmp)
        concat = []
        for index, scene in enumerate(asset.storyboard):
            frame = folder / f"scene-{index:02}.png"
            draw_card(
                kind=AssetKind.VIDEO,
                spec=asset.template.spec,
                texts=asset.texts,
                locale=asset.locale,
                caption=str(scene.get("text") or " "),
            ).save(frame)
            concat += [f"file '{frame.name}'", f"duration {float(scene.get('seconds', 3)):.2f}"]
        if not concat:
            raise ValueError("empty storyboard")
        concat.append(concat[-2])  # le dernier fichier est répété : sinon sa durée est ignorée par ffmpeg
        (folder / "scenes.txt").write_text("\n".join(concat), encoding="utf-8")
        (folder / "subs.srt").write_text(asset.subtitles or "", encoding="utf-8")
        command = [ffmpeg, "-y", "-loglevel", "error", "-f", "concat", "-safe", "0", "-i", "scenes.txt"]
        music = _music(folder)
        if music:
            command += ["-i", music.name]
        if asset.subtitles:
            command += ["-i", "subs.srt"]
        command += ["-map", "0:v"]
        if music:
            command += ["-map", "1:a", "-c:a", "aac", "-shortest"]
        if asset.subtitles:
            command += [
                "-map",
                f"{2 if music else 1}:s",
                "-c:s",
                "mov_text",
                "-metadata:s:s:0",
                f"language={asset.locale}",
            ]
        command += ["-c:v", "libx264", "-pix_fmt", "yuv420p", "-r", "30", "-movflags", "+faststart", "out.mp4"]
        subprocess.run(command, cwd=folder, check=True, timeout=FFMPEG_TIMEOUT, capture_output=True)  # noqa: S603 - arguments fixes, aucun shell
        return (folder / "out.mp4").read_bytes()


def _music(folder: Path) -> Path | None:
    key = str(settings_store.get("marketing.render_music_key", "") or "")
    if not key:
        return None
    path = folder / "music"
    path.write_bytes(storage.read_bytes(key=key, max_bytes=20 * 1024 * 1024))
    return path


def render(asset: Asset) -> str | None:
    """Rend une pièce et range le fichier. Renvoie la clé, ou `None` si le rendu n'est pas possible ici."""
    if asset.kind == AssetKind.VIDEO:
        ffmpeg = shutil.which("ffmpeg")
        if ffmpeg is None:
            return None
        data, content_type, extension = render_video(asset, ffmpeg=ffmpeg), "video/mp4", "mp4"
    else:
        data, content_type, extension = render_still(asset)
    key = storage.build_key(prefix="marketing", owner_id=asset.pk, extension=extension)
    storage.put_bytes(key=key, data=data, content_type=content_type)
    asset.file_key = key
    asset.save(update_fields=["file_key", "updated_at"])
    return key


def render_pending(limit: int = BATCH) -> int:
    """Pièces approuvées sans fichier : rendues par lots. Un échec n'arrête pas le lot."""
    done = 0
    pending = Asset.objects.select_related("template").filter(status=AssetStatus.APPROVED, file_key="")
    for asset in pending.order_by("created_at")[:limit]:
        try:
            if render(asset):
                done += 1
        except Exception:  # une pièce en échec est retentée au passage suivant
            logger.exception("marketing.render_failed", extra={"asset": str(asset.pk)})
    return done


def download_url(asset: Asset, *, ttl: int = 24 * 3600) -> str:
    """URL signée du fichier rendu, pour l'outil de publication."""
    if not asset.file_key:
        return ""
    return storage.presign_download(key=asset.file_key, filename=Path(asset.file_key).name, ttl=ttl)
