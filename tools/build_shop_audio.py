"""Brief original shop feedback and stylised snack effects."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
rng = np.random.default_rng(216)
t = np.arange(round(.38*rate))/rate


def pulse(start, decay, attack=.002):
    age = np.maximum(0, t-start)
    return (1-np.exp(-age/attack))*np.exp(-age/decay)


def save(name, signal):
    signal *= np.clip((.38-t)/.04, 0, 1)
    pcm = np.round(signal*(19500/np.max(np.abs(signal)))).astype("<i2")
    path = Path(__file__).resolve().parents[1]/"audio"/("shop_"+name+".wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


# Two descending wooden notes, distinct from the cash register.
notes = np.zeros_like(t)
for start, hz in [(0, 523.25), (.127, 392)]:
    phase = 2*np.pi*hz*(t-start)
    notes += pulse(start, .066)*(np.sin(phase)+.17*np.sin(phase*2.7))
save("shortfall", notes)
noise = rng.normal(size=len(t))
soft = np.convolve(noise, np.ones(24)/24, mode="same")
bite = soft*(pulse(0, .057)+.65*pulse(.108, .05))
bite += .09*np.sin(2*np.pi*(234*t-275*t*t))*pulse(.018, .06)
save("bite", bite)
crisp = bite.copy()
for start in [0, .11]:
    for _ in range(32):
        onset = start+rng.exponential(.022)
        phase = 2*np.pi*rng.uniform(720, 3900)*(t-onset)
        crisp += rng.uniform(.04,.21)*pulse(onset,.005,.0002)*(np.sin(phase)+.45*noise)
save("crunch", crisp)
scoop = soft*pulse(0,.048)
for start, hz in [(0, 306), (.082, 421)]:
    age = t-start
    scoop += .22*np.sin(2*np.pi*hz*age*(1+3.1*age))*pulse(start,.034)
save("scoop", scoop)

# Strawberry splat on the snowman's moustache.
splat = soft*pulse(0, .032)
for start, hz in [(0, 188), (.025, 285), (.069, 438), (.117, 570)]:
    age = np.maximum(0, t-start)
    splat += .36*np.sin(2*np.pi*hz*(age+.012*(1-np.exp(-age*125))))*pulse(start,.022)
save("splat", splat)
