"""Build the parked Merloo P25.6 telescopic handler."""
import math
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body
from mathutils import Vector

bpy = v.bpy
ROOT = Path(__file__).resolve().parents[1]
v.clear_scene()
root = bpy.data.objects.new("Merloo P25.6",None)
bpy.context.collection.objects.link(root)
green = v.material("Leaf green enamel",(.29,.50,.053),.18,.32)
glass = v.material("Clear lightly tinted cab glass",(.29,.47,.51),.0,.22)
next(node for node in glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.18
dark = v.material("Graphite steel",(.038,.045,.047),.43,.46)
red = v.material("Red lens",(.55,.013,.024))


def box(name, at, size, material, bevel=.025):
    return v.cube(name,at,size,material,min(bevel,min(size)*.37),root)


def shaft(name, at, radius, length, material):
    return v.cylinder(name,at,radius,length,material,root=root)


def tilt_hydraulics():
    rear=Vector((.424,-1.44,1.235))
    front=Vector((.424,-2.015,.989))
    axis=front-rear
    rotation=axis.to_track_quat("Z","Y").to_euler()
    for label,start,end,radius,finish in (
        ("Tilt cylinder barrel",.01,.60,.056,dark),
        ("Tilt cylinder gland",.565,.625,.061,v.METAL),
        ("Tilt cylinder polished rod",.598,.951,.025,v.METAL),
        ("Tilt cylinder rod eye",.925,1.00,.036,dark),
    ):
        part=v.cylinder(label,rear+axis*((start+end)*.5),radius,
                        axis.length*(end-start),finish,axis_x=False,vertices=24,root=root)
        part.rotation_euler=rotation
    box("Tilt cylinder boom bracket",(.406,-1.44,1.202),(.198,.132,.146),green,.018)
    box("Tilt cylinder carrier bracket",(.382,-2.006,.979),(.179,.128,.145),dark,.014)
    for point in (rear,front):
        shaft("Tilt cylinder pin",point,.034,.212,v.METAL)
        shaft("Tilt cylinder pin keeper",(point.x+.113,point.y,point.z),.025,.018,dark)

    for index in range(2):
        y=-1.52-index*.145
        z=1.28-index*.060
        shaft("Tilt hose end fitting",(.464,y,z),.017,.067,v.METAL)
        points=[
            (.491,y,z),(.537,y+.022,z+.023),(.556,y+.086,z+.057),
            (.539,-1.46,1.372+index*.034),(.481,-1.33,1.411+index*.027),
            (.406,-1.26,1.318+index*.027),
        ]
        name=f"Tilt hydraulic hose {index+1}"
        v.pipe(name,points,.011,v.RUBBER,root)
        hose=bpy.data.objects[name]
        bpy.ops.object.select_all(action="DESELECT")
        hose.select_set(True)
        bpy.context.view_layer.objects.active=hose
        bpy.ops.object.convert(target="MESH")
        unwrap_body(bpy.context.object)
    box("Tilt hose clamp",(.411,-1.266,1.332),(.057,.042,.083),dark,.004)


def seat_suspension():
    box("Cab seat mounting plate", (-.56, .202, .955), (.406, .367, .064), dark, .010)
    rings = []
    for z, width, depth in (
        (.984, .155, .136), (.989, .164, .146), (.995, .168, .150),
        (1.001, .158, .140), (1.007, .150, .132),
        (1.013, .158, .140), (1.019, .168, .150),
        (1.025, .158, .140), (1.031, .150, .132),
        (1.037, .158, .140), (1.043, .168, .150),
        (1.049, .158, .140), (1.055, .150, .132),
        (1.063, .155, .136),
    ):
        corner = .022
        ring = []
        for quadrant, (side_x, side_y) in enumerate(((1, 1), (-1, 1), (-1, -1), (1, -1))):
            for sample in range(4):
                angle = (quadrant + sample / 3) * math.pi / 2
                ring.append((-.56 + side_x * (width - corner) + corner * math.cos(angle),
                             .202 + side_y * (depth - corner) + corner * math.sin(angle), z))
        rings.append(ring)
    v.profile_loft("Cab seat suspension bellows", rings, v.RUBBER, root, unwrap=True)
    for x in (-.698, -.422):
        box("Cab seat slide rail", (x, .177, 1.066), (.043, .364, .018), dark, .003)
        box("Cab seat slide insert", (x, .042, 1.076), (.024, .077, .012), v.METAL, .003)

    shaft("Cab seat height lever pin", (-.717, .174, 1.068), .012, .073, v.METAL)
    box("Cab seat height lever", (-.761, .146, 1.068), (.034, .078, .019), dark, .005)
    box("Cab seat height lever grip", (-.775, .105, 1.069), (.048, .038, .024), v.RUBBER, .006)



def operator_station():
    vinyl=v.material("Cab seat woven charcoal",(.13,.145,.138),.0,.78)
    plastic=v.material("Cab moulded slate plastic",(.15,.168,.17),.03,.47)
    gauge=v.material("Cream instrument faces",(.72,.76,.70),.08,.40)
    display=v.material("Grey green instrument display",(.17,.28,.215),.06,.35)
    yellow=v.material("Hydraulic control amber",(.79,.31,.033),.08,.34)

    for name,y in (("Cab windscreen",-.820),("Cab rear window",.520)):
        box(name,(-.531,y,1.396),(.807,.010,.785),glass,.002)
        for z in (.999,1.788):
            box(name+" gasket",(-.531,y,z),(.830,.025,.025),dark,.004)
    for name,x in (("Cab door glass",-.965),("Cab boom-side glass",-.098)):
        box(name,(x,-.15,1.396),(.010,1.282,.785),glass,.002)
        for z in (.999,1.788):
            box(name+" gasket",(x,-.15,z),(.025,1.302,.023),dark,.004)
    box("Cab door lower rail",(-.965,-.15,1.186),(.032,1.271,.071),dark,.009)

    box("Cab rubber floor mat",(-.531,-.392,.931),(.73,.64,.017),v.RUBBER,.006)
    for x in (-.72,-.53,-.34):
        box("Floor mat traction channel",(x,-.414,.942),(.036,.53,.009),v.RUBBER,.003)
    seat_suspension()
    box("Cab seat cushion",(-.56,.188,1.114),(.398,.415,.095),vinyl,.032)
    for x in (-.733,-.387):
        box("Cab seat cushion bolster",(x,.183,1.140),(.066,.345,.069),vinyl,.023)
    back=box("Cab seat backrest",(-.56,.365,1.365),(.387,.104,.422),vinyl,.031)
    back.rotation_euler.x=-.113
    box("Cab headrest",(-.56,.404,1.615),(.233,.108,.122),vinyl,.035)
    box("Cab seat armrest bracket",(-.348,.300,1.247),(.086,.045,.080),dark,.008)
    box("Cab seat armrest",(-.309,.210,1.289),(.066,.272,.050),v.RUBBER,.012)

    box("Cab dashboard support",(-.557,-.721,1.024),(.464,.146,.218),dark,.017)
    box("Cab dashboard housing",(-.557,-.707,1.198),(.584,.193,.214),plastic,.043)
    box("Cab dashboard binnacle",(-.557,-.628,1.312),(.368,.103,.119),dark,.022)
    for x in (-.674,-.442):
        face=v.cylinder("Cab analogue gauge",(x,-.571,1.319),.043,.014,gauge,
                        axis_x=False,vertices=24,root=root)
        face.rotation_euler.x=math.pi/2
        pointer=box("Cab gauge needle",(x,-.560,1.319),(.008,.003,.055),dark,.001)
        pointer.rotation_euler.y=.64 if x<-.5 else -.51
    box("Cab central LCD",(-.557,-.568,1.326),(.119,.013,.047),display,.004)
    for x in (-.60,-.57,-.54,-.51):
        box("Cab instrument telltale",(x,-.569,1.282),(.016,.011,.012),yellow,.003)

    center=Vector((-.557,-.436,1.374))
    angle=.58
    forward=Vector((0,math.cos(angle),math.sin(angle)))
    axis=Vector((0,-math.sin(angle),math.cos(angle)))
    bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
        major_radius=.159,minor_radius=.017,location=center,rotation=(angle,0,0))
    wheel=bpy.context.object
    wheel.name="Cab steering wheel rim"
    wheel.parent=root
    wheel.data.materials.append(v.RUBBER)
    for face in wheel.data.polygons:
        face.use_smooth=True
    for index in range(3):
        spoke_angle=index*math.tau/3+math.pi/2
        direction=Vector((math.cos(spoke_angle),0,0))+forward*math.sin(spoke_angle)
        spoke=box("Cab steering wheel spoke",center+direction*.089,(.041,.139,.024),dark,.006)
        spoke.rotation_euler=direction.to_track_quat("Y","Z").to_euler()
    for name,position,radius,length in (
        ("Cab steering wheel hub",center,.058,.040),
        ("Cab steering column",center-axis*.101,.029,.193),
    ):
        part=v.cylinder(name,position,radius,length,dark,axis_x=False,vertices=20,root=root)
        part.rotation_euler.x=angle

    box("Cab steering column base",(-.557,-.350,1.070),(.100,.112,.298),dark,.012)
    box("Cab hydraulic console pedestal",(-.231,-.123,.999),(.132,.380,.171),dark,.013)
    box("Cab hydraulic console",(-.231,-.123,1.185),(.187,.484,.230),plastic,.031)
    for z,radius in ((1.302,.055),(1.322,.044),(1.340,.034)):
        v.cylinder("Cab joystick rubber gaiter",(-.233,-.275,z),radius,.027,v.RUBBER,
                   axis_x=False,vertices=16,root=root)
    stem=v.cylinder("Cab joystick stem",(-.233,-.268,1.390),.013,.105,dark,
                    axis_x=False,vertices=16,root=root)
    stem.rotation_euler.x=-.14
    box("Cab joystick grip",(-.233,-.257,1.464),(.061,.067,.067),v.RUBBER,.021)
    for x,finish in ((-.250,green),(-.219,yellow)):
        box("Cab joystick thumb button",(x,-.257,1.497),(.019,.025,.012),finish,.004)
    for y,finish in ((-.121,yellow),(-.066,green),(-.011,dark),(.043,red)):
        box("Cab console switch",(-.232,y,1.306),(.069,.031,.019),finish,.005)
    for x in (-.672,-.465):
        pedestal=box("Cab pedal arm",(x,-.577,1.001),(.028,.033,.131),dark,.005)
        pedestal.rotation_euler.x=-.26
        pedal=box("Cab rubber pedal",(x,-.539,1.057),(.092,.044,.032),v.RUBBER,.009)
        pedal.rotation_euler.x=-.34


