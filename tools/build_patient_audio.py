"""Render short ambulance loading and unloading effects with opposite wheel motion."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 24000
audio = Path(__file__).resolve().parents[1] / "audio"


def latch(t, pitch):
    return sum(gain * math.sin(math.tau * hz * pitch * t) * math.exp(-decay * t)
               for hz, gain, decay in [(103, .6, 27), (289, .38, 42),
                                        (932, .27, 75), (2340, .13, 118)])


for loading in (True, False):
    rng = random.Random(267)
    samples = []
    rumble = 0.0
    hits = [(.01, 1.7, .44), (.079, 1.1, .32), (1.24, .93, .76), (1.293, 1.44, .36)]
    hits += [(1.0, 1.35, .63), (1.05, 2.1, .26)] if loading else [(.22, 1.96, .49), (.265, 1.3, .46)]
    for i in range(round(1.6 * rate)):
        t = i / rate
        phase = min(1.0, max(0.0, (t - .22) / .86))
        progress = phase if loading else 1 - phase
        noise = rng.uniform(-1, 1)
        rumble += .085 * (noise - rumble)
        wheels = rumble + .065 * noise + .04 * math.sin(math.tau * (424 * t + 38 * progress))
        roll = wheels * math.sin(math.pi * phase) * (.44 + .76 * progress)
        for start, pitch, gain in hits:
            if 0 <= t - start < .3:
                roll += gain * latch(t - start, pitch)
        samples.append(roll)
    scale = 24600 / max(map(abs, samples))
    name = "patient_pickup.wav" if loading else "patient_handoff.wav"
    with wave.open(str(audio / name), "wb") as out:
        out.setparams((1, 2, rate, 0, "NONE", "NONE"))
        out.writeframes(b"".join(struct.pack("<h", round(value * scale)) for value in samples))
