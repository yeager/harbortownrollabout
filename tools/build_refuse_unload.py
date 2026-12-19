"""Render a rear latch, cascading recycling and the tailgate settling."""
import math
import struct
import wave
from pathlib import Path

audio = Path(__file__).resolve().parents[1] / "audio"
rate = 24000
mix = [0.0] * round(1.72 * rate)


def strike(at, gain, pitch):
    start = round(rate * at)
    for i in range(len(mix) - start):
        t = i / rate
        mix[start + i] += gain * sum(
            amp * math.sin(math.tau * hz * pitch * t) * math.exp(-decay * t)
            for hz, amp, decay in [(82, .7, 22), (217, .42, 34), (765, .31, 57), (1821, .2, 78)]
        )


strike(.01, .56, 1.8)
strike(.085, .64, .93)
for material, at, speed, gain in [
    ("paper", .14, .74, .83), ("glass", .26, .79, .54),
    ("paper", .47, .91, .69), ("glass", .59, .66, .40),
    ("paper", .79, 1.08, .42),
]:
    with wave.open(str(audio / f"bin_{material}.wav"), "rb") as source:
        assert source.getparams()[:3] == (1, 2, rate)
        frames = source.getnframes()
        data = struct.unpack(f"<{frames}h", source.readframes(frames))
    for i in range(int((frames - 1) / speed)):
        index = int(i * speed)
        sample = data[index] + (data[index + 1] - data[index]) * (i * speed - index)
        mix[round(at * rate) + i] += sample * gain / 32768
strike(1.32, .91, .81)
strike(1.39, .33, 1.57)
scale = 25700 / max(map(abs, mix))
with wave.open(str(audio / "refuse_unload.wav"), "wb") as out:
    out.setparams((1, 2, rate, 0, "NONE", "NONE"))
    out.writeframes(b"".join(struct.pack("<h", round(value * scale)) for value in mix))
