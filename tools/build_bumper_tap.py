"""Soft plastic bumper flex with a short secondary panel knock."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
t = np.arange(int(rate * .32)) / rate
rng = np.random.default_rng(815)
pcm = np.zeros_like(t)
for delay, gain in [(0, 1), (.047, .27), (.083, .09)]:
    x = np.maximum(0, t - delay)
    body = np.sin(2 * np.pi * (92 * x + .85 * (1 - np.exp(-x * 85))))
    panel = np.sin(2 * np.pi * 233 * x) + .4 * np.sin(2 * np.pi * 381 * x)
    tick = np.convolve(rng.normal(size=len(t)), np.ones(7) / 3, mode='same')
    pcm += gain * (1 - np.exp(-x * 1800)) * (
        body * np.exp(-x * 24) + .52 * panel * np.exp(-x * 48) + .46 * tick * np.exp(-x * 170))
pcm[-320:] *= np.linspace(1, 0, 320)
with wave.open(str(Path(__file__).resolve().parents[1] / 'audio/bumper_tap.wav'), 'wb') as out:
    out.setparams((1, 2, rate, len(t), 'NONE', ''))
    out.writeframes((pcm * (26800 / np.max(np.abs(pcm)))).astype('<i2').tobytes())
