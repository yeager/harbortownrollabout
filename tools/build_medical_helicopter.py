"""Create Harbor Town's yellow and teal ambulance helicopter and articulated rotors."""

import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import SOURCE_DIR, clear_scene, cube, cylinder, export_vehicle, material, pipe, profile_loft, text_obj


def pivot(name, parent=None, position=(0, 0, 0)):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    node.location = position
    return node


def shell(name, stations, finishes, paint, parent):
    sides = 48
    points = []
    for y, width, center, height in stations:
        for index in range(sides):
            angle = math.tau * index / sides
            points.append((width * math.cos(angle), y, center + height * math.sin(angle)))
    faces = []
    colors = []
    for row in range(len(stations) - 1):
        for index in range(sides):
            following = (index + 1) % sides
            faces.append((row * sides + index, (row + 1) * sides + index,
                          (row + 1) * sides + following, row * sides + following))
            colors.append(paint(row, index, math.sin(math.tau * (index + .5) / sides)))
    faces.extend((tuple(range(sides)), tuple(reversed(range(len(points) - sides, len(points))))))
    colors.extend((0, 0))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(points, [], faces)
    mesh.update()
    for finish in finishes:
        mesh.materials.append(finish)
    for polygon, color in zip(mesh.polygons, colors):
        polygon.material_index = color
        polygon.use_smooth = True
    node = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    return node


clear_scene()
root = pivot("Ambulance Helicopter")
yellow = material("Rescue yellow", (.88, .89, .035), .12, .31)
teal = material("Medical teal", (.013, .23, .19), .27, .3)
dark = material("Composite and rubber", (.019, .024, .030), .26, .36)
glass = material("Blue-black cockpit glazing", (.024, .067, .098), .55, .14)
white = material("White blade markings", (.8, .83, .79), .1, .45)
metal = material("Rotor metal", (.29, .34, .36), .73, .3)
blue = material("Medical emblem blue", (.024, .13, .39), .24, .25)
red_lamp = material("Port navigation red", (.94, .02, .025), .08, .28, 3.0)
green_lamp = material("Starboard navigation green", (.025, .82, .20), .08, .28, 3.0)
white_lamp = material("Landing lamp", (.94, .95, .89), .12, .24, 2.0)

fuselage = [
    (-3.47, .08, 1.20, .08), (-3.28, .48, 1.29, .38), (-3.03, .73, 1.39, .65),
    (-2.73, .92, 1.45, .84), (-2.42, 1.03, 1.51, .99), (-2.11, 1.10, 1.56, 1.06),
    (-1.83, 1.145, 1.57, 1.09), (-1.76, 1.15, 1.57, 1.09), (-1.43, 1.17, 1.57, 1.10),
    (-1.08, 1.18, 1.57, 1.1), (-.75, 1.18, 1.58, 1.1), (-.67, 1.18, 1.58, 1.1),
    (-.34, 1.18, 1.58, 1.10), (0, 1.16, 1.58, 1.10), (.33, 1.14, 1.58, 1.09),
    (.40, 1.14, 1.58, 1.09), (.72, 1.10, 1.59, 1.06), (1.04, 1.05, 1.60, 1.01),
    (1.35, .96, 1.62, .90), (1.65, .83, 1.65, .76), (1.92, .65, 1.70, .58),
    (2.28, .43, 1.79, .39), (2.54, .33, 1.86, .29),
]


glass_start, glass_end = 1, 6
port_edge, starboard_edge = 1, 23


def cabin_paint(row, index, height):
    if glass_start <= row < glass_end and port_edge <= index < starboard_edge:
        return 2
    if 7 <= row <= 17 and .09 < height < .61:
        return 3 if row in (10, 14) else 2
    if 17 <= row <= 20 and height > -.24:
        return 1
    return 0


cabin = shell("Glazed ambulance fuselage", fuselage, [yellow, teal, glass, dark], cabin_paint, root)


