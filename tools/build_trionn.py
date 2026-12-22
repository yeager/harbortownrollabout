"""Model the Claas-inspired Claars Trionn 530 combine."""
import math
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

from mathutils import Matrix, Vector
from mathutils.geometry import interpolate_bezier

sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v

ROOT = Path(__file__).resolve().parents[1]
bpy = v.bpy
v.clear_scene()
root = bpy.data.objects.new("Claars Trionn 530",None)
bpy.context.collection.objects.link(root)
green = v.material("Leaf green enamel",(.39,.58,.073),.22,.33)
ivory = v.material("Pale body panels",(.70,.73,.68),.22,.37)
red = v.material("Vermilion wheel enamel",(.66,.050,.025),.30,.36)
glass = v.material("Lightly tinted cab glazing",(.29,.50,.53),.0,.22)
next(node for node in glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.14


def box(name, at, size, material, bevel=.052, parent=root):
    return v.cube(name,at,size,material,min(bevel,min(size)*.36),parent)


def axle(name, at, radius, length, material, parent=root):
    return v.cylinder(name,at,radius,length,material,vertices=40,root=parent)


def wheel_pressings():
    """Bake two wheel sizes and reuse each mesh across the axle."""
    from build_camping_models import unwrap_body

    with TemporaryDirectory() as work:
        source = Path(work) / "wheel.obj"
        subprocess.run(["bob", "eval", "--scene", "--out", source,
                        ROOT / "tools/trionn_wheel.bob"], check=True)
        bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
    parts = {obj.name: obj for obj in bpy.context.selected_objects}
    assert parts.keys() == {"Rim", "Hub"}
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    wheels = {}
    for key, name, material in (("Rim", "Pressed red rim", red), ("Hub", "Steel hub", v.METAL)):
        part = parts[key]
        part.data.materials.append(material)
        unwrap_body(part)
        for radius in (.85, .58):
            mesh = part.data.copy()
            mesh.name = f"{name} {radius}"
            mesh.transform(Matrix.Scale(radius, 4))
            wheels.setdefault(radius, []).append((name, mesh))
        bpy.data.objects.remove(part, do_unlink=True)
    return wheels


def field_tire(radius, width, pivot):
    """Reuse a crowned casing and paired swept cleats on each axle."""
    from build_camping_models import unwrap_body

    name = f"Field tire {radius}"
    mesh = bpy.data.meshes.get(name)
    if mesh:
        tire = bpy.data.objects.new("Agricultural tire",mesh)
        bpy.context.collection.objects.link(tire)
        tire.parent = pivot
        return

    mesh = bpy.data.meshes.new(name)
    # Construct the tire in local axle coordinates. The outside edge of each
    # cleat wraps down around the shoulder rather than overhanging the wall.
    vertices, faces = [], []

    def point(x, angle, r):
        vertices.append((x*width, r*math.sin(angle), r*math.cos(angle)))

    def bridge(a,b,n):
        for i in range(n):
            j = (i+1)%n
            faces.append((a+i,a+j,b+j,b+i))

    profile = [(-.5,.57),(-.502,.73),(-.463,.863),(-.39,.939),
               (-.29,.98),(-.16,.997),(0,1)]
    profile += [(-x,r) for x,r in reversed(profile[:-1])]
    for k,(x,r) in enumerate(profile):
        for i in range(44):
            point(x,math.tau*i/44,r*radius)
        if k:
            bridge((k-1)*44,k*44,44)
    faces.append(tuple(reversed(range(44))))
    faces.append(tuple(range(len(vertices)-44,len(vertices))))
    casing = len(faces)
    for i in range(22):
        for side in (-1,1):
            start = len(vertices)
            for x, sweep, height, base in ((.018,0,.049,-.018),(.22,.103,.043,-.043),
                                           (.369,.168,.012,-.086),(.461,.188,-.047,-.136)):
                for offset, rise in ((-.043,base),(.043,base),(.031,height),(-.031,height)):
                    point(side*x, math.tau*i/22+sweep+offset+.031, radius+rise)
            for k in range(start,start+12,4):
                bridge(k,k+4,4)
            faces.append(tuple(reversed(range(start,start+4))))
            faces.append(tuple(range(start+12,start+16)))

    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    mesh.materials.append(v.RUBBER)
    tire = bpy.data.objects.new("Agricultural tire",mesh)
    bpy.context.collection.objects.link(tire)
    tire.parent = pivot
    for polygon in list(mesh.polygons)[:casing-2]:
        polygon.use_smooth = True
    unwrap_body(tire)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode="OBJECT")


