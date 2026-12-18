"""Soft stick-slip friction of a loaded pivot under articulation."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(5152)
rate = 24000
frames = rate*4
signal = np.zeros(frames)
t = np.arange(rate//10)/rate
for _ in range(24):
    start = rng.integers(frames)
    pitch = rng.uniform(138, 256)
    gap = rng.uniform(.006, .018)
    gain = rng.uniform(.3, 1)
    for i in range(rng.integers(3, 13)):
        phase = 2*np.pi*pitch*t
        tone = np.sin(phase)+.43*np.sin(phase*2.35)+.14*np.sin(phase*5.1)
        pulse = (tone+.24*rng.normal(size=len(t)))*np.minimum(1, t*900)*np.exp(-t*82)
        signal[(start+np.arange(len(t))) % frames] += gain*pulse
        start += round(gap*rate*rng.uniform(.8, 1.2))
        pitch *= 1.013
pcm = np.round(signal*(21500/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/hitch_flex.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
