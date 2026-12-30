"""Bake the short cut's colour modulation and roughness along the swept fringe."""
from pathlib import Path

import numpy as np
from PIL import Image


def bake():
    y, x = np.indices((256, 512))
    t = np.clip((1 - (y + .5)/256 - .24)/.74, 0, 1)
    angle = (x + .5) * np.pi/256
    front = np.maximum(0, np.sin(angle))
    flow = angle + (.16 + .17*front)*np.sin(np.pi*t) + .05*np.sin(3*angle + t*5)
    locks = np.cos(13*flow) + .55*np.cos(25*flow + .8)
    fibers = sum(np.sin(flow*k + k*.81 + 3*t*np.sin(k)) for k in (47, 66, 94, 135, 174, 218))
    # Fade the pattern before the crown fan and the underside UV islands.
    fade = np.clip(t*26, 0, 1)*np.clip((1-t)*7, 0, 1)
    tone = fade*(.095*locks + .032*fibers + .067*np.sin(5*t))
    tone -= .15*(1-front)*np.exp(-10*t)
    shade = 192*(1+tone)
    rgba = np.stack((shade, shade+6*tone, shade-14*tone, 183-92*tone), axis=-1)
    Image.fromarray(rgba.round().clip(0, 255).astype('uint8')).save(
        Path(__file__).resolve().parents[1] / 'characters/cropped_hair.png')


if __name__ == '__main__':
    bake()
