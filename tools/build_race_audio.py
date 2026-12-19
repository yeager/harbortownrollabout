"""Generate start tones and finish applause for the monster truck track."""
import math
import random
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

# Each spectator has a different rhythm, hand resonance and stereo position.
for name, duration in (("finish", 1.45), ("victory", 2.45)):
    rng = random.Random(457)
    mix = [0.0] * (round(duration * rate) * 2)
    for spectator in range(28):
        pan = rng.uniform(.12, 1.45)
        gain = rng.uniform(.3, 1)
        resonance = rng.uniform(760, 1550)
        period = rng.uniform(.19, .36)
        start = rng.uniform(0, .35)
        while start < duration - .16:
            loudness = gain * rng.uniform(.55, 1) * min(1, (duration - start - .16) / .55)
            offset = round(start * rate)
            low = 0.0
            freq = resonance * rng.uniform(.94, 1.06)
            for i in range(round(.15 * rate)):
                t = i / rate
                noise = rng.uniform(-1, 1)
                low += .53 * (noise - low)
                ring = math.sin(math.tau * freq * t) * math.exp(-140 * t)
                clap = (low + .36 * ring) * math.exp(-44 * t) * min(1, i / 12)
                for delay, weight in ((0, 1), (73, .42), (191, .18)):
                    j = (offset + i + delay) * 2
                    mix[j] += clap * weight * loudness * math.cos(pan)
                    mix[j + 1] += clap * weight * loudness * math.sin(pan)
            start += period * rng.uniform(.87, 1.13)
    scale = 25800 / max(map(abs, mix))
    path = Path(__file__).resolve().parents[1] / "audio" / f"race_{name}.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((2, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(struct.pack(f"<{len(mix)}h", *(round(x * scale) for x in mix)))

# A descending pair marks the transition from acceleration to braking.
samples = []
for frequency in (988, 659.25):
    for i in range(round(.17 * rate)):
        t = i / rate
        phase = math.tau * frequency * t
        gain = min(1, t / .006) * math.exp(-22 * t) * min(1, (.17 - t) / .025)
        samples.append(round(19500 * gain * (math.sin(phase) + .21 * math.sin(phase * 2))))
path = Path(__file__).resolve().parents[1] / "audio" / "trial_gate.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(struct.pack(f"<{len(samples)}h", *samples))
