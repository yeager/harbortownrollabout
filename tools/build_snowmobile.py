"""Blue trail snowmobile, with an articulated-looking front suspension."""
import sys
from pathlib import Path
from math import cos, sin, pi
import bpy
from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene, cube, cylinder, material, mesh_from_rings, profile_loft, export_vehicle, SOURCE_DIR, DARK, RUBBER, METAL, HEADLAMP

clear_scene()
root = bpy.data.objects.new("Trail sled", None)
bpy.context.collection.objects.link(root)
blue = material("Cobalt enamel", (.018,.075,.62), .5,.25)
spring_enamel = material("Golden yellow spring powder coat", (.86,.47,.035), .12,.37)
tail_lens = material("Tail lamp", (.92,.025,.018), .02,.2,1.1)

def shell(name, rows, finish):
    def section(y, half_width, bottom, shoulder, crown):
        # The thin saddle and tunnel need proportional shoulders: fixed
        # vertical steps can cross each other on a shallow section.
        span = shoulder-bottom
        lower = bottom + min(.12, span*.38)
        upper = shoulder - min(.16, span*.30)
        outline = [(-.88,bottom),(-1,lower),(-1,upper),(-.93,shoulder),
                   (-.72,crown),(0,crown+.035),(.72,crown),(.93,shoulder),
                   (1,upper),(1,lower),(.88,bottom)]
        return [(x*half_width,y,z) for x,z in outline]

    return mesh_from_rings(name, rows, finish, root, .009, section)

def beam(name, start, end, radius, finish):
    direction = Vector(end) - Vector(start)
    part = cylinder(name, (Vector(end)+Vector(start))/2, radius, direction.length, finish, False, 16, root)
    part.rotation_euler = direction.to_track_quat('Z','Y').to_euler()
    return part

def coilover(top, bottom):
    top, bottom = Vector(top), Vector(bottom)
    axis = bottom - top
    beam("Damper rod", top + axis*.49, bottom, .021, METAL)
    beam("Damper body", top, top + axis*.63, .034, DARK)
    direction = axis.normalized()
    u = direction.cross(Vector((0,1,0))).normalized()
    v = direction.cross(u)
    rings = []
    for step in range(121):
        t = step / 120
        angle = 12*pi*t
        radial = u*cos(angle) + v*sin(angle)
        # Closer turns at the ends bear on the upper and lower spring seats.
        travel = .12 + .76*(t - .07*sin(2*pi*t))
        centre = top + axis*travel + radial*.049
        pitch = axis*.76*(1 - .14*pi*cos(2*pi*t))
        tangent = (pitch + .049*12*pi*(-u*sin(angle) + v*cos(angle))).normalized()
        across = tangent.cross(radial).normalized()
        rings.append([
            centre + .009*(radial*cos(wire_angle) + across*sin(wire_angle))
            for wire_angle in (2*pi*side/10 for side in range(10))
        ])
    profile_loft("Coil spring", rings, spring_enamel, root, unwrap=True)
    for t in [.10,.88]:
        beam("Spring seat",top + axis*t,top + axis*(t+.025),.061,DARK)

def nose_guard():
    corners = [(.080,-1.258,.463),(.113,-1.252,.463),(.138,-1.224,.464),
               (.154,-1.170,.467),(.170,-1.104,.471)]
    path = [Vector((-x,y,z)) for x,y,z in reversed(corners)]
    path.extend(Vector(point) for point in corners)
    rings = []
    for index, centre in enumerate(path):
        tangent = path[min(index+1,len(path)-1)] - path[max(index-1,0)]
        side = tangent.cross(Vector((0,0,1))).normalized()
        vertical = side.cross(tangent.normalized())
        rings.append([
            tuple(centre + .019 * (side*cos(angle) + vertical*sin(angle)))
            for angle in (2*pi*segment/16 for segment in range(16))
        ])
    profile_loft("Continuous nose guard", rings, RUBBER, root, unwrap=True)

