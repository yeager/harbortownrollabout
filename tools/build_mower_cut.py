"""Looping clippings and short stalk impacts under a twin-blade mower."""
from pathlib import Path
import wave
import numpy as np

rate = 32000
n = 3 * rate
rng = np.random.default_rng(814)
t = np.arange(n) / rate
hz = np.fft.rfftfreq(n, 1 / rate)


def noise(center, width):
    spectrum = np.fft.rfft(rng.normal(size=n))
    samples = np.fft.irfft(spectrum * np.exp(-.5 * ((hz - center) / width)**2))
    return samples / samples.std()


# A slight difference in blade speeds produces a slowly beating flutter.
flutter = 1 + .26 * np.sin(2*np.pi*92*t) + .21 * np.sin(2*np.pi*95*t)
load = np.clip(1 + .18 * noise(7, 4), .3, 1.65)
shreds = noise(1400, 770) + .46 * noise(3600, 930)
snaps = np.maximum(0, noise(110, 75))**2 * noise(2500, 1200)
mix = load * (flutter * (.73 * shreds + .66 * noise(380, 125)) + .29 * snaps)
pcm = np.tanh(.32 * mix) * 26500
with wave.open(str(Path(__file__).resolve().parents[1] / 'audio/mower_cut.wav'), 'wb') as out:
    out.setparams((1, 2, rate, n, 'NONE', ''))
    out.writeframes(pcm.astype('<i2').tobytes())
