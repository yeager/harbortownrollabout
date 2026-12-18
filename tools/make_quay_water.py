"""Small overlapping waves and air bubbles under a sheltered quay."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(744)
water = np.zeros(12 * rate)
t = np.arange(2 * rate) / rate
hz = np.fft.rfftfreq(len(t), 1 / rate)


def wash(center, width):
    spectrum = np.fft.rfft(rng.normal(size=len(t)))
    y = np.fft.irfft(spectrum * np.exp(-.5*((hz-center)/width)**2))
    return y / y.std()


def add(start, sound):
    water[(round(start*rate) + np.arange(len(sound))) % len(water)] += sound


for onset in np.arange(0, 12, .75) + rng.uniform(-.28, .28, 16):
    swell = wash(165, 88) + .47*wash(710, 425) + .16*wash(2750, 950)
    envelope = (1-np.exp(-9*t))*np.exp(-rng.uniform(2.5, 4.5)*t)
    add(onset, rng.uniform(.26, .9)*swell*envelope)
    for _ in range(rng.integers(10, 32)):
        age = t[:3600]
        pitch = rng.uniform(220, 1300)
        bubble = np.sin(2*np.pi*pitch*age*(1 + 1.8*age))
        bubble *= (1-np.exp(-1600*age))*np.exp(-rng.uniform(38, 105)*age)
        add(onset + rng.exponential(.23), rng.uniform(.15, .95)*bubble)
water -= water.mean()
pcm = np.rint(27100 * np.tanh(water*.86)).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/quay_water.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
