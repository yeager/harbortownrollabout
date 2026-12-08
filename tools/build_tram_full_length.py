"""Generate the three-section, full-size tram body study in Blender."""
import math
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import SOURCE_DIR, attach, clear_scene, cube, cylinder, material

LENGTH = 30.8
WIDTH = 2.65
BODY_TOP = 3.22
GANGWAY_GAP = 0.30
GANGWAY_END_SLOPE = math.tan(math.radians(22.5))
CAB_BOW = 0.255
CAB_CAP_WIDTH = 0.84
SIDE_STRIPES = ((0.89, 0.925), (1.095, 1.165))

clear_scene()
bpy.context.scene.unit_settings.system = "METRIC"
blue = material("A35 blue enamel", (0.025, 0.115, 0.36), 0.0, 0.31)
silver = material("Pearl grey enamel", (0.63, 0.69, 0.72), 0.0, 0.37)
stripe_paint = material("A35 white side lining", (0.78, 0.82, 0.83), 0.0, 0.34)
dark = material("Rubber skirt", (0.025, 0.032, 0.036), 0.0, 0.67)
glazing_study = material("Dark cab surround", (0.014, 0.021, 0.027), 0.1, 0.27)
windscreen = material("Curved cab windscreen", (0.032, 0.076, 0.100), 0.12, 0.14)
headlamp_lens = material("A35 headlamp glass", (0.78, 0.82, 0.80), 0.23, 0.16, 0.18)
tail_lens = material("A35 marker lens", (0.32, 0.019, 0.025), 0.12, 0.19)
destination_glass = material("Smoked destination display glass", (0.008, 0.013, 0.011), 0.0, 0.25)
door_blue = blue
side_glass = material("Tinted saloon glazing", (0.038, 0.073, 0.092), 0.0, 0.17)
side_glass.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].default_value = 0.48
side_glass.surface_render_method = "DITHERED"
saloon_floor = material("Slate saloon floor", (0.18, 0.21, 0.22), 0.0, 0.80)
saloon_lining = material("Warm saloon lining", (0.72, 0.72, 0.65), 0.0, 0.66)

# Right side rises from the underfloor edge to the centre of the roof.
half_profile = [
    (0.0, 0.34), (1.13, 0.34), (1.23, 0.42), (1.31, 0.58),
    (WIDTH / 2, 0.83),
    *((WIDTH / 2, height) for band in SIDE_STRIPES for height in band),
    (WIDTH / 2, 1.27), (1.30, 2.55),
    (1.25, 2.77), (1.13, 2.99), (0.92, 3.13), (0.63, 3.19),
    (0.0, BODY_TOP),
]
profile = half_profile + [(-x, z) for x, z in reversed(half_profile[1:-1])]


def assign_atlas(mesh):
    for layer in list(mesh.uv_layers):
        mesh.uv_layers.remove(layer)
    uv = mesh.uv_layers.new(name="Body study atlas")
    columns = math.ceil(math.sqrt(len(mesh.polygons)))
    corners = ((0.08, 0.08), (0.92, 0.08), (0.92, 0.92), (0.08, 0.92))
    for polygon in mesh.polygons:
        column, row = polygon.index % columns, polygon.index // columns
        for loop_index, (u, v) in zip(polygon.loop_indices, corners):
            uv.data[loop_index].uv = ((column + u) / columns, (row + v) / columns)


def build_cab_cap(vertices, faces, finishes, ring, ring_size, direction):
    """Connect the loft boundary to a bowed, segmented front surface."""
    cross_sections = (-1, -.92, -.76, -.55, -.28, 0, .28, .55, .76, .92, 1)
    rows = []
    for index in range(2, len(half_profile) - 1):
        right = ring + index
        left = ring + (-index) % ring_size
        x, y, z = vertices[right]
        row = [left]
        for lateral in cross_sections[1:-1]:
            row.append(len(vertices))
            vertices.append((x * lateral, y + direction * CAB_BOW * (1 - lateral**2), z))
        row.append(right)
        rows.append(row)

    bottom = ring
    x, y, z = vertices[bottom]
    vertices[bottom] = (x, y + direction * CAB_BOW, z)
    top = ring + len(half_profile) - 1
    x, y, z = vertices[top]
    vertices[top] = (x, y + direction * CAB_BOW, z)
    faces.append((bottom, ring + ring_size - 1, rows[0][0]))
    faces.append((bottom, rows[0][-1], ring + 1))
    finishes.extend((0, 0))
    for segment in range(len(cross_sections) - 1):
        faces.append((bottom, rows[0][segment], rows[0][segment + 1]))
        faces.append((top, rows[-1][segment + 1], rows[-1][segment]))
        finishes.extend((0, 0))
        for index, (lower, upper) in enumerate(zip(rows, rows[1:]), start=2):
            faces.append((lower[segment], lower[segment + 1], upper[segment + 1], upper[segment]))
            inboard = max(abs(cross_sections[segment]), abs(cross_sections[segment + 1])) <= .92
            height = (half_profile[index][1] + half_profile[index + 1][1]) / 2
            if inboard and (0.83 < height < 1.27 or 2.55 < height < 2.99):
                finishes.append(3)
            elif inboard and 1.27 < height < 2.55:
                finishes.append(4)
            else:
                finishes.append(0)


