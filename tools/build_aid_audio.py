"""Generate periodic wheel noise and paired paving-joint taps at walking pace."""
from pathlib import Path
import wave

import numpy as np

RATE = 32000
OUT = Path(__file__).resolve().parents[1] / "audio"


def render(name, duration, pace, axle_spacing, cutoff, seed):
    rng = np.random.default_rng(seed)
    t = np.arange(round(duration * RATE)) / RATE
    freq = np.fft.rfftfreq(len(t), 1 / RATE)
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    band = (freq / cutoff) / (1 + (freq / cutoff) ** 3)
    roll = np.fft.irfft(spectrum * band, n=len(t))
    roll *= 1 + .18 * np.sin(2 * np.pi * 7 * t / duration)
    for joint in range(5):
        arrival = (joint + rng.uniform(.04, .16)) * duration / 5
        for offset in [0, axle_spacing / pace]:
            age = (t - arrival - offset) % duration
            tap = np.exp(-age * 64) * (1 - np.exp(-age * 1400))
            roll += tap * (.49 * np.sin(2 * np.pi * cutoff * .62 * age)
                           + .16 * rng.standard_normal(len(t)))
    pcm = np.rint(roll * (20000 / np.max(np.abs(roll)))).astype("<i2")
    with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(pcm.tobytes())


if __name__ == "__main__":
    render("stroller_roll", 3.2, .97, .51, 275, 17)
    render("rollator_roll", 4.8, .61, .44, 620, 83)
    render("wheelchair_roll", 3.6, 1.12, .374, 385, 29)
