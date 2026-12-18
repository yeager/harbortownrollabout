"""Generate short paper, hollow plastic and glass unloading sounds."""
import wave
from pathlib import Path
import numpy as np

rate = 24000
rng = np.random.default_rng(954)
for material in ("paper", "plastic", "glass"):
    samples = np.zeros(round(.54 * rate))
    for start in sorted(rng.uniform(0, .32, 24 if material == "paper" else 10)):
        offset = round(start * rate)
        t = np.arange(len(samples) - offset) / rate
        noise = rng.normal(size=t.size)
        if material == "paper":
            wavelet = np.diff(noise, prepend=0) * .17 + np.convolve(noise, np.ones(6)/6, "same")
            wavelet *= (1 - np.exp(-t * 95)) * np.exp(-t * 24)
        else:
            glass = material == "glass"
            f = rng.uniform(920, 2080) if glass else rng.uniform(180, 480)
            phase = np.pi * 2 * t * f
            wavelet = np.sin(phase) + .42 * np.sin(phase * 2.37) + .15 * np.sin(phase * 3.74)
            wavelet *= np.exp(-t * (17 if glass else 55))
            wavelet += noise * np.exp(-t * 140) * (.28 if glass else .85)
            wavelet *= np.minimum(1, t * 1700)
        samples[offset:] += wavelet * rng.uniform(.38, 1)
    samples[-720:] *= np.linspace(1, 0, 720)
    pcm = np.round(samples * (18000 / np.max(np.abs(samples)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / f"bin_{material}.wav"), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())