def make_section(name, centre_y, stations, cab_end=0):
    """Loft closed cross sections with continuous side and roof surfaces."""
    vertices = []
    for y, width_factor, rake in stations:
        for x, z in profile:
            vertices.append((x * width_factor, y + rake * (z - 1.15), z))

    ring_size = len(profile)
    faces = []
    finishes = []
    for section in range(len(stations) - 1):
        for index in range(ring_size):
            next_index = (index + 1) % ring_size
            a = section * ring_size + index
            b = section * ring_size + next_index
            faces.append((a, b, b + ring_size, a + ring_size))
            height = (profile[index][1] + profile[next_index][1]) / 2
            finish = 2 if height < 0.49 else 0
            if height > 2.88:
                finish = 1
            elif any(lower < height < upper for lower, upper in SIDE_STRIPES):
                finish = 5
            finishes.append(finish)

    for section in (0, len(stations) - 1):
        ring = section * ring_size
        is_cab = (section == 0 and cab_end < 0) or (section > 0 and cab_end > 0)
        if is_cab:
            build_cab_cap(vertices, faces, finishes, ring, ring_size, cab_end)
            continue
        for index in range(1, len(half_profile) - 1):
            right_bottom = index
            right_top = index + 1
            left_top = (-right_top) % ring_size
            left_bottom = (-right_bottom) % ring_size
            strips = [(right_bottom, right_top, left_top, left_bottom)]
            if index == 1:
                strips = [(right_bottom, right_top, 0), (0, right_top, left_top), (0, left_top, left_bottom)]
            for strip in strips:
                faces.append(tuple(ring + vertex for vertex in dict.fromkeys(strip)))
                finishes.append(2)

    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    for finish in (blue, silver, dark, glazing_study, windscreen, stripe_paint):
        mesh.materials.append(finish)
    for polygon, finish in zip(mesh.polygons, finishes):
        polygon.material_index = finish
        polygon.use_smooth = polygon.loop_total == 4

    # Recalculate the closed loft normals before cutting the bogie openings.
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()

    section = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(section)
    section.location.y = centre_y
    return section


half_end_body = (LENGTH - 10.4 - 2 * GANGWAY_GAP) / 4
cab_rake = 0.20
# Reserve the external end dimension for the foremost point of the raked cap.
cab_limit = half_end_body - CAB_BOW - cab_rake * (1.15 - half_profile[0][1])
front_stations = [
    (-half_end_body, 0.94, 0.0), (-half_end_body + 0.35, 1.0, 0.0),
    (0.0, 1.0, 0.0), (cab_limit - 1.35, 1.0, 0.0),
    (cab_limit - 0.34, 0.95, -cab_rake * 0.35), (cab_limit, CAB_CAP_WIDTH, -cab_rake),
]
section_center = 5.2 + GANGWAY_GAP + half_end_body
leading_body = make_section("Leading cab body", section_center, front_stations, 1)
centre_body = make_section("Centre body", 0.0, [
    (-5.2, 0.94, 0.0), (-4.85, 1.0, 0.0), (0.0, 1.0, 0.0),
    (4.85, 1.0, 0.0), (5.2, 0.94, 0.0),
])
trailing_body = make_section("Trailing cab body", -section_center, [
    (-y, width, -rake) for y, width, rake in reversed(front_stations)
], -1)

def cab_face_point(shell, direction, x, z, offset):
    # Interpolate the cap's varying width before applying its lateral bow.
    for (lower_x, lower_z), (upper_x, upper_z) in zip(half_profile, half_profile[1:]):
        if upper_z >= z > lower_z:
            fraction = (z - lower_z) / (upper_z - lower_z)
            width = (lower_x + (upper_x - lower_x) * fraction) * CAB_CAP_WIDTH
            break
    lateral = x / width
    face = cab_limit - cab_rake * (z - 1.15) + CAB_BOW * (1 - lateral**2)
    return (x, shell.location.y + direction * (face + offset), z)


