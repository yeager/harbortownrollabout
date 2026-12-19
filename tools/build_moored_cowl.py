"""Portable outboard cover for the two open boats in the marina."""
from math import copysign, cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Outboard cowl", None)
    bpy.context.collection.objects.link(root)
    # Height and section scale. The lower lip follows the joint all the way
    # round. The intake recess faces aft (+X), away from the transom.
    rings = [(-.1326,.49), (-.12,.62), (-.082,.89), (-.070,.97),
             (-.066,.97), (-.064,.93), (-.059,.93), (-.057,1),
             (-.046,1), (.055,.97), (.064,.96), (.069,.955),
             (.088,.94), (.093,.93), (.105,.89), (.121,.76), (.1326,.55)]
    count = 32
    vertices, faces, finishes = [], [], []

    def rounded(x):
        return copysign(abs(x)**.60, x)

    for row, (z, scale) in enumerate(rings):
        for j in range(count):
            angle = tau*j/count
            inset = row in (11, 12) and min(j, count-j) <= 2
            x = .108*scale*rounded(cos(angle)) - (.015 if inset else 0)
            vertices.append((x, .135*scale*rounded(sin(angle)), z))
            if row:
                a = row*count+j
                b = row*count+(j+1) % count
                faces.append((a-count, b-count, b, a))
                vent = row in (11, 12, 13) and min(j, count-j-1) <= 2
                finishes.append(2 if vent or row in (5, 6) else 1 if row == 4 else 0)
    for start, direction in [(0, -1), (len(vertices)-count, 1)]:
        centre = len(vertices)
        vertices.append((0, 0, vertices[start][2]))
        for j in range(count):
            faces.append((centre, start+j, start+(j+direction) % count))
            finishes.append(0)

    mesh = bpy.data.meshes.new("Vented cover")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat("Graphite enamel", (.031,.047,.061), rough=.32))
    mesh.materials.append(mat("Lower trim", (.32,.39,.45), metallic=.55, rough=.35))
    mesh.materials.append(mat("Intake and seal", (.005,.007,.009), rough=.75))
    for face, finish in zip(mesh.polygons, finishes):
        face.material_index = finish
        face.use_smooth = finish == 0
    cover = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(cover)
    cover.parent = root
    cover.select_set(True)
    bpy.context.view_layer.objects.active = cover
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"MooredCowl.blend"))
    export(root, str(Path(OUT)/"moored_cowl.glb"))


if __name__ == "__main__":
    build()
