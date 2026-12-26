"""Build a closed, curved lower snow blower cab shell in Blender units/metres."""

import math
from pathlib import Path

import bpy
import bmesh


root = Path(__file__).parent
project = root.parents[1]
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)

path = [(-0.88, 0.85), (-0.88, -0.66)]
for i in range(1, 13):
    a = math.pi + 0.5 * math.pi * i / 12
    path.append((-0.72 + 0.16 * math.cos(a), -0.66 + 0.16 * math.sin(a)))
path.append((0.72, -0.82))
for i in range(1, 13):
    a = 1.5 * math.pi + 0.5 * math.pi * i / 12
    path.append((0.72 + 0.16 * math.cos(a), -0.66 + 0.16 * math.sin(a)))
path.append((0.88, 0.85))

vertices = []
faces = []
levels = 9
for i, (x, z) in enumerate(path):
    before = path[max(0, i - 1)]
    after = path[min(len(path) - 1, i + 1)]
    dx, dz = after[0] - before[0], after[1] - before[1]
    length = math.hypot(dx, dz)
    nx, nz = dz / length, -dx / length
    # Keep full lower-door coverage and raise it only 6 cm above each tyre.
    wheel = math.exp(-((abs(z + 0.45) / 0.26) ** 4)) if abs(x) > 0.75 else 0.0
    bottom = 0.05 + 0.06 * wheel
    for level in range(levels):
        f = level / (levels - 1)
        y = bottom + (0.58 - bottom) * f
        crown = 0.035 * math.sin(math.pi * f)
        for offset in (0.045 + crown, -0.055):
            gx, gz = x + nx * offset, z + nz * offset
            vertices.append((gx, -gz, y))  # Godot X/Z/Y to Blender X/Y/Z.

def index(i, level, face):
    return 2 * (i * levels + level) + face

for i in range(len(path) - 1):
    for level in range(levels - 1):
        for side in (0, 1):
            a, b = index(i, level, side), index(i + 1, level, side)
            c, d = index(i + 1, level + 1, side), index(i, level + 1, side)
            faces.append((a, b, c, d) if side == 0 else (d, c, b, a))
    faces.append((index(i, 0, 1), index(i + 1, 0, 1), index(i + 1, 0, 0), index(i, 0, 0)))
    faces.append((index(i, levels - 1, 0), index(i + 1, levels - 1, 0), index(i + 1, levels - 1, 1), index(i, levels - 1, 1)))
for i in (0, len(path) - 1):
    for level in range(levels - 1):
        a, b = index(i, level, 0), index(i, level, 1)
        c, d = index(i, level + 1, 1), index(i, level + 1, 0)
        faces.append((a, b, c, d) if i == 0 else (d, c, b, a))

mesh = bpy.data.meshes.new("Curved lower cab shell")
mesh.from_pydata(vertices, [], faces)
mesh.update()
obj = bpy.data.objects.new("Curved lower cab shell", mesh)
bpy.context.collection.objects.link(obj)
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bm = bmesh.new()
bm.from_mesh(mesh)
bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
bm.to_mesh(mesh)
bm.free()
for polygon in mesh.polygons:
    polygon.use_smooth = polygon.center.z > 0.06 and polygon.center.z < 0.57

bevel = obj.modifiers.new("Pressed panel edges", "BEVEL")
bevel.width = 0.025
bevel.segments = 3
bevel.limit_method = "ANGLE"
bpy.ops.object.modifier_apply(modifier=bevel.name)
normal = obj.modifiers.new("Weighted metal normals", "WEIGHTED_NORMAL")
normal.keep_sharp = True
bpy.ops.object.modifier_apply(modifier=normal.name)

bpy.ops.wm.save_as_mainfile(filepath=str(root / "snow_blower_lower_cab.blend"))
bpy.ops.export_scene.gltf(filepath=str(project / "environment" / "snow_blower_lower_cab.glb"), export_format="GLB", use_selection=True)
print("SHELL_STATS", len(mesh.vertices), len(mesh.polygons), len(path))
