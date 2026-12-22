"""Build the Vovlo 434 three-door hatchback for Harbor Town Rollabout."""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v

def finish_wheel_rim(rim):
    # Apply the final bevel before removing slivers from the ventilation cuts.
    bpy.context.view_layer.objects.active = rim
    bevel = rim.modifiers.new("Rounded ventilation edges", "BEVEL")
    bevel.width = .0013
    bevel.segments = 2
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    # Rebuild the two flat caps around the ten through-vents. The previous
    # Boolean triangulation drew long triangles across some of the holes.
    mesh = bmesh.new()
    mesh.from_mesh(rim.data)
    for side in (-1, 1):
        cap = [f for f in mesh.faces if all(abs(v.co.z-side*.020)<.00001 for v in f.verts)]
        bmesh.ops.delete(mesh, geom=cap, context="FACES")
        border = [e for e in mesh.edges if e.is_boundary and
                  all(abs(v.co.z-side*.020)<.00001 for v in e.verts)]
        bmesh.ops.triangle_fill(mesh, edges=border, normal=(0,0,side), use_beauty=True)
    bmesh.ops.recalc_face_normals(mesh, faces=list(mesh.faces))
    mesh.to_mesh(rim.data)
    mesh.free()
    clean_cut_mesh(rim)
    rim.modifiers.new("Rim face normals", "WEIGHTED_NORMAL")


def clean_cut_mesh(part):
    mesh = bmesh.new()
    mesh.from_mesh(part.data)
    bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=.00001)
    bmesh.ops.triangulate(mesh, faces=list(mesh.faces))
    bmesh.ops.dissolve_degenerate(mesh, edges=list(mesh.edges), dist=.00001)
    mesh.to_mesh(part.data)
    mesh.free()
    part.data.update()

v.clear_scene()
root = bpy.data.objects.new("Vovlo 434", None)
bpy.context.collection.objects.link(root)
paint = v.material("Burnt orange enamel", (.54, .125, .030), .22, .36)
glass = v.material("Blue gray window glass", (.055, .119, .143), 0, .27)
amber = v.material("Amber lens", (.91, .29, .015))
headlamp_glass = v.material("Pale fluted headlamp glass", (.66, .72, .69), .12, .29)
headlamp_flute = v.material("Headlamp glass flute", (.44, .53, .51), .20, .29)
headlamp_optic = v.material("Bright headlamp reflector", (.79, .81, .74), .46, .24)
reverse = v.material("Reverse lamp clear", (.75, .81, .78))
ivory = v.material("Ivory plate", (.9, .87, .78))
mirror_glass = v.material("Mirror glass", (.48, .56, .59), .9, .12)

def box(name, location, dimensions, material, bevel=.012):
    return v.cube(name, location, dimensions, material, min(bevel,.40*min(dimensions)), root)

def text(name, value, position, size, facing_rear=False, material=v.METAL):
    label = v.text_obj(name, value, position, size, material, root=root, flat=True)
    label.rotation_euler = (math.pi / 2, 0, math.pi if facing_rear else 0)

def pane(name, outline, seating_offset):
    # Triangulate both skins across the same diagonals on non-planar side glazing.
    if seating_offset[0]:
        inner = [Vector(point) + Vector(seating_offset).normalized() * .005 for point in outline]
        pane_mesh = v.profile_loft(name, [outline, inner], glass, root, close_ends=False)
        bm = bmesh.new()
        bm.from_mesh(pane_mesh.data)
        bm.verts.ensure_lookup_table()
        n = len(outline)
        for i in range(1, n-1):
            bm.faces.new([bm.verts[j] for j in (0, i, i+1)])
            bm.faces.new([bm.verts[j+n] for j in (0, i+1, i)])
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(pane_mesh.data)
        bm.free()
    else:
        v.profile_loft(name, [outline, [(x * .997, y * .997, z - .006) for x, y, z in outline]], glass, root)
    seal = outline
    if name == "Rear quarter window":
        seal = [(x, y+.0035, z+.0015) for x,y,z in outline]
    v.pipe(name + " rubber seal", seal + seal[:1], .015, v.RUBBER, root)
    # Return the gasket to the painted frame behind the glass.
    outer = [Vector(point) for point in outline]
    if seating_offset[0]:
        outer = [point + Vector(seating_offset)*.115 for point in outer]
    v.profile_loft(name + " gasket return", [outer, [
        point + Vector(seating_offset) for point in outer
    ]], v.RUBBER, root, close_ends=False)

# Axial section from the inner sidewall to the outer sidewall.
tire_section = [
    (-.0905, .188), (-.0905, .236), (-.086, .260), (-.077, .276),
    (-.060, .284), (-.047, .286), (-.039, .287), (-.036, .282), (-.032, .282),
    (-.029, .287), (-.005, .287), (-.002, .281), (.002, .281),
    (.005, .287), (.029, .287), (.032, .282), (.036, .282),
    (.039, .287), (.047, .286), (.060, .284), (.077, .276), (.086, .260),
    (.0905, .236), (.0905, .188),
]
tire_rings = []
for x, radius in tire_section:
    ring = []
    for segment in range(144):
        angle = math.tau * segment / 144
        groove_offset = .003 * math.sin(24 * angle) if abs(x) < .045 else 0
        tread_radius = radius
        if .039 <= abs(x) <= .077:
            # Clock the shoulder grooves progressively across the tread.
            phase = angle - 1.7 * (abs(x) - .039)
            channel = max(0.0, math.cos(24 * phase)) ** 9
            depth = .0038 * (1.0 - .65 * (abs(x) - .039) / .038)
            tread_radius -= depth * channel
        ring.append((x + groove_offset, tread_radius * math.cos(angle), tread_radius * math.sin(angle)))
    tire_rings.append(ring)
tire_template = v.profile_loft("Däck med slitbanespår", tire_rings, v.RUBBER, root)

shell = v.mesh_from_rings("Pressed steel body", [
    (-2.04, .705, .28, .65, .781), (-1.97, .787, .25, .714, .823),
    (-1.72, .815, .22, .769, .861), (-1.21, .829, .208, .800, .895),
    (-.73, .832, .203, .829, .914), (.22, .830, .204, .856, .925),
    (1.18, .821, .210, .875, .950), (1.76, .795, .234, .893, .978),
    (1.98, .738, .27, .843, .932), (2.019, .698, .302, .774, .906),
], paint, root, bevel=0)
for side in (-1, 1):
    for y in (-1.215, 1.215):
        cutter = v.cylinder("Arch tool", (side * .84, y, .286), .339, .55, v.RUBBER, vertices=64)
        bpy.context.view_layer.objects.active = shell
        cut = shell.modifiers.new("Wheel opening", "BOOLEAN")
        cut.object = cutter
        cut.operation = "DIFFERENCE"
        cut.material_mode = "TRANSFER"
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
edge = shell.modifiers.new("Soft panel edges", "BEVEL")
edge.width = .015
edge.segments = 3
shell.modifiers.new("Panel normals", "WEIGHTED_NORMAL")