def combine_body():
    """Import the Bob pressings at chassis coordinates and mirror the side parts."""
    from build_camping_models import unwrap_body

    dividers = {"Outer_crop_divider": red, "Crop_divider_green_crown": green,
                "Crop_divider_pale_nose": ivory}
    finishes = {
        **dividers, "Header_backboard": green, "Feeder_housing": green,
        "Feed_flight": v.METAL, "Reel_spider": red,
        "Chassis": v.DARK, "Threshing_housing": green, "Rear_hood": green,
        "Rear_service_door_seam": v.DARK, "Rear_service_door_inset": ivory,
        "Rear_service_door_lamp_pocket": v.DARK, "Rear_service_door_lenses": ivory,
        "Rear_straw_casing": green, "Rear_straw_throat": v.DARK,
        "Rear_straw_tray": v.METAL, "Rear_straw_cheek": green,
        "Rear_straw_inner_vane": v.METAL, "Rear_straw_middle_vane": v.METAL,
        "Rear_straw_outer_vane": v.METAL,
        "Hood_crown": ivory, "Grain_tank_rim": ivory, "Grain_tank_opening": v.RUBBER,
        "Grain_elevator": v.METAL,
        "Barley_load": v.material("Ripe barley",(.462,.225,.046),0,.87),
        "Leaf_panel": green, "Upper_side_cover": ivory, "Grille": v.DARK,
        "Front_arch": v.DARK, "Rear_arch": v.DARK,
        "Cab_floor": green, "Cab_front_lower_sill": v.DARK,
        "Cab_upper_windscreen_header": v.DARK, "Glazing_pillar": v.DARK,
        "Cab_panoramic_front_pane": glass, "Cab_fixed_side_pane": glass,
        "Cab_door_glass": glass, "Cab_door_frame": v.DARK,
        "Cab_roof": ivory, "Cab_visor": v.DARK,
    }
    with TemporaryDirectory() as work:
        source = Path(work) / "trionn.obj"
        subprocess.run(["bob", "eval", "--scene", "--out", source,
                        ROOT / "tools/trionn_body.bob"], check=True)
        bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
    parts = {obj.name: obj for obj in bpy.context.selected_objects}
    assert parts.keys() == finishes.keys()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for name, obj in parts.items():
        obj.parent = root
        obj.data.materials.append(finishes[name])
        obj.name = name.replace("_", " ")
        if name in dividers or name in {"Feed_flight", "Reel_spider"} or name.endswith(("_vane", "_cheek", "_lamp_pocket", "_lenses")) or name in {"Leaf_panel", "Upper_side_cover", "Grille", "Front_arch", "Rear_arch", "Glazing_pillar"}:
            bpy.context.view_layer.objects.active = obj
            mirror = obj.modifiers.new("Paired sides", "MIRROR")
            bpy.ops.object.modifier_apply(modifier=mirror.name)
        if name in {"Outer_crop_divider", "Crop_divider_green_crown"}:
            rim = obj.modifiers.new("Pressed divider edges", "BEVEL")
            rim.width = .012 if name == "Outer_crop_divider" else .006
            rim.segments = 2
            rim.angle_limit = math.radians(35)
            bpy.ops.object.modifier_apply(modifier=rim.name)
        unwrap_body(obj)
    # Scale the crop about the tank floor as its contents change.
    parts["Barley_load"].location = (0,.416,3.396)
    # The GLB is mounted facing back along the vehicle axis in Godot.
    # Blender +X is the player's left side when driving.
    hinge = bpy.data.objects.new("Cab access hinge",None)
    bpy.context.collection.objects.link(hinge)
    hinge.parent = root
    hinge.location = (1.114,-1.779,0)
    pull = box("Cab door latch",(1.121,-2.208,2.822),(.051,.049,.204),v.DARK,.014)
    for height in (2.401,3.319):
        v.cylinder("Cab door hinge",(1.114,-1.779,height),.038,.106,v.DARK,
                   axis_x=False,vertices=12,root=root)
    for part in (parts["Cab_door_frame"],parts["Cab_door_glass"],pull):
        part.parent = hinge
        part.location -= hinge.location
    return [parts[key] for key in (*dividers, "Header_backboard", "Feed_flight")], parts["Reel_spider"]


