"""Generate two original, non-looping gull calls for the waterfront."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 24000
rng = random.Random(938)
for take, calls in enumerate((
    [(0, .54, 780, 1240, 670), (.67, .27, 820, 1120, 690), (1.05, .24, 790, 1050, 610)],
    [(0, .24, 640, 960, 710), (.39, .87, 690, 1310, 560)],
)):
    samples = []
    for start, duration, low, high, end in calls:
        samples.extend([0] * (round(start * rate) - len(samples)))
        phase = 0.0
        count = round(duration * rate)
        for i in range(count):
            u = i / (count - 1)
            t = i / rate
            bend = (1 - math.exp(-17 * u)) * (1 - u**1.8)
            pitch = low + (end - low) * u + (high - low) * bend
            pitch += 28 * math.sin(42 * t) + rng.gauss(0, 21)
            phase += math.tau * pitch / rate
            breath = math.sin(math.pi * u**.65)**.8 * (1 + .14 * math.sin(229 * t))
            tone = math.sin(phase) + .58 * math.sin(2 * phase) + .26 * math.sin(3 * phase)
            samples.append(round(9300 * breath * (tone + rng.gauss(0, .04))))
    path = Path(__file__).resolve().parents[1] / "audio" / f"quay_gull_{take}.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *samples))
    print(path.name, len(samples) / rate, max(map(abs, samples)))