def fit_destination_display(shell, direction):
    """Fit the unlit destination glass to the bowed band above the windscreen."""
    lateral_stops = (-.72, -.55, -.28, 0, .28, .55, .72)
    vertices = []
    for depth in (-.006, .009):
        for height in (2.78, 2.96):
            width = CAB_CAP_WIDTH * (1.25 - .12 * (height - 2.77) / .22)
            for lateral in lateral_stops:
                center = cab_face_point(shell, direction, lateral * width, height, depth)
                # The cap is piecewise planar between its bow stations.
                if abs(lateral) == .72:
                    correction = (.72 - .55) * (.76 - .72) * CAB_BOW
                    center = (center[0], center[1] - direction * correction, center[2])
                vertices.append(Vector(center) - shell.location)

    row = len(lateral_stops)
    layer = 2 * row
    faces = []
    for i in range(row - 1):
        faces.extend(((i, i + 1, i + row + 1, i + row),
                      (i + layer, i + layer + row, i + layer + row + 1, i + layer + 1),
                      (i, i + layer, i + layer + 1, i + 1),
                      (i + row, i + row + 1, i + row + layer + 1, i + row + layer)))
    for i in (0, row - 1):
        faces.append((i, i + row, i + row + layer, i + layer))
    mesh = bpy.data.meshes.new("Destination display glass")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(destination_glass)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    assign_atlas(mesh)
    display = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(display)
    display.parent = shell


def fit_cab_details(shell, direction):
    fit_destination_display(shell, direction)
    # Twin round lenses sit in the dark panel below the windscreen.
    for side in (-1, 1):
        for x, z, radius, lens in (
            (0.81, 1.06, 0.070, headlamp_lens),
            (0.61, 0.99, 0.048, tail_lens),
        ):
            center = cab_face_point(shell, direction, side * x, z, .011)
            light = cylinder("Round cab lens", center, radius, 0.035, lens,
                             axis_x=False, vertices=24, root=shell)
            light.rotation_euler.x = direction * math.radians(80)
            light.rotation_euler.z = -side * direction * math.radians(14)
    crown_lamp = cylinder("Upper cab marker", cab_face_point(shell, direction, 0, 3.12, .012),
                          .055, .034, headlamp_lens, axis_x=False, vertices=24, root=shell)
    crown_lamp.rotation_euler.x = direction * math.radians(80)

    for anchor_x, end_x in ((-.62, -.28), (.58, .25)):
        anchor = Vector(cab_face_point(shell, direction, anchor_x, 1.32, .025))
        arm_tip = Vector(cab_face_point(shell, direction, end_x, 1.99, .029))
        blade_tip = Vector(cab_face_point(shell, direction, end_x * .63, 2.26, .032))
        for name, first, last, width in (
            ("Cab wiper arm", anchor, arm_tip, .018),
            ("Cab wiper blade", arm_tip.lerp(anchor, .24), blade_tip, .029),
        ):
            rod = cube(name, (first + last) * .5, (width, .018, (last - first).length),
                       glazing_study, .005, shell, bevel_segments=2)
            rod.rotation_euler = (last - first).to_track_quat("Z", "Y").to_euler()


fit_cab_details(leading_body, 1)
fit_cab_details(trailing_body, -1)


def empty(name, parent=None, location=(0.0, 0.0, 0.0)):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    node.location = location
    return node


def build_pantograph(shell):
    """Fit the single-arm collector to the middle car roof."""
    assembly = empty("Raised pantograph", shell)
    steel = material("Pantograph painted steel", (0.075, 0.091, 0.099), .42, .41)
    porcelain = material("Pantograph insulator ceramic", (0.25, 0.15, 0.092), 0, .39)
    carbon = material("Pantograph carbon strip", (0.026, 0.030, 0.031), .08, .74)

    def arm(name, start, end, width, thickness):
        start, end = Vector(start), Vector(end)
        vector = end - start
        beam = cube(name, (start + end) / 2, (width, thickness, vector.length),
                    steel, .007, assembly, bevel_segments=2)
        beam.rotation_euler = vector.to_track_quat("Z", "Y").to_euler()

    cube("Pantograph mounting tray", (0, 0, 3.222), (1.07, 1.24, .085),
         steel, .025, assembly)
    for x in (-.37, .37):
        for y in (-.40, .40):
            cylinder("Pantograph insulator core", (x, y, 3.315), .038, .115,
                     porcelain, False, 20, assembly)
            for z in (3.282, 3.309, 3.336):
                cylinder("Pantograph insulator shed", (x, y, z), .067, .013,
                         porcelain, False, 20, assembly)
    cube("Pantograph hinge frame", (0, 0, 3.378), (.94, .94, .046),
         steel, .016, assembly)
    for x in (-.28, .28):
        heel = (x, .38, 3.40)
        elbow = (x, -.76, 3.79)
        crown = (x, .02, 4.144)
        arm("Pantograph lower link", heel, elbow, .071, .079)
        arm("Pantograph upper link", elbow, crown, .055, .061)
    for y, z in ((.38, 3.40), (-.76, 3.79), (.02, 4.144)):
        cylinder("Pantograph hinge pin", (0, y, z), .040, .64, steel, True, 20, assembly)
    cube("Pantograph contact head", (0, .02, 4.154), (1.19, .20, .033),
         steel, .013, assembly)
    for y in (-.038, .078):
        cube("Pantograph contact strip", (0, y, 4.175), (1.17, .044, .020),
             carbon, .005, assembly)
    for side in (-1, 1):
        for y in (-.038, .078):
            arm("Pantograph guide horn", (side * .579, y, 4.173),
                (side * .728, y, 4.094), .034, .032)


