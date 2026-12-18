"""Generate latch release, hinge movement and damped door closure."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 24000
for heavy in (False, True):
    rng = random.Random(484 + heavy)
    samples = []
    low = 0
    for frame in range(rate):
        t = frame / rate
        noise = rng.uniform(-1, 1)
        low += .105 * (noise - low)
        sample = 0
        for start, freq, gain, decay in [
            (.012, 1530, .22, .009), (.044, 620, .35, .014), (.071, 270, .22, .027),
            (.48, 96, .65, .072), (.487, 183, .39, .041), (.5, 720, .32, .014),
            (.519, 1420, .17, .013), (.526, 61, .27, .085)
        ]:
            age = t - start
            if age >= 0:
                phase = math.tau * freq * (.77 if heavy else 1) * age
                impact = math.sin(phase) + (noise if freq > 400 else 3 * low)
                sample += gain * impact * min(1, age * 1100) * math.exp(-age / decay)
        if .09 < t < .48:
            sample += .28 * low * math.sin(math.pi * (t - .09) / .39) ** 2
        samples.append(sample * min(1, (1-t) * 25))
    scale = 21500 / max(map(abs, samples))
    name = "truck" if heavy else "car"
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / f"door_{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{rate}h", *(round(x * scale) for x in samples)))
