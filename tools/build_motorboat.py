"""Create the open centre-console launch and its editable Blender source."""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Quaternion, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene, cube, cylinder, material, mesh_from_rings, export_vehicle, SOURCE_DIR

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
def section(y,w,b,s,h):
    return [(0,y,b),(-w*.83,y,b+.24),(-w,y,h),(-w*.89,y,h),
            (-w*.73,y,.14),(w*.73,y,.14),(w*.89,y,h),(w,y,h),(w*.83,y,b+.24)]
mesh_from_rings("Open V hull",[(y,w,-.32+.17*max(0,-y-1),0,h) for y,w,h in stations],white,root,.024,section)
for side in [-1,1]:
    for i in range(1,len(stations)):
        y,w,h=stations[i]
        py,pw,ph=stations[i-1]
        tube("Gunwale fender",(side*pw,py,ph-.046),(side*w,y,h-.046),.031,rubber)
        if i<=3:
            tube("Bow pulpit",(side*pw,py,ph+.36),(side*w,y,h+.36),.019,steel)
            tube("Pulpit leg",(side*w,y,h),(side*w,y,h+.36),.016,steel)
box("Forward casting deck",(0,-1.57,.42),(1.19,.79,.17),deck,.12)
box("Centre console",(0,-.26,.57),(.91,.61,.74),white,.11)
screen=box("Spray screen",(0,-.51,1.18),(.99,.047,.65),glass,.055)
screen.rotation_euler.x=-.22
for side in [-1,1]:
    tube("Windscreen frame",(side*.49,-.58,.87),(side*.49,-.44,1.49),.018,steel)
tube("Top bow",(-.49,-.44,1.49),(.49,-.44,1.49),.018,steel)
box("Helm wheel hub",(.21,.077,.89),(.13,.12,.13),rubber)
bpy.ops.mesh.primitive_torus_add(location=(.21,.11,.93),major_radius=.145,minor_radius=.018,rotation=(1.16,0,0))
wheel=bpy.context.object
wheel.name="Helm wheel"
wheel.parent=root
wheel.data.materials.append(rubber)
for y in [.61,1.68]:
    box("Bench cushion",(0,y,.54),(1.4,.49,.15),seat,.07)
    box("Backrest",(0,y+.23,.74),(1.42,.13,.43),white,.07)
    box("Bench locker",(0,y,.34),(1.29,.40,.28),white)
for position in [Vector((0,-1.78,.505)), Vector((-.81,1.92,.53)), Vector((.81,1.92,.53))]:
    box("Cleat mounting plate", position + Vector((0,0,.010)), (.101,.174,.020), steel,.009)
    for foot in [-.042,.042]:
        box("Cleat foot", position + Vector((0,foot,.040)), (.036,.032,.054), steel,.012)
    for side in [-1,1]:
        tube("Cleat horn", position + Vector((0,0,.068)),
             position + Vector((0,side*.109,.083)), .017, steel)
        cylinder("Cleat fastener", position + Vector((0,side*.069,.023)),
                 .008,.006,rubber,False,12,root)
pivot = bpy.data.objects.new("Outboard swivel", None)
bpy.context.collection.objects.link(pivot)
pivot.parent = root
pivot.location = (0,2.13,.30)
mount_finish = material("Outboard cast graphite", (.055,.064,.069), .32,.45)
box("Transom mounting plate",(0,2.082,.49),(.34,.095,.28),mount_finish,.026)
for side in [-1,1]:
    box("Outboard mounting bracket",(side*.132,2.174,.435),(.078,.225,.14),mount_finish,.025)
parts = []
parts.append(box("Outboard cowling",(0,2.28,.59),(.49,.58,.61),white,.14))
parts.append(box("Cowling release latch", (0,2.578,.485),(.092,.028,.055),rubber,.013))
parts.append(box("Cowling rear air intake",(0,2.569,.656),(.245,.022,.123),mount_finish,.010))
for row in range(3):
    parts.append(box("Outboard intake louvre",(0,2.582,.622+row*.033),(.204,.014,.009),steel,.004))
parts.append(box("Gearcase",(0,2.31,.02),(.14,.23,.68),steel))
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
export_vehicle(root,"motorboat.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Motorboat.blend"))
