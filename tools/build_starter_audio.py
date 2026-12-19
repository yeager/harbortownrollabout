"""Generate short starter-motor, compression and first ignition and shutdown transients."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000
OUT = Path(__file__).resolve().parents[1] / "audio"


def render(name, rpm, cylinders, gear, catch, idle, seed):
    t = np.arange(round((catch + .41) * RATE)) / RATE
    rng = np.random.default_rng(seed)
    noise = rng.normal(size=t.size)
    age = np.maximum(0, t - catch)
    # The starter slows against compression until the engine catches.
    spin = (1 - np.exp(-t * 44)) * rpm / 60
    compression = np.cumsum(spin) * np.pi * cylinders / RATE
    spin *= 1 - .13 * np.sin(compression) + .015 * np.sin(52*t)
    shaft = np.cumsum(spin) * 2*np.pi / RATE
    gear_phase = shaft * gear
    starter = np.sin(gear_phase) + .34*np.sin(gear_phase*2) + .17*noise
    starter *= (.25 + .09*np.cos(compression)) * np.exp(-age * 29)
    starter *= 1 - np.exp(-t*40)
    knock = np.sin(2*np.pi*245*t) + .44*noise
    signal = starter + .5*knock*(1-np.exp(-1700*t))*np.exp(-78*t)
    # First firing pulses rise above idle before yielding to the live engine.
    revs = (idle / 60) * (1 + .55*np.exp(-age*8)) * (1-np.exp(-age*24))
    phase = np.cumsum(revs) * np.pi * cylinders / RATE
    exhaust = sum(np.sin(n*phase + n*.34) / n**.9 for n in range(1, 8))
    signal += (.5*exhaust + .12*noise) * (1-np.exp(-age*65))*np.exp(-age*7)
    signal *= np.clip((t[-1]-t)*20, 0, 1)
    pcm = np.rint(signal * (23500 / np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(OUT / f"starter_{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


def coast(name, idle, cylinders, duration, seed):
    """Last compression strokes, engine mount shudder and relay release."""
    rng = np.random.default_rng(seed)
    t = np.arange(round((duration + .18) * RATE)) / RATE
    speed = np.maximum(0, 1 - t / duration)
    angle = np.cumsum(speed * (idle / 60)) * (2*np.pi / RATE)
    phase = angle * cylinders / 2
    signal = sum(np.sin(n*phase) / n**.85 for n in range(1, 10))
    signal *= speed**.7 * (1 - np.exp(-t*250))
    for delay, hz, gain in [(0, 460, .35), (duration*.77, 78, .65), (duration, 183, .28)]:
        age = np.maximum(0, t - delay)
        knock = np.sin(2*np.pi*hz*age) + .21*rng.normal(size=t.size)
        signal += gain * knock * (1-np.exp(-1500*age)) * np.exp(-age*45)
    signal *= np.clip((t[-1]-t)*40, 0, 1)
    pcm = np.rint(signal * (22000 / np.max(np.abs(signal)))).astype("<i2")
    with wave.open(str(OUT / f"shutdown_{name}.wav"), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        stream.writeframes(pcm.tobytes())


if __name__ == "__main__":
    render("car", 245, 4, 91, .48, 920, 101)
    render("diesel", 165, 6, 105, .72, 680, 102)
    render("small", 390, 2, 67, .35, 1360, 103)
    coast("car", 920, 4, .39, 104)
    coast("diesel", 680, 6, .54, 105)
    coast("small", 1360, 2, .28, 106)