box("Undercarriage",(0,.06,.52),(1.36,3.18,.39),dark,.07)
box("Rear counterweight",(0,1.56,.84),(1.66,.52,.59),green,.105)
# Rear drawbar clevis mounted to the face of the counterweight.
box("Drawbar mounting plate",(0,1.825,.670),(.308,.060,.261),dark,.020)
for x in (-.116,.116):
    for z in (.583,.757):
        bolt = v.cylinder("Drawbar hex fastener",(x,1.863,z),.018,.017,
                          v.METAL,axis_x=False,vertices=6,root=root)
        bolt.rotation_euler.x = math.pi/2
for z in (.608,.730):
    box("Drawbar clevis jaw",(0,1.937,z),(.161,.191,.041),dark,.016)
v.cylinder("Drawbar locking pin",(0,1.983,.680),.022,.172,
                 v.METAL,axis_x=False,vertices=24,root=root)
v.cylinder("Drawbar pin shoulder",(0,1.983,.759),.034,.022,
                 dark,axis_x=False,vertices=24,root=root)
box("Drawbar pin pull handle",(0,1.983,.780),(.089,.026,.025),dark,.008)
# Form the service cover over the side-mounted engine and roll the upper shoulder.
v.profile_loft("Right engine bonnet", [
    [(x,y,z) for x,z in (
        (.168,.670),(outer-.093,.670),(outer-.023,.708),(outer,.768),
        (outer,1.011),(outer-.030,1.100),(outer-.103,top),
        (.234,top-.007),(.161,top-.062),
    )]
    for y,outer,top in ((-.608,.803,1.050),(-.548,.865,1.120),(-.416,.880,1.151),
                        (.883,.880,1.168),(1.173,.863,1.152),(1.310,.793,1.077))
],green,root,unwrap=True)

