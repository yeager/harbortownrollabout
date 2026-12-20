"""Build the Volva L91 articulated loader inside Blender."""
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from bob_assembly import import_assembly

v.clear_scene()
# Bob 0.1.5 assembles the right ladder in vehicle coordinates before the chassis.
ladder = import_assembly("loader_ladder.pipe", "Front", 12,
                         {name: 6 for name in ("Low", "Mid", "High", "Landing")})
ladder.name = "Boarding ladder right"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
bpy.ops.object.select_all(action="DESELECT")
bpy.context.preferences.filepaths.save_version = 0
yellow = v.material("Volvo construction yellow", (.99, .56, .012), .22, .31)
charcoal = v.material("Cast charcoal steel", (.067, .08, .081), .6, .36)
rubber = v.material("Quarry tire rubber", (.024, .028, .029), 0, .92)
tread = v.material("Raised tire lugs", (.042, .047, .046), 0, .84)
steel = v.material("Bucket gunmetal", (.12, .14, .145), .67, .42)
edge = v.material("Polished cutting edge", (.43, .46, .45), .83, .32)
chrome = v.material("Hydraulic piston chrome", (.69, .75, .77), .94, .19)
amber = v.material("Amber beacon lens", (1, .28, .015), .16, .24, .5)
glass = v.material("Lightly tinted cab glazing", (.29, .49, .54), .15, .14)
next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .34
glass.diffuse_color = (.29, .49, .54, .34)
glass.surface_render_method = "DITHERED"


def pivot(name, point, parent=None):
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.location = point
    bpy.context.view_layer.update()
    if parent:
        v.attach(obj, parent)
    bpy.context.view_layer.update()
    return obj


root = pivot("wheel_loader", (0, 0, 0))
rear = pivot("RearFrame", (0, 0, 0), root)
front = pivot("Articulation", (0, -.18, 1.04), root)
lift = pivot("LiftArms", (0, -.85, 1.84), front)
bucket = pivot("Bucket", (0, -3.18, .53), lift)


def box(name, point, dimensions, finish, parent, bevel=.025):
    return v.cube(name, point, dimensions, finish, bevel, parent)


def pin(name, point, radius, depth, finish, parent, axis_x=True):
    return v.cylinder(name, point, radius, depth, finish, axis_x, 24, parent)


def rod(name, start, end, radius, finish, parent):
    a, b = Vector(start), Vector(end)
    obj = pin(name, (a+b)/2, radius, (b-a).length, finish, parent, False)
    obj.rotation_euler = (b-a).to_track_quat('Z', 'Y').to_euler()
    return obj


def profile(name, yz, x1, x2, finish, parent, bevel=.025):
    rings = [[(x, y, z) for y, z in yz] for x in (x1, x2)]
    obj = v.profile_loft(name, rings, finish, parent)
    obj.matrix_parent_inverse = parent.matrix_world.inverted()
    for face in obj.data.polygons:
        face.use_smooth = False
    mod = obj.modifiers.new("Rounded plate edges", "BEVEL")
    mod.width, mod.segments = bevel, 2
    obj.modifiers.new("Panel normals", "WEIGHTED_NORMAL")
    return obj


def pane(name, points, parent):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(points, [], [tuple(range(len(points)))])
    mesh.materials.append(glass)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    v.attach(obj, parent)


def tube(name, points, radius, finish, parent):
    curve = bpy.data.curves.new(name, 'CURVE')
    curve.dimensions, curve.resolution_u = '3D', 8
    curve.bevel_depth, curve.bevel_resolution = radius, 2
    spline = curve.splines.new('POLY')
    spline.points.add(len(points)-1)
    for point, coords in zip(spline.points, points):
        point.co = (*coords, 1)
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    curve.materials.append(finish)
    v.attach(obj, parent)


# The waist remains open between two heavy independently steerable frames.
counterweight = profile("Cast rear counterweight", [(.1,.83),(.7,.55),(2.60,.59),(2.99,.80),
        (3.02,1.46),(2.81,1.69),(.25,1.58)], -.9,.9,yellow,rear,.10)
