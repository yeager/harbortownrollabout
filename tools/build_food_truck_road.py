"""Export the travelling version of the food truck from its Blender source."""
import math
from pathlib import Path
import sys
import bpy
from mathutils import Matrix, Vector
project = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(project / "source_blender/FoodTruck.blend"))
sys.path.insert(0,str(project / "tools"))
import build_vehicles as v

def box(name,pos,dims,mat,bevel):
    return v.cube(name,pos,dims,mat,bevel,root)

root = bpy.data.objects["Kajens burgare"]
shutter_finish = bpy.data.materials["Charcoal enamel"]
for part in list(root.children):
    if part.name.startswith(("Raised red hatch","Hatch exterior skin","Hatch end trim","Hatch drip edge","Gas spring",
                             "Chrome piston","Upper strut mounting plate","Lower strut mounting plate","Strut ",
                             "Hatch hinge","Fixed hatch hinge","Raised hatch hinge","Service sill",
                             "Drink can","Rolled can lid","Can pull tab","Can label stripe",
                             "Counter award","Hatch spotlight","Takeaway carton","Squeeze bottle","Tapered sauce spout")):
        bpy.data.objects.remove(part,do_unlink=True)
box("Latched service shutter",(1.20,1.19,2.02),(.055,3.94,1.59),shutter_finish,.025)
box("Shutter upper edge rail",(1.229,1.19,2.80),(.019,3.94,.035),v.METAL,.006)
# Roll the exposed lower edge out and down to shed water away from the seam.
sill_profile = (
    (1.203,1.246),(1.226,1.250),(1.258,1.244),(1.271,1.234),
    (1.271,1.215),(1.265,1.209),(1.252,1.209),(1.252,1.216),
    (1.261,1.216),(1.262,1.229),(1.253,1.235),(1.203,1.233),
)
v.profile_loft("Folded service shutter sill",
               [[(x,y,z) for x,z in sill_profile] for y in (-.78,3.16)],
               v.METAL,root,unwrap=True)
box("Shutter lower compression seal",(1.231,1.19,1.250),
    (.017,3.86,.014),v.RUBBER,.004)
# Form a return on each vertical jamb and trap the seal on its inner edge.
for y, inward in ((-.76,1),(3.14,-1)):
    jamb_profile = ((1.218,-.016),(1.233,-.016),(1.241,-.011),
                    (1.241,.013),(1.235,.018),(1.225,.018),(1.218,.012))
    v.profile_loft("Shutter end rail",
        [[(x,y+inward*u,z) for x,u in jamb_profile] for z in (1.255,2.785)],
        v.METAL,root,unwrap=True)
    box("Shutter jamb compression seal",(1.229,y+inward*.024,2.02),
        (.013,.018,1.52),v.RUBBER,.004)
    for z in (1.36,1.81,2.24,2.69):
        v.cylinder("Shutter jamb rivet",(1.242,y,z),.0045,.004,
                   v.METAL,True,12,root)
def map_shutter_print(obj):
    uv = obj.data.uv_layers.active or obj.data.uv_layers.new(name="Shutter print")
    bpy.context.view_layer.update()
    for loop in obj.data.loops:
        point = obj.matrix_world @ obj.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = ((point.y + .78) / 3.94, (point.z - 1.225) / 1.59)

# Three flat silhouettes form the burger printed on the closed hatch.
bun = [(0,-.02),(.03,.10),(.10,.21),(.23,.29),(.40,.32),
       (.57,.29),(.70,.21),(.77,.10),(.80,-.02)]
filling = [(0,-.12),(.11,-.08),(.21,-.13),(.34,-.08),(.50,-.14),
           (.63,-.09),(.80,-.12),(.78,-.19),(.02,-.19)]
base = [(.02,-.23),(.78,-.23),(.73,-.31),(.64,-.34),(.16,-.34),(.07,-.31)]
for name, outline in [("Crown",bun),("Filling",filling),("Heel",base)]:
    mesh = bpy.data.meshes.new("Burger print " + name)
    mesh.from_pydata([(1.229,.79+y,2.11+z) for y,z in outline], [],
                     [list(reversed(range(len(outline))))])
    decal = bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(decal)
    decal.parent = root
    mesh.materials.append(v.PAINT_WHITE)
    map_shutter_print(decal)
