"""Generate the rubber ball squeak and a short, pitched dog greeting."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def save(name, samples):
    path = Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(samples * (22000 / np.max(abs(samples)))).astype("<i2").tobytes())


def squeak():
    t = np.arange(6000) / RATE
    pressure = np.sin(np.pi * t / .25) ** 2
    phase = np.cumsum(940 + 430 * pressure - 400 * t) * (2 * np.pi / RATE)
    return pressure * (np.sin(phase) + .25 * np.sin(2 * phase) + .09 * np.sin(3 * phase))


def woof():
    rng = np.random.default_rng(42)
    t = np.arange(9600) / RATE
    rise = 1 - np.exp(-90 * t)
    pitch = 164 + 260 * rise * np.exp(-10 * t) - 65 * t
    phase = np.cumsum(pitch + rng.normal(0, 65, len(t))) * (2 * np.pi / RATE)
    # A short noisy onset followed by falling throat resonances.
    sample = np.zeros_like(t)
    for n in range(1, 18):
        gain = .8 * np.exp(-((n * pitch - 535) / 210) ** 2)
        gain += .36 * np.exp(-((n * pitch - 1200) / 310) ** 2)
        sample += (.5 / n + gain) * np.sin(n * phase)
    breath = np.convolve(rng.normal(size=len(t)), np.ones(8) / 8, mode="same")
    return rise * np.exp(-11 * t) * (sample + (1 + 3 * np.exp(-50*t)) * breath) * np.minimum(1, (.4-t)*25)


if __name__ == "__main__":
    save("dog_ball", squeak())
    save("dog_greeting", woof())
