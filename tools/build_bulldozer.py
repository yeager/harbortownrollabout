"""Build the D5-inspired Sjöstaden crawler and its vehicle gallery picture."""
import math
import sys
from pathlib import Path

from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import BLACK, DARK, HEADLAMP, METAL, bpy, clear_scene, cube, cylinder, export_vehicle, material, profile_loft

ROOT = Path(__file__).resolve().parents[1]
TRACK_PROFILE = [
    (-1.49, .059), (1.39, .059), (1.78, .38), (1.77, .79), (1.45, 1.15),
    (.86, 1.58), (.36, 1.54), (-1.65, .91), (-1.93, .63), (-1.88, .29),
]


def rounded_track_profile():
    corners = [Vector(point) for point in TRACK_PROFILE]
    for index, corner in enumerate(corners):
        previous = corners[index - 1]
        following = corners[(index + 1) % len(corners)]
        inset = min(.14, (corner - previous).length * .45, (following - corner).length * .45)
        start = corner + (previous - corner).normalized() * inset
        end = corner + (following - corner).normalized() * inset
        for step in range(7):
            t = step / 6
            yield start.lerp(corner, t).lerp(corner.lerp(end, t), t)


def track_frames(points):
    segments = list(zip(points, points[1:] + points[:1]))
    length = sum((b - a).length for a, b in segments)
    for index in range(44):
        distance = index * length / 44
        for a, b in segments:
            edge = b - a
            if distance < edge.length:
                yield a + edge.normalized() * distance, math.atan2(edge.y, edge.x)
                break
            distance -= edge.length


def join(objects, name):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    objects[0].name = name
    return objects[0]


