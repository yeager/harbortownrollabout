"""Build the Belos-inspired articulated winter tool carrier and its two implements."""
import math
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Euler, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v


v.clear_scene()
bpy.context.preferences.filepaths.save_version = 0
paint = v.material("Municipal amber enamel", (.92, .48, .029), .0, .39)
powder = v.material("Graphite powder coat", (.051, .067, .072), .12, .48)
rubber = v.material("Pneumatic tire rubber", (.024, .027, .028), 0, .89)
roof = v.material("Satin silver cab cap", (.46, .52, .55), .26, .44)
steel = v.material("Cast and rolled steel", (.19, .23, .24), .56, .48)
edge = v.material("Exposed blade steel", (.44, .47, .47), .68, .38)
chrome = v.material("Polished piston rods", (.63, .67, .69), .91, .21)
teal = v.material("Blue-green plow wear rail", (.039, .27, .30), .22, .58)
cloth = v.material("Driver seat vinyl", (.071, .095, .104), 0, .76)
glass = v.material("Neutral cab safety glazing", (.24, .39, .42), .07, .19)
glass.diffuse_color = (.24, .39, .42, .25)
next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .25
red = v.material("Red rear lenses", (.63, .023, .009), .04, .26)
amber = v.material("Amber beacon lens", (.96, .31, .018), .0, .26)
white = v.material("Clear work lamp optics", (.78, .85, .87), .14, .20)


def pivot(name, position, parent=None):
    item = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(item)
    item.location = position
    bpy.context.view_layer.update()
    if parent is not None:
        v.attach(item, parent)
    return item


def box(name, at, size, material, parent, bevel=.018):
    return v.cube(name, at, size, material, min(bevel, min(size) * .28), parent, bevel_segments=2)


def rod(name, start, end, radius, material, parent, segments=12):
    a, b = Vector(start), Vector(end)
    item = v.cylinder(name, (a + b) * .5, radius, (b - a).length,
                      material, False, segments, parent)
    item.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    return item


def finish_sheet_uv(item):
    bpy.ops.object.select_all(action="DESELECT")
    item.select_set(True)
    bpy.context.view_layer.objects.active = item
    for modifier in list(item.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.008)
    bpy.ops.object.mode_set(mode="OBJECT")


def plate(name, points, thickness, material, parent, bevel=.006):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(points, [], [tuple(range(len(points)))])
    mesh.update()
    item = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(item)
    mesh.materials.append(material)
    v.attach(item, parent)
    solid = item.modifiers.new("Sheet thickness", "SOLIDIFY")
    solid.thickness = thickness
    solid.offset = 0
    if bevel:
        rounding = item.modifiers.new("Broken panel edges", "BEVEL")
        rounding.width = min(bevel, thickness * .22)
        rounding.segments = 2
        item.modifiers.new("Panel normals", "WEIGHTED_NORMAL")
    finish_sheet_uv(item)
    return item


def tube(name, points, radius, material, parent, *, closed=False):
    inverse = parent.matrix_world.inverted()
    v.pipe(name, [inverse @ Vector(point) for point in points], radius, material, parent, closed=closed)


def pane(name, points, parent):
    tube(name + " rubber seal", points, .018, powder, parent, closed=True)
    plate(name, points, .007, glass, parent, 0)


def arch(name, x1, x2, axle_y, axle_z, parent):
    angles = [math.radians(15 + 150 * i / 12) for i in range(13)]
    rings = [[(x, axle_y + radius * math.cos(angle), axle_z + radius * math.sin(angle))
              for x, radius in [(x1, .446), (x2, .446), (x2, .509), (x1, .509)]]
             for angle in angles]
    part = v.profile_loft(name, rings, paint, parent, unwrap=True)
    part.matrix_parent_inverse = parent.matrix_world.inverted()
    return part


root = pivot("Winter tool carrier", (0, 0, 0))
front = pivot("FrontCabFrame", (0, 0, .43), root)
rear = pivot("Articulation", (0, 0, .43), root)
plow = pivot("PlowLift", (0, -1.42, .46), front)
bucket = pivot("RearBucket", (0, 1.66, .55), rear)
box("Front axle chassis", (0, -.81, .45), (1.14, 1.36, .26), powder, front)
box("Rear axle chassis", (0, .83, .46), (1.08, 1.36, .30), powder, rear)
box("Lower articulation yoke", (0, -.07, .35), (.29, .41, .15), steel, front)
box("Upper articulation yoke", (0, .07, .56), (.26, .40, .15), steel, rear)
rod("Articulation kingpin", (0, 0, .27), (0, 0, .68), .093, steel, front)
for side in (-1, 1):
    x = side * .25
    rod("Steering cylinder barrel", (x, .36, .49), (x, -.12, .49), .043, powder, rear)
    rod("Steering piston", (x, -.065, .49), (side * .34, -.34, .51), .021, chrome, rear)
    tube("Waist hydraulic hose", [(x, -.39, .63), (x, -.13, .68), (x, .12, .66), (x, .39, .60)],
           .016, rubber, front)

