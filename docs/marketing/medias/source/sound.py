"""Ajoute musique et voix off aux vidéos (sans retoucher l'image).

Pour chaque vidéo `X.mp4` avec ses sous-titres `X.srt` :
- voix : pour chaque sous-titre, un fichier `voix/<locale>/<X>/<n>.wav|mp3` s'il existe (enregistrement réel),
  sinon une voix de synthèse si la langue en a une (EN : en-NG-EzinneNeural), sinon rien ;
- musique : `groove.wav`, baissée automatiquement sous la voix (sidechain), fondu de sortie ;
- sortie : `X.mp4` remplacé (vidéo copiée telle quelle, audio AAC 48 kHz, -16 LUFS).

Usage : python sound.py <dossier_videos> <musique.wav> <dossier_voix>
"""

import asyncio
import re
import subprocess
import sys
from pathlib import Path

VIDEOS, MUSIC, VOICES = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
TTS = {"en": "en-NG-EzinneNeural"}
WORK = Path(__file__).parent / "_sound"
WORK.mkdir(exist_ok=True)

# Ce que la voix dit quand le sous-titre n'est pas fait pour être lu tel quel.
SPOKEN = {
    r"^(\d+) kcal · (\d+) g$": r"\1 calories. \2 grams of protein.",
    r"^Omeo\. Scan it\. Get it\. Eat better\.$": "Omeo. Scan it. Get it. Eat better.",
    r"^Scan your dish with Omeo\. Coming soon on Android\.$": "Scan your dish with Omeo. Coming soon.",
}


def srt(path: Path) -> list[tuple[float, float, str]]:
    cues = []
    for block in path.read_text(encoding="utf-8").strip().split("\n\n"):
        lines = block.strip().splitlines()
        a, b = lines[1].split(" --> ")
        cues.append((secs(a), secs(b), " ".join(lines[2:])))
    return cues


def secs(t: str) -> float:
    h, m, s = t.replace(",", ".").split(":")
    return int(h) * 3600 + int(m) * 60 + float(s)


def spoken(text: str) -> str:
    for pattern, repl in SPOKEN.items():
        if re.match(pattern, text):
            return re.sub(pattern, repl, text)
    return text.replace("…", ".").replace("«", "").replace("»", "")


def duration(path: Path) -> float:
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(path)],
                         capture_output=True, text=True, check=True)
    return float(out.stdout.strip())


async def synth(text: str, voice: str, out: Path) -> None:
    import edge_tts

    await edge_tts.Communicate(text, voice, rate="-4%").save(str(out))


def voice_clips(video: Path, locale: str, cues) -> list[tuple[float, Path]]:
    clips = []
    for i, (start, end, text) in enumerate(cues, start=1):
        recorded = next((p for ext in ("wav", "mp3") if (p := VOICES / locale / video.stem / f"{i}.{ext}").exists()),
                        None)
        if recorded:
            src = recorded
        elif locale in TTS:
            src = WORK / f"{video.stem}_{i}.mp3"
            if not src.exists():
                asyncio.run(synth(spoken(text), TTS[locale], src))
        else:
            continue
        trimmed = WORK / f"{video.stem}_{i}_trim.wav"
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src), "-af",
                        "silenceremove=start_periods=1:start_threshold=-45dB,areverse,"
                        "silenceremove=start_periods=1:start_threshold=-45dB,areverse", str(trimmed)], check=True)
        src = trimmed
        room = end - start - 0.15
        d = duration(src)
        fitted = WORK / f"{video.stem}_{i}_fit.wav"
        tempo = max(1.0, d / room) if room > 0 else 1.0
        if tempo > 1.25:
            print(f"  ! {video.name} cue {i} : voix trop longue ({d:.1f}s pour {room:.1f}s), accélérée à 1.25",
                  flush=True)
            tempo = 1.25
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src), "-af",
                        f"atempo={tempo:.3f},aresample=48000,pan=stereo|c0=c0|c1=c0", str(fitted)], check=True)
        clips.append((start + 0.12, fitted))
    return clips


def mix(video: Path) -> None:
    locale = video.stem.rsplit("_", 1)[-1]
    cues = srt(video.with_suffix(".srt"))
    total = duration(video)
    clips = voice_clips(video, locale, cues)
    inputs = ["-i", str(video), "-stream_loop", "-1", "-i", str(MUSIC)]
    for _, path in clips:
        inputs += ["-i", str(path)]
    music = (f"[1:a]atrim=0:{total},asetpts=N/SR/TB,aresample=48000,volume=0.55,"
             f"afade=t=in:d=0.4,afade=t=out:st={total - 1.6:.2f}:d=1.6[m]")
    if clips:
        delays = "".join(f"[{k + 2}:a]adelay={round(t * 1000)}|{round(t * 1000)}[v{k}];"
                         for k, (t, _) in enumerate(clips))
        voices = "".join(f"[v{k}]" for k in range(len(clips)))
        graph = (f"{music};{delays}{voices}amix=inputs={len(clips)}:normalize=0,apad,atrim=0:{total},"
                 f"volume=1.6,asplit=2[vo][sc];"
                 f"[m][sc]sidechaincompress=threshold=0.03:ratio=8:attack=15:release=350[duck];"
                 f"[duck][vo]amix=inputs=2:normalize=0,loudnorm=I=-16:TP=-1.5:LRA=11[a]")
    else:
        graph = f"{music};[m]loudnorm=I=-16:TP=-1.5:LRA=11[a]"
    out = WORK / video.name
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", *inputs, "-filter_complex", graph, "-map", "0:v",
                    "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "160k", "-ar", "48000", "-shortest",
                    "-movflags", "+faststart", str(out)], check=True)
    out.replace(video)
    print(f"ok {video.name} : {len(clips)} voix", flush=True)


if __name__ == "__main__":
    for v in sorted(VIDEOS.glob("*.mp4")):
        mix(v)
