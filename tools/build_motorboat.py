"""Create the open centre-console launch and its editable Blender source."""
import json
import math
import subprocess
import tempfile
import sys
from pathlib import Path

import bpy
from mathutils import Quaternion, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene, cube, cylinder, material, mesh_from_rings, pipe, profile_loft, export_vehicle, SOURCE_DIR

clear_scene()
root = bpy.data.objects.new("Centre console launch", None)
bpy.context.collection.objects.link(root)
white = material("Ivory gelcoat", (.86,.87,.83), .15,.23)
deck = material("Non-slip moulded deck", (.65,.68,.65))
rubber = material("Rubber rubbing strake", (.019,.023,.024))
steel = material("Polished marine stainless", (.66,.72,.73), .92,.18)
glass = material("Tinted windscreen", (.37,.62,.67), .10,.13)
bsdf = next(node for node in glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
bsdf.inputs["Alpha"].default_value = .44
seat = material("Blue marine vinyl", (.028,.077,.13), .05,.44)

def box(name, xyz, size, finish, bevel=.035):
    return cube(name, xyz, size, finish, bevel, root)

def tube(name, a, b, radius, finish):
    a,b = Vector(a),Vector(b)
    obj = cylinder(name,(a+b)/2,radius,(b-a).length,finish,False,12,root)
    obj.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()
    return obj

stations = [(-2.50,.07,.78),(-2.26,.42,.73),(-1.82,.77,.66),(-1.12,.96,.61),
            (0,1,.58),(1.45,.94,.54),(2.12,.87,.52)]
bootstripe = material("Waterline blue stripe",(.025,.107,.166),.15,.42)
bottom_coat = material("Lower hull grey gelcoat",(.33,.40,.42),.12,.50)

def section(y,w,b,s,h):
    chine_z = min(b + .24, .061)
    stripe_edges = []
    for z in (.080,.119):
        x = w * (.83 + .17*(z-chine_z)/(h-chine_z))
        stripe_edges.append((x,y,z))
    lower_flare = (w*.43,y,b+.106)
    chine = (w*.83,y,chine_z)
    outer = [lower_flare,chine,*stripe_edges,(w,y,h)]
    return [(0,y,b),*[(-x,y,z) for x,y,z in outer],
            (-w*.89,y,h),(-w*.73,y,.14),(w*.73,y,.14),(w*.89,y,h),
            *reversed(outer)]

hull = mesh_from_rings("Open V hull",[(y,w,-.32+.17*max(0,-y-1),0,h) for y,w,h in stations],
                       white,root,.012,section)
hull.data.materials.append(bottom_coat)
hull.data.materials.append(bootstripe)
for face in hull.data.polygons:
    elevations = [hull.data.vertices[index].co.z for index in face.vertices]
    if max(elevations) <= .0801:
        face.material_index = 1
    elif min(elevations) >= .0799 and max(elevations) <= .1191:
        face.material_index = 2
# Sweep a single extruded rubbing strake around the bow. Its flat inner face
# keys into the gelcoat seam while the rounded outer face takes the contact.
strake_path = [
    Vector((side * w,y,h-.046))
    for side, run in ((-1,reversed(stations)),(1,stations))
    for y,w,h in run
]
strake_profile = ((-.023,-.021),(-.012,-.028),(.009,-.028),(.027,-.019),
                  (.034,-.006),(.034,.009),(.024,.022),(.006,.029),(-.023,.025))
strake_sections = []
for i, point in enumerate(strake_path):
    tangent = strake_path[min(i+1,len(strake_path)-1)] - strake_path[max(0,i-1)]
    outward = Vector((tangent.y,-tangent.x,0)).normalized()
    strake_sections.append([point + outward * depth + Vector((0,0,height))
                            for depth,height in strake_profile])
profile_loft("Continuous gunwale rubbing strake",strake_sections,rubber,root,unwrap=True)

for side in [-1,1]:
    for i in range(1,len(stations)):
        y,w,h=stations[i]
        py,pw,ph=stations[i-1]
        if i<=3:
            tube("Bow pulpit",(side*pw,py,ph+.36),(side*w,y,h+.36),.019,steel)
            tube("Pulpit leg",(side*w,y,h),(side*w,y,h+.36),.016,steel)
box("Forward casting deck",(0,-1.57,.42),(1.19,.79,.17),deck,.065)
# The cleat stands clear of the locker lid so a line can pass beneath the horns.
cleat_y = -1.805
box("Bow cleat bedding seal",(0,cleat_y,.506),(.173,.072,.010),rubber,.004)
box("Bow cleat mounting foot",(0,cleat_y,.517),(.169,.067,.017),steel,.007)
for x in (-.049,.049):
    tube("Bow cleat stand-off",(x,cleat_y,.522),(x,cleat_y,.570),.017,steel)
for x in (-.068,.068):
    for dy in (-.017,.017):
        cylinder("Bow cleat mounting screw",(x,cleat_y+dy,.527),
                 .007,.005,steel,False,12,root)
horn_sections = []
for x,width,height,z in [
    (-.122,.006,.005,.574),(-.116,.012,.008,.574),
    (-.087,.015,.011,.573),(-.051,.019,.016,.569),
    (0,.021,.014,.570),(.051,.019,.016,.569),
    (.087,.015,.011,.573),(.116,.012,.008,.574),(.122,.006,.005,.574),
]:
    horn_sections.append([
        (x,cleat_y+width*math.cos(angle),z+height*math.sin(angle))
        for angle in (math.tau*i/16 for i in range(16))
    ])
cleat = profile_loft("Cast stainless bow cleat",horn_sections,steel,root,unwrap=True)
for face in cleat.data.polygons:
    face.use_smooth = face.loop_total == 4
box("Bow locker gasket", (0,-1.446,.508), (.654,.244,.016), rubber,.006)
box("Bow locker lid", (0,-1.446,.527), (.628,.217,.027), deck,.011)
for x in (-.208,.208):
    box("Bow locker hinge deck leaf", (x,-1.297,.512), (.067,.035,.025), steel,.004)
    box("Bow locker hinge lid leaf", (x,-1.349,.540), (.067,.027,.012), steel,.004)
    tube("Bow locker hinge barrel", (x-.028,-1.320,.534), (x+.028,-1.320,.534), .012, steel)
    for dx in (-.020,.020):
        cylinder("Bow locker hinge screw", (x+dx,-1.299,.526), .007,.005, steel,False,12,root)
box("Bow locker pull frame", (0,-1.513,.540), (.111,.050,.012), steel,.004)
box("Bow locker pull recess", (0,-1.513,.547), (.086,.032,.006), rubber,.002)
tube("Bow locker lift bail", (-.037,-1.517,.551), (.037,-1.517,.551), .004, steel)
console = box("Centre console",(0,-.26,.57),(.91,.61,.74),white,.11)
instrument_trim = material("Helm instrument surround",(.034,.051,.056),.13,.53)
instrument_glass = material("Recessed gauge faces",(.024,.037,.041),.13,.26)
instrument_marker = material("Gauge markings",(.67,.84,.83),.06,.40)
cutter = box("Instrument recess cutter",(-.205,.044,.760),(.354,.119,.242),instrument_trim,.031)
opening = console.modifiers.new("Flush helm instrument opening","BOOLEAN")
opening.object = cutter
opening.operation = "DIFFERENCE"
bpy.context.view_layer.objects.active = console
bpy.ops.object.modifier_apply(modifier=opening.name)
bpy.data.objects.remove(cutter,do_unlink=True)
box("Helm instrument carrier",(-.205,-.007,.760),(.341,.026,.228),instrument_trim,.012)
for x in (-.287,-.125):
    tube("Gauge trim ring",(x,.008,.784),(x,.022,.784),.064,steel)
    tube("Recessed gauge dial",(x,.023,.784),(x,.026,.784),.056,instrument_glass)
    for index in range(7):
        angle = math.radians(-120 + index*40)
        tube("Gauge tick",(x+.043*math.sin(angle),.027,.784+.043*math.cos(angle)),
             (x+.050*math.sin(angle),.027,.784+.050*math.cos(angle)),.0016,instrument_marker)
    tube("Gauge needle",(x,.028,.784),(x-.029,.028,.797),.0025,instrument_marker)
for x in (-.303,-.247,-.191,-.135,-.079):
    box("Recessed helm switch",(x,.020,.686),(.030,.017,.024),rubber,.004)

# A single-lever side control leaves the gauge recess and wheel clear.
box("Throttle mounting gasket",(.448,-.202,.744),(.030,.245,.224),instrument_trim,.010)
box("Throttle control housing",(.492,-.202,.744),(.083,.220,.198),rubber,.028)
axle = Vector((.540,-.151,.779))
cylinder("Throttle shaft collar",axle,.047,.026,steel,True,24,root)
for y in (-.275,-.119):
    cylinder("Throttle housing fastener",(.534,y,.682),.008,.009,steel,True,12,root)

control = bpy.data.objects.new("LaunchThrottlePivot",None)
bpy.context.collection.objects.link(control)
control.parent = root
control.location = axle
cube("Throttle swept lever",(.023,.026,.067),(.035,.045,.147),steel,.011,control).rotation_euler.x = -.35
cube("Throttle grip",(.023,.049,.144),(.067,.080,.072),rubber,.023,control)
cube("Throttle neutral release",(.059,.053,.138),(.012,.029,.026),instrument_trim,.005,control)
for part in control.children:
    part.matrix_parent_inverse.identity()

screen=box("Spray screen",(0,-.51,1.18),(.99,.047,.65),glass,.016)
screen.rotation_euler.x=-.22
for side in [-1,1]:
    tube("Windscreen frame",(side*.49,-.58,.87),(side*.49,-.44,1.49),.018,steel)
tube("Top bow",(-.49,-.44,1.49),(.49,-.44,1.49),.018,steel)
wheel_center = Vector((.21,.11,.93))
wheel_tilt = Quaternion((1,0,0),1.16)
wheel_normal = wheel_tilt @ Vector((0,0,1))
column_mount = wheel_center + wheel_normal*.145
box("Helm column console mount", (column_mount.x,column_mount.y,.946),
    (.095,.101,.078),rubber,.019)
tube("Helm steering column",wheel_center,column_mount,.033,rubber)
bpy.ops.mesh.primitive_torus_add(location=wheel_center,major_radius=.145,
                                minor_radius=.018,rotation=(1.16,0,0))
wheel = bpy.context.object
wheel.name = "Helm wheel"
wheel.parent = root
wheel.data.materials.append(rubber)
for face in wheel.data.polygons:
    face.use_smooth = True

spokes = []
for angle in (30,150,270):
    direction = wheel_tilt @ Vector((math.cos(math.radians(angle)),
                                    math.sin(math.radians(angle)),0))
    spoke = box("Helm brushed spoke", wheel_center + direction*.089,
                (.038,.016,.119),steel,.007)
    spoke.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
    spokes.append(spoke)
hub = tube("Helm rotating hub",wheel_center + wheel_normal*.024,
           wheel_center - wheel_normal*.019,.049,rubber)
button = tube("Helm center cap",wheel_center - wheel_normal*.017,
              wheel_center - wheel_normal*.025,.033,steel)

# Keep the entire rotating assembly in the mesh shared with the patrol boat.
bpy.ops.object.select_all(action="DESELECT")
for part in (wheel,hub,button,*spokes):
    part.select_set(True)
bpy.context.view_layer.objects.active = wheel
bpy.ops.object.join()
while wheel.data.uv_layers:
    wheel.data.uv_layers.remove(wheel.data.uv_layers[0])
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")
piping = material("Ivory marine vinyl piping",(.84,.80,.62),.04,.56)
for y in [.61,1.68]:
    box("Bench cushion",(0,y,.54),(1.4,.49,.15),seat,.07)
    seam = []
    for corner, (side_x, side_y) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
        for segment in range(9):
            angle = (corner + segment / 8) * math.pi / 2
            seam.append((side_x*.632+.069*math.cos(angle),
                         y+side_y*.177+.069*math.sin(angle),.543))
    pipe("Contrast cushion welt",seam+seam[:1],.008,piping,root)
    box("Backrest",(0,y+.23,.74),(1.42,.13,.43),white,.044)
    box("Padded backrest face",(0,y+.156,.741),(1.285,.065,.318),seat,.024)
    for x in (-.43,.43):
        box("Backrest upholstery seam",(x,y+.122,.741),(.003,.004,.246),piping,.001)
    box("Bench locker",(0,y,.34),(1.29,.40,.28),white)
for position in (Vector((-.81,1.92,.53)), Vector((.81,1.92,.53))):
    box("Cleat mounting plate", position + Vector((0,0,.010)), (.101,.174,.020), steel,.009)
    for foot in [-.042,.042]:
        box("Cleat foot", position + Vector((0,foot,.040)), (.036,.032,.054), steel,.012)
    for side in [-1,1]:
        tube("Cleat horn", position + Vector((0,0,.068)),
             position + Vector((0,side*.109,.083)), .017, steel)
        cylinder("Cleat fastener", position + Vector((0,side*.069,.023)),
                 .008,.006,rubber,False,12,root)
# Flush hinges on the gunwales accept a removable canopy frame.
for side in (-1,1):
    for y, z, x in ((.42,.573,.930),(1.38,.543,.886)):
        x *= side
        box("Canopy hinge deck gasket",(x,y,z+.004),(.082,.137,.012),rubber,.004)
        box("Canopy hinge deck plate",(x,y,z+.015),(.078,.132,.013),steel,.0045)
        for offset in (-.049,.049):
            cylinder("Canopy hinge countersunk screw",(x,y+offset,z+.023),
                     .007,.005,steel,False,12,root)
        for offset in (-.025,.025):
            box("Canopy hinge clevis ear",(x+offset,y,z+.040),(.017,.062,.047),steel,.007)
        cylinder("Removable canopy pin",(x,y,z+.047),.010,.084,steel,True,16,root)
        bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=6,
            major_radius=.017,minor_radius=.004,location=(x+side*.046,y,z+.047),
            rotation=(0,math.pi/2,0))
        pull_ring = bpy.context.object
        pull_ring.name = "Canopy pin pull ring"
        pull_ring.parent = root
        pull_ring.data.materials.append(steel)