# The lower glazing follows the front wheel arch in the supplied photographs.
box("Cab floor", (0, -.79, .84), (1.14, 1.02, .10), powder, front)
box("Silver moulded roof", (0, -.70, 2.035), (1.27, 1.10, .105), roof, front, .048)
box("Headliner", (0, -.72, 1.974), (1.10, .96, .032), cloth, front)
for side in (-1, 1):
    x = side * .555
    pillar_front = [(x, -1.37, .82), (x, -1.39, 1.21),
                    (x, -1.31, 1.65), (x, -1.19, 1.99)]
    pillar_back = [(x, -.12, .66), (x, -.14, 1.20), (x, -.21, 1.98)]
    tube("Swept A-pillar", pillar_front, .034, paint, front)
    tube("Rear cab pillar", pillar_back, .038, paint, front)
    tube("Cab roof rail", [pillar_front[-1], pillar_back[-1]], .028, paint, front)
    sill = [(x, -.17, .72), (x, -.31, .75), (x, -.49, .88), (x, -.68, .99),
            (x, -.87, 1.01), (x, -1.04, .96), (x, -1.21, .87), (x, -1.33, .85)]
    tube("Wheel-hugging door sill", sill, .032, paint, front)
    pane("Full-height cab door", [pillar_front[0], pillar_front[1], pillar_front[2],
                                  pillar_front[3], pillar_back[-1], *sill], front)
    box("Door pull", (side * .574, -.24, 1.32), (.05, .145, .046), powder, front, .013)
    for z in (1.22, 1.73):
        box("External door hinge", (side * .567, -1.23, z), (.04, .105, .042), steel, front)
    box("Step bracket", (side * .558, -.24, .486), (.16, .21, .18), powder, front)
    box("Serrated boarding step", (side * .637, -.24, .40), (.20, .30, .047), steel, front)
    tube("Mirror arm", [(x, -1.19, 1.86), (side * .72, -1.29, 1.89),
                          (side * .775, -1.35, 1.85)], .019, powder, front)
    box("Mirror shell", (side * .78, -1.36, 1.76), (.119, .052, .207), powder, front, .028)
    box("Mirror glass", (side * .78, -1.328, 1.76), (.092, .014, .171), chrome, front)
    arch("Front wheel eyebrow", side * .49, side * .735, -.88, .398, front)
    arch("Rear wheel fender", side * .47, side * .759, .94, .398, rear)
    box("Front work lamp housing", (side * .51, -1.42, 1.276), (.154, .086, .14), powder, front, .031)
    rod("Round work lamp lens", (side * .51, -1.47, 1.276), (side * .51, -1.455, 1.276), .060, white, front, 20)
    box("Rear combination lamp surround", (side * .58, 1.53, .955), (.151, .076, .21), powder, rear)
    box("Rear red lens", (side * .58, 1.573, .989), (.104, .019, .096), red, rear)
    box("Rear turn lens", (side * .58, 1.573, .912), (.104, .019, .040), amber, rear)

pane("Upper windscreen", [(-.527, -1.389, 1.21), (.527, -1.389, 1.21),
                         (.527, -1.192, 1.983), (-.527, -1.192, 1.983)], front)
pane("Lower windscreen", [(-.527, -1.37, .832), (.527, -1.37, .832),
                         (.527, -1.389, 1.21), (-.527, -1.389, 1.21)], front)
pane("Cab rear glass", [(-.55, -.139, 1.19), (.55, -.139, 1.19),
                        (.55, -.211, 1.98), (-.55, -.211, 1.98)], front)
box("Rear cab lower panel", (0, -.15, .95), (1.13, .090, .48), paint, front)
triangle = [(0, -.154, 1.736), (-.143, -.135, 1.477), (.143, -.135, 1.477)]
plate("Slow vehicle reflector", triangle, .011, red, front)
inner = [(0, -.147, 1.681), (-.094, -.134, 1.51), (.094, -.134, 1.51)]
plate("Slow vehicle fluorescent centre", inner, .010, amber, front)
rod("Windscreen wiper arm", (.23, -1.398, 1.25), (-.12, -1.334, 1.50), .014, powder, front)
rod("Windscreen wiper blade", (-.29, -1.326, 1.54), (.06, -1.35, 1.45), .012, powder, front)
box("Suspension seat base", (0, -.54, .978), (.34, .35, .22), powder, front)
box("Driver cushion", (0, -.57, 1.13), (.45, .41, .105), cloth, front, .044)
backrest = box("Driver backrest", (0, -.36, 1.38), (.43, .124, .47), cloth, front, .044)
backrest.rotation_euler.x = -.12
box("Operator console", (0, -1.22, 1.15), (.48, .22, .25), powder, front)
rod("Wheel column", (0, -1.20, 1.18), (0, -1.025, 1.40), .040, powder, front)
wheel_center = Vector((0, -1.014, 1.425))
wheel_up = Vector((0, -.54, .84))
wheel_points = [wheel_center + Vector((1, 0, 0)) * (.146 * math.cos(i * math.tau / 32))
                + wheel_up * (.146 * math.sin(i * math.tau / 32)) for i in range(32)]
