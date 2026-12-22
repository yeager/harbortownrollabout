"""Rebuild the north parking asphalt with Blender and Bob on PATH."""
from pathlib import Path
import sys

import bpy

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from bob_assembly import import_assembly

apron = import_assembly("north_parking.bob", "West", 2, {})
apron.name = "North parking apron"
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.dissolve_limited(angle_limit=.002, use_dissolve_boundaries=True)
bpy.ops.mesh.quads_convert_to_tris()
bpy.ops.uv.smart_project(island_margin=.005)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.wm.obj_export(filepath=str(TOOLS.parent / "environment/north_parking.obj"),
                      export_selected_objects=True, export_materials=False,
                      forward_axis='NEGATIVE_Z', up_axis='Y')