def cooling_screen():
    steel = v.material("Cooling screen graphite rim", (.065,.074,.068),.46,.42)
    mesh = v.material("Cooling screen perforated steel", (.223,.246,.226),.40,.53)
    y,z = 2.236,2.945
    box("Cooling service panel seal",(1.616,y,z),(.040,1.023,.565),v.DARK,.062)
    box("Cooling service panel",(1.646,y,z),(.039,.993,.534),ivory,.054)
    axle("Cooling screen recessed backing",(1.677,y+.157,z),.233,.041,v.DARK)
    bpy.ops.mesh.primitive_torus_add(major_segments=48,minor_segments=10,
        major_radius=.225,minor_radius=.017,location=(1.711,y+.157,z),
        rotation=(0,math.pi/2,0))
    rim = bpy.context.object
    rim.name = "Cooling screen rolled perimeter"
    rim.parent = root
    rim.data.materials.append(steel)
    for face in rim.data.polygons:
        face.use_smooth = True
    for index in range(-9,10):
        offset = index*.023
        length = 2*math.sqrt(.223**2-offset**2)
        box("Cooling screen horizontal mesh bar",(1.707,y+.157,z+offset),
            (.010,length,.006),mesh,0)
        box("Cooling screen vertical mesh bar",(1.712,y+.157+offset,z),
            (.009,.006,length),mesh,0)
    axle("Cooling screen centre hub",(1.722,y+.157,z),.037,.033,steel)
    for offset in (-.175,.175):
        box("Cooling service hinge bracket",(1.663,y-.48,z+offset),
            (.058,.076,.059),steel,.009)
        v.cylinder("Cooling service hinge pin",(1.694,y-.492,z+offset),
                           .021,.072,steel,axis_x=False,vertices=16,root=root)
    box("Cooling service latch",(1.673,y-.254,z-.012),(.030,.077,.102),steel,.011)
    box("Cooling service latch grip",(1.695,y-.254,z+.004),(.025,.050,.038),v.DARK,.008)


