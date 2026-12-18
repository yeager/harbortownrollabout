"""Looping piston strokes, valve impacts and slurry flow for the pump truck."""
import wave
from pathlib import Path
import numpy as np

rate = 24000
rng = np.random.default_rng(625)
t = np.arange(4 * rate) / rate
freq = np.fft.rfftfreq(len(t), 1 / rate)


def noise(center, width):
    spectrum = np.fft.rfft(rng.normal(size=len(t)))
    layer = np.fft.irfft(spectrum * np.exp(-.5 * ((freq - center) / width)**2))
    return layer / layer.std()


stroke = np.sin(np.pi * 1.5 * t)**2
flow = (.52 + .48 * stroke) * (.28 * noise(320, 180) + .09 * noise(1480, 670))
flow += .34 * np.sin(2 * np.pi * 69 * t + 2 * stroke) * (.45 + stroke)
for index in range(6):
    age = (t - index / 1.5 - .08) % 4
    pulse = np.sin(2 * np.pi * (107 + 9 * (index % 2)) * age) + .35 * noise(720, 440)
    flow += pulse * np.exp(-age * 21) * (1 - np.exp(-age * 660))
flow -= flow.mean()
pcm = np.round(flow * (20600 / np.max(np.abs(flow)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/concrete_flow.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