build_pantograph(centre_body)


def build_roof_ventilation():
    """Place the gridded roof cases on the three bodies using the overhead reference."""
    casing = material("Galvanized ventilation casing", (.39, .44, .47), .43, .44)
    mesh_dark = material("Ventilation grille recess", (.085, .098, .103), .18, .66)

    for shell, stations in (
        (leading_body, ((8.1, 1.16), (11.5, 1.55), (13.55, .75))),
        (centre_body, ((-3.68, 1.26), (-1.92, 1.38), (3.55, 1.40))),
        (trailing_body, ((-8.1, 1.16), (-11.5, 1.55), (-13.55, .75))),
    ):
        for position, length in stations:
            # Give each case a local origin so it follows its car through curves.
            group = empty("Roof ventilation case", shell, (0, position - shell.location.y, 3.18))
            bpy.context.view_layer.update()
            # The primitive helpers receive world coordinates and preserve them when parenting.
            def part(name, x, y, z, dims, finish, bevel):
                return cube(name, (x, position + y, 3.18 + z), dims,
                            finish, bevel, group, bevel_segments=2)

            part("Ventilation rolled base", 0, 0, .068, (1.69, length, .22), casing, .032)
            part("Ventilation raised lid", 0, 0, .199, (1.61, length - .08, .055), casing, .022)
            inlet_length = length * .56
            for side in (-1, 1):
                x = side * .43
                part("Ventilation dark grille insert", x, 0, .227,
                     (.66, inlet_length, .014), mesh_dark, .005)
                # Raised louvres leave real gaps between slats without holes in the lid.
                slats = max(4, round(inlet_length / .087))
                for i in range(slats):
                    y = inlet_length * ((i + .5) / slats - .5)
                    part("Ventilation grille louvre", x, y, .238, (.61, .032, .018), casing, .004)


build_roof_ventilation()


def build_bogie():
    """Model a powered two-axle bogie at the local rail origin."""
    bogie = empty("Leading motor bogie")
    steel = material("Bogie cast steel", (0.105, 0.126, 0.137), 0.54, 0.56)
    bright = material("Wheel machined steel", (0.40, 0.45, 0.46), 0.76, 0.32)
    brake = material("Brake caliper enamel", (0.28, 0.10, 0.047), 0.12, 0.57)
    cube("Bogie transom", (0, 0, 0.44), (1.68, 0.44, 0.21), steel, 0.04, bogie)
    for side in (-1, 1):
        cube("Bogie side frame", (side * 0.78, 0, 0.44),
             (0.19, 2.03, 0.20), steel, 0.04, bogie)
        cylinder("Secondary suspension pad", (side * 0.67, 0, 0.574),
                 0.16, 0.08, dark, False, 24, bogie)
        cube("Bogie bolster plate", (side * 0.67, 0, 0.624),
             (0.35, 0.43, 0.035), steel, 0.012, bogie)

    for signed_axle in (-1, 1):
        axle_y = signed_axle * 0.90
        axle = empty("TramWheelset", bogie)
        cylinder("Axle shaft", (0, 0, 0), 0.062, 1.73, steel, True, 24, axle)
        for side in (-1, 1):
            cylinder("Wheel tread", (side * 0.7175, 0, 0), 0.315, 0.136, bright, True, 40, axle)
            cylinder("Inner flange", (side * 0.647, 0, 0), 0.334, 0.032, bright, True, 40, axle)
            cylinder("Wheel hub", (side * 0.793, 0, 0), 0.125, 0.046, steel, True, 24, axle)
            cylinder("Brake disc", (side * 0.544, 0, 0), 0.165, 0.033, bright, True, 32, axle)
            cylinder("Primary suspension pad", (side * 0.88, axle_y, 0.461),
                     0.087, 0.132, dark, False, 24, bogie)
            cube("Axlebox", (side * 0.90, axle_y, 0.35),
                 (0.13, 0.23, 0.25), steel, 0.035, bogie)
            cube("Brake caliper saddle", (side * 0.55, axle_y - signed_axle * 0.14, 0.345),
                 (0.13, 0.12, 0.12), brake, 0.017, bogie)
        axle.location = (0, axle_y, 0.315)
    return bogie