# The raised lip follows the painted sheet immediately above each wheel opening.
body_surface = shell.evaluated_get(bpy.context.evaluated_depsgraph_get())
for side in (-1, 1):
    for axle in (-1.215, 1.215):
        lip = []
        for step in range(45):
            angle = math.pi * step / 44
            y = axle + .345 * math.cos(angle)
            z = .286 + .345 * math.sin(angle)
            hit, point, _, _ = body_surface.ray_cast(
                Vector((side * 1.1, y, z)), Vector((-side, 0, 0))
            )
            if not hit:
                raise RuntimeError(f"Wheel arch lip misses the panel at {y:.3f}, {z:.3f}")
            lip.append(point + Vector((side * .001, 0, 0)))
        v.pipe("Rolled wheel arch lip", lip, .004, paint, root)

# Rolled inner liners follow the arch behind the rotating tires.
liner_finish = v.material("Textured wheelhouse liner", (.027, .030, .031), 0, .86)
for side in (-1, 1):
    for axle in (-1.215, 1.215):
        v.profile_loft("Fixed wheelhouse liner", [
            [(side * x, axle + radius * math.cos(angle), .286 + radius * math.sin(angle))
             for x, radius in [(.559, .342), (.563, .331), (.606, .327),
                               (.765, .329), (.794, .335), (.794, .341)]]
            for angle in (math.pi * step / 48 for step in range(49))
        ], liner_finish, root)

# Sample the finished body so the shut line follows the crown without gaps.
hood_outline = [
    (-.53, -1.985), (.53, -1.985), (.58, -1.95),
    (.628, -.898), (-.628, -.898), (-.58, -1.95),
]
hood_seam = []
for start, end in zip(hood_outline, hood_outline[1:] + hood_outline[:1]):
    steps = max(1, math.ceil(math.dist(start, end) / .035))
    for index in range(steps):
        x, y = Vector(start).lerp(Vector(end), index / steps)
        hit, point, _, _ = body_surface.ray_cast(Vector((x, y, 1.2)), Vector((0, 0, -1)))
        if not hit:
            raise RuntimeError(f"Bonnet outline misses the body at {x:.3f}, {y:.3f}")
        hood_seam.append((x, y, point.z + .0008))
v.pipe("Bonnet shut line", hood_seam + hood_seam[:1], .0032, v.DARK, root)

# Seat the cowl slots on the bonnet's slope below the parked wipers.
for slot in range(-12, 13):
    x = slot * .023
    hit, point, normal, _ = body_surface.ray_cast(
        Vector((x, -.977, 1.2)), Vector((0, 0, -1))
    )
    if not hit:
        raise RuntimeError("Cowl vent misses the bonnet")
    vent = box("Cowl air slot", point + normal * .0006,
               (.010, .051, .003), v.RUBBER, .001)
    across = Vector((0, 1, 0)).cross(normal).normalized()
    vent.rotation_euler = Matrix((across, normal.cross(across), normal)).transposed().to_euler()

# Washer jets sit just ahead of the cowl and point toward the windscreen.
for x in (-.337, .337):
    hit, point, normal, _ = body_surface.ray_cast(
        Vector((x, -1.064, 1.2)), Vector((0, 0, -1))
    )
    if not hit:
        raise RuntimeError("Windscreen washer misses the bonnet")
    across = Vector((0, 1, 0)).cross(normal).normalized()
    orientation = Matrix((across, normal.cross(across), normal)).transposed()
    for name, offset, dimensions, finish, bevel in [
        ("Washer mounting gasket", (0, 0, .001), (.031, .035, .004), v.RUBBER, .0015),
        ("Washer nozzle housing", (0, 0, .008), (.023, .027, .014), v.DARK, .005),
        ("Washer nozzle outlet", (0, .0155, .009), (.010, .002, .004), v.RUBBER, .0007),
    ]:
        part = box(name, point + orientation @ Vector(offset), dimensions, finish, bevel)
        part.rotation_euler = orientation.to_euler()

# Project the lower hatch perimeter onto the tail panel and the sloped deck.
hatch_outline = [
    (-.622, .728), (.622, .728), (.650, .752), (.650, .816),
    (.610, .881), (.530, .925), (0, .959), (-.530, .925),
    (-.610, .881), (-.650, .816), (-.650, .752),
]
hatch_seam = []
for start, end in zip(hatch_outline, hatch_outline[1:] + hatch_outline[:1]):
    steps = max(1, math.ceil(math.dist(start, end) / .020))
    for index in range(steps):
        x, z = Vector(start).lerp(Vector(end), index / steps)
        hit, point, normal, _ = body_surface.ray_cast(Vector((x, 2.3, z)), Vector((0, -1, 0)))
        if not hit:
            raise RuntimeError(f"Hatch edge misses the body at {x:.3f}, {z:.3f}")
        hatch_seam.append(point + normal * .001)
v.pipe("Lower hatch shut line", hatch_seam + hatch_seam[:1], .0032, v.DARK, root)

def cabin_section(y, width, sill, gutter, roof):
    return [(-width, y, sill), (-width * .88, y, gutter),
            (-width * .72, y, roof - .012), (0, y, roof),
            (width * .72, y, roof - .012), (width * .88, y, gutter), (width, y, sill)]

cabin = v.mesh_from_rings("Painted hatchback cabin", [
    (-.817, .753, .895, .911, .933), (-.35, .722, .907, 1.31, 1.379),
    (-.17, .715, .911, 1.405, 1.443), (.54, .700, .923, 1.421, 1.452),
    (.90, .696, .939, 1.384, 1.410), (1.46, .730, .958, 1.045, 1.082),
    (1.58, .714, .934, .976, 1.012),
], paint, root, .015, cabin_section)
for side in (-1, 1):
    # Taper the gutter where the roof starts to slope into the pillars.
    v.profile_loft("Roof drip rail", [
        [(side * (x + offset * width), y, z + height * depth)
         for offset, height in [(-2, 0), (.68, 0), (1, .34),
                                (.86, 1), (.43, 1), (.28, .48), (-2, .48)]]
        for y, x, z, width, depth in [
            (-.255, .628, 1.390, .011, .004), (-.182, .626, 1.415, .027, .009),
            (.120, .622, 1.423, .030, .009), (.539, .613, 1.428, .029, .009),
            (.736, .611, 1.409, .026, .008), (.866, .609, 1.389, .015, .005),
        ]
    ], paint, root)
windscreen = [(x, y - .056, z) for x, y, z in [
    (-.654, -.824, .939), (.654, -.824, .939), (.601, -.285, 1.399),
    (.522, -.243, 1.425), (-.522, -.243, 1.425), (-.601, -.285, 1.399),
]]
pane("Windscreen", windscreen, (0, .078, 0))
hatch_window = [(-.626, 1.512, 1.054), (-.560, .961, 1.390),
                (.560, .961, 1.390), (.626, 1.512, 1.054)]
pane("Hatch glass", hatch_window, (0, -.086, 0))
heater = v.material("Copper heater trace", (.20, .11, .065), .24, .54)
heater_rows = []
for row in range(7):
    t = (row + 1) / 9
    y = 1.512 + (.961 - 1.512) * t + .004
    z = 1.054 + (1.390 - 1.054) * t + .004
    width = .626 + (.560 - .626) * t - .039
    heater_rows.append((width, y, z))
    v.pipe("Rear heater trace", [(-width, y, z), (width, y, z)], .0012, heater, root)
for side in (-1, 1):
    v.pipe("Rear heater bus bar", [(side * width, y, z) for width, y, z in heater_rows],
           .002, heater, root)

