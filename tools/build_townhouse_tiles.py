"""Bake six twin-roll tiles across four courses, with a matching tangent-space normal map."""
from pathlib import Path

import numpy as np
from PIL import Image

OUTPUT = Path(__file__).resolve().parents[1] / "art/surfaces"


def bake():
    rng = np.random.default_rng(413)
    y, x = np.indices((256, 384), dtype=float)
    u, v = (x + .5) / 64, (y + .5) / 64
    roll = 4 * np.pi * u
    shade = rng.uniform(.91, 1.07, (4, 6))[y.astype(int) // 64, x.astype(int) // 64]
    lip = np.exp(-((v % 1) / .064) ** 2)
    seam = np.exp(-((u % 1) / .028) ** 2)
    value = shade * (1 - .34 * lip - .19 * seam - .064 * np.cos(roll))
    value += rng.normal(0, .018, x.shape)
    colour = value[..., None] * [156, 77, 51]
    # Texture V runs downhill. The exposed lip faces downhill, opposite the bitangent.
    normal = np.stack((-.68 * np.sin(roll), .022 - .36 * lip, np.ones_like(x)), axis=-1)
    normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
    return {"townhouse_clay": colour, "townhouse_clay_normal": (normal + 1) * 127.5}


if __name__ == "__main__":
    for name, pixels in bake().items():
        Image.fromarray(np.rint(pixels).clip(0, 255).astype(np.uint8)).save(OUTPUT / f"{name}.png")
