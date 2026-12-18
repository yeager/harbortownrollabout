"""Street furniture impacts. Ground contact follows the 320 ms fall animation."""
from pathlib import Path
import wave
import numpy as np

rng = np.random.default_rng(8155)
rate = 24000
t = np.arange(rate)/rate
noise = rng.normal(size=rate)
low = np.convolve(noise, np.ones(15)/15, mode="same")


def hit(at, frequencies, decay):
    age = np.maximum(0, t-at)
    strike = (.52*noise + 1.8*low)*np.exp(-age*101)
    ring = sum(np.sin(2*np.pi*hz*age)*np.exp(-age*(1+i*.35)/decay)/(i+1)
               for i, hz in enumerate(frequencies))
    return (strike+.62*ring)*(1-np.exp(-age*2800))


for kind, modes, decay in [("sign", [381, 619, 962, 1714], .105),
                           ("mast", [112, 256, 477, 812], .155)]:
    sample = hit(.003, [149, 308, 651], .05) + .86*hit(.32, modes, decay)
    if kind == "sign":
        sample += .35*hit(.386, modes, .065) + .18*hit(.447, modes, .048)
    else:
        sample += .25*hit(.42, modes, .08)
    sample *= np.clip((1-t)*12, 0, 1)
    pcm = np.round(sample*(19700/np.max(np.abs(sample)))).astype("<i2")
    path = Path(__file__).resolve().parents[1]/"audio"/(kind+"_fall.wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, rate, 0, "NONE", ""))
        stream.writeframes(pcm.tobytes())
