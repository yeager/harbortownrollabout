"""Powered plug door travel and rubber seal, timed to the 850 ms animation."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(7053)
t = np.arange(round(.85*rate))/rate
noise = rng.normal(size=t.size)
roller = np.convolve(noise, np.ones(17)/17, mode="same")
speed = np.sin(np.pi*t/.85)
phase = np.cumsum(2*np.pi*(170+240*speed)/rate)
motor = speed*(roller*.55+.08*np.sin(phase)+.025*np.sin(phase*3))


def click(start, hz):
    age = np.maximum(0, t-start)
    return (np.sin(2*np.pi*hz*age)+.38*noise)*np.exp(-age*66)*(1-np.exp(-age*1100))


for action, sound in [
    ("open", motor+.52*click(.012, 265)+.32*click(.095, 140)+.18*click(.79, 181)),
    ("close", motor+.19*click(.04, 182)+.52*click(.73, 113)+.37*click(.79, 287)),
]:
    sound *= np.clip((.85-t)*65, 0, 1)
    pcm = np.round(sound*(19900/np.max(np.abs(sound)))).astype("<i2")
    path = Path(__file__).resolve().parents[1]/"audio"/f"tram_slide_{action}.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(pcm.tobytes())
