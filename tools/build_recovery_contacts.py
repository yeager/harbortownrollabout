"""Render a tensioned steel line and a returning deck latch."""
from pathlib import Path
import wave
import numpy as np

RATE = 24000


def render(lock):
    t = np.arange(round(.65 * RATE)) / RATE
    rng = np.random.default_rng(349 if lock else 350)
    signal = np.zeros_like(t)
    for offset, level in ([(0, 1), (.061, .7), (.103, .23)] if lock else [(0, .8), (.024, .35)]):
        age = np.maximum(0, t - offset)
        noise = rng.normal(size=t.size)
        impact = .5 * noise * np.exp(-age*115)
        if lock:
            for hz, decay in [(64, 15), (113, 24), (297, 32), (1210, 48)]:
                impact += np.sin(2*np.pi*hz*age) * np.exp(-age*decay) * (64/hz)**.42
        else:
            # The cable rises in pitch as the winch takes the slack out.
            phase = 2*np.pi*(183*age - 4.1*(1-np.exp(-21*age)))
            for n in range(1, 10):
                impact += np.sin(n*phase*(1+.0006*n*n)) * np.exp(-age*(7+2*n)) / n**.7
        signal += level * impact * (1-np.exp(-1600*age))
    signal[-480:] *= np.linspace(1, 0, 480)
    return signal


if __name__ == "__main__":
    for lock, name in [(True, "flatbed_lock"), (False, "winch_tension")]:
        sound = render(lock)
        path = Path(__file__).resolve().parents[1] / "audio" / (name + ".wav")
        with wave.open(str(path), "wb") as stream:
            stream.setparams((1, 2, RATE, 0, "NONE", ""))
            stream.writeframes(np.rint(sound * (23000 / np.max(abs(sound)))).astype("<i2").tobytes())
