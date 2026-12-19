"""Lotten easing against a timber landing, with a second softer contact and backwash."""

import math
import random
import struct
import wave
from pathlib import Path

rate = 24000
rng = random.Random(74)
samples = [0.0] * int(1.65 * rate)


def ring(start, pitch, decay, gain, sweep=0.0):
    first = round(start * rate)
    for i in range(min(len(samples) - first, round(7 * decay * rate))):
        t = i / rate
        phase = math.tau * (pitch * t + sweep * t * t / 2)
        samples[first + i] += (
            gain * math.sin(phase) * min(1, t / 0.004) * math.exp(-t / decay)
        )


for offset, gain in [(0.01, 1.0), (0.32, 0.36)]:
    for pitch, decay, level in [
        (85, 0.105, 0.66),
        (147, 0.075, 0.5),
        (260, 0.04, 0.23),
        (476, 0.025, 0.14),
    ]:
        ring(offset, pitch, decay, gain * level, -pitch * 0.5)
    # Brief stick-slip as the hull settles.
    for i in range(13):
        ring(
            offset + 0.05 + 0.009 * i + 0.0007 * i**2,
            365 - i * 10,
            0.016,
            gain * rng.uniform(0.03, 0.11),
        )

# Low, irregular wash and short rising bubble notes.
low = high = 0.0
for i in range(len(samples)):
    t = i / rate
    low += 0.24 * (rng.uniform(-1, 1) - low)
    high += 0.065 * (low - high)
    samples[i] += (
        (low - high) * 0.46 * math.sin(math.pi * i / len(samples)) ** 2 * math.exp(-t)
    )
for _ in range(48):
    start = rng.uniform(0.15, 1.34)
    pitch = rng.uniform(320, 1200)
    ring(start, pitch, rng.uniform(0.009, 0.032), rng.uniform(0.008, 0.053), pitch * 3)

path = Path(__file__).resolve().parents[1] / "audio" / "ferry_contact.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(
        b"".join(struct.pack("<h", round(25400 * math.tanh(v))) for v in samples)
    )
