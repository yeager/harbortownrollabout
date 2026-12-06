"""Generate a seamless cross-plane V8 exhaust loop at 1,440 rpm."""
import math
import os
from pathlib import Path
import tempfile
import wave
from array import array

RATE = 48000
CYCLE = 2 / 24  # Two crank revolutions at 1,440 rpm.
# Firing order 1-8-4-3-6-5-7-2, with odd and even cylinders on opposing banks.
FIRING_ORDER = (1, 8, 4, 3, 6, 5, 7, 2)
STRENGTH = (1.0, .94, 1.07, .89, 1.02, .92, 1.03, .96)

def exhaust(t):
    pressure = 0.0
    for slot, cylinder in enumerate(FIRING_ORDER):
        odd_bank = cylinder % 2
        delay = .0011 if odd_bank else .0027
        age = (t - CYCLE * slot / 8 - delay) % CYCLE
        chamber = 64 if odd_bank else 78
        pulse = math.exp(-age * 115) * math.sin(math.tau * chamber * age)
        edge = math.exp(-age * 550) * math.sin(math.tau * 328 * age)
        pressure += STRENGTH[slot] * (pulse + .39 * edge)
    crank = math.tau * 24 * t
    intake = .075 * math.sin(crank * 10) + .043 * math.sin(crank * 16)
    return math.tanh(.92 * pressure + intake)

def main():
    samples = array("h")
    for frame in range(RATE * 2):
        t = frame / RATE
        drift = .00032 * math.sin(math.tau * 1.5 * t)
        samples.append(round(26000 * exhaust(t + drift)))
    if os.sys.byteorder != "little":
        samples.byteswap()
    target = Path(__file__).resolve().parents[1] / "audio" / "monster_engine.wav"
    with tempfile.NamedTemporaryFile(dir=target.parent, delete=False) as staging:
        with wave.open(staging, "wb") as stream:
            stream.setparams((1, 2, RATE, 0, "NONE", ""))
            stream.writeframes(samples.tobytes())
    os.chmod(staging.name, 0o644)
    os.replace(staging.name, target)

if __name__ == "__main__":
    main()
