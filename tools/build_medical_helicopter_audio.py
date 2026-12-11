"""Synthesize a two-second, phase-aligned rotor loop for each helicopter."""

import math
from pathlib import Path
import struct
import wave


RATE = 24000
DURATION = 2
AUDIO_DIR = Path(__file__).resolve().parents[1] / "audio"


def medical_sample(angle):
    blade = math.cos(22 * angle)
    pulse = ((1 + blade) / 2) ** 9
    flutter = .83 + .17 * math.cos(2.5 * angle)
    rotor = flutter * (.24 * blade + pulse * (.22 + .16 * math.sin(66 * angle)))
    turbine = (.08 + .08 * pulse) * math.sin(264 * angle) + .042 * math.sin(499.5 * angle)
    return rotor + turbine


def police_sample(angle):
    phase = 18 * angle
    pulse = ((1 + math.cos(phase)) / 2) ** 6
    sweep = .9 + .1 * math.cos(4.5 * angle)
    rotor = sweep * (.25 * math.cos(phase) + pulse * (.24 * math.sin(2 * phase) + .11 * math.sin(5 * phase)))
    tail = (.046 + .025 * pulse) * math.sin(112 * angle)
    turbine = .048 * math.sin(348 * angle + .32 * math.sin(18 * angle))
    return rotor + tail + turbine


def write_loop(filename, sample):
    frames = bytearray()
    for frame in range(RATE * DURATION):
        angle = math.tau * frame / RATE
        frames.extend(struct.pack("<h", round(29000 * sample(angle))))
    with wave.open(str(AUDIO_DIR / filename), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", ""))
        output.writeframes(frames)


if __name__ == "__main__":
    write_loop("medical_helicopter_rotor.wav", medical_sample)
    write_loop("police_helicopter_rotor.wav", police_sample)
