"""Small steel spanner touching and turning a fastener."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def render():
    t = np.arange(8400) / RATE
    rng = np.random.default_rng(128)
    signal = np.zeros_like(t)
    for offset, level in [(0, .9), (.029, .4), (.215, .28)]:
        age = np.maximum(0, t - offset)
        strike = rng.normal(size=t.size) * np.exp(-age * 175)
        for hz, gain, decay in [(367, .7, 45), (1325, .47, 21), (2960, .38, 38), (4325, .12, 72)]:
            strike += gain * np.sin(2*np.pi*hz*age) * np.exp(-age * decay)
        signal += level * strike * (1 - np.exp(-age * 3000))
    signal[-240:] *= np.linspace(1, 0, 240)
    return signal


if __name__ == "__main__":
    sound = render()
    path = Path(__file__).resolve().parents[1] / "audio" / "spanner.wav"
    with wave.open(str(path), "wb") as stream:
        stream.setparams((1, 2, RATE, 0, "NONE", ""))
        stream.writeframes(np.rint(sound * (23000 / np.max(abs(sound)))).astype("<i2").tobytes())