# Tensioned fabric and three arched bows. The middle bow branches from the front legs.
with tempfile.TemporaryDirectory() as work:
    path = Path(work) / "canopy.glb"
    report = subprocess.check_output([
        "bob", "eval", "--full", "--scene", "--out", path,
        Path(__file__).with_name("motorboat_canopy.bob"),
    ], text=True)
    stats = json.loads(report)["parts"]["canvas"]
    assert stats["watertight"] and stats["components"] == 1 and stats["genus"] == 0
    bpy.ops.import_scene.gltf(filepath=str(path))
canvas = bpy.data.objects["canvas"]
canvas.name = "Three bow sunshade"
canvas.parent = root
canvas.data.materials.clear()
canvas.data.materials.append(material("Navy canopy fabric", (.018,.070,.145), 0, .86))
bpy.ops.object.select_all(action="DESELECT")
canvas.select_set(True)
bpy.context.view_layer.objects.active = canvas
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=.000001)
bpy.ops.uv.smart_project(island_margin=.006)
bpy.ops.object.mode_set(mode="OBJECT")

frame = []
for y, height in [(-.35,2.07),(.52,2.12),(1.39,2.07)]:
    sections = []
    for i in range(-5,6):
        x = i * .176
        z = height - .09*(x/.928)**2 - .030
        sections.append([(x, y+.014*math.cos(t), z+.014*math.sin(t))
                         for t in (math.tau*j/10 for j in range(10))])
    frame.append(profile_loft("Shade rib", sections, steel, root, unwrap=True))
    for side in (-1,1):
        top = Vector((side*.88,y,z))
        front = Vector((side*.930,.42,.620))
        if y < 0:
            base = front
        elif y > 1:
            base = Vector((side*.886,1.38,.590))
        else:
            base = front.lerp(Vector((side*.88,-.35,1.959)),.42)
        frame.append(tube("Shade support", base, top, .014, steel))

