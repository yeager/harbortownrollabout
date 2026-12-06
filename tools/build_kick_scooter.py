"""Compact city kick scooter. Blender +Y is the direction of travel."""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import attach, clear_scene, cube, cylinder, material, export_vehicle, profile_loft, SOURCE_DIR

clear_scene()
root = bpy.data.objects.new("ElectricKickScooter", None)
bpy.context.collection.objects.link(root)
charcoal = material("Graphite frame", (.065,.075,.085), .55,.30)
rubber = material("Rubber", (.018,.021,.025), .04,.75)
steel = material("Brushed axle", (.38,.42,.44), .82,.30)
orange = material("Amber reflector", (.95,.25,.018), .16,.22,.18)
red = material("Brake cable", (.62,.024,.022), .12,.43)
tail = material("Tail marker", (.82,.035,.025), .20,.18,.35)
white = material("Headlamp lens", (.85,.90,.92), .15,.15,.90)

def tube(name, start, end, radius, mat):
    a, b = Vector(start), Vector(end)
    part = cylinder(name,(a+b)*.5,radius,(b-a).length,mat,False,16,root)
    part.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()

def curved(name, points, radius, mat):
    shape = bpy.data.curves.new(name, "CURVE")
    shape.dimensions = "3D"
    shape.bevel_depth = radius
    shape.bevel_resolution = 2
    shape.resolution_u = 10
    spline = shape.splines.new("BEZIER")
    spline.bezier_points.add(len(points)-1)
    for knot, point in zip(spline.bezier_points,points):
        knot.co = point
        knot.handle_left_type = "AUTO"
        knot.handle_right_type = "AUTO"
    obj = bpy.data.objects.new(name,shape)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    shape.materials.append(mat)

# Origin at ground level; the rider stands on the top surface at 0.17 m.
cube("Die cast battery deck",(0,-.04,.137),(.31,.82,.055),charcoal,.024,root)
cube("Battery tray gasket",(0,-.04,.109),(.298,.801,.008),rubber,.003,root)
cube("Battery tray cover",(0,-.04,.094),(.304,.809,.032),charcoal,.014,root)
# Stamped underside ribs protect the service cover, with the screw heads inside the rim.
for x in (-.078,.078):
    cube("Battery lid pressed rib",(x,-.042,.077),(.025,.66,.010),
         charcoal,.004,root)
for side in (-1,1):
    for y in (-.394,-.224,-.048,.128,.302):
        x = side*.127
        cylinder("Battery cover screw seat",(x,y,.0785),.008,.0055,
                 rubber,False,16,root)
        head = cylinder("Battery cover hex head",(x,y,.0755),.0058,.003,
                        steel,False,6,root)
        head.rotation_euler.z = side*.36 + y
cube("Textured standing pad",(0,-.052,.166),(.282,.744,.016),rubber,.005,root)
for side in (-1,1):
    for row in range(12):
        rib = cube("Chevron grip rib",(side*.064,-.342+row*.052,.175),
                   (.109,.010,.005),charcoal,.002,root,bevel_segments=1)
        rib.rotation_euler.z = side*.26
    cube("Deck side reflector",(side*.157,-.30,.126),(.006,.069,.025),orange,.002,root)
# The stand sits against the tray while riding.
cube("Side stand bracket",(.146,-.067,.089),(.032,.078,.042),
     charcoal,.009,root)
cylinder("Side stand pivot",(.165,-.073,.092),.013,.009,steel,True,16,root)
tube("Folded side stand",(.169,-.079,.087),(.166,-.229,.070),.007,steel)
cube("Side stand foot",(.168,-.235,.069),(.021,.032,.014),rubber,.004,root)
cube("Charging socket surround",(.153,.152,.132),(.012,.059,.036),
     charcoal,.004,root)
cube("Charging port dust cap",(.160,.152,.132),(.009,.043,.026),
     rubber,.004,root)
cube("Charging cap pull tab",(.163,.177,.131),(.009,.016,.013),
     rubber,.003,root)
