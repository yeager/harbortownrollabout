"""Looping lift motor, return valve and wooden pallet contact."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(358)
rate = 24000
t = np.arange(3*rate)/rate
phase = 2*np.pi*t
freq = np.fft.rfftfreq(len(t), 1/rate)


def band(center, width):
    spectrum = np.fft.rfft(rng.standard_normal(len(t)))
    layer = np.fft.irfft(spectrum*np.exp(-.5*((freq-center)/width)**2))
    return layer/layer.std()


def write(name, signal):
    pcm = np.round(signal*(22000/np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1]/"audio"/name), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


rotor = phase*94+.13*np.sin(phase*3)
chain = (.5+.5*np.cos(phase*21))**5*band(840, 240)
pump = .52*np.sin(2*rotor)+.31*np.sin(7*rotor)+.14*np.sin(14*rotor)
write("fork_raise.wav", pump+.45*band(310, 97)+.22*chain+.16*band(1090, 340))
write("fork_lower.wav", .75*band(1750, 670)+.55*band(468, 150)+.55*chain)

impact = np.zeros_like(t)
for delay, gain in [(0, 1), (.047, .63), (.133, .18)]:
    dt = np.maximum(0, t-delay)
    body = sum(np.sin(2*np.pi*dt*f) for f in (92, 176, 281, 410))
    impact += gain*np.minimum(dt*1400, 1)*(body*np.exp(-dt*26)
              + band(1160, 650)*np.exp(-dt*62)+.21*np.sin(2*np.pi*dt*1412)*np.exp(-dt*13))
write("pallet_contact.wav", impact[:rate//2])
