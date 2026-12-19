"""Synthesized selector movement and gear engagement for the five-speed racer."""

from pathlib import Path
import math
import random
import struct
import wave

rate = 32000
rng = random.Random(917)
frames = []
for i in range(round(0.24 * rate)):
    t = i / rate
    sample = 0.0
    for start, pitch, strength in [
        (0, 420, 0.38),
        (0.055, 820, 0.18),
        (0.088, 205, 0.72),
    ]:
        age = t - start
        if age < 0:
            continue
        envelope = min(1, age * 1200) * math.exp(-age * 46)
        phase = math.tau * pitch * age
        sample += (
            strength
            * envelope
            * (
                math.sin(phase)
                + 0.55 * math.sin(phase * 2.43)
                + 0.28 * math.sin(phase * 5.18)
                + rng.uniform(-0.45, 0.45)
            )
        )
    frames.append(round(26000 * math.tanh(sample)))
path = Path(__file__).resolve().parents[1] / "audio" / "racing_shift.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(struct.pack(f"<{len(frames)}h", *frames))
