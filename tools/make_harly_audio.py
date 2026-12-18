"""Synthesize a loopable cruiser exhaust and a short diaphragm horn."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000
rng = np.random.default_rng(917)


def save(name, signal, rms):
    signal -= signal.mean()
    signal *= rms / signal.std()
    assert np.abs(signal).max() < .95
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(np.rint(signal * 32767).astype("<i2").tobytes())


# Unevenly spaced exhaust strokes. Wrap the resonant tails across the loop seam.
engine = np.zeros(4 * RATE)
t = np.arange(int(.14 * RATE)) / RATE
for cycle in range(60):
    for offset, strength in [(0, 1), (315 / 720, .88)]:
        start = round((cycle + offset) * RATE / 15 + rng.normal(0, 9))
        pressure = np.sin(2*np.pi*(82*t + .63*(1-np.exp(-165*t))))
        pressure += .46*np.sin(2*np.pi*151*t) * np.exp(-28*t)
        hiss = np.convolve(rng.normal(size=t.size), np.ones(8)/8, "same")
        pressure += (.56*hiss + .29*np.sin(2*np.pi*412*t))*np.exp(-95*t)
        pulse = pressure * (1-np.exp(-2200*t)) * np.exp(-50*t)
        engine[(start + np.arange(t.size)) % engine.size] += pulse * strength * rng.uniform(.87, 1.13)
save("harly_twin", np.tanh(engine * 1.8), .14)

t = np.arange(int(.41 * RATE)) / RATE
phase = 2*np.pi*(365*t - .28*(1-np.exp(-90*t)) + .014*np.sin(2*np.pi*19*t))
tone = sum(a*np.sin(n*phase) for n, a in enumerate([0, .66, 1, .53, .24, .12]))
envelope = (1-np.exp(-155*t))*np.exp(-67*np.maximum(0, t-.30))
save("horn_harly", tone * envelope, .112)
