"""Build a Swedish police helicopter with independently animated rotor hubs."""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from helicopter_trim import door_seal
from build_vehicles import clear_scene, cube, cylinder, material, pipe, export_vehicle, text_obj, profile_loft, SOURCE_DIR

clear_scene()
def pivot(name, parent=None, position=(0,0,0)):
    node=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(node)
    node.parent=parent
    node.location=position
    return node

root=pivot("Polishelikopter")
blue=material("Polis blue lacquer",(.025,.17,.46),.36,.27)
white=material("White enamel",(.86,.90,.92),.25,.32)
red=material("Signal red",(.78,.022,.018),.20,.31)
glass=material("Smoked canopy",(.021,.068,.102),.48,.14)
graphite=material("Graphite composite",(.036,.043,.049),.18,.38)
metal=material("Rotor hardware",(.32,.37,.4),.76,.28)

def shell(name, stations, paint):
    verts=[]
    faces=[]
    indices=[]
    sides=40
    for y,w,z,h in stations:
        for i in range(sides):
            a=math.tau*i/sides
            verts.append((w*math.cos(a),y,z+h*math.sin(a)))
    for j in range(len(stations)-1):
        for i in range(sides):
            k=(i+1)%sides
            faces.append((j*sides+i,(j+1)*sides+i,(j+1)*sides+k,j*sides+k))
            indices.append(paint(j,i,math.sin(math.tau*(i+.5)/sides)))
    faces.extend([tuple(range(sides)),tuple(reversed(range(len(verts)-sides,len(verts))))])
    indices.extend([0,0])
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    uv = mesh.uv_layers.new(name="Fuselage")
    first_y, last_y = stations[0][0], stations[-1][0]
    for face in mesh.polygons:
        if face.index < len(faces) - 2:
            station, column = divmod(face.index, sides)
            for loop, row, edge in zip(face.loop_indices,
                                       (station, station+1, station+1, station),
                                       (column, column, column+1, column+1)):
                uv.data[loop].uv = (.02 + .70*(stations[row][0]-first_y)/(last_y-first_y),
                                    .02 + .96*edge/sides)
        else:
            forward = face.index == len(faces) - 2
            _, width, center, height = stations[0 if forward else -1]
            for loop, index in zip(face.loop_indices, face.vertices):
                x, _, z = verts[index]
                uv.data[loop].uv = (.86 + .10*x/width,
                                    (.25 if forward else .75) + .21*(z-center)/height)
    for m in [blue, white, glass, red]:
        mesh.materials.append(m)
    if paint == cabin_paint:
        mesh.materials.append(smoke)
        mesh.materials.append(graphite)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=root
    for face,idx in zip(mesh.polygons,indices):
        face.material_index=idx
        face.use_smooth=True
    return obj

smoke = material("Rear observation glazing", (.024, .061, .095), .39, .17)
seal_vertices = []
seal_faces = []


def cabin_paint(j,i,s):
    if j < 3 and s > .09:
        return 2
    if j<9 and .09<s<.91 and j not in (3,6) and i not in (9,10):
        return 4 if j >= 7 else 2
    if j in (3, 6) and .09 < s < .91:
        return 5
    return 1 if s > -.53 else 0

cabin = shell("Glazed passenger fuselage",[(-3.45,.07,1.39,.10),(-3.22,.59,1.39,.52),
      (-2.75,.95,1.48,.84),(-2.05,1.09,1.54,1.01),(-1.98,1.10,1.55,1.02),
      (-1.25,1.13,1.56,1.08),(-.79,1.14,1.56,1.09),(-.71,1.14,1.56,1.09),
      (.03,1.13,1.55,1.07),(.80,1.05,1.55,.97),(1.57,.81,1.57,.75),(2.3,.40,1.64,.38)],cabin_paint)
shell("Tapered tail boom",[(1.6,.55,1.69,.49),(2.7,.38,1.74,.36),
      (4.3,.22,1.9,.23),(4.80,.14,2.05,.15),
      (5.16,.124,2.055,.130),(5.43,.107,2.061,.103),
      (5.53,.066,2.061,.075)],lambda j,i,s:0)


def cabin_surface(side, y, z, offset):
    hit, contact, _, _ = cabin.ray_cast((side * 2, y, z), (-side, 0, 0))
    if not hit:
        raise ValueError(f"Door detail misses fuselage at {(side, y, z)}")
    return (contact.x + side * offset, y, z)


