"""Loopable stereo rain, with small impacts scattered across the cab roof."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(5914)
rate = 24000
frames = 7*rate
mix = np.zeros((frames, 2))
t = np.arange(1440)/rate
for _ in range(2600):
    start = rng.integers(frames)
    size = rng.uniform(.55, 1.4)
    pan = rng.uniform(.12, 1.45)
    tone = 2*np.pi*t/size
    skin = np.sin(395*tone)+.52*np.sin(739*tone)+.31*np.sin(1280*tone)
    click = rng.normal(size=len(t))*np.exp(-t*950)
    drop = size**2*(skin*np.exp(-t*122/size)+click)*np.minimum(1, t*3300)
    mix[(start+np.arange(len(t))) % frames] += drop[:, None]*[np.cos(pan), np.sin(pan)]
mix -= mix.mean(axis=0)
pcm = np.round(mix*(23500/np.max(np.abs(mix)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/roof_rain.wav"), "wb") as stream:
    stream.setparams((2, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