def operator_cab():
    from mathutils import Vector
    from build_camping_models import unwrap_body

    upholstery = v.material("Cab graphite woven upholstery",(.115,.128,.126),0,.88)
    display = v.material("Cab display soft blue",(.162,.330,.388),.04,.36)
    box("Cab rear interior bulkhead",(0,-1.704,2.882),(2.208,.055,1.462),v.DARK,.018)
    for side in (-1,1):
        box("Cab rear window jamb",(side*1.055,-1.729,2.884),
            (.104,.078,1.330),v.DARK,.018)
    for x,width in ((0,.565),(-.705,.412)):
        box("Cab seat pedestal",(x,-1.951,2.317),(width*.81,.360,.255),v.DARK,.042)
        box("Cab seat cushion",(x,-1.974,2.477),(width,.398,.125),upholstery,.042)
        box("Cab seat cushion insert",(x,-1.972,2.538),(width*.72,.270,.022),v.RUBBER,.009)
        back = box("Cab seat backrest",(x,-1.803,2.757),
                   (width*.91,.118,.461),upholstery,.047)
        back.rotation_euler.x = -.105
    box("Cab driver headrest",(0,-1.788,3.036),(.287,.108,.122),upholstery,.034)
    box("Cab armrest pedestal",(.541,-1.906,2.403),(.137,.287,.436),v.DARK,.026)
    box("Cab armrest switch panel",(.503,-1.926,2.668),(.300,.413,.157),v.DARK,.036)
    for x in (.438,.514,.590):
        box("Cab armrest pushbutton",(x,-1.932,2.749),(.039,.030,.018),ivory,.006)
    box("Cab multifunction joystick stem",(.566,-2.058,2.777),(.055,.059,.172),v.DARK,.012)
    box("Cab multifunction joystick grip",(.566,-2.058,2.868),(.107,.084,.085),v.RUBBER,.023)
    box("Cab joystick thumb button",(.578,-2.104,2.882),(.029,.012,.029),red,.005)
    box("Cab monitor bracket",(.825,-2.222,2.645),(.055,.102,.382),v.DARK,.013)
    box("Cab monitor case",(.812,-2.242,2.900),(.270,.101,.207),v.DARK,.020)
    box("Cab monitor display",(.812,-2.188,2.901),(.227,.011,.158),display,.009)
    box("Cab steering column base",(0,-2.349,2.342),(.151,.181,.330),v.DARK,.020)
    hub = Vector((0,-2.239,2.682))
    column_start = Vector((0,-2.340,2.470))
    shaft = hub-column_start
    column = v.cylinder("Cab steering shaft",column_start+shaft*.5,.030,
                        shaft.length,v.DARK,axis_x=False,vertices=24,root=root)
    column.rotation_euler = shaft.to_track_quat("Z","Y").to_euler()
    vertical = Vector((0,-.441,.897))
    rim_points = [hub+Vector((.162*math.cos(angle),0,0))+vertical*.162*math.sin(angle)
                  for angle in (step*math.tau/32 for step in range(32))]
    v.pipe("Cab steering wheel rim",rim_points,.016,v.RUBBER,root,closed=True)
    rim = bpy.data.objects["Cab steering wheel rim"]
    bpy.ops.object.select_all(action="DESELECT")
    rim.select_set(True)
    bpy.context.view_layer.objects.active = rim
    bpy.ops.object.convert(target="MESH")
    unwrap_body(bpy.context.object)
    box("Cab steering wheel hub",hub,(.083,.049,.090),v.DARK,.017)
    for index in range(3):
        angle = math.tau*index/3
        tip = Vector((math.cos(angle),0,0))+vertical*math.sin(angle)
        spoke = box("Cab steering wheel spoke",hub+tip*.078,(.027,.023,.155),v.DARK,.007)
        spoke.rotation_euler = tip.to_track_quat("Z","Y").to_euler()
    for x in (-.123,.133):
        pedal = box("Cab brake pedal",(x,-2.342,2.224),(.101,.086,.036),v.RUBBER,.009)
        pedal.rotation_euler.x = -.25


header_parts, reel_spider = combine_body()
wheels = wheel_pressings()
# Tie the reduced-width frame to both hub centres, behind the tire sidewalls.
for y, height in ((-1.11, .885), (1.99, .615)):
    v.cylinder("Chassis axle", (0, y, height), .146, 2.40, v.DARK,
               vertices=12, bevel_segments=1, root=root)
box("Rear service door latch",(0,3.326,2.72),(.13,.027,.05),v.METAL,0)
for side in (-1, 1):
    box("Rear chopper warning reflector",(side*1.36,3.160,2.253),(.152,.028,.105),red,0)
# The model designation identifies the broad green side cover from either side.
def side_marking(name, word, side, x, start_y, z, size, material):
    curve = bpy.data.curves.new(name, "FONT")
    curve.body = word
    curve.size = size
    curve.offset = .004
    curve.shear = .14
    curve.extrude = 0
    curve.resolution_u = 3
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    obj.location = (side*x, start_y, z)
    obj.rotation_euler = Matrix(((0, 0, side), (side, 0, 0), (0, 1, 0))).to_euler()
    obj.data.materials.append(material)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")
    from build_camping_models import unwrap_body
    unwrap_body(obj)

for side in (-1, 1):
    side_marking("Combine side maker", "CLAARS", side, 1.6167,
                 .17 if side < 0 else -1.02, 2.71, .31, red)
    side_marking("Combine side designation", "TRIONN 530", side, 1.5717,
                 2.63 if side < 0 else 1.03, 2.23, .265, v.DARK)
