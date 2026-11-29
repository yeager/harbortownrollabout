"""Build a three-axle tipper with a rear-hinged steel body."""
import sys
from mathutils import Matrix
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (
    BLACK, DARK, HEADLAMP, METAL, RUBBER, TAIL_LAMP,
    bpy, clear_scene, cube, cylinder, export_vehicle, material,
)


def build():
    clear_scene()
    root = bpy.data.objects.new("Harbor Town tipper", None)
    bpy.context.collection.objects.link(root)
    paint = material("Petrol blue cab enamel", (.027, .22, .28), .32, .27)
    steel = material("Dark blue formed steel", (.044, .14, .17), .48, .39)
    glazing = material("Grey blue laminated cab glazing", (.18, .32, .36), .02, .17)
    glazing.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].default_value = .46
    amber = material("Amber warning lens", (.94, .37, .035), .12, .24)

    def part(name, pos, size, finish, bevel=.035, parent=root):
        mesh = cube(name, pos, size, finish, bevel, parent, bevel_segments=2)
        mesh.matrix_parent_inverse = Matrix.Identity(4)
        return mesh

    def round_part(name, pos, radius, depth, finish, parent, *, axis_x=True, vertices=28):
        mesh = cylinder(name, pos, radius, depth, finish, axis_x=axis_x, root=parent, vertices=vertices)
        mesh.matrix_parent_inverse = Matrix.Identity(4)
        return mesh

    for side in (-1, 1):
        part("Chassis longitudinal rail", (side * .55, .16, .80), (.20, 7.50, .32), DARK)
    part("Cab pressed lower shell", (0, -2.84, 1.55), (2.36, 2.24, 1.03), paint, .16)
    part("Cab roof fairing", (0, -2.74, 3.15), (2.28, 2.05, .30), paint, .13)
    part("Dashboard upper pad", (0, -3.56, 2.10), (2.13, .55, .12), DARK)
    for side in (-1, 1):
        part("Cab seat back", (side * .56, -2.47, 2.35), (.48, .17, .65), DARK, .07)
    part("Cab rear steel panel", (0, -1.83, 2.51), (2.31, .20, 1.33), paint)
    windscreen = part("Wide windscreen", (0, -3.86, 2.57), (2.10, .095, .85), glazing, .044)
    windscreen.rotation_euler.x = -.10
    part("Cab sun visor", (0, -3.86, 3.04), (2.23, .33, .10), DARK)
    part("Front bumper", (0, -3.96, .85), (2.38, .28, .28), paint, .076)
    part("Recessed grille", (0, -3.97, 1.50), (1.53, .11, .78), BLACK, .084)
    for height in (1.22, 1.35, 1.48, 1.61, 1.74):
        part("Grille bar", (0, -4.03, height), (1.35, .04, .043), METAL)
    part("Rear crossmember", (0, 3.93, .70), (2.34, .24, .25), DARK)
    for side in (-1, 1):
        x = side * 1.15
        part("Door window", (x, -2.89, 2.56), (.070, 1.77, .82), glazing)
        for y in (-3.76, -2.38, -1.92):
            part("Door window pillar", (x, y, 2.58), (.12, .11, 1.02), paint)
        part("Silver door stripe", (x, -2.78, 1.87), (.082, 1.92, .091), METAL)
        part("Door handle", (side * 1.19, -2.10, 1.97), (.073, .25, .055), DARK)
        part("Mirror bracket", (side * 1.30, -3.68, 2.38), (.36, .09, .09), DARK)
        part("Mirror housing", (side * 1.46, -3.68, 2.43), (.18, .22, .46), DARK)
        part("Projector headlight", (side * .97, -3.97, 1.19), (.30, .09, .34), HEADLAMP)
        part("Front amber indicator", (side * .97, -4.021, .975), (.25, .036, .068), amber, .014)
        part("Amber roof beacon", (side * .87, -3.14, 3.33), (.24, .19, .15), amber)
        part("Rear combination housing", (side * .94, 4.058, .72), (.46, .09, .21), DARK)
        part("Rear brake lens", (side * .98, 4.116, .72), (.21, .04, .14), TAIL_LAMP)
        part("Reversing lens", (side * .80, 4.116, .72), (.11, .04, .14), METAL)
        part("Rear indicator lens", (side * 1.13, 4.116, .72), (.082, .04, .14), amber, .013)
        for height in (.67, .86):
            part("Cab access step", (side * .99, -1.94, height), (.45, .63, .11), METAL)
        part("Side underrun guard", (side * 1.11, -.58, .70), (.14, 1.85, .35), METAL)
        for axle in (-2.77, 1.74, 2.96):
            hub = bpy.data.objects.new("Wheel", None)
            bpy.context.collection.objects.link(hub)
            hub.parent = root
            hub.location = (side * 1.02, axle, .51)
            round_part("Däck", (0, 0, 0), .51, .33, RUBBER, hub)
            round_part("Centre cap", (side * .172, 0, 0), .32, .049, METAL, hub)
            round_part("Wheel hub", (side * .207, 0, 0), .135, .080, paint, hub, vertices=16)

    bed = bpy.data.objects.new("TipBed", None)
    bpy.context.collection.objects.link(bed)
    bed.parent = root
    bed.location = (0, 3.80, 1.17)
    part("Abrasion resistant floor", (0, -2.60, .16), (2.31, 5.35, .19), DARK, parent=bed)
    part("Sloped cab guard bulkhead", (0, -5.25, .87), (2.39, .18, 1.46), steel, parent=bed)
    gate = bpy.data.objects.new("TipGate", None)
    bpy.context.collection.objects.link(gate)
    gate.parent = bed
    gate.location = (0, .06, 1.13)
    part("Tailgate", (0, 0, -.47), (2.36, .15, .96), steel, parent=gate)
    for side in (-1, 1):
        x = side * 1.14
        part("Formed steel side", (x, -2.59, .68), (.12, 5.32, .94), steel, parent=bed)
        part("Upper side rail", (x, -2.59, 1.16), (.20, 5.40, .15), paint, parent=bed)
        part("Lower girder", (x, -2.59, .35), (.20, 5.35, .19), steel, parent=bed)
        part("Side reflective strip", (side * 1.245, -2.57, .42), (.023, 5.04, .044), METAL, .009, bed)
        for y in (-4.80, -3.36, -1.91, -.44):
            part("Side panel reinforcing rib", (side * 1.205, y, .71), (.086, .128, .72), steel, parent=bed)
    ram = bpy.data.objects.new("TipRam", None)
    bpy.context.collection.objects.link(ram)
    ram.parent = root
    ram.location = (0, -.65, .81)
    round_part("Hydraulic barrel", (0, 0, .28), .145, .56, DARK, ram, axis_x=False, vertices=20)
    round_part("Chromed piston", (0, 0, .76), .080, .78, METAL, ram, axis_x=False, vertices=20)

    export_vehicle(root, "tipper.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(__file__).resolve().parents[1] / "source_blender/tipper.blend"))


if __name__ == "__main__":
    build()
