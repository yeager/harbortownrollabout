"""Build the detachable open-top body for the game's hooklift truck, in metres."""
import sys
from pathlib import Path

import bpy
from mathutils import Matrix

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body

ROOT = Path(__file__).resolve().parents[1]
LENGTH = 6.10
WIDTH = 2.45


def build():
    v.clear_scene()
    body = bpy.data.objects.new("Detachable hooklift container", None)
    bpy.context.collection.objects.link(body)
    blue = v.material("Container blue enamel", (.026, .165, .36), .12, .38)
    frame = v.material("Container dark blue frame", (.017, .080, .148), .20, .43)
    floor = v.material("Unpainted container floor", (.095, .116, .126), .45, .54)
    steel = v.material("Machined pins and latch steel", (.32, .37, .40), .79, .29)
    reflector = v.material("Warm yellow reflector", (.95, .53, .028), .06, .23)

    def box(name, at, size, material, bevel=.015, parent=body):
        item = v.cube(name, at, size, material, bevel, parent, bevel_segments=2)
        item.matrix_parent_inverse = Matrix.Identity(4)
        return item

    def pin(name, at, radius, length, material=steel, horizontal=True, parent=body):
        item = v.cylinder(name, at, radius, length, material, axis_x=horizontal,
                          vertices=20, root=parent)
        item.matrix_parent_inverse = Matrix.Identity(4)
        return item

    box("Steel floor", (0, 0, .246), (2.34, 6.01, .09), floor)
    for side in (-1, 1):
        box("Floor runner", (side * .52, -.02, .116), (.135, 5.88, .172), frame)
        box("Lower side rail", (side * 1.17, 0, .32), (.12, LENGTH, .205), frame)
        box("Pressed side panel", (side * 1.162, 0, 1.23), (.065, 5.94, 1.69), blue)
        box("Top box rail", (side * 1.158, 0, 2.125), (.135, LENGTH, .10), frame)
        for index in range(8):
            y = -2.63 + index * .75
            box("Pressed side stiffener", (side * 1.223, y, 1.25), (.084, .14, 1.61), blue, .012)
        for y in (-2.67, 2.62):
            box("Side reflector", (side * (WIDTH * .5 + .009), y, .35), (.013, .12, .062), reflector, .004)
        for y in (-2.986, 2.986):
            box("Corner post", (side * 1.137, y, 1.26), (.163, .108, 1.74), frame)
        pin("Ground roller", (side * .58, 2.88, .107), .107, .25, frame)
        pin("Ground roller axle", (side * .58, 2.88, .107), .041, .315)
        box("Roller hanger", (side * .52, 2.88, .177), (.082, .235, .09), frame)

    for index in range(7):
        box("Floor crossmember", (0, -2.56 + index * .85, .167), (2.24, .12, .105), frame)
    box("Front bulkhead", (0, -2.98, 1.258), (2.135, .074, 1.77), blue)
    box("Front top rail", (0, -2.985, 2.125), (2.25, .143, .10), frame)
    box("Rear threshold", (0, 2.956, .308), (2.26, .15, .16), frame)
    for side in (-1, 1):
        box("Hook tower upright", (side * .34, -3.023, .99), (.142, .152, 1.36), frame)
        box("Hook tower cheek", (side * .31, -3.129, 1.526), (.074, .174, .215), frame)
    pin("Hook pickup bar", (0, -3.19, 1.527), .042, .683)

    for side in (-1, 1):
        hinge = bpy.data.objects.new("Left door pivot" if side < 0 else "Right door pivot", None)
        bpy.context.collection.objects.link(hinge)
        hinge.parent = body
        hinge.location = (side * 1.06, 3.018, 0)
        panel_x = -side * .524
        box("Rear door skin", (panel_x, .004, 1.246), (1.037, .065, 1.70), blue, parent=hinge)
        for z in (.444, 1.235, 2.044):
            box("Rear door stiffener", (panel_x, .04, z), (1.035, .066, .098), frame, parent=hinge)
        for z in (.57, 1.28, 1.93):
            box("Hinge leaf", (side * .045, .046, z), (.176, .042, .10), frame, parent=hinge)
            pin("Rear hinge barrel", (0, .074, z), .035, .148, horizontal=False, parent=hinge)
        pin("Vertical latch rod", (-side * .89, .106, 1.25), .024, 1.55,
            horizontal=False, parent=hinge)
        box("Latch handle", (-side * .80, .109, .94), (.234, .035, .041), steel, parent=hinge)
        for z in (.55, 1.67):
            box("Latch rod keeper", (-side * .89, .079, z), (.082, .08, .066), frame, parent=hinge)

    for item in body.children_recursive:
        if item.type == "MESH":
            unwrap_body(item)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender" / "hooklift_container.blend"))
    v.export_vehicle(body, "hooklift_container.glb")


if __name__ == "__main__":
    build()
