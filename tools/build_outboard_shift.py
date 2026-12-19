"""Generate a short outboard gear engagement from the project root."""
import wave

import numpy as np

rate = 32000
t = np.arange(round(.24 * rate)) / rate
rng = np.random.default_rng(411)
mix = np.zeros_like(t)
# Selector detent followed by a heavier, damped knock through the transom.
for delay, gain, base in [(0, .35, 560), (.034, 1, 142), (.056, .22, 184)]:
    age = np.maximum(0, t - delay)
    hit = (1 - np.exp(-3600 * age))
    mix += gain * hit * rng.normal(size=t.size) * .34 * np.exp(-480 * age)
    for partial, level, damping in [(1, .7, 37), (2.43, .32, 63), (5.16, .21, 107)]:
        mix += gain * level * hit * np.sin(2 * np.pi * base * partial * age) * np.exp(-damping * age)
mix *= np.clip((t[-1] - t) / .012, 0, 1)
pcm = np.rint(mix * (27000 / np.max(np.abs(mix)))).astype('<i2')
with wave.open('audio/outboard_shift.wav', 'wb') as out:
    out.setparams((1, 2, rate, len(t), 'NONE', ''))
    out.writeframes(pcm.tobytes())
