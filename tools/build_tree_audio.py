"""Generate three short, non-looping songbird phrases."""
import math
from pathlib import Path
import struct
import wave

RATE = 24000
phrases = [
    [(0, .14, 2200, 3400), (.19, .23, 3100, 1900), (.51, .12, 2100, 3000)],
    [(i * .104, .082, 3800 - i * 120, 2800 - i * 140) for i in range(6)],
    [(0, .23, 1650, 2500), (.33, .11, 2800, 2100), (.48, .18, 2450, 1700)],
]
for index, phrase in enumerate(phrases):
    samples = []
    for start, duration, low, high in phrase:
        samples.extend([0] * (round(start * RATE) - len(samples)))
        phase = 0.0
        count = round(duration * RATE)
        for i in range(count):
            u = i / (count - 1)
            freq = low + (high - low) * u + 240 * math.sin(math.pi * u) + 52 * math.sin(150 * i / RATE)
            phase += math.tau * freq / RATE
            gain = math.sin(math.pi * u) ** .8 * (1 - .45 * u)
            samples.append(round(15000 * gain * (math.sin(phase) + .09 * math.sin(2 * phase))))
    path = Path(__file__).resolve().parents[1] / "audio" / f"songbird_{index}.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{len(samples)}h", *samples))