def hopper_wings():
    """Fold the side extensions up above the lower end sheets and corner gussets."""
    from build_camping_models import unwrap_body

    steel = v.material("Grain tank guard steel",(.19,.22,.20),.38,.50)
    # Follow the octagonal lip counterclockwise, with a higher crest aft.
    foot = [(1.19,-.963,3.55),(1.423,-.766,3.55),
            (1.423,1.67,3.55),(1.19,1.857,3.55)]
    crest = [(1.109,-.948,3.745),(1.678,-.486,3.953),
             (1.8031,1.421,4.1835),(1.134,2.118,3.731)]
    def perimeter(points):
        return [Vector(p) for p in points + [(-x,y,z) for x,y,z in reversed(points)]]

    bottom, top = perimeter(foot), perimeter(crest)
    vertices = []
    for fraction, inset in ((0,0),(.93,0),(.95,-.014),(1,-.014),(1,.042),(0,.042)):
        for start, end in zip(bottom, top):
            point = start.lerp(end, fraction)
            point.x -= math.copysign(1,point.x)*inset
            point.y -= math.copysign(1,point.y)*inset
            vertices.append(point)
    faces, finishes = [], []

    def face(indices, dark=False):
        faces.append(indices)
        finishes.append(int(dark))

    def band(start, end, count, dark=False):
        for k in range(count):
            n = (k+1)%count
            face((start+k,start+n,end+n,end+k),dark)

    def pressed_panel(corners, side):
        # Recess the frame around each stamping, retaining the shared perimeter.
        a,b,c,d = [vertices[k] for k in corners]
        previous = corners
        for margin, depth in ((.018,0),(.052,.031)):
            current = []
            for u,h in ((margin,margin*1.6),(1-margin,margin*1.6),
                        (1-margin,1-margin*1.6),(margin,1-margin*1.6)):
                point = a.lerp(b,u).lerp(d.lerp(c,u),h)
                point.x += side*depth
                current.append(len(vertices))
                vertices.append(point)
            for k in range(4):
                n = (k+1)%4
                face((previous[k],previous[n],current[n],current[k]))
            previous = current
        face(current)

    for ring in range(6):
        for i in range(8):
            j = (i+1)%8
            a, b = 8*ring, 8*((ring+1)%6)
            face((a+i,a+j,b+j,b+i),i%2 == 0 or ring == 4)

    # Divide each side sheet across its full thickness for continuous edges.
    for i,side in ((1,1),(5,-1)):
        middle = len(vertices)
        for ring in range(6):
            k = 8*ring+i
            # A raised centre fold takes the sharp ramp out of the side
            # profile. Use the same break on the back of the sheet.
            point = vertices[k].lerp(vertices[k+1],.5)
            if ring not in (0,5):
                point.z += .074
                point.x += side*.031
            vertices.append(point)
        for ring in range(6):
            index = 8*ring+i
            a,b,c,d = faces[index]
            m,n = middle+ring,middle+(ring+1)%6
            if ring == 0:
                # Replace the original quad with two framed pressings.
                faces[index] = None
                pressed_panel((a,m,n,d),side)
                pressed_panel((m,b,c,n),side)
            else:
                faces[index] = (a,m,n,d)
                face((m,b,c,n),ring == 4)
        # Horizontal steel hinge knuckles along the foot of the open wing.
        for center in (-.43,1.33):
            start = len(vertices)
            for y in (center-.135,center+.135):
                for k in range(8):
                    angle = math.tau*k/8
                    vertices.append((side*1.449+.046*math.cos(angle),y,
                                     3.594-.046*math.sin(angle)))
            band(start,start+8,8,True)
            face(tuple(reversed(range(start,start+8))),True)
            face(tuple(range(start+8,start+16)),True)

    for index in (5,1):
        del faces[index], finishes[index]
    mesh = bpy.data.meshes.new("Open grain tank sheets")
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    mesh.materials.append(ivory)
    mesh.materials.append(steel)
    for face in mesh.polygons:
        face.material_index = finishes[face.index]
    wings = bpy.data.objects.new("Grain tank guard assembly",mesh)
    bpy.context.collection.objects.link(wings)
    wings.parent = root
    unwrap_body(wings)