# Seat the fuel filler on the right rear quarter at the local panel angle.
hit, filler_surface, filler_normal, _ = body_surface.ray_cast(
    Vector((1.1, 1.69, .762)), Vector((-1, 0, 0))
)
if not hit:
    raise RuntimeError("Fuel filler misses the rear quarter panel")
for name, radius, depth, offset, finish in [
    ("Fuel filler surround", .055, .030, -.008, v.RUBBER),
    ("Fuel cap", .044, .015, .009, v.DARK),
]:
    filler = v.cylinder(name, filler_surface + filler_normal * offset, radius, depth,
                        finish, axis_x=False, vertices=40, root=root)
    filler.rotation_euler = filler_normal.to_track_quat('Z', 'Y').to_euler()
lock = box("Fuel cap grip", filler_surface + filler_normal * .018,
           (.055, .013, .009), v.RUBBER, .003)
lock.rotation_euler = filler.rotation_euler

def tail_corner_recess(x):
    # Keep the inner lenses square to the back and sweep the outer lens toward the side.
    return .55 * max(0, x - .65) + .45 * max(0, x - .72)

door_window = [(.754, -.744, .957), (.720, .377, .969),
               (.634, .359, 1.413), (.631, -.172, 1.410), (.663, -.270, 1.356)]
quarter_window = [(.718, .448, .970), (.747, 1.334, .988),
                  (.710, 1.370, 1.060), (.621, .857, 1.384), (.628, .435, 1.413)]
