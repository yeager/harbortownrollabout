"""Periodic gear mesh, shaft harmonics and bearing noise for reversing cars."""

import math
from pathlib import Path
import random
import struct
import wave

rate = 24000
rng = random.Random(1986)
frames = []
for i in range(2 * rate):
    angle = math.tau * i / rate
    shaft = 15 * angle
    mesh = 19 * shaft + 0.32 * math.sin(shaft) + 0.21 * math.sin(2.5 * angle)
    whir = (
        0.49 * math.sin(mesh) + 0.20 * math.sin(2 * mesh) + 0.075 * math.sin(3 * mesh)
    )
    load = 0.82 + 0.11 * math.sin(shaft) + 0.07 * math.cos(3.5 * angle)
    friction = 0.08 * math.sin(8 * shaft) + 0.035 * rng.uniform(-1, 1)
    frames.append(round(28600 * (whir * load + friction)))

path = Path(__file__).resolve().parents[1] / "audio" / "reverse_gear.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(struct.pack(f"<{len(frames)}h", *frames))
