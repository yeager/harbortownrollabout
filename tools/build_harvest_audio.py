"""Combine knife drive, dry stalks and a short cascade over a steel grate."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(312)
rate = 24000
t = np.arange(4*rate)/rate
freq = np.fft.rfftfreq(len(t), 1/rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    layer = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/width)**2))
    return layer/layer.std()


def write(name, signal):
    pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1]/"audio"/name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


phase = 2*np.pi*t
knife = (.5+.5*np.cos(17*phase+.3*np.sin(1.5*phase)))**6
straw = (.65+.12*band(6, 3))*(band(2450, 970)+.38*band(5700, 1100))
write("combine_header.wav", straw+.45*band(154, 46)+knife*(band(530, 145)+.64*band(1240, 320)))

# Sparse individual grains broaden to a continuous stream at peak flow.
flow = np.clip(t/.26, 0, 1)*np.clip((1.85-t)/.91, 0, 1)
hits = (rng.random(len(t)) < .24*flow)*rng.uniform(.2, 1, len(t))
ring = np.zeros_like(t)
for pitch in (672, 1075, 1760, 3240):
    ring += np.sin(phase*pitch)*np.exp(-t*136)
grain = np.convolve(hits, ring[:1200])[:len(t)]
write("barley_grate.wav", (.26*grain+flow*(band(2100, 830)+.55*band(490, 180)))[:2*rate])
