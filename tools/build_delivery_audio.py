"""Generate two nesting plastic crates and three heavy flour sack contacts."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def delivery(crates, loading):
    rng = np.random.default_rng(180 + 2 * crates + loading)
    starts = [.06, .32] if crates else [.08, .39, .71]
    t = np.arange(round((starts[-1] + .31) * RATE)) / RATE
    signal = np.zeros_like(t)
    for i, start in enumerate(starts):
        pitch = (1 + .045 * i) * (1.08 if loading else .94)
        noise = rng.normal(size=t.size)
        low = np.convolve(noise, np.ones(29) / 29, mode="same")
        fabric = np.convolve(noise, np.ones(8) / 8, mode="same") - low
        signal += (.09 if crates else .39) * fabric * np.exp(-((t - start - .04)/.081)**2)
        if crates:
            # One edge lands, followed by the opposite rim and a small rebound.
            for offset, level in [(0, 1), (.031, .56), (.068, .23)]:
                age = np.maximum(0, t-start-offset)
                hit = level * (1-np.exp(-1700*age))
                signal += hit * noise * .25 * np.exp(-130*age)
                for hz, gain, decay in [(296,.54,46), (492,.32,35), (1161,.21,61), (2220,.1,76)]:
                    signal += hit * gain * np.sin(2*np.pi*hz*pitch*age) * np.exp(-decay*age)
        else:
            age = np.maximum(0, t-start)
            thump = np.sin(2*np.pi*age*pitch*(119-160*age))
            signal += (.73*thump + low) * (1-np.exp(-410*age)) * np.exp(-28*age)
    signal *= np.clip(np.minimum(t, t[-1]-t)*125, 0, 1)
    name = ("crates" if crates else "flour") + ("_load" if loading else "_drop")
    path = Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(signal * (23000 / np.max(abs(signal)))).astype("<i2").tobytes())


if __name__ == "__main__":
    for plastic in [True, False]:
        for pickup in [True, False]:
            delivery(plastic, pickup)