def running_board(side):
    board = cube("Open running board", (side*.37,.28,.32),
                 (.20,.90,.039), DARK, 0, root)
    for slot in range(7):
        y = -.082 + slot*.119
        cutter = cube("Snow clearance opening tool", (side*.378,y,.32),
                      (.142,.083,.15), None, .009, bevel_segments=2)
        cut = board.modifiers.new("Snow clearance opening", "BOOLEAN")
        cut.operation = "DIFFERENCE"
        cut.object = cutter
        bpy.context.view_layer.objects.active = board
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
    rim = board.modifiers.new("Rounded slot edges", "BEVEL")
    rim.width = .0025
    rim.segments = 2
    rim.limit_method = "ANGLE"
    bpy.ops.object.modifier_apply(modifier=rim.name)
    normals = board.modifiers.new("Weighted running board normals", "WEIGHTED_NORMAL")
    bpy.ops.object.modifier_apply(modifier=normals.name)
    for bar in range(6):
        cube("Running board traction bar", (side*.378,-.0225+bar*.119,.343),
             (.144,.020,.013), METAL, .004, root)
    for y in (-.148,.708):
        cylinder("Running board mounting bolt", (side*.438,y,.342),
                 .009,.010,METAL,False,12,root)

def pivot(name, location):
    node = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(node)
    node.parent = root
    node.location = location
    return node

def attach(part, joint):
    part.parent = joint
    part.location -= joint.location

# Sweep the rubber belt around the two end wheels, leaving the bogie visible.
track = []
for center_y, start_angle in [(1.14,-pi/2),(-.10,pi/2)]:
    for i in range(17):
        angle = start_angle + pi*i/16
        track.append((center_y, angle))
vertices, faces = [], []
for center_y, angle in track:
    for x, radius in [(-.20,.20),(.20,.20),(.20,.17),(-.20,.17)]:
        vertices.append((x, center_y+radius*cos(angle), .23+radius*sin(angle)))
for i in range(len(track)):
    j = (i+1) % len(track)
    for k in range(4):
        n = (k+1) % 4
        faces.append((4*i+k,4*j+k,4*j+n,4*i+n))
belt_mesh = bpy.data.meshes.new("Track cross section")
belt_mesh.from_pydata(vertices, [], faces)
belt = bpy.data.objects.new("Endless rubber track", belt_mesh)
bpy.context.collection.objects.link(belt)
belt.parent = root
belt_mesh.materials.append(RUBBER)
belt_uv = belt_mesh.uv_layers.new(name="Running belt")
for polygon in belt_mesh.polygons:
    segment, shoulder = divmod(polygon.index,4)
    for loop, (u,v) in zip(polygon.loop_indices,((0,0),(1,0),(1,1),(0,1))):
        belt_uv.data[loop].uv = ((segment+u)/len(track),(shoulder+v)/4)

for i in range(19):
    for z in [.026,.434]:
        cube("Track cleat",(0,-.10+i*1.24/18,z),(.45,.036,.045),DARK,.007,root)
for center_y,angle in track[::3]:
    if abs(cos(angle)) < .05:
        continue # The straight run already has a cleat at each tangent.
    cleat = cube("Return cleat",(0,center_y+.213*cos(angle),.23+.213*sin(angle)),(.45,.034,.045),DARK,.007,root)
    cleat.rotation_euler.x = angle-pi/2
for side in [-1,1]:
    beam("Slide rail",(side*.125,-.16,.17),(side*.125,1.16,.17),.035,METAL)
    for y in [-.10,.31,.73,1.14]:
        cylinder("Bogie tyre",(side*.146,y,.23),.163,.073,RUBBER,True,32,root)
        cylinder("Wheel face",(side*.187,y,.23),.112,.016,DARK,True,32,root)
        cylinder("Axle cap",(side*.199,y,.23),.037,.018,METAL,True,20,root)
