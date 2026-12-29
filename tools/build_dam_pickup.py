"""Build the DAM double-cab pickup and its editable Blender source."""
import math
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import attach, clear_scene, cube, cylinder, export_vehicle, material, mesh_from_rings, profile_loft, text_obj

PROJECT = Path(__file__).resolve().parents[1]


def build_grille(root):
    """Make one continuous graphite lattice with a closed outer edge."""
    polymer = material("Satin graphite grille", (.061, .072, .077), .06, .42)
    points, faces, shared, boundary = [], [], {}, {}

    def vertex(x, y, z):
        key = (round(x, 6), round(y, 6), round(z, 6))
        if key not in shared:
            shared[key] = len(points)
            points.append(key)
        return shared[key]

    corners = [(2, 0), (1, 1), (-1, 1), (-2, 0), (-1, -1), (1, -1)]
    for column in range(-4, 5):
        for row in range(-2 + column % 2, 3, 2):
            rings = []
            for scale, depth in ((1, -3.050), (.79, -3.050), (.79, -3.021), (1, -3.021)):
                rings.append([vertex((3*column + dx*scale)*.044, depth,
                                     1.158 + (row + dz*scale)*.047) for dx, dz in corners])
            for i in range(6):
                j = (i+1) % 6
                for a, b in zip(rings, rings[1:]):
                    faces.append((a[i], a[j], b[j], b[i]))
                # Adjacent cells share a wall. Close only the exposed perimeter.
                key = tuple(sorted((rings[0][i], rings[0][j])))
                if key in boundary:
                    del boundary[key]
                else:
                    boundary[key] = (rings[0][j], rings[0][i], rings[3][i], rings[3][j])
    mesh = bpy.data.meshes.new("Pickup intake lattice")
    mesh.from_pydata(points, [], faces + list(boundary.values()))
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(polymer)
    grille = bpy.data.objects.new("Honeycomb grille", mesh)
    bpy.context.collection.objects.link(grille)
    grille.parent = root