# Project the checker pattern independently of the fuselage's modeling stations.
for side in (-1, 1):
    points, faces = [], []
    resolution = 12
    for column in range(10):
        for row in range(2):
            if (column + row) % 2:
                continue
            for vertical in range(resolution + 1):
                z = .79 + .194 * (row + vertical / resolution)
                for longitudinal in range(resolution + 1):
                    y = -2.46 + .37 * (column + longitudinal / resolution)
                    hit, contact, _, _ = cabin.ray_cast((side * 2, y, z), (-side, 0, 0))
                    if not hit:
                        raise ValueError("Checker markings must follow the fuselage")
                    points.append((contact.x + side * .005, y, z))
                    if longitudinal and vertical:
                        end = len(points) - 1
                        face = (end - resolution - 2, end - resolution - 1, end, end - 1)
                        faces.append(face if side > 0 else face[::-1])
    mesh = bpy.data.meshes.new("Projected checker markings")
    mesh.from_pydata(points, [], faces)
    mesh.materials.append(teal)
    markings = bpy.data.objects.new("Lower fuselage checker markings", mesh)
    bpy.context.collection.objects.link(markings)
    markings.parent = root


def front_glass_point(x, z, clearance):
    hit, contact, normal, _ = cabin.ray_cast((x, -4, z), (0, 1, 0))
    if not hit:
        raise ValueError("Windshield detail must follow the fuselage")
    return contact + normal * clearance


# Use the same station and segment bounds as the cockpit glass material.
seal_path = (
    [(glass_start, segment) for segment in range(port_edge, starboard_edge + 1)]
    + [(station, starboard_edge) for station in range(glass_start + 1, glass_end)]
    + [(glass_end, segment) for segment in range(starboard_edge, port_edge - 1, -1)]
    + [(station, port_edge) for station in range(glass_end - 1, glass_start - 1, -1)]
)
pipe("Cockpit windshield perimeter seal", [
    cabin.data.vertices[station * 48 + segment].co
    for station, segment in seal_path
], .015, dark, root)
pipe("Cockpit windshield center seal", [
    cabin.data.vertices[station * 48 + 12].co
    for station in range(glass_start, glass_end + 1)
], .013, dark, root)

for side in (-1, 1):
    mount = front_glass_point(side * .33, 1.61, .020)
    spindle = cylinder("Cockpit wiper spindle", mount, .033, .032, dark,
                       False, 20, root)
    spindle.rotation_euler.x = math.radians(58)
    blade = [front_glass_point(side * x, z, .013) for x, z in
             ((.22, 1.725), (.36, 1.735), (.49, 1.746), (.63, 1.755), (.76, 1.769))]
    rail = [front_glass_point(side * x, z, .026) for x, z in
            ((.22, 1.731), (.36, 1.742), (.49, 1.753), (.63, 1.762), (.76, 1.775))]
    pipe("Cockpit wiper rubber blade", blade, .008, dark, root)
    pipe("Cockpit wiper blade frame", rail, .006, metal, root)
    elbow = front_glass_point(side * .38, 1.708, .045)
    pipe("Cockpit wiper arm", [mount, elbow, rail[2]], .010, dark, root)

shell("Tail boom", [(1.92, .52, 1.78, .40), (2.62, .38, 1.88, .30),
                    (4.05, .24, 2.02, .20), (4.89, .14, 2.10, .15)],
      [yellow, teal], lambda row, index, height: int(height > .51), root)
fairing = shell("Turbine fairing", [(-1.6, .11, 2.48, .11), (-1.17, .49, 2.64, .22),
                          (-.35, .65, 2.76, .27), (.82, .64, 2.75, .25),
                          (1.48, .52, 2.59, .23), (1.84, .25, 2.35, .14)],
      [teal, yellow], lambda row, index, height: int(row >= 3), root)
for side in (-1, 1):
    def intake_outline(width, height, offset):
        points = []
        for step in range(48):
            angle = math.tau * step / 48
            c, sn = math.cos(angle), math.sin(angle)
            y = -.85 + width * math.copysign(abs(c)**.58, c)
            z = 2.705 + height * math.copysign(abs(sn)**.58, sn)
            hit, contact, _, _ = fairing.ray_cast((side * 2, y, z), (-side, 0, 0))
            if not hit:
                raise ValueError("Turbine intake must meet the fairing")
            points.append((contact.x + side * offset, y, z))
        return points

    profile_loft("Turbine intake surround", [
        intake_outline(w, h, d) for w, h, d in
        ((.232, .102, -.008), (.230, .100, .022), (.196, .072, .031),
         (.180, .059, .013))
    ], metal, root, close_ends=False)
    profile_loft("Recessed turbine intake", [
        intake_outline(.189, .066, -.002), intake_outline(.189, .066, .012),
        intake_outline(.10, .035, .012), intake_outline(.002, .002, .012),
    ], dark, root)
    for slot in range(-3, 4):
        y = -.85 + slot * .047
        louver = []
        for z in (2.653, 2.680, 2.714, 2.755):
            hit, contact, _, _ = fairing.ray_cast((side * 2, y, z), (-side, 0, 0))
            if not hit:
                raise ValueError("Intake louver must meet the fairing")
            louver.append((contact.x + side * .020, y, z))
        pipe("Turbine intake louver", louver, .005, metal, root)

