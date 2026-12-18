"""Loopable airflow at the rider's ears, with shared low-frequency turbulence."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(9541)
rate = 24000
frames = 6 * rate
hz = np.fft.rfftfreq(frames, 1/rate)


def noise(low, high):
    shape = (hz / np.hypot(hz, low))**3 / (1 + (hz/high)**2)
    x = np.fft.irfft(np.fft.rfft(rng.normal(size=frames)) * shape)
    return x / x.std()


body = noise(95, 360) * (1 + .11*noise(.4, 3))
ears = np.column_stack([body + .48*noise(270, 1550)*(1 + .15*noise(1, 8)) for _ in range(2)])
pcm = np.round(21000 * ears / np.max(np.abs(ears))).astype("<i2")
path = Path(__file__).resolve().parents[1] / "audio/rider_wind.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((2, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
