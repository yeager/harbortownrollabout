"""One rubber sole landing on a hollow boat deck."""
from pathlib import Path
from math import exp, sin, tau
import random
import struct
import wave


def step(rate):
    rng = random.Random(160)
    low = 0
    for i in range(rate // 2):
        t = i / rate
        low += .32 * (rng.uniform(-1, 1) - low)
        sample = .19 * low * exp(-((t-.05)/.024)**2)
        for start, weight in ((.08, 1), (.157, .51)):
            u = t - start
            if u < 0:
                continue
            panel = sum(gain * sin(tau * hz * u) * exp(-decay * u)
                        for hz, gain, decay in ((92, .47, 21), (158, .28, 29), (371, .14, 33), (712, .07, 42)))
            sample += weight * min(1, u*450) * (panel + low*exp(-60*u))
        yield sample * min(1, t*100, (.5-t)*100)


if __name__ == "__main__":
    rate = 24000
    samples = list(step(rate))
    scale = 23000 / max(map(abs, samples))
    out = Path(__file__).resolve().parents[1] / "audio" / "deck_step.wav"
    with wave.open(str(out), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x*scale) for x in samples)))