def copy_bogie(source, name):
    """Reuse the bogie meshes while keeping independent rolling transforms."""
    bogie = empty(name)
    copies = {source: bogie}
    for child in source.children_recursive:
        duplicate = child.copy()
        bpy.context.collection.objects.link(duplicate)
        duplicate.parent = copies[child.parent]
        copies[child] = duplicate
    return bogie


master_bogie = build_bogie()
bogies = [
    master_bogie,
    copy_bogie(master_bogie, "Forward centre motor bogie"),
    copy_bogie(master_bogie, "Rear centre motor bogie"),
    copy_bogie(master_bogie, "Trailing motor bogie"),
]


def cut_opening(shell, name, centre, dimensions, bevel):
    cutter = cube(name, centre, dimensions, dark, bevel, bevel_segments=4)
    subtract_from_shell(shell, cutter)


def subtract_from_shell(shell, cutter):
    boolean = shell.modifiers.new(cutter.name, "BOOLEAN")
    boolean.operation = "DIFFERENCE"
    boolean.solver = "EXACT"
    boolean.material_mode = "TRANSFER"
    boolean.object = cutter
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.modifier_apply(modifier=boolean.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


def hollow_saloon(shell, floor_stations):
    """Use a closed cavity with higher floor over the bogie pockets."""
    # The cavity spans the saloon width, with rounded upper shoulders inside the shell.
    inner_profile = [(-1.16, 0), (1.16, 0), (1.16, 2.62),
                     (1.01, 2.83), (0.72, 2.96), (-0.72, 2.96),
                     (-1.01, 2.83), (-1.16, 2.62)]
    vertices = [
        (x, y + shell.location.y, z if z else floor)
        for y, floor in floor_stations for x, z in inner_profile
    ]
    n = len(inner_profile)
    faces = [tuple(reversed(range(n)))]
    for ring in range(len(floor_stations) - 1):
        for index in range(n):
            first = ring * n + index
            next_index = ring * n + (index + 1) % n
            faces.append((first, next_index, next_index + n, first + n))
    faces.append(tuple(range(len(vertices) - n, len(vertices))))
    mesh = bpy.data.meshes.new("Saloon cavity")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(saloon_lining)
    mesh.materials.append(saloon_floor)
    for face in mesh.polygons:
        face.material_index = int(face.index > 0 and (face.index - 1) % n == 0)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    cutter = bpy.data.objects.new("Saloon cavity", mesh)
    bpy.context.collection.objects.link(cutter)
    subtract_from_shell(shell, cutter)


def fit_sliding_doors(shell, doorway_y, sill_height):
    """Build two sliding leaves at each side of the transverse vestibule."""
    doorway_top = 2.55
    cut_bottom = sill_height - 0.012
    if shell == centre_body:
        # Keep the low structural floor between the side apertures.
        for side in (-1, 1):
            cut_opening(shell, "Passenger doorway",
                        (side * 1.40, doorway_y, (doorway_top + cut_bottom) / 2),
                        (.60, 1.30, doorway_top - cut_bottom), 0.027)
    else:
        cut_opening(shell, "Passenger doorway",
                    (0, doorway_y, (doorway_top + cut_bottom) / 2),
                    (3.15, 1.30, doorway_top - cut_bottom), 0.027)
    leaf_bottom = sill_height + 0.025
    for side in (-1, 1):
        for direction in (-1, 1):
            leaf = empty("Passenger sliding door leaf")
            cube("Lower door panel", (0, 0, (1.125 + leaf_bottom) / 2),
                 (0.058, 0.628, 1.125 - leaf_bottom), door_blue, 0.018, leaf)
            cube("Upper door rail", (0, 0, 2.407), (0.056, 0.628, 0.21),
                 door_blue, 0.017, leaf)
            for edge in (-1, 1):
                cube("Door window stile", (0, edge * 0.278, 1.71),
                     (0.054, 0.071, 1.18), dark, 0.012, leaf)
            cube("Recessed door glazing", (side * -0.003, 0, 1.71),
                 (0.026, 0.503, 1.192), glazing_study, 0.009, leaf)
            cube("Door meeting seal", (0, -direction * 0.308, (2.49 + leaf_bottom) / 2),
                 (0.045, 0.016, 2.49 - leaf_bottom), dark, 0.005, leaf)
            leaf.parent = shell
            leaf.location = (side * 1.306, doorway_y - shell.location.y + direction * 0.325, 0)
            # Pull out before sliding longitudinally to clear the side walls.
            leaf["outward_travel_m"] = side * 0.092
            leaf["longitudinal_travel_m"] = direction * 0.66


def make_gangway(y):
    """Join the two open vestibules with a closed corrugated bellows and floor."""
    outer = [(-0.88, 0.36), (0.88, 0.36), (1.19, 0.58), (1.19, 2.64),
             (0.88, 3.04), (-0.88, 3.04), (-1.19, 2.64), (-1.19, 0.58)]
    inner = [(-0.62, 0.445), (0.62, 0.445), (0.68, 0.55), (0.68, 2.51),
             (0.60, 2.61), (-0.60, 2.61), (-0.68, 2.51), (-0.68, 0.55)]
    vertices, faces = [], []
    rings = 13
    ring_size = len(outer)
    for index in range(rings):
        along = 2 * index / (rings - 1) - 1
        inset = 0.955 if index % 2 else 1.0
        for contour, scale in ((outer, inset), (inner, 1.0)):
            for x, z in contour:
                # Seat the end rings inside the tapered body rather than on its cut face.
                extent = max(GANGWAY_GAP / 2 + 0.035, abs(x * scale) * GANGWAY_END_SLOPE + 0.070)
                vertices.append((x * scale, along * extent, 1.585 + (z - 1.585) * scale))

    for ring in range(rings):
        start = ring * ring_size * 2
        for i in range(ring_size):
            following = (i + 1) % ring_size
            a, b = start + i, start + following
            if ring < rings - 1:
                step = ring_size * 2
                faces.append((a, b, b + step, a + step))
                faces.append((a + ring_size, a + ring_size + step, b + ring_size + step, b + ring_size))
            if ring in (0, rings - 1):
                faces.append((a, a + ring_size, b + ring_size, b))

    mesh = bpy.data.meshes.new("Inter-car bellows")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(dark)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    assign_atlas(mesh)
    bellows = bpy.data.objects.new("Inter-car bellows", mesh)
    bpy.context.collection.objects.link(bellows)
    bellows.location.y = y
    cube("Gangway bridge plate", (0, y, 0.444), (1.225, 0.568, 0.044),
         saloon_floor, 0.009, bevel_segments=2)



# The foremost outer bogie is 5.8 m from the nose. Inner centres are provisional.
for bogie, y, shell in zip(
    bogies, (9.6, 2.85, -2.85, -9.6),
    (leading_body, centre_body, centre_body, trailing_body),
):
    cut_opening(shell, "Bogie opening", (0, y, 0.32), (3.0, 3.18, 0.79), 0.11)
    bogie.parent = shell
    bogie.location.y = y - shell.location.y

# Retain a continuous floor above the bogies while keeping the centre entrance lower.
leading_floor = [(-4.84, 0.46), (-3.62, 0.46), (-2.84, 0.76),
                 (0.78, 0.76), (1.47, 0.46), (3.15, 0.46)]
CENTRE_ENTRY_HEIGHT = 0.35
centre_floor = [(-5.08, 0.46), (-4.65, 0.76), (-1.41, 0.76), (-0.66, CENTRE_ENTRY_HEIGHT),
                (0.66, CENTRE_ENTRY_HEIGHT), (1.41, 0.76), (4.65, 0.76), (5.08, 0.46)]
hollow_saloon(leading_body, leading_floor)
hollow_saloon(centre_body, centre_floor)
hollow_saloon(trailing_body, [(-y, height) for y, height in reversed(leading_floor)])

for shell, doorway_y, sill_height in (
    (leading_body, 9.6, 0.76), (centre_body, 0.0, CENTRE_ENTRY_HEIGHT), (trailing_body, -9.6, 0.76),
):
    fit_sliding_doors(shell, doorway_y, sill_height)

# Extend the low vestibule floor across the hollowed exterior sill.
for side in (-1, 1):
    cube("Centre entry threshold", (side * 1.18, 0, CENTRE_ENTRY_HEIGHT - .022),
         (.27, 1.245, .046), saloon_floor, .006, centre_body, bevel_segments=2)


def fit_saloon_windows(shell, spans):
    """Cut the saloon apertures and set tinted glass inside the blue mullions."""
    for side in (-1, 1):
        for start, end in spans:
            center_y = (start + end) / 2
            width = end - start
            cut_opening(shell, "Saloon window aperture", (side * 1.27, center_y, 1.96),
                        (0.60, width, 1.02), 0.058)
            cube("Recessed saloon glazing", (side * 1.275, center_y, 1.96),
                 (0.021, width + 0.020, 1.04), side_glass, 0.009, shell,
                 bevel_segments=2)


# The floor plan places the end doors 5.8 m from the noses and 9.6 m
# from the middle door. Place the window bays between those openings.
end_windows = [(6.05, 7.32), (7.43, 8.78), (10.40, 11.19), (11.31, 12.80)]
middle_half_windows = [(0.80, 1.60), (1.72, 3.24), (3.36, 4.17)]
fit_saloon_windows(leading_body, end_windows)
fit_saloon_windows(trailing_body, [(-end, -start) for start, end in end_windows])
fit_saloon_windows(centre_body, middle_half_windows +
                   [(-end, -start) for start, end in middle_half_windows])


def cab_side_width(y, z):
    """Sample the tapered end-body loft at a window corner."""
    for (low_x, low_z), (high_x, high_z) in zip(half_profile, half_profile[1:]):
        if low_z <= z <= high_z and high_z > low_z:
            height_fraction = (z - low_z) / (high_z - low_z)
            profile_width = low_x + (high_x - low_x) * height_fraction
            break
    local_y = y - section_center
    for (rear, rear_width, rear_rake), (front, front_width, front_rake) in zip(front_stations, front_stations[1:]):
        rear += rear_rake * (z - 1.15)
        front += front_rake * (z - 1.15)
        if rear <= local_y <= front:
            fraction = (local_y - rear) / (front - rear)
            return profile_width * (rear_width + (front_width - rear_width) * fraction)
    raise ValueError(f"Cab window point outside the end-body loft: {(y, z)}")


def cab_window_prism(name, outline, side, direction, layers, finish):
    count = len(outline)
    vertices = [(side * (cab_side_width(y, z) + layer), direction * y, z)
                for layer in layers for y, z in outline]
    faces = [tuple(range(count)), tuple(range(count, 2 * count))]
    for i in range(count):
        following = (i + 1) % count
        faces.append((i, following, following + count, i + count))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(finish)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.triangulate(edit, faces=[face for face in edit.faces if len(face.verts) > 4])
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    assign_atlas(mesh)
    node = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(node)
    return node


def fit_cab_side_glazing(shell, direction):
    # The forward pane narrows toward the raked windscreen. The short
    # rear quarter pane is separated by the blue cab-side mullion.
    outlines = (
        [(13.48, 1.34), (14.84, 1.34), (14.72, 1.55), (14.38, 2.74), (13.48, 2.74)],
        [(12.98, 1.34), (13.40, 1.34), (13.40, 2.74), (13.12, 2.74), (12.98, 2.56)],
    )
    for side in (-1, 1):
        for outline in outlines:
            pocket = cab_window_prism("Cab side glazing recess", outline, side, direction,
                                      (-0.085, 0.18), glazing_study)
            subtract_from_shell(shell, pocket)
            y_center = sum(y for y, z in outline) / len(outline)
            z_center = sum(z for y, z in outline) / len(outline)
            pane_outline = [(y_center + (y - y_center) * 1.012,
                             z_center + (z - z_center) * 1.012) for y, z in outline]
            pane = cab_window_prism("Recessed cab side glazing", pane_outline, side, direction,
                                    (-0.054, -0.024), windscreen)
            attach(pane, shell)


fit_cab_side_glazing(leading_body, 1)
fit_cab_side_glazing(trailing_body, -1)


def cab_windscreen_piece(shell, direction, name, heights, lateral_stops, offsets, finish):
    vertices = []
    for offset in offsets:
        for height in heights:
            width = CAB_CAP_WIDTH * (WIDTH * .5 + (1.30 - WIDTH * .5) * (height - 1.27) / 1.28)
            for lateral in lateral_stops:
                x = width * lateral
                if height > 1.27:
                    point = cab_face_point(shell, direction, x, height, offset)
                else:
                    # At foot level the cavity is behind the same raked nose.
                    face = cab_limit - cab_rake * (height - 1.15) + CAB_BOW * (1 - lateral**2)
                    point = (x, shell.location.y + direction * (face + offset), height)
                vertices.append(point)
    row = len(lateral_stops)
    layer = 2 * row
    faces = []
    for i in range(row - 1):
        faces.extend(((i, i + 1, i + row + 1, i + row),
                      (i + layer, i + layer + row, i + layer + row + 1, i + layer + 1),
                      (i, i + layer, i + layer + 1, i + 1),
                      (i + row, i + row + 1, i + row + layer + 1, i + row + layer)))
    for i in (0, row - 1):
        faces.append((i, i + row, i + row + layer, i + layer))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(finish)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def fit_cab_windscreen(shell, direction, glass):
    stops = (-.76, -.55, -.28, 0, .28, .55, .76)
    cabin = cab_windscreen_piece(shell, direction, "Driver cab cavity", (.63, 2.50),
                                stops, (-1.20, -.115), saloon_lining)
    subtract_from_shell(shell, cabin)
    aperture = cab_windscreen_piece(shell, direction, "Windscreen aperture", (1.34, 2.49),
                                   stops, (-.145, .055), glazing_study)
    subtract_from_shell(shell, aperture)
    pane = cab_windscreen_piece(shell, direction, "Clear cab windscreen", (1.34, 2.49),
                               stops, (-.043, -.018), glass)
    for vertex in pane.data.vertices:
        vertex.co -= shell.location
    assign_atlas(pane.data)
    pane.parent = shell


cab_glass = material("Clear tinted cab laminated glass", (.09, .18, .21), .0, .16)
cab_glass.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].default_value = .27
cab_glass.surface_render_method = "DITHERED"
fit_cab_windscreen(leading_body, 1, cab_glass)
fit_cab_windscreen(trailing_body, -1, cab_glass)


