"""Generate a periodic bed of granular snow compression under rolling tyres."""
import wave
from pathlib import Path
import numpy as np

rate = 24000
length = rate * 4
rng = np.random.default_rng(108)
frequencies = np.fft.rfftfreq(length, 1 / rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.normal(size=length))
    spectrum *= np.exp(-.5 * ((frequencies - center) / width) ** 2)
    signal = np.fft.irfft(spectrum)
    return signal / signal.std()


# Circular filtering keeps the boundary continuous when the stream wraps.
pressure = np.clip(.68 + .18 * band(8, 6), .2, 1.15)
snow = pressure * (.48 * band(330, 170) + .23 * band(1300, 500))
for _ in range(900):
    start = rng.integers(length)
    frames = np.arange(rng.integers(60, 780))
    envelope = np.sin(np.pi * frames / len(frames)) ** 3
    grain = rng.normal(size=len(frames)) * rng.uniform(.04, .36)
    snow[(start + frames) % length] += envelope * grain
snow -= snow.mean()
pcm = np.round(snow * (21000 / np.max(np.abs(snow)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/tire_snow.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
