"""Granular contacts against a steel bucket during scooping and unloading."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(1286)
rate = 24000
for scoop in (True, False):
    duration = .51 if scoop else .79
    sound = np.zeros(round(duration * rate))
    for _ in range(260 if scoop else 510):
        start = rng.beta(2.2, 1.8 if scoop else 3.3) * (duration - .08)
        offset = round(start * rate)
        t = np.arange(round(.078 * rate)) / rate
        phase = np.pi * 2 * t * rng.uniform(310, 2600)
        stone = np.sin(phase) + .4 * np.sin(phase * 2.45) + rng.normal(size=t.size)
        stone *= np.exp(-t * rng.uniform(90, 350)) * np.minimum(1, t * 2400)
        sound[offset:offset + t.size] += stone * rng.uniform(.05, 1) ** 2
    t = np.arange(len(sound)) / rate
    if scoop:
        drag = np.convolve(rng.normal(size=t.size), np.ones(12) / 5, "same")
        drag += .18 * np.sin(2 * np.pi * t * (245 - 92 * t))
        sound += drag * np.sin(np.pi * t / duration) ** 2
    else:
        for frequency in [123, 292, 637]:
            sound += .22 * np.sin(2 * np.pi * frequency * t) * np.exp(-t * 8)
    sound *= np.minimum(1, t * 100)
    sound[-480:] *= np.linspace(1, 0, 480)
    pcm = np.round(np.tanh(sound * .65) * 22100).astype("<i2")
    name = "gravel_scoop" if scoop else "gravel_drop"
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / f"{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())