def build_saloon_seats():
    upholstery = material("Blue woven seat upholstery", (.035, .087, .245), 0, .86)
    casing = material("Warm grey seat shell", (.36, .40, .40), 0, .57)
    yellow = material("Yellow saloon grab handles", (.82, .58, .048), .05, .43)
    rear_rows = ((-2.37, .76, 1), (.43, .76, -1), (1.92, .46, 1), (2.80, .46, -1))
    centre_rows = tuple((side * y, .76, int(side * facing))
                        for side in (-1, 1) for y, facing in ((2.02, 1), (3.03, -1), (4.02, -1)))
    for shell, rows in (
        (leading_body, rear_rows),
        (centre_body, centre_rows),
        (trailing_body, tuple((-y, z, -facing) for y, z, facing in rear_rows)),
    ):
        for row, floor, facing in rows:
            for x in (-.81, .39, .81):
                anchor = empty("Passenger seat", shell, (x, row, floor))
                anchor.rotation_euler.z = 0 if facing > 0 else math.pi
                bpy.context.view_layer.update()
                y = shell.location.y + row
                cube("Seat support", (x, y, floor + .20), (.24, .24, .40), dark, .028, anchor)
                cube("Upholstered cushion", (x, y, floor + .433), (.38, .43, .09),
                     upholstery, .037, anchor)
                back = cube("Moulded seat back", (x, y - facing * .208, floor + .726),
                            (.39, .077, .57), casing, .032, anchor)
                back.rotation_euler.x = facing * .11
                pad = cube("Upholstered backrest", (x, y - facing * .165, floor + .734),
                           (.346, .066, .50), upholstery, .028, anchor)
                pad.rotation_euler.x = facing * .11
                cylinder("Seat-top grab rail", (x, y - facing * .228, floor + 1.023),
                         .015, .30, yellow, True, 16, anchor)


