"""Air blown through a toy reed, followed at home by three smaller reeds."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(730)
audio = Path(__file__).resolve().parents[1] / "audio"


def squeak(duration, pitch):
    t = np.arange(round(rate * duration)) / rate
    u = t / duration
    air = np.clip(u * 10, 0, 1) * np.clip((1-u) * 3, 0, 1)
    freq = pitch * (.79 + .36 * air - .19*u + .02*np.sin(35*u))
    phase = np.cumsum(freq) * (2*np.pi / rate)
    reed = np.tanh(1.7*np.sin(phase)) + .35*np.sin(2*phase+.3)
    return air * (reed + .075*rng.normal(size=len(u)))


def save(name, signal):
    with wave.open(str(audio / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(np.round(signal * 13700).astype("<i2").tobytes())


call = squeak(.29, 576)
save("duck_found", call)
family = np.zeros(rate)
family[:len(call)] = call
for start, pitch in [(.33, 947), (.54, 1112), (.73, 1018)]:
    i = round(start * rate)
    reply = squeak(.16, pitch)
    family[i:i+len(reply)] = .65 * reply
save("duck_home", family)
