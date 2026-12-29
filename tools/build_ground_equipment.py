"""Build the ride-on mower and detachable tractor blade in metres."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)

def finish(name, rgb, metallic=0, roughness=.55):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*rgb, 1)
    mat.use_nodes = True
    shader = next(n for n in mat.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    for key, value in [('Base Color', mat.diffuse_color), ('Metallic', metallic), ('Roughness', roughness)]:
        shader.inputs[key].default_value = value
    return mat

paint = finish("Tangerine enamel", (.92,.135,.009), .32,.29)
rubber = finish("Tyre rubber", (.019,.022,.024), 0,.92)
steel = finish("Galvanised steel", (.42,.45,.46), .73,.32)
frame = finish("Graphite steel", (.068,.078,.085), .52,.47)
seat = finish("Seat vinyl", (.038,.044,.048), 0,.63)

def part(name, mat, size=None, bevel=0):
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    if size:
        obj.dimensions = size
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        mod = obj.modifiers.new("Rolled edges", 'BEVEL')
        mod.width, mod.segments = bevel, 4
        obj.modifiers.new("Face normals", 'WEIGHTED_NORMAL')
    return obj

def box(name, loc, size, mat, bevel=.025):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    return part(name,mat,size,bevel)

def disc(name,loc,radius,depth,mat,axis=(0,0,1),*,segments=40):
    bpy.ops.mesh.primitive_cylinder_add(vertices=segments,radius=radius,depth=depth,location=loc)
    obj = part(name,mat,bevel=min(.012,depth*.15,radius*.25))
    obj.rotation_euler = Vector(axis).to_track_quat('Z','Y').to_euler()
    return obj

def rod(name,a,b,r,mat):
    a,b = Vector(a),Vector(b)
    return disc(name,(a+b)/2,r,(a-b).length,mat,b-a)

def mower_guard(side):
    # Longitudinal stations give the pressed guard a narrow nose and a rear flare.
    # Each row specifies distance, inner edge, outer edge and crown height.
    stations = [
        (-.274, .281, .399, .531), (-.259, .266, .423, .549),
        (-.196, .252, .457, .575), (-.084, .249, .471, .593),
        (.094, .243, .474, .604), (.243, .229, .482, .625),
        (.355, .218, .506, .642), (.476, .219, .526, .635),
        (.582, .245, .531, .614), (.673, .299, .525, .581),
        (.737, .376, .509, .535), (.747, .398, .494, .521),
    ]
    section = [(0, -.048), (0, -.017), (.055, -.006), (.24, 0),
               (.78, -.003), (.94, -.014), (1, -.036), (1, -.067),
               (.96, -.074), (.90, -.070), (.85, -.042), (.15, -.038)]
    vertices = [(side * (inner + (outer-inner)*u), y, z+dz)
                for y, inner, outer, z in stations for u, dz in section]
    width = len(section)
    faces = []
    for row in range(len(stations)-1):
        for col in range(width):
            a = row*width + col
            b = row*width + (col+1)%width
            faces.append((a, b, b+width, a+width))
    faces.extend([tuple(reversed(range(width))), tuple(range(len(vertices)-width, len(vertices)))])
    mesh = bpy.data.meshes.new("Rolled mower guard")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(paint)
    obj = bpy.data.objects.new("Wheel arch", mesh)
    bpy.context.collection.objects.link(obj)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")
    for face in mesh.polygons:
        face.use_smooth = len(face.vertices) == 4


def mower_tire(x,y):
    # A closed tire section with radiused shoulders and a shallow centre channel.
    profile = [
        (-.078,.131,0), (-.080,.166,0), (-.079,.193,0), (-.073,.210,.15),
        (-.062,.224,.68), (-.047,.225,1), (-.026,.225,1), (-.013,.227,.40),
        (-.008,.224,0), (.008,.224,0), (.013,.227,.40),
        (.026,.225,1), (.047,.225,1), (.062,.224,.68),
        (.073,.210,.15), (.079,.193,0), (.080,.166,0), (.078,.131,0),
    ]
    blocks = 24
    # Unequal angular intervals leave a broad lug face and a narrow drain groove.
    offsets = (0,.39,.49,.82,.92)
    height = (1,1,0,0,1)
    steps = blocks * len(offsets)
    vertices, faces = [], []
    for axle,radius,depth in profile:
        sweep = (abs(axle)-.026)*2.1 if depth else 0
        for index in range(steps):
            block,point = divmod(index,len(offsets))
            angle = math.tau*(block+offsets[point])/blocks + sweep
            tread_radius = radius + .015*depth*height[point]
            vertices.append((axle,tread_radius*math.cos(angle),tread_radius*math.sin(angle)))
    for ring in range(len(profile)):
        next_ring = (ring+1)%len(profile)
        for step in range(steps):
            following = (step+1)%steps
            faces.append((ring*steps+step,ring*steps+following,
                          next_ring*steps+following,next_ring*steps+step))
    mesh = bpy.data.meshes.new("Chevron turf tire")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(rubber)
    uv = mesh.uv_layers.new(name="Tread and sidewall UV")
    for face in mesh.polygons:
        ring,step = divmod(face.index,steps)
        face.use_smooth = True
        for loop,(u,v) in zip(face.loop_indices,(
                (step,ring),(step+1,ring),(step+1,ring+1),(step,ring+1))):
            uv.data[loop].uv = (.02+.96*u/steps,.02+.96*v/len(profile))
    tire = bpy.data.objects.new("All terrain tire",mesh)
    bpy.context.collection.objects.link(tire)
    tire.location = (x,y,.24)


def export(name):
    bpy.ops.export_scene.gltf(filepath=str(ROOT/'vehicles'/(name+'.glb')), export_format='GLB', export_apply=True)

box("Ladder frame",(0,.02,.36),(.61,1.52,.18),frame)
bonnet_coat = finish("Bonnet orange enamel", (.86,.120,.009), .04,.34)
service_cover = finish("Bonnet satin service cover", (.87,.128,.012), .04,.46)
vent_polymer = finish("Bonnet vent graphite polymer", (.035,.041,.045), 0,.72)
box("Engine bonnet",(0,.64,.64),(.83,.64,.44),bonnet_coat,.14)
box("Bonnet lid seam",(0,.685,.861),(.622,.433,.031),rubber,.010)
box("Bonnet lid",(0,.685,.881),(.598,.409,.035),service_cover,.012)
for x in (-.204,.204):
    # The raised saddle ties the fixed hinge half into the rolled bonnet shell.
    box("Bonnet hinge saddle",(x,.488,.856),(.108,.065,.060),frame,.009)
    box("Bonnet hinge fixed leaf",(x,.485,.883),(.095,.052,.017),frame,.005)
    box("Bonnet hinge moving leaf",(x,.533,.891),(.081,.047,.021),frame,.006)
    for offset in (-.033,.033):
        disc("Bonnet hinge outer barrel",(x+offset,.507,.899),.015,.026,frame,(1,0,0),segments=20)
        disc("Bonnet hinge saddle fastener",(x+offset,.480,.893),.006,.006,steel,segments=12)
        disc("Bonnet hinge lid fastener",(x+offset,.544,.904),.006,.006,steel,segments=12)
    disc("Bonnet hinge centre barrel",(x,.507,.899),.016,.031,frame,(1,0,0),segments=20)
    disc("Bonnet hinge pin",(x,.507,.899),.008,.104,steel,(1,0,0),segments=16)
    box("Bonnet vent recess",(x,.695,.899),(.098,.242,.012),frame,.004)
    for y in (.608,.65,.692,.734,.776):
        slat = box("Bonnet vent louvre",(x,y,.906),(.084,.025,.010),vent_polymer,.003)
        slat.rotation_euler.x = -.35
box("Bonnet latch recess",(0,.858,.899),(.113,.055,.016),rubber,.005)
box("Bonnet latch grip",(0,.857,.911),(.084,.025,.021),frame,.006)
box("Cooling grille surround",(0,.949,.626),(.591,.036,.253),frame,.012)
box("Recessed cooling grille",(0,.969,.626),(.541,.014,.219),rubber,.005)
for n in range(7):
    box("Cooling louvre",(0,.979,.533+n*.031),(.512,.020,.013),frame,.004)
box("Drawbar crossmember",(0,.778,.311),(.50,.114,.101),frame,.016)
box("Drawbar mounting flange",(0,.852,.306),(.243,.051,.116),frame,.012)
for x in (-.092,.092):
    disc("Drawbar mounting bolt",(x,.881,.315),.016,.016,steel,(0,1,0))
drawbar = box("Drawbar tongue",(0,.937,.262),(.129,.205,.034),steel,.016)
bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=.024,depth=.12,
    location=(0,.985,.262))
pin_hole = bpy.context.object
cut = drawbar.modifiers.new("Hitch pin opening", "BOOLEAN")
cut.object = pin_hole
cut.operation = 'DIFFERENCE'
bpy.context.view_layer.objects.active = drawbar
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(pin_hole, do_unlink=True)

# The exhaust exits below the rear grille, with the rolled rim open.
box("Exhaust silencer",(.307,.807,.439),(.127,.226,.110),frame,.027)
box("Exhaust heat shield",(.307,.938,.467),(.145,.052,.097),steel,.017)
for x in (.268,.346):
    disc("Heat shield fastener",(x,.967,.487),.009,.010,frame,(0,1,0))
exhaust_profile = [(.913,.028),(.997,.031),(1.018,.030),
                   (1.025,.024),(1.016,.019),(.921,.019)]
segments = 32
vertices = [(.307+radius*math.cos(angle), y, .429+radius*math.sin(angle))
            for y, radius in exhaust_profile
            for angle in (step*math.tau/segments for step in range(segments))]
faces = []
for ring in range(len(exhaust_profile)):
    following = (ring+1) % len(exhaust_profile)
    for step in range(segments):
        next_step = (step+1) % segments
        faces.append((ring*segments+step, following*segments+step,
                      following*segments+next_step, ring*segments+next_step))
exhaust_mesh = bpy.data.meshes.new("Rolled exhaust outlet")
exhaust_mesh.from_pydata(vertices, [], faces)
exhaust_mesh.update()
exhaust_mesh.materials.append(steel)
exhaust_mesh.materials.append(frame)
for face in exhaust_mesh.polygons:
    face.use_smooth = True
    if face.index >= 4*segments:
        face.material_index = 1
bpy.context.collection.objects.link(bpy.data.objects.new("Exhaust outlet", exhaust_mesh))
lamp_glass = finish("Mower headlight glass",(.72,.82,.83),.16,.24)
amber_glass = finish("Mower indicator glass",(.76,.27,.019),.08,.30)
rear_glass = finish("Tail lamp mower glass",(.59,.019,.015),.12,.28)
reverse_glass = finish("Reverse lamp mower glass",(.69,.76,.77),.10,.26)
for side in (-1,1):
    x = side*.287
    box("Mower rear lamp housing",(x-side*.019,.934,.778),(.194,.062,.080),frame,.015)
    box("Mower rear lamp lens",(x+side*.019,.968,.778),(.103,.016,.056),rear_glass,.005)
    box("Reversing lens",(x-side*.059,.968,.778),(.046,.016,.056),reverse_glass,.006)
    box("Mower corner lamp housing",(x,.948,.707),(.073,.043,.044),frame,.008)
    box("Rear indicator lens",(x,.973,.707),(.053,.014,.029),amber_glass,.006)
for side in (-1,1):
    x = side*.46
    box("Mower front lamp bracket",(x,-1.302,.195),(.151,.087,.093),frame,.012)
    box("Mower headlight lens",(x-side*.032,-1.349,.213),(.064,.017,.037),lamp_glass,.006)
    box("Front amber indicator",(x+side*.043,-1.349,.213),(.049,.017,.037),amber_glass,.006)
for side in (-1,1):
    mower_guard(side)
    box("Footboard",(side*.212,-.39,.39),(.22,.58,.12),frame,.014)
    box("Footboard tread plate",(side*.175,-.302,.458),(.228,.465,.020),rubber,.007)
    for row in range(7):
        box("Footboard grip rib",(side*.175,-.494+row*.062,.471),
            (.183,.026,.012),frame,.005)
    for y in (-.501,-.109):
        disc("Footboard recessed fastener",(side*.282,y,.472),.012,.008,steel)
        box("Footboard carrier",(side*.236,y,.329),(.168,.069,.042),frame,.009)
    for y in (-.43,.58):
        x=side*.43
        mower_tire(x,y)
        disc("Alloy wheel",(x+side*.08,y,.24),.142,.036,steel,(1,0,0))
        bpy.ops.mesh.primitive_torus_add(major_segments=48, minor_segments=12,
            location=(x+side*.100,y,.24), rotation=(0,math.pi/2,0),
            major_radius=.128, minor_radius=.010)
        part("Alloy wheel rolled lip",steel)
        disc("Wheel hub",(x+side*.107,y,.24),.061,.028,frame,(1,0,0))
        disc("Wheel hub cap",(x+side*.124,y,.24),.042,.016,steel,(1,0,0))
        for stud in range(4):
            angle = math.tau*stud/4 + math.pi/4
            center_y, center_z = y+.089*math.cos(angle), .24+.089*math.sin(angle)
            disc("Wheel bolt washer",(x+side*.101,center_y,center_z),.018,.009,frame,(1,0,0))
            bpy.ops.mesh.primitive_cylinder_add(vertices=6, radius=.012, depth=.014,
                location=(x+side*.111,center_y,center_z), rotation=(0,math.pi/2,0))
            part("Wheel bolt",steel,bevel=.002)
box("Seat pedestal",(0,.188,.507),(.279,.326,.128),frame,.023)
for x in (-.109,.109):
    box("Seat mounting rail",(x,.177,.589),(.045,.330,.046),steel,.009)
    box("Seat riser bracket",(x,.190,.637),(.038,.254,.073),frame,.010)
    for y in (.044,.305):
        disc("Seat rail bolt",(x,y,.617),.013,.012,steel)
# The slide latch extends just beyond the front of the seat pan.
box("Seat latch mounting plate", (.134, .083, .636), (.080, .117, .045), frame, .009)
disc("Seat latch pivot", (.181, .055, .633), .021, .056, steel, (1, 0, 0))
rod("Seat adjustment lever", (.185, .046, .632), (.209, -.106, .638), .011, steel)
box("Seat adjustment handle", (.210, -.126, .640), (.066, .075, .029), rubber, .010)
for groove_y in (-.148, -.132, -.116):
    box("Seat handle grip rib", (.210, groove_y, .654), (.043, .005, .006), frame, .001)
for x in (-.132, .132):
    box("Seat hinge cheek", (x, .007, .631), (.022, .078, .060), frame, .006)
    disc("Seat hinge cap", (x*1.12, -.024, .632), .021, .025, steel, (1, 0, 0))
box("Seat cushion pan",(0,.18,.690),(.529,.482,.039),frame,.018)
# A single pad with a flatter sitting area, rolled front lip and integral side bolsters.
seat_section = (
    (-.041,.705,0), (.388,.705,0), (.412,.723,0), (.410,.761,.35),
    (.375,.787,.65), (.302,.789,1), (.212,.784,1), (.114,.783,1),
    (.032,.791,.92), (-.020,.792,.50), (-.053,.779,.22), (-.061,.751,0),
    (-.054,.721,0),
)
seat_stations = (
    (-.260,.78,-.017), (-.250,.87,-.004), (-.234,.94,.014),
    (-.209,.98,.024), (-.181,1,.017), (-.143,1,.006),
    (-.095,1,0), (0,1,0), (.095,1,0), (.143,1,.006),
    (.181,1,.017), (.209,.98,.024), (.234,.94,.014),
    (.250,.87,-.004), (.260,.78,-.017),
)
seat_vertices = [
    (x, .18 + (y-.18)*length, z+rise*weight)
    for x, length, rise in seat_stations
    for y, z, weight in seat_section
]
ring_size = len(seat_section)
seat_faces = []
for row in range(len(seat_stations)-1):
    for col in range(ring_size):
        a = row*ring_size + col
        b = row*ring_size + (col+1) % ring_size
        seat_faces.append((a,b,b+ring_size,a+ring_size))
side_count = len(seat_faces)
seat_faces.extend([tuple(reversed(range(ring_size))),
                   tuple(range(len(seat_vertices)-ring_size,len(seat_vertices)))])
seat_mesh = bpy.data.meshes.new("Contoured vinyl seat cushion")
seat_mesh.from_pydata(seat_vertices, [], seat_faces)
seat_mesh.update()
seat_mesh.materials.append(seat)
seat_uv = seat_mesh.uv_layers.new(name="Vinyl pad")
for face in seat_mesh.polygons:
    if face.index < side_count:
        face.use_smooth = True
        row, col = divmod(face.index, ring_size)
        for corner, loop in enumerate(face.loop_indices):
            seat_uv.data[loop].uv = (
                .02 + .72*(row + int(corner >= 2))/(len(seat_stations)-1),
                .02 + .96*(col + int(corner in (1, 2)))/ring_size,
            )
    else:
        for loop in face.loop_indices:
            _, y, z = seat_vertices[seat_mesh.loops[loop].vertex_index]
            seat_uv.data[loop].uv = (.77 + .20*(y+.061)/.473,
                .04 + .45*(face.index-side_count) + .36*(z-.705)/.111)
bpy.context.collection.objects.link(bpy.data.objects.new("Seat cushion", seat_mesh))
box("Seat back shell",(0,.441,.916),(.502,.039,.358),frame,.018).rotation_euler.x=-.15
box("Seat back",(0,.395,.92),(.49,.10,.37),seat,.047).rotation_euler.x=-.15
for x in (-.204,.204):
    box("Backrest mounting lug",(x,.392,.724),(.054,.059,.102),frame,.011)
    disc("Backrest mounting pin",(x*1.14,.399,.739),.018,.019,steel,(1,0,0))
cover = box("Column cover",(0,-.54,.526),(.192,.204,.328),paint,.036)
for vertex in cover.data.vertices:
    if vertex.co.z > 0:
        vertex.co.x *= .72
        vertex.co.y *= .75
cover.rotation_euler.x = -.16
rod("Column",(0,-.56,.55),(0,-.39,.94),.029,frame)
wheel_center = Vector((0,-.39,.94))
wheel_tilt = -.36
wheel_normal = Vector((0,-math.sin(wheel_tilt),math.cos(wheel_tilt)))
wheel_y = Vector((0,math.cos(wheel_tilt),math.sin(wheel_tilt)))
bpy.ops.mesh.primitive_torus_add(major_segments=64, minor_segments=16,
    location=wheel_center, major_radius=.156, minor_radius=.015)
part("Steering wheel",rubber).rotation_euler.x = wheel_tilt
for polygon in bpy.context.object.data.polygons:
    polygon.use_smooth = True
for x in (-.092,.092):
    spoke = box("Wheel spoke",wheel_center+Vector((x,0,0)),(.116,.039,.018),frame,.008)
    spoke.rotation_euler.x = wheel_tilt
spoke = box("Wheel spoke lower",wheel_center+wheel_y*.089,(.033,.119,.018),frame,.007)
spoke.rotation_euler.x = wheel_tilt
disc("Steering wheel hub",wheel_center,.053,.042,frame,wheel_normal)
disc("Steering wheel center cap",wheel_center+wheel_normal*.025,.040,.013,rubber,wheel_normal)
disc("Steering wheel center insert",wheel_center+wheel_normal*.033,.020,.005,paint,wheel_normal)
# Stamp both blade chambers into one shell with a continuous rolled skirt.
outline = []
for centre, start in ((.29, -math.pi/2), (-.29, math.pi/2)):
    for i in range(33):
        angle = start + math.pi*i/32
        outline.append((centre + .36*math.cos(angle), .36*math.sin(angle)))
rings = [
    (.987,.092),(.997,.096),(1.0,.103),(.998,.111),(.989,.119),
    (.976,.128),(.961,.203),(.953,.218),(.942,.229),(.925,.237),
]
vertices = [(x*scale, -1.04+y*scale, z) for scale,z in rings for x,y in outline]
count = len(outline)
faces = [tuple(reversed(range(count)))]
for level in range(len(rings)-1):
    for i in range(count):
        j = (i+1) % count
        a = level*count
        faces.append((a+i, a+j, a+count+j, a+count+i))
faces.append(tuple(range(len(vertices)-count, len(vertices))))
deck_mesh = bpy.data.meshes.new("Stamped deck shell")
deck_mesh.from_pydata(vertices, [], faces)
deck_mesh.update()
deck_coat = finish("Cutting deck powder coat", (.72,.094,.008), .14,.46)
rolled_lip = finish("Cutting deck rolled edge", (.22,.038,.008), .24,.56)
belt_cover = finish("Moulded belt cover polymer", (.026,.031,.035), 0,.72)
for material in (deck_coat,rolled_lip,frame):
    deck_mesh.materials.append(material)
deck_mesh.polygons[0].material_index = 2
for face in deck_mesh.polygons[1:-1]:
    face.use_smooth = True
    if (face.index-1)//count <= 4:
        face.material_index = 1
deck = bpy.data.objects.new("Cutting deck", deck_mesh)
bpy.context.collection.objects.link(deck)
# Round the guide roller shoulders and model the pressed hub as part of the rotating wheel.
gauge_profile = (
    (-.040,.020),(-.040,.043),(-.034,.063),(-.035,.076),
    (-.039,.084),(-.034,.092),(-.023,.095),(.023,.095),
    (.034,.092),(.039,.084),(.035,.076),(.034,.063),(.040,.043),(.040,.020),
)
gauge_segments = 48
gauge_mesh = bpy.data.meshes.new("Guide roller with recessed hub")
gauge_mesh.from_pydata(
    [(x,r*math.cos(i*math.tau/gauge_segments),r*math.sin(i*math.tau/gauge_segments))
     for x,r in gauge_profile for i in range(gauge_segments)], [],
    [(j*gauge_segments+i, j*gauge_segments+(i+1)%gauge_segments,
      ((j+1)%len(gauge_profile))*gauge_segments+(i+1)%gauge_segments,
      ((j+1)%len(gauge_profile))*gauge_segments+i)
     for j in range(len(gauge_profile)) for i in range(gauge_segments)],
)
gauge_mesh.materials.append(rubber)
gauge_mesh.materials.append(steel)
gauge_uv = gauge_mesh.uv_layers.new(name="Guide roller UV")
for face in gauge_mesh.polygons:
    row, step = divmod(face.index,gauge_segments)
    face.use_smooth = True
    if row < 3 or row > 9:
        face.material_index = 1
    for loop,(u,v) in zip(face.loop_indices,(
            (step,row),(step+1,row),(step+1,row+1),(step,row+1))):
        gauge_uv.data[loop].uv = (.02+.96*u/gauge_segments,.02+.96*v/len(gauge_profile))

for x in (-.29,.29):
    rod("Lift arm",(x,-.56,.32),(x,-1.05,.21),.028,steel)
    wheel_x = x*1.8
    wheel = bpy.data.objects.new("Gauge wheel",gauge_mesh)
    bpy.context.collection.objects.link(wheel)
    wheel.location = (wheel_x,-1.31,.095)
    disc("Gauge wheel axle",(wheel_x,-1.31,.095),.023,.123,steel,(1,0,0))
    for cheek in (-.051,.051):
        rod("Caster fork",(wheel_x+cheek,-1.31,.095),(wheel_x+cheek,-1.26,.215),.014,frame)
    box("Caster yoke",(wheel_x,-1.26,.215),(.13,.061,.032),frame,.009)
    disc("Swivel bearing",(wheel_x,-1.26,.241),.031,.039,steel)
    rod("Caster mount",(wheel_x,-1.26,.256),(x,-1.12,.225),.021,frame)

# The front guard wraps around the blade housing and returns to its side mounts.
guard = bpy.data.curves.new("Tubular deck bumper", 'CURVE')
guard.dimensions = '3D'
guard.bevel_depth = .018
guard.bevel_resolution = 3
guard.use_fill_caps = True
rail = guard.splines.new('BEZIER')
path = [(-.60,-1.07,.20),(-.59,-1.30,.18),(-.48,-1.40,.145),
        (0,-1.42,.145),(.48,-1.40,.145),(.59,-1.30,.18),(.60,-1.07,.20)]
rail.bezier_points.add(len(path)-1)
for point, position in zip(rail.bezier_points,path):
    point.co = position
    point.handle_left_type = point.handle_right_type = 'AUTO'
guard.materials.append(frame)
bpy.context.collection.objects.link(bpy.data.objects.new("Front deck guard",guard))
box("Belt guard gasket",(0,-1.04,.237),(.766,.448,.037),rubber,.017)
box("Belt guard",(0,-1.04,.261),(.74,.42,.113),belt_cover,.045)
for x in (-.235, -.118, 0, .118, .235):
    box("Belt cover stiffening rib",(x,-1.04,.322),(.041,.257,.018),belt_cover,.008)
for x in (-.286,.286):
    for y in (-1.174,-.906):
        disc("Belt cover captive fastener",(x,y,.318),.021,.014,steel)
        box("Belt fastener slot",(x,y,.326),(.022,.004,.002),frame,.0006)
for side in (-1,1):
    disc("Deck lift bracket pivot",(side*.303,-1.05,.233),.029,.079,steel,(1,0,0))
    box("Lift bracket backing plate",(side*.287,-1.05,.215),(.075,.094,.087),frame,.009)
# Hand and foot controls are mounted to the chassis rather than the deck shell.
box("Cutting height selector housing",(-.345,-.062,.656),(.12,.22,.075),frame,.015)
box("Cutting height selector slot",(-.345,-.062,.698),(.034,.170,.016),rubber,.004)
for index in range(5):
    box("Cutting height index mark",(-.304,-.128+index*.034,.697),(.023,.011,.012),
        steel,.003)
rod("Cutting height lever stem",(-.345,-.068,.696),(-.372,-.008,.844),.012,steel)
box("Cutting height lever handle",(-.369,-.007,.851),(.065,.044,.041),rubber,.014)
for pedal_x, pedal_y, raise_z in ((.122,-.465,.505),(.234,-.395,.491)):
    rod("Mower pedal arm",(pedal_x,pedal_y+.037,.449),(pedal_x,pedal_y,raise_z),
        .013,steel)
    pad = box("Mower pedal tread",(pedal_x,pedal_y,raise_z+.015),(.077,.092,.032),
              rubber,.010)
    pad.rotation_euler.x = -.21
    for offset in (-.023,0,.023):
        grip = box("Mower pedal tread cleat",(pedal_x,pedal_y+offset,raise_z+.032-offset*.21),
                   (.061,.010,.008),frame,.002)
        grip.rotation_euler.x = pad.rotation_euler.x

# The existing lift arms terminate at forked joints with transverse pins.
for side in (-1,1):
    x = side*.27
    for offset in (-.029,.029):
        box("Deck lift clevis ear",(x+offset,-.847,.253),(.017,.106,.086),frame,.005)
    disc("Deck lift clevis pin",(x,-.866,.267),.016,.093,steel,(1,0,0))
    disc("Deck lift pin lock", (x+side*.051,-.866,.267), .022,.010,frame,(1,0,0))
bpy.ops.object.select_all(action="DESELECT")
guard_object = bpy.data.objects["Front deck guard"]
guard_object.select_set(True)
bpy.context.view_layer.objects.active = guard_object
bpy.ops.object.convert(target="MESH")
for name in ("Exhaust outlet", "Cutting deck"):
    mesh_object = bpy.data.objects[name]
    mesh_object.select_set(True)
bpy.context.view_layer.objects.active = mesh_object
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")
export("ride_on_mower")
if "--mower-only" in sys.argv:
    sys.exit(0)

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
# Cross-section from the replaceable cutting edge up to the rolled lip.
profile=[(-.23,.14),(-.10,.27),(.018,.47),(.06,.65),(.035,.80),(-.035,.89)]
verts=[(x,y,z) for y,z in profile for x in (-1.53,1.53)]
mesh=bpy.data.meshes.new("Rolled mouldboard")
mesh.from_pydata(verts,[],[(2*i,2*i+1,2*i+3,2*i+2) for i in range(len(profile)-1)])
blade=bpy.data.objects.new("Orange mouldboard",mesh)
bpy.context.collection.objects.link(blade)
mesh.materials.append(paint)
gauge = blade.modifiers.new("Plate gauge", 'SOLIDIFY')
gauge.thickness = .035
for face in mesh.polygons:
    face.use_smooth = True
bpy.context.view_layer.objects.active = blade
blade.select_set(True)
bpy.ops.object.modifier_apply(modifier=gauge.name)
edge_round = blade.modifiers.new("Rounded plate perimeter", 'BEVEL')
edge_round.limit_method = 'ANGLE'
edge_round.angle_limit = math.radians(45)
edge_round.width = .012
edge_round.segments = 4
bpy.ops.object.modifier_apply(modifier=edge_round.name)
normals = blade.modifiers.new("Mouldboard face normals", 'WEIGHTED_NORMAL')
normals.keep_sharp = True
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.017)
bpy.ops.object.mode_set(mode="OBJECT")
# Restrict the directional wear to the working face of the steel plate.
working_face = finish("Mouldboard working enamel", (.92,.135,.009), .32, .36)
blade.data.materials.append(working_face)
wear_uv = blade.data.uv_layers.new(name="Working face")
for face in blade.data.polygons:
    if face.normal.y > -.70:
        continue
    face.material_index = 1
    for loop_index in face.loop_indices:
        vertex = blade.data.vertices[blade.data.loops[loop_index].vertex_index].co
        wear_uv.data[loop_index].uv = (vertex.x / 3.06 + .5, (vertex.z - .14) / .75)

width, height = 512, 256
pixels = []
for row in range(height):
    v = row / (height - 1)
    for column in range(width):
        u = column / (width - 1)
        # Snow and grit sweep diagonally up from the cutting edge.
        drift = u - .27 * v
        fine = math.sin(305 * drift + .43 * math.sin(41 * v))
        broad = .5 + .5 * math.sin(28 * drift + .6 * math.sin(17 * u))
        lower_wear = max(0.0, 1.0 - v / (.42 + .12 * broad))
        scratch_length = .5 + .5 * math.sin(104 * drift + 18 * v)
        scuff = lower_wear * (.09 * broad + .55 * scratch_length * max(0.0, fine)**14)
        orange = (.92 - .18 * scuff, .135 + .20 * scuff, .009 + .27 * scuff)
        # Byte image textures are exported as sRGB.
        pixels.extend(12.92 * value if value <= .0031308 else
                      1.055 * value**(1 / 2.4) - .055 for value in orange)
        pixels.append(1.0)
wear_image = bpy.data.images.new("Mouldboard directional wear", width=width, height=height, alpha=False)
wear_image.pixels.foreach_set(pixels)
wear_image.pack()
nodes = working_face.node_tree.nodes
uv_node = nodes.new("ShaderNodeUVMap")
uv_node.uv_map = wear_uv.name
texture = nodes.new("ShaderNodeTexImage")
texture.image = wear_image
texture.extension = "EXTEND"
shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
working_face.node_tree.links.new(uv_node.outputs["UV"], texture.inputs["Vector"])
working_face.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])

# Fine lateral scoring accumulates near the road contact, below the clamp.
cutting_finish = finish("Abraded cutting rubber", (.019,.022,.024), 0,.80)
cutting_edge = box("Rubber cutting edge",(0,-.233,.106),(3.07,.073,.16),rubber,.015)
cutting_edge.data.materials.append(cutting_finish)
edge_uv = cutting_edge.data.uv_layers.active
for face in cutting_edge.data.polygons:
    if abs(face.normal.y) < .9:
        continue
    face.material_index = 1
    for loop_index in face.loop_indices:
        point = cutting_edge.data.vertices[cutting_edge.data.loops[loop_index].vertex_index].co
        edge_uv.data[loop_index].uv = (point.x / 3.07 + .5, point.z / .16 + .5)

edge_width, edge_height = 512, 96
edge_pixels = []
for row in range(edge_height):
    height_fraction = row / (edge_height - 1)
    for column in range(edge_width):
        span = column / (edge_width - 1)
        contact = max(0.0, 1.0 - height_fraction / (.51 + .11 * math.sin(35 * span)))
        scratches = max(0.0, math.sin(210 * height_fraction + .7 * math.sin(55 * span)))**9
        patch = .5 + .5 * math.sin(66 * span + 13 * height_fraction)
        wear = contact**1.4 * (.10 + .14 * scratches + .12 * patch)
        edge_pixels.extend((.146 + wear, .160 + wear * .94, .173 + wear * .86, 1.0))
edge_image = bpy.data.images.new("Rubber edge road abrasion", width=edge_width,
                                 height=edge_height, alpha=False)
edge_image.pixels.foreach_set(edge_pixels)
edge_image.pack()
edge_nodes = cutting_finish.node_tree.nodes
edge_texture = edge_nodes.new("ShaderNodeTexImage")
edge_texture.image = edge_image
edge_texture.extension = "EXTEND"
edge_shader = next(node for node in edge_nodes if node.type == "BSDF_PRINCIPLED")
cutting_finish.node_tree.links.new(edge_texture.outputs["Color"], edge_shader.inputs["Base Color"])
box("Lip",(0,-.035,.89),(3.08,.078,.057),paint)
for i in range(13):
    x = -1.44+i*.24
    disc("Cutting edge washer",(x,-.287,.16),.023,.008,frame,(0,1,0))
    disc("Cutting edge bolt",(x,-.296,.16),.016,.016,steel,(0,1,0))
    disc("Rear cutting edge washer",(x,-.168,.16),.027,.009,steel,(0,1,0),segments=20)
    disc("Rear cutting edge locknut",(x,-.153,.16),.020,.024,frame,(0,1,0),segments=6)
    disc("Rear cutting edge stud tip",(x,-.139,.16),.010,.010,steel,(0,1,0),segments=12)
for x in (-1.02,0,1.02):
    box("Cutting edge clamp strip",(x,-.272,.16),(1.013,.025,.058),steel,.007)
    box("Rear cutting edge backing strip",(x,-.188,.16),(1.013,.035,.064),frame,.007)
for x in (-.37,.37):
    rod("Mounting arm",(x,.02,.35),(x,.72,.64),.066,frame)
    blade_pin = Vector((x,.135,.64))
    tractor_pin = Vector((x,.64,.52))
    gland = blade_pin.lerp(tractor_pin,.62)
    rod("Hydraulic cylinder barrel",blade_pin,gland,.049,frame)
    rod("Hydraulic gland",gland,gland.lerp(tractor_pin,.12),.051,steel)
    rod("Hydraulic piston rod",gland.lerp(tractor_pin,.05),tractor_pin,.025,steel)
    box("Cylinder mounting pad",(x,.092,.64),(.171,.055,.124),frame,.012)
    for offset in (-.066,.066):
        box("Cylinder clevis cheek",(x+offset,.128,.64),(.030,.107,.100),frame,.009)
    disc("Blade clevis pin",blade_pin,.025,.179,steel,(1,0,0))
    disc("Piston rod eye",tractor_pin,.041,.052,frame,(1,0,0))
    disc("Piston pivot pin",tractor_pin,.024,.075,steel,(1,0,0))
# The angle-cylinder feeds run back to a compact manifold on the hitch.
box("Plough manifold crossmember",(0,.54,.548),(.80,.068,.071),frame,.009)
box("Plough hydraulic manifold",(0,.54,.605),(.20,.096,.088),frame,.012)
for side in (-1,1):
    disc("Plough cylinder port",(side*.37,.257,.665),.027,.049,steel,segments=6)
    disc("Plough port crimp",(side*.37,.257,.700),.020,.039,steel,segments=16)
    disc("Plough manifold union",(side*.063,.54,.663),.021,.031,steel,segments=6)
    curve = bpy.data.curves.new("Plough hydraulic hose",'CURVE')
    curve.dimensions = '3D'
    curve.resolution_u = 6
    curve.bevel_depth = .012
    curve.bevel_resolution = 2
    curve.use_fill_caps = True
    spline = curve.splines.new('BEZIER')
    path = ((.37,.257,.718),(.36,.265,.774),(.30,.324,.795),
            (.21,.419,.751),(.10,.506,.722),(.063,.54,.677))
    spline.bezier_points.add(len(path)-1)
    for point,(x,y,z) in zip(spline.bezier_points,path):
        point.co = (side*x,y,z)
        point.handle_left_type = point.handle_right_type = 'AUTO'
    hose = bpy.data.objects.new("Plough hydraulic hose",curve)
    curve.materials.append(rubber)
    bpy.context.collection.objects.link(hose)
    bpy.ops.object.select_all(action="DESELECT")
    hose.select_set(True)
    bpy.context.view_layer.objects.active = hose
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")

# Rear trip springs sit between brackets welded to the mouldboard.
# Recess the bracket ends into the rear of the curved plate, clear of its working face.
for x in (-.99,-.78,.78,.99):
    for z, blade_y, inside in ((.29,-.072,1),(.65,.066,-1)):
        span = .215 - blade_y
        box("Spring anchor",(x,blade_y+span/2,z),(.115,span,.035),frame,.009)
        disc("Spring centering cup",(x,.16,z+inside*.019),.047,.018,steel)
        disc("Spring centering pin",(x,.16,z+inside*.033),.025,.025,frame)
    # The upper seat is held by a stud that passes through the anchor.
    disc("Spring seat load washer",(x,.16,.675),.032,.012,steel,segments=20)
    disc("Spring seat locknut",(x,.16,.688),.023,.018,steel,segments=6)
    disc("Spring seat stud tip",(x,.16,.700),.013,.011,frame,segments=12)
    coil = bpy.data.curves.new("Trip spring wire", 'CURVE')
    coil.dimensions = '3D'
    coil.bevel_depth = .009
    coil.bevel_resolution = 2
    helix = coil.splines.new('POLY')
    helix.points.add(96)
    for i, point in enumerate(helix.points):
        t = i/96
        angle = 8*math.tau*t
        point.co = (x+.034*math.cos(angle),.16+.034*math.sin(angle),.30+.34*t,1)
    coil.materials.append(steel)
    bpy.context.collection.objects.link(bpy.data.objects.new("Trip spring",coil))

# Formed stiffeners transfer load between the upper and lower parts of the blade.
# Their feet are inside the steel sheet, clear of the snow-facing surface.
rib_sections = (
    (.211,-.159,.030), (.270,-.100,.055), (.470,.018,.067),
    (.650,.060,.062), (.800,.035,.044), (.842,.002,.024),
)
for x in (-1.20,-.61,.61,1.20):
    rib_vertices = []
    for z, plate_y, depth in rib_sections:
        rib_vertices.extend(((x-.026,plate_y+.003,z),(x+.026,plate_y+.003,z),
                             (x+.014,plate_y+depth,z),(x-.014,plate_y+depth,z)))
    rib_faces = [(3,2,1,0)]
    for row in range(len(rib_sections)-1):
        for edge in range(4):
            next_edge = (edge+1)%4
            start = row*4
            rib_faces.append((start+edge,start+next_edge,start+next_edge+4,start+edge+4))
    end = len(rib_vertices)-4
    rib_faces.append((end,end+1,end+2,end+3))
    rib_mesh = bpy.data.meshes.new("Mouldboard reinforcement")
    rib_mesh.from_pydata(rib_vertices,[],rib_faces)
    rib_mesh.update()
    rib = bpy.data.objects.new("Formed rear reinforcement rib",rib_mesh)
    bpy.context.collection.objects.link(rib)
    rib_mesh.materials.append(frame)
    bevel = rib.modifiers.new("Pressed rib edge radius",'BEVEL')
    bevel.width = .004
    bevel.segments = 2
    bpy.ops.object.select_all(action="DESELECT")
    rib.select_set(True)
    bpy.context.view_layer.objects.active = rib
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")

lens = finish("Work lamp lens",(.92,.96,1),0,.24)
shader = lens.node_tree.nodes.get("Principled BSDF")
shader.inputs["Emission Color"].default_value = (.86,.94,1,1)
shader.inputs["Emission Strength"].default_value = 1.6
for x in (-1.28,1.28):
    box("Work lamp mounting saddle",(x,.060,.851),(.145,.068,.070),frame,.010)
    for offset in (-.048,.048):
        disc("Work lamp saddle bolt",(x+offset,.074,.851),.011,.012,steel,(0,1,0))
    rod("Lamp stalk",(x,.054,.84),(x,.055,.98),.019,frame)
    box("Work lamp housing",(x,.046,1.0),(.148,.086,.097),rubber,.018)
    box("Work lamp lens bezel",(x,.004,1.0),(.131,.020,.081),frame,.009)
    box("Work lamp cable gland",(x,.085,.972),(.041,.035,.032),rubber,.009)
    box("Work lamp diffuser",(x,-.001,1.0),(.118,.013,.072),lens,.006)
# Feed both work lamps from a sealed junction on the rear of the blade.
box("Work lamp junction backing", (0,.075,.733), (.155,.060,.086), frame,.009)
box("Sealed work lamp junction", (0,.119,.733), (.130,.059,.069), rubber,.009)
for side in (-1,1):
    curve = bpy.data.curves.new("Work lamp harness", 'CURVE')
    curve.dimensions = '3D'
    curve.bevel_depth = .010
    curve.resolution_u = 5
    curve.bevel_resolution = 1
    curve.use_fill_caps = True
    spline = curve.splines.new('BEZIER')
    path = [(1.28,.092,.971),(1.28,.125,.917),(1.22,.094,.811),
            (1.07,.085,.777),(.68,.084,.775),(.28,.089,.774),
            (.14,.118,.738),(.058,.119,.733)]
    spline.bezier_points.add(len(path)-1)
    for point,(x,y,z) in zip(spline.bezier_points,path):
        point.co = (side*x,y,z)
        point.handle_left_type = point.handle_right_type = 'AUTO'
    cable = bpy.data.objects.new("Work lamp wiring loom",curve)
    curve.materials.append(rubber)
    bpy.context.collection.objects.link(cable)
    bpy.ops.object.select_all(action="DESELECT")
    cable.select_set(True)
    bpy.context.view_layer.objects.active = cable
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")
    for x in (.31,.84,1.10):
        box("Work lamp cable clip",(side*x,.068,.777),(.033,.050,.029),frame,.005)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/TractorSnowBlade.blend"))
export("tractor_snow_blade")