build_saloon_seats()


def taper_gangway_end(shell, hinge_y, body_side):
    # Keep every vertex on its own side of the bisector at 45 degrees.
    width = 1.6
    setback = width * GANGWAY_END_SLOPE + 0.020
    footprint = [(-width, -0.6), (width, -0.6), (width, setback),
                 (0.0, 0.020), (-width, setback)]
    vertices = [(x, hinge_y + body_side * y, z)
                for z in (0.0, 3.5) for x, y in footprint]
    count = len(footprint)
    faces = [tuple(range(count)), tuple(range(count, 2 * count))]
    for i in range(count):
        following = (i + 1) % count
        faces.append((i, following, following + count, i + count))
    mesh = bpy.data.meshes.new("Gangway clearance cutter")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(dark)
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    cutter = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(cutter)
    subtract_from_shell(shell, cutter)


for side, end_body in ((-1, trailing_body), (1, leading_body)):
    joint_y = side * (5.2 + GANGWAY_GAP / 2)
    for shell, body_side in ((centre_body, -side), (end_body, side)):
        taper_gangway_end(shell, joint_y, body_side)
        cut_opening(shell, "Saloon gangway portal", (0, joint_y, 1.544),
                    (1.30, 0.82, 2.198), 0.034)
    make_gangway(joint_y)

for shell in (leading_body, centre_body, trailing_body):
    edit = bmesh.new()
    edit.from_mesh(shell.data)
    bmesh.ops.remove_doubles(edit, verts=edit.verts, dist=1e-5)
    bmesh.ops.triangulate(edit, faces=[face for face in edit.faces if len(face.verts) > 4])
    edit.to_mesh(shell.data)
    edit.free()
    assign_atlas(shell.data)

bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / "TramFullLength.blend"))

if "--" in sys.argv and "--export" in sys.argv[sys.argv.index("--") + 1:]:
    target = Path(SOURCE_DIR).parent / "vehicles" / "tram_full_length.glb"
    bpy.ops.export_scene.gltf(filepath=str(target))
