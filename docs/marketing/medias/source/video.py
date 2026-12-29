"""Montage vidéo : une scène = photo en léger zoom + calque de texte ; fondus enchaînés ; H.264, sans son."""

import subprocess
from pathlib import Path

from PIL import Image

FPS = 30
FADE = 0.5


def _srt_time(s: float) -> str:
    ms = round(s * 1000)
    h, ms = divmod(ms, 3_600_000)
    m, ms = divmod(ms, 60_000)
    sec, ms = divmod(ms, 1000)
    return f"{h:02}:{m:02}:{sec:02},{ms:03}"


def build(scenes: list[dict], out: Path, size: tuple[int, int], work: Path) -> None:
    """scenes : [{bg: Image (plus grand que size de 12 %), overlay: Image RGBA (size), seconds, zoom: 'in'|'out', caption}]."""
    work.mkdir(parents=True, exist_ok=True)
    out.parent.mkdir(parents=True, exist_ok=True)
    w, h = size
    clips = []
    for i, sc in enumerate(scenes):
        bg_path, ov_path, clip = work / f"bg{i}.png", work / f"ov{i}.png", work / f"clip{i}.mp4"
        sc["bg"].save(bg_path)
        sc["overlay"].save(ov_path)
        frames = round(sc["seconds"] * FPS)
        z = "min(1+0.0009*on,1.12)" if sc.get("zoom", "in") == "in" else "max(1.12-0.0009*on,1)"
        bw, bh = sc["bg"].size
        vf = (
            f"[0:v]scale={bw * 2}:{bh * 2},zoompan=z='{z}':x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)'"
            f":d={frames}:s={w}x{h}:fps={FPS}[b];[b][1:v]overlay=0:0,format=yuv420p[v]"
        )
        subprocess.run(
            ["ffmpeg", "-y", "-loglevel", "error", "-loop", "1", "-i", str(bg_path), "-i", str(ov_path),
             "-filter_complex", vf, "-map", "[v]", "-frames:v", str(frames), "-r", str(FPS),
             "-c:v", "libx264", "-preset", "medium", "-crf", "21", str(clip)],
            check=True,
        )
        clips.append((clip, sc["seconds"]))
    # Fondus enchaînés.
    inputs, chain, offset, last = [], "", 0.0, "0:v"
    for clip, _ in clips:
        inputs += ["-i", str(clip)]
    for i in range(1, len(clips)):
        offset += clips[i - 1][1] - FADE
        label = f"x{i}"
        chain += f"[{last}][{i}:v]xfade=transition=fade:duration={FADE}:offset={offset:.3f}[{label}];"
        last = label
    cmd = ["ffmpeg", "-y", "-loglevel", "error", *inputs]
    if len(clips) > 1:
        cmd += ["-filter_complex", chain.rstrip(";"), "-map", f"[{last}]"]
    cmd += ["-c:v", "libx264", "-preset", "slow", "-crf", "21", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
            str(out)]
    subprocess.run(cmd, check=True)
    # Sous-titres SRT, calés sur les fondus.
    cues, t = [], 0.0
    for i, sc in enumerate(scenes):
        dur = sc["seconds"] - (FADE if i < len(scenes) - 1 else 0)
        if sc.get("caption"):
            cues.append(f"{len(cues) + 1}\n{_srt_time(t)} --> {_srt_time(t + dur)}\n{sc['caption']}\n")
        t += dur
    out.with_suffix(".srt").write_text("\n".join(cues), encoding="utf-8")


def overlay_canvas(size) -> Image.Image:
    return Image.new("RGBA", size, (0, 0, 0, 0))