shell("Tunnel and fairing",[(-1.2,.12,.43,.54,.60),(-.90,.35,.29,.64,.78),(-.45,.46,.30,.89,1.05),(-.12,.38,.32,.83,.93),(.32,.33,.42,.62,.68),(1.43,.27,.48,.56,.60)],blue)
shell("Graphite bonnet",[(-1.22,.10,.51,.58,.61),(-.88,.31,.58,.72,.80),(-.44,.37,.74,.94,1.07),(-.20,.29,.77,.96,1.08)], DARK)
intake_trim = material("Satin nose trim", (.105,.132,.157), .28,.44)
intake_shadow = material("Recessed radiator shadow", (.018,.023,.027), 0,.80)
indicator_lens = material("Snowmobile amber indicator",(.64,.22,.025),.08,.32)
cube("Radiator intake backing", (0,-1.207,.543), (.269,.067,.121),
     intake_shadow,.014,root)
for side in [-1,1]:
    cube("Radiator intake outer trim", (side*.121,-1.233,.543),
         (.033,.046,.128), intake_trim,.010,root)
    cube("Radiator intake cross trim", (0,-1.237,.543+side*.051),
         (.217,.037,.021), intake_trim,.006,root)
for row in range(3):
    louvre = cube("Radiator louvre", (0,-1.244,.518+row*.025),
                 (.205,.031,.011), intake_trim,.003,root)
    louvre.rotation_euler.x = -.24
nose_guard()
saddle_base = material("Saddle black side vinyl",(.034,.040,.044),0,.76)
saddle_top = material("Saddle grained grip vinyl",(.077,.089,.092),0,.86)
border = material("Saddle piping dark blue",(.020,.049,.112),.05,.64)
saddle_rows = [
    (-.17,.153,.659,.756,.811),(-.11,.184,.645,.782,.845),
    (.04,.211,.615,.817,.869),(.23,.222,.592,.789,.853),
    (.47,.234,.577,.758,.823),(.65,.231,.568,.730,.804),
    (.82,.196,.561,.666,.743),(.92,.165,.556,.644,.714),
]
def saddle_section(y,width,bottom,shoulder,crown):
    # The piping shares edges with the seat shell, including at the tapered ends.
    half = [
        (0,crown+.032),(.48,crown+.021),(.73,crown+.004),
        (.84,crown-.014),(.87,crown-.020),(.90,crown-.029),
        (.99,shoulder),(.96,bottom+.036),(.81,bottom),
    ]
    contour = [(-x,z) for x,z in reversed(half[1:])] + half
    return [(x*width,y,z) for x,z in contour]


saddle = mesh_from_rings("Saddle",saddle_rows,saddle_base,root,.003,saddle_section)
saddle.data.materials.append(saddle_top)
saddle.data.materials.append(border)
width = len(saddle_section(*saddle_rows[0]))
for face in saddle.data.polygons:
    if face.index == 0 or face.index == len(saddle.data.polygons)-1:
        continue
    segment = (face.index-1)%width
    if 5 <= segment <= 10:
        face.material_index = 1
    elif segment in (3,12):
        face.material_index = 2
bars = pivot("HandlebarPivot", (0,-.36,1.18))
ski_blue = material("Cobalt ski polymer", (.018, .095, .54), 0, .39)
loop_finish = material("Graphite grab loop", (.025, .036, .045), 0, .56)