for side in (-1, 1):
    def side_pane(name, points):
        pane(name, [(side * x, y, z) for x, y, z in points], (-side * .075, 0, 0))
    side_pane("Door window", door_window)
    side_pane("Rear quarter window", quarter_window)
    door_outline = [
        (-.731, .896), (-.700, .769), (-.698, .35), (-.656, .303),
        (.345, .303), (.411, .375), (.449, .742), (.425, .914),
    ]
    door_seam = []
    for segment, (start, end) in enumerate(zip(door_outline, door_outline[1:])):
        steps = math.ceil(math.dist(start, end) / .005)
        for index in range(1 if segment else 0, steps + 1):
            y, z = Vector(start).lerp(Vector(end), index / steps)
            hit, point, _, _ = body_surface.ray_cast(
                Vector((side * 1.1, y, z)), Vector((-side, 0, 0))
            )
            if not hit:
                raise RuntimeError(f"Door edge misses the body at {y:.3f}, {z:.3f}")
            door_seam.append(point + Vector((side * .0017, 0, 0)))
    v.pipe("Door shut line", door_seam, .003, v.RUBBER, root)
    for center, length in [(-1.67, .42), (-.12, 1.04), (.65, .40), (1.72, .26)]:
        molding_rings = []
        bright_edge = []
        steps = math.ceil(length / .035)
        for index in range(steps + 1):
            y = center + length * (index / steps - .5)
            hit, point, _, _ = body_surface.ray_cast(
                Vector((side * 1.1, y, .600)), Vector((-side, 0, 0))
            )
            if not hit:
                raise RuntimeError(f"Side molding misses the body at {y:.3f}")
            projection = .008 if index in (0, steps) else .016
            molding_rings.append([
                (point.x + side * depth, y, .600 + height)
                for depth, height in [(-.012, -.014), (projection - .004, -.014),
                                      (projection, -.008), (projection, .008),
                                      (projection - .004, .014), (-.012, .014)]
            ])
            if 0 < index < steps:
                bright_edge.append((point.x + side * (projection + .001), y, .608))
        v.profile_loft("Side rubbing strip", molding_rings, v.DARK, root)
        v.pipe("Bright side molding", bright_edge, .0035, v.METAL, root)
    hit, handle_seat, panel_normal, _ = body_surface.ray_cast(
        Vector((side * 1.1, .274, .805)), Vector((-side, 0, 0))
    )
    if not hit:
        raise RuntimeError("Door handle misses the side panel")
    handle_rotation = Vector((side, 0, 0)).rotation_difference(panel_normal)
    for name, offset, size, finish, bevel in [
        ("Door handle gasket", (.004, 0, 0), (.024, .151, .060), v.RUBBER, .008),
        ("Door handle bezel", (.016, 0, 0), (.010, .135, .048), v.METAL, .004),
        ("Door handle recess", (.021, 0, 0), (.006, .118, .035), v.RUBBER, .003),
        ("Door release lever", (.027, -.014, .004), (.009, .078, .015), v.METAL, .003),
        ("Door key slot", (.031, .039, 0), (.003, .003, .009), v.RUBBER, .001),
    ]:
        position = handle_seat + handle_rotation @ Vector((side * offset[0], offset[1], offset[2]))
        handle_part = box(name, position, size, finish, bevel)
        handle_part.rotation_euler = handle_rotation.to_euler()
    cylinder_position = handle_seat + handle_rotation @ Vector((side * .026, .039, 0))
    key_cylinder = v.cylinder("Door lock cylinder", cylinder_position, .008, .008,
                              v.METAL, axis_x=False, vertices=24, root=root)
    key_cylinder.rotation_euler = panel_normal.to_track_quat('Z', 'Y').to_euler()
    box("Mirror mounting gasket", (side * .743, -.593, .982), (.029, .091, .053), v.RUBBER)
    v.pipe("Mirror pedestal", [(side * .747, -.596, .985), (side * .806, -.586, 1.021)],
           .022, v.DARK, root)
    mirror_outline = [(-.82, -1), (.76, -1), (1, -.68), (1, .64),
                      (.74, 1), (-.76, 1), (-1, .66), (-1, -.70)]
    v.profile_loft("Door mirror shell", [
        [(side * (.843 + x * width), y, 1.062 + z * height) for x, z in mirror_outline]
        for y, width, height in [
            (-.644, .056, .035), (-.618, .080, .049), (-.546, .087, .052),
            (-.518, .083, .049), (-.517, .071, .039), (-.531, .070, .038),
        ]
    ], v.DARK, root)
    v.profile_loft("Mirror glass insert", [
        [(side * (.843 + x * .070), y, 1.062 + z * .038) for x, z in mirror_outline]
        for y in (-.534, -.527)
    ], mirror_glass, root)
    for slot in range(5):
        y = 1.390 - slot * .047
        z = 1.066 + slot * .032
        hit, seat, normal, _ = cabin.ray_cast((side*1.1,y,z),(-side,0,0))
        if not hit:
            raise RuntimeError("Rear vent misses the quarter pillar")
        along = normal.cross(Vector((0,0,1))).normalized()
        orientation = Matrix((along, normal.cross(along), normal)).transposed()
        for name, lift, size, finish in (
            ("Quarter pillar vent lip", .0028, (.046,.014,.009), v.DARK),
            ("Quarter pillar vent opening", .009, (.037,.008,.002), v.BLACK),
        ):
            vent = box(name,seat+normal*lift,size,finish,.0015)
            vent.rotation_euler = orientation.to_euler()
    box("Front lamp gasket", (side*.545, -2.004, .702), (.270, .060, .187), v.RUBBER)
    box("Front lamp bright frame", (side*.545, -2.035, .707), (.254, .028, .173), v.METAL)
    box("Headlight lens", (side * .545, -2.055, .708), (.239, .035, .151),
        headlamp_glass, .011)
    optic_angles = [step * math.tau / 48 for step in range(48)]
    v.profile_loft("Circular headlamp optic rim", [
        [(side * .542 + radius * math.cos(angle), depth,
          .710 + radius * math.sin(angle)) for angle in optic_angles]
        for depth, radius in [(-2.073, .052), (-2.077, .049),
                              (-2.077, .044), (-2.073, .042)]
    ], headlamp_optic, root, close_ends=False)
    for flute in range(-9, 10):
        box("Vertical headlamp flute", (side * (.545 + flute * .0114), -2.0734, .708),
            (.0018, .004, .135), headlamp_flute, .0008)
    # The amber lens starts alongside the headlamp and tapers into the fender.
    indicator_stations = [(.674, -2.060, .061)]
    for rib in range(9):
        for phase, relief in [(.15, 0), (.52, .0024), (.84, 0)]:
            t = (rib + phase) / 9
            indicator_stations.append((.674 + .104 * t, -2.077 + .156 * t**2 - relief,
                                       .069 - .013 * t))
    indicator_stations.append((.778, -1.917, .041))
    v.profile_loft("Front amber indicator", [
        [(side * x, y + inset, .703 + half_height * level)
         for inset, level in [(0, -.82), (0, .82), (.008, 1),
                              (.038, 1), (.038, -1), (.008, -1)]]
        for x, y, half_height in indicator_stations
    ], amber, root)
    hit, repeater_seat, repeater_normal, _ = body_surface.ray_cast(
        Vector((side * 1.1, -1.58, .754)), Vector((-side, 0, 0))
    )
    if not hit:
        raise RuntimeError("Side indicator misses the front fender")
    repeater_rotation = Vector((side, 0, 0)).rotation_difference(repeater_normal).to_euler()
    for name, projection, size, finish in [
        ("Side indicator gasket", .004, (.018, .071, .035), v.RUBBER),
        ("Side indicator lens", .014, (.013, .059, .026), amber),
    ]:
        repeater = box(name, repeater_seat + repeater_normal * projection, size, finish, .004)
        repeater.rotation_euler = repeater_rotation
    v.profile_loft("Rear lamp carrier", [
        [(side * x, y - tail_corner_recess(x), z)
         for y, z in [(1.976, .552), (2.037, .552), (2.053, .567),
                      (2.053, .687), (2.037, .702), (1.976, .702)]]
        for x in (.337, .355, .65, .72, .756)
    ], v.RUBBER, root)
    # The seal follows the carrier's rounded outer corner and separates it from the paint.
    seal_outline = [
        (.344,.565),(.357,.557),(.650,.557),(.720,.557),(.748,.565),
        (.752,.580),(.752,.675),(.742,.690),(.720,.697),(.650,.697),
        (.357,.697),(.344,.689),(.343,.675),(.343,.580),(.344,.565),
    ]
    v.pipe("Rear lamp perimeter seal",[
        (side*x,2.046-tail_corner_recess(x),z) for x,z in seal_outline
    ],.003,v.BLACK,root)
    for name, x, width, ribs, finish in [
        ("Tail lamp position lens", .491, .102, 7, v.TAIL_LAMP),
        ("Tail lamp brake lens", .607, .124, 9, v.TAIL_LAMP),
        ("Rear indicator lens", .715, .069, 6, amber),
        ("Reversing lens", .400, .068, 6, reverse),
    ]:
        # Mold the flutes into the lens itself so they light with the lens.
        sections = [(-.5, 0, .83)]
        for rib in range(ribs):
            for offset, relief in [(.15, 0), (.5, .0027), (.85, 0)]:
                sections.append(((rib + offset) / ribs - .5, relief, 1))
        sections.append((.5, 0, .83))
        v.profile_loft(name, [
            [(side * (x + width * offset), y - tail_corner_recess(x + width * offset),
              .627 + z * height)
             for y, z in [
                 (2.043, -.060), (2.060 + relief, -.065),
                 (2.069 + relief, -.052), (2.069 + relief, .052),
                 (2.060 + relief, .065), (2.043, .060),
             ]]
            for offset, relief, height in sections
        ], finish, root)
    for y in (-1.215, 1.215):
        tire = tire_template.copy()
        bpy.context.collection.objects.link(tire)
        tire.location = (side * .699, y, .287)
        rim = v.cylinder("Pressed steel wheel rim", (side * .790, y, .287),
                         .183, .040, v.METAL, vertices=64, root=root)
        for n in range(10):
            angle = math.tau * n / 10
            cutter = v.cube("Rim ventilation tool",
                            (side * .790, y + .133 * math.cos(angle), .287 + .133 * math.sin(angle)),
                            (.065, .028, .042), None, .008)
            cutter.rotation_euler.x = angle
            bpy.context.view_layer.objects.active = rim
            opening = rim.modifiers.new("Pressed ventilation opening", "BOOLEAN")
            opening.operation = "DIFFERENCE"
            opening.object = cutter
            bpy.ops.object.modifier_apply(modifier=opening.name)
            bpy.data.objects.remove(cutter, do_unlink=True)
        finish_wheel_rim(rim)
        v.cylinder("Wheel hub cap", (side * .814, y, .287),
                   .067, .026, v.DARK, vertices=40, root=root)
        for n in range(4):
            angle = math.tau * n / 4
            v.cylinder("Wheel lug nut", (side*.828, y+.045*math.cos(angle), .287+.045*math.sin(angle)),
                       .008, .007, v.METAL, vertices=6, root=root)

        # Place the valve between two vents on the outer rim shoulder.
        valve_angle = math.tau / 20
        valve_base = Vector((side * .807, y + .161 * math.cos(valve_angle),
                             .287 + .161 * math.sin(valve_angle)))
        valve_axis = Vector((side, -.26 * math.cos(valve_angle),
                             -.26 * math.sin(valve_angle))).normalized()
        for name, offset, radius, depth, finish in [
            ("Tire valve stem", .011, .005, .022, v.RUBBER),
            ("Tire valve cap", .025, .0055, .010, v.DARK),
        ]:
            valve = v.cylinder(name, valve_base + valve_axis * offset, radius, depth,
                               finish, axis_x=False, vertices=16, root=root)
            valve.rotation_euler = valve_axis.to_track_quat('Z', 'Y').to_euler()

for side in (-1, 1):
    v.profile_loft("Rear rubber mud flap", [
        [(side * x, y + depth, z) for x, depth in [
            (inner, -.007), (outer, -.007), (outer, .007), (inner, .007)
        ]]
        for z, y, inner, outer in [
            (.112, 1.598, .614, .772), (.125, 1.593, .597, .789),
            (.235, 1.575, .588, .795), (.361, 1.556, .582, .785),
        ]
    ], v.RUBBER, root)
    box("Rear mud flap bracket", (side * .682, 1.564, .347),
        (.190, .026, .033), v.DARK, .003)

bpy.data.objects.remove(tire_template, do_unlink=True)

# Layer the molded frame, floating slats and a recessed radiator face.
grille_outline = [(-.96, -1), (.96, -1), (1, -.72), (1, .72),
                  (.96, 1), (-.96, 1), (-1, .72), (-1, -.72)]