# Bake bevels before joining the static fittings. Keep the small screw distance cutoff.
frame.extend(obj for obj in root.children if obj.name.startswith((
    "Canopy hinge deck plate", "Canopy hinge clevis ear", "Canopy pin pull ring", "Removable canopy pin")))
bpy.ops.object.select_all(action="DESELECT")
for obj in frame:
    obj.select_set(True)
bpy.context.view_layer.objects.active = frame[0]
bpy.ops.object.convert(target="MESH")
bpy.ops.object.join()
bpy.context.object.name = "Sunshade frame and hinges"

pivot = bpy.data.objects.new("Outboard swivel", None)
bpy.context.collection.objects.link(pivot)
pivot.parent = root
pivot.location = (0,2.13,.30)
mount_finish = material("Outboard cast graphite", (.055,.064,.069), .32,.45)
box("Transom mounting plate",(0,2.082,.49),(.34,.095,.28),mount_finish,.026)
for side in [-1,1]:
    box("Outboard mounting bracket",(side*.132,2.174,.435),(.078,.225,.14),mount_finish,.025)
parts = []
with tempfile.TemporaryDirectory() as work:
    path = Path(work) / "cowling.glb"
    report = subprocess.check_output([
        "bob", "eval", "--full", "--scene", "--out", path,
        Path(__file__).with_name("motorboat_cowling.bob"),
    ], text=True)
    stats = json.loads(report)["parts"]
    bpy.ops.import_scene.gltf(filepath=str(path))

