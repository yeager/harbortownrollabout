"""Lost umbrella canopy. Run with blender -b --factory-startup -P tools/build_umbrella_canopy.py."""
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Umbrella canopy cloth", None)
    bpy.context.collection.objects.link(root)
    # Use the same rib centres, elbow heights and scallops as the weather rig.
    # Near each rib two extra samples define a narrow contrasting seam.
    ribs = [Vector((math.cos(i*math.tau/8), math.sin(i*math.tau/8), 0)) for i in range(8)]
    steps = (0, .014, 1/6, 2/6, 3/6, 4/6, 5/6, .986)
    columns = len(ribs)*len(steps)
    vertices = []
    for i, rib in enumerate(ribs):
        for t in steps:
            direction = rib.lerp(ribs[(i+1) % len(ribs)], t)
            crown = math.sin(math.pi*t)
            elbow = direction*.45 + Vector((0, 0, -.10+.023*crown))
            tip = direction*.64 + Vector((0, 0, -.28+.026*crown))
            # Cross-section runs from the outer crown around the bound edge
            # and back along the underside. No separate overlay surfaces.
            profile = (elbow, elbow.lerp(tip, .94), tip)
            vertices.extend(profile)
            vertices.extend(p-Vector((0, 0, .003)) for p in reversed(profile))
    centre = len(vertices)
    vertices.extend([(0, 0, 0), (0, 0, -.003)])
    faces, binding = [], []
    for column in range(columns):
        a, b = 6*column, 6*((column+1) % columns)
        seam = column % len(steps) in (0, len(steps)-1)
        faces.append((centre, a, b))
        binding.append(seam)
        for k in range(5):
            faces.append((a+k, a+k+1, b+k+1, b+k))
            binding.append(k in (1, 2, 3) or (k == 0 and seam))
        faces.append((centre+1, b+5, a+5))
        binding.append(False)
    mesh = bpy.data.meshes.new("Umbrella fabric panels")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat("Crimson rain fabric", (.429, .021, .065), rough=.70))
    mesh.materials.append(mat("Ivory fabric piping", (.91, .82, .64), rough=.64))
    for face, bound in zip(mesh.polygons, binding):
        face.material_index = int(bound)
        face.use_smooth = face.index % 7 != 3
    cloth = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(cloth)
    cloth.parent = root
    cloth.select_set(True)
    bpy.context.view_layer.objects.active = cloth
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.006)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"UmbrellaCanopy.blend"))
    export(root, str(Path(OUT)/"umbrella_canopy.glb"))


if __name__ == "__main__":
    build()
