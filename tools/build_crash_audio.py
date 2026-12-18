"""Soft bumper compression, panel resonance and a brief settling rattle."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(108)
t = np.arange(round(.60*rate))/rate
noise = rng.normal(size=t.size)
body = np.convolve(noise, np.ones(29)/29, mode="same")
panel = np.convolve(noise, np.ones(6)/6, mode="same")


def pulse(start, decay):
    age = np.maximum(0, t-start)
    return (1-np.exp(-age*680))*np.exp(-age/decay)


sound = (body*2 + .45*np.sin(2*np.pi*(116*t-116*t*t))) * pulse(0, .068)
for onset, hz, gain in [(.016, 213, .37), (.063, 377, .23), (.14, 242, .15), (.24, 450, .07)]:
    sound += gain*(panel + .4*np.sin(2*np.pi*hz*t))*pulse(onset, .049)
sound *= np.clip((.6-t)*12, 0, 1)
pcm = np.round(sound*(20800/np.max(np.abs(sound)))).astype("<i2")
path = Path(__file__).resolve().parents[1]/"audio/bumper_impact.wav"
with wave.open(str(path), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", ""))
    stream.writeframes(pcm.tobytes())