# Cast-in drain channels run from below the cooling grille to the rub rail.
for x in (-.61,.61):
    drain = profile("Counterweight drain cutter",
                    [(2.972,1.315),(3.11,1.335),(3.11,.941),(2.947,.941),(2.963,1.0)],
                    x-.044,x+.044,yellow,rear,.017)
    cut = counterweight.modifiers.new("Cast drain channel", "BOOLEAN")
    cut.object = drain
    bpy.context.view_layer.objects.active = counterweight
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(drain, do_unlink=True)
profile("Sloped engine bonnet", [(.93,1.32),(2.94,1.32),(2.93,1.80),
        (2.73,2.04),(1.55,2.19),(1.12,2.18)], -.84,.84,yellow,rear,.08)
box("Rear radiator grille", (0,3.035,1.56),(1.50,.07,.50),charcoal,rear)
for i in range(8):
    box("Radiator transverse bar",(0,3.078,1.36+i*.061),
        (1.41,.026,.018),v.DARK,rear,.006)
box("Volva radiator badge",(0,3.111,1.565),(.255,.035,.185),charcoal,rear,.014)
for side in (-1,1):
    rod("Volva radiator chevron",(side*.083,3.140,1.614),(0,3.140,1.516),.011,chrome,rear)
box("Rear bumper rub rail",(0,3.01,.90),(1.87,.13,.16),charcoal,rear)
box("Rear tow bracket mount", (0,3.03,1.14), (.36,.12,.27), charcoal,rear,.022)
for height in (1.025,1.245):
    box("Rear tow clevis jaw", (0,3.18,height), (.235,.22,.059), steel,rear,.023)
    for x in (-.143,.143):
        v.cylinder("Tow bracket mounting bolt", (x,3.097,height), .026,.019,steel,False,6,rear).rotation_euler.x = math.pi/2
pin("Vertical rear tow pin", (0,3.215,1.135), .031,.271,chrome,rear,False)
pin("Tow pin cap", (0,3.215,1.282), .053,.029,charcoal,rear,False)
rod("Tow pin handle",(-.067,3.215,1.299),(.067,3.215,1.299),.016,chrome,rear)
for side in (-1,1):
    x=side*.857
    profile("Cooling louvre panel",[(1.42,1.84),(2.64,1.73),(2.69,1.90),(1.54,2.07)],
            x,x+side*.034,charcoal,rear,.012)
    for i in range(9):
        y=1.60+.112*i
        rod("Angled intake fin",(x+side*.041,y,1.88-.08*i/9),
            (x+side*.041,y+.049,2.01-.095*i/9),.014,v.DARK,rear)
    box("Rear combination lamp",(side*.72,2.956,1.79),(.22,.051,.10),v.TAIL_LAMP,rear)
    box("Model plate",(side*.910,2.40,1.89),(.028,.36,.16),charcoal,rear,.012)
    lettering = v.text_obj("Model sign","L91",(side*.928,2.40,1.845),
                           .115,chrome,side=-side,root=rear)
    letters = [vertex.co.x for vertex in lettering.data.vertices]
    lettering.location.y -= side * (min(letters)+max(letters))*.5

box("Cab platform", (0,.46,1.53),(1.71,1.50,.23),charcoal,rear,.08)
profile("Central oscillating frame",[(-2.43,.75),(-1.94,.55),(-.41,.78),
        (-.12,1.00),(-.49,1.39),(-1.09,1.46),(-2.39,1.11)],-.47,.47,yellow,front,.06)
pin("Waist pivot",(0,-.18,1.06),.24,.51,charcoal,front,False)
for side in (-1,1):
    suffix = "Left" if side < 0 else "Right"
    foot, head = (side*.63,.42,.87), (side*.66,-1.02,.92)
    pivot("SteeringFoot"+suffix,foot,rear)
    pivot("SteeringHead"+suffix,head,front)
    rod("SteeringBarrel"+suffix,foot,(side*.65,-.47,.90),.09,charcoal,rear)
    rod("SteeringRod"+suffix,(side*.65,-.41,.90),head,.052,chrome,rear)
    for point, frame in ((foot,rear),(head,front)):
        pin("Steering clevis pin",point,.067,.151,steel,frame,False)
        box("Steering clevis mount",point,(.18,.172,.13),yellow,frame,.023)
    tube("Boarding handrail",[(side*.98,.63,1.16),(side*.99,.68,2.04),
         (side*.92,.72,2.16),(side*.69,.72,2.16)],.026,yellow,rear)


