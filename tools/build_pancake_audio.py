"""Air sweep and soft plate contact for the café roof rescue."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def save(name, samples):
    path = Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")
    samples[-300:] *= np.linspace(1, 0, 300)
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(samples * (22800 / np.max(abs(samples)))).astype("<i2").tobytes())


def flip(rng):
    # The blade takes 28 percent of the animation before the pancake lifts.
    duration = 1.9 * .72
    t = np.arange(round(duration * RATE)) / RATE
    noise = rng.normal(size=t.size)
    air = np.convolve(noise, np.hanning(29)/14, mode="same")
    air -= np.convolve(noise, np.hanning(117)/58, mode="same")
    sweep = np.exp(-((t-.18)/.12)**2) + .64*np.exp(-((t-.99)/.26)**2)
    whistle = np.sin(2*np.pi*t*(370 + 310*t - 185*t*t))
    return (air + .044*whistle)*sweep*np.minimum(t*40, 1)


def landing(rng):
    t = np.arange(round(.49 * RATE)) / RATE
    noise = np.convolve(rng.normal(size=t.size), np.ones(13)/13, mode="same")
    slap = noise + .62*np.sin(2*np.pi*t*(195-570*t))
    signal = slap*np.exp(-29*t)
    for hz, damping in [(1092, 13), (1730, 19), (2434, 33)]:
        signal += .082*np.sin(2*np.pi*t*hz)*np.exp(-damping*t)
    return signal * (1-np.exp(-1400*t))


if __name__ == "__main__":
    rng = np.random.default_rng(814)
    save("pancake_flip", flip(rng))
    save("pancake_plate", landing(rng))
