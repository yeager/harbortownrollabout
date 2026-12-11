"""Build the shared roof warning bar. Blender coordinates use Z up."""
from pathlib import Path
import sys

import bpy

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_vehicles import cube, material, export_vehicle

bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
assembly = bpy.data.objects.new("Roof warning bar", None)
bpy.context.collection.objects.link(assembly)

rubber = material("Black mounting rubber", (.024, .031, .036), roughness=.76)
aluminum = material("Satin ribbed aluminum", (.50, .56, .61), metallic=.55, roughness=.36)
blue = material("Cobalt polycarbonate", (.025, .107, .47), metallic=.12, roughness=.21)
white = material("White centre diffuser", (.83, .91, .94), metallic=.12, roughness=.25)
led = material("Blue LED emitter", (.06, .36, 1.0), metallic=.1, roughness=.22, emission=2.8)

def part(name, location, size, finish, bevel):
    return cube(name, location, size, finish, bevel, assembly, bevel_segments=2)

def merge(parts, name):
    bpy.ops.object.select_all(action="DESELECT")
    for item in parts:
        item.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    parts[0].name = name

part("Lower gasket", (0, 0, .009), (1.468, .235, .018), rubber, .007)
part("Internal chassis", (0, 0, .041), (1.395, .184, .055), rubber, .010)
part("Silver upper extrusion", (0, 0, .072), (1.365, .217, .020), aluminum, .009)
ribs = [part("Rib", (0, row * .008, .082), (1.31, .004, .003), aluminum, .001)
        for row in range(-12, 13)]
merge(ribs, "Aluminum extrusion ribs")
for side in (-1, 1):
    part("Mounting saddle", (side * .49, 0, -.024), (.122, .16, .052), rubber, .012)
    part("Tapered blue end cap", (side * .705, 0, .043), (.119, .216, .071), blue, .027)
    emitters = []
    for face in (-1, 1):
        part("White centre module", (side * .088, face * .108, .042),
             (.168, .043, .056), white, .008)
        for index in range(3):
            x = side * (.253 + index * .157)
            part("Blue lens segment", (x, face * .108, .043), (.151, .043, .056), blue, .009)
            for offset in (-.039, 0, .039):
                emitters.append(part("LED", (x + offset, face * .130, .043),
                                     (.025, .004, .023), led, .0015))
        emitters.append(part("Corner LED", (side * .765, face * .039, .043),
                             (.005, .039, .023), led, .002))
    merge(emitters, "FlashBlueRoofBar" if side < 0 else "FlashRedRoofBar")

bpy.ops.object.select_all(action="SELECT")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/emergency_roof_bar.blend"))
# Batch only the delivered mesh so individual lens modules stay editable in Blender.
for finish, name in [(rubber, "Chassis and mounting saddles"),
                     (aluminum, "Ribbed silver cover"),
                     (blue, "Blue lens segments"),
                     (white, "White centre modules")]:
    merge([item for item in assembly.children if item.data.materials[0] == finish], name)
export_vehicle(assembly, "emergency_roof_bar.glb")