def build_pickup():
    clear_scene()
    root = bpy.data.objects.new("DAM Pickup", None)
    bpy.context.collection.objects.link(root)
    paint = material("Silver metallic body", (.39, .43, .46), .64, .24)
    trim = material("Textured graphite polymer", (.030, .038, .043), .04, .61)
    liner = material("Rubber cargo liner", (.018, .023, .027), .0, .86)
    glass = material("Smoked safety glass", (.043, .072, .085), .35, .18)
    rubber = material("Off-road black rubber", (.012, .015, .017), .01, .89)
    alloy = material("Gunmetal alloy", (.105, .128, .14), .73, .31)
    chrome = material("Brushed silver", (.64, .67, .69), .74, .25)
    brake_enamel = material("Cast brake caliper enamel", (.27, .045, .030), .32, .48)
    white = material("Headlight lens", (.81, .91, 1), .1, .21, .5)
    reverse = material("Reverse lamp clear", (.81, .91, 1), .1, .21)
    red = material("Tail lamp ruby", (.57, .018, .022), .06, .25, .22)
    amber = material("Amber markers", (.95, .31, .018), .02, .3, .45)

    tread_vertices, tread_faces = [], []
    for lateral, width, phase, sweep in [
        (-.112, .076, .0, -.011), (0, .098, .5, .014), (.112, .076, .0, -.011),
    ]:
        for index in range(28):
            angle = (index+phase)*math.tau/28
            cosine, sine = math.cos(angle), math.sin(angle)
            base = len(tread_vertices)
            for radius in [.417, .4415]:
                for across, along in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
                    tangent = along*.022 + across*sweep
                    tread_vertices.append((
                        lateral + across*width*.5,
                        radius*cosine - tangent*sine,
                        radius*sine + tangent*cosine,
                    ))
            for face in [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1),
                         (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]:
                tread_faces.append(tuple(base+vertex for vertex in face))
    tread_mesh = bpy.data.meshes.new("Staggered pickup tread blocks")
    tread_mesh.from_pydata(tread_vertices, [], tread_faces)
    tread_mesh.materials.append(rubber)

    def panel(name, position, dimensions, finish, bevel=.035, parent=root):
        return cube(name, position, dimensions, finish, min(bevel,.40*min(dimensions)), parent)

    body = mesh_from_rings("Pickup body", [
        (-2.91, .94, .75, 1.32, 1.36), (-2.53, 1.03, .69, 1.40, 1.47),
        (-1.52, 1.05, .78, 1.39, 1.43), (-.86, 1.01, .63, 1.32, 1.36),
        (.95, 1.02, .63, 1.30, 1.35), (1.37, 1.02, .73, 1.27, 1.28),
    ], paint, root)
    bpy.context.view_layer.update()
    body_surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    panel("Frame rails", (0, .02, .63), (1.50, 5.45, .21), trim)
    def cab_outline(y, width, sill, shoulder, crown):
        # Shallow end sections cannot accommodate the full door section.
        rise = min(1.0, (shoulder-sill)/.30)
        half = [(-width*.88, y, sill), (-width, y, sill+.12*rise),
                (-width, y, shoulder-.16*rise), (-width*.93, y, shoulder),
                (-width*.72, y, crown)]
        return half + [(0, y, crown+.035)] + [(-x, y, z) for x, y, z in reversed(half)]

    glazing = mesh_from_rings("Cab glazing", [
        (-1.44, .97, 1.30, 1.44, 1.44), (-1.00, .91, 1.34, 1.98, 2.00),
        (-.77, .92, 1.34, 2.03, 2.05), (.83, .92, 1.34, 2.03, 2.05),
        (1.08, .95, 1.34, 1.91, 1.96), (1.226, .96, 1.34, 1.39, 1.42),
    ], glass, root, bevel=.018, section=cab_outline)
    # Seats and dashboard read through the cab glazing from road height.
    cloth = material("Pickup charcoal woven cloth",(.075,.085,.089),0,.87)
    bolster = material("Pickup seat side fabric",(.040,.047,.049),0,.79)
    panel("Pickup padded dashboard",(0,-1.093,1.371),(1.72,.295,.154),trim,.062)
    panel("Pickup dashboard upper cap",(0,-1.072,1.445),(1.60,.268,.044),bolster,.020)
    panel("Pickup instrument binnacle",(.432,-1.002,1.466),(.351,.146,.094),trim,.033)
    panel("Pickup instrument face",(.432,-.927,1.468),(.263,.012,.059),rubber,.008)
    wheel_center = Vector((.432,-.625,1.400))
    column_anchor = Vector((.432,-.964,1.326))
    column_axis = wheel_center - column_anchor
    column = cylinder("Pickup steering column", (wheel_center+column_anchor)*.5,
                      .038,column_axis.length,trim,False,24,root)
    column.rotation_euler = column_axis.to_track_quat("Z", "Y").to_euler()
    wheel_rake = math.radians(22)
    bpy.ops.mesh.primitive_torus_add(major_segments=48, minor_segments=12,
        location=wheel_center, rotation=(math.pi*.5+wheel_rake,0,0),
        major_radius=.161, minor_radius=.018)
    rim = bpy.context.object
    rim.name = "Pickup steering rim"
    rim.parent = root
    rim.data.materials.append(rubber)
    for polygon in rim.data.polygons:
        polygon.use_smooth = True
    hub = panel("Pickup steering hub",wheel_center,(.128,.053,.092),trim,.020)
    hub.rotation_euler.x = wheel_rake
    for side in (-1, 1):
        panel("Pickup steering spoke",wheel_center + Vector((side*.101,0,0)),
              (.124,.033,.032),trim,.009)
        panel("Pickup steering switch bank",wheel_center + Vector((side*.091,.020,.013)),
              (.047,.010,.023),alloy,.004)
    for side in (-1, 1):
        x = side*.432
        panel("Pickup front seat cushion",(x,-.285,1.098),(.487,.484,.154),bolster,.066)
        back = panel("Pickup front seat back",(x,.021,1.344),(.475,.135,.531),bolster,.049)
        back.rotation_euler.x = -.13
        insert = panel("Pickup seat back cloth insert",(x,-.046,1.350),
                       (.323,.035,.404),cloth,.015)
        insert.rotation_euler.x = -.13
        for offset in (-.066,.066):
            cylinder("Pickup headrest post",(x+offset,.039,1.651),.012,.094,
                     chrome,False,16,root)
        for offset in (-.060,.060):
            cylinder("Pickup rear headrest post",(side*.48+offset,.875,1.635),.011,.092,
                     chrome,False,16,root)
        panel("Pickup front headrest",(x,.047,1.726),(.225,.135,.167),cloth,.041)
        panel("Pickup rear headrest",(side*.48,.875,1.728),(.214,.121,.156),cloth,.036)
    panel("Pickup rear bench back",(0,.878,1.327),(1.421,.155,.542),bolster,.045)
    # Follow the glass surface from the waist to the roof at each outer pillar.
    for side in [-1, 1]:
        for label, stations in [
            ("Front", [(-1.391, 1.475), (-1.306, 1.57), (-1.195, 1.71),
                       (-1.097, 1.84), (-.990, 1.963)]),
            ("Rear", [(1.186, 1.475), (1.156, 1.60), (1.127, 1.73),
                      (1.080, 1.85), (1.008, 1.943)]),
        ]:
            pillar = []
            for y, z in stations:
                section = []
                for dy, relief in [(-.024, -.006), (-.022, .006), (.022, .006), (.024, -.006)]:
                    hit, surface, _, _ = glazing.ray_cast((side*1.4, y+dy, z), (-side, 0, 0))
                    if not hit:
                        raise ValueError(f"{label} cab pillar outside glazing")
                    section.append((surface.x+side*(relief+.001), y+dy+(-.0085 if label=="Front" else .0065), z))
                pillar.append(section)
            profile_loft(f"{label} cab window pillar seal", pillar, trim, root)

    def roof_section(y, width, underside, shoulder, crown):
        # The shallow roof skin has its own cross section. The deeper body
        # profile would fold its lower vertices through the outer surface.
        return [
            (-width*.96, y, underside),
            (-width, y, shoulder),
            (-width*.86, y, crown-.020),
            (-width*.55, y, crown-.006),
            (0, y, crown),
            (width*.55, y, crown-.006),
            (width*.86, y, crown-.020),
            (width, y, shoulder),
            (width*.96, y, underside),
            (0, y, underside-.003),
        ]

    mesh_from_rings("Cab roof", [
        (-1.04, .876, 1.984, 2.003, 2.042),
        (-.88, .908, 1.990, 2.038, 2.103),
        (-.57, .916, 1.996, 2.047, 2.127),
        (.66, .916, 1.996, 2.047, 2.126),
        (.91, .907, 1.968, 2.018, 2.090),
        (1.035, .886, 1.929, 1.964, 2.030),
    ], paint, root, bevel=.012, section=roof_section)
    for index, x in enumerate([-.60, .16]):
        spindle = (x, -1.427, 1.501)
        pivot = bpy.data.objects.new(f"PickupWiperPivot_{index}", None)
        bpy.context.collection.objects.link(pivot)
        pivot.location = spindle
        attach(pivot, root)
        panel("Wiper spindle cap", spindle, (.066, .041, .056), trim, .018)
        panel("Wiper arm", (x+.155, -1.408, 1.518), (.32, .024, .026), trim, .008, pivot)
        panel("Wiper blade", (x+.272, -1.396, 1.529), (.34, .026, .028), rubber, .010, pivot)

    panel("Centre brake lamp", (0, 1.048, 1.984), (.31, .048, .047), red, .011)
    panel("Cargo bed floor", (0, 2.02, .918), (1.91, 1.69, .104), liner)
    panel("Bed front bulkhead", (0, 1.26, 1.09), (1.86, .13, .40), liner)
    panel("Tailgate", (0, 2.84, 1.10), (1.93, .14, .49), paint)
    panel("Tailgate inner liner", (0,2.763,1.159), (1.62,.028,.331), liner,.009)
    panel("Tailgate rail cap", (0,2.831,1.344), (1.78,.154,.034), trim,.010)
    for rib in range(-6,7):
        panel("Tailgate drain rib", (rib*.115,2.744,1.16), (.043,.021,.259), trim,.007)
    seal_path = [Vector((x,2.747,z)) for x,z in (
        (-.818,1.321),(-.818,1.068),(-.813,1.025),(-.798,1.002),
        (-.770,.990),(-.727,.987),(.727,.987),(.770,.990),
        (.798,1.002),(.813,1.025),(.818,1.068),(.818,1.321),
    )]
    seal_rings = []
    for index, centre in enumerate(seal_path):
        tangent = (seal_path[min(index+1,len(seal_path)-1)] -
                   seal_path[max(index-1,0)]).normalized()
        across = Vector((-tangent.z,0,tangent.x))
        seal_rings.append([
            centre + .011 * math.sin(angle) * across + Vector((0,.014*math.cos(angle),0))
            for angle in (math.tau*i/12 for i in range(12))
        ])
    profile_loft("Tailgate dust seal",seal_rings,rubber,root,unwrap=True)
    panel("Bed rear threshold", (0,2.775,.973), (1.49,.044,.020), alloy,.006)
    for side in (-1,1):
        panel("Tailgate latch receiver base", (side*.832,2.702,1.279),
              (.033,.084,.085), trim,.009)
        for offset in (-.023,.023):
            panel("Tailgate latch striker mount", (side*.812,2.702,1.279+offset),
                  (.022,.025,.018), alloy,.006)
        profile_loft("Tailgate latch striker", [
            [(side*(.801 + .009*math.cos(angle)),2.702+.009*math.sin(angle),z)
             for angle in (math.tau*i/12 for i in range(12))]
            for z in (1.254,1.304)
        ],chrome,root,unwrap=True)
    panel("Tailgate handle bezel", (0, 2.919, 1.22), (.295, .028, .089), trim, .019)
    panel("Tailgate finger pocket", (0, 2.935, 1.21), (.243, .012, .043), liner, .011)
    for x in [-.104, .104]:
        panel("Tailgate handle pivot", (x, 2.946, 1.235), (.027, .029, .030), trim, .008)
    panel("Tailgate bridge grip", (0, 2.961, 1.235), (.229, .025, .026), alloy, .009)
    panel("Rear step bumper", (0, 2.89, .72), (2.03, .34, .23), trim, .085)
    hitch = material("Tow receiver powder-coated steel", (.058,.065,.069), .45,.46)
    panel("Tow crossmember", (0,2.733,.543), (1.43,.107,.115), hitch,.014)
    for side in (-1,1):
        x = side*.653
        panel("Tow frame mounting bracket",(x,2.641,.602),(.112,.249,.149),hitch,.016)
        for y in (2.572,2.69):
            cylinder("Tow bracket bolt",(x,y,.525),.021,.020,alloy,False,6,root)
    receiver_corners = ((-1,-.82),(-.82,-1),(.82,-1),(1,-.82),
                        (1,.82),(.82,1),(-.82,1),(-1,.82))
    profile_loft("Recessed tow receiver", [
        [(half*x,y,.528+half*z) for x,z in receiver_corners]
        for y,half in ((2.696,.064),(3.002,.064),(3.011,.078),(3.047,.078),
                       (3.057,.069),(3.057,.048),(3.046,.043),(2.747,.043))
    ], hitch, root, unwrap=True)
    panel("Trailer socket mounting tab",(.217,2.791,.523),(.137,.025,.113),hitch,.011)
    socket = cylinder("Trailer electrical socket",(.217,2.817,.523),.040,.038,trim,False,24,root)
    socket.rotation_euler.x = math.pi*.5
    cap = cylinder("Trailer socket dust cap",(.217,2.842,.523),.046,.018,liner,False,24,root)
    cap.rotation_euler.x = math.pi*.5
    panel("Trailer socket cap hinge",(.217,2.827,.570),(.051,.035,.020),hitch,.005)
    for side in [-1, 1]:
        panel("Rear bumper step insert", (side*.59, 2.923, .835),
              (.54, .205, .023), liner, .018)
        for row in range(4):
            panel("Rear bumper step tread", (side*.59, 2.855+row*.044, .847),
                  (.464, .014, .012), trim, .005)
    wear_surface = material("Bed liner rib tread", (.033,.040,.044), 0,.71)

    def cargo_rib(x, start, end):
        # The shallow ends shed water toward the bulkhead and rear threshold.
        sections = []
        for y, width, rise in (
            (start,.013,.004), (start+.024,.022,.010), (start+.055,.026,.024),
            (end-.055,.026,.024), (end-.024,.022,.010), (end,.013,.004),
        ):
            sections.append([(x+width*dx,y,.966+rise*dz) for dx,dz in (
                (-1,0),(-1,.37),(-.67,.88),(-.49,1),
                (.49,1),(.67,.88),(1,.37),(1,0),
            )])
        rib = profile_loft("Cargo floor rib",sections,liner,root,unwrap=True)
        rib.data.materials.append(wear_surface)
        for face in rib.data.polygons[:-2]:
            if face.index % 8 == 3:
                face.material_index = 1

    for index in range(-5,6):
        cargo_rib(index*.125,1.27,2.75)
    for side in (-1,1):
        for start,end in ((1.274,1.534),(2.39,2.75)):
            cargo_rib(side*.75,start,end)
        # Raise the inner liner over the rear tyre's suspension travel.
        profile_loft("Molded rear wheel tub", [
            [(side*x,y,z) for x,z in (
                (inner+.012,.961), (inner,.977), (inner+.003,top-.012),
                (inner+.019,top), (.842,top), (.866,top-.013), (.869,.961),
            )]
            for y,inner,top in (
                (1.55,.785,1.015),(1.60,.728,1.063),(1.69,.678,1.115),
                (1.82,.655,1.148),(2.10,.655,1.148),(2.23,.678,1.115),
                (2.32,.728,1.063),(2.37,.785,1.015),
            )
        ],liner,root,unwrap=True)
        panel("Bed side", (side*.963, 2.06, 1.12), (.21, 1.66, .46), paint, .072)
        # The molded cap returns down into two blind stake pockets on each side.
        rail_sections = []
        rail_profiles = [(1.224,.90,0),(1.239,1,0)]
        for pocket in (1.51,2.60):
            rail_profiles.extend(((pocket-.090,1,0),(pocket-.073,1,.022),
                                  (pocket+.073,1,.022),(pocket+.090,1,0)))
        rail_profiles.extend(((2.881,1,0),(2.896,.90,0)))
        for y, width, depth in rail_profiles:
            rail_sections.append([
                (side*.965+width*x,y,1.352+z)
                for x,z in (
                    (-.111,-.024),(.111,-.024),(.115,-.014),(.115,.012),
                    (.104,.024),(.052,.024),(.042,.023-depth),
                    (-.042,.023-depth),(-.052,.024),(-.104,.024),
                    (-.115,.012),(-.115,-.014),
                )
            ])
        rail = profile_loft("Bed rail cap",rail_sections,trim,root,unwrap=True)
        rail.data.materials.append(liner)
        for face in rail.data.polygons[:-2]:
            segment, edge = divmod(face.index,12)
            if rail_profiles[segment][2] and rail_profiles[segment+1][2] and edge == 6:
                face.material_index = 1
        # Leave openings in the liner so the straps can pass behind the anchor bars.
        for bottom, top in [(.969, 1.12), (1.24, 1.309)]:
            panel("Cargo liner band", (side*.845, 2.06, (bottom+top)/2),
                  (.052, 1.53, top-bottom), liner, .005)
        for start, end in [(1.295, 1.40), (1.62, 2.43), (2.65, 2.825)]:
            panel("Cargo liner between anchors", (side*.845, (start+end)/2, 1.18),
                  (.052, end-start, .12), liner, .005)
        for y in [1.51, 2.54]:
            panel("Recessed anchor backing", (side*.857, y, 1.18), (.021, .22, .12), trim, .008)
            for offset in (-.078,.078):
                panel("Anchor end block", (side*.829, y+offset, 1.18), (.052,.044,.058), alloy,.010)
                cylinder("Anchor mounting bolt",(side*.800,y+offset,1.193),
                         .009,.010,chrome,True,6,root,bevel_segments=1)
            # A bowed, flattened loop leaves a clear opening for a strap.
            sections = []
            for offset,depth in ((-.084,.825),(-.074,.812),(-.056,.795),
                                 (-.032,.787),(.032,.787),(.056,.795),
                                 (.074,.812),(.084,.825)):
                sections.append([
                    (side*(depth+dx),y+offset,1.17+dz)
                    for dx,dz in ((-.009,-.007),(-.006,-.011),(.006,-.011),(.009,-.007),
                                  (.009,.007),(.006,.011),(-.006,.011),(-.009,.007))
                ])
            profile_loft("Formed cargo tie-down bridge",sections,alloy,root,unwrap=True)
        panel("Tail lamp housing", (side*.965, 2.852, 1.13), (.194, .16, .40), trim)
        for label, z, finish in [
            ("Rear tail lamp lens", .981, red),
            ("Rear reversing lens", 1.074, reverse),
            ("Rear brake lamp lens", 1.172, red),
            ("Rear indicator lens", 1.263, amber),
        ]:
            panel(label, (side*.965, 2.937, z), (.137, .032, .062), finish, .012)
        panel("Running board beam", (side*1.07, -.09, .59), (.21, 2.26, .09), trim)
        for y in [-.667, .475]:
            panel("Running board bracket", (side*.937, y, .562),
                  (.28, .104, .050), alloy, .012)
            panel("Running board grip pad", (side*1.079, y, .635),
                  (.167, 1.02, .021), liner, .010)
            for index in range(8):
                panel("Running board tread", (side*1.079, y + (index-3.5)*.112, .648),
                      (.137, .032, .013), trim, .004)
        panel("Running board outer trim", (side*1.174, -.09, .609),
              (.019, 2.15, .026), alloy, .007)
        panel("Cab window divider", (side*.894, -.03, 1.65), (.086, .082, .62), trim)
        for y in [-.56, .67]:
            z = 1.213
            hit, surface, _, _ = body_surface.ray_cast((side*1.4, y, z), (-side, 0, 0))
            if not hit:
                raise ValueError("Door handle outside pickup body")
            x = surface.x
            panel("Door pull bezel", (x+side*.004, y, z), (.022, .231, .082), trim, .011)
            panel("Door pull finger pocket", (x+side*.013, y, z-.006),
                  (.011, .175, .042), liner, .005)
            for end in [-1, 1]:
                panel("Door pull end mount", (x+side*.024, y+end*.079, z+.009),
                      (.029, .036, .034), trim, .009)
            panel("Door pull bridge", (x+side*.039, y, z+.011),
                  (.028, .179, .025), alloy, .008)
            if y < 0:
                cylinder("Front door lock cylinder", (x+side*.017, y+.095, z-.018),
                         .008, .006, chrome, vertices=16, root=root)
                panel("Front door key slot", (x+side*.021, y+.095, z-.018),
                      (.002, .008, .002), liner, .0008)
        # The outer shut line follows the sills and rises around both doors.
        for label, path in [
            ("Door perimeter", [(-1.32, 1.302), (-1.30, 1.17), (-1.226, .877),
                                (-1.184, .818), (-1.098, .792), (-.74, .767),
                                (-.035, .767), (.69, .767), (.895, .791),
                                (.992, .860), (1.078, 1.04), (1.114, 1.293)]),
            ("Door centre", [(-.035, .771), (-.035, 1.014), (-.035, 1.19), (-.035, 1.309)]),
        ]:
            samples = []
            for start, end in zip(path, path[1:]):
                count = math.ceil(math.dist(start, end) / .025)
                samples.extend(
                    (start[0] + (end[0]-start[0])*i/count,
                     start[1] + (end[1]-start[1])*i/count)
                    for i in range(count)
                )
            samples.append(path[-1])
            sections = []
            for index, (y, z) in enumerate(samples):
                before = samples[max(0, index-1)]
                after = samples[min(len(samples)-1, index+1)]
                dy, dz = after[0]-before[0], after[1]-before[1]
                length = math.hypot(dy, dz)
                section = []
                for width, relief in [(-.004, -.002), (-.0035, .003),
                                      (.0035, .003), (.004, -.002)]:
                    yy, zz = y - width*dz/length, z + width*dy/length
                    hit, surface, _, _ = body_surface.ray_cast((side*1.4, yy, zz), (-side, 0, 0))
                    if not hit:
                        raise ValueError(f"{label} outside pickup body")
                    section.append((surface.x+side*relief*2.35, yy, zz))
                sections.append(section)
            profile_loft(f"{label} shut line", sections, trim, root)
        panel("Mirror door mount", (side*.925, -.991, 1.516), (.102, .174, .115), trim, .024)
        stem = panel("Mirror stem", (side*1.033, -1.004, 1.519), (.239, .086, .063), trim, .021)
        stem.rotation_euler.z = -side*.12
        cylinder("Mirror folding pivot", (side*1.124, -1.020, 1.544),
                 .042, .067, trim, False, 20, root)
        outline = [(-.96, -.55), (-.74, -.91), (.55, -.98), (.92, -.69),
                   (1, .48), (.76, .89), (-.58, 1), (-.90, .74)]
        for label, finish, sections in [
            ("Mirror housing", trim, [(-1.112, .064, .043), (-1.09, .092, .064),
                                      (-1.035, .123, .085), (-.903, .123, .085),
                                      (-.875, .112, .076)]),
            ("Mirror glass gasket", rubber, [(-.878, .105, .070), (-.867, .105, .070)]),
            ("Mirror glass", chrome, [(-.870, .094, .061), (-.863, .094, .061)]),
        ]:
            rings = [
                [(side*(1.169+x*width), y, 1.577+z*height) for x, z in outline]
                for y, width, height in sections
            ]
            part = profile_loft(label, rings, finish, root)
            if label == "Mirror glass":
                for face in part.data.polygons:
                    face.use_smooth = False
        for y in [-1.78, 1.96]:
            # Sweep a rounded lip around the tyre, tapering the ends into the body.
            arch_sections = []
            for index in range(33):
                angle = math.radians(7 + 166 * index / 32)
                flare = min(1.0, min(index, 32-index) / 4)
                outer = 1.093 + .049 * flare
                profile = [
                    (.965, .503), (outer-.018, .503), (outer-.004, .514),
                    (outer, .537), (outer-.009, .563), (outer-.033, .581),
                    (1.052, .589), (.965, .577),
                ]
                arch_sections.append([
                    (side*x, y + radius*math.cos(angle), .433 + radius*math.sin(angle))
                    for x, radius in profile
                ])
            profile_loft("Continuous wheel arch molding", arch_sections, trim, root)
            wheel = cylinder("All terrain tire", (side*1.012, y, .433), .433, .326, rubber, root=root)
            barrel_profile = [(1.152, .229), (1.218, .229), (1.234, .234),
                              (1.237, .246), (1.230, .254), (1.152, .254)]
            barrel_sections = []
            for index in range(49):
                angle = index*math.tau/48
                barrel_sections.append([
                    (side*x, y+radius*math.cos(angle), .433+radius*math.sin(angle))
                    for x, radius in barrel_profile
                ])
            barrel = profile_loft("Alloy wheel barrel", barrel_sections, alloy, None, close_ends=False)
            attach(barrel, wheel)
            cylinder("Brake rotor behind spokes", (side*1.179, y, .433),
                     .183, .016, trim, root=wheel)
            caliper = panel("Red brake caliper", (side*1.188, y+.148, .562),
                            (.039, .083, .095), brake_enamel, .014)
            caliper.rotation_euler.x = -.66
            valve_angle = math.pi/8
            valve_y = y + .244*math.cos(valve_angle)
            valve_z = .433 + .244*math.sin(valve_angle)
            cylinder("Tire valve stem", (side*1.244, valve_y, valve_z),
                     .0047, .028, chrome, vertices=12, root=wheel)
            cylinder("Tire valve cap", (side*1.259, valve_y, valve_z),
                     .006, .010, trim, vertices=10, root=wheel)
            cylinder("Wheel hub mounting face", (side*1.212, y, .433),
                     .096, .032, alloy, root=wheel)
            cylinder("Center cap", (side*1.233, y, .433), .053, .022, chrome, root=wheel)
            for index in range(6):
                angle = index*math.tau/6
                cylinder("Wheel lug fastener",
                         (side*1.235, y+.071*math.cos(angle), .433+.071*math.sin(angle)),
                         .010, .012, chrome, vertices=6, root=wheel)
            for index in range(8):
                angle = index * math.tau/8
                spoke = panel("Wheel spoke", (side*1.222, y+.15*math.cos(angle), .433+.15*math.sin(angle)), (.034, .18, .038), alloy, .014, wheel)
                spoke.rotation_euler.x = angle
            tread = bpy.data.objects.new("Staggered tire tread", tread_mesh)
            bpy.context.collection.objects.link(tread)
            tread.location = (side*1.012, y, .433)
            attach(tread, wheel)
            bevel = tread.modifiers.new("Rounded tread edges", "BEVEL")
            bevel.width = .003
            bevel.segments = 1

    panel("Front bumper", (0, -2.85, .76), (2.10, .39, .32), trim, .11)
    panel("Lower intake", (0, -3.044, .80), (1.26, .052, .127), liner)
    panel("Skid plate", (0, -3.006, .647), (.84, .14, .12), alloy)
    tow_finish = material("Tow eye red enamel", (.43, .038, .021), .39, .39)
    for side in [-1, 1]:
        x = side*.558
        panel("Tow eye bumper pocket", (x, -3.041, .708), (.143, .032, .089), liner, .016)
        panel("Tow eye anchor lug", (x, -3.051, .734), (.041, .062, .021), tow_finish, .006)
        loop_sections = []
        for index in range(25):
            angle = index*math.tau/24
            loop_sections.append([
                (x + (.043 + .008*math.cos(tube))*math.cos(angle),
                 -3.075 + .008*math.sin(tube),
                 .709 + (.024 + .008*math.cos(tube))*math.sin(angle))
                for tube in (step*math.tau/8 for step in range(8))
            ])
        profile_loft("Forged tow eye", loop_sections, tow_finish, root, close_ends=False)
    panel("Grille surround", (0, -2.916, 1.155), (1.46, .17, .44), trim, .10)
    panel("Recessed grille", (0, -3.011, 1.158), (1.28, .025, .31), liner)
    build_grille(root)
    for side in [-1, 1]:
        panel("Headlight housing", (side*.849, -2.935, 1.241), (.335, .16, .221), trim)
        panel("LED signature channel", (side*.839, -3.019, 1.291),
              (.267, .024, .032), liner, .007)
        panel("LED light signature", (side*.839, -3.032, 1.291),
              (.242, .015, .016), white, .006)
        panel("Projector pocket", (side*.839, -3.019, 1.211),
              (.224, .026, .099), liner, .009)
        for label, offset, radius, depth, finish in [
            ("Projector rubber seal", -.035, .043, .018, rubber),
            ("Projector satin reflector", -.045, .036, .012, chrome),
            ("Projector lens", -.052, .028, .010, white),
        ]:
            optic = cylinder(label, (side*.825, -2.995+offset, 1.211),
                             radius, depth, finish, False, 32, root)
            optic.rotation_euler.x = math.pi/2
        panel("Headlamp inner diffuser", (side*.902, -3.036, 1.211),
              (.039, .020, .055), white, .009)
        panel("Front amber marker", (side*.972, -3.012, 1.227), (.025, .029, .115), amber)
        panel("Fog light", (side*.811, -3.041, .777), (.131, .022, .047), white)
    # The crown reaches 1.50 m. Keep the marker row clear of it inside a
    # hollow intake with a flared lip and a shallow ramp back to the bonnet.
    sections = []
    for y, width, top in [
        (-2.370, .386, 1.591), (-2.350, .395, 1.607), (-2.270, .401, 1.613),
        (-2.080, .398, 1.590), (-1.815, .375, 1.518), (-1.690, .348, 1.487),
    ]:
        half = [(width, 1.381), (width, top-.068), (width-.038, top-.018),
                (width-.078, top-.004), (0, top)]
        inner = [(0, top-.025), (width-.084, top-.030),
                 (width-.061, top-.042), (width-.042, top-.074), (width-.042, 1.385)]
        outer = half + [(-x, z) for x, z in reversed(half[:-1])]
        inside = [(-x, z) for x, z in reversed(inner[1:])] + inner
        sections.append([(x, y, z) for x, z in outer + inside])
    profile_loft("Raised hood scoop", sections, trim, root)
    panel("Scoop opening", (0, -2.302, 1.516), (.684, .022, .104), liner, .007)
    for x in [-.16, 0, .16]:
        panel("Scoop marker", (x, -2.319, 1.535), (.051, .022, .019), amber, .005)

    plate_white = material("Reflective plate enamel", (.84, .86, .82), .02, .44)
    plate_blue = material("Blue registration band", (.023, .089, .39), .02, .48)
    for end, y, z in [("Front", -3.076, .779), ("Rear", 3.054, .723)]:
        direction = math.copysign(1, y)
        panel(f"{end} plate holder", (0, y, z), (.487, .036, .119), trim, .014)
        panel("Front number plate" if end == "Front" else "Registration plate", (0, y+direction*.022, z),
              (.455, .014, .094), plate_white, .004)
        panel(f"{end} plate blue band", (direction*.201, y+direction*.030, z),
              (.043, .004, .083), plate_blue, .002)
        number = text_obj(f"{end} registration", "HBR 264", (0, y+direction*.0306, z),
                          .067, liner, root=root, flat=True)
        number.rotation_euler = (math.pi/2, 0, math.pi if direction > 0 else 0)
        xs = [vertex.co.x for vertex in number.data.vertices]
        ys = [vertex.co.y for vertex in number.data.vertices]
        number.location.x = direction*((min(xs)+max(xs))*.5-.012)
        number.location.z -= (min(ys)+max(ys))*.5

    for x in [-.154, .154]:
        panel("Rear plate lamp housing", (x, 3.074, .785), (.078, .046, .027), trim, .008)
        panel("Rear plate lamp diffuser", (x, 3.085, .773), (.060, .026, .009), white, .003)

    # Cut the cabin after the exterior fittings have sampled the body surface.
    cabin_cutter = panel("Cabin volume tool", (0, -.07, 1.48),
                         (1.72, 2.38, 1.26), trim, .042)
    with bpy.context.temp_override(object=body, active_object=body):
        for modifier_name in [modifier.name for modifier in body.modifiers]:
            bpy.ops.object.modifier_apply(modifier=modifier_name)
    opening = body.modifiers.new("Passenger compartment", "BOOLEAN")
    opening.operation = 'DIFFERENCE'
    opening.solver = 'EXACT'
    opening.material_mode = 'TRANSFER'
    opening.object = cabin_cutter
    with bpy.context.temp_override(object=body, active_object=body):
        bpy.ops.object.modifier_apply(modifier=opening.name)
    bpy.data.objects.remove(cabin_cutter, do_unlink=True)

    mesh = bmesh.new()
    mesh.from_mesh(body.data)
    bmesh.ops.dissolve_degenerate(mesh, dist=.0002, edges=list(mesh.edges))
    mesh.to_mesh(body.data)
    mesh.free()
    bpy.ops.object.select_all(action="DESELECT")
    body.select_set(True)
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(island_margin=.009)
    bpy.ops.object.mode_set(mode='OBJECT')

    floor_finish = material("Pickup molded cabin flooring", (.033, .039, .043), 0, .88)
    panel("Pickup cabin floor", (0, -.07, .884), (1.65, 2.29, .046), floor_finish, .014)
    for side in (-1, 1):
        panel("Pickup inner sill trim", (side*.835, -.07, 1.055),
              (.055, 2.19, .29), trim, .024)
        panel("Pickup front seat pedestal", (side*.432, -.285, .969),
              (.331, .338, .137), trim, .026)
    panel("Pickup rear bench base", (0, .715, .958), (1.38, .44, .116), trim, .035)
    panel("Pickup rear bench cushion", (0, .706, 1.052), (1.413, .462, .124), bolster, .045)
    from passenger_trim_finish import prepare
    prepare()
    export_vehicle(root, "dam_pickup.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(PROJECT / "source_blender" / "dam_pickup.blend"), compress=True)


if __name__ == "__main__":
    build_pickup()