# A single warm-white print spans the hatch, with the burger as its centrepiece.
for word, start_y in [("KAJENS", -.59), ("BURGARE", 1.72)]:
    bpy.ops.object.select_all(action="DESELECT")
    lettering = v.text_obj("Shutter lettering " + word, word, (1.229,start_y,1.96),
                           .29,v.PAINT_WHITE,side=-1,root=root,flat=True)
    map_shutter_print(lettering)
for z in (1.69,2.37):
    for y in (.00,2.38):
        box("Printed pinstripe",(1.231,y,z),(.002,1.04,.012),v.PAINT_WHITE,0)
for y in [-.64,3.02]:
    box("Shutter latch backing plate",(1.233,y,1.30),(.016,.172,.086),v.METAL,.006)
    box("Recessed shutter catch",(1.242,y-.015,1.30),(.010,.093,.048),v.DARK,.008)
    box("Catch lever",(1.252,y-.015,1.30),(.015,.066,.017),v.METAL,.004)
    lock = v.cylinder("Shutter lock cylinder",(1.25,y+.053,1.30),.016,.014,
                      v.METAL,False,16,root)
    lock.rotation_euler.y = 1.5707963
    box("Shutter lock keyway",(1.258,y+.053,1.30),(.002,.005,.016),v.DARK,.0006)
for y in (-.43,.38,1.19,2.0,2.81):
    box("Shutter hinge lower leaf",(1.234,y,2.776),(.014,.151,.046),v.METAL,.004)
    box("Shutter hinge upper leaf",(1.220,y,2.827),(.056,.151,.025),v.METAL,.004)
    for offset in (-.049,.049):
        v.cylinder("Shutter hinge mounting rivet",(1.242,y+offset,2.77),.008,.005,
                   v.METAL,True,16,root)
    for name, offset, length, radius in (
        ("Hinge pin", 0,.169,.009),
        ("Barrel end",-.057,.046,.018),
        ("Barrel centre",0,.057,.018),
        ("Barrel end",.057,.046,.018),
    ):
        pin = v.cylinder("Shutter " + name,(1.250,y+offset,2.803),radius,length,
                         v.METAL,False,16,root)
        pin.rotation_euler.x = 1.5707963
# The folded rain cap mounts beneath the roof edging and carries runoff
# clear of the hinge barrels on the closed service hatch.
drip_profile = (
    (1.116,2.877), (1.129,2.877), (1.129,2.857), (1.278,2.846),
    (1.290,2.837), (1.290,2.819), (1.278,2.820), (1.278,2.834),
    (1.271,2.837), (1.116,2.846),
)
v.profile_loft("Folded service hatch rain cap",
               [[(x,y,z) for x,z in drip_profile] for y in (-.77,3.15)],
               v.METAL,root,unwrap=True)

# Driver-facing fittings sit below the existing pair of air vents.
def cab_box(name, pos, dims, mat, bevel):
    return v.cube(name,pos,dims,mat,min(bevel,min(dims)*.30),root,bevel_segments=2)

console_trim = v.material("Food cab console charcoal plastic", (.058,.062,.060), 0,.52)
display_glass = v.material("Food cab radio display glass", (.034,.088,.111), .14,.28)
cab_box("Food cab centre console housing",(.012,-1.856,1.496),
    (.326,.113,.171),console_trim,.021)
cab_box("Food cab centre console recessed face",(.012,-1.799,1.502),
    (.284,.017,.129),v.BLACK,.012)
cab_box("Food cab radio display",(.012,-1.789,1.538),
    (.173,.010,.030),display_glass,.006)
for x in (-.091,.012,.115):
    knob = v.cylinder("Food cab climate dial",(x,-1.785,1.474),
                      .025,.019,console_trim,False,16,root)
    knob.rotation_euler.x = math.pi/2
    cab_box("Food cab climate dial index",(x,-1.774,1.486),
        (.004,.004,.012),v.PAINT_WHITE,.001)
for x in (-.103,.127):
    cab_box("Food cab radio button",(x,-1.785,1.538),
        (.025,.014,.018),console_trim,.004)
