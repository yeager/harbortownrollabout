"""Generate the brief rising confirmation from the drive-through intercom."""
from pathlib import Path
import math
import wave
import struct

rate = 24000
path = Path(__file__).resolve().parents[1] / "audio/dax_order.wav"


def tone(t, frequency):
    if not 0 < t < .17:
        return 0
    phase = math.tau * frequency * t
    envelope = min(1, t / .009, (.17 - t) / .04) * math.exp(-10 * t)
    return envelope * (math.sin(phase) + .11 * math.sin(phase * 2))


with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    samples = (tone(i / rate, 660) + tone(i / rate - .125, 880) for i in range(rate // 3))
    stream.writeframes(b"".join(struct.pack("<h", round(14500 * s)) for s in samples))
