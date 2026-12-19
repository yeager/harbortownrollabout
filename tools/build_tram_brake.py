"""Soft disc resonance and friction as a tram comes to a stop."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
t = np.arange(int(rate * .84)) / rate
rng = np.random.default_rng(216)
phase = 2*np.pi*np.cumsum(888 - 66*t + 7*np.sin(32*t) + rng.normal(0, 9, len(t))) / rate
noise = np.convolve(rng.normal(size=len(t)), np.ones(8)/3, mode='same')
ring = .5*np.sin(phase) + .17*np.sin(phase*2.08) + .14*np.sin(phase*.53)
pressure = (.7 + .2*np.sin(t*21) + .1*np.sin(t*46)) * np.sin(np.pi*t/.84)**1.5
pcm = pressure * (ring + .44*noise)
with wave.open(str(Path(__file__).resolve().parents[1] / 'audio/tram_brake.wav'), 'wb') as out:
    out.setparams((1, 2, rate, len(t), 'NONE', ''))
    out.writeframes((pcm * (24300 / np.max(np.abs(pcm)))).astype('<i2').tobytes())
