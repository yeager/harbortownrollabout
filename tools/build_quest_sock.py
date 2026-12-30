"""Build the missing-shoe neighbour's sock in the gait's ankle coordinates."""
import math
from pathlib import Path

import bpy

# Longitudinal stations in millimetres, from the toe seam to the heel.
# Each profile specifies depth, half width, bottom, instep and sideways offset.
PROFILE = [
    (-158, 16, -39, -25, -10),
    (-152, 40, -48, -14, -7),
    (-128, 54, -54,  -5, -2),
    ( -97, 56, -54,   2,  0),
    ( -73, 52, -49,  16,  2),
    ( -52, 45, -41,  36,  3),
    ( -36, 43, -43,  85,  1),
    ( -12, 45, -51, 102,  0),
    (  18, 46, -54, 102,  0),
    (  49, 45, -54, 100,  0),
    (  69, 42, -50,  81,  0),
    (  81, 35, -42,  31,  0),
    (  87, 22, -30,   5,  0),
]
SIDES = 10


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    vertices = []
    faces = []
    for row, (z, radius, bottom, top, offset) in enumerate(PROFILE):
        for side in range(SIDES):
            angle = math.tau * (side + .5) / SIDES
            # Keep the ball and heel flat enough for contact during roll-off.
            height = bottom + (top - bottom) * (1 + math.sin(angle)) * .5
            width = radius * math.cos(angle) + offset
            vertices.append((width / 1000, -z / 1000, height / 1000))
            if row:
                a = (row - 1) * SIDES + side
                b = (row - 1) * SIDES + (side + 1) % SIDES
                faces.append((a, b, b + SIDES, a + SIDES))
    faces.append(tuple(reversed(range(SIDES))))
    faces.append(tuple(range(len(vertices) - SIDES, len(vertices))))
    mesh = bpy.data.meshes.new("Right sock")
    mesh.from_pydata(vertices, [], faces)
    sock = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(sock)
    bpy.context.view_layer.objects.active = sock
    sock.select_set(True)
    smooth = sock.modifiers.new("Knit folds", "SUBSURF")
    smooth.levels = 1
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    bpy.ops.object.shade_smooth()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(island_margin=.008)
    bpy.ops.object.mode_set(mode="OBJECT")
    target = Path(__file__).resolve().parents[1] / "characters" / "QuestSock.obj"
    bpy.ops.wm.obj_export(filepath=str(target), export_materials=False, export_selected_objects=True)


if __name__ == "__main__":
    build()