exhaust_metal = material("Heat-stained exhaust alloy", (.24, .20, .17), .70, .38)
for side in (-1, 1):
    # The oval outlet sweeps outward as it exits the aft turbine cowling.
    def exhaust_ring(y, x, z, width, height):
        return [(side * (x + width * math.cos(angle)), y, z + height * math.sin(angle))
                for angle in (math.tau * step / 32 for step in range(32))]

    profile_loft("Turbine exhaust collar", [
        exhaust_ring(1.10, .40, 2.66, .18, .13),
        exhaust_ring(1.24, .48, 2.66, .177, .123),
        exhaust_ring(1.33, .52, 2.66, .165, .114),
    ], dark, root)
    profile_loft("Rolled turbine exhaust outlet", [
        exhaust_ring(1.21, .47, 2.66, .137, .094),
        exhaust_ring(1.40, .66, 2.67, .139, .091),
        exhaust_ring(1.45, .70, 2.67, .134, .087),
        exhaust_ring(1.46, .70, 2.67, .119, .074),
        exhaust_ring(1.43, .68, 2.67, .113, .069),
        exhaust_ring(1.27, .49, 2.66, .108, .066),
    ], exhaust_metal, root, close_ends=False)
    profile_loft("Recessed exhaust shadow", [
        exhaust_ring(1.36, .63, 2.665, .114, .072),
        exhaust_ring(1.37, .639, 2.666, .116, .073),
    ], dark, root)

