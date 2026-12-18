"""Looping bow wave with overlapping slaps and short spray tails."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(514)
rate = 24000
frames = 6 * rate
signal = np.zeros(frames)
t = np.arange(rate) / rate
for _ in range(32):
    i = (rng.integers(frames) + np.arange(rate)) % frames
    noise = rng.normal(size=rate)
    body = np.convolve(noise, np.ones(29)/29, mode="same")
    foam = np.convolve(noise, np.ones(5)/5, mode="same") - body
    slap = body * (1-np.exp(-95*t)) * np.exp(-t*rng.uniform(8, 18))
    spray = foam * (1-np.exp(-18*t)) * np.exp(-t*rng.uniform(4, 9))
    signal[i] += rng.uniform(.25, 1) * (slap+.32*spray)*np.clip((1-t)*10, 0, 1)
pcm = np.round(signal*(21200/np.max(np.abs(signal)))).astype("<i2")
path = Path(__file__).resolve().parents[1]/"audio/hull_wave.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
