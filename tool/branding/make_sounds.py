"""Synthétise les sons de Revizz (aucun fichier externe, aucune licence à gérer).

Lancer depuis la racine : python3 tool/branding/make_sounds.py
Écrit assets/sounds/*.wav (mono, 22 050 Hz, 16 bits, courts et légers).
"""
import os
import wave

import numpy as np

RATE = 22050
OUT = "assets/sounds"


def note(name):
    """Fréquence d'une note : « A4 » = 440 Hz."""
    steps = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    semis = steps[name[0]] + (1 if "#" in name else 0)
    octave = int(name[-1])
    return 440.0 * 2 ** ((semis + 12 * (octave - 4)) / 12)


def bell(freq, dur, decay=6.0, bright=0.35):
    t = np.arange(int(RATE * dur)) / RATE
    wave_ = np.sin(2 * np.pi * freq * t) + bright * np.sin(2 * np.pi * 2 * freq * t) \
        + 0.15 * bright * np.sin(2 * np.pi * 3 * freq * t)
    attack = np.minimum(1, t / 0.005)
    return wave_ * attack * np.exp(-decay * t)


def soft_square(freq, dur, decay=8.0):
    t = np.arange(int(RATE * dur)) / RATE
    wave_ = np.tanh(3 * np.sin(2 * np.pi * freq * t))
    return wave_ * np.minimum(1, t / 0.01) * np.exp(-decay * t)


def seq(parts, gap):
    """Superpose les sons de `parts`, chacun décalé de `gap` secondes."""
    total = max(int(i * gap * RATE) + len(p) for i, p in enumerate(parts))
    out = np.zeros(total)
    for i, p in enumerate(parts):
        start = int(i * gap * RATE)
        out[start:start + len(p)] += p
    return out


def save(name, samples, volume=0.6):
    samples = samples / max(1e-9, np.max(np.abs(samples))) * volume
    pcm = (samples * 32767).astype(np.int16)
    os.makedirs(OUT, exist_ok=True)
    with wave.open(f"{OUT}/{name}.wav", "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(pcm.tobytes())


def main():
    save("correct", seq([bell(note("E6"), 0.25), bell(note("A6"), 0.35)], 0.07), 0.5)
    save("wrong", seq([soft_square(note("A3"), 0.18), soft_square(note("F3"), 0.3)], 0.12), 0.35)
    save("combo", seq([bell(note(n), 0.25, 9) for n in ("C6", "E6", "G6", "C7")], 0.05), 0.45)
    save("complete", seq([bell(note(n), 0.8, 3.5) for n in ("C5", "E5", "G5", "C6")], 0.11)
         , 0.6)
    rng = np.random.default_rng(7)
    sparkle = [bell(f, 0.3, 10, 0.2) for f in rng.uniform(1800, 3600, 9)]
    save("chest", seq(sparkle, 0.045), 0.4)
    fanfare = seq([bell(note(n), 0.5, 4) for n in ("G4", "C5", "E5", "G5")], 0.1)
    chord = sum(bell(note(n), 1.1, 2.5) for n in ("C5", "E5", "G5", "C6"))
    save("level_up", np.concatenate([fanfare, chord]), 0.6)
    t = np.arange(int(RATE * 0.7)) / RATE
    noise = rng.normal(0, 1, len(t))
    whoosh = np.convolve(noise, np.ones(12) / 12, "same") * np.sin(np.pi * t / t[-1]) ** 2
    rise = bell(note("G5"), 0.6, 4) * 0.8
    save("streak", whoosh * 0.6 + np.pad(rise, (len(t) - len(rise), 0))[: len(t)], 0.5)
    print("Sons écrits dans", OUT)


if __name__ == "__main__":
    main()
