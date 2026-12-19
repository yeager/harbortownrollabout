"""Four seconds of charge-port latch, contactor and cooling fan."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(864)
t = np.arange(4*rate)/rate
noise = rng.normal(size=len(t))
fan = np.convolve(noise, np.ones(16)/16, mode="same")
phase = 2*np.pi*100*t + .08*np.sin(2*np.pi*2*t)
hum = .11*np.sin(phase)+.042*np.sin(2*phase)+.024*np.sin(6*phase)
signal = (hum+.26*fan)*np.clip((t-.18)*3,0,1)*np.clip((3.93-t)*3,0,1)
for start, hz, gain in [(0, 620, .38), (.055, 820, .24), (.19, 305, .48), (3.93, 330, .32)]:
    age = np.maximum(0, t-start)
    snap = np.sin(2*np.pi*hz*age)+.33*np.sin(2*np.pi*hz*2.7*age)+.36*noise
    signal += gain*snap*(1-np.exp(-age*3800))*np.exp(-age*92)
signal *= np.clip((4-t)*100,0,1)
pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/ev_charge.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())

# Early disconnect cuts power first, then releases the spring latch.
t = np.arange(round(.31 * rate)) / rate
release = np.zeros_like(t)
for start, hz, gain in [(0, 330, .4), (.083, 840, .54), (.126, 570, .35)]:
    age = np.maximum(0, t - start)
    click = np.sin(2*np.pi*hz*age) + .28*np.sin(2*np.pi*hz*2.7*age)
    click += .52 * rng.normal(size=len(t))
    release += gain * click * (1 - np.exp(-age*3600)) * np.exp(-age*66)
pcm = np.round(release * (21500 / np.max(np.abs(release)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/ev_disconnect.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
