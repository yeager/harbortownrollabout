"""A rubber tyre crossing a recessed rail head and its flangeway."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(744)
rate = 24000
t = np.arange(rate//5)/rate
mix = np.zeros_like(t)
for delay, gain in [(0, 1), (.011, .57)]:
    dt = np.maximum(0, t-delay)
    phase = 2*np.pi*dt
    tyre = (.78*np.sin(104*phase)+.39*np.sin(197*phase))*np.exp(-dt*38)
    steel = (.22*np.sin(740*phase)+.13*np.sin(1890*phase))*np.exp(-dt*28)
    edge = rng.normal(size=len(t))*.27*np.exp(-dt*225)
    mix += gain*np.minimum(1, dt*1800)*(tyre+steel+edge)
pcm = np.round(mix*(22000/np.max(np.abs(mix)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/tire_rail.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