for side in (-1, 1):
    def hull_marking_point(y, z, offset):
        hit, contact, _, _ = cabin.ray_cast((side * 2, y, z), (-side, 0, 0))
        if not hit:
            raise ValueError("Marking must follow the fuselage")
        return (contact.x + side * offset, y, z)

    lettering = text_obj("Ambulance lettering", "AMBULANS", (0, 0, 0),
                         .226, teal, -side, root, flat=True)
    glyphs = bmesh.new()
    glyphs.from_mesh(lettering.data)
    bmesh.ops.triangulate(glyphs, faces=list(glyphs.faces))
    bmesh.ops.subdivide_edges(glyphs, edges=list(glyphs.edges), cuts=3, use_grid_fill=True)
    glyphs.to_mesh(lettering.data)
    glyphs.free()
    left = min(vertex.co.x for vertex in lettering.data.vertices)
    right = max(vertex.co.x for vertex in lettering.data.vertices)
    scale = .88 / (right - left)
    lettering.rotation_euler = (0, 0, 0)
    for vertex in lettering.data.vertices:
        y = -.064 + side * (vertex.co.x - (left + right) / 2) * scale
        z = 1.288 + vertex.co.y * scale
        vertex.co = hull_marking_point(y, z, .004)
    # Projection maps glyph coordinates to each outward-facing hull surface.
    lettering.data.update()

    emblem_y, emblem_z = .88, 1.40
    outline = [(r * math.sin(angle), r * math.cos(angle))
               for arm in range(6)
               for delta, r in ((-.247, .231), (.247, .231), (.524, .120))
               for angle in (arm * math.tau / 6 + delta,)]
    for name, scale, offset, finish in (("Medical emblem border", 1, .004, white),
                                        ("Medical emblem blue", .932, .007, blue)):
        points = [hull_marking_point(emblem_y, emblem_z, offset)]
        for fraction in (.25, .50, .75, 1):
            points.extend(hull_marking_point(emblem_y + dy * scale * fraction,
                                       emblem_z + dz * scale * fraction, offset)
                          for dy, dz in outline)
        count = len(outline)
        faces = [(0, 1 + (index + 1) % count, 1 + index) for index in range(count)]
        for row in range(3):
            for index in range(count):
                start = 1 + row * count
                following = (index + 1) % count
                faces.append((start + index, start + following,
                              start + count + following, start + count + index))
        if side < 0:
            faces = [face[::-1] for face in faces]
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(points, [], faces)
        mesh.materials.append(finish)
        decal = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(decal)
        decal.parent = root
    pipe("Medical emblem staff",
         [hull_marking_point(emblem_y, emblem_z + .028 * step, .009) for step in range(-5, 6)],
         .006, white, root)
    pipe("Medical emblem serpent", [
        hull_marking_point(emblem_y + side * (.030 - .018 * step / 28) * math.sin(step * math.tau / 13),
                     emblem_z + .107 - step * .0072, .010)
        for step in range(29)
    ], .007, white, root)
    skid_path = [(side * 1.06, -2.56, .23), (side * 1.07, -2.28, .095),
                 (side * 1.08, -2.06, .064), (side * 1.08, 1.53, .064),
                 (side * 1.08, 1.77, .10)]
    pipe("Black tubular skid", skid_path, .064, dark, root)
    for end, neighbor in ((0, 1), (-1, -2)):
        tip = Vector(skid_path[end])
        axis = (tip - Vector(skid_path[neighbor])).normalized()
        for name, radius, depth, offset, finish in (
            ("Skid end collar", .065, .020, -.009, metal),
            ("Skid end plug", .060, .022, .009, dark),
            ("Skid plug center", .035, .004, .021, metal),
        ):
            fitting = cylinder(name, tip + axis * offset, radius, depth,
                               finish, False, 32, root)
            fitting.rotation_euler = axis.to_track_quat('Z', 'Y').to_euler()
    for y in (-1.63, 1.07):
        pipe("Skid cross braces", [(side * .53, y, .63), (side * .79, y, .47),
                                  (side * 1.08, y, .115)], .048, dark, root)
        cube("Skid saddle clamp", (side * 1.08, y, .112), (.156, .153, .084), metal, .016, root)
        for bolt_y in (y - .048, y + .048):
            cylinder("Skid clamp bolt", (side * 1.125, bolt_y, .161),
                     .013, .017, dark, False, 6, root)
    for step_y in (-1.04, .52):
        cube("Skid step plate", (side * 1.087, step_y, .139), (.235, .495, .045), metal, .014, root)
        cube("Skid step rubber insert", (side * 1.087, step_y, .166),
             (.193, .425, .012), dark, .007, root)
        for rib in range(-3, 4):
            cube("Skid step grip rib", (side * 1.087, step_y + rib * .052, .175),
                 (.164, .013, .009), dark, .003, root)
    for outline in (
        ((-1.78, 2.25), (-.73, 2.30), (-.70, 1.23), (-.78, 1.14), (-1.53, 1.14), (-1.78, 1.45), (-1.78, 2.25)),
        ((-.64, 2.30), (.48, 2.28), (.54, 1.21), (.43, 1.12), (-.55, 1.12), (-.64, 1.23), (-.64, 2.30)),
    ):
        seam = []
        for (y0, z0), (y1, z1) in zip(outline, outline[1:]):
            for step in range(12):
                t = step / 12
                y, z = y0 + (y1 - y0) * t, z0 + (z1 - z0) * t
                hit, contact, _, _ = cabin.ray_cast((side * 2, y, z), (-side, 0, 0))
                if not hit:
                    raise ValueError("Cabin door seam must meet the fuselage")
                seam.append((contact.x + side * .003, y, z))
        pipe("Cabin door seam", seam + [seam[0]], .006, dark, root)
    for hinge_z in (1.51, 2.11):
        hinge_y = -1.78
        for leaf_y in (hinge_y - .036, hinge_y + .036):
            foot = hull_marking_point(leaf_y, hinge_z, .006)
            cube("Cockpit hinge leaf", foot, (.027, .058, .057), yellow, .009, root)
            for screw_z in (hinge_z - .016, hinge_z + .016):
                screw = hull_marking_point(leaf_y, screw_z, .021)
                cylinder("Cockpit hinge fastener", screw, .007, .008,
                         metal, True, 16, root)
        journal = hull_marking_point(hinge_y, hinge_z, .024)
        cylinder("Cockpit hinge barrel", journal, .018, .084, metal, False, 24, root)
        for cap_z in (hinge_z - .044, hinge_z + .044):
            cylinder("Cockpit hinge pin cap", (journal[0], hinge_y, cap_z),
                     .011, .009, dark, False, 16, root)
    for handle_y, handle_z in ((-1.04, 1.61), (-.26, 1.65)):
        hit, contact, _, _ = cabin.ray_cast((side * 2, handle_y, handle_z), (-side, 0, 0))
        if not hit:
            raise ValueError("Cabin door handle must meet the fuselage")
        cube("Door pull gasket", (contact.x + side * .003, handle_y, handle_z),
             (.026, .284, .066), dark, .015, root)
        for support in (-.102, .102):
            cube("Door pull support", (contact.x + side * .019, handle_y + support, handle_z),
                 (.034, .042, .041), metal, .008, root)
        cube("Door pull grip", (contact.x + side * .037, handle_y, handle_z),
             (.025, .214, .027), metal, .008, root)
        cylinder("Door lock bezel", (contact.x + side * .018, handle_y + .129, handle_z - .045),
                 .014, .018, metal, True, 16, root)
        cube("Door lock slot", (contact.x + side * .028, handle_y + .129, handle_z - .045),
             (.006, .012, .004), dark, .001, root)
    lamp_y, lamp_z = 1.0, 1.74
    hit, contact, _, _ = cabin.ray_cast((side * 2, lamp_y, lamp_z), (-side, 0, 0))
    if not hit:
        raise ValueError("Navigation lamp must meet the fuselage")
    cube("Navigation lamp gasket", (contact.x + side * .006, lamp_y, lamp_z),
         (.034, .139, .077), dark, .020, root)
    cube("Navigation lamp bezel", (contact.x + side * .026, lamp_y, lamp_z),
         (.035, .120, .063), metal, .017, root)
    # The nose points toward -Y, so port is the positive X side.
    cube("Port navigation lens" if side > 0 else "Starboard navigation lens",
         (contact.x + side * .048, lamp_y, lamp_z), (.022, .092, .045),
         red_lamp if side > 0 else green_lamp, .013, root)
    cube("Landing lamp mounting plate", (side * .44, -2.49, .725),
         (.244, .236, .073), dark, .027, root)
    for name, y, z, radius, depth, finish in (
        ("Landing lamp housing", -2.52, .666, .119, .116, dark),
        ("Landing lamp reflector rim", -2.553, .620, .110, .029, metal),
        ("Landing lamp lens", -2.568, .600, .090, .021, white_lamp),
    ):
        lamp = cylinder(name, (side * .44, y, z), radius, depth, finish, False, 24, root)
        lamp.rotation_euler.x = -.63

