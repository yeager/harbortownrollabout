"""Looping wash jets with pump vibration and irregular spray hitting metal."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def render():
    rng = np.random.default_rng(625)
    n = RATE * 3
    t = np.arange(n) / RATE
    freq = np.fft.rfftfreq(n, 1/RATE)

    def band(low, high):
        spectrum = np.fft.rfft(rng.normal(size=n))
        spectrum *= (1 - np.exp(-(freq/low)**2)) * np.exp(-(freq/high)**2)
        return np.fft.irfft(spectrum)

    pressure = .86 + .07*np.sin(2*np.pi*t) + .05*np.sin(2*np.pi*7*t/3)
    spray = band(950, 5700) * (.48 + .8*abs(band(1, 21)))
    splatter = band(135, 1150) * (.76 + 4*abs(band(4, 95)))
    motor = .09*np.sin(2*np.pi*98*t) + .035*np.sin(2*np.pi*294*t)
    return (spray + splatter)*pressure + motor


if __name__ == "__main__":
    signal = render()
    path = Path(__file__).resolve().parents[1] / "audio" / "car_wash.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(signal * (24000 / np.max(abs(signal)))).astype("<i2").tobytes())
