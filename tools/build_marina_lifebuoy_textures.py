"""Bake the existing static lifebuoy shader functions into UV PBR textures."""

import math
from pathlib import Path

import numpy as np
from PIL import Image


out = Path(__file__).resolve().parent.parent / "environment"
out.mkdir(parents=True, exist_ok=True)


def write_rgb(name, data):
    Image.fromarray(np.rint(np.clip(data, 0, 1) * 255).astype(np.uint8), "RGB").save(out / name, optimize=True)


u = (np.arange(1024, dtype=np.float64) + 0.5) / 1024
theta = np.arctan2(np.sin(-math.pi / 2 - 2 * math.pi * u), np.cos(-math.pi / 2 - 2 * math.pi * u))
phase = theta * 0.63661977
offset = np.abs((phase - np.floor(phase)) - 0.5)
t = np.clip((offset - 0.082) / 0.016, 0, 1)
band = 1 - t * t * (3 - 2 * t)
red = np.array([0.94, 0.18, 0.025])
cream = np.array([0.88, 0.86, 0.71])
ring = red[None, :] * (1 - band[:, None]) + cream[None, :] * band[:, None]
write_rgb("marina_lifebuoy_ring_albedo.png", np.repeat(ring[None, :, :], 8, axis=0))
rough = 0.61 * (1 - band) + 0.34 * band
Image.fromarray(np.repeat(np.rint(rough[None, :] * 255).astype(np.uint8), 8, axis=0), "L").save(
    out / "marina_lifebuoy_ring_roughness.png", optimize=True
)

u = (np.arange(2048, dtype=np.float64) + 0.5) / 2048
v = (np.arange(64, dtype=np.float64) + 0.5) / 64
theta = np.arctan2(np.sin(-math.pi / 2 - 2 * math.pi * u), np.cos(-math.pi / 2 - 2 * math.pi * u))
y = 0.009 * np.sin(2 * math.pi * v)
strands = 0.5 + 0.5 * np.sin(theta[None, :] * 144 + y[:, None] * 400)
dark = np.array([0.43, 0.37, 0.25])
light = np.array([0.76, 0.69, 0.52])
rope = dark[None, None, :] * (1 - strands[:, :, None]) + light[None, None, :] * strands[:, :, None]
write_rgb("marina_lifebuoy_rope_albedo.png", rope)