def windscreen_surface(x, z, offset):
    hit, contact, _, _ = cabin.ray_cast((x, -4, z), (0, 1, 0))
    if not hit:
        raise ValueError(f"Detail misses windscreen at {(x, z)}")
    return (x, contact.y - offset, z)


pipe("Windscreen center mullion", [
    windscreen_surface(0, 1.49 + 1.02 * step / 40, .010)
    for step in range(41)
], .023, graphite, root)

landing_glass = material("Landing lamp glass", (.86, .93, 1.0), .12, .20, .65)
for side in [-1,1]:
    light_x = side * .39
    for name, offset, radius, depth, finish in (
        ("Landing lamp housing", .012, .122, .116, graphite),
        ("Landing lamp reflector", .069, .095, .037, metal),
        ("Landing lamp lens", .089, .075, .018, landing_glass),
    ):
        lamp = cylinder(name, windscreen_surface(light_x, .99, offset),
                        radius, depth, finish, False, 24, root)
        lamp.rotation_euler.x = 1.30
    pivot_point = windscreen_surface(side * .34, 1.49, .015)
    mount = cylinder("Windscreen wiper pivot", pivot_point, .043, .046, graphite, False, 20, root)
    mount.rotation_euler.x = math.pi / 2
    pipe("Windscreen wiper arm", [
        windscreen_surface(side * (.34 + .16 * step / 12), 1.49 + .40 * step / 12, .033)
        for step in range(13)
    ], .013, metal, root)
    pipe("Windscreen wiper blade", [
        windscreen_surface(side * (.45 + .12 * step / 12), 1.73 + .37 * step / 12, .018)
        for step in range(13)
    ], .020, graphite, root)
    text_obj("Police fuselage lettering","POLIS",(side*1.15,-side*.68,1.14),.40,blue,-side,root)
    for outline in (
        ((-2.01, 2.33), (-.78, 2.34), (-.78, .94), (-1.89, .94), (-2.01, 1.10)),
        ((-.68, 2.34), (.67, 2.25), (.75, 1.07), (.60, .94), (-.68, .94)),
    ):
        door_seal(cabin, side, outline, seal_vertices, seal_faces)
    for handle_y in (-1.02, .48):
        cube("Recessed cabin handle surround", cabin_surface(side, handle_y, 1.55, .002),
             (.027, .235, .066), graphite, .013, root)
        cube("Cabin door pull", cabin_surface(side, handle_y, 1.55, .020),
             (.024, .164, .028), metal, .008, root)
    hit, contact, normal, _ = cabin.ray_cast((side * 2, 1.22, 1.34), (-side, 0, 0))
    assert hit
    normal = normal.normalized()
    if normal.x * side < 0:
        normal = -normal
    for name, offset, radius, depth, finish in (
        ("Service port seal", .006, .081, .025, graphite),
        ("Service port cap", .014, .065, .018, blue),
    ):
        component = cylinder(name, contact + normal * offset, radius, depth,
                             finish, False, 24, root)
        component.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
    pipe("Tubular landing skid", [
        (side * 1.08, -2.46, .35), (side * 1.08, -2.30, .23),
        (side * 1.08, -2.13, .16), (side * 1.08, -1.94, .13),
        (side * 1.08, 1.45, .13), (side * 1.08, 1.64, .18),
    ], .057, graphite, root)
    # Form replaceable wear shoes over the lower arc of each skid tube.
    wear_angles = [math.radians(-60 + step * 15) for step in range(9)]
    for start, end in ((-1.82,-1.30),(.61,1.30)):
        sections = []
        for y, outer in ((start,.059),(start+.024,.064),
                         (end-.024,.064),(end,.059)):
            section = [(side*1.08 + radius*math.sin(angle), y,
                        .130 - radius*math.cos(angle))
                       for radius, angles in ((outer,wear_angles),(.054,reversed(wear_angles)))
                       for angle in angles]
            sections.append(section)
        profile_loft("Skid replaceable wear shoe",sections,metal,root,unwrap=True)
    for y in (-1.55, .78):
        pipe("Landing skid cross brace", [
            (side * .47, y, .81), (side * .71, y, .61),
            (side * .92, y, .38), (side * 1.08, y, .17),
        ], .054, blue, root)
        cube("Landing skid saddle", (side * 1.08, y, .173),
             (.147, .167, .075), metal, .023, root)
    cube("Cabin access step", (side * 1.08, -1.05, .195),
         (.237, .49, .044), metal, .018, root)
    cube("Cabin step grip", (side * 1.08, -1.05, .221),
         (.195, .43, .014), graphite, .006, root)
    for row in range(7):
        y = -1.20 + row * .050
        cube("Cabin step tread rib", (side * 1.08, y, .231),
             (.159,.014,.010), graphite,.003,root,bevel_segments=1)
    for x in (side * 1.08 - .086, side * 1.08 + .086):
        for y in (-1.241, -.859):
            cylinder("Cabin step countersunk fastener", (x,y,.228),
                     .008,.006,metal,False,12,root,bevel_segments=1)
