"""Looping roller vibration, gear whine and aggregate tumbling in a mixer."""
import wave
from pathlib import Path
import numpy as np

rng = np.random.default_rng(1766)
rate = 24000
t = np.arange(5 * rate) / rate
frequencies = np.fft.rfftfreq(len(t), 1 / rate)


def rumble(center, width):
    spectrum = np.fft.rfft(rng.normal(size=len(t)))
    layer = np.fft.irfft(spectrum * np.exp(-.5*((frequencies-center)/width)**2))
    return layer / layer.std()


phase = 2*np.pi*t
load = .68 + .27*np.sin(.4*phase) + .05*np.sin(.8*phase)
rollers = .26*np.sin(78*phase + load) + .11*np.sin(312*phase + 2*load)
mix = rollers + .35*rumble(122, 49) + load*(.5*rumble(420, 230) + .11*rumble(1220, 520))
mix -= mix.mean()
pcm = np.round(mix * (20500 / np.max(np.abs(mix)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/mixer_drum.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
