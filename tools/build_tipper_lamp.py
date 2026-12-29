"""Run in Blender background mode. Build Bob headlamp shell and unwrap each hard face."""
import math
from pathlib import Path
import subprocess
import tempfile

import bpy

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
with tempfile.TemporaryDirectory() as work:
    mesh = Path(work) / "lamp.glb"
    subprocess.run(["bob", "eval", "--strict", str(root / "tools/tipper_lamp.pipe"),
                    "--out", str(mesh)], check=True)
    bpy.ops.import_scene.gltf(filepath=str(mesh))
obj = bpy.data.objects["Housing"]
bpy.context.view_layer.objects.active = obj
obj.select_set(True)
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
# Leave 6 mm around each original optic and a closed wall behind its reflector.
for height, radius in ((.09, .077), (-.095, .067)):
    bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=radius, depth=.15,
                                      location=(0, -.081, height), rotation=(math.pi / 2, 0, 0))
    cutter = bpy.context.object
    cut = obj.modifiers.new("Optic well", "BOOLEAN")
    cut.operation = "DIFFERENCE"
    cut.object = cutter
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=0.00001)
bpy.ops.uv.smart_project(island_margin=0.003)
bpy.ops.object.mode_set(mode="OBJECT")
if obj.data.has_custom_normals:
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
for face in obj.data.polygons:
    face.use_smooth = abs(face.normal.y) < .9999
obj.data.set_sharp_from_angle(angle=math.radians(38))
bpy.ops.export_scene.gltf(filepath=str(root / "vehicles/tipper_lamp.glb"),
                          export_format="GLB", export_yup=True)
