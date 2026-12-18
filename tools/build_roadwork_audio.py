"""Generate seamless asphalt cutter and pressurised paint loops."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(99172)
rate = 24000
phase = 2*np.pi*np.arange(5*rate)/rate
freq = np.fft.rfftfreq(len(phase), 1/rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(phase)))
    sound = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/width)**2))
    return sound/sound.std()


def write(name, signal):
    signal -= signal.mean()
    pcm = np.round(signal*(22000/max(abs(signal)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1]/"audio"/name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


# Drum turns 1.8 times per second. Stagger tooth impacts under varying load.
turn = 1.8*phase
teeth = (.5+.5*np.cos(32*turn+.3*np.sin(turn)))**4
grind = band(360, 165)+.48*band(1380, 620)+.16*band(3000, 700)
write("asphalt_cut.wav", .75*band(108, 38)+.3*np.sin(64*turn)
      + (.74+.16*np.cos(turn)+.43*teeth)*grind)
pressure = 1+.08*np.sin(14*phase)+.045*band(5, 2)
write("stripe_spray.wav", pressure*(band(3100, 950)+.6*band(6100, 1470))
      + .42*band(940, 300)+.16*np.sin(280*phase))
