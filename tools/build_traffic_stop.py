"""Resample the game's sustained disc brake into a short low-speed stop."""

import math
from pathlib import Path
import struct
import wave

audio = Path(__file__).resolve().parents[1] / "audio"
with wave.open(str(audio / "disc_brake.wav"), "rb") as source:
    rate = source.getframerate()
    assert source.getnchannels() == 1 and source.getsampwidth() == 2
    pcm = struct.unpack(
        f"<{source.getnframes()}h", source.readframes(source.getnframes())
    )

count = round(0.46 * rate)
cursor = 0.0
output = []
for i in range(count):
    phase = i / (count - 1)
    j = int(cursor)
    value = pcm[j] + (cursor - j) * (pcm[j + 1] - pcm[j])
    envelope = math.sin(math.pi * phase) ** 0.8 * (1.3 - phase)
    output.append(round(value * envelope))
    cursor += 1.06 - 0.52 * phase

with wave.open(str(audio / "traffic_stop.wav"), "wb") as target:
    target.setparams((1, 2, rate, 0, "NONE", ""))
    target.writeframes(struct.pack(f"<{count}h", *output))