fin_root = []
for z, center, half_length, half_width in (
    (2.041,5.37,.213,.086), (2.155,5.405,.273,.111),
    (2.45,5.456,.320,.092), (2.68,5.49,.344,.066),
    (2.80,5.53,.278,.043),
):
    fin_root.append([(x*half_width, center+y*half_length, z) for x,y in (
        (-.52,-1),(.52,-1),(1,-.72),(1,.72),
        (.52,1),(-.52,1),(-1,.72),(-1,-.72),
    )])
profile_loft("Tail fin root fairing", fin_root, blue, root, unwrap=True)
for z,y,dy,dz,finish in [(2.85,5.525,.82,.38,white),(3.09,5.57,.80,.16,red)]:
    fin=cube("Tail fin",(0,y,z),(.11,dy,dz),finish,.038,root)
    fin.rotation_euler.x=-.22
cube("Tailplane",(0,4.57,1.92),(2.22,.44,.072),white,.035,root)
for side, position, color in [
    (1, "Port", (.94, .018, .024)),
    (-1, "Starboard", (.025, .82, .20)),
]:
    lens = material(f"{position} navigation glass", color, .08, .28, 2.6)
    cube(f"{position} navigation lamp housing", (side * 1.09, 4.53, 1.92),
         (.14, .20, .092), graphite, .032, root)
    cube(f"{position} navigation lamp lens", (side * 1.165, 4.53, 1.92),
         (.046, .143, .066), lens, .021, root)
aft_lens = material("Aft navigation glass", (.92, .95, 1.0), .06, .26, 1.7)
cube("Aft navigation lamp housing", (0, 5.955, 3.035), (.134, .112, .082), graphite, .025, root)
cube("Aft navigation lamp lens", (0, 6.012, 3.035), (.094, .032, .055), aft_lens, .012, root)
cube("Turbine housing", (0, .09, 2.52), (1.25, 2.26, .53), blue, .24, root)
for side in (-1, 1):
    cube("Turbine intake recess", (side * .624, -.38, 2.54),
         (.045, .54, .20), graphite, .021, root)
    # Rolled frame around the intake grille. The corners follow the recessed panel.
    rim = []
    for center_y, center_z, start_angle in (
        (-.608, 2.470, 180), (-.152, 2.470, 270),
        (-.152, 2.610, 0), (-.608, 2.610, 90),
    ):
        for step in range(5):
            angle = math.radians(start_angle + step * 22.5)
            rim.append((side*.648, center_y+.024*math.cos(angle),
                        center_z+.016*math.sin(angle)))
    pipe("Turbine intake rolled frame", rim, .010, metal, root, closed=True)
    for index in range(6):
        louver = cube("Turbine intake louver", (side * .651, -.59 + index * .084, 2.54),
                      (.037, .033, .148), metal, .008, root)
        louver.rotation_euler.z = side * .32
    for y in (-.613, -.147):
        cylinder("Turbine intake frame fastener", (side*.653, y, 2.54),
                            .008, .015, metal, True, 16, root)

    outlet_center = (side * .357, 1.208, 2.54)
    exhaust = cylinder("Turbine exhaust recess", outlet_center, .122, .089, graphite, False, 28, root)
    exhaust.rotation_euler.x = math.pi / 2
    bpy.ops.mesh.primitive_torus_add(
        location=(outlet_center[0], 1.255, outlet_center[2]), rotation=(math.pi / 2, 0, 0),
        major_radius=.117, minor_radius=.021, major_segments=32, minor_segments=10,
    )
    lip = bpy.context.object
    lip.name = "Turbine exhaust lip"
    lip.parent = root
    lip.data.materials.append(metal)
    for polygon in lip.data.polygons:
        polygon.use_smooth = True
