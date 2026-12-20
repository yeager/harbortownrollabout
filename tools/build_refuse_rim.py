"""Run with blender -b --factory-startup -P tools/build_refuse_rim.py."""
from pathlib import Path
import sys

import bpy

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from bob_assembly import import_assembly

rim = import_assembly("refuse_rim.bob", "rim", 1, {"rim": 1})
rim.name = "RefuseRim"
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.dissolve_limited(angle_limit=.001, use_dissolve_boundaries=True)
bpy.ops.mesh.quads_convert_to_tris()
bpy.ops.uv.smart_project(island_margin=.005)
bpy.ops.object.mode_set(mode="OBJECT")
print(rim.dimensions, len(rim.data.polygons))
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(TOOLS.parent / "source_blender/RefuseRim.blend"))
bpy.ops.wm.obj_export(filepath=str(TOOLS.parent / "environment/refuse_rim.obj"),
                      export_selected_objects=True, export_materials=False,
                      forward_axis='NEGATIVE_Z', up_axis='Y')
