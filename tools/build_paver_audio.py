"""Loopable conveyor flights, auger drive and aggregate sliding past the screed."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
length = 4
t = np.arange(rate * length) / rate
rng = np.random.default_rng(411)
freq = np.fft.rfftfreq(len(t), 1 / rate)
phase = np.pi * 2 * t


def grit(center, width):
    spectrum = np.fft.rfft(rng.normal(size=len(t)))
    band = np.fft.irfft(spectrum * np.exp(-((freq-center)/width)**2))
    return band / band.std()


# A chain flight passes the return sprocket four times per metre of paving.
drive = .16*np.sin(phase*78) + .09*np.sin(phase*156 + .4*np.sin(phase*2))
mix = drive + .11*grit(460, 340) + .04*grit(1900, 900)
for i in range(16):
    age = (t - i/4 - rng.uniform(-.005, .005)) % length
    strike = np.sin(2*np.pi*age*288) + .6*np.sin(2*np.pi*age*641)
    mix += rng.uniform(.26, .44)*strike*np.exp(-42*age)
    mix += .15*grit(960, 670)*np.exp(-((age-.06)/.042)**2)

out = Path(__file__).resolve().parents[1] / "audio" / "paver_feed.wav"
with wave.open(str(out), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes((mix * (23000 / np.max(np.abs(mix)))).astype("<i2").tobytes())
