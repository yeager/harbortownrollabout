"""Bake periodic bark relief, ring displacement and exposed sapwood for the log truck."""
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import map_coordinates


def bake():
    rng = np.random.default_rng(4137)
    y, x = np.indices((512, 256), dtype=float)

    def noise(rows, columns):
        return map_coordinates(rng.normal(size=(rows, columns)),
                               (y * rows / 512, x * columns / 256), mode="grid-wrap")

    warp = noise(10, 8)
    fine = noise(135, 80)
    chips = noise(32, 24) + 0.39 * fine
    ridges = noise(11, 58) + 0.38 * noise(42, 85)
    ridges = map_coordinates(ridges, (y, x + 1.8 * warp + 0.42 * fine), mode="grid-wrap")
    relief = 0.52 + 0.12 * ridges + 0.09 * chips + 0.05 * rng.normal(size=x.shape)
    exposed = np.clip((noise(13, 19) + 0.32 * chips - 1.45) * 1.8, 0, 1)
    for row in range(24, 512, 64):
        dx = (x - rng.uniform(0, 256) + 128) % 256 - 128
        dy = y - row - rng.uniform(-9, 9)
        r = np.hypot(dx, dy * 1.3) / rng.uniform(6, 12) + 0.05 * chips
        blend = np.clip((1.35 - r) * 3, 0, 1)
        knot = 0.25 + 0.35 * r + 0.14 * np.cos(14 * r)
        relief += blend * (knot - relief)
        exposed += blend * (0.36 - exposed)
    grain = 0.5 + 0.13 * warp + 0.055 * chips + 0.026 * fine
    return np.dstack((relief, grain, exposed)).clip(0, 1)


if __name__ == "__main__":
    path = Path(__file__).resolve().parents[1] / "art/surfaces/timber_grain.png"
    Image.fromarray(np.rint(bake() * 255).astype(np.uint8)).save(path)
