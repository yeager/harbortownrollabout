"""Generate the city bus passenger bell and pneumatic door movements."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(740)


def save(name, x):
    x *= np.clip(np.arange(len(x))[::-1] / 480, 0, 1)
    pcm = np.rint(x * 24500 / np.max(np.abs(x))).astype("<i2")
    with wave.open(str(Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


t = np.arange(int(rate*.82))/rate
bell = sum(a*np.sin(2*np.pi*f*t)*np.exp(-d*t) for f,a,d in
           [(784, 1, 5), (1569, .34, 9), (2117, .14, 17)])
save("bus_stop_bell", bell*(1-np.exp(-420*t)))

t = np.arange(round(rate*.7))/rate
for closing in [False, True]:
    noise = rng.normal(size=t.size)
    hiss = noise - np.convolve(noise, np.ones(12)/12, "same")
    x = .27*hiss*(1-np.exp(-100*t))*np.exp(-t*(6 if closing else 9))
    x += .11*np.sin(2*np.pi*(165*t + 29*t*t))*np.sin(np.pi*t/.7)
    for delay, gain in [(.02,.4), (.57,.62), (.625,1 if closing else .5)]:
        age = np.maximum(0,t-delay)
        x += gain*(np.sin(2*np.pi*87*age) + .4*np.sin(2*np.pi*238*age))*np.exp(-46*age)
    save("bus_door_close" if closing else "bus_door_open", x)

# The outer lip lands on rubber, the stowing catch clicks against steel.
t = np.arange(round(rate * .32)) / rate
for stowing in (False, True):
    x = np.zeros_like(t)
    hits = [(.0, .45), (.052, 1)] if stowing else [(.0, 1), (.081, .28)]
    for delay, gain in hits:
        age = np.maximum(0, t - delay)
        f = 126 if stowing else 74
        body = np.sin(2*np.pi*f*age) * np.exp(-33*age)
        ring = sum(np.sin(2*np.pi*hz*age) * np.exp(-decay*age)
                   for hz, decay in [(366, 25), (873, 38), (1524, 57)])
        tap = rng.normal(size=t.size) * np.exp(-155*age)
        x += gain * (1 - np.exp(-1100*age)) * (body + (.32 if stowing else .12)*ring + .24*tap)
    save("bus_ramp_lock" if stowing else "bus_ramp_land", x)
