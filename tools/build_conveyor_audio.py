"""Rebuild the concrete plant roller and aggregate loop from the project root."""
import wave

import numpy as np

rate = 32000
# One joint passes the transfer roller every 2.4 metres.
n = round(rate * 2.4 / .85)
phase = np.arange(n) / n
rng = np.random.default_rng(917)
freq = np.fft.rfftfreq(n, 1 / rate)


def noise(center, width):
    spectrum = np.fft.rfft(rng.normal(size=n))
    band = np.fft.irfft(spectrum * np.exp(-.5 * ((freq - center) / width) ** 2), n=n)
    return band / band.std()


def tone(cycles):
    return np.sin(2 * np.pi * cycles * phase)


rollers = noise(270, 105) * (.22 + .06 * tone(17))
drive = (.37 * tone(139) + .21 * tone(278) + .08 * tone(1112)) * (1 + .09 * tone(4))
age = phase * n / rate
joint = (tone(342) + noise(600, 240) * .55) * (1 - np.exp(-900 * age)) * np.exp(-28 * age)
grit = .08 * noise(2200, 900)
for start in rng.integers(n, size=240):
    t = np.arange(1600) / rate
    click = np.sin(2 * np.pi * rng.uniform(900, 5200) * t) * np.exp(-t * rng.uniform(180, 600))
    grit[(start + np.arange(len(t))) % n] += click * rng.uniform(.05, .43)

mix = drive + rollers + joint + grit
mix -= mix.mean()
pcm = np.rint(mix * (28000 / np.max(np.abs(mix)))).astype('<i2')
with wave.open('audio/conveyor.wav', 'wb') as out:
    out.setparams((1, 2, rate, n, 'NONE', ''))
    out.writeframes(pcm.tobytes())