tyre_section = [
    (-.031, .066), (-.032, .087), (-.031, .103), (-.028, .111),
    (-.023, .116), (-.017, .118), (-.013, .118), (-.011, .115),
    (-.008, .115), (-.006, .118), (.006, .118), (.008, .115),
    (.011, .115), (.013, .118), (.017, .118), (.023, .116),
    (.028, .111), (.031, .103), (.032, .087), (.031, .066),
]
for i, y in enumerate((.48,-.48)):
    axle = bpy.data.objects.new(("FrontWheel","RearWheel")[i],None)
    bpy.context.collection.objects.link(axle)
    axle.parent = root
    axle.location = (0,y,.118)
    bpy.context.view_layer.update()
    tyre_sections = []
    for index in range(65):
        angle = index*math.tau/64
        tyre_sections.append([
            (x, y+radius*math.cos(angle), .118+radius*math.sin(angle))
            for x, radius in tyre_section
        ])
    tyre = profile_loft("Road tyre", tyre_sections, rubber, None, close_ends=False, unwrap=True)
    attach(tyre, axle)
    cylinder("Hub motor case",(0,y,.118),.079,.073,charcoal,True,36,axle)
    cylinder("Axle cover",(0,y,.118),.027,.087,steel,True,24,axle)
    for side in (-1,1):
        for slot in range(6):
            angle = slot*math.tau/6
            cube("Hub spoke",(side*.038,y+.049*math.sin(angle),.118+.049*math.cos(angle)),
                 (.007,.012,.028),steel,.003,axle).rotation_euler.x = -angle
        tube("Fork blade",(side*.049,y,.123),(side*.049,y-.032 if i==0 else -.33,.26 if i==0 else .132),.018,charcoal)
        cube("Axle reflector",(side*.062,y,.145),(.015,.071,.034),orange,.007,root)
# The rear rotor spins with the hub and the caliper sits on the trailing arm.
rotor_sections = []
for index in range(73):
    angle = index*math.tau/72
    outside = .092 + .003*math.cos(6*angle)
    rotor_sections.append([
        (x, -.48 + radius*math.cos(angle), .118 + radius*math.sin(angle))
        for x, radius in [(.044, .070), (.044, outside), (.049, outside), (.049, .070)]
    ])
rotor = profile_loft("Rear brake rotor", rotor_sections, steel, None, close_ends=False, unwrap=True)
attach(rotor, axle)
caliper = cube("Rear brake caliper", (.056,-.425,.189), (.032,.045,.035),
               charcoal,.008,root)
caliper.rotation_euler.x = -.62
tube("Rear caliper stay",(.055,-.404,.181),(.049,-.365,.135),.009,charcoal)
cylinder("Rear caliper mounting bolt",(.074,-.425,.191),
         .006,.005,steel,True,6,root)
curved("Rear brake cable tail", [(.070,-.425,.199),(.070,-.399,.197),
        (.070,-.371,.188),(.070,-.345,.158)],.004,red)
tube("Caliper cable ferrule",(.070,-.420,.199),(.070,-.409,.198),.006,steel)
cube("Deck brake cable exit seal",(.070,-.350,.170),(.018,.021,.011),
     rubber,.003,root)

# Form one curved guard over each wheel from a strip of quads.
for y, first, last in ((-.48,-1.22,1.29),(.48,-.91,.86)):
    verts, faces = [], []
    for step in range(17):
        angle = first+(last-first)*step/16
        for width,height in ((-.05,0),(-.038,.008),(.038,.008),(.05,0)):
            verts.append((width,y+.14*math.sin(angle),.118+(.14+height)*math.cos(angle)))
        if step:
            for edge in range(3):
                a = 4*(step-1)+edge
                faces.append((a,a+1,a+5,a+4))
    mesh = bpy.data.meshes.new("Pressed mudguard")
    mesh.from_pydata(verts,[],faces)
    mesh.materials.append(charcoal)
    obj = bpy.data.objects.new("Wheel guard",mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    for poly in mesh.polygons:
        poly.use_smooth = True
    shell = obj.modifiers.new("Moulded guard thickness", "SOLIDIFY")
    shell.thickness = .004
    shell.offset = 0
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=shell.name)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    angle = .60 if y > 0 else -.79
    attachment_y = y + .14*math.sin(angle)
    attachment_z = .118 + .141*math.cos(angle)
    for side in (-1, 1):
        support_x = side*.046
        tube("Mudguard support stay", (side*.053, y, .149),
             (support_x, attachment_y, attachment_z), .006, charcoal)
        fastener = cylinder("Mudguard stay fastener",
                            (support_x, attachment_y, attachment_z+.004),
                            .006, .005, steel, False, 12, root)
        fastener.rotation_euler.x = -angle
