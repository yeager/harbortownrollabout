"""Generate the three stages of the drain truck's 5.65 second work cycle."""
from pathlib import Path
import wave
import numpy as np

rate = 24000
t = np.arange(round(rate * 5.65)) / rate
rng = np.random.default_rng(550)


def ramp(a, b):
    x = np.clip((t-a)/(b-a), 0, 1)
    return x*x*(3-2*x)


def band(center, width):
    hz = np.fft.rfftfreq(len(t), 1/rate)
    y = np.fft.irfft(np.fft.rfft(rng.normal(size=len(t))) * np.exp(-.5*((hz-center)/width)**2))
    return y / y.std()


# Hydraulic hose down and up, with a soft end stop.
down = ramp(0, .09) - ramp(.93, 1.15)
up = ramp(4.5, 4.65) - ramp(5.43, 5.65)
phase = 2*np.pi*np.cumsum(162 + 19*down + 46*up)/rate
signal = (down + up)*(.38*np.sin(phase) + .21*np.sin(2*phase) + .14*band(460, 300))
for hit in (1.09, 5.48):
    age = np.maximum(0, t-hit)
    signal += np.sin(2*np.pi*78*age)*np.exp(-34*age)

# Pump spins up as the hose reaches water, then gulps air near the end.
rpm = ramp(.76, 1.37) - ramp(4.38, 4.96)
phase = 2*np.pi*np.cumsum(48 + 41*rpm + 6*ramp(3.8, 4.4))/rate
signal += rpm*(.48*np.sin(phase) + .25*np.sin(3*phase) + .15*band(690, 300))
water = ramp(1.15, 1.36) - ramp(4.19, 4.5)
signal += water*(.4*band(340, 210) + .17*band(1550, 930))
air = ramp(3.5, 4.3)
for onset in rng.uniform(1.2, 4.43, 115):
    i = round(onset*rate)
    age = t[:2400]
    freq = rng.uniform(135, 560)
    bubble = np.sin(2*np.pi*freq*age*(1 + age*6))*np.exp(-55*age)
    signal[i:i+len(age)] += bubble*(.13 + .48*air[i])
pcm = np.rint(signal * 3900 / signal.std())
assert np.max(np.abs(pcm)) < 32767
with wave.open(str(Path(__file__).resolve().parents[1] / "audio/vacuum_cycle.wav"), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(pcm.astype("<i2").tobytes())
