"""Dry leaves caught by a rotating brush and drawn into a suction hose."""
from pathlib import Path
import wave

import numpy as np

rate = 32000
rng = np.random.default_rng(1284)
t = np.arange(round(.47 * rate)) / rate
noise = rng.standard_normal(len(t))
# Short, staggered crinkles over the lower, longer suction sound.
air = np.convolve(noise, np.hanning(24) / 12, mode="same")
sound = air * np.sin(np.pi * t / .47) ** 2
for i in range(34):
    age = np.maximum(0, t - rng.uniform(.006, .27))
    shape = np.minimum(age / .0018, 1) * np.exp(-age / rng.uniform(.007, .038))
    rustle = rng.standard_normal(len(t))
    bands = np.convolve(rustle, [.16, .28, 0, -.28, -.16], mode="same")
    sound += rng.uniform(.12, .48) * shape * bands
sound *= np.clip((.47 - t) / .05, 0, 1)
pcm = np.rint(sound * (24000 / np.max(np.abs(sound)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/leaf_sweep.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
