"""Generate a synthetic, looping wood chipper cutting sound."""
from pathlib import Path
import wave

import numpy as np
from scipy.signal import butter, sosfilt

rate = 22050
duration = 3
count = rate * duration
rng = np.random.default_rng(42)
time = np.arange(count) / rate
noise = rng.standard_normal(count * 3)
filter_ = butter(2, [180, 2600], btype="bandpass", fs=rate, output="sos")
cutting = sosfilt(filter_, noise)[count:count * 2]
motor = sum(np.sin(2 * np.pi * 56 * harmonic * time) / harmonic
            for harmonic in range(1, 8))
envelope = .65 + .22 * np.sin(2 * np.pi * 24 * time) + .13 * np.sin(2 * np.pi * 37 * time)
signal = .18 * motor + .7 * cutting * envelope
# Circular transients keep the loop continuous across its boundary.
for start in rng.integers(0, count, 170):
    length = int(rng.integers(55, 190))
    decay = np.exp(-np.arange(length) / (length / 5))
    indices = (start + np.arange(length)) % count
    signal[indices] += rng.uniform(.12, .38) * decay * rng.standard_normal(length)
signal *= .82 / np.max(np.abs(signal))
output = Path(__file__).resolve().parents[1] / "audio" / "wood_chipper_cutting.wav"
with wave.open(str(output), "wb") as stream:
    stream.setnchannels(1)
    stream.setsampwidth(2)
    stream.setframerate(rate)
    stream.writeframes((signal * 32767).astype("<i2").tobytes())
