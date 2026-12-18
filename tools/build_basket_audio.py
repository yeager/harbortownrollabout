"""One-shot contacts at the three aerial platform work sites."""
from pathlib import Path
from math import exp, sin, tau
import random
import struct
import wave

RATE = 24000


def render(kind):
    rng = random.Random(385)
    low = 0
    for i in range(int(.55 * RATE)):
        t = i / RATE
        noise = rng.uniform(-1, 1)
        low += .24 * (noise - low)
        sample = 0
        if kind == "kite":
            for center, width in ((.08, .03), (.14, .027), (.235, .053), (.36, .032)):
                sample += exp(-((t-center)/width)**2) * (low + .24*noise)
            sample *= 1 + .35*sin(tau*(24*t+33*t*t))
        elif kind == "latch":
            for start, weight in ((.04, .52), (.18, 1), (.208, .36)):
                u = t-start
                if u >= 0:
                    sample += weight * (noise*exp(-190*u) + .42*exp(-47*u)*sin(tau*1620*u)
                                        + .25*exp(-34*u)*sin(tau*942*u))
        else:
            for start, weight in ((.06, 1), (.264, .36)):
                u = t-start
                if u >= 0:
                    sample += weight * (low*exp(-60*u) + .7*exp(-26*u)*sin(tau*(132*u-46*u*u))
                                        + .24*exp(-35*u)*sin(tau*318*u))
        yield sample * min(1, t*90, (.55-t)*90)


if __name__ == "__main__":
    for kind in ("latch", "kite", "ball"):
        samples = list(render(kind))
        scale = 24000 / max(map(abs, samples))
        out = Path(__file__).resolve().parents[1] / "audio" / f"basket_{kind}.wav"
        with wave.open(str(out), "wb") as stream:
            stream.setparams((1, 2, RATE, 0, "NONE", ""))
            stream.writeframes(struct.pack(f"<{len(samples)}h", *(round(x*scale) for x in samples)))
