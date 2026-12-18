"""Loopable tyre contact with grass blades and loose stones."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(349)
rate = 24000
t = np.arange(4*rate)/rate
freq = np.fft.rfftfreq(len(t), 1/rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    layer = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/width)**2))
    return layer/layer.std()


def write(name, signal):
    pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1]/"audio"/name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


stems = band(1370, 605)+.38*band(3650, 1040)
write("tire_grass.wav", band(132, 72)+(.62+.16*band(9, 6))*stems)
stones = np.zeros_like(t)
for _ in range(1600):
    start = rng.integers(len(t))
    dt = t[:420]
    pulse = np.sin(2*np.pi*dt*rng.uniform(460, 3150))+.5*rng.standard_normal(len(dt))
    stones[(start+np.arange(len(dt))) % len(t)] += pulse*np.exp(-dt*rng.uniform(230, 640))
write("tire_gravel.wav", stones+.36*band(340, 167)+.21*band(1800, 780))