for key, name, finish, count in (
    ("cover", "Outboard cowling", white, 1),
    ("seal", "Cowling seal", rubber, 1),
    ("intake", "Cowling rear air intake", mount_finish, 1),
    ("latch", "Cowling release latch", rubber, 1),
    ("fins", "Outboard intake louvres", steel, 3),
    ("flash", "Cowling side flash", bootstripe, 2),
    ("pinstripe", "Cowling accent", steel, 2),
    ("leg", "Gearcase", white, 1),
    ("plate", "Anti-ventilation plate", white, 1),
    ("bullet", "Propeller shaft housing", white, 1),
    ("skeg", "Outboard skeg", white, 1),
):
    info = stats[key]
    assert info["watertight"] and info["volume"] > 0, name
    assert info["components"] == count and info["genus"] == 0, name
    obj = bpy.data.objects[key]
    obj.name = name
    obj.data.materials.clear()
    obj.data.materials.append(finish)
    parts.append(obj)
# Weld triangle seams from Bob before generating the game UVs.
bpy.ops.object.select_all(action="DESELECT")
for obj in parts:
    obj.select_set(True)
bpy.context.view_layer.objects.active = parts[0]
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=.000001)
bpy.ops.uv.smart_project(island_margin=.006)
bpy.ops.object.mode_set(mode="OBJECT")

