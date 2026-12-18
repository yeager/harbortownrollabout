"""Loopable snow discharge with auger pulses, impeller whine and granular spray."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
t = np.arange(rate * 4) / rate
rng = np.random.default_rng(814)


def noise(center, width):
    hz = np.fft.rfftfreq(t.size, 1 / rate)
    response = np.exp(-.5 * ((hz - center) / width)**2)
    signal = np.fft.irfft(response * np.fft.rfft(rng.normal(size=t.size)))
    return signal / signal.std()


phase = 2*np.pi*t
load = .8 + .15*np.sin(3*phase) + .05*np.sin(.75*phase)
fan = 119*phase + .36*np.sin(3*phase)
signal = load * (noise(250, 145) + .58*noise(1350, 900) + .25*noise(4100, 1300))
signal += .48*np.sin(fan) + .23*np.sin(2*fan)
# Random clumps hit the chute. Wrap tails to avoid cutting the loop.
age = t[:960]
for start in rng.integers(t.size, size=240):
    grain = rng.normal(size=age.size) * (1-np.exp(-1600*age)) * np.exp(-165*age)
    signal[(start + np.arange(age.size)) % t.size] += grain * rng.uniform(.25, 1.65)
signal -= signal.mean()
pcm = np.rint(signal * 4150 / signal.std())
assert np.max(np.abs(pcm)) < 32767
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/snow_discharge.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.astype("<i2").tobytes())