box("Engine cooling intake black recess",(.879,.319,.906),(.032,1.094,.245),v.RUBBER,.030)
for y in (-.211,.849):
    box("Cooling grille end frame",(.897,y,.908),(.036,.054,.247),dark,.010)
for z in (.790,1.025):
    box("Cooling grille horizontal frame",(.895,.319,z),(.040,1.061,.026),dark,.007)
for index in range(13):
    y = -.170 + index*.0815
    vane = box("Cooling grille angled vane",(.903,y,.907),(.034,.033,.204),dark,.007)
    vane.rotation_euler.z = -.31
for y in (-.189,.823):
    for z in (.800,1.015):
        v.cylinder("Cooling grille captive screw",(.919,y,z),.008,.009,v.METAL,
                   vertices=12,root=root)
box("Bonnet latch inset",(.878,1.001,.930),(.022,.137,.080),v.RUBBER,.011)
for y in (.959,1.043):
    box("Bonnet pull handle bracket",(.892,y,.930),(.023,.024,.027),dark,.005)
box("Bonnet pull handle",(.903,1.001,.930),(.019,.104,.022),dark,.007)
v.cylinder("Bonnet latch cylinder",(.890,1.058,.906),.009,.013,v.METAL,
           vertices=14,root=root)
for y in (-.408,.799):
    box("Bonnet upper hinge leaf",(.684,y,1.152),(.112,.090,.020),green,.008)
    hinge = v.cylinder("Bonnet hinge barrel",(.635,y,1.169),.016,.093,dark,
                       axis_x=False,vertices=18,root=root)
    hinge.rotation_euler.x = math.pi/2