# Reuse chassis finishes and bake the reflection so both sides have positive scale.
for slot in ladder.material_slots:
    slot.material = yellow if slot.material.name == "Ladder enamel" else charcoal
v.attach(ladder, rear)
left = ladder.copy()
left.name = "Boarding ladder left"
left.data = ladder.data.copy()
bpy.context.collection.objects.link(left)
for vertex in left.data.vertices:
    vertex.co.x *= -1
left.data.flip_normals()

# Single tire carcass with a ring of opposing chevron bars. The lugs share one mesh per wheel.
def wheel(x,y,frame,label):
    z=.85
    center=pivot("Wheel_"+label,(x,y,z),frame)
    half_width=.275
    rings=[]
    for width,radius in [(-.26,.43),(-.295,.55),(-.29,.70),(-.25,.77),
                         (-.15,.80),(.15,.80),(.25,.77),(.29,.70),(.295,.55),(.26,.43)]:
        rings.append([(x+width,y+radius*math.cos(a*math.tau/48),z+radius*math.sin(a*math.tau/48)) for a in range(48)])
    obj=v.profile_loft("Rounded tire casing",rings+[rings[0]],rubber,center,False)
    obj.matrix_parent_inverse=center.matrix_world.inverted()
    vertices,faces=[],[]
    for i in range(23):
        for direction in (-1,1):
            angle=math.tau*(i+.18*(direction>0))/23
            offset=len(vertices)
            for r in (.765,.85):
                for width, shift in [( .008,-.057),(.265,.013),(.265,.10),(.008,.043)]:
                    a=angle+shift
                    radius=r-.041*(width/half_width)**2
                    vertices.append((x+direction*width,y+radius*math.cos(a),z+radius*math.sin(a)))
            faces.extend([tuple(offset+n for n in ids) for ids in [(0,1,2,3),(4,7,6,5),
                           (0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]])
    mesh=bpy.data.meshes.new("Chevron lugs")
    mesh.from_pydata(vertices,[],faces)
    import bmesh
    bm=bmesh.new(); bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    bm.to_mesh(mesh); bm.free()
    obj=bpy.data.objects.new("Deep quarry tread",mesh)
    bpy.context.collection.objects.link(obj)
    obj.data.materials.append(tread)
    v.attach(obj,center)
    s=1 if x>0 else -1
    pin("Yellow wheel rim",(x,y,z),.463,.53,yellow,center)
    pin("Recessed hub dish",(x+s*.269,y,z),.362,.036,charcoal,center)
    pin("Planetary final drive",(x+s*.303,y,z),.282,.098,yellow,center)
    for i in range(8):
        a=i*math.tau/8
        v.cylinder("Lug nut",(x+s*.359,y+.202*math.cos(a),z+.202*math.sin(a)),
                   .028,.035,charcoal,True,6,center)


for y,frame,end in [(-1.66,front,"Front"),(1.64,rear,"Rear")]:
    for side in (-1,1):
        wheel(side*1.045,y,frame,end+("Left" if side<0 else "Right"))
        rings=[]
        for i in range(27):
            a=math.radians(24+i*132/26)
            rings.append([(side*x,y+r*math.cos(a),.85+r*math.sin(a))
                          for x,r in [(.76,.897),(1.375,.897),(1.375,.944),(.76,.944)]])
        obj=v.profile_loft("Curved wheel guard",rings,charcoal,frame)
        obj.matrix_parent_inverse=frame.matrix_world.inverted()

# Panoramic glass cab, with the ROPS pillars and working compartment modeled inside.
cab_yz=[(-.37,1.69),(-.59,3.12),(-.43,3.30),(.93,3.30),(1.12,3.09),(1.05,1.69)]
for side in (-1,1):
    x=side*.68
    pane("Glazed cab door",[(x,y,z) for y,z in cab_yz],rear)
    tube("ROPS door frame",[(x,y,z) for y,z in cab_yz+[cab_yz[0]]],.049,charcoal,rear)
    rod("Door window division",(x,.60,1.71),(x,.60,3.28),.028,charcoal,rear)
    box("Door handle",(x+side*.032,.56,2.23),(.04,.15,.033),v.BLACK,rear,.012)
    tube("Mirror mount",[(x,-.38,2.94),(side*.94,-.42,3.0),(side*1.04,-.43,2.92)],.028,charcoal,rear)
    box("Rearview mirror",(side*1.04,-.43,2.83),(.13,.085,.22),v.BLACK,rear)
for name,lower,upper in [("Windscreen",cab_yz[0],cab_yz[1]),("Rear glass",cab_yz[-1],cab_yz[-2])]:
    pane(name,[(-.67,*lower),(.67,*lower),(.67,*upper),(-.67,*upper)],rear)
    rod("Glazing lower seal",(-.68,*lower),(.68,*lower),.037,charcoal,rear)
box("Cab roof",(0,.22,3.31),(1.57,1.75,.13),charcoal,rear,.065)
box("Yellow roof crown",(0,.22,3.38),(1.48,1.60,.055),yellow,rear,.025)
box("Operator seat cushion",(0,.43,2.02),(.49,.48,.12),v.BLACK,rear,.055)
seat=box("Operator seat back",(0,.62,2.31),(.49,.12,.53),v.DARK,rear,.055)
seat.rotation_euler.x=-.12
wheel_center = Vector((0,.06,2.46))
wheel_tilt = -.52
rod("Steering column",(0,-.365,1.71),wheel_center,.046,charcoal,rear)
bpy.ops.mesh.primitive_torus_add(major_radius=.18,minor_radius=.019,
                                location=wheel_center,rotation=(wheel_tilt,0,0))
steering = bpy.context.object
steering.name = "Steering wheel"
steering.data.materials.append(v.BLACK)
v.attach(steering,rear)
hub = pin("Steering wheel center",wheel_center,.063,.040,charcoal,rear,False)
hub.rotation_euler.x = wheel_tilt
for angle in (math.radians(30), math.radians(150), math.radians(270)):
    radial = Vector((math.cos(angle),math.sin(angle)*math.cos(wheel_tilt),
                     math.sin(angle)*math.sin(wheel_tilt)))
    rod("Steering wheel spoke",wheel_center + radial*.045,
        wheel_center + radial*.174,.017,charcoal,rear)
# Make the driver's display readable through the side glazing.
box("Instrument pod mount",(.375,-.301,2.185),(.096,.12,.246),charcoal,rear,.016)
box("Instrument pod housing",(.375,-.249,2.328),(.292,.128,.203),charcoal,rear,.028)
box("Instrument display bezel",(.375,-.179,2.349),(.231,.026,.116),v.BLACK,rear,.010)
box("Instrument LCD",(.375,-.162,2.349),(.191,.012,.082),v.GLASS_HI,rear,.007)
for index, finish in enumerate((amber,v.TAIL_LAMP,v.HEADLAMP)):
    box("Instrument status lens",(.309+index*.066,-.165,2.264),
        (.032,.013,.018),finish,rear,.004)
for side in (-1,1):
    box("Roof work light housing",(side*.55,-.62,3.20),(.25,.13,.16),v.BLACK,rear)
    box("Roof work light lens",(side*.55,-.69,3.20),(.205,.029,.11),v.HEADLAMP,rear)
pin("Beacon plinth",(-.47,.72,3.43),.116,.09,charcoal,rear,False)
pin("Amber beacon",(-.47,.72,3.56),.096,.19,amber,rear,False)
pin("Exhaust heat shield",(.60,1.45,2.47),.102,.77,charcoal,rear,False)
rod("Turned exhaust outlet",(.60,1.45,2.79),(.60,1.49,3.03),.067,v.BLACK,rear)

# Twin dogleg boom plates, exposed polished rams and Z-bar tilt linkage.
arm_outline=[(-.78,1.68),(-.79,1.96),(-1.57,2.01),(-2.19,1.64),(-2.80,.99),
             (-3.32,.66),(-3.28,.43),(-3.09,.37),(-2.48,.86),(-1.89,1.43),(-1.43,1.65)]
for side in (-1,1):
    x=side*.55
    profile("Forged lift arm",arm_outline,x-.085,x+.085,charcoal,lift,.045)
    for y,z,r in [(-.85,1.84,.155),(-1.92,1.56,.115),(-3.18,.53,.122)]:
        pin("Boom bearing",(x,y,z),r,.23,steel,lift)
        pin("Pivot cap",(x+side*.129,y,z),r*.59,.044,yellow,lift)
    rod("Lift ram barrel",(side*.39,-.79,.99),(side*.46,-1.48,1.37),.105,charcoal,front)
    rod("Lift piston",(side*.46,-1.46,1.36),(side*.51,-1.92,1.56),.060,chrome,lift)
    route = [(-.79,1.88),(-.91,2.019),(-1.06,2.082),(-1.36,2.095),
             (-1.55,2.083),(-1.72,2.008),(-1.91,1.872),(-2.03,1.761)]
    for offset in (-.027,.027):
        hose_x = x + offset
        tube("Lift arm hydraulic hose", [(hose_x,y,z) for y,z in route],
             .018,v.BLACK,lift)
        for end, adjacent in ((route[0],route[1]),(route[-1],route[-2])):
            y, z = end
            dy, dz = Vector((adjacent[0]-y,adjacent[1]-z)).normalized() * .075
            rod("Lift hose swaged ferrule", (hose_x,y,z), (hose_x,y+dy,z+dz),
                .028,steel,lift)
    tube("Lift hose abrasion sleeve", [(x,y,z) for y,z in route[2:6]],
         .052,charcoal,lift)
    for y, z, arm_top in ((-1.12,2.087,1.978),(-1.55,2.083,2.009)):
        box("Lift hose saddle", (x,y,(z + arm_top)*.5),
            (.098,.084,z-arm_top),steel,lift,.008)
        clip = pin("Lift hose sleeve clamp", (x,y,z),.056,.031,steel,lift,False)
        clip.rotation_euler.x = math.pi/2

# Model designation follows the shoulder of the boom on both sides.
from mathutils import Matrix
for side in (-1,1):
    label=v.text_obj("Boom model lettering","HT-90",
        (side*.64, -2.03 if side>0 else -1.62, 1.54 if side>0 else 1.78),
        .126,v.PAINT_WHITE,side=-side,root=lift)
    label.rotation_euler=(Matrix.Rotation(.48,3,'X') @ label.rotation_euler.to_matrix()).to_euler()
rod("Boom torque tube",(-.55,-2.15,1.53),(.55,-2.15,1.53),.12,charcoal,lift)
profile("Z-bar bell crank",[(-2.30,1.18),(-2.29,1.77),(-2.12,2.01),(-1.98,1.94),(-2.09,1.55),(-2.07,1.17)],
        -.094,.094,steel,lift)
rod("Tilt ram barrel",(0,-.77,1.94),(0,-1.62,1.94),.134,charcoal,lift)
rod("Tilt piston",(0,-1.61,1.94),(0,-2.07,1.94),.084,chrome,lift)
rod("Bucket tip link",(0,-2.20,1.23),(0,-3.28,1.04),.078,steel,lift)

# The rolled shell is a C-shaped extruded section; each cheek closes only the sides.
shell=[(-3.37,1.32),(-3.16,1.16),(-3.07,.88),(-3.08,.59),(-3.22,.35),
       (-3.47,.18),(-3.81,.113),(-4.44,.085),(-4.58,.13),(-4.40,.18),
       (-3.80,.22),(-3.53,.28),(-3.31,.43),(-3.19,.64),(-3.18,.87),(-3.26,1.11),(-3.44,1.24)]
profile("Rolled bucket shell",shell,-1.45,1.45,steel,bucket,.024)
# Replaceable wear runners trace the outside of the rolled heel.
wear_runner = [(-4.15,.095),(-3.82,.108),(-3.48,.173),(-3.25,.331),
               (-3.15,.478),(-3.19,.392),(-3.47,.137),(-3.82,.074),(-4.10,.068)]
for x in (-1.10, -.55, 0, .55, 1.10):
    profile("Bucket heel wear runner",wear_runner,x-.063,x+.063,edge,bucket,.007)
cheek=[(-3.40,1.34),(-3.14,1.16),(-3.05,.89),(-3.07,.57),(-3.24,.31),(-3.65,.14),(-4.51,.09),
       (-4.46,.21),(-4.08,.53),(-3.85,.93)]
for side in (-1,1):
    profile("Bucket cheek",cheek,side*1.42,side*1.48,steel,bucket,.020)
    side_plate = [(-4.46,.195),(-4.09,.508),(-3.85,.918),(-3.78,.845),
                  (-3.99,.471),(-4.37,.151)]
    profile("Bucket side wear plate",side_plate,side*1.470,side*1.507,edge,bucket,.009)
    for y, z in ((-4.34,.235),(-4.13,.418),(-3.91,.713)):
        v.cylinder("Bucket side plate bolt", (side*1.512,y,z),
                   .026,.017,steel,True,6,bucket)
cutting_profile = [(-4.58,.083),(-4.34,.093),(-4.29,.17),(-4.51,.16)]
for x1, x2 in ((-1.49,-.942),(-.937,.937),(.942,1.49)):
    profile("Bolt-on cutting edge segment", cutting_profile, x1,x2,edge,bucket,.006)
for i in range(8):
    x = (i-3.5)*.399
    pin("Cutting edge countersink", (x,-4.49,.163),.032,.006,charcoal,bucket,False)
    pin("Cutting edge plow bolt head", (x,-4.49,.168),.023,.006,steel,bucket,False)
for i in range(7):
    x=(i-3)*.415
    profile("Replaceable digging tooth",[(-4.42,.085),(-4.69,.065),(-4.75,.086),(-4.53,.18),(-4.40,.19)],
            x-.075,x+.075,edge,bucket,.012)

v.export_vehicle(root,"wheel_loader.glb")
# Camera and lighting stay in the editable studio file and out of the game mesh.
scene=bpy.context.scene
target=Vector((0,-.72,1.45))
bpy.ops.object.camera_add(location=(8.5,-7.4,5.15))
camera=bpy.context.object
camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
camera.data.type='ORTHO';camera.data.ortho_scale=9.6
scene.camera=camera
for position,power,size in [((3,-4,8),1300,6),((-4,-1,5),800,5),((1,5,7),1200,4)]:
    bpy.ops.object.light_add(type='AREA',location=position)
    lamp=bpy.context.object; lamp.data.energy=power; lamp.data.shape='DISK'; lamp.data.size=size
    lamp.rotation_euler=(target-lamp.location).to_track_quat('-Z','Y').to_euler()
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.015))
ground=bpy.context.object
ground.name="Studio ground (render only)"
ground.data.materials.append(v.material("Studio floor",(.16,.18,.19),0,.85))
ground.hide_set(True)
scene.world.color=(.25,.25,.25)
scene.render.engine='CYCLES';scene.cycles.samples=12;scene.cycles.use_denoising=True
scene.render.resolution_percentage=100
scene.render.resolution_x,scene.render.resolution_y=1000,670
scene.render.filepath="//../docs/wheel-loader.png"
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        view=area.spaces.active
        view.region_3d.view_rotation=camera.rotation_euler.to_quaternion()
        view.region_3d.view_location=target;view.region_3d.view_distance=10
        view.overlay.show_overlays=False;view.shading.color_type='MATERIAL'
bpy.ops.object.select_all(action='DESELECT')
root.select_set(True);bpy.context.view_layer.objects.active=root
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR)/"wheel_loader.blend"))
bpy.ops.render.render(write_still=True)
