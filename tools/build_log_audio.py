"""Synthesize a short bark crunch and a resonant log settling on the bed."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(9541)
rate = 24000
patterns = {
    "log_grip": [(0, .6), (.046, .42)],
    "log_settle": [(0, 1), (.085, .52), (.213, .19)],
    "log_unload": [(0, .45), (.13, .8), (.21, .5), (.39, 1), (.445, .63), (.56, .28), (.76, .52), (.83, .21)],
}
for name, impacts in patterns.items():
    grip = name == "log_grip"
    unloading = name == "log_unload"
    samples = np.zeros(round(rate * 1.2) if unloading else rate // 2)
    for start, amplitude in impacts:
        scale = rng.uniform(.72, 1.32) if unloading else 1
        offset = round(rate * start)
        t = np.arange(len(samples) - offset) / rate
        noise = rng.normal(size=t.size)
        sound = (.48 if grip else .28) * noise * np.exp(-t * (46 if grip else 95))
        for i, freq in enumerate([98, 176, 426, 682, 1104]):
            pitch = scale * freq * (1.75 if grip else 1) * rng.uniform(.98, 1.02)
            sound += np.sin(2*np.pi*pitch*t) * np.exp(-t*(16 + 9*i)*(2 if grip else 1))/(i+1)
        samples[offset:] += sound * amplitude * np.minimum(1, t * 930)
    samples[-500:] *= np.linspace(1, 0, 500)
    pcm = np.round(samples * (21000 / np.max(np.abs(samples)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / f"{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())
