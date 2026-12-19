"""Combine the car door with a spring buckle locking or releasing."""
import math
import random
import struct
import wave
from pathlib import Path

audio = Path(__file__).resolve().parents[1] / "audio"
with wave.open(str(audio / "door_car.wav"), "rb") as source:
    assert source.getparams()[:3] == (1, 2, 24000)
    rate = source.getframerate()
    n = source.getnframes()
    door = struct.unpack(f"<{n}h", source.readframes(n))

rng = random.Random(474)
for boarding in (True, False):
    samples = [0.0] * (n + round(.32 * rate))
    start = 0 if boarding else round(.30 * rate)
    for i, value in enumerate(door):
        samples[start + i] = value / 32768
    clicks = [(1.04, .36, 1.2), (1.10, .42, .87)] if boarding else [(0, .5, 1), (.029, .4, 1.32)]
    for delay, gain, pitch in clicks:
        offset = round(delay * rate)
        for i in range(round(.09 * rate)):
            t = i / rate
            snap = rng.uniform(-1, 1) * math.exp(-450 * t)
            ring = sum(math.sin(math.tau * hz * t * pitch) * math.exp(-decay * t)
                       for hz, decay in [(895, 110), (2180, 174), (3130, 205)])
            samples[offset + i] += gain * (snap + .32 * ring) * min(1, t * 4500)
    scale = 25800 / max(map(abs, samples))
    name = "taxi_board.wav" if boarding else "taxi_leave.wav"
    with wave.open(str(audio / name), "wb") as out:
        out.setparams((1, 2, rate, 0, "NONE", "NONE"))
        out.writeframes(b"".join(struct.pack("<h", round(value * scale)) for value in samples))
