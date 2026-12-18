"""Render one soft pair of breaths, with irregular pulses and throat resonance."""
from math import exp, sin, tau
from pathlib import Path
import random
import struct
import wave

RATE = 24000


def render():
    rng = random.Random(37)
    phase = 0
    air = 0
    for i in range(2 * RATE):
        t = i / RATE
        breath = sin(tau * t / 2)
        phase += (25 + 1.7 * breath + .6 * sin(17*t) + rng.uniform(-2, 2)) / RATE
        air += .075 * (rng.uniform(-1, 1) - air)
        pulse = phase % 1
        throat = sin(tau * 4 * pulse) + .36 * sin(tau * 7 * pulse)
        rumble = exp(-4 * pulse) * (throat + 1.7 * air)
        yield abs(breath)**.65 * (rumble + .38 * air)


if __name__ == "__main__":
    samples = list(render())
    scale = 23000 / max(map(abs, samples))
    out = Path(__file__).resolve().parents[1] / "audio" / "cat_purr.wav"
    with wave.open(str(out), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x*scale) for x in samples)))