# The rear cargo doors wrap around the underside of the tail boom.
def rear_cabin_point(x, z, offset):
    hit, contact, _, _ = cabin.ray_cast((x, 4, z), (0, -1, 0))
    if not hit:
        raise ValueError("Cargo door must follow the rear cabin")
    return (x, contact.y + offset, z)


for side in (-1, 1):
    cargo_outline = ((.012, 1.006), (.40, 1.005), (.62, 1.101),
                     (.77, 1.333), (.78, 1.655), (.66, 1.83),
                     (.50, 1.72), (.37, 1.56), (.21, 1.404), (.012, 1.342))
    cargo_seam = []
    for (x0, z0), (x1, z1) in zip(cargo_outline, cargo_outline[1:] + cargo_outline[:1]):
        for step in range(12):
            t = step / 12
            cargo_seam.append(rear_cabin_point(side * (x0 + (x1 - x0) * t),
                                               z0 + (z1 - z0) * t, .004))
    pipe("Rear cargo door seam", cargo_seam + cargo_seam[:1], .007, dark, root)

latch_x, latch_y, latch_z = rear_cabin_point(.15, 1.205, .013)
cube("Rear cargo handle gasket", (latch_x, latch_y, latch_z),
     (.12, .026, .062), dark, .014, root)
cube("Rear cargo release lever", (latch_x, latch_y + .017, latch_z),
     (.082, .017, .024), metal, .006, root)

