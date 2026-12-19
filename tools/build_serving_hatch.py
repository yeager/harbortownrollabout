"""Generate latch, gas spring and rubber stop sounds for the ice cream van."""
from pathlib import Path
import wave
import numpy as np


def hatch(opening):
    rate = 24000
    t = np.arange(round(.65 * rate)) / rate
    rng = np.random.default_rng(216 if opening else 217)
    noise = rng.normal(size=t.size)
    hiss = np.convolve(noise, np.ones(5)/5, mode="same")
    hiss -= np.convolve(noise, np.ones(38)/38, mode="same")
    phase = np.clip((t-.05)/.40, 0, 1)
    strain = np.sin(2*np.pi*t*(210 + (63 if opening else -53)*t))
    signal = (.19*hiss + .022*strain) * np.sin(np.pi*phase)**2
    # The catch releases before the pistons extend and catches after they retract.
    latch = .015 if opening else .453
    stop = .411 if opening else .418
    for start, level in [(latch, .68), (latch+.024, .46), (stop, .24 if opening else 1)]:
        u = np.maximum(0, t-start)
        modes = (124, 191, 367) if start == stop else (756, 1143, 1864)
        ring = sum(np.sin(2*np.pi*hz*u) for hz in modes)
        signal += level * (1-np.exp(-1700*u)) * (.25*ring + .21*hiss) * np.exp(-(34 if start == stop else 85)*u)
    signal[-300:] *= np.linspace(1, 0, 300)
    name = "hatch_open.wav" if opening else "hatch_close.wav"
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(np.rint(signal * (22000/np.max(abs(signal)))).astype("<i2").tobytes())


if __name__ == "__main__":
    hatch(True)
    hatch(False)