cab_box("Food cab glovebox gasket",(-.511,-1.849,1.571),
    (.520,.024,.105),v.BLACK,.013)
cab_box("Food cab glovebox lid",(-.511,-1.836,1.572),
    (.489,.020,.082),console_trim,.013)
cab_box("Food cab glovebox latch recess",(-.511,-1.824,1.578),
    (.103,.012,.035),v.BLACK,.008)
cab_box("Food cab glovebox latch",(-.511,-1.816,1.579),
    (.081,.013,.018),v.METAL,.004)

wheel_parts = [part for part in root.children if part.name.startswith(
    ("Tyre","Pressed steel rim","Hub cap","Rim vent","Hex wheel bolt"))]
bpy.context.view_layer.update()
for tyre in [part for part in wheel_parts if part.name.startswith("Tyre")]:
    bpy.ops.object.select_all(action="DESELECT")
    for part in wheel_parts:
        centre = part.matrix_world @ (sum((Vector(p) for p in part.bound_box),Vector())/8)
        if (centre-tyre.location).length < .46:
            part.select_set(True)
    wheel_parts = [part for part in wheel_parts if not part.select_get()]
    bpy.context.view_layer.objects.active = tyre
    bpy.ops.object.join()
    tyre.name = "All terrain tire"
# Keep the rotating wheel assembly separate from the fixed steering column.
pivot = bpy.data.objects.new("SteeringPivot", None)
bpy.context.collection.objects.link(pivot)
pivot.parent = root
pivot.location = bpy.data.objects["Steering rim"].location
bpy.context.view_layer.update()
for part in list(root.children):
    if part.name.startswith(("Steering rim", "Steering spoke", "Horn pad")):
        world = part.matrix_world.copy()
        part.parent = pivot
        part.matrix_world = world
# A replaceable tread plate sits on the existing rear access step.
tread_finish = v.material("Brushed tread aluminum", (.49, .51, .52), .43, .62)
box("Rear step tread plate", (0, 3.22, .758), (1.45, .304, .014), tread_finish, .005)
for side in (-1, 1):
    for y in (3.104, 3.336):
        v.cylinder("Rear tread plate fastener", (side * .678, y, .766),
                   .012, .006, v.METAL, False, 12, root)
# Use local array pitches for a staggered pattern of alternating stamped lozenges.
for row in range(3):
    for direction in (-1, 1):
        inset = .065 if direction > 0 else 0
        lug = v.cube("Rear step raised tread", (-.58 + inset, 3.12 + row * .084, .768),
                     (.060, .023, .009), tread_finish, .004, root, bevel_segments=1)
        pattern = lug.modifiers.new("Tread pitch", "ARRAY")
        pattern.count = 10
        pattern.use_relative_offset = False
        pattern.use_constant_offset = True
        pattern.constant_offset_displace = (.124, 0, 0)
        # Rotate the source mesh so the array still follows the width of the step.
        lug.data.transform(Matrix.Rotation(direction * .66, 4, "Z"))

# Rear handholds attach to the fixed jambs beside the hinged access doors.
for side in (-1, 1):
    x = side * 1.008
    for z in (1.43, 1.93):
        box("Rear handhold mounting gasket", (x, 3.163, z),
            (.068,.012,.054), v.RUBBER,.004)
        box("Rear handhold mounting flange", (x, 3.171, z),
            (.061,.013,.047), tread_finish,.005)
        for offset in (-.021,.021):
            screw = v.cylinder("Rear handhold flange screw", (x+offset,3.179,z),
                               .005,.005,v.METAL,False,12,root)
            screw.rotation_euler.x = math.pi / 2
    rings = []
    bend_radius = .039
    for end, height in ((-1,1.43),(1,1.93)):
        angles = range(5) if end < 0 else reversed(range(5))
        for step in angles:
            bend = step * math.pi / 8
            y = 3.173 + bend_radius * math.sin(bend)
            z = height - end * bend_radius * (1-math.cos(bend))
            ring = []
            for section in range(16):
                angle = section * math.tau / 16
                radial = .012 * math.sin(angle)
                ring.append((x + .012 * math.cos(angle),
                             y + radial * math.sin(bend),
                             z + end * radial * math.cos(bend)))
            rings.append(ring)
    v.profile_loft("Rear tubular handhold", rings, tread_finish, root, unwrap=True)

