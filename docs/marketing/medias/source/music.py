"""Groove afro-pop original, synthétisé de zéro (aucun échantillon) : propriété d'Omeo, sans droits à payer.

Kalimba (pentatonique), basse ronde, kick, conga accordée, shaker en doubles croches, claquement sur 2 et 4.
Usage : python music.py sortie.wav [durée_s] [graine]
"""

import sys
import wave

import numpy as np

SR = 44100
BPM = 104
OUT = sys.argv[1]
DUR = float(sys.argv[2]) if len(sys.argv) > 2 else 32
rng = np.random.default_rng(int(sys.argv[3]) if len(sys.argv) > 3 else 7)

beat = 60 / BPM
step = beat / 4
n = int(SR * DUR)
mix = np.zeros((n, 2))


def place(sig, t, pan=0.0, gain=1.0):
    i = max(0, int(t * SR))
    if i >= n:
        return
    sig = sig[: n - i] * gain
    mix[i : i + len(sig), 0] += sig * (1 - pan) / 2 * 2 ** 0.5
    mix[i : i + len(sig), 1] += sig * (1 + pan) / 2 * 2 ** 0.5


def env(length, attack=0.002, decay=0.3):
    t = np.arange(int(length * SR)) / SR
    return np.minimum(t / attack, 1) * np.exp(-t / decay)


def tone(freq, length, harmonics=((1, 1),), decay=0.3, attack=0.002):
    t = np.arange(int(length * SR)) / SR
    s = sum(a * np.sin(2 * np.pi * freq * k * t) for k, a in harmonics)
    return s * env(length, attack, decay)


def kalimba(freq):
    # Partiels inharmoniques d'une lame métallique, attaque nette.
    return tone(freq, 1.2, ((1, 1), (5.4, 0.18), (8.9, 0.07)), decay=0.35)


def kick():
    t = np.arange(int(0.35 * SR)) / SR
    f = 50 + 90 * np.exp(-t * 30)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 9)


def conga(freq):
    t = np.arange(int(0.3 * SR)) / SR
    f = freq * (1 + 0.15 * np.exp(-t * 40))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 14)


def noise(length, decay, hp=True):
    s = rng.standard_normal(int(length * SR))
    if hp:
        s = np.diff(s, prepend=0)
    return s * env(length, 0.001, decay)


def bass(freq, length):
    return tone(freq, length, ((1, 1), (2, 0.25), (3, 0.08)), decay=0.5, attack=0.01)


def midi(m):
    return 440 * 2 ** ((m - 69) / 12)


# Progression (do majeur, chaleureuse) : C – Am – F – G, un accord par mesure.
chords = [(48, [60, 64, 67]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 62])]
penta = [72, 74, 76, 79, 81, 84]
bar = beat * 4
bars = int(DUR / bar) + 1
riff = [0, 2, 4, 2, 3, 2, 1, 0]  # motif de kalimba, varié à chaque passage
for b in range(bars):
    t0 = b * bar
    root, triad = chords[b % 4]
    intro = b < 1
    # Basse syncopée : 1, « et » de 2, 4
    if not intro:
        for pos, length in ((0, 0.9), (1.5, 0.4), (2.75, 0.3), (3, 0.8)):
            place(bass(midi(root - 12 + (7 if pos == 2.75 else 0)), length * beat), t0 + pos * beat, 0, 0.55)
    # Kick : 1 et 3, plus un fantôme
    for pos in ((0, 2, 2.75) if not intro else (0,)):
        place(kick(), t0 + pos * beat, 0, 0.9 if pos != 2.75 else 0.45)
    # Claquement sur 2 et 4
    if not intro:
        for pos in (1, 3):
            place(noise(0.18, 0.05) * 0.5, t0 + pos * beat, 0.1, 0.35)
    # Shaker en doubles croches, accent sur le contretemps
    for s in range(16):
        acc = 1.0 if s % 4 == 2 else 0.45
        place(noise(0.07, 0.018), t0 + s * step + rng.normal(0, 0.003), 0.35, 0.10 * acc)
    # Congas : motif afro
    for s, f in ((3, 220), (6, 330), (7, 220), (10, 330), (11, 220), (14, 260)):
        place(conga(f), t0 + s * step, -0.4, 0.28)
    # Kalimba : triade arpégée + motif pentatonique
    for s in range(8):
        note = penta[(riff[s] + b) % len(penta)] if s % 2 else triad[s // 2 % 3] + 12
        place(kalimba(midi(note)), t0 + s * beat / 2 + rng.normal(0, 0.004), 0.25 if s % 2 else -0.2, 0.22)
    # Nappe douce (accord tenu)
    for m in triad:
        place(tone(midi(m), bar, ((1, 1), (2, 0.3)), decay=2.5, attack=0.4), t0, 0, 0.05)

# Fondu de sortie et normalisation
fade = int(1.5 * SR)
mix[-fade:] *= np.linspace(1, 0, fade)[:, None]
mix /= np.max(np.abs(mix)) / 0.89
with wave.open(OUT, "wb") as w:
    w.setnchannels(2)
    w.setsampwidth(2)
    w.setframerate(SR)
    w.writeframes((mix * 32767).astype("<i2").tobytes())
