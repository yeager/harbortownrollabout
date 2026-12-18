"""Sliding door belt drive, guide wheels and air movement."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(814)
t = np.arange(rate)/rate
noise = rng.normal(size=len(t))
def smooth(n):
    return sum(np.roll(noise, i) for i in range(n))/n

wheels = (smooth(12)-smooth(85))*(1+.18*np.sin(2*np.pi*32*t))
air = (smooth(3)-smooth(10))*.31
phase = 2*np.pi*242*t+.32*np.sin(2*np.pi*9*t)
motor = .14*np.sin(phase)+.055*np.sin(phase*3)
signal = wheels+air+motor
pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
with wave.open(str(Path(__file__).resolve().parents[1]/"audio/door_slide.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.tobytes())