def trail_ski(joint):
    # Local stations relative to the steering spindle. The keel reaches the
    # ground under the spindle and fades into the upturned nose and tail.
    stations = [
        (-.760, .128, .028, .000), (-.753, .112, .047, .002),
        (-.738, .089, .062, .004), (-.712, .057, .074, .008),
        (-.675, .026, .082, .012), (-.630, .004, .085, .018),
        (-.565, -.014, .085, .025), (-.48, -.023, .085, .030),
        (-.39, -.025, .085, .033), (.20, -.025, .085, .033),
        (.265, -.021, .084, .027), (.315, -.012, .080, .018),
        (.36, .006, .073, .009), (.388, .026, .057, .003),
        (.396, .034, .042, .000),
    ]
    rings = []
    for y, z, width, keel in stations:
        half = [
            (.13, -.022 - keel), (.26, -.022), (.83, -.022),
            (.97, -.017), (1, -.008), (1, .011), (.94, .017),
            (.82, .017), (.70, .007), (.47, .007), (.34, .019), (.27, .025),
        ]
        section = half + [(-x, h) for x, h in reversed(half)]
        rings.append([(x * width, y, z + h) for x, h in section])
    profile_loft("Upturned runner", rings, ski_blue, joint, unwrap=True)

    # Sweep an oval grip from the nose back into the central reinforcing rib.
    path = [Vector((0, y, z)) for y, z in [
        (-.735, .098), (-.72, .130), (-.699, .159), (-.671, .181),
        (-.64, .195), (-.607, .200), (-.574, .198), (-.54, .188),
        (-.508, .169), (-.48, .142), (-.442, .095), (-.38, .011),
        (-.37, -.006),
    ]]
    rings = []
    for i, point in enumerate(path):
        tangent = (path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)]).normalized()
        normal = Vector((0, -tangent.z, tangent.y))
        rings.append([point + Vector((.018 * cos(a), 0, 0)) + normal * (.014 * sin(a))
                      for a in (pi * j / 5 for j in range(10))])
    profile_loft("Ski grab loop", rings, loop_finish, joint, unwrap=True)


for side in [-1,1]:
    running_board(side)
    x = side*.51
    ski = pivot("SkiPivotLeft" if side < 0 else "SkiPivotRight", (x,-.82,.08))
    trail_ski(ski)
    beam("Steering spindle",(x,-.82,.08),(x,-.75,.46),.035,METAL)
    for y in [-.95,-.45]:
        beam("Wishbone",(side*.21,y,.38),(x,-.75,.23),.022,blue)
    shock_top = Vector((side*.48,-.60,.67))
    beam("Upper suspension mount", (side*.35,-.60,.67), shock_top, .025,DARK)
    beam("Upper suspension bolt", shock_top, (side*.502,-.60,.67), .013,METAL)
    coilover(shock_top,(x,-.75,.24))
    lens_outline = [(.052,.899),(.069,.875),(.227,.882),(.281,.905),
                    (.274,.951),(.238,.960),(.078,.948),(.054,.932)]
    for name,finish,sections in [
        ("Headlight housing",DARK,((-.016,.84),(-.040,1.08),(-.064,1.08),(-.069,.94))),
        ("Headlight strip",HEADLAMP,((-.058,.91),(-.072,.92),(-.081,.84))),
    ]:
        profile_loft(name, [
            [(side*(.166+(x-.166)*scale),-.714+(x-.052)*.34+depth,
              .920+(z-.920)*scale) for x,z in lens_outline]
            for depth,scale in sections
        ],finish,root,unwrap=True)
    for x,z,length in [(.109,.919,.062),(.204,.925,.081)]:
        optic = cube("Headlight inner light guide",(side*x,-.796+(x-.052)*.34,z),
                     (length,.007,.010),METAL,.003,root)
        optic.rotation_euler.z = side*.327
    attach(beam("Grip",(side*.23,-.36,1.18),(side*.36,-.33,1.18),.028,RUBBER), bars)
    controls = cube("Handlebar control housing", (side*.238,-.357,1.187),
                    (.057,.079,.063),DARK,.012,root)
    attach(controls,bars)
    if side > 0:
        stop_button = cube("Stop switch",(side*.238,-.357,1.222),
                           (.031,.036,.014),tail_lens,.004,root)
        attach(stop_button,bars)
        throttle = cube("Thumb throttle paddle",(.272,-.303,1.164),
                        (.061,.037,.021),RUBBER,.005,root)
        attach(throttle,bars)
    else:
        attach(beam("Brake lever",(-.232,-.394,1.183),(-.346,-.413,1.179),.009,METAL),bars)
