"""Build the Harbor Town turntable ladder truck in its road configuration."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (
    BLACK, BLUE_LAMP, DARK, GLASS, HEADLAMP, METAL, PAINT_RED, PAINT_YELLOW,
    RUBBER, TAIL_LAMP, bpy, clear_scene, cube, cylinder, export_vehicle, text_obj,
)
from mathutils import Vector


def build():
    clear_scene()
    root = bpy.data.objects.new("Harbor Town ladder truck", None)
    bpy.context.collection.objects.link(root)

    def part(name, pos, size, finish, bevel=.035):
        return cube(name, pos, size, finish, bevel, root, bevel_segments=2)

    def beam(name, start, end, width, finish=METAL):
        a, b = Vector(start), Vector(end)
        bar = part(name, (a + b) / 2, (width, width, (b - a).length), finish, 0)
        bar.rotation_euler = (b - a).to_track_quat('Z', 'Y').to_euler()

    part("Chassis frame", (0, .08, .71), (1.75, 7.25, .34), DARK)
    part("Cab lower shell", (0, -2.63, 1.42), (2.36, 2.32, .85), PAINT_RED, .16)
    part("Cab roof", (0, -2.53, 2.75), (2.33, 2.18, .19), PAINT_RED, .09)
    part("Cab rear wall", (0, -1.53, 2.23), (2.3, .19, .98), PAINT_RED)
    part("Windscreen", (0, -3.64, 2.28), (2.18, .12, .71), GLASS, .07)
    part("Front grille", (0, -3.81, 1.34), (1.52, .1, .48), BLACK, .06)
    for z in (1.2, 1.34, 1.48):
        part("Grille slat", (0, -3.87, z), (1.45, .045, .035), DARK)
    part("Front bumper", (0, -3.79, .93), (2.36, .28, .27), PAINT_RED, .07)
    part("Equipment deck", (0, 1.21, 1.64), (2.37, 5.22, .23), METAL)
    part("Rear apron", (0, 3.73, 1.3), (2.34, .27, .7), PAINT_RED)
    for side in (-1, 1):
        x = side * 1.17
        part("Cab side glazing", (x, -2.64, 2.28), (.075, 1.87, .64), GLASS)
        for y in (-3.61, -2.47, -1.67):
            part("Cab pillar", (x, y, 2.29), (.1, .105, .83), PAINT_RED)
        part("Mirror arm", (side * 1.28, -3.46, 2.12), (.32, .08, .08), DARK)
        part("Mirror", (side * 1.43, -3.46, 2.30), (.12, .21, .36), DARK)
        part("Reflective cab stripe", (x, -2.58, 1.71), (.045, 2.05, .10), PAINT_YELLOW)
        part("Headlight", (side * .93, -3.80, 1.18), (.33, .12, .19), HEADLAMP)
        part("Roof blue light", (side * .83, -3.35, 2.88), (.51, .23, .11), BLUE_LAMP)
        part("Tail light", (side * .94, 3.89, 1.12), (.36, .07, .13), TAIL_LAMP)
        part("Deck reflective stripe", (x, 1.20, 1.57), (.055, 5.10, .095), PAINT_YELLOW)
        for y, width in ((-.54, 1.15), (.60, .94), (3.31, .61)):
            part("Locker surround", (side * .93, y, 1.28), (.47, width, .64), PAINT_RED)
            part("Aluminium locker shutter", (x, y, 1.28), (.045, width - .10, .53), METAL)
            part("Locker handle", (side * 1.203, y, 1.08), (.045, .23, .045), DARK)
        for y in (-1.03, 3.38):
            part("Stowed outrigger jack", (side * 1.02, y, .94), (.29, .24, .57), PAINT_RED)
            part("Outrigger foot", (side * 1.03, y, .64), (.33, .29, .065), DARK)
        for y in (-2.58, 1.62, 2.69):
            cylinder("Road tire", (side * 1.01, y, .49), .49, .30, RUBBER, root=root, vertices=24)
            cylinder("Wheel rim", (side * 1.17, y, .49), .30, .055, METAL, root=root, vertices=24)
            cylinder("Wheel hub", (side * 1.21, y, .49), .13, .07, DARK, root=root, vertices=16)

    cylinder("Slew ring", (0, 2.48, 1.85), .80, .23, DARK, axis_x=False, root=root)
    part("Turntable housing", (0, 2.62, 2.07), (1.66, 1.56, .29), PAINT_RED)
    for side in (-1, 1):
        x = side * .51
        part("Ladder pivot cheek", (x, 2.72, 2.50), (.20, .72, .88), PAINT_RED, .075)
        beam("Lift ram", (x, 1.92, 2.13), (x, .55, 2.98), .12)
        for z in (3.0, 3.42):
            beam("Main ladder chord", (x, -3.35, z), (x, 2.92, z), .075)
        for i in range(12):
            y = -3.35 + i * .52
            beam("Ladder web", (x, y, 3.0), (x, y + .26, 3.42), .047)
            beam("Ladder web", (x, y + .26, 3.42), (x, y + .52, 3.0), .047)
        beam("Nested ladder rail", (side * .37, -3.42, 3.19), (side * .37, 2.69, 3.19), .075)
    for i in range(20):
        y = -3.3 + i * .31
        beam("Ladder rung", (-.51, y, 3.05), (.51, y, 3.05), .047)

    part("Rescue basket floor", (0, -3.79, 3.03), (1.77, .89, .12), METAL)
    part("Rescue basket front panel", (0, -4.23, 3.23), (1.77, .075, .39), METAL)
    for side in (-1, 1):
        x = side * .86
        for y in (-4.22, -3.38):
            beam("Basket upright", (x, y, 3.05), (x, y, 3.65), .055)
        beam("Basket side rail", (x, -4.23, 3.65), (x, -3.38, 3.65), .055)
        part("Basket reflector", (side * .77, -4.277, 3.23), (.13, .025, .35), PAINT_RED)
    beam("Basket front guardrail", (-.86, -4.23, 3.65), (.86, -4.23, 3.65), .055)
    text_obj("Unit designation", "112", (-.20, -4.28, 3.18), .18, DARK, root=root)
    export_vehicle(root, "ladder_truck.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(
        filepath=str(Path(__file__).resolve().parents[1] / "source_blender/ladder_truck.blend")
    )


if __name__ == "__main__":
    build()
