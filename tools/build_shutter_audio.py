"""Roller shutter motor with ten steel slats in half a second."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(815)
t = np.arange(rate)/rate
noise = rng.normal(size=len(t))
motor = .22*np.sin(2*np.pi*113*t)+.13*np.sin(2*np.pi*226*t)
signal = motor + sum(np.roll(noise, i) for i in range(14)) / 19
for slat in range(20):
    age = (t-slat/20-rng.uniform(-.002, .002)) % 1
    ring = sum(np.sin(2*np.pi*f*age) for f in (187, 403, 982, 1720))
    signal += rng.uniform(.14,.28)*(ring+noise)*np.exp(-age*78)
pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/workshop_shutter.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
