#!/usr/bin/env python3
"""Pack skate-scuff normals, roughness and slab grain in one seamless tile."""
from pathlib import Path
import math
import random

import numpy as np
from PIL import Image, ImageDraw

SIZE = 1024
SEED = 260126
OUTPUT = Path(__file__).resolve().parents[1] / "environment" / "rink_ice_detail.png"


def slab_grain() -> np.ndarray:
    """Tile fine aggregate, pores and broad trowel marks in the unused alpha channel."""
    rng = np.random.default_rng(SEED)
    grain = rng.normal(0.5, 0.095, (SIZE, SIZE))
    grain -= (rng.random(grain.shape) < 0.025) * 0.3
    for cells, amplitude in ((8, 0.055), (32, 0.05), (128, 0.065)):
        knots = rng.normal(0, amplitude, (cells, cells))
        # Wrap the final interval back to the first knot on each axis.
        axis = np.arange(SIZE) * cells / SIZE
        index = axis.astype(int)
        t = axis - index
        t = t * t * (3 - 2 * t)
        for _ in range(2):
            knots = (knots[index] * (1 - t[:, None]) + knots[(index + 1) % cells] * t[:, None]).T
        grain += knots
    return np.clip(grain, 0.04, 0.96)


def main() -> None:
    rng = random.Random(SEED)
    marks = Image.new("L", (SIZE, SIZE))
    draw = ImageDraw.Draw(marks)
    for _ in range(680):
        x, y = rng.uniform(0, SIZE), rng.uniform(0, SIZE)
        angle = rng.choice((0.18, 1.12, -0.75)) + rng.gauss(0, 0.35)
        length = rng.uniform(12, 125)
        bend = rng.uniform(-0.18, 0.18) * length
        strength = rng.randint(55, 205)
        points = []
        for step in range(13):
            t = step / 12
            along = (t - 0.5) * length
            across = bend * (1 - (2 * t - 1) ** 2)
            points.append((x + along * math.cos(angle) - across * math.sin(angle),
                           y + along * math.sin(angle) + across * math.cos(angle)))
        # Wrap every stroke across the tile boundaries.
        for dx in (-SIZE, 0, SIZE):
            for dy in (-SIZE, 0, SIZE):
                draw.line([(px + dx, py + dy) for px, py in points], fill=strength, width=1)

    height = np.asarray(marks, dtype=np.float32) / 255.0
    for axis in (0, 1):
        height = (np.roll(height, 1, axis) + 2 * height + np.roll(height, -1, axis)) * 0.25
    dx = (np.roll(height, -1, 1) - np.roll(height, 1, 1)) * 0.5
    dz = (np.roll(height, -1, 0) - np.roll(height, 1, 0)) * 0.5
    scale = max(float(np.max(np.abs(dx))), float(np.max(np.abs(dz))), 1e-6)
    normal_x = np.clip(0.5 - dx / scale * 0.45, 0, 1)
    normal_z = np.clip(0.5 - dz / scale * 0.45, 0, 1)
    roughness = np.clip(0.19 + height * 0.32, 0, 1)
    pixels = np.stack((normal_x, normal_z, roughness, slab_grain()), axis=-1)
    Image.fromarray(np.rint(pixels * 255).astype(np.uint8)).save(OUTPUT.with_suffix(".tmp"), format="PNG", optimize=True)
    OUTPUT.with_suffix(".tmp").replace(OUTPUT)


if __name__ == "__main__":
    main()
