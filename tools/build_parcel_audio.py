"""Generate short cardboard handling cues for the two-parcel route."""
import math
from pathlib import Path
import random
import struct
import wave

RATE = 24000
OUT = Path(__file__).resolve().parents[1] / "audio"


def carton(seed, pitch):
    rng = random.Random(seed)
    low = 0
    for i in range(round(.37 * RATE)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .24 * (noise - low)
        rustle = sum(math.exp(-((t - peak) / .018)**2)
                     for peak in (.028, .075, .091, .164, .22))
        sample = (.16 * low + .045 * noise) * rustle
        # Hollow panel resonance and a softer rebound on the second corner.
        for start, gain in ((.117, 1), (.158, .36)):
            u = t - start
            if u >= 0:
                ring = sum(math.sin(math.tau * pitch * hz * u) * weight
                           for hz, weight in ((114, .35), (185, .2), (354, .09)))
                sample += gain * (ring + low) * math.exp(-30*u) * min(1, u*850)
        yield sample * min(1, t*150, (.37-t)*100)


def write(name, boxes):
    samples = [0.] * round((boxes[-1][0] + .38) * RATE)
    for offset, seed, pitch in boxes:
        for i, value in enumerate(carton(seed, pitch)):
            samples[round(offset * RATE) + i] += value
    scale = 24000 / max(map(abs, samples))
    with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x*scale) for x in samples)))


if __name__ == "__main__":
    write("parcel_load", [(0, 17, .94), (.28, 19, 1.14)])
    write("parcel_drop", [(0, 23, 1.03)])