cylinder("Mast",(0,-.27,2.99),.095,.47,metal,False,20,root)
main=pivot("MainRotor",root,(0,-.27,3.21))
tail=pivot("TailRotor",root,(.254,5.35,2.05))
for name, height, radius, depth, finish in [
    ("Main rotor hub", 0, .29, .13, metal),
    ("Main rotor cap", .093, .19, .074, blue),
]:
    component = cylinder(name, (0, 0, height), radius, depth, finish, False, 32, main)
    component.matrix_parent_inverse.identity()
tail_hub = cylinder("Tail rotor hub", (0, 0, 0), .106, .153, metal, True, 24, tail)
tail_hub.matrix_parent_inverse.identity()
for i in range(4):
    angle = math.tau*i/4
    radial = Vector((-math.sin(angle),math.cos(angle),0))
    blade = cube("Main blade",(0,0,0),(.19,4.09,.047),graphite,.02,main)
    blade.location = radial * (.35 + 4.09/2)
    blade.rotation_euler.z = angle
    blade.matrix_parent_inverse.identity()
    cuff = cube("Main blade root cuff", (0,0,0), (.235,.39,.085), metal,.025,main)
    cuff.location = radial*.365
    cuff.rotation_euler.z = angle
    cuff.matrix_parent_inverse.identity()

    # Each tail blade is a closed mesh with integral contrasting bands.
    radial = Vector((0,-math.sin(angle),math.cos(angle)))
    across = Vector((0,math.cos(angle),math.sin(angle)))
    sections = []
    for span, width, thickness, sweep in (
        (.062,.026,.014,0),(.141,.050,.014,.006),(.300,.056,.011,.009),
        (.370,.054,.010,.008),(.503,.052,.009,.006),
        (.554,.049,.008,.004),(.615,.038,.007,0),(.630,.024,.006,-.003),
    ):
        sections.append([
            radial*span+across*(sweep+width*y)+Vector((thickness*x,0,0))
            for x,y in ((-.62,-1),(.38,-1),(1,-.60),(1,.57),
                        (.32,1),(-.65,1),(-1,.50),(-1,-.53))
        ])
    tail_blade = profile_loft("Tail blade",sections,graphite,tail,unwrap=True)
    tail_blade.data.materials.append(white)
    for face in tail_blade.data.polygons:
        if face.index//8 in (2,4):
            face.material_index = 1

    # The outer pitch link and blade grip are part of the rotating assembly.
    grip = cube("Tail rotor root grip",radial*.125,(.052,.094,.116),metal,.014,tail)
    grip.rotation_euler.x = angle
    grip.matrix_parent_inverse.identity()
    spindle = cylinder("Tail rotor grip pin",radial*.118+Vector((.030,0,0)),
                       .021,.022,graphite,True,16,tail)
    spindle.matrix_parent_inverse.identity()
    link_base = Vector((.078,0,0))+radial*.051+across*.023
    link_end = Vector((.032,0,0))+radial*.164+across*.033
    link_span = link_end-link_base
    link = cylinder("Tail pitch link rod",link_base.lerp(link_end,.5),
                    .011,link_span.length,metal,False,16,tail)
    link.rotation_euler = link_span.to_track_quat("Z","Y").to_euler()
    link.matrix_parent_inverse.identity()
    for point in (link_base,link_end):
        eye = cylinder("Tail pitch link eye",point,.017,.024,metal,True,16,tail)
        eye.matrix_parent_inverse.identity()

face = cylinder("Tail rotor hub end cap",(.084,0,0),.051,.028,blue,True,24,tail)
face.matrix_parent_inverse.identity()

# The gearbox bridges the tail shell and the outboard rotor hub.
cylinder("Tail gearbox casing",(.102,5.35,2.05),.128,.128,blue,True,28,root)
cylinder("Tail gearbox shaft sleeve",(.168,5.35,2.05),.065,.044,metal,True,24,root)
cylinder("Tail gearbox inspection flange",(.153,5.35,2.05),.132,.023,metal,True,32,root)
for index in range(6):
    angle = math.tau*index/6
    cylinder("Tail gearbox flange bolt",(.167,5.35+.108*math.cos(angle),2.05+.108*math.sin(angle)),
             .015,.017,graphite,True,6,root)
