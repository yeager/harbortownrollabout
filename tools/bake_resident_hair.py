"""Generate chestnut locks along the resident bob UVs. Alpha stores roughness."""
from pathlib import Path

import numpy as np
from PIL import Image


def bake():
    y, x = np.indices((256, 512))
    t = 1 - (y + .5) / 256
    angle = (x + .5) * np.pi / 256
    flow = angle + .083*np.sin(5*t + 2*angle) + .023*np.cos(5*angle - 7*t)
    locks = .55*np.cos(flow*13) + .45*np.sin(flow*29 + 4*t)
    fine = sum(np.cos(flow*k + k*.7 + t*(k % 9)) for k in (53, 78, 105, 142, 189))
    fade = np.clip((.96-t)*6, 0, 1) * np.clip((t-.03)*17, 0, 1)
    tone = fade*(.23*locks + .043*fine + .16*np.sin(4*t))
    rgba = np.stack((60 + 56*tone, 46 + 39*tone, 39 + 31*tone, 184 - 80*tone), axis=-1)
    Image.fromarray(rgba.round().astype('uint8')).save(
        Path(__file__).resolve().parents[1] / 'characters/resident_hair.png')


if __name__ == '__main__':
    bake()
