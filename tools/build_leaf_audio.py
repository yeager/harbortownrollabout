"""Loopable rustling canopy with independently moving layers of leaves."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(815)
rate = 24000
frames = rate * 8
hz = np.fft.rfftfreq(frames, 1/rate)


def band(center, spread):
    shape = np.exp(-.5*((hz-center)/spread)**2)
    shape[0] = 0
    signal = np.fft.irfft(shape*np.fft.rfft(rng.normal(size=frames)))
    return signal / signal.std()


leaves = np.zeros(frames)
for center in (560, 1350, 3200, 5400):
    gust = np.clip(.55 + .22*band(.55, .4), .08, 1)
    flutter = np.clip(.64 + .24*band(12, 8), .05, 1.4)
    leaves += gust * flutter * band(center, center*.32) * (560/center)**.43
pcm = np.round(19200*leaves/np.max(np.abs(leaves))).astype("<i2")
path = Path(__file__).resolve().parents[1]/"audio/tree_leaves.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