hopper_wings()
operator_cab()
for side in (-1,1):
    arm = box("Cab mirror arm",(side*1.235,-2.548,3.354),(.388,.045,.045),v.DARK,.012)
    arm.rotation_euler.z = -side*.592
    box("Cab mirror housing",(side*1.426,-2.671,3.31),(.13,.21,.34),v.DARK,.045)
    box("Cab mirror glass",(side*1.426,-2.778,3.31),(.105,.012,.27),v.METAL,.006)
    # Service hardware sits below the stowed auger and follows the pale pressing.
    for height in (2.59, 2.14):
        box("Side service door seam",(side*1.618,-.47,height),(.012,1.52,.012),v.DARK,0)
    for door_y in (-1.23,.29):
        box("Side service door jamb",(side*1.618,door_y,2.365),(.012,.012,.45),v.DARK,0)
    box("Service latch",(side*1.636,.12,2.40),(.04,.115,.056),v.METAL,0)
    # Inclined inlet with horizontal slats. Leave the right-hand screen exposed.
    for index in range(5):
        start = 1.31 - index*.078
        end = 2.59 if side < 0 else 1.69
        box("Side cooling slot",(side*1.611,(start+end)/2,2.72+index*.112),
            (.017,end-start,.026),v.METAL,0)
    for index in range(3):
        y = (-2.790,-2.761,-2.704)[index]
        lamp = box("Cab LED work lamp",(side*(.35+.30*index),y,3.654),(.182,.08,.105),v.HEADLAMP)
        lamp.rotation_euler.z = side*(.075,.141,.286)[index]
    for y,radius,width,x in ((-1.11,.85,.66,1.40),(1.99,.58,.40,1.26)):
        pivot=bpy.data.objects.new("Rolling wheel",None)
        bpy.context.collection.objects.link(pivot)
        pivot.parent=root
        field_tire(radius, width, pivot)
        for name, mesh in wheels[radius]:
            part = bpy.data.objects.new(name, mesh)
            bpy.context.collection.objects.link(part)
            part.parent = pivot
            part.location.x = side * width / 2
            part.rotation_euler.y = side * math.pi / 2
        pivot.location=(side*x,y,radius+.035)

cooling_screen()

# Cab access sits forward of the leading edge of the front tire.
ladder_steel = v.material("Painted access ladder steel",(.089,.112,.100),.36,.41)
tread_steel = v.material("Pressed ladder tread steel",(.25,.275,.25),.42,.49)
ladder_y = -2.265
for index in range(6):
    rise = index / 5
    x = 1.60 - .25*rise
    z = .48 + 1.33*rise
    box("Cab ladder pressed tread",(x,ladder_y,z),(.23,.365,.060),tread_steel,.008)
    for offset in (-.11,0,.11):
        v.cube("Cab ladder traction ridge",(x,ladder_y+offset,z+.036),
            (.178,.019,.016),ladder_steel,.004,root,bevel_segments=1)
box("Cab ladder landing platform",(1.335,-2.118,2.035),(.574,.836,.078),
    tread_steel,.015)
for y in (-2.464,-2.066):
    rail = box("Cab ladder side stringer",(1.475,y,1.235),(.068,.063,1.58),
               ladder_steel,.012)
    rail.rotation_euler.y = -math.atan2(.28,1.55)
# Return the two handholds down the sides, leaving the top step open.
for y in (-2.495,-1.749):
    box("Cab ladder platform handrail post",(1.564,y,2.425),(.056,.056,.782),
        ladder_steel,.014)
    box("Cab ladder platform top handrail",(1.422,y,2.8),(.328,.057,.058),
        ladder_steel,.015)
    box("Cab ladder inner return",(1.284,y,2.416),(.047,.048,.781),ladder_steel,.012)
box("Cab ladder platform chassis bracket",(1.19,-1.868,1.99),(.246,.15,.13),
    ladder_steel,.016)
# A compact emergency extinguisher is carried beside the right cab door.
box("Cab extinguisher cradle",(-1.335,-1.87,2.025),(.10,.37,.38),v.DARK,.012)
bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=.084, depth=.31,
    location=(-1.41,-1.87,2.04))
