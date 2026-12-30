"""Run in Blender for the mesh, then with Python (numpy, scipy, Pillow) for maps."""
from pathlib import Path
import importlib.util

ROOT = Path(__file__).resolve().parents[1] / "characters"
MESH = ROOT / "PassengerTrainer.obj"


def simplify():
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.wm.obj_import(filepath=str(ROOT / "Trainer.obj"))
    shoe = bpy.context.selected_objects[0]
    bpy.context.view_layer.objects.active = shoe
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=False)
    shoe.data.materials.clear()
    shoe.name = "PassengerTrainer"
    reduce = shoe.modifiers.new("Passenger silhouette", "DECIMATE")
    reduce.ratio = .44
    reduce.use_collapse_triangulate = True
    bpy.ops.object.modifier_apply(modifier=reduce.name)
    # Give the tongue its own planar island. The avatar UVs converge at the knot.
    mesh = shoe.data
    uv = mesh.uv_layers.active.data
    for face in mesh.polygons:
        for index in face.loop_indices:
            vertex = mesh.vertices[mesh.loops[index].vertex_index]
            if face.normal.z > .30 and face.center.z > 0:
                uv[index].uv = (.50 + vertex.co.x * 5, .69 + (vertex.co.y - .035) * 2)
            else:
                uv[index].uv.y *= .36
    bpy.ops.object.shade_smooth()
    bpy.ops.wm.obj_export(filepath=str(MESH), export_selected_objects=True,
                          export_materials=False, export_triangulated_mesh=True)


def bake():
    import numpy as np
    from PIL import Image
    from scipy.ndimage import distance_transform_edt

    # Interpolate shoe-space millimetres on each UV island.
    size = 768
    points = []
    uv = []
    pos = np.full((size, size, 3), np.nan)
    for line in MESH.read_text().splitlines():
        if line.startswith("v "):
            points.append(np.array(line.split()[1:], float) * 1000)
        elif line.startswith("vt "):
            u, v = map(float, line.split()[1:])
            uv.append([u * size - .5, (1 - v) * size - .5, 1])
        elif line.startswith("f "):
            corners = [p.split("/") for p in line.split()[1:]]
            verts = np.array([points[int(c[0])-1] for c in corners])
            coords = np.array([uv[int(c[1])-1] for c in corners])
            if abs(np.linalg.det(coords)) < 1e-8:
                continue
            left, top = np.floor(coords.min(0)[:2]).astype(int)
            right, bottom = np.ceil(coords.max(0)[:2]).astype(int)
            j, i = np.mgrid[top:bottom+1, left:right+1]
            w = np.stack((i, j, np.ones_like(i)), axis=-1) @ np.linalg.inv(coords)
            inside = np.all(w >= -1e-6, axis=-1)
            pos[j[inside], i[inside]] = w[inside] @ verts

    # Pad the shell islands before generating distance mipmaps.
    nearest = distance_transform_edt(np.isnan(pos[..., 0]), return_distances=False,
                                     return_indices=True)
    x, y, z = np.moveaxis(pos[tuple(nearest)], -1, 0)
    width = abs(x)
    color = np.empty_like(pos)
    color[:] = [79, 74, 73]
    rough = np.full(x.shape, 232)
    relief = np.zeros_like(x)

    def paint(mask, rgb, finish=220, height=0):
        color[mask] = rgb
        rough[mask] = finish
        relief[mask] = height

    paint(y < -20, [153, 145, 132], 205)
    paint(abs(y+28) < 1.5, [70, 67, 63], 208, -.35)
    paint(y < -42.6, [48, 47, 45], 212)
    tread = abs((z + .54 * width) % 13 - 6.5)
    paint((y < -50) & (tread < 2), [31, 31, 29], 224, -1.2)
    seam = z + 123 - .004 * x**2
    paint((seam < 0) & (y > -20), [96, 93, 89])
    paint((abs(seam) < 1.3) & (y > -20), [42, 39, 38], 232, -.7)
    paint((abs(seam+4) < 1) & (x % 6 < 4) & (y > -18), [169, 158, 143])
    upper = (y > 5) & (z > -109) & (z < -25)
    paint(upper & (width < 44), [102, 110, 110], 215, .7)
    paint(upper & (width < 28), [48, 44, 43], 230, -.8)
    paint(upper & (abs(width-40) < 1) & (z % 6 < 4), [176, 171, 152])
    for row in range(5):
        dz = z + 39 + row * 15
        hole = np.hypot(width-32, dz)
        paint(upper & (hole < 5), [156, 146, 133], 120, .9)
        paint(upper & (hole < 3.8), [29, 27, 24], 180, -.8)
    for row in range(4):
        for direction in [-1, 1]:
            line = abs(z + 46.5 + row * 15 + direction*x*15/64)
            paint(upper & (width < 32) & (line < 4), [39, 35, 33], 220, .5)
            paint(upper & (width < 32) & (line < 2.7), [209, 195, 168], 222, 2.4)

    grain = np.random.default_rng(42).normal(0, 3, x.shape)
    dy, dx = np.gradient(relief + grain * .018)
    normal = np.stack((-dx, dy, np.full_like(dx, 3)), axis=-1)
    normal /= np.linalg.norm(normal, axis=-1, keepdims=True)
    # Keep the missing shoe recognisable when it lies on the pavement.
    # Reuse the passenger normals and rubber finish across both colourways.
    red = color.copy()
    for source, target in [
        ([79, 74, 73], [184, 28, 43]),
        ([96, 93, 89], [232, 223, 201]),
        ([102, 110, 110], [200, 39, 49]),
        ([48, 44, 43], [125, 19, 28]),
        ([153, 145, 132], [218, 210, 192]),
        ([70, 67, 63], [125, 28, 42]),
    ]:
        red[np.all(color == source, axis=-1)] = target
    collar = np.hypot(x / 39, (z - 39) / 55)
    red[(y > 22) & (collar < 1.15)] = [120, 21, 33]
    inside = (y > 22) & (collar < 1)
    red[inside] = [32, 23, 28] + 21 * collar[inside, None] ** 3
    maps = {"red": red + grain[..., None], "canvas": color + grain[..., None],
            "normal": (normal + 1) * 127.5, "roughness": rough + grain}
    for name, pixels in maps.items():
        image = Image.fromarray(pixels.clip(0, 255).astype("uint8"))
        image.resize((512, 512), Image.Resampling.LANCZOS).save(ROOT / f"trainer_{name}.png")


if __name__ == "__main__":
    simplify() if importlib.util.find_spec("bpy") else bake()