v.profile_loft("Grille surround", [
    [(x * width, y, .710 + z * height) for x, z in grille_outline]
    for y, width, height in [
        (-2.025, .419, .095), (-2.082, .419, .095), (-2.093, .411, .087),
        (-2.093, .396, .072), (-2.054, .391, .069),
    ]
], v.DARK, root, close_ends=False)
# Two recessed fasteners anchor the top rim of the removable grille.
for x in (-.335, .335):
    for name, radius, y, finish in (
        ("Grille fastener recess", .009, -2.093, v.RUBBER),
        ("Grille fastener head", .0055, -2.095, v.METAL),
    ):
        fastener = v.cylinder(name, (x,y,.789), radius,.003,finish,
                              axis_x=False,vertices=16,root=root)
        fastener.rotation_euler.x = math.pi / 2
    box("Grille fastener slot", (x,-2.097,.789), (.007,.0012,.0014), v.DARK, .0003)
box("Grille recessed radiator", (0, -2.041, .710), (.792, .026, .143), v.RUBBER, .005)
for x in (-.30, -.20, -.10, 0, .10, .20, .30):
    box("Grille vertical support", (x, -2.061, .710), (.006, .018, .143), v.DARK, .001)
for z in (.650, .674, .698, .722, .746, .770):
    slat = box("Grille horizontal blade", (0, -2.075, z), (.795, .031, .008), v.DARK, .002)
    slat.rotation_euler.x = .13
box("Vovlo grille medallion", (0, -2.096, .709), (.101, .017, .081), v.METAL)
box("Vovlo grille enamel", (0, -2.107, .709), (.081, .010, .064), v.POLICE_BLUE)
plate_face = v.material("Reflective registration enamel", (.93, .92, .88), .06, .42)
plate_ink = v.material("Pressed black registration", (.016, .018, .019), 0, .65)
for y, sign, z in [(-2.058, -1, .430), (2.053, 1, .405)]:
    # The centre projects beyond the body, while the ends follow the fenders.
    bumper_stations = [(-.810, -.150), (-.808, -.058), (-.792, .030),
                       (-.757, .083), (-.692, .112), (-.530, .119),
                       (.530, .119), (.692, .112), (.757, .083),
                       (.792, .030), (.808, -.058), (.810, -.150)]
    v.profile_loft("Wraparound bumper", [
        [(x, y + sign * (reach - inset), z + height)
         for inset, height in [(0, -.059), (0, .051), (.020, .083),
                               (.055, .094), (.174, .082), (.174, -.071),
                               (.059, -.092), (.021, -.082)]]
        for x, reach in bumper_stations
    ], v.DARK, root)
    v.pipe("Bumper bright line",
           [(x, y + sign * (reach + .004), z + .031)
            for x, reach in bumper_stations], .005, v.METAL, root)
    box("Plate mount", (0, y + sign * .126, z + .011), (.474, .025, .112), v.RUBBER)
    box("Rear registration plate" if sign > 0 else "Registration plate",
        (0, y + sign * .142, z + .011), (.451, .015, .092), plate_face, .006)
    plate_letters = v.text_obj("Registration", "HVK 434",
                               (sign * .173, y + sign * .151, z - .017),
                               .075, plate_ink, root=root, compact=True)
    plate_letters.rotation_euler = (math.pi / 2, 0, math.pi if sign > 0 else 0)
    for x in (-.207, .207):
        screw = v.cylinder("Number plate fastener", (x, y + sign * .151, z + .011),
                          .005, .004, v.METAL, axis_x=False, vertices=16, root=root)
        screw.rotation_euler.x = math.pi / 2
# A shallow lower apron wraps back toward the front wheel openings.
v.profile_loft("Front lower apron", [
    [(x, y + setback, z) for y, z in [
        (-2.074, .366), (-2.092, .286), (-2.103, .258),
        (-2.073, .233), (-1.957, .246), (-1.952, .374),
    ]]
    for x, setback in [
        (-.746, .110), (-.709, .056), (-.633, .012), (-.520, 0),
        (.520, 0), (.633, .012), (.709, .056), (.746, .110),
    ]
], v.DARK, root)
tow_eye = [(-.32, -2.071, .248), (-.32, -2.136, .244),
           (-.32, -2.152, .219), (-.32, -2.127, .200),
           (-.32, -2.067, .213)]
v.pipe("Front tow eye", tow_eye + tow_eye[:1], .007, v.METAL, root)
# The rear recovery eye hangs from the valance opposite the exhaust.
box("Rear tow eye mounting plate", (.535, 2.075, .282), (.082, .115, .022),
    v.DARK, .005)
rear_tow_eye = [
    (.535, 2.055, .273), (.535, 2.107, .267), (.535, 2.153, .247),
    (.535, 2.173, .224), (.535, 2.165, .205), (.535, 2.144, .199),
    (.535, 2.119, .210), (.535, 2.067, .245),
]
v.pipe("Rear tow eye", rear_tow_eye + rear_tow_eye[:1], .008, v.METAL, root)
for x in (.508, .562):
    v.cylinder("Rear tow eye mounting bolt", (x, 2.090, .268), .006, .010,
               v.METAL, axis_x=False, vertices=6, root=root)
for x in (-.145, .145):
    box("Rear plate lamp housing", (x, 2.180, .481), (.092, .031, .026), v.DARK, .004)
    # Mold the narrow optical ribs into the diffuser so they light together.
    diffuser_stations = [(-.037,.004,.003)]
    for rib in range(-3, 4):
        offset = rib * .009
        diffuser_stations.extend([(offset-.004,.005,.004),
                                  (offset,.007,.005),
                                  (offset+.004,.005,.004)])
    diffuser_stations.append((.037,.004,.003))
    v.profile_loft("Rear plate lamp diffuser", [
        [(x+offset,2.193+depth,.469+height) for depth,height in (
            (-.005,-.003),(reach-.002,-drop),(reach,-drop+.002),
            (reach,.003),(-.005,.003))]
        for offset,reach,drop in diffuser_stations
    ],ivory,root)
# Fold the pressed end seams into the casing profile so they follow the shell.
muffler_finish = v.material("Aluminised silencer steel", (.32, .33, .32), .62, .47)
silencer_sections = [
    (1.505, .087, .040), (1.514, .113, .052), (1.522, .117, .054),
    (1.530, .111, .050), (1.747, .111, .050), (1.755, .117, .054),
    (1.763, .113, .052), (1.772, .087, .040),
]
v.profile_loft("Rear silencer pressed shell", [
    [(-.425 + width * math.cos(angle), y, .168 + height * math.sin(angle))
     for angle in (math.tau * step / 32 for step in range(32))]
    for y, width, height in silencer_sections
], muffler_finish, root, unwrap=True)
v.pipe("Rear silencer inlet", [
    (-.29, 1.31, .213), (-.33, 1.39, .186), (-.40, 1.46, .169), (-.425, 1.52, .168),
], .022, muffler_finish, root)
# Turn the rolled end back into the tube so the outlet remains open.
exhaust_stations = [
    (1.766, -.46, .168, .025), (1.86, -.46, .20, .025),
    (1.98, -.46, .247, .025),
    (2.202, -.48, .248, .027), (2.213, -.48, .248, .025),
    (2.213, -.48, .248, .021),
]
v.profile_loft("Rolled exhaust outlet", [
    [(x + radius * math.cos(angle), y, z + radius * math.sin(angle))
     for angle in (math.tau * step / 32 for step in range(32))]
    for y, x, z, radius in exhaust_stations
], v.METAL, root, close_ends=False)
v.profile_loft("Dark exhaust bore", [
    [(-.48 + radius * math.cos(angle), y, .248 + radius * math.sin(angle))
     for angle in (math.tau * step / 32 for step in range(32))]
    for y, radius in [(2.213, .021), (2.201, .020), (2.102, .020)]
], v.RUBBER, root, close_ends=False)
v.cylinder("Exhaust bore shadow", (-.48, 2.103, .248), .0185, .005,
           v.RUBBER, axis_x=False, vertices=32, root=root).rotation_euler.x = math.pi / 2
