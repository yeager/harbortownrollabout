"""Looping steel blade rumble with granular snow spilling over the edge."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
n = 4 * rate
rng = np.random.default_rng(413)
hz = np.fft.rfftfreq(n, 1 / rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.normal(size=n))
    samples = np.fft.irfft(spectrum * np.exp(-.5 * ((hz - center) / width)**2))
    return samples / samples.std()


pressure = np.clip(1 + .21 * band(5, 2) + .09 * band(19, 7), .32, 1.65)
steel = band(116, 22) + .48 * band(284, 21) + .19 * band(820, 42)
snow = band(520, 265) + .42 * band(2050, 900) + .16 * band(4900, 1200)
grains = np.maximum(0, band(85, 65))**2
mix = pressure * (.62 * steel + snow * (.73 + .24 * grains))
pcm = np.tanh(.32 * mix) * 26500
with wave.open(str(Path(__file__).resolve().parents[1] / 'audio/plough.wav'), 'wb') as out:
    out.setparams((1, 2, rate, n, 'NONE', ''))
    out.writeframes(pcm.astype('<i2').tobytes())
