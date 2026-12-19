"""A short slap of water followed by spray and rising bubbles."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
t = np.arange(int(rate * .88)) / rate
rng = np.random.default_rng(952)


def wash(width, attack, decay):
    noise = np.convolve(rng.normal(size=len(t)), np.ones(width) / np.sqrt(width), mode='same')
    return noise * (1 - np.exp(-t/attack)) * np.exp(-t/decay)


pcm = wash(95, .009, .094) + .58*wash(17, .031, .17) + .26*wash(3, .075, .23)
for i in range(165):
    start = int(rate * min(.76, rng.exponential(.14)))
    x = t[:min(len(t)-start, 2400)]
    freq = rng.uniform(340, 2550)
    bubble = np.sin(2*np.pi*freq*x*(1+3*x)) * np.exp(-x*freq*.085)
    pcm[start:start+len(x)] += bubble * rng.uniform(.03, .15) * np.exp(-start/rate*2)
pcm[-1600:] *= np.linspace(1, 0, 1600)
with wave.open(str(Path(__file__).resolve().parents[1] / 'audio/wake_slap.wav'), 'wb') as out:
    out.setparams((1, 2, rate, len(t), 'NONE', ''))
    out.writeframes((pcm * (27500 / np.max(np.abs(pcm)))).astype('<i2').tobytes())
