"""Synthesize seamless, fictional diesel motor loops from periodic components."""

import math
from pathlib import Path
import random
import struct
import wave

RATE = 44100
SECONDS = 2
AUDIO_DIRECTORY = Path(__file__).resolve().parents[1] / "audio"


def write_loop(name, firing_hz, shaft_hz, breath, level_db, seed):
    randomizer = random.Random(seed)
    harmonics = [
        (firing_hz * (index + 1), 0.44 / (index + 1) ** 1.15,
         randomizer.uniform(0, math.tau))
        for index in range(10)
    ]
    wash = [
        (frequency, breath * randomizer.uniform(.45, 1.0), phase)
        for frequency, phase in (
            (randomizer.randrange(145, 690) / 2, randomizer.uniform(0, math.tau))
            for _ in range(18)
        )
    ]
    samples = []
    for frame in range(RATE * SECONDS):
        angle = math.tau * frame / RATE
        shaft = math.sin(shaft_hz * angle)
        firing = sum(amplitude * math.sin(frequency * angle + phase)
                     for frequency, amplitude, phase in harmonics)
        texture = sum(amplitude * math.sin(frequency * angle + phase)
                   for frequency, amplitude, phase in wash)
        samples.append(.26 * shaft + firing * (1 + .16 * shaft) + texture)
    rms = math.sqrt(sum(sample ** 2 for sample in samples) / len(samples))
    gain = 10 ** (level_db / 20) / rms
    pcm = [round(sample * gain * 32767) for sample in samples]
    with wave.open(str(AUDIO_DIRECTORY / name), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{len(pcm)}h", *pcm))


if __name__ == "__main__":
    write_loop("police_boat_diesel.wav", 73, 36.5, .012, -17.5, 11)
    write_loop("warehouse_truck_diesel.wav", 57.5, 28.5, .012, -17.0, 42)
    write_loop("combine_diesel.wav", 54, 27, .020, -17.0, 62)
