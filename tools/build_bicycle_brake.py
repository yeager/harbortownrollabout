"""A short bicycle brake pad sound with a soft descending resonance."""

import math
from pathlib import Path
import random
import struct
import wave

rate = 32000
rng = random.Random(274)
frames = []
filtered = 0.0
phase = 0.0
for i in range(round(0.37 * rate)):
    t = i / rate
    envelope = min(1, t / 0.026) * (1 - t / 0.37) ** 1.4
    noise = rng.uniform(-1, 1)
    filtered += 0.38 * (noise - filtered)
    phase += math.tau * (1530 - 750 * t + 42 * math.sin(t * 45)) / rate
    chirp = 0.23 * math.sin(phase) + 0.05 * math.sin(phase * 2)
    scrape = 0.52 * filtered + 0.13 * noise
    frames.append(round(28600 * envelope * (chirp + scrape)))

path = Path(__file__).resolve().parents[1] / "audio" / "bicycle_brake.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(struct.pack(f"<{len(frames)}h", *frames))
