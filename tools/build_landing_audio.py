"""Generate a tyre impact, suspension compression and quieter rebound."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 32000
rng = random.Random(391)
samples = []
rubber = 0.0
for i in range(round(.48 * rate)):
    t = i / rate
    rubber += .19 * (rng.uniform(-1, 1) - rubber)
    value = 0.0
    for start, weight in [(0, 1), (.029, .58), (.162, .23)]:
        u = t - start
        if u < 0:
            continue
        envelope = (1 - math.exp(-600 * u)) * math.exp(-16 * u)
        phase = math.tau * (66 * u + 2.4 * (1 - math.exp(-32 * u)))
        value += weight * envelope * (math.sin(phase) + .36 * math.sin(phase * 2.1)
                                      + 2.3 * rubber * math.exp(-14 * u))
    samples.append(value * min(1, (.48 - t) * 50))
scale = 24500 / max(map(abs, samples))
path = Path(__file__).resolve().parents[1] / "audio" / "suspension_landing.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x * scale) for x in samples)))
