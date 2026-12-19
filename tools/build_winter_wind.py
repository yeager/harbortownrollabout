"""Generate a seamless winter gust bed, with slow stereo movement."""

import subprocess
from pathlib import Path
import numpy as np

rng = np.random.default_rng(202612)
rate = 24000
count = 18 * rate
phase = 2 * np.pi * np.arange(count) / count
freq = np.fft.rfftfreq(count, 1 / rate)


def band(center, width):
    gain = np.exp(-0.5 * ((freq - center) / width) ** 2)
    gain *= 1 - np.exp(-((freq / 95) ** 2))
    samples = np.fft.irfft(np.fft.rfft(rng.normal(size=count)) * gain)
    return samples / samples.std()


air = band(240, 165)
gust = (
    0.57
    + 0.21 * np.sin(2 * phase)
    + 0.13 * np.sin(5 * phase)
    + 0.08 * np.cos(9 * phase)
)
tracks = []
for side in [-1, 1]:
    sweep = gust * (1 + side * 0.17 * np.sin(3 * phase))
    low = 0.74 * air + 0.53 * band(295, 182)
    high = 0.42 * band(1100, 620) + 0.18 * band(2800, 1100)
    tracks.append(low * sweep + high * sweep**2)
pcm = np.tanh(0.32 * np.column_stack(tracks)).astype("<f4")
path = Path(__file__).resolve().parents[1] / "audio" / "winter_wind.ogg"
subprocess.run(
    [
        "ffmpeg",
        "-v",
        "error",
        "-y",
        "-f",
        "f32le",
        "-ar",
        str(rate),
        "-ac",
        "2",
        "-i",
        "pipe:0",
        "-c:a",
        "libvorbis",
        "-q:a",
        "5",
        str(path),
    ],
    input=pcm.tobytes(),
    check=True,
)