attach(beam("Handlebar",(-.3,-.36,1.18),(.3,-.36,1.18),.019,METAL), bars)
beam("Steering column",(0,-.29,.9),(0,-.36,1.18),.032,DARK)
display = material("Snowmobile instrument LCD",(.085,.20,.235),.16,.28)
housing = cube("Instrument pod",(0,-.615,1.064),(.24,.165,.157),DARK,.019,root)
housing.rotation_euler.x = -.29
screen = cube("Instrument display",(0,-.606,1.145),(.184,.109,.016),display,.005,root)
screen.rotation_euler.x = housing.rotation_euler.x
bpy.context.view_layer.update()
screen_frame = screen.matrix_world.copy()
for side in (-1, 1):
    button = cube("Instrument menu button", screen_frame @ Vector((side*.101,.023,.004)),
                  (.017,.035,.013), RUBBER,.004,root)
    button.rotation_euler.x = screen.rotation_euler.x
    marking = cube("Instrument button marking", screen_frame @ Vector((side*.101,.023,.011)),
                   (.007,.002,.003), METAL,.0008,root)
    marking.rotation_euler.x = screen.rotation_euler.x
for x in (-.059,0,.059):
    icon = cube("Instrument status lens",(x,-.560,1.137),(.017,.014,.009),HEADLAMP,.0025,root)
    icon.rotation_euler.x = housing.rotation_euler.x
cube("Tail light housing",(0,1.434,.565),(.24,.045,.077),DARK,.015,root)
cube("Tail lamp",(0,1.459,.57),(.20,.018,.052),tail_lens,.006,root)
for side in [-1,1]:
    cube("Snowmobile indicator nose mount",(side*.148,-1.230,.554),
         (.065,.043,.039),DARK,.008,root)
    cube("Snowmobile front indicator lens",(side*.148,-1.254,.554),
         (.056,.013,.028),indicator_lens,.004,root)
    cube("Snowmobile indicator tail mount",(side*.152,1.437,.569),
         (.085,.049,.043),DARK,.009,root)
    cube("Snowmobile rear indicator lens",(side*.152,1.463,.569),
         (.071,.013,.031),indicator_lens,.005,root)
    beam("Rear grab rail mount",(side*.235,1.25,.54),(side*.235,1.49,.49),.021,blue)
    beam("Rear grab rail corner",(side*.235,1.49,.49),(side*.20,1.53,.49),.021,blue)
beam("Rear grab rail",(-.20,1.53,.49),(.20,1.53,.49),.021,blue)
cube("Snow flap mounting bar",(0,1.439,.51),(.46,.081,.052),DARK,.013,root)
flap_rings = []
for z, y, width, thickness in (
    (.512,1.465,.215,.014), (.474,1.476,.216,.017), (.337,1.498,.208,.013),
    (.238,1.526,.196,.010), (.210,1.543,.181,.009), (.201,1.551,.169,.007),
):
    flap_rings.append([
        (x*width,y+depth*thickness,z)
        for x, depth in ((-1,-.38),(-.98,-1),(.98,-1),(1,-.38),
                         (1,.38),(.98,1),(-.98,1),(-1,.38))
    ])
profile_loft("Rear flexible snow flap", flap_rings, RUBBER, root, unwrap=True)
for x in (-.137,0,.137):
    beam("Snow flap molded rib upper",(x,1.493,.461),(x,1.511,.337),.009,RUBBER)
    beam("Snow flap molded rib lower",(x,1.511,.337),(x,1.534,.247),.008,RUBBER)
cube("Snow flap retaining strip",(0,1.490,.493),(.392,.018,.032),DARK,.004,root)
for x in (-.158,0,.158):
    pin = cylinder("Snow flap clamp bolt",(x,1.502,.493),.009,.011,METAL,False,12,root)
    pin.rotation_euler.x = pi/2
bpy.ops.object.select_all(action="DESELECT")
unwrap_parts = [part for part in root.children if part.type == "MESH" and
                (not part.data.uv_layers or
                 part.name.startswith(("Radiator intake outer trim", "Open running board")))]
for part in unwrap_parts:
    part.select_set(True)
bpy.context.view_layer.objects.active = unwrap_parts[0]
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Snowmobile.blend"))
export_vehicle(root,"snowmobile.glb")