# The optic sits in a rubber seat against the curved rear guard.
cube("Rear light housing",(0,-.602,.181),(.081,.033,.036),charcoal,.008,root)
cube("Rear light lens gasket",(0,-.619,.187),(.070,.010,.020),rubber,.004,root)
optic_sections = []
for index in range(13):
    x = (index-6)*.005
    edge = abs(x)/.030
    relief = .0016*(1-edge**4) + (.001 if index % 2 else 0)
    height = .0078-.0026*edge**6
    optic_sections.append([
        (x,-.620,.187-height), (x,-.625,.187-height),
        (x,-.629-relief,.187-height*.60), (x,-.629-relief,.187+height*.60),
        (x,-.625,.187+height), (x,-.620,.187+height),
    ])
profile_loft("Rear red marker", optic_sections, tail, root, unwrap=True)
reflector_red = material("Rear red reflector", (.41,.021,.018), .24,.37)
cube("Rear light lower reflector",(0,-.621,.173),(.059,.012,.007),
     reflector_red,.002,root)
for side in (-1, 1):
    screw = cylinder("Rear light housing screw", (side*.028,-.618,.165),
                     .0038,.004,steel, False,12,root)
    screw.rotation_euler.x = math.pi*.5
# Run the lamp feed along the underside of the guard, above the tire crown.
angles = (-1.10,-.82,-.51,-.20,.13,.43,.70,1.00)
loom = [(0,-.48+.134*math.sin(angle),.118+.137*math.cos(angle)) for angle in angles]
loom.extend([(0,-.351,.176),(0,-.350,.164)])
curved("Rear light guarded cable", loom, .0027,rubber)
cube("Rear light cable grommet",(0,-.350,.166),(.018,.014,.006),rubber,.0018,root)
for angle in (-.66, -.05, .60):
    clip = cube("Rear light cable clip",(0,-.48+.137*math.sin(angle),.118+.137*math.cos(angle)),
                (.020,.014,.008),charcoal,.002,root)
    clip.rotation_euler.x = -angle
for side in (-1, 1):
    cube("Rear indicator mount",(side*.054,-.606,.187),(.040,.031,.029),
         charcoal,.006,root)
    cube("Scooter rear indicator lens",(side*.059,-.624,.189),(.029,.010,.016),
         orange,.004,root)
hinge_coat = material("Folding joint powder-coated casting",(.047,.056,.064),.08,.67)
latch_metal = material("Folding latch satin aluminium",(.32,.36,.39),.72,.42)
latch_polymer = material("Folding latch red safety polymer",(.50,.022,.015),0,.58)
tube("Deck neck",(0,.28,.13),(0,.448,.34),.047,hinge_coat)
tube("Hinge through pin",(-.043,.446,.335),(.043,.446,.335),.013,steel)
for side in (-1,1):
    cheek = cube("Folding hinge cheek",(side*.030,.447,.331),
                 (.015,.079,.081),hinge_coat,.005,root)
    cheek.rotation_euler.x = -.12
    cylinder("Hinge pivot washer",(side*.039,.446,.335),
             .017,.005,steel,True,24,root)
    cylinder("Hinge pivot head",(side*.043,.446,.335),
             .010,.006,steel,True,6,root)
tube("Folding latch catch",(0,.414,.372),(0,.383,.360),.011,steel)
for side in (-1, 1):
    cube("Folding latch pivot ear",(side*.025,.390,.309),(.017,.039,.037),
         hinge_coat,.006,root)
cylinder("Folding latch cross pin",(0,.383,.309),.008,.074,steel,True,16,root)
lever_sections = []
for z, center, half_width, depth in (
    (.292,.387,.010,.006), (.300,.383,.017,.007),
    (.326,.374,.019,.008), (.354,.369,.021,.010),
    (.374,.369,.017,.010), (.381,.376,.010,.006),
):
    lever_sections.append([
        (x*half_width, center+y*depth, z)
        for x,y in ((-.72,-1),(.72,-1),(1,-.38),(1,.48),
                    (.63,1),(-.63,1),(-1,.48),(-1,-.38))
    ])
