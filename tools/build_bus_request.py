"""Keep the stop request cap independent so the signal can light it alone."""
from math import radians
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    body = import_assembly("bus_request.pipe", "Housing", 6,
                           {"Clasp": 1, "Bezel": 1}, uv_angle=radians(50))
    body.name = "Stop button housing"
    body.data.name = "Pole clasp, request bezel and chevrons"
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="DESELECT")
    body.active_material_index = body.data.materials.find("Signal red")
    assert body.active_material.name == "Signal red"
    bpy.ops.object.material_slot_select()
    bpy.ops.mesh.separate(type="SELECTED")
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.material_slot_remove_unused()
    cap, = [obj for obj in bpy.context.selected_objects if obj != body]
    cap.parent = body
    cap.name = "Stop button"
    cap.data.name = "Request lens"
    assert .057 < cap.dimensions.x < .058
    save_assembly(body, "BusRequest", "bus_request.glb")


if __name__ == "__main__":
    build()
