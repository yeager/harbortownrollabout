"""Generate two closely spaced impacts of a hook against a steel lifting bar."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
t = np.arange(int(rate * .64)) / rate
rng = np.random.default_rng(8143)
x = np.zeros_like(t)
for delay, gain in [(0, 1), (.053, .43)]:
    age = np.maximum(0, t - delay)
    hit = rng.normal(size=len(t)) * .38 * np.exp(-210*age)
    for hz, level, decay in [(88, 1, 21), (211, .68, 13), (462, .56, 9),
                             (757, .34, 15), (1313, .26, 12), (2478, .15, 23)]:
        hit += level*np.sin(2*np.pi*hz*age)*np.exp(-decay*age)
    x += gain * hit * (1 - np.exp(-2800*age))
x *= np.clip((t[-1]-t)*30, 0, 1)
pcm = np.rint(x * 28100 / np.max(np.abs(x))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/hook_contact.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
