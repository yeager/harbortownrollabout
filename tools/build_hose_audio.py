"""Generate the timed fire-hose test, including valve motion and water impact."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(711)
rate = 24000
t = np.arange(round(2.5 * rate)) / rate
freq = np.fft.rfftfreq(len(t), 1 / rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    layer = np.fft.irfft(spectrum * np.exp(-.5*((freq-center)/width)**2))
    return layer / layer.std()


def gate(start, rise, end, fall):
    return np.clip((t-start)/rise, 0, 1)*np.clip((end-t)/fall, 0, 1)


pressure = gate(.04, .16, 2.37, .1)
valve = band(580, 235)*(gate(.01, .005, .11, .095)+gate(2.31, .005, 2.43, .115))
jet = pressure*(.58*band(170, 72)+band(1350, 730)+.46*band(4800, 1500))
splash = gate(.46, .18, 2.5, .15)*(.83+.16*band(9, 6))*band(630, 300)
mix = 1.4*valve+jet+splash
pcm = np.round(mix*(23000/np.max(np.abs(mix)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/fire_hose.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
