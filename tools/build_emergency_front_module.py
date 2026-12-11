"""Build the low-profile front warning module shared by emergency vehicles."""
from pathlib import Path
import sys

import bpy

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_vehicles import clear_scene, cube, material, export_vehicle

clear_scene()
assembly = bpy.data.objects.new("Front warning module", None)
bpy.context.collection.objects.link(assembly)
housing = material("Warning module graphite", (.023, .033, .04), roughness=.56)
smoked = material("Warning module smoked lens", (.11, .16, .20), roughness=.24)
emitter = material("Warning module LED", (.03, .30, .98), roughness=.22, emission=2.3)

def part(name, location, size, finish, bevel):
    return cube(name, location, size, finish, bevel, assembly, bevel_segments=2)

part("Warning module housing", (0, -.006, 0), (.126, .020, .034), housing, .005)
part("Smoked warning lens", (0, -.017, 0), (.112, .006, .025), smoked, .002)
cells = [part("LED cell", (x, -.020, 0), (.012, .003, .013), emitter, .001)
         for x in (-.039, -.0234, -.0078, .0078, .0234, .039)]
bpy.ops.object.select_all(action="DESELECT")
for cell in cells:
    cell.select_set(True)
bpy.context.view_layer.objects.active = cells[0]
bpy.ops.object.join()
cells[0].name = "Warning emitters"
bpy.ops.object.select_all(action="SELECT")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/emergency_front_module.blend"))
export_vehicle(assembly, "emergency_front_module.glb")