# Form the locking paddle cup from one continuous shell.
for name in ("Door latch plate", "Door latch handle"):
    bpy.data.objects.remove(bpy.data.objects[name], do_unlink=True)
latch_center = .14
latch_height = 1.72
cup_rings = []
for y, width, height, corner in (
    (3.200,.230,.135,.015), (3.225,.230,.135,.015),
    (3.234,.215,.121,.014), (3.232,.177,.088,.012),
    (3.207,.163,.077,.010),
):
    x, z = width / 2, height / 2
    outline = ((-x+corner,-z),(x-corner,-z),(x,-z+corner),(x,z-corner),
               (x-corner,z),(-x+corner,z),(-x,z-corner),(-x,-z+corner))
    cup_rings.append([(latch_center+dx,y,latch_height+dz) for dx,dz in outline])
cup = v.profile_loft("Rear door recessed paddle cup",cup_rings,tread_finish,root,unwrap=True)
cup.data.materials.append(v.DARK)
for face in cup.data.polygons:
    if face.center.y < 3.220 and face.normal.y > .80:
        face.material_index = 1
box("Rear paddle hinge seat", (.070,3.211,1.724), (.023,.018,.036),v.DARK,.004)
box("Rear latch paddle", (.109,3.223,1.724), (.097,.018,.052), v.METAL,.007)
for x in (.041,.239):
    pin = v.cylinder("Rear latch flange rivet", (x,3.231,1.72),
                     .007,.007,v.METAL,False,12,root)
    pin.rotation_euler.x = math.pi / 2
lock = v.cylinder("Rear door lock cylinder", (.202,3.218,1.723),
                  .019,.030,v.METAL,False,20,root)
lock.rotation_euler.x = math.pi / 2
box("Rear lock keyway", (.202,3.232,1.723), (.004,.004,.018),v.DARK,.001)
reverse_glass = v.material("Reverse lamp clear lens",(.80,.86,.89),.12,.2)
for side in (-1,1):
    lamp_x = side*.74
    box("Backlight bezel",(lamp_x,3.185,.94),(.12,.068,.12),v.DARK,.014)
    box("Backlight chrome surround",(lamp_x,3.218,.94),(.106,.016,.104),v.METAL,.008)
    box("Reversing lens",(lamp_x,3.227,.94),(.092,.018,.09),reverse_glass,.009)
    for offset in (-.030,-.015,0,.015,.030):
        box("Backlight lens prism",(lamp_x+offset,3.237,.94),(.009,.006,.068),
            reverse_glass,.002)
# The duct meets the roof flashing without sharing the roof edge's top plane.
duct = bpy.data.objects["Extractor duct"]
duct_top = max(vertex.co.z for vertex in duct.data.vertices)
for vertex in duct.data.vertices:
    if vertex.co.z >= duct_top - .001:
        vertex.co.z -= .006
for y in (.830,1.670):
    box("Vent cap transverse drip edge",(-.62,y,3.126),(.658,.019,.040),v.METAL,.006)

# Stagger the assembly ends so the seal, reflector and cover have distinct rims.
lamp_parts = []
for name, span in (("Headlamp perimeter seal",1.0),
                   ("Swept headlamp reflector",.975), ("Projector lens cover",.95)):
    for part in root.children:
        if part.name == name or part.name.startswith(name + "."):
            center = sum(vertex.co.x for vertex in part.data.vertices) / len(part.data.vertices)
            for vertex in part.data.vertices:
                vertex.co.x = center + (vertex.co.x - center) * span
            lamp_parts.append(part)

bpy.ops.object.select_all(action="DESELECT")
faucet = bpy.data.objects["Gooseneck faucet"]
bpy.context.view_layer.objects.active = faucet
faucet.select_set(True)
bpy.ops.object.convert(target="MESH")
bowl = bpy.data.objects["Recessed wash bowl"]
for part in [faucet, bowl, *lamp_parts]:
    part.select_set(True)
    while part.data.uv_layers:
        part.data.uv_layers.remove(part.data.uv_layers[0])
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")

v.export_vehicle(root,"food_truck_road.glb")

