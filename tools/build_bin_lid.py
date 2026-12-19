"""Synthesize a hollow plastic lid striking the rim, then bouncing twice."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 22050
rng = random.Random(573)
samples = [0.0] * int(.31 * rate)
for delay, gain, tuning in [(0, 1, 1), (.053, .36, 1.07), (.083, .14, 1.1)]:
    start = round(delay * rate)
    for i in range(len(samples) - start):
        t = i / rate
        click = rng.uniform(-1, 1) * math.exp(-260 * t)
        shell = sum(amp * math.sin(math.tau * freq * tuning * t) * math.exp(-decay * t)
                    for freq, amp, decay in [(146, .46, 26), (319, .32, 38),
                                             (568, .23, 56), (1247, .18, 83)])
        samples[start + i] += gain * (click + shell) * min(1, t * 2400)
scale = 26000 / max(map(abs, samples))
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/bin_lid.wav"), "wb") as out:
    out.setparams((1, 2, rate, 0, "NONE", "NONE"))
    out.writeframes(b"".join(struct.pack("<h", round(x * scale)) for x in samples))
