"""Short pneumatic tool cues for completed workshop actions."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(411)
t = np.arange(rate)/rate
noise = rng.normal(size=len(t))


def save(name, signal):
    signal *= np.clip((1-t)*25, 0, 1)
    pcm = np.round(signal*(21500/np.max(np.abs(signal)))).astype("<i2")
    path = Path(__file__).resolve().parents[1]/"audio"/(name+".wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


def burst(start, duration):
    return np.clip((t-start)*85, 0, 1)*np.clip((start+duration-t)*25, 0, 1)


air = np.convolve(noise, np.ones(4)/4, mode="same")
body = np.convolve(noise, np.ones(26)/26, mode="same")
spray = (air-body+.16*noise)*(.71-.23*np.cos(4*np.pi*t))
save("paint_gun", spray*(burst(.02,.4)+burst(.49,.45)))
wrench = np.zeros_like(t)
for start in [.02, .48]:
    phase = 2*np.pi*(t-start)*(690-560*(t-start))
    wrench += (.15*np.sin(phase)+.21*air)*burst(start,.37)
    for i in range(7):
        age = np.maximum(0, t-start-.085-i*.039)
        ring = sum(np.sin(2*np.pi*hz*age) for hz in [332, 764, 1710])
        wrench += (.56*ring+noise)*np.exp(-age*133)*(1-np.exp(-age*4700))
save("impact_wrench", wrench)