# Keep the four fixed door seals in one surface.
trim = bpy.data.meshes.new("Patrol door seals")
trim.from_pydata(seal_vertices, [], seal_faces)
trim.update()
trim.materials.append(graphite)
trim_node = bpy.data.objects.new(trim.name, trim)
bpy.context.collection.objects.link(trim_node)
trim_node.parent = root

# A belly-mounted observation camera with a swivel collar and inset optics.
# Revolve the profiles around the viewing axis and the vertical mounting axis.
pod_vertices = []
pod_faces = []
pod_finishes = []


def turned(center, axis, rings, sides=24):
    start = len(pod_vertices)
    x_axis = Vector((1, 0, 0))
    y_axis = axis.cross(x_axis)
    for row, (depth, radius, finish) in enumerate(rings):
        for i in range(sides):
            angle = i * math.tau / sides
            radial = x_axis * math.cos(angle) + y_axis * math.sin(angle)
            pod_vertices.append(center + axis * depth + radial * radius)
        if row:
            for i in range(sides):
                a = start + (row - 1) * sides + i
                b = start + (row - 1) * sides + (i + 1) % sides
                pod_faces.append((a, b, b + sides, a + sides))
                pod_finishes.append(finish)
    last = start + (len(rings) - 1) * sides
    pod_faces.extend([tuple(reversed(range(start, start + sides))), tuple(range(last, last + sides))])
    pod_finishes.extend([rings[0][2], rings[-1][2]])


center = Vector((0, -2.94, .46))
turned(center, Vector((0, 0, 1)), [
    (.147, .126, 0), (.17, .15, 0), (.20, .15, 0), (.204, .133, 1),
    (.234, .133, 1), (.24, .155, 0), (.38, .175, 0),
])
view = Vector((0, -1, -.28)).normalized()
turned(center, view, [
    (-.223, .04, 0), (-.20, .106, 0), (-.16, .16, 0), (-.085, .21, 0),
    (.01, .226, 0), (.09, .208, 0), (.144, .173, 0), (.155, .162, 1),
    (.155, .148, 1), (.149, .144, 0),
])
for offset, radius in [(-.051, .082), (.087, .044)]:
    turned(center + Vector((offset, 0, 0)), view, [
        (.148, radius, 0), (.166, radius, 0), (.171, radius * .9, 1),
        (.171, radius * .78, 0), (.169, radius * .74, 2), (.174, radius * .45, 2),
    ], 16)
pod = bpy.data.meshes.new("Patrol observation camera")
pod.from_pydata(pod_vertices, [], pod_faces)
pod.update()
for finish in (graphite, metal, smoke):
    pod.materials.append(finish)
for polygon, index in zip(pod.polygons, pod_finishes):
    polygon.material_index = index
    polygon.use_smooth = len(polygon.vertices) == 4
pod_node = bpy.data.objects.new(pod.name, pod)
bpy.context.collection.objects.link(pod_node)
pod_node.parent = root

# Repack the narrow strips and lettering after curve conversion.
bpy.ops.object.select_all(action="DESELECT")
tubes = [part for part in root.children if part.type == "CURVE"]
for part in tubes:
    part.select_set(True)
bpy.context.view_layer.objects.active = tubes[0]
bpy.ops.object.convert(target="MESH")
lettering = [part for part in root.children if part.name.startswith("Police fuselage lettering")]
for part in lettering:
    part.select_set(True)
for part in [*tubes, *lettering]:
    while part.data.uv_layers:
        part.data.uv_layers.remove(part.data.uv_layers[0])
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")

# Keep the two sides separate for visibility and combine fixed metalwork.
for prefix in ("Cabin step tread rib", "Turbine intake louver"):
    for side in (-1, 1):
        parts = [obj for obj in root.children
                 if obj.name.startswith(prefix) and obj.location.x * side > 0]
        bpy.ops.object.select_all(action="DESELECT")
        for part in parts:
            part.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.join()
        bpy.context.object.name = prefix + ("s left" if side < 0 else "s right")

export_vehicle(root,"polishelikopter.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Polishelikopter.blend"))