# The cover is a continuous loft. Share normals across the welded stations.
cover = parts[0]
if cover.data.has_custom_normals:
    bpy.context.view_layer.objects.active = cover
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
for face in cover.data.polygons:
    face.use_smooth = True

for part in parts:
    part.parent = pivot
    part.location -= pivot.location
propeller = bpy.data.objects.new("Outboard propeller", None)
bpy.context.collection.objects.link(propeller)
propeller.parent = pivot
propeller_center = Vector((0,2.445,-.24))
propeller.location = propeller_center - pivot.location
hub = tube("Propeller hub",(0,2.31,-.24),(0,2.52,-.24),.068,rubber)
hub.parent = propeller
hub.location -= propeller_center
# Radial stations give the blades a swept outline and a thinner tip.
blade_stations = [
    (.043, -.009, .026, .011, .48),
    (.073, -.006, .044, .010, .43),
    (.115, .004, .052, .008, .36),
    (.147, .017, .048, .006, .29),
    (.170, .031, .032, .004, .24),
    (.181, .041, .012, .002, .20),
]
vertices = []
sides = 12
for radius, sweep, half_chord, half_thickness, pitch in blade_stations:
    twist = Quaternion(Vector((0,0,1)), pitch)
    for index in range(sides):
        azimuth = math.tau * index / sides
        section = Vector((half_chord * math.cos(azimuth), half_thickness * math.sin(azimuth), 0))
        vertices.append(Vector((sweep,0,radius)) + twist @ section)
faces = [tuple(reversed(range(sides)))]
for station in range(len(blade_stations) - 1):
    first = station * sides
    for index in range(sides):
        following = (index + 1) % sides
        faces.append((first + index, first + following, first + following + sides, first + index + sides))
faces.append(tuple(range(len(vertices) - sides, len(vertices))))
blade_mesh = bpy.data.meshes.new("Swept propeller blade")
blade_mesh.from_pydata(vertices, [], faces)
blade_mesh.update()
blade_mesh.materials.append(steel)
for polygon in blade_mesh.polygons:
    polygon.use_smooth = polygon.loop_total == 4
for index in range(3):
    blade = bpy.data.objects.new("Pitched propeller blade", blade_mesh)
    bpy.context.collection.objects.link(blade)
    blade.parent = propeller
    blade.rotation_euler.y = index * math.tau / 3
# Unwrap evaluated hull edges, welt caps and the shared propeller blade.
bpy.ops.object.select_all(action="DESELECT")
welts = [part for part in root.children if part.name.startswith("Contrast cushion welt")]
for welt in welts:
    welt.select_set(True)
bpy.context.view_layer.objects.active = welts[0]
bpy.ops.object.convert(target="MESH")
hull.select_set(True)
bpy.context.view_layer.objects.active = hull
for modifier in list(hull.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
blade.select_set(True)
for part in [hull, blade, *welts]:
    while part.data.uv_layers:
        part.data.uv_layers.remove(part.data.uv_layers[0])
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")

# Blender bevel interpolation can differ by a few UV ulps between runs.
for mesh in bpy.data.meshes:
    for layer in mesh.uv_layers:
        for loop in layer.uv:
            loop.vector = tuple(round(v, 5) for v in loop.vector)

export_vehicle(root,"motorboat.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Motorboat.blend"))
