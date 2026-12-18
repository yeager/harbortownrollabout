"""Lotten's short two-reed departure horn, dry mono for positional playback."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(907)
t = np.arange(rate)/rate
noise = np.convolve(rng.normal(size=len(t)), np.ones(8)/8, mode="same")
signal = .12*noise
for hz, delay, strength in [(175, .025, 1), (221, .059, .72)]:
    age = np.maximum(0, t-delay)
    pressure = (1-np.exp(-age*45))*np.exp(-np.maximum(0, age-.60)*16)
    phase = np.cumsum(2*np.pi*hz*(.96+.04*pressure+.002*np.sin(29*t)+.002*noise)/rate)
    for n, amplitude in enumerate([1, .61, .38, .16, .08, .045], 1):
        signal += strength*amplitude*pressure**(1+n*.19)*np.sin(n*phase+.3*n)
signal *= np.clip(t*50, 0, 1)*np.clip((1-t)*5, 0, 1)
pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
path = Path(__file__).resolve().parents[1]/"audio/ferry_departure.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