extinguisher = bpy.context.object
extinguisher.name = "Cab fire extinguisher"
extinguisher.parent = root
extinguisher.data.materials.append(red)
box("Cab extinguisher valve",(-1.41,-1.87,2.218),(.10,.078,.045),v.DARK,.008)
box("Cab extinguisher handle",(-1.41,-1.87,2.242),(.13,.027,.023),v.DARK,.005)

header=bpy.data.objects.new("Header",None)
bpy.context.collection.objects.link(header)
header.parent=root
box("Header cutting deck",(0,-3.49,.51),(5.69,.95,.12),green,.038,header)
axle("Crop feed auger",(0,-3.195,.727),.093,5.607,v.METAL,header)
for part in header_parts:
    part.parent = header
reel=bpy.data.objects.new("Reel rotation pivot",None)
bpy.context.collection.objects.link(reel)
reel.parent=header
reel_spider.parent = reel
axle("Reel spindle",(0,0,0),.049,5.79,v.DARK,reel)
for angle_index in range(6):
    angle=angle_index*math.tau/6
    y=.349*math.sin(angle)
    z=.349*math.cos(angle)
    axle("Reel tine bar",(0,y,z),.021,5.52,v.DARK,reel)
    for index in range(15):
        tine=box("Reel tine",(-2.61+index*.373,y-.069*math.sin(angle),z-.069*math.cos(angle)),
                 (.024,.022,.149),v.DARK,.005,reel)
        tine.rotation_euler.x=-angle
reel.location=(0,-3.63,1.04)
for side in (-1,1):
    support=box("Reel bearing support",(side*2.835,-3.214,1.106),
                (.089,.915,.137),red,.023,header)
    support.rotation_euler.x=.153
    axle("Reel bearing carrier",(side*2.852,-3.63,1.04),.114,.112,v.DARK,header)
    axle("Reel bearing cap",(side*2.914,-3.63,1.04),.083,.034,v.METAL,header)
axle("Reel hydraulic drive motor",(2.970,-3.63,1.04),.091,.122,v.DARK,header)
axle("Reel motor end cover",(3.033,-3.63,1.04),.072,.020,v.METAL,header)
for index in range(4):
    angle=index*math.tau/4+math.pi/4
    axle("Reel motor cover bolt",(3.046,-3.63+.054*math.sin(angle),1.04+.054*math.cos(angle)),
         .011,.012,v.DARK,header)

# Fixed pressure and return lines stay outboard of the rotating reel.
coupler = v.material("Reel hose plated fittings", (.43, .47, .44), .63, .34)
box("Reel hose mounting bracket", (2.927, -3.085, 1.174),
    (.203, .098, .031), v.DARK, .010, header)
box("Reel hose connection block", (3.006, -3.085, 1.217),
    (.069, .103, .077), coupler, .010, header)
for suffix, dx, dy in (("pressure", -.019, -.027), ("return", .019, .027)):
    start = Vector((2.972 + dx, -3.63 + dy, 1.182))
    end = Vector((3.006 + dx, -3.085 + dy, 1.263))
    v.cylinder("Reel hose motor fitting " + suffix, start - Vector((0, 0, .032)),
               .017, .080, coupler, axis_x=False, vertices=12, root=header)
    v.cylinder("Reel hose block fitting " + suffix, end - Vector((0, 0, .018)),
               .015, .048, coupler, axis_x=False, vertices=12, root=header)
    points = interpolate_bezier(start, start + Vector((.035, .01, .23)),
                                end + Vector((.044, -.06, .20)), end, 22)
    name = "Reel hydraulic hose " + suffix
    v.pipe(name, points, .012, v.RUBBER, header)
    hose = bpy.data.objects[name]
    bpy.ops.object.select_all(action="DESELECT")
    hose.select_set(True)
    bpy.context.view_layer.objects.active = hose
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.00005)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.018)
    bpy.ops.object.mode_set(mode="OBJECT")

for index in range(41):
    box("Sickle section",(-2.73+index*.136,-3.999,.464),(.094,.144,.034),v.METAL,.006,header)
