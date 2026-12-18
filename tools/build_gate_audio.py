"""Periodic reduction gear, wheel rumble and irregular rack impacts."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(413)
t = np.arange(rate*2)/rate
phase = 2*np.pi*89*t + .35*np.sin(2*np.pi*7*t)
motor = .24*np.sin(phase)+.17*np.sin(phase*2)+.08*np.sin(phase*7)
noise = rng.normal(size=len(t))
rollers = sum(np.roll(noise, i) for i in range(19)) / 19
rack = np.zeros_like(t)
for i in range(24):
    age = (t-i/12-rng.uniform(-.003, .003)) % 2
    strike = np.sin(2*np.pi*345*age)+.38*np.sin(2*np.pi*1283*age)+.6*noise
    rack += strike*np.exp(-age*90)*rng.uniform(.08, .32)
signal = motor + rollers*.72 + rack
pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/gate_drive.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
