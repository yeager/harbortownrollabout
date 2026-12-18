"""Looping winch gear mesh with drum modulation and wire-rope chatter."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
t = np.arange(2*rate)/rate
rng = np.random.default_rng(311)
turn = 2*np.pi*t
gear = 68*turn + .12*np.sin(turn)
motor = .64*np.sin(gear) + .43*np.sin(3*gear) + .25*np.sin(9*gear)
motor *= .85 + .15*np.cos(turn)
chatter = np.zeros_like(t)
age = t[:1200]
for onset in np.arange(0, 2, 1/17):
    i = round((onset + rng.uniform(-.003, .003))*rate)
    knock = np.sin(2*np.pi*age*rng.uniform(870, 950)) + .7*rng.normal(size=len(age))
    chatter[(i + np.arange(len(age))) % t.size] += knock*np.exp(-124*age)*rng.uniform(.27, .61)
x = motor + chatter
pcm = np.rint(x * 4500 / x.std())
assert np.max(np.abs(pcm)) < 32767
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/recovery_winch.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.astype("<i2").tobytes())
