"""Render fabric motion and the spring catch for a 0.56 s umbrella animation."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def render(opening):
    rng = np.random.default_rng(411 if opening else 412)
    t = np.arange(round(.56 * RATE)) / RATE
    noise = rng.normal(size=t.size)
    cloth = np.convolve(noise, np.ones(7) / 7, mode="same")
    cloth -= np.convolve(noise, np.ones(42) / 42, mode="same")
    envelope = np.sin(np.pi * t / .56) ** 2
    rustle = .15 * envelope
    for _ in range(24):
        at = rng.uniform(.14, .47) if opening else rng.uniform(.07, .42)
        rustle += rng.uniform(.05, .28) * np.exp(-((t-at)/rng.uniform(.003, .026))**2)
    signal = cloth * rustle
    if opening:
        # The taut canopy briefly resonates as the ribs lock.
        age = np.maximum(0, t-.39)
        signal += .55 * np.sin(2*np.pi*(122*age + 210*age**2)) * np.exp(-30*age)
    for offset, level in [(0, .85), (.022, .45)]:
        age = np.maximum(0, t - (.49 if opening else .024) - offset)
        ring = sum(np.sin(2*np.pi*f*age) for f in [815, 1745, 2830])
        signal += level * (.28*ring + .24*noise) * (1-np.exp(-3000*age)) * np.exp(-130*age)
    signal *= np.clip((t[-1]-t)*90, 0, 1)
    name = "umbrella_open.wav" if opening else "umbrella_close.wav"
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / name), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(signal * (22000 / np.max(abs(signal)))).astype("<i2").tobytes())


if __name__ == "__main__":
    render(True)
    render(False)