badge_finish = v.material("Satin hatch lettering", (.64, .66, .65), .35, .38)
badge_backing = v.material("Textured charcoal badge backing", (.036, .040, .038), .1, .53)
for name, x, width in (("Vovlo", .49087548, .18424901), ("434", -.45879099, .09045999)):
    box(f"{name} hatch badge backing", (x, 2.025, .822391), (width, .014, .0497), badge_backing, .004)
box("Hatch latch gasket", (0, 2.018, .782), (.072, .015, .078), v.RUBBER, .006)
box("Hatch latch surround", (0, 2.029, .782), (.058, .013, .067), badge_finish, .004)
box("Hatch latch insert", (0, 2.036, .782), (.045, .009, .055), v.DARK, .003)
latch_cylinder = v.cylinder("Hatch lock cylinder", (0, 2.042, .793), .011, .009,
                            badge_finish, axis_x=False, vertices=24, root=root)
latch_cylinder.rotation_euler.x = math.pi / 2
box("Hatch lock key slot", (0, 2.047, .793), (.011, .003, .003), v.RUBBER, .001)
box("Hatch release paddle", (0, 2.043, .766), (.031, .010, .014), v.RUBBER, .002)
for x in (-.49, .17):
    mount = Vector((x, -.913, .932))
    v.cylinder("Wiper pivot", mount - Vector((0, 0, .004)), .023, .029, v.RUBBER,
               axis_x=False, vertices=20, root=root)
    # Use the windscreen rake for the rubber edge and its supporting frame.
    blade_points = []
    for offset, height in [(.015, .978), (.105, .988), (.215, 1.002), (.340, 1.018)]:
        glass_y = -.880 + (.539 / .460) * (height - .939)
        blade_points.append(Vector((x + offset, glass_y - .008, height)))
    v.pipe("Parked wiper blade", blade_points, .005, v.RUBBER, root)
    frame_points = [
        blade_points[0].lerp(blade_points[1], .045) + Vector((0,-.006,.002)), blade_points[1] + Vector((0, -.011, 0)),
        blade_points[2] + Vector((0, -.011, 0)), blade_points[3].lerp(blade_points[2], .035) + Vector((0,-.006,.002)),
    ]
    v.pipe("Wiper blade frame", frame_points, .0045, v.DARK, root)
    v.pipe("Parked wiper arm", [mount, mount + Vector((.037, .022, .035)),
                              frame_points[1].lerp(frame_points[2], .5)],
           .007, v.DARK, root)
# The rear washer aims down the hatch glass from the painted roof edge.
hit, washer_seat, washer_normal, _ = cabin.ray_cast(
    Vector((.126, .878, 1.7)), Vector((0, 0, -1))
)
if not hit:
    raise RuntimeError("Rear washer misses the roof edge")
across = Vector((0, 1, 0)).cross(washer_normal).normalized()
washer_basis = Matrix((across, washer_normal.cross(across), washer_normal)).transposed()
for name, offset, size, finish, bevel in [
    ("Rear washer seal", (0, 0, .001), (.025, .031, .004), v.RUBBER, .0015),
    ("Rear washer housing", (0, 0, .007), (.020, .023, .012), v.DARK, .004),
    ("Rear washer outlet", (0, .0135, .007), (.008, .002, .004), v.RUBBER, .0006),
]:
    part = box(name, washer_seat + washer_basis @ Vector(offset), size, finish, bevel)
    part.rotation_euler = washer_basis.to_euler()

rear_wiper_base = Vector((.126, 1.514, 1.060))
rear_wiper_axis = Vector((0, .336, .551)).normalized()
rear_spindle = v.cylinder("Rear wiper spindle", rear_wiper_base, .018, .018, v.RUBBER,
                          axis_x=False, vertices=24, root=root)
rear_spindle.rotation_euler = rear_wiper_axis.to_track_quat('Z', 'Y').to_euler()
rear_blade = [
    Vector((x, 1.512 - .551 * (z - 1.054) / .336 + .009, z))
    for x, z in [(-.379, 1.101), (-.265, 1.102), (-.105, 1.107), (.005, 1.112)]
]
v.pipe("Rear wiper rubber edge", rear_blade, .004, v.RUBBER, root)
rear_frame = [rear_blade[0].lerp(rear_blade[1], .035) + rear_wiper_axis * .005, rear_blade[1] + rear_wiper_axis * .008,
              rear_blade[2] + rear_wiper_axis * .008, rear_blade[3].lerp(rear_blade[2], .035) + rear_wiper_axis * .005]
v.pipe("Rear wiper blade frame", rear_frame, .004, v.DARK, root)
v.pipe("Rear wiper arm", [rear_wiper_base + rear_wiper_axis * .009,
                         (.057, 1.495, 1.085), rear_frame[1].lerp(rear_frame[2], .5)],
       .006, v.DARK, root)
box("Roof aerial gasket", (0, -.130, 1.446), (.038, .054, .018), v.RUBBER, .008)
aerial_stations = [
    (-.132, 1.452, .014), (-.124, 1.465, .013), (-.115, 1.477, .009),
    (-.108, 1.485, .006), (.118, 1.748, .003), (.125, 1.755, .0015),
]
v.profile_loft("Tapered roof aerial", [
    [(radius * math.cos(angle), y + radius * .76 * math.sin(angle),
      z - radius * .65 * math.sin(angle))
     for angle in (math.tau * segment / 20 for segment in range(20))]
    for y, z, radius in aerial_stations
], v.DARK, root)
box("Roof aerial collar", (0, -.121, 1.459), (.027, .026, .008), v.METAL, .003)

def cut_cabin_opening(outline, depth):
    cutter = v.profile_loft("Window opening tool",
                            [outline, [Vector(point) + depth for point in outline]], paint, root)
    cut = cabin.modifiers.new("Window opening", "BOOLEAN")
    cut.object = cutter
    bpy.context.view_layer.objects.active = cabin
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


# Leave the painted frames behind the gaskets and open the cabin behind the glazing.
opening = [(x * .96, y - .04, 1.18 + (z - 1.18) * .94) for x, y, z in windscreen]
cut_cabin_opening(opening, Vector((0, 1.20, 0)))
opening = [(x * .96, y + .045, 1.22 + (z - 1.22) * .92) for x, y, z in hatch_window]
cut_cabin_opening(opening, Vector((0, -.94, 0)))
for side in (-1, 1):
    for outline, center_y in [(door_window, -.18), (quarter_window, .83)]:
        opening = [(side * (x + .055), center_y + (y - center_y) * .96, 1.18 + (z - 1.18) * .94)
                   for x, y, z in outline]
        cut_cabin_opening(opening, Vector((-side * .52, 0, 0)))

