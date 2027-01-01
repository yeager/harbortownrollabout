"""Generate the recovery deck's tyre wear and roughness from its dimensions in metres."""
from pathlib import Path

import numpy as np
from PIL import Image


def build():
    rng = np.random.default_rng(515)
    rows, cols = 512, 256

    def noise(width, height):
        field = Image.fromarray(rng.standard_normal((height, width)).astype(np.float32))
        return np.asarray(field.resize((cols, rows), Image.Resampling.BICUBIC))

    # The upper UV island runs from right to left, then from cab to loading lip.
    x = (0.5 - (np.arange(cols) + 0.5) / cols) * 2.28
    z = ((np.arange(rows) + 0.5) / rows)[:, None] * 4.904
    distance = np.abs(x + noise(9, 6) * 0.013) - 0.77
    tracks = np.exp(-(distance / 0.165) ** 4)
    threshold = np.exp(-((4.904 - z) / 0.22) ** 2)
    scratches = np.maximum(0, noise(cols, 14) - 1.15)
    wear = np.clip(tracks * (0.66 + 0.1 * noise(42, 8)) + threshold * 0.31
                   + scratches * (0.08 + tracks * 0.21), 0, 1)
    grain = noise(cols, rows)
    value = 75 + 41 * wear + 3 * grain + 2 * noise(20, 9)
    roughness = 190 - 64 * wear + 6 * grain
    rgba = np.stack((value - 5, value, value + 2, roughness), axis=-1)
    return Image.fromarray(np.clip(rgba, 0, 255).round().astype(np.uint8))


if __name__ == "__main__":
    build().save(Path(__file__).resolve().parents[1] / "art/surfaces/recovery_deck.png")
