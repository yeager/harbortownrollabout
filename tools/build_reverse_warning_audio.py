"""Synthesize the repeating two-tone reverse warning used by work vehicles."""
import math
from pathlib import Path
import struct
import wave

rate = 24000
pulse_frames = round(.17 * rate)
ramp_frames = round(.012 * rate)
samples = bytearray(round(1.18 * rate) * 2)
for start, frequency in ((0, 620), (round(.28 * rate), 580)):
    for index in range(pulse_frames):
        envelope = min(1.0, index / ramp_frames, (pulse_frames - 1 - index) / ramp_frames)
        phase = math.tau * frequency * index / rate
        tone = math.sin(phase) + .23 * math.sin(phase * 2)
        struct.pack_into("<h", samples, (start + index) * 2, round(17200 * envelope * tone))

path = Path(__file__).resolve().parents[1] / "audio" / "work_reverse_warning.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(samples)
