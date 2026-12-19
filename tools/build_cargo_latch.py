"""Synthesize a cargo door locking bar snapping into its keeper."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 24000
rng = random.Random(731)
samples = [0.0] * round(.48 * rate)
for delay, gain, pitch in [(0, .35, 1.34), (.075, .87, .93), (.112, .31, 1.08)]:
    start = round(delay * rate)
    for i in range(len(samples) - start):
        t = i / rate
        tap = rng.uniform(-1, 1) * math.exp(-310 * t)
        bar = sum(level * math.sin(math.tau * hz * pitch * t) * math.exp(-decay * t)
                  for hz, level, decay in [(109, .66, 27), (371, .32, 38),
                                           (1084, .26, 19), (2478, .14, 33)])
        samples[start + i] += gain * (tap + bar) * min(1, t * 5600)
scale = 25500 / max(map(abs, samples))
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/cargo_latch.wav"), "wb") as out:
    out.setparams((1, 2, rate, 0, "NONE", "NONE"))
    out.writeframes(b"".join(struct.pack("<h", round(value * scale)) for value in samples))
