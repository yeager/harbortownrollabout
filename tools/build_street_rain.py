"""Generate a circular stereo rain bed and scattered pavement drops with NumPy."""

from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(7461)
rate = 24000
frames = rate * 12
phase = 2 * np.pi * np.arange(frames) / frames
freq = np.fft.rfftfreq(frames, 1 / rate)


def bed():
    # Frequency-domain filtering keeps the boundary continuous.
    gain = (1 - np.exp(-((freq / 95) ** 2))) / np.sqrt(1 + (freq / 1400) ** 2)
    gain *= np.exp(-((freq / 8100) ** 4))
    track = np.fft.irfft(np.fft.rfft(rng.normal(size=frames)) * gain)
    return track / track.std()


common = bed()
rain = np.column_stack([0.60 * common + 0.8 * bed() for _ in range(2)])
rain *= (0.128 + 0.011 * np.sin(2 * phase) + 0.008 * np.cos(5 * phase))[:, None]
for _ in range(2100):
    length = rng.uniform(0.006, 0.045)
    offsets = np.arange(int(rate * length))
    t = offsets / rate
    f = rng.uniform(580, 3550)
    angle = rng.uniform(0.06, 1.51)
    noise = rng.normal(size=t.size)
    tap = np.sin(2 * np.pi * f * t * (1 + 0.18 * t / length)) + 0.4 * noise
    tap *= np.minimum(1, t * 2200) * np.exp(-6 * t / length)
    tap *= rng.uniform(0.045, 0.32)
    index = (rng.integers(frames) + offsets) % frames
    rain[index] += tap[:, None] * [np.cos(angle), np.sin(angle)]

pcm = np.rint(30000 * np.tanh(rain * 1.47)).astype("<i2")
path = Path(__file__).resolve().parents[1] / "audio" / "street_rain.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((2, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
