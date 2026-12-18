"""Loopable stern foam and bubble bursts for single and twin outboards."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(413)
rate = 24000
frames = 4 * rate
t = np.arange(frames) / rate
hz = np.fft.rfftfreq(frames, 1/rate)


def wash(low, high):
    shape = (hz / np.hypot(hz, low))**2 / (1 + (hz/high)**2)
    x = np.fft.irfft(shape * np.fft.rfft(rng.normal(size=frames)))
    return x / x.std()


def jet(pulse, depth):
    churn = wash(depth, depth*3) * (1 + .21*np.sin(2*np.pi*pulse*t))
    foam = wash(750, 2800) * (.66 + .14*wash(2, 11))
    signal = (churn + foam) * (1 + .12*wash(.7, 3))
    age = np.arange(900) / rate
    for _ in range(420):
        indices = (rng.integers(frames) + np.arange(len(age))) % frames
        bubble = np.sin(2*np.pi*rng.uniform(420, 2200)*age*(1 + 6*age))
        signal[indices] += rng.uniform(.25, 1.7)*bubble*np.exp(-age*145)
    return signal


for name, signal in [("motorboat", jet(54, 255)), ("police_boat", jet(43, 150)+jet(45, 154))]:
    signal *= 10**(-23/20) / np.sqrt(np.mean(signal**2))
    assert np.max(np.abs(signal)) < .95
    path = Path(__file__).resolve().parents[1] / "audio" / (name + "_wash.wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(np.round(signal * 32767).astype("<i2").tobytes())
