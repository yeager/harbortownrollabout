"""Generate the three-count and green light tones for the monster truck track."""
import math
from pathlib import Path
import struct
import wave

rate = 24000
for name, frequency, duration in (("ready", 523.25, .15), ("go", 1046.5, .42)):
    frames = round(rate * duration)
    samples = []
    for i in range(frames):
        t = i / rate
        phase = math.tau * frequency * t
        gain = min(1, t / .008, (frames - 1 - i) / (.045 * rate))
        tone = math.sin(phase) + .17 * math.sin(phase * 2) + .08 * math.sin(phase * 3)
        samples.append(round(15500 * gain * tone))
    path = Path(__file__).resolve().parents[1] / "audio" / f"race_{name}.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{frames}h", *samples))