# Cabin furnishings sit below the window sills, with headrests visible through the glass.
footwell = v.mesh_from_rings("Passenger compartment cutter", [
    (-.647,.617,.385,1.08,1.11),(-.47,.665,.385,1.10,1.13),
    (.86,.660,.385,1.10,1.13),(1.38,.575,.415,1.05,1.08),
], paint, root, bevel=0)
for panel in (shell, cabin):
    if panel is cabin:
        # Bury the upper cut edge behind the lower sill without a shared plane.
        footwell.scale.x = 1.012
        footwell.scale.y = 1.008
    cavity = panel.modifiers.new("Passenger compartment", "BOOLEAN")
    cavity.operation = "DIFFERENCE"
    cavity.object = footwell
    panel.modifiers.move(len(panel.modifiers)-1, 0)
    bpy.context.view_layer.objects.active = panel
    bpy.ops.object.modifier_apply(modifier=cavity.name)
bpy.data.objects.remove(footwell, do_unlink=True)

seat_cloth = v.material("Brown woven seat cloth", (.15, .088, .052), 0, .86)
seat_insert = v.material("Warm brown seat insert", (.22, .137, .080), 0, .91)
shelf_felt = v.material("Charcoal luggage shelf felt", (.045, .035, .028), 0, .93)
box("Cabin carpet", (0,.21,.401), (1.22,1.57,.026), shelf_felt, .007)
for x in (-.355, .355):
    box("Front seat cushion", (x, -.14, .59), (.43, .44, .105), seat_cloth, .048)
    backrest = box("Front seat back", (x, .125, .83), (.44, .115, .46), seat_cloth, .044)
    backrest.rotation_euler.x = -.14
    insert = box("Front seat cloth insert", (x, .068, .82), (.31, .023, .32), seat_insert, .011)
    insert.rotation_euler.x = backrest.rotation_euler.x
    for side in (-1, 1):
        rail = box("Front seat slider rail", (x+side*.143,-.126,.434),
                   (.044,.358,.051), v.DARK,.009)
        box("Front seat slider riser", (rail.location.x,-.093,.493),
            (.062,.256,.100), v.DARK,.009)
        bolster = box("Front seat padded side bolster", (x+side*.176,.070,.817),
                      (.082,.070,.315), seat_cloth,.028)
        bolster.rotation_euler.x = backrest.rotation_euler.x
    headrest_path = [Vector((x+dx,.151,z)) for dx,z in (
        (-.083,1.025),(-.083,1.109),(-.077,1.138),(-.057,1.155),
        (-.027,1.162),(.027,1.162),(.057,1.155),(.077,1.138),
        (.083,1.109),(.083,1.025),
    )]
    headrest_sections = []
    for index, center in enumerate(headrest_path):
        tangent = (headrest_path[min(index+1,len(headrest_path)-1)] -
                   headrest_path[max(0,index-1)]).normalized()
        across = tangent.cross(Vector((0,1,0)))
        headrest_sections.append([
            center + .027 * math.cos(angle) * across + Vector((0,.042*math.sin(angle),0))
            for angle in (math.tau*i/20 for i in range(20))
        ])
    v.profile_loft("Open padded front headrest", headrest_sections, seat_cloth, root, unwrap=True)
for x in (-.287, .287):
    box("Rear individual seat cushion", (x, .684, .64), (.515, .39, .118), seat_cloth, .051)
    backrest = box("Rear individual backrest", (x, .895, .822), (.508, .13, .35), seat_cloth, .047)
    backrest.rotation_euler.x = -.11
    inset = box("Rear individual cloth insert", (x, .831, .823),
                (.334, .024, .242), seat_insert, .011)
    inset.rotation_euler.x = -.11
box("Luggage shelf", (0, 1.20, .988), (1.20, .50, .043), shelf_felt, .018)

dashboard = v.material("Matte brown dashboard vinyl", (.055, .041, .030), 0, .78)
door_vinyl = v.material("Cabin door textured vinyl", (.105,.067,.042), 0,.82)
for side in (-1, 1):
    box("Interior door card", (side*.653,-.117,.678),
        (.064,1.010,.421), door_vinyl,.023)
    box("Interior door cloth insert", (side*.616,-.097,.751),
        (.021,.744,.173), seat_insert,.007)
    box("Door inner window sill", (side*.639,-.115,.891),
        (.080,.967,.031), dashboard,.011)
    for y in (-.310,.014):
        box("Interior door pull mount", (side*.597,y,.740),
            (.062,.070,.062), dashboard,.013)
    box("Interior padded door pull", (side*.560,-.148,.744),
        (.054,.363,.067), door_vinyl,.018)
    box("Door pocket outer lip", (side*.585,-.125,.546),
        (.024,.609,.085), door_vinyl,.008)
    box("Door pocket bottom", (side*.604,-.126,.508),
        (.052,.610,.030), dashboard,.007)
    for y in (-.420,.171):
        box("Door pocket end", (side*.604,y,.552),
            (.052,.027,.090), door_vinyl,.007)
    v.cylinder("Window crank base", (side*.614,-.439,.737),
               .029,.028,dashboard,True,20,root)
    crank = box("Window crank lever", (side*.593,-.417,.714),
                (.027,.070,.017),v.METAL,.007)
    crank.rotation_euler.x = -.76
    v.cylinder("Window crank knob", (side*.574,-.395,.691),
               .016,.028,dashboard,True,16,root)
dial_glass = v.material("Smoked gauge faces", (.095, .104, .099), .05, .34)
box("Dashboard", (0, -.576, .951), (1.27, .26, .108), dashboard, .035)

# The central tunnel tapers between the seat cushions and widens under the dash.
v.profile_loft("Center console tunnel", [
    [(-width, y, .408), (width, y, .408), (width, y, height-.025),
     (width-.022, y, height), (-width+.022, y, height), (-width, y, height-.025)]
    for y, width, height in ((-.595,.13,.69),(-.49,.128,.632),(-.28,.116,.579),
                             (-.15,.106,.551),(.105,.098,.519),(.19,.084,.480))
], dashboard, root, unwrap=True)
box("Shifter bezel", (0,-.335,.594), (.16,.171,.025), v.DARK, .018)
boot_sections = []
for height, width, depth in ((.602,.072,.077),(.617,.067,.070),(.624,.051,.056),
                             (.639,.050,.053),(.646,.034,.038),(.663,.027,.031),
                             (.670,.014,.017)):
    boot_sections.append([
        (width * math.cos(angle), -.339 + depth * math.sin(angle), height)
        for angle in (math.tau * index / 24 for index in range(24))
    ])
v.profile_loft("Folded gear lever boot", boot_sections, v.RUBBER, root, unwrap=True)
v.pipe("Gear lever stem", [(0,-.339,.662),(0,-.325,.712),(0,-.304,.751)],
       .010, v.DARK, root)
box("Manual shift knob", (0,-.304,.751), (.064,.066,.059), v.DARK, .02)
box("Manual shift pattern inset", (0,-.304,.780), (.045,.046,.006), v.RUBBER, .003)
for x in (-.014, 0, .014):
    box("Shift gate legend stroke", (x,-.304,.784), (.0015,.028,.001), ivory, .0003)
box("Shift gate legend crossbar", (0,-.304,.7847), (.030,.0015,.001), ivory, .0003)
box("Handbrake slot", (-.029,-.006,.537), (.045,.167,.017), v.DARK, .005)
v.pipe("Handbrake lever", [(-.029,.064,.535),(-.029,.032,.554),(-.029,-.086,.580)],
       .013, v.DARK, root)