# The belly beacon is visible on approach and has a protected lens.
hit, beacon_seat, _, _ = cabin.ray_cast((0, -.42, 0), (0, 0, 1))
if not hit:
    raise ValueError("Belly beacon must sit on the fuselage")
beacon_z = beacon_seat.z
cylinder("Belly beacon seal", (0, -.42, beacon_z), .073, .036, dark, False, 24, root)
cylinder("Belly beacon bezel", (0, -.42, beacon_z - .024), .058, .028, metal, False, 24, root)
cylinder("Belly beacon lens", (0, -.42, beacon_z - .055), .045, .047,
         red_lamp, False, 24, root)

# The low-profile antenna blades stay above the skid contact plane.
for x, y, height in ((-.31, -1.25, .173), (.28, .54, .125)):
    hit, seat, _, _ = cabin.ray_cast((x, y, 0), (0, 0, 1))
    if not hit or seat.z - height < .16:
        raise ValueError("Belly antenna must sit on the fuselage above the skids")
    cube("Belly antenna gasket", (x, y, seat.z), (.117, .235, .044), dark, .017, root)
    cube("Belly antenna mounting plate", (x, y, seat.z - .023),
         (.099, .201, .022), metal, .012, root)
    for fastener_y in (y - .079, y + .079):
        cylinder("Belly antenna fastener", (x, fastener_y, seat.z - .036),
                 .009, .010, dark, False, 16, root)
    profile_loft("Swept belly antenna", [
        [(x + width * a, y + sweep + chord * b, seat.z - depth)
         for a, b in ((-1, -.30), (-.62, -.50), (.62, -.50), (1, -.30),
                      (.55, .43), (0, .50), (-.55, .43))]
        for depth, sweep, chord, width in (
            (.028, 0, .124, .022), (.067, .015, .111, .017),
            (height - .016, .058, .065, .010), (height, .064, .048, .007),
        )
    ], dark, root)

# Taper both ends and keep the leading edge thicker than the trailing edge.
stabilizer_stations = [
    (-1.28, 4.40, .26, 2.068, .045), (-1.21, 4.37, .35, 2.064, .063),
    (-.80, 4.33, .42, 2.048, .081), (-.22, 4.29, .50, 2.024, .103),
    (.22, 4.29, .50, 2.024, .103), (.80, 4.33, .42, 2.048, .081),
    (1.21, 4.37, .35, 2.064, .063), (1.28, 4.40, .26, 2.068, .045),
]
stabilizer_section = [(-.50, 0), (-.43, .35), (-.24, .52), (.10, .39),
                      (.47, .07), (.50, 0), (.47, -.08), (.06, -.36),
                      (-.26, -.42), (-.44, -.28)]
profile_loft("Tapered horizontal stabilizer", [
    [(x, center + chord * offset, z + thickness * height)
     for offset, height in stabilizer_section]
    for x, center, chord, z, thickness in stabilizer_stations
], yellow, root)
def fin_section(z, leading, trailing, thickness):
    center = (leading + trailing) * .5
    chord = trailing - leading
    return [(thickness * height, center + chord * offset, z)
            for offset, height in stabilizer_section]