tube("Steering wheel rim", wheel_points, .017, rubber, front, closed=True)
for i in (0, 11, 21):
    rod("Steering wheel spoke", wheel_center, wheel_points[i], .014, powder, front)
rod("Hydraulic joystick", (.30, -.57, 1.17), (.30, -.62, 1.42), .017, powder, front)
box("Joystick grip", (.30, -.62, 1.43), (.043, .048, .064), rubber, front)
for x in (-.11, .13):
    box("Drive pedal", (x, -1.15, .899), (.083, .115, .027), rubber, front)
box("Beacon cradle", (0, -.70, 2.095), (.49, .22, .043), powder, front)
box("Low-profile amber beacon", (0, -.70, 2.139), (.43, .17, .056), amber, front, .024)

# Short rear engine bonnet above the open waist and arched side skins.
box("Rear engine bonnet", (0, .93, 1.035), (1.13, 1.18, .40), paint, rear, .082)
box("Engine hatch", (0, .93, 1.25), (1.01, 1.02, .052), roof, rear)
box("Rear cooling face", (0, 1.529, 1.118), (.86, .041, .23), powder, rear)
for side in (-1, 1):
    box("Lateral engine vent recess", (side * .565, .99, 1.113), (.026, .69, .16), powder, rear)
    for index in range(9):
        box("Recessed cooling louvre", (side * .582, .729 + index * .064, 1.116),
            (.017, .024, .109), steel, rear, .004)
    plate("Silver side graphic", [(side * .582, .46, .862), (side * .582, .55, 1.005),
                                   (side * .582, 1.46, 1.005), (side * .582, 1.45, .892)],
          .012, roof, rear)
for index in range(10):
    box("Rear grille bar", ((index - 4.5) * .078, 1.554, 1.127), (.024, .016, .156), steel, rear, .005)
tube("Exhaust stack", [(.42, .43, .92), (.42, .43, 1.83), (.42, .49, 1.975)], .029, chrome, rear)
rod("Exhaust heat shield", (.42, .43, 1.30), (.42, .43, 1.72), .051, steel, rear)
for height in (1.305, 1.715):
    rod("Heat shield spacing collar", (.42, .43, height - .009),
        (.42, .43, height + .009), .053, powder, rear)
box("Rear equipment crossmember", (0, 1.571, .52), (1.28, .23, .23), powder, rear)

for axle_name, y, frame in [("Front", -.88, front), ("Rear", .94, rear)]:
    for side in (-1, 1):
        x, z = side * .611, .390
        wheel = pivot("Wheel_" + axle_name + ("Left" if side < 0 else "Right"), (x, y, z), frame)
        profile = [(-.160, .265), (-.180, .337), (-.162, .377), (-.116, .387),
                   (.116, .387), (.162, .377), (.180, .337), (.160, .265)]
        rings = [[(x + width, y + radius * math.cos(i * math.tau / 32), z + radius * math.sin(i * math.tau / 32))
                  for i in range(32)] for width, radius in profile]
        tire = v.profile_loft("Rounded industrial tire", rings + [rings[0]], rubber, wheel, False, unwrap=True)
        tire.matrix_parent_inverse = wheel.matrix_world.inverted()
        tire_geometry = bmesh.new()
        tire_geometry.from_mesh(tire.data)
        bmesh.ops.remove_doubles(tire_geometry, verts=list(tire_geometry.verts), dist=.00001)
        tire_geometry.to_mesh(tire.data)
        tire_geometry.free()
        tread_mesh = bpy.data.meshes.new("Directional tire tread")
        tread = bmesh.new()
        for index in range(18):
            angle = index * math.tau / 18
            for half in (-1, 1):
                phase = angle + half * .057
                centre = Vector((x + half * .075, y + .381 * math.cos(phase), z + .381 * math.sin(phase)))
                rotation = Euler((phase, 0, half * .33)).to_matrix()
                for vertex in bmesh.ops.create_cube(tread, size=1.0)["verts"]:
                    scaled = Vector((vertex.co.x * .151, vertex.co.y * .018, vertex.co.z * .059))
                    vertex.co = centre + rotation @ scaled
        tread.to_mesh(tread_mesh)
        tread.free()
        tread_object = bpy.data.objects.new("Directional tire tread", tread_mesh)
        bpy.context.collection.objects.link(tread_object)
        tread_mesh.materials.append(rubber)
        v.attach(tread_object, wheel)
        bevel = tread_object.modifiers.new("Rounded lug corners", "BEVEL")
        bevel.width, bevel.segments = .004, 2
        finish_sheet_uv(tread_object)
        rim = roof if axle_name == "Rear" else powder
        v.cylinder("Pressed wheel rim", (x, y, z), .272, .321, rim, True, 32, wheel)
        v.cylinder("Inset hub", (x + side * .174, y, z), .122, .06, steel, True, 20, wheel)
        for bolt in range(6):
            angle = bolt * math.tau / 6
            v.cylinder("Wheel nut", (x + side * .165, y + .151 * math.cos(angle), z + .151 * math.sin(angle)),
                       .023, .030, powder, True, 6, wheel)

