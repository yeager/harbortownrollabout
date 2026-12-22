"""Synthesize an original tyre entry splash; no recordings or external samples.

A short water-pressure pulse opens into turbulent spray and irregular droplets.
The separate tire_water_spray asset already supplies continuous wet-road roll.
Reproducible seed 4519; mono PCM16 at 44.1 kHz; peak limited to -6 dBFS.
"""
from pathlib import Path
import wave

import numpy as np

RATE = 44100
DURATION = .58
SEED = 4519
PEAK_DBFS = -6.0


def synthesize():
    rng = np.random.default_rng(SEED)
    time = np.arange(round(RATE * DURATION)) / RATE
    frequencies = np.fft.rfftfreq(len(time), 1 / RATE)

    def band(low, high):
        spectrum = np.fft.rfft(rng.normal(size=len(time)))
        curve = (1 - np.exp(-(frequencies / low) ** 4))
        curve *= np.exp(-(frequencies / high) ** 2)
        noise = np.fft.irfft(spectrum * curve, n=len(time))
        return noise / noise.std()

    # One contact, rather than three prerecorded axle impacts. Actual front,
    # rear and trailer contacts are already detected by the wheel sweep.
    pressure = (1 - np.exp(-time / .004)) * np.exp(-time / .055)
    signal = .72 * band(90, 720) * pressure
    turbulence = band(3, 24)
    modulation = np.clip(1 + .17 * turbulence, .5, 1.5)
    spray = (1 - np.exp(-time / .012)) * np.exp(-time / .14)
    signal += .70 * band(430, 6800) * spray * modulation
    signal += .24 * band(2600, 10500) * (1 - np.exp(-time / .022)) * np.exp(-time / .17)

    # Aperiodic broadband droplet bursts avoid fixed-pitch chirps and bubbling
    # tones. All noise and envelopes are generated here from the fixed seed.
    droplets = band(850, 8200)
    for onset in rng.uniform(.025, .39, 24):
        age = np.maximum(0, time - onset)
        decay = rng.uniform(.007, .023)
        envelope = (1 - np.exp(-age / .0015)) * np.exp(-age / decay)
        signal += droplets * envelope * rng.uniform(.06, .16) * np.exp(-onset / .26)

    # Gentle compression retains a clear wash without an isolated near-full-
    # scale transient. Remove DC after shaping, retaining silent endpoints.
    signal = np.tanh(signal)
    fade = np.minimum(time / .003, 1) * np.minimum((time[-1] - time) / .025, 1)
    signal *= fade
    signal -= fade * signal.sum() / fade.sum()
    signal *= 10 ** (PEAK_DBFS / 20) / np.max(np.abs(signal))
    return np.rint(signal * 32767).astype("<i2")


def main():
    destination = Path(__file__).resolve().parents[1] / "audio/tyre_puddle.wav"
    with wave.open(str(destination), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(synthesize().tobytes())


if __name__ == "__main__":
    main()