# The stowed tube runs clear of the upper side cover.
auger_x, auger_z = -1.77, 3.08
for name, y, radius, length, finish in (
    ("Discharge tube", .64, .109, 3.98, ivory),
    ("Discharge front collar", -1.21, .134, .111, v.DARK),
    ("Discharge mid collar", 1.33, .124, .085, v.DARK),
    ("Discharge outlet collar", 2.56, .139, .144, v.DARK),
):
    piece = v.cylinder(name,(auger_x,y,auger_z),radius,length,finish,
                       axis_x=False,vertices=32,root=root)
    piece.rotation_euler.x = math.pi/2
box("Discharge grain tank bracket",(-1.56,-1.23,3.07),(.38,.31,.23),green,.04)
box("Discharge rear cradle bracket",(-1.56,1.33,2.947),(.40,.16,.13),green,.024)
axle("Discharge pivot end cap",(-1.855,-1.23,3.08),.085,.06,v.METAL)

# Four rings define the outside and inside of a tapered rubber chute.
vertices = []
for width, depth, y, z in (
    (.152,.145,2.65,3.151), (.115,.104,2.715,2.825),
    (.091,.080,2.715,2.825), (.127,.118,2.65,3.151),
):
    vertices.extend((auger_x+sx*width,y+sy*depth,z)
                    for sx,sy in ((-1,-1),(1,-1),(1,1),(-1,1)))
faces = []
for ring in range(4):
    lower = ring*4
    upper = ((ring+1)%4)*4
    for corner in range(4):
        next_corner = (corner+1)%4
        faces.append((lower+corner,upper+corner,upper+next_corner,lower+next_corner))
mesh = bpy.data.meshes.new("Discharge chute")
mesh.from_pydata(vertices,[],faces)
mesh.update()
chute = bpy.data.objects.new("Discharge rubber chute",mesh)
bpy.context.collection.objects.link(chute)
chute.parent = root
mesh.materials.append(v.RUBBER)
bevel = chute.modifiers.new("Molded edges","BEVEL")
bevel.width = .004
bevel.segments = 2
bpy.context.view_layer.objects.active = chute
bpy.ops.object.modifier_apply(modifier=bevel.name)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.02)
bpy.ops.object.mode_set(mode="OBJECT")
for side in (-1,1):
    axle("Discharge chute hinge pin",(auger_x+side*.151,2.65,3.077),.031,.034,v.METAL)
# The auger folds along the body and swings out over the left side to unload.
# Keep its hinge at the front collar so all moving pieces share one transform.
auger_pivot = bpy.data.objects.new("Discharge auger pivot", None)
bpy.context.collection.objects.link(auger_pivot)
auger_pivot.parent = root
auger_pivot.location = (auger_x, -1.23, auger_z)
for part in tuple(bpy.data.objects):
    if part.name.startswith(("Discharge tube", "Discharge front collar",
                             "Discharge mid collar", "Discharge outlet collar",
                             "Discharge rubber chute", "Discharge chute hinge pin")):
        world_position = part.matrix_world.translation.copy()
        part.parent = auger_pivot
        part.matrix_parent_inverse = Matrix.Identity(4)
        part.location = world_position - auger_pivot.location
# Keep new details in a few shared mesh objects to limit draw overhead.
for prefix, group_name in (("Cab ladder traction ridge", "Cab ladder traction ridges"), ("Cab LED work lamp", "Cab LED work lamps"), ("Side service door", "Service door seams"), ("Service latch", "Service latches"), ("Side cooling slot", "Service vent bank"), ("Chassis", "Chassis"), ("Cab extinguisher", "Cab extinguisher fittings"), ("Rear service door", "Rear service door assembly"), ("Rear straw", "Rear straw chopper assembly"), ("Rear chopper", "Rear chopper reflectors")):
    objects = [obj for obj in bpy.data.objects if obj.type == "MESH" and obj.name.startswith(prefix)]
    if len(objects) > 1:
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objects[0]
        bpy.ops.object.join()
        objects[0].name = group_name
        if group_name == "Cab ladder traction ridges":
            from build_camping_models import unwrap_body
            unwrap_body(objects[0])
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/trionn_530.blend"))
v.export_vehicle(root,"trionn_530.glb")
