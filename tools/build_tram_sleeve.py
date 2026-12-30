"""Generate the shared tram passenger sleeve with Blender in background mode."""
import math
from pathlib import Path

import bpy
from mathutils import Vector

# Shoulder to folded cuff in right-side rider coordinates, in metres.
# The hands use the existing relaxed hand mesh and sit across the knees.
PROFILE = [
    (.188, 1.441, 0, .018), (.188, 1.430, 0, .045),
    (.189, 1.409, 0, .064), (.191, 1.379, 0, .074),
    (.196, 1.334, 0, .076), (.210, 1.238, -.005, .068),
    (.222, 1.155, -.014, .062), (.227, 1.098, -.024, .058),
    (.227, 1.073, -.031, .062), (.226, 1.050, -.042, .059),
    (.222, 1.026, -.059, .060), (.215, 1.003, -.078, .058),
    (.195, .946, -.135, .055), (.178, .900, -.192, .049),
    (.172, .881, -.216, .048), (.170, .877, -.222, .042),
    (.164, .860, -.246, .041), (.163, .857, -.250, .038),
    (.163, .858, -.249, .024),
]
SIDES = 12


def build():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    centres = [Vector((x, -z, y)) for x, y, z, _ in PROFILE]
    points = []
    faces = []
    for row, centre in enumerate(centres):
        # The last ring folds back into the cuff opening.
        i = min(row, len(centres) - 2)
        tangent = (centres[min(i + 1, len(centres) - 2)] - centres[max(0, i - 1)]).normalized()
        depth = tangent.cross(Vector((1, 0, 0))).normalized()
        across = depth.cross(tangent)
        for side in range(SIDES):
            angle = math.tau * side / SIDES
            radial = across * math.cos(angle) + depth * math.sin(angle)
            points.append(centre + radial * PROFILE[row][3])
            if row:
                a = (row - 1) * SIDES + side
                b = (row - 1) * SIDES + (side + 1) % SIDES
                faces.append((a, b, b + SIDES, a + SIDES))
    faces.append(tuple(reversed(range(SIDES))))
    faces.append(tuple(range(len(points) - SIDES, len(points))))
    mesh = bpy.data.meshes.new("Seated sleeve")
    mesh.from_pydata(points, [], faces)
    obj = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    smooth = obj.modifiers.new("Soften elbow folds", "SUBSURF")
    smooth.levels = 1
    bpy.ops.object.modifier_apply(modifier=smooth.name)
    bpy.ops.object.shade_smooth()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(island_margin=.008)
    bpy.ops.object.mode_set(mode="OBJECT")
    target = Path(__file__).resolve().parents[1] / "characters" / "TramSleeve.obj"
    bpy.ops.wm.obj_export(filepath=str(target), export_materials=False, export_selected_objects=True)


if __name__ == "__main__":
    build()