profile_loft("Folding latch lever", lever_sections, latch_metal, root, unwrap=True)
cube("Folding latch safety tab",(0,.357,.351),(.030,.012,.026),latch_polymer,.003,root)
for z in (.343,.350,.357):
    cube("Safety tab grip rib",(0,.3495,z),(.022,.005,.003),charcoal,.0007,root)
hinge = bpy.data.objects.new("FoldingPivot", None)
bpy.context.collection.objects.link(hinge)
hinge.parent = root
hinge.location = (0,.446,.335)
fixed_parts = set(root.children)
tube("Moving hinge knuckle",(-.021,.446,.335),(.021,.446,.335),.029,hinge_coat)
tube("Stem collar",(0,.446,.335),(0,.443,.402),.030,hinge_coat)
tube("Handlebar tube",(0,.443,.369),(0,.387,1.275),.025,charcoal)
tube("Handlebar",( -.287,.387,1.275),(.287,.387,1.275),.016,charcoal)
for side in (-1,1):
    cube("Handlebar indicator mount",(side*.130,.401,1.275),(.045,.047,.031),
         charcoal,.007,root)
    cube("Scooter front indicator lens",(side*.130,.428,1.275),(.035,.010,.018),
         orange,.003,root)
    grip_profile = [(.158,.018),(.164,.022)]
    for ring in range(5):
        edge = .178 + ring*.022
        grip_profile.extend(((edge-.003,.022),(edge-.001,.0202),
                             (edge+.001,.0202),(edge+.003,.022)))
    grip_profile.extend(((.289,.022),(.294,.018)))
    grip_center = Vector((side*.226,.387,1.275))
    grip_sections = [
        [(side*(x-.226), radius*math.cos(angle), radius*math.sin(angle))
         for angle in (math.tau*k/24 for k in range(24))]
        for x,radius in grip_profile
    ]
    grip = profile_loft("Handle grip", grip_sections, rubber, root, unwrap=True)
    grip.location = grip_center
cube("Display housing",(0,.385,1.286),(.072,.093,.033),rubber,.014,root)
cube("Headlamp housing",(0,.427,1.273),(.060,.030,.036),charcoal,.009,root)
cube("Headlamp sealing frame",(0,.443,1.273),(.050,.008,.028),rubber,.0025,root)
for x in (-.010,.010):
    optic = cylinder("Headlamp optic",(x,.448,1.273),.008,.007,white,False,20,root)
    optic.rotation_euler.x = math.pi/2
cube("Brake lever clamp",(-.149,.384,1.264),(.027,.043,.039),charcoal,.006,root)
cylinder("Brake lever pivot",(-.157,.405,1.266),.010,.018,steel,False,16,root)
tube("Brake lever",(-.159,.394,1.265),(-.266,.444,1.245),.008,steel)
cube("Thumb throttle collar",(.147,.379,1.270),(.024,.043,.044),charcoal,.006,root)
tube("Thumb throttle pivot",(.134,.354,1.254),(.160,.354,1.254),.011,steel)
cube("Thumb throttle arm",(.147,.348,1.242),(.017,.013,.028),charcoal,.004,root)
cube("Thumb throttle paddle",(.148,.331,1.230),(.035,.035,.012),rubber,.004,root)
for offset in (-.009,0,.009):
    cube("Thumb paddle tread",(.148+offset,.329,1.236),(.003,.024,.004),
         charcoal,.001,root)
tube("Brake lever cable adjuster",(-.150,.399,1.261),(-.140,.422,1.246),
     .009,steel)
curved("Red brake cable",[(-.145,.413,1.252),(-.08,.485,1.17),(.032,.50,.91),
                         (.022,.478,.60),(.012,.449,.54)],.0055,red)
tube("Stem brake cable entry seal",(.012,.450,.543),(.017,.462,.567),.010,rubber)
for part in set(root.children) - fixed_parts:
    part.parent = hinge
    part.location -= hinge.location
export_vehicle(root,"electric_kick_scooter.glb")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"ElectricKickScooter.blend"))
