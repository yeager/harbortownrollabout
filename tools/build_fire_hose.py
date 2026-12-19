"""Repeat the Bob hose bay as one three-place rack with a single UV atlas."""
from math import radians
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    rack = import_assembly("fire_hose.pipe", "Foot", 35,
                           {name + row: 1 for row in "ABC" for name in ("Roll", "Rim", "Turn", "Wrap", "Core", "Tip")},
                           uv_angle=radians(50))
    for offset in (-.912, .912):
        bay = rack.copy()
        bpy.context.collection.objects.link(bay)
        bay.location.x += offset
        bay.select_set(True)
    bpy.ops.object.join()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=radians(50), island_margin=.002)
    bpy.ops.object.mode_set(mode="OBJECT")
    rack.name = "Equipment rack hoses"
    rack.data.name = "Nine rolled hoses and couplings on open shelves"
    assert abs(rack.dimensions.x - 2.72) < .001 and rack.dimensions.y <= .591
    save_assembly(rack, "FireHose", "fire_hose.glb")


if __name__ == "__main__":
    build()