v.pipe("Handbrake grip", [(-.029,-.038,.570),(-.029,-.097,.583)],
       .018, v.RUBBER, root)
release = v.cylinder("Handbrake release button", (-.029,-.101,.584),
                     .008,.014,v.METAL,axis_x=False,vertices=16,root=root)
release.rotation_euler.x = math.radians(77)

# Suspended pedals share a bracket underneath the driver's side of the dash.
box("Driver footwell lining",(.365,-.627,.633),(.475,.034,.447),shelf_felt,.012)
box("Pedal support bracket",(.365,-.555,.878),(.335,.088,.054),v.DARK,.009)
for name, x, height, face_width, face_height, ribs in (
    ("Clutch",.486,.516,.078,.062,4),
    ("Brake",.365,.523,.074,.061,4),
    ("Accelerator",.246,.484,.040,.120,7),
):
    pad_center = Vector((x,-.509,height))
    path = (Vector((x,-.566,.879)),Vector((x,-.584,.688)),pad_center)
    rings = []
    for index, center in enumerate(path):
        span = path[min(index+1,2)]-path[max(index-1,0)]
        across = span.normalized().cross(Vector((1,0,0)))
        rings.append([center + .010*Vector((math.cos(angle),0,0))
                      + .010*math.sin(angle)*across
                      for angle in (math.tau*i/12 for i in range(12))])
    v.profile_loft(name + " pedal arm",rings,v.DARK,root)
    tilt = math.radians(17 if name == "Accelerator" else 10)
    pad = box(name + " pedal pad",pad_center,(face_width,.022,face_height),v.RUBBER,.007)
    pad.rotation_euler.x = tilt
    for rib in range(ribs):
        z = face_height*.75*((rib+.5)/ribs-.5)
        ridge = box(name + " pedal tread",
            pad_center+Vector((0,.012*math.cos(tilt)-z*math.sin(tilt),
                                  .012*math.sin(tilt)+z*math.cos(tilt))),
            (face_width*.81,.005,.0045),v.RUBBER,.0015)
        ridge.rotation_euler.x = tilt
box("Instrument hood", (.355, -.505, 1.025), (.36, .153, .122), dashboard, .029)
box("Instrument cluster", (.355, -.423, 1.024), (.292, .018, .086), dial_glass, .014)
for label, x, radius, needle_angle in (
    ("Clock", .440, .026, .22),
    ("Speedometer", .355, .036, 2.24),
    ("Fuel gauge", .273, .023, -.64),
):
    dial = v.cylinder(label + " dial", (x,-.413,1.024), radius,.007,v.DARK,False,32,root)
    dial.rotation_euler.x = math.pi/2
    for tick in range(7):
        angle = 2.24 - tick*.747 if label == "Speedometer" else -2.24 + tick*.747
        mark = box(label + " graduation",
                   (x+radius*.80*math.sin(angle),-.409,1.024+radius*.80*math.cos(angle)),
                   (.0018,.003,.0045),ivory,.0005)
        mark.rotation_euler.y = angle
    # Leave a gap between the speed needle tip and the printed scale.
    length = radius*(.48 if label == "Speedometer" else .71)
    needle = box(label + " needle",
                 (x+length*.50*math.sin(needle_angle),-.407,1.024+length*.50*math.cos(needle_angle)),
                 (.0021,.003,length),amber,.0006)
    needle.rotation_euler.y = needle_angle
    if label == "Speedometer":
        pivot = bpy.data.objects.new("Vovlo speed needle pivot",None)
        bpy.context.collection.objects.link(pivot)
        pivot.parent = root
        pivot.location = (x,-.407,1.024)
        bpy.context.view_layer.update()
        v.attach(needle,pivot)
        for tick in (0,2,4,6):
            angle = 2.24 - tick*.747
            numeral = v.text_obj("Speedometer numeral", str(30*tick),
                (x+radius*.60*math.sin(angle),-.408,1.024+radius*.60*math.cos(angle)),
                .007,ivory,root=root,flat=True)
            numeral.rotation_euler = (math.pi/2,0,math.pi)
            coordinates = [vertex.co for vertex in numeral.data.vertices]
            midpoint = Vector(tuple((min(p[i] for p in coordinates)+max(p[i] for p in coordinates))/2
                                    for i in range(3)))
            for vertex in numeral.data.vertices:
                vertex.co -= midpoint
            bpy.ops.object.select_all(action="DESELECT")
            numeral.select_set(True)
            bpy.context.view_layer.objects.active = numeral
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(island_margin=.02)
            bpy.ops.object.mode_set(mode="OBJECT")
    spindle = v.cylinder(label + " spindle", (x,-.404,1.024),.0035,.004,v.METAL,False,12,root)
    spindle.rotation_euler.x = math.pi/2
box("Centre air vents", (.035, -.431, .994), (.225, .024, .056), v.DARK, .011)
for index in range(3):
    box("Dashboard vent slat", (.035, -.417, .980 + .014 * index),
        (.185, .009, .005), dashboard, .001)
steering_pivot = bpy.data.objects.new("SteeringPivot", None)
bpy.context.collection.objects.link(steering_pivot)
steering_pivot.parent = root
steering_pivot.location = (.355, -.365, .982)
steering_pivot.rotation_euler.x = math.radians(18)
wheel_outline = [(.155 * math.cos(angle), 0, .155 * math.sin(angle))
                 for angle in (math.tau * segment / 48 for segment in range(49))]
v.pipe("Cabin steering wheel rim", wheel_outline, .015, v.RUBBER, steering_pivot)
hub = v.cube("Cabin steering wheel hub", (0, 0, 0), (.152, .043, .049), dashboard, .015, steering_pivot)
hub.matrix_parent_inverse.identity()
for side in (-1, 1):
    v.pipe("Cabin steering wheel spoke", [(0, 0, 0), (side * .147, 0, -.045)],
           .010, dashboard, steering_pivot)

def unwrap_parts(parts):
    if not parts:
        return
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")

unwrap_parts([part for part in root.children_recursive
              if part.type == "MESH" and (not part.data.uv_layers or part in (shell, cabin))])

# Repack the cabin independently after the bevel adds its faces.
bpy.context.view_layer.objects.active = cabin
bpy.ops.object.modifier_apply(modifier="Controlled body edge highlights")
clean_cut_mesh(cabin)
unwrap_parts([cabin])

# Filled curve ends have collapsed UVs. Unwrap them separately to keep the
# body islands at their original resolution.
capped_curves = [part for part in root.children_recursive
                 if part.type == "CURVE" and part.data.use_fill_caps]
if capped_curves:
    bpy.ops.object.select_all(action="DESELECT")
    for part in capped_curves:
        part.select_set(True)
    bpy.context.view_layer.objects.active = capped_curves[0]
    bpy.ops.object.convert(target="MESH")
    unwrap_parts(list(bpy.context.selected_objects))

unwrap_parts([part for part in root.children_recursive
              if part.type == "MESH" and part.name.startswith("Pressed steel wheel rim")])

from passenger_trim_finish import prepare
prepare()
v.export_vehicle(root, "vovlo_434.glb")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR) / "Vovlo_434.blend"))
