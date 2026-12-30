"""Bake the station's three fruit prints and folded lids. Alpha stores roughness."""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw


def panel(kind, lid):
    paper = (255, 246, 213, 178)
    stem = (76, 53, 38, 135)
    leaf = (38, 104, 60, 117)
    fruit = [(204, 42, 42, 108), (247, 124, 19, 110), (149, 187, 45, 114)][kind]
    base = [(186, 73, 50, 180), (239, 179, 55, 180), (49, 123, 119, 180)][kind]
    art = Image.new("RGBA", (448, 448), base)
    draw = ImageDraw.Draw(art)
    if lid:
        for x, inner in [(0, 194), (447, 253)]:
            draw.line([(x, 0), (inner, 224), (x, 447)], stem, 6)
        draw.rectangle((0, 198, 447, 244), paper)
        draw.line((0, 245, 447, 245), stem, 7)
    else:
        draw.rounded_rectangle((36, 44, 412, 369), 86, paper)
        draw.line((0, 402, 447, 402), paper, 10)
        draw.line((227, 173, 208, 91), stem, 15)
        draw.ellipse((222, 82, 302, 127), leaf)
        if kind == 0:
            for x in [174, 274]:
                draw.ellipse((x - 81, 146, x + 81, 321), fruit)
            draw.arc((115, 168, 218, 267), 180, 260, paper, 12)
        elif kind == 1:
            draw.ellipse((108, 132, 340, 330), fruit)
            draw.ellipse((122, 144, 326, 318), paper)
            for angle in range(0, 360, 45):
                draw.pieslice((133, 154, 315, 308), angle + 3, angle + 42, fruit)
        else:
            draw.ellipse((164, 129, 284, 274), fruit)
            draw.ellipse((122, 196, 326, 331), fruit)
            draw.ellipse((153, 222, 178, 262), paper)
    # Downsample channels independently so roughness never weights the ink.
    pixels = np.stack([np.asarray(c.resize((112, 112), Image.Resampling.LANCZOS))
                       for c in art.split()], axis=-1).astype(float)
    y, x = np.indices((112, 112))
    edge = np.minimum.reduce([x, y, 111 - x, 111 - y])
    pixels[:, :, :3] *= (1 - .22 * np.exp(-edge / 2))[:, :, None]
    pixels[:, :, 3] += np.random.default_rng(kind).normal(0, 5, edge.shape)
    return np.pad(pixels.clip(0, 255).astype('uint8'), ((8, 8), (8, 8), (0, 0)), mode='edge')


if __name__ == "__main__":
    atlas = Image.new("RGBA", (512, 256), (255, 255, 255, 173))
    for index in range(3):
        for row in range(2):
            atlas.paste(Image.fromarray(panel(index, row)), (128 * (index + 1), 128 * row))
    atlas.save(Path(__file__).resolve().parents[1] / 'art/surfaces/station_cartons.png')