# Quick coupling and rolled V mouldboards. Both wings retain their hinge centres.
for side in (-1, 1):
    rod("Plow carrier arm", (side * .30, -1.32, .48), (side * .23, -1.93, .344), .073, powder, plow)
    rod("Lift cylinder barrel", (side * .20, -1.35, .68), (side * .21, -1.63, .50), .041, steel, front)
    rod("Lift cylinder rod", (side * .21, -1.60, .52), (side * .23, -1.90, .37), .023, chrome, plow)
    rod("Bucket linkage arm", (side * .25, 1.46, .57), (side * .29, 1.95, .44), .066, powder, rear)
    rod("Bucket tilt cylinder", (side * .31, 1.51, .76), (side * .31, 1.98, .60), .040, chrome, rear)
box("Plow quick coupler", (0, -1.90, .364), (.59, .15, .21), steel, plow)
rod("V-plow central hinge", (0, -2.37, .153), (0, -2.37, .71), .051, steel, plow)
for side in (-1, 1):
    wing = pivot("PlowWingLeft" if side < 0 else "PlowWingRight", (0, -2.37, .36), plow)
    section = [(-.019, .085), (.095, .18), (.14, .35), (.099, .54), (-.005, .675),
               (.033, .685), (.132, .56), (.175, .35), (.125, .17), (.016, .077)]
    rings = [[(side * x, -2.43 + x * .39 + offset, z + x * .038)
              for offset, z in section] for x in (.035, .43, .83, 1.112)]
    mouldboard = v.profile_loft("Rolled plow mouldboard", rings, powder, wing, unwrap=True)
    mouldboard.matrix_parent_inverse = wing.matrix_world.inverted()
    points = [(side * x, -2.441 + x * .39, z + x * .038)
              for x, z in ((.035, .046), (1.112, .046), (1.112, .153), (.035, .153))]
    plate("Bolt-on steel cutting edge", points, .035, edge, wing)
    rod("Blue plow wear rail", (side * .05, -2.390, .159), (side * 1.10, -1.979, .201), .024, teal, wing)
    for x in (.28, .60, .91):
        box("Plow stiffener bracket", (side * x, -2.213 + x * .39, .323),
            (.073, .16, .33), steel, wing)
    rod("Blade corner marker", (side * 1.09, -1.99, .66), (side * 1.09, -1.99, .95), .014, powder, wing)
    box("Reflective corner marker", (side * 1.09, -1.99, .962), (.049, .045, .048), red, wing)

bucket_shell = [(1.89, .83), (1.93, .51), (2.12, .25), (2.59, .19), (2.66, .19),
                (2.65, .225), (2.13, .296), (1.97, .54), (1.93, .83)]
shell = v.profile_loft("Open rear bucket shell", [[(x, y, z) for y, z in bucket_shell] for x in (-.67, .67)],
                       steel, bucket, unwrap=True)
shell.matrix_parent_inverse = bucket.matrix_world.inverted()
for polygon in shell.data.polygons:
    if len(polygon.vertices) > 4:
        polygon.use_smooth = False
for side in (-1, 1):
    plate("Bucket side cheek", [(side * .687, y, z) for y, z in
          [(1.90, .83), (2.23, .76), (2.64, .236), (2.12, .26), (1.93, .50)]], .046, steel, bucket)
box("Bucket cutting edge", (0, 2.638, .216), (1.38, .092, .044), edge, bucket)
for x in (-.46, -.23, 0, .23, .46):
    box("Bucket floor wear bar", (x, 2.36, .232), (.066, .40, .032), edge, bucket)

v.export_vehicle(root, "winter_tool_carrier.glb")
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR) / "winter_tool_carrier.blend"), compress=True)
