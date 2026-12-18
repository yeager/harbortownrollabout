"""Synthesize a short bark crunch and a resonant log settling on the bed."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(9541)
rate = 24000
for grip in (True, False):
    samples = np.zeros(rate // 2)
    for start, amplitude in ([(0, .6), (.046, .42)] if grip else [(0, 1), (.085, .52), (.213, .19)]):
        offset = round(rate * start)
        t = np.arange(len(samples) - offset) / rate
        noise = rng.normal(size=t.size)
        sound = (.48 if grip else .28) * noise * np.exp(-t * (46 if grip else 95))
        for i, freq in enumerate([98, 176, 426, 682, 1104]):
            pitch = freq * (1.75 if grip else 1) * rng.uniform(.98, 1.02)
            sound += np.sin(2*np.pi*pitch*t) * np.exp(-t*(16 + 9*i)*(2 if grip else 1))/(i+1)
        samples[offset:] += sound * amplitude * np.minimum(1, t * 930)
    samples[-500:] *= np.linspace(1, 0, 500)
    pcm = np.round(samples * (21000 / np.max(np.abs(samples)))).astype("<i2")
    name = "log_grip" if grip else "log_settle"
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / f"{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())
