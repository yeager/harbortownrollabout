"""Generate original mono tyre splash, with a low slap and a trailing fan of spray."""
from pathlib import Path
import wave
import numpy as np

rate = 44100
rng = np.random.default_rng(4519)
t = np.arange(int(rate * .76)) / rate

def band(low, high):
    freqs = np.fft.rfftfreq(len(t), 1 / rate)
    spectrum = np.fft.rfft(rng.normal(size=len(t)))
    noise = np.fft.irfft(spectrum * (1 - np.exp(-(freqs / low)**4)) * np.exp(-(freqs / high)**2))
    return noise / noise.std()

signal = np.zeros_like(t)
for delay, gain, decay in [(0, 1, .085), (.074, .57, .12), (.148, .28, .10)]:
    age = np.maximum(0, t - delay)
    slap = band(65, 390) + .62 * band(390, 1800)
    signal += gain * slap * (1 - np.exp(-age * 260)) * np.exp(-age / decay)
signal += band(1300, 8800) * (1 - np.exp(-t * 15)) * np.exp(-t * 5) * .78
for onset in rng.exponential(.116, 340):
    age = np.maximum(0, t - onset)
    phase = rng.uniform(360, 3900) * age * (1 + 6 * age)
    signal += .26 * np.sin(2*np.pi*phase) * np.exp(-age * rng.uniform(105, 400))
signal *= np.clip((t[-1] - t) * 15, 0, 1)
pcm = (signal * (29300 / np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/tyre_puddle.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