fin_tip_base = (3.47, 5.36, 5.993, .154)
profile_loft("Swept tail fin", [
    fin_section(*station) for station in (
        (2.78, 5.04, 5.72, .211), (2.88, 5.08, 5.767, .216),
        (3.07, 5.17, 5.852, .196), (3.30, 5.28, 5.940, .169),
        fin_tip_base,
    )
], yellow, root)
profile_loft("Teal tail cap", [
    fin_section(*station) for station in (
        fin_tip_base, (3.51, 5.38, 6.003, .150), (3.553, 5.405, 5.995, .128),
        (3.566, 5.435, 5.977, .101),
    )
], teal, root)
tail_white = material("Aft navigation white", (.92, .95, 1.0), .06, .26, 1.55)
cube("Aft navigation lamp housing", (0, 5.962, 3.518), (.148, .104, .081), dark, .023, root)
cube("Aft navigation lamp rim", (0, 6.014, 3.518), (.115, .023, .061), metal, .014, root)
cube("Aft navigation lamp lens", (0, 6.029, 3.518), (.087, .014, .044), tail_white, .010, root)
# The duct has rounded entrances and a straight throat around the spinning blades.
duct_profile = [
    (-.172, .582), (-.166, .554), (-.137, .532), (-.088, .524),
    (.088, .524), (.137, .532), (.166, .554), (.172, .582),
    (.166, .640), (.139, .701), (.084, .739), (0, .751),
    (-.084, .739), (-.139, .701), (-.166, .640),
]
duct_angles = [math.tau * step / 64 for step in range(64)]
profile_loft("Molded fenestron shroud", [
    [(x, 5.40 + radius * math.cos(angle), 2.11 + radius * math.sin(angle))
     for angle in duct_angles]
    for x, radius in duct_profile + duct_profile[:1]
], yellow, root, close_ends=False)
# The gearbox support spans the duct behind the spinning fan.
cube("Fenestron gearbox support", (.165, 5.40, 2.11), (.092, 1.16, .085), yellow, .032, root)
cylinder("Fenestron gearbox cover", (.211, 5.40, 2.11), .105, .052, yellow, True, 24, root)
tail_rotor = pivot("TailRotor", root, (0, 5.40, 2.11))
cylinder("Fan hub", (0, 0, 0), .138, .19, yellow, True, 24, tail_rotor)
fan_sections = [
    # Radius, sweep, chord, thickness.
    (.112, .000, .075, .030),
    (.164, .004, .102, .035),
    (.272, .019, .115, .030),
    (.397, .043, .091, .023),
    (.488, .059, .066, .017),
    (.511, .060, .041, .012),
]
fan_rings = [
    [(thickness * height + chord * offset * .24, sweep + chord * offset, radius)
     for offset, height in stabilizer_section]
    for radius, sweep, chord, thickness in fan_sections
]
# The furthest corner must stay inside the straight portion of the duct.
if max(math.hypot(y, z) for ring in fan_rings for _, y, z in ring) >= min(
        radius for _, radius in duct_profile):
    raise ValueError("Fenestron blade tips exceed the rotor opening")
for index in range(9):
    vane = profile_loft("Fenestron blade", fan_rings, dark, tail_rotor)
    vane.rotation_euler.x = math.tau * index / 9

cylinder("Rotor mast", (0, -.38, 3.08), .090, .34, metal, False, 24, root)
main_rotor = pivot("MainRotor", root, (0, -.38, 3.27))
cylinder("Rotor hub", (0, 0, 0), .247, .12, metal, False, 28, main_rotor)
cylinder("Main hub cap", (0, 0, .079), .22, .081, yellow, False, 28, main_rotor)
main_blade_stations = [
    (.285, 0, .116, .043), (.46, 0, .171, .047), (.76, -.015, .231, .044),
    (2.60, -.010, .224, .032), (4.25, .012, .206, .025),
    (4.72, .046, .171, .021), (4.89, .064, .137, .017), (4.955, .076, .083, .012),
]
main_blade_rings = [
    [(sweep + chord * offset, radius, thickness * height)
     for offset, height in stabilizer_section]
    for radius, sweep, chord, thickness in main_blade_stations
]
for index in range(5):
    angle = math.tau * index / 5
    blade = pivot("Composite rotor assembly", main_rotor)
    blade.rotation_euler.z = angle
    surface = profile_loft("Main rotor blade", main_blade_rings, dark, blade)
    surface.data.materials.append(white)
    for face in surface.data.polygons:
        if 4.72 < face.center.y < 4.89:
            face.material_index = 1
    cube("Rotor blade root grip", (0, .309, -.002), (.155, .257, .083), metal, .022, blade)
    for bolt_y in (.241, .353):
        cylinder("Rotor grip bolt", (0, bolt_y, .046), .025, .022, dark, False, 6, blade)
    pipe("Rotor pitch link", [(.087, .155, -.105), (.120, .252, -.052),
                             (.107, .324, -.023)], .012, metal, blade)
    cylinder("Rotor pitch link eye", (.107, .324, -.023), .022, .027,
             metal, True, 16, blade)

# Imported rotor children need local transforms at their rotating hubs.
for rotor in (main_rotor, tail_rotor):
    for component in rotor.children_recursive:
        component.matrix_parent_inverse.identity()

export_vehicle(root, "ambulance_helicopter.glb")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / "AmbulanceHelicopter.blend"))
