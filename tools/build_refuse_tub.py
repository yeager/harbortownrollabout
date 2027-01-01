"""Run with blender -b --factory-startup -P tools/build_refuse_tub.py."""
from pathlib import Path
import sys

import bpy

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from bob_assembly import import_assembly

tub = import_assembly("refuse_tub.bob", "tub", 1, {})
tub.name = "RefuseTub"
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.dissolve_limited(angle_limit=.001, use_dissolve_boundaries=True)
bpy.ops.mesh.quads_convert_to_tris()
bpy.ops.uv.smart_project(island_margin=.005)
bpy.ops.object.mode_set(mode="OBJECT")
print(tub.dimensions, len(tub.data.polygons))
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(TOOLS.parent / "source_blender/RefuseTub.blend"))
bpy.ops.wm.obj_export(filepath=str(TOOLS.parent / "environment/refuse_tub.obj"),
                      export_selected_objects=True, export_materials=False,
                      forward_axis='NEGATIVE_Z', up_axis='Y')