def build():
    clear_scene()
    root = bpy.data.objects.new("Sjostaden crawler", None)
    bpy.context.collection.objects.link(root)
    yellow = material("Ochre machine enamel", (.86, .46, .047), .25, .39)
    lighter = material("Sunlit yellow panels", (.98, .60, .095), .22, .33)
    track = material("Weathered manganese steel", (.22, .15, .084), .57, .62)
    edge = material("Polished cutting steel", (.24, .26, .25), .70, .31)
    roller_tread = material("Burnished track roller tread", (.24,.22,.187), .76, .38)
    glazing = material("Cab glazing", (.13, .29, .27), .08, .19)
    next(node for node in glazing.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .48
    amber = material("Amber warning lens", (.96, .36, .03), .15, .24)

    def part(name, xyz, size, finish, bevel=.035):
        return cube(name, xyz, size, finish, bevel, root, bevel_segments=2)

    def beam(name, start, end, width, depth, finish):
        a, b = Vector(start), Vector(end)
        obj = part(name, (a + b) / 2, (width, depth, (b - a).length), finish, .025)
        obj.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
        return obj

    part("Crawler chassis", (0, .07, .72), (1.92, 3.71, .52), yellow, .13)
    part("Engine bonnet", (0, -.95, 1.52), (1.65, 1.92, 1.09), yellow, .13)
    part("Bonnet top panel", (0, -.98, 2.06), (1.59, 1.86, .12), lighter, .06)
    part("Recessed radiator", (0, -1.91, 1.57), (1.33, .14, .87), BLACK, .07)
    for z in [1.19 + j * .075 for j in range(11)]:
        part("Radiator louver", (0, -2.00, z), (1.20, .067, .029), DARK, .007)
    part("Rear counterweight", (0, 1.49, 1.18), (2.04, .74, .64), yellow, .13)
    # The towing eye enters between the two drilled jaws from behind.
    mount = part("Drawbar mounting plate", (0, 1.89, .94), (.65, .09, .40), DARK, .024)
    jaws = [mount]
    for z in (.816, 1.064):
        jaw = cube("Drawbar jaw", (0, 2.013, z), (.292, .194, .072), DARK, 0, root)
        bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=.042, depth=.12,
                                           location=(0, 2.023, z))
        bore = bpy.context.object
        cut = jaw.modifiers.new("Drawbar bore", "BOOLEAN")
        cut.operation = "DIFFERENCE"
        cut.object = bore
        bpy.context.view_layer.objects.active = jaw
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(bore, do_unlink=True)
        bevel = jaw.modifiers.new("Rounded jaw edges", "BEVEL")
        bevel.width = .009
        bevel.segments = 2
        bpy.ops.object.modifier_apply(modifier=bevel.name)
        jaws.append(jaw)
    join(jaws, "Rear drawbar clevis")

    def machined(name, center, radius, length, sides=24):
        return cylinder(name, center, radius, length, METAL, axis_x=False,
                        vertices=sides, root=root, bevel_segments=1)

    fittings = [machined("Vertical drawbar pin", (0, 2.023, .925), .037, .350),
                machined("Pin shoulder", (0, 2.023, 1.118), .066, .036)]
    for x in (-.234, .234):
        for z in (.816, 1.064):
            bolt = machined("Drawbar mounting bolt", (x, 1.95, z), .039, .030, 6)
            bolt.rotation_euler.x = math.pi / 2
            fittings.append(bolt)
    join(fittings, "Tow pin and mounting bolts")

    # The cab has separate panes, protective mullions, a seat and two controls.
    part("Operator platform", (0, .52, 1.56), (1.79, 1.66, .23), DARK, .06)
    part("ROPS roof", (0, .51, 3.05), (1.94, 1.79, .19), DARK, .085)
    part("Roof visor", (0, -.29, 3.07), (1.98, .42, .13), lighter, .05)
    for x in (-.83, .83):
        beam("Slanted windscreen pillar", (x, -.37, 1.67), (x, -.20, 2.99), .12, .12, BLACK)
        beam("Rear cab pillar", (x, 1.24, 1.67), (x, 1.24, 2.99), .12, .12, BLACK)
        part("Side cab glass", (x, .47, 2.32), (.048, 1.47, 1.21), glazing, .025)
        part("Door window divider", (x, .61, 2.34), (.07, .057, 1.2), BLACK, .009)
        part("Door handle", (x * 1.05, .83, 2.04), (.061, .17, .049), DARK, .014)
        part("Lower work step", (x * 1.31, .21, 1.08), (.36, .56, .075), DARK)
        part("Upper work step", (x * 1.22, .21, 1.37), (.29, .55, .075), DARK)
        side = math.copysign(1, x)
        part("Side grille frame", (side*.837,-1.224,1.545),
             (.041,.875,.665), lighter, .038)
        part("Side grille dark backing", (side*.861,-1.224,1.545),
             (.014,.783,.551), BLACK, .018)
        for row in range(8):
            slat = part("Side engine grille louver", (side*.879,-1.224,1.325 + row*.061),
                        (.038,.741,.024), DARK, .006)
            slat.rotation_euler.y = side * .28
        for y in (-1.49,-.96):
            part("Side grille vertical brace", (side*.890,y,1.545),
                 (.022,.028,.505), yellow, .006)
        part("Service hatch gasket", (side*.839,-.529,1.535),
             (.032,.496,.665), DARK, .037)
        part("Side engine service hatch", (side*.859,-.529,1.535),
             (.033,.467,.630), lighter, .034)
        for z in (1.315,1.755):
            part("Service hatch hinge leaf", (side*.881,-.747,z),
                 (.036,.094,.061), yellow, .009)
            cylinder("Service hatch hinge barrel", (side*.896,-.759,z),
                     .018,.083,DARK,axis_x=False,vertices=14,root=root)
        part("Service hatch latch recess", (side*.879,-.371,1.566),
             (.014,.093,.100), DARK, .014)
        part("Service hatch latch paddle", (side*.893,-.371,1.566),
             (.018,.055,.058), METAL, .010)
        part("Work lamp pod", (x * .83, -.45, 2.99), (.263, .18, .21), BLACK)
        part("Work lamp lens", (x * .83, -.549, 2.99), (.195, .027, .145), HEADLAMP, .016)
        part("Rear indicator housing", (x, 1.846, 1.39), (.198, .076, .128), BLACK, .019)
        part("Rear indicator lens", (x, 1.888, 1.39), (.160, .022, .090), amber, .013)
        part("Front amber indicator", (x * .83, -.549, 2.92),
             (.151, .029, .040), amber, .009)
        beam("Control lever", (x * .62, .23, 1.77), (x * .48, .14, 2.02), .047, .045, DARK)
    # Continuous bent tube, bolted into the rear pillars above the track run.
    def grab_rail(x):
        path = [(1.284, 1.79)]
        for center, start in [(1.85, -90), (2.20, 0)]:
            for i in range(5):
                angle = math.radians(start + i * 22.5)
                path.append((1.405 + .060 * math.cos(angle), center + .060 * math.sin(angle)))
        path.append((1.284, 2.26))
        vertices, faces = [], []
        for i, (y, z) in enumerate(path):
            dy, dz = Vector(path[min(i+1, len(path)-1)]) - Vector(path[max(i-1, 0)])
            tangent = math.atan2(dz, dy)
            for j in range(10):
                a = j * math.tau / 10
                r = .021 * math.sin(a)
                vertices.append((x + .021 * math.cos(a), y + r * math.sin(tangent),
                                 z - r * math.cos(tangent)))
                if i:
                    k = i * 10 + j
                    n = i * 10 + (j + 1) % 10
                    faces.append((k-10, n-10, n, k))
        faces.extend([tuple(reversed(range(10))), tuple(range(len(vertices)-10, len(vertices)))])
        mesh = bpy.data.meshes.new("Bent handrail tube")
        mesh.from_pydata(vertices, [], faces)
        mesh.materials.append(BLACK)
        for face in mesh.polygons:
            face.use_smooth = len(face.vertices) == 4
        obj = bpy.data.objects.new("Rear pillar grab rail", mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = root
        return obj

    hardware, lenses = [], []
    for side in (-1, 1):
        x = .83 * side
        hardware.append(grab_rail(x))
        hardware.append(part("Rear work light housing", (side*.699, 1.448, 3.004),
                             (.392, .213, .216), BLACK, .048))
        for dx in (-.082, .082):
            lenses.append(part("Rear work light lens", (side*.699+dx, 1.554, 3.004),
                               (.130, .037, .109), HEADLAMP, .014))
    join(hardware, "Rear handrails and light housings")
    join(lenses, "Rear work light lenses")

    windscreen = part("Windscreen", (0, -.283, 2.33), (1.57, .048, 1.23), glazing, .025)
    windscreen.rotation_euler.x = -.127
    part("Rear window", (0, 1.215, 2.32), (1.54, .043, 1.22), glazing, .024)
    part("Seat cushion", (0, .63, 1.89), (.54, .53, .21), BLACK, .08)
    part("Seat back", (0, .87, 2.22), (.52, .17, .59), BLACK, .08)
    cylinder("Roof beacon", (0, .82, 3.22), .116, .16, amber, axis_x=False, vertices=20, root=root)
    exhaust_finish = material("Satin exhaust steel", (.092,.104,.108), .61,.46)
    soot = material("Dark exhaust bore", (.023,.025,.026), .18,.86)
    stack_x, stack_y = -.61, -.63
    cylinder("Exhaust bonnet flange", (stack_x,stack_y,2.127), .126,.020,DARK,
             axis_x=False,vertices=32,root=root)
    cylinder("Exhaust heat collar", (stack_x,stack_y,2.244), .098,.218,exhaust_finish,
             axis_x=False,vertices=32,root=root)
    for angle in (math.pi*.25, math.pi*.75, math.pi*1.25, math.pi*1.75):
        cylinder("Exhaust flange fastener",
                 (stack_x+.108*math.cos(angle),stack_y+.108*math.sin(angle),2.141),
                 .011,.014,edge,axis_x=False,vertices=6,root=root)
    stack_path = [
        (stack_y,2.314,.077), (stack_y,2.616,.077), (stack_y-.008,2.695,.077),
        (stack_y-.032,2.753,.077), (stack_y-.067,2.795,.077),
        (stack_y-.112,2.819,.077), (stack_y-.168,2.826,.077),
        (stack_y-.178,2.827,.073), (stack_y-.179,2.827,.065),
        (stack_y-.168,2.826,.061), (stack_y-.131,2.821,.060),
    ]
    exhaust_rings = []
    for index,(y,z,radius) in enumerate(stack_path):
        before = Vector(stack_path[max(0,index-1)][:2])
        after = Vector(stack_path[min(len(stack_path)-1,index+1)][:2])
        tangent = (after-before).normalized()
        # The inside edges keep the same section orientation around the bend.
        if tangent.x > 0:
            tangent = -tangent
        exhaust_rings.append([
            (stack_x+radius*math.cos(angle), y+radius*tangent.y*math.sin(angle),
             z-radius*tangent.x*math.sin(angle))
            for angle in (math.tau*i/32 for i in range(32))
        ])
    stack = profile_loft("Exhaust curved open stack", exhaust_rings,
                         exhaust_finish, root, unwrap=True)
    stack.data.materials.append(soot)
    for face in stack.data.polygons:
        if face.center.y < stack_y-.12 and face.index >= 8*32:
            face.material_index = 1


    # Curved heavy blade with forward-swept cheeks and a replaceable wear edge.
    vertices = []
    blade_profile = [(0, 0), (.075, .15), (.22, .37), (.27, .63), (.24, .88), (.11, 1.11)]
    columns = 49
    blade_rows = []
    for low, high in zip(blade_profile, blade_profile[1:]):
        for step in range(5):
            blend = step / 5
            blade_rows.append(tuple(a + (b - a) * blend for a, b in zip(low, high)))
    blade_rows.append(blade_profile[-1])
    for layer in (0.0, .105):
        for y, z in blade_rows:
            for column in range(columns):
                x = (2 * column / (columns - 1) - 1) * 1.74
                vertices.append((x, -2.89 + y - .20 * (abs(x) / 1.74) ** 3 + layer, .13 + z))
    faces = []
    rows = len(blade_rows)
    layer_size = columns * rows
    front_faces = (rows - 1) * (columns - 1)
    for start in (0, layer_size):
        for row in range(rows - 1):
            for col in range(columns - 1):
                index = start + row * columns + col
                face = (index, index + 1, index + columns + 1, index + columns)
                faces.append(face if start == 0 else face[::-1])
    perimeter = (list(range(columns))
                 + [row * columns + columns - 1 for row in range(1, rows)]
                 + list(range(layer_size - 2, layer_size - columns - 1, -1))
                 + [row * columns for row in range(rows - 2, 0, -1)])
    for a, b in zip(perimeter, perimeter[1:] + perimeter[:1]):
        faces.append((b, a, a + layer_size, b + layer_size))
    mesh = bpy.data.meshes.new("Formed moldboard")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    uv = mesh.uv_layers.new(name="Blade UV")
    for polygon in mesh.polygons:
        if polygon.index < 2 * front_faces:
            # Give the front and back faces separate islands with the same scale.
            offset = .025 if polygon.index < front_faces else .525
            for index in polygon.loop_indices:
                point = mesh.vertices[mesh.loops[index].vertex_index].co
                uv.uv[index].vector = (offset + .45 * (point.x / 3.48 + .5),
                                       .19 + .51 * (point.z - .13) / 1.11)
        else:
            strip = polygon.index - 2 * front_faces
            for index, (along, across) in zip(polygon.loop_indices, ((1, 0), (0, 0), (0, 1), (1, 1))):
                uv.uv[index].vector = (.025 + .95 * (strip + along) / len(perimeter),
                                       .04 + .08 * across)
    mesh.materials.append(yellow)
    blade_finish = material("Moldboard enamel and exposed steel", (1, 1, 1), .25, .39)
    mesh.materials.append(blade_finish)
    nodes = blade_finish.node_tree.nodes
    wear_color = nodes.new("ShaderNodeVertexColor")
    wear_color.layer_name = "Blade wear"
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    blade_finish.node_tree.links.new(wear_color.outputs["Color"], shader.inputs["Base Color"])
    color = mesh.color_attributes.new(name="Blade wear", type="FLOAT_COLOR", domain="POINT")
    mesh.color_attributes.active_color = color
    enamel = (.93, .57, .068)
    steel = (.29, .31, .30)
    for vertex, entry in zip(mesh.vertices, color.data):
        x, _, z = vertex.co
        wear_top = .35 + .073 * math.sin(11 * x) + .040 * math.sin(27 * x + 7 * z)
        wear = min(1, max(0, (wear_top - z) / .16))
        scratch = max(0, math.cos(53 * x + 14 * z)) ** 16
        wear = max(wear, scratch * .40 * max(0, 1 - z / .91))
        entry.color = (*(a + (b - a) * wear for a, b in zip(enamel, steel)), 1.0) if vertex.index < layer_size else (1, 1, 1, 1)
    for polygon in mesh.polygons[:front_faces]:
        polygon.material_index = 1
        polygon.use_smooth = True
    blade = bpy.data.objects.new("Curved schaktblad", mesh)
    bpy.context.collection.objects.link(blade)
    blade.parent = root
    bevel = blade.modifiers.new("Rolled blade edges", "BEVEL")
    bevel.width, bevel.segments = .023, 2
    # The replaceable centre knives and corner bits share the moldboard sweep.
    def knife_y(x):
        return -2.985 - .20 * (abs(x) / 1.74) ** 3

    for index in range(8):
        left = (index - 4) * .435 + .004
        right = left + .427
        corner = index in (0, 7)
        sections = []
        for x in (left, (left + right) * .5, right):
            y = knife_y(x)
            wing = max(0, (abs(x) - 1.305) / .431) if corner else 0
            sections.append([
                (x, y + .026, .067), (x, y + .105, .078),
                (x, y + .143, .222 + .08 * wing), (x, y + .021, .222 + .08 * wing),
            ])
        knife = profile_loft("Cutting corner bit" if corner else "Cutting edge knife",
                            sections, edge, root, unwrap=True)
        rounding = knife.modifiers.new("Ground cutting edges", "BEVEL")
        rounding.width, rounding.segments = .006, 2
        for offset in (.10, .31):
            x = left + offset
            bolt = cylinder("Recessed plough bolt", (x, knife_y(x) + .019, .168),
                            .026, .018, METAL, axis_x=False, vertices=12, root=root)
            bolt.rotation_euler.x = math.pi / 2

    # The template origin is the plate centre. Positive Z faces the wheels.
    shoe_parts = [
        part("Track shoe plate", (0, 0, .73), (.57, .195, .079), track, .008),
        part("Track grouser", (0, 0, .694), (.57, .036, .058), edge, .008),
    ]
    for rail in (-.205, .205):
        shoe_parts.append(part("Forged track link", (rail, 0, .786), (.065, .214, .079), track, .017))
        shoe_parts.append(cylinder(
            "Track hinge boss", (rail, .098, .786), .041, .077,
            track, vertices=12, root=root,
        ))
        shoe_parts.append(cylinder(
            "Recessed track pin end", (rail + math.copysign(.041, rail), .098, .786),
            .021, .008, edge, vertices=10, root=root,
        ))
    # Shoe bolts sit below the grouser height, in line with the two forged links.
    shoe_bolt_finish = material("Darkened track shoe fasteners", (.135,.115,.090), .70,.43)
    for x in (-.205,.205):
        for y in (-.055,.055):
            bolt = profile_loft("Track shoe hex head", [
                [(x+radius*math.cos(angle),y+radius*math.sin(angle),z)
                 for angle in (math.tau*corner/6 for corner in range(6))]
                for z,radius in [(.690,.019),(.680,.019),(.677,.015)]
            ], shoe_bolt_finish, root, unwrap=True)
            bolt.data.uv_layers.active.name = shoe_parts[0].data.uv_layers.active.name
            shoe_parts.append(bolt)
    shoe_template = join(shoe_parts, "TrackShoeTemplate")

    track_profile = list(rounded_track_profile())
    for side in (-1, 1):
        x = side * 1.17
        part("Track frame", (x, -.06, .52), (.38, 3.12, .32), yellow, .09)
        # Short guards bolt to the track frame above the moving roller flanges.
        for center in (-.69, .60):
            part("Track roller guard", (side * 1.414, center, .582),
                 (.086, 1.24, .148), yellow, .028)
            for y in (center - .46, center + .46):
                part("Roller guard mounting lug", (side * 1.354, y, .597),
                     (.092, .15, .132), yellow, .020)
                cylinder("Roller guard bolt washer", (side * 1.457, y, .594),
                         .034, .018, DARK, vertices=12, root=root)
                cylinder("Roller guard hex bolt", (side * 1.472, y, .594),
                         .023, .017, METAL, vertices=6, root=root)

        suffix = "Negative" if side == -1 else "Positive"
        drive_center = Vector((x, .75, 1.09))
        drive_pivot = bpy.data.objects.new("DriveSprocketPivot" + suffix, None)
        bpy.context.collection.objects.link(drive_pivot)
        drive_pivot.parent = root
        drive_pivot.location = drive_center
        drive_parts = []
        for y, z, radius in [(-1.51, .46, .38), (.75, 1.09, .40), (1.38, .48, .39)] + [(j * .39, .28, .215) for j in range(-3, 4)]:
            tyre = cylinder("Steel road wheel", (x,y,z), radius,.39,track,vertices=20,root=root)
            hub = cylinder("Machined wheel hub", (x+side*.218,y,z), radius*.71,.10,
                           yellow,vertices=18,root=root)
            cap = cylinder("Hub cap", (x+side*.277,y,z), radius*.28,.055,DARK,vertices=16,root=root)
            wheel_parts = [tyre,hub,cap]
            if y != .75:
                # The rolling perimeter is burnished while the recessed sides keep their weathered finish.
                tyre.data.materials.append(roller_tread)
                for face in tyre.data.polygons:
                    if abs(face.normal.z)<.32:
                        face.material_index=1
            if y == -1.51:
                hardware = [hub]
                hardware.append(cylinder("Idler seal flange",(x+side*.270,y,z),.126,.024,
                                         edge,vertices=24,root=root))
                for index in range(6):
                    angle = math.tau*index/6
                    at = (x+side*.276,y+.181*math.cos(angle),z+.181*math.sin(angle))
                    hardware.append(cylinder("Idler hub hex bolt",at,.021,.022,
                                             edge,vertices=6,root=root))
                for index,part_mesh in enumerate(hardware):
                    column,row=index%4,index//4
                    for loop in part_mesh.data.uv_layers.active.data:
                        loop.uv=((column+.06+.88*loop.uv.x)/4,(row+.06+.88*loop.uv.y)/2)
                join(hardware,"Machined wheel hub front idler "+suffix)
            if y == .75:
                drive_parts.extend(wheel_parts)
        teeth = []
        for index in range(12):
            angle = (index + .5) * math.tau / 12
            outline = [(.371,-.073),(.422,-.055),(.462,-.034),
                       (.462,.034),(.422,.055),(.371,.073)]
            rings = [
                [(x + offset, .75 + radius*math.cos(angle) - tangent*math.sin(angle),
                  1.09 + radius*math.sin(angle) + tangent*math.cos(angle))
                 for radius,tangent in outline]
                for offset in (-.158,.158)
            ]
            tooth = profile_loft("Drive sprocket tooth", rings, track, root)
            bevel = tooth.modifiers.new("Forged tooth edges", "BEVEL")
            bevel.width, bevel.segments = .012, 2
            teeth.append(tooth)
        drive_parts.append(join(teeth, "DriveSprocketTeeth" + suffix))
        sprocket_fasteners = []
        for index in range(12):
            angle = index * math.tau / 12
            y = .75 + .216 * math.cos(angle)
            z = 1.09 + .216 * math.sin(angle)
            sprocket_fasteners.append(cylinder(
                "Sprocket bolt washer", (x + side * .274, y, z),
                .031, .018, DARK, vertices=12, root=root,
            ))
            sprocket_fasteners.append(cylinder(
                "Sprocket hex bolt", (x + side * .292, y, z),
                .022, .024, METAL, vertices=6, root=root,
            ))
        drive_parts.append(join(sprocket_fasteners, "DriveSprocketFasteners" + suffix))
        for obj in drive_parts:
            obj.parent = drive_pivot
            obj.location -= drive_center
        shoes = []
        for point, angle in track_frames(track_profile):
            y, z = point
            shoe = shoe_template.copy()
            shoe.data = shoe_template.data.copy()
            bpy.context.collection.objects.link(shoe)
            shoe.location = (x, y, z)
            shoe.rotation_euler.x = angle
            shoes.append(shoe)
        join(shoes, "TrackBeltNegative" if side == -1 else "TrackBeltPositive")
        beam("Blade push arm", (side * .98, .37, .54), (side * 1.45, -2.55, .46), .23, .29, yellow)
        beam("Blade lift cylinder", (side * .69, -1.59, 1.85), (side * 1.12, -2.14, 1.03), .19, .19, DARK)
        beam("Blade cylinder rod", (side * 1.09, -2.09, 1.1), (side * 1.38, -2.49, .77), .105, .105, METAL)
        for height, y, x, span in ((.46,-2.54,1.45,.38),(.77,-2.47,1.38,.38)):
            x *= side
            # A welded saddle distributes the pin loads into the blade skin.
            part("Blade linkage saddle", (x,y-.128,height),
                 (.343,.116,.242), yellow, .024)
            for offset in (-.127,.127):
                part("Blade linkage clevis ear", (x+offset,y,height),
                     (.055,.255,.186), yellow, .025)
                outer_face = x + offset + math.copysign(.029,offset)
                cylinder("Blade linkage bushing", (outer_face,y,height),
                         .077,.024,DARK,vertices=24,root=root)
            cylinder("Blade linkage hinge pin", (x,y,height), .061,span,
                     edge, vertices=24, root=root)
            cylinder("Blade pin outer keeper", (x+side*span*.5,y,height),
                     .070,.027,METAL,vertices=12,root=root)

    for x in (-1.48,-.95,-.46,.46,.95,1.48):
        rib_sections = []
        for (y, z), depth in zip(blade_profile, (.045,.105,.145,.155,.113,.030)):
            back = -2.89 + y - .20 * (abs(x) / 1.74)**3 + .105
            rib_sections.append([
                (x-.049,back-.029,.13+z),(x+.049,back-.029,.13+z),
                (x+.039,back+depth,.13+z),(x-.039,back+depth,.13+z),
            ])
        rib = profile_loft("Moldboard rear reinforcing rib", rib_sections, yellow, root)
        bevel = rib.modifiers.new("Rounded rib edges", "BEVEL")
        bevel.width, bevel.segments = .012, 2

    for index, (y, z) in enumerate(track_profile):
        corner = bpy.data.objects.new(f"TrackCorner{index:02d}", None)
        bpy.context.collection.objects.link(corner)
        corner.parent = root
        corner.location = (0, y, z)
    export_vehicle(root, "bulldozer.glb")
    from dedupe_glb_meshes import dedupe, read_glb, write_glb
    exported = ROOT / "vehicles/bulldozer.glb"
    document, binary = read_glb(exported)
    packed, shared = dedupe(document, binary)
    if shared:
        write_glb(exported, document, packed)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender/bulldozer.blend"))

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.resolution_x, scene.render.resolution_y = 256, 128
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.world.color = (.3, .3, .3)
    bpy.ops.object.camera_add(location=(7.3, -9.0, 5.6))
    camera = bpy.context.object
    camera.rotation_euler = (Vector((0, -.38, 1.35)) - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 10.2
    scene.camera = camera
    for xyz, power, size in [((0, -5, 6), 1200, 5), ((-4, 2, 5), 900, 4), ((4, 4, 7), 1350, 5)]:
        bpy.ops.object.light_add(type="AREA", location=xyz)
        lamp = bpy.context.object
        lamp.rotation_euler = (Vector((0, 0, 1)) - lamp.location).to_track_quat("-Z", "Y").to_euler()
        lamp.data.energy, lamp.data.shape, lamp.data.size = power, "DISK", size
    scene.render.filepath = str(ROOT / "vehicles/bulldozer_thumbnail.png")
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    build()
