"""Generate short cardboard handling cues for vehicle and walking deliveries."""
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
    save(name, samples)


def lid():
    # The birthday host opens the fold through 1.95 radians at 1.6 rad/s.
    rng = random.Random(194)
    duration = 1.95 / 1.6
    samples = list(carton(701, 1.27))
    samples.extend([0.] * round(RATE * duration))
    creases = [(rng.uniform(.19, duration), rng.uniform(.002, .041),
                rng.uniform(.035, .21)) for _ in range(32)]
    low = 0.
    for i in range(round(RATE * duration)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .32 * (noise - low)
        envelope = sum(g * math.exp(-((t - a) / w)**2) for a, w, g in creases)
        samples[i] += (low + .22 * noise) * envelope * math.sin(math.pi * t / duration)
    for i, x in enumerate(carton(485, 2.3)):
        samples[round((duration - .117) * RATE) + i] += .24 * x
    save("cake_lid", samples)


def save(name, samples):
    scale = 24000 / max(map(abs, samples))
    with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x*scale) for x in samples)))


if __name__ == "__main__":
    write("parcel_load", [(0, 17, .94), (.28, 19, 1.14)])
    write("parcel_drop", [(0, 23, 1.03)])
    write("carton_pickup", [(0, 340, 1.43)])
    lid()