box("Operator cab floor",(-.53,-.15,.84),(.94,1.46,.17),dark)
box("Operator cab roof",(-.53,-.15,1.865),(.95,1.45,.14),green,.058)
for x in (-.964,-.098):
    for y in (-.82,.52):
        box("Cab safety upright",(x,y,1.365),(.065,.065,1.014),dark)
box("Door handle mounting plate",(-.972,.18,1.27),(.022,.198,.064),dark,.008)
box("Door handle",(-1.002,.18,1.27),(.052,.154,.036),dark,.009)
box("Cab step",(-.86,-.16,.52),(.335,.50,.10),dark)
operator_station()
for side in (-1,1):
    for y in (-1.12,1.10):
        pivot=bpy.data.objects.new("Wheel pivot",None)
        bpy.context.collection.objects.link(pivot)
        pivot.parent=root
        v.cylinder("Off-road carcass",(0,0,0),.372,.31,v.RUBBER,vertices=40,root=pivot)
        for index in range(22):
            angle=index*math.tau/22
            for half in (-1,1):
                a=angle+half*.025
                lug=v.cube("Chevron tread lug",(half*.080,.370*math.sin(a),.370*math.cos(a)),
                           (.14,.058,.052),v.RUBBER,.009,pivot)
                lug.rotation_euler=(-a,0,half*.29)
        v.cylinder("Pressed wheel disc",(side*.151,0,0),.227,.052,v.METAL,vertices=32,root=pivot)
        v.cylinder("Hub cap",(side*.183,0,0),.094,.055,dark,vertices=20,root=pivot)
        pivot.location=(side*.805,y,.392)
        box("Wheel mudguard",(side*.80,y,.834),(.373,.78,.11),green,.047)
    box("Front work light",(side*.735,-1.47,1.12),(.215,.082,.135),v.HEADLAMP)
    box("Rear lamp",(side*.66,1.825,.89),(.18,.044,.105),red)
boom=box("Outer telescopic boom",(.235,-.05,1.29),(.386,2.77,.35),green,.037)
boom.rotation_euler.x=.125
inner=box("Sliding section",(.235,-1.47,1.10),(.275,1.21,.245),v.METAL)
inner.rotation_euler.x=.125
shaft("Boom pivot",(.235,1.24,1.49),.091,.444,dark)
box("Quick coupler carrier",(.03,-1.955,.765),(.76,.218,.476),dark)
for x in (.094,.365):
    box("Quick coupler pivot ear",(x,-1.994,1.009),(.079,.236,.153),dark,.018)
    shaft("Quick coupler pivot bushing",(x,-1.964,1.062),.059,.083,dark)
shaft("Quick coupler main hinge pin",(.229,-1.964,1.062),.034,.370,v.METAL)
tilt_hydraulics()
for z in (.54,.91):
    box("Fork carriage rail",(0,-2.10,z),(1.31,.154,.088),dark)
wear = v.material("Burnished fork load surface", (.22,.23,.23), .58, .48)
for side in (-1,1):
    stations = [
        (-2.153,.956,0,.050,.049),(-2.153,.935,0,.055,.061),
        (-2.153,.53,0,.055,.061),(-2.153,.273,0,.055,.052),
    ]
    # Sweep the section through the forged heel into the horizontal blade.
    for step in range(1,7):
        angle = step*math.pi/12
        stations.append((-2.277+.124*math.cos(angle),.273-.124*math.sin(angle),
                         angle,.055,.052-.024*step/6))
    stations.extend([
        (-2.48,.145,math.pi/2,.055,.027),(-2.63,.143,math.pi/2,.055,.025),
        (-3.03,.138,math.pi/2,.052,.022),(-3.23,.131,math.pi/2,.047,.015),
        (-3.31,.119,math.pi/2,.042,.008),
    ])
    rings = []
    for y,z,angle,width,depth in stations:
        chamfer = min(.008,depth*.43)
        contour = [
            (-width+chamfer,-depth),(width-chamfer,-depth),
            (width,-depth+chamfer),(width,depth-chamfer),
            (width-chamfer,depth),(-width+chamfer,depth),
            (-width,depth-chamfer),(-width,-depth+chamfer),
        ]
        rings.append([(side*.43+x,y+offset*math.cos(angle),z-offset*math.sin(angle))
                      for x,offset in contour])
    fork = v.profile_loft("Forged pallet fork",rings,dark,root,unwrap=True)
    fork.data.materials.append(wear)
    for face in fork.data.polygons:
        row,column = divmod(face.index,8)
        if (len(stations)-5 <= row < len(stations)-1 and column in (0,1,7)
                or face.index == 8*(len(stations)-1)+1):
            face.material_index = 1

bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/merloo_p256.blend"))
v.export_vehicle(root,"merloo_p256.glb")
