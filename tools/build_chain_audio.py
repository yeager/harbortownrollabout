"""One crank turn with chain rollers under alternating pedal load."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(763)
t = np.arange(rate)/rate
noise = rng.normal(size=len(t))
load = .73 + .24*np.sin(4*np.pi*t) + .08*np.sin(2*np.pi*t)
signal = .045*np.convolve(noise, np.ones(8)/8, mode="same")
for link in range(38):
    age = (t-link/38-rng.uniform(-.0006,.0006)) % 1
    ring = sum(np.sin(2*np.pi*f*age) for f in (681, 1790, 3180))
    impulse = (1-np.exp(-age*6000))*np.exp(-age*270)
    signal += rng.uniform(.06,.12)*impulse*(ring+.75*noise)
signal *= load
pcm = np.round(signal*(20500/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/bicycle_chain.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
