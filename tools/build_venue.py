"""blender -b --factory-startup -P tools/build_venue.py. Requires Bob 1.3.1."""
from math import cos, sin, pi
from pathlib import Path
import sys
import bpy
import bmesh
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly
from build_vehicles import material

terrace = import_assembly("venue_terrace.pipe","Block",1,{})
terrace_points = [v.co.copy() for v in terrace.data.vertices]
terrace_faces = [tuple(f.vertices) for f in terrace.data.polygons]

window = import_assembly("venue_window.bob","Wall",2,{"Frame":1})
window_points = [v.co.copy() for v in window.data.vertices]
window_faces = [(tuple(f.vertices), f.material_index) for f in window.data.polygons]
assert {index for _,index in window_faces} == {0,1}

topknot = import_assembly("venue_topknot.bob","Bun",2,{})
knot_points = [v.co.copy() for v in topknot.data.vertices]
knot_faces = [(tuple(f.vertices), f.material_index) for f in topknot.data.polygons]
assert {index for _,index in knot_faces} == {0,1}

# Keep the pendant topology before the next Bob import clears the scene.
pendant = import_assembly("venue_pendant.bob","Shade",2,{})
points = [v.co.copy() for v in pendant.data.vertices]
faces = [(tuple(f.vertices), f.material_index) for f in pendant.data.polygons]
assert {index for _,index in faces} == {0,1}

chair = import_assembly("venue_chair.bob","Seat",5,{})
chair.name = "Hydraulic styling chair"
chair.data.materials.clear()
concrete = material("Terrace concrete", (.33,.34,.32), 0,.82)
ink = material("Ink", (.024,.022,.025), .18,.43)
steel = material("Nickel", (.42,.49,.5), .7,.23)
wood = material("Smoked oak", (.112,.054,.03), 0,.72)
linen = material("Linen", (.79,.69,.55), 0,.7,.21)
gold = material("Brass", (.77,.42,.13), .38,.36,.19)
lamp = material("Opal", (1,.83,.57), 0,.33,1.65)
sage = material("Eucalyptus", (.045,.15,.11), 0,.58,.1)
mirror = material("Silvered mirror", (.34,.55,.63), .48,.19,.3)
skin = material("Peach", (.90,.49,.33), 0,.65,.27)
hair = material("Wheat blonde", (.99,.73,.26), 0,.56,.34)
glass = material("Clear facade", (.55,.78,.85), .13,.16)
glass.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].default_value = .115
glass.surface_render_method = 'BLENDED'
chair.data.materials.append(ink)
chair.data.materials.append(steel)
for f in chair.data.polygons:
    f.material_index = int(f.center.z < .299 or abs(f.center.x) > .285)


def begin():
    global bm, finishes
    bm = bmesh.new()
    finishes = []


def part(verts,loc,scale,mat,direction=None):
    if mat not in finishes:
        finishes.append(mat)
    rot = Vector(direction).to_track_quat('Z','Y') if direction else None
    for v in verts:
        p = Vector([a*b for a,b in zip(v.co,scale)])
        v.co = Vector(loc)+(rot @ p if rot else p)
        for f in v.link_faces:
            f.material_index = finishes.index(mat)


def box(x,y,z,w,d,h,mat):
    part(bmesh.ops.create_cube(bm,size=1)['verts'],(x,y,z),(w,d,h),mat)


def ball(x,y,z,rx,ry,rz,mat,segments=12):
    verts = bmesh.ops.create_uvsphere(bm,u_segments=segments,v_segments=segments*2//3,radius=1)['verts']
    part(verts,(x,y,z),(rx,ry,rz),mat)
    for v in verts:
        for f in v.link_faces:
            f.smooth = True


def bar(a,b,r,mat,end=None,n=10):
    delta = Vector(b)-Vector(a)
    verts = bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=True,segments=n,
                                  radius1=r,radius2=end or r,depth=delta.length)['verts']
    part(verts,(Vector(a)+Vector(b))*.5,(1,1,1),mat,delta)


def finish(name):
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    for mat in finishes:
        mesh.materials.append(mat)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(island_margin=.002)
    bpy.ops.object.mode_set(mode='OBJECT')
    return obj


def clad_facade(mesh):
    # Reuse the oak surface. The last eight rows preserve plain oak on furniture,
    # decking and soffits. The other 248 rows span 31 courses at 180 mm.
    image = bpy.data.images.new("Venue timber", width=256, height=256, alpha=False)
    pixels = []
    for y in range(256):
        board, row = divmod(y, 8)
        shade = (0, 5, -4, 3, -2, 8, 1)[board % 7]
        for x in range(256):
            wave = 2*pi*x/256
            grain = 3*sin(7*y + 2*sin(2*wave + board)) + 2*sin(17*y + 5*wave)
            value = (60 + shade + grain) * (.39, 1.21, 1, 1, 1, 1, .95, .83)[row]
            rgb = (94, 66, 48) if y >= 248 else (value, .82*value, .70*value)
            pixels.extend([*(v/255 for v in rgb), 1])
    image.pixels[:] = pixels
    image.pack()
    timber = wood.copy()
    timber.name = "Venue timber"
    tree = timber.node_tree
    tex = tree.nodes.new("ShaderNodeTexImage")
    tex.location = (-550, 250)
    tex.image = image
    tree.links.new(tex.outputs["Color"], tree.nodes["Principled BSDF"].inputs["Base Color"])
    slot = mesh.materials.find(wood.name)
    mesh.materials[slot] = timber
    uv = mesh.uv_layers.active.data
    for face in mesh.polygons:
        if face.material_index != slot:
            continue
        x, y, z = face.center
        if abs(face.normal.z) > .5 or (abs(x) < 3.7 and abs(y) < 2.25):
            for i in face.loop_indices:
                uv[i].uv.y = (250 + 4*uv[i].uv.y)/256
            continue
        for i in face.loop_indices:
            p = mesh.vertices[mesh.loops[i].vertex_index].co
            along = p.y if abs(face.normal.x) > .5 else p.x
            uv[i].uv = (.5 + along/8.4, (p.z - .29)/(.18*32))


# Architectural datum: eight by five metres. Negative Y faces the street.
begin()
box(0,0,.18,8,5,.36,linen)
box(0,2.4,2.95,7.951,.2,5.25,wood)
box(0,2.297,1.66,7.74,.026,2.63,linen)
# Upper gallery oak storage and balustrade.
box(0,-.644,4.031,7.76,.055,.048,ink)
for x in [-3.76,-2.62,-1.30,0,1.30,2.60,3.76]:
    box(x,-.64,3.56,.035,.038,.941,ink)
for x in [-2.57,-1.54,-.51,.52,1.55,2.58]:
    box(x,2.014,3.89,.996,.61,1.62,wood)
    box(x,1.705,3.89,.94,.043,1.55,ink)
    box(x+.33,1.684,3.87,.033,.052,.281,gold)
for x in [-2.72,0,2.72]:
    box(x,.581,5.348,1.064,.087,.055,lamp)
box(3.88,-.02,2.93,.2,4.76,5.19,wood)
# Keep the siding below the stair window and shorten the upper courses.
verts = [bm.verts.new(p) for p in window_points]
for indices, metal in window_faces:
    face = bm.faces.new([verts[i] for i in indices])
    face.material_index = finishes.index(ink if metal else wood)
for i in range(28):
    start = -.718 if i < 15 else .68
    box(-3.995,(start+2.402)/2,.46+.18*i,.037,2.402-start,.155,wood)
box(0,0,5.56,8.25,5.29,.43,wood)
box(0,0,5.8,8.33,5.35,.085,ink)
box(0,.84,3.01,7.78,3.04,.18,wood)
box(0,-.69,3.01,7.80,.08,.23,ink)
for x in [-3.88,-2.62,-1.30,0,1.30,2.6,3.88]:
    box(x,-2.444,2.89,.09,.13,5.14,ink)
for y in [-.73,-1.58]:
    box(-3.9,y,2.87,.11,.08,5.12,ink)
for z in [.377,2.978,5.327]:
    box(0,-2.431,z,7.89,.11,.105,ink)
    box(-3.899,-1.567,z,.096,1.768,.096,ink)
box(-3.97,-2.45,2.92,.17,.22,5.18,wood)
box(3.922,-2.437,2.95,.166,.178,5.27,wood)
box(3.24,-2.465,2.58,1.23,.107,.079,ink)
box(2.799,-2.55,1.39,.04,.055,.65,steel)
for z in [1.12,1.66]:
    box(2.799,-2.497,z,.034,.14,.028,steel)
box(0,-2.422,2.87,7.81,.015,5.06,glass)
box(-3.886,-1.57,2.87,.015,1.79,5.06,glass)
box(-3.886,-.03,4.235,.015,1.33,2.18,glass)
# Extrude one closed flight. The last tread and landing share a level surface.
profile = [(-2.4705, 0)]
for i in range(15):
    y = -2.4705 + i * .245
    h = .46 + i * .188 if i < 14 else 3.10
    profile.append((y, h))
    if i < 14:
        profile.append((y + .245, h))
profile.extend([(2.341, 3.10), (2.341, 0)])
left, right = [[bm.verts.new((x, y, z)) for y, z in profile]
               for x in (-5.7615, -3.9885)]
# A fan from the rear foot avoids zero-area triangles along the stair pitch.
stair_faces = []
for i in range(len(profile) - 2):
    stair_faces.append(bm.faces.new((left[-1], left[i], left[i+1])))
    stair_faces.append(bm.faces.new((right[-1], right[i+1], right[i])))
for i in range(len(profile)):
    stair_faces.append(bm.faces.new((left[i], left[i-1], right[i-1], right[i])))
for face in stair_faces:
    face.material_index = finishes.index(steel)
assert all(edge.is_manifold and edge.is_contiguous for face in stair_faces for edge in face.edges)
box(-3.997,1.816,4.194,.058,.909,2.20,ink)
box(-4.033,1.816,4.414,.027,.75,1.46,mirror)
for i in [0,5,10,14]:
    h = .46+i*.188
    box(-5.71,-2.35+i*.245,h+.426,.042,.042,.887,ink)
    box(-4.014,-2.35+i*.245,h+.148,.072,.149,.346,ink)
    box(-4.052,-2.35+i*.245,h+.31,.084,.184,.128,lamp)
bar((-5.71,-2.36,1.31),(-5.71,1.12,3.98),.035,ink)
# The landing opens onto a shared terrace. Leave its stair-side edge open above the last tread.
finishes.append(concrete)
vertices = [bm.verts.new(p) for p in terrace_points]
for indices in terrace_faces:
    bm.faces.new([vertices[i] for i in indices]).material_index = finishes.index(concrete)
box(-7.43825,-.07,3.035,3.3535,4.93,.13,concrete)
box(-7.42,-2.496,2.91,3.29,.022,.038,ink)
for x in [-8.59,-6.32]:
    box(x,-2.498,1.6,.018,.02,2.61,ink)
# Bronze frame, closed lobby door, fanlight and illuminated sidelight.
box(-7.22,-2.14,1.455,1.69,.084,2.38,ink)
box(-7.46,-2.19,1.347,1.1,.04,2.13,wood)
box(-6.64,-2.19,1.35,.394,.033,2.08,lamp)
box(-7.22,-2.19,2.52,1.57,.033,.15,lamp)
box(-7.018,-2.262,1.31,.037,.04,.62,gold)
for h in [1.035,1.585]:
    box(-7.018,-2.233,h,.026,.092,.032,gold)
box(-6.16,-2.526,1.43,.166,.079,.297,ink)
box(-6.16,-2.569,1.48,.104,.015,.096,lamp)
for h in [3.23,3.67,4.13]:
    box(-5.848,-.677,h,.032,3.436,.032,ink)
    box(-7.416,-2.395,h,3.128,.038,.038,ink)
    box(-8.98,-.07,h,.032,4.64,.032,ink)
    box(-7.416,2.245,h,3.128,.038,.038,ink)
for i in range(7):
    for y in [-2.395,2.245]:
        box(-8.98+i*.522,y,3.62,.056,.056,1.08,ink)
for i in range(1,7):
    box(-5.848,-2.395+i*.572,3.62,.056,.056,1.08,ink)
for i in range(1,9):
    box(-8.98,-2.395+i*.516,3.62,.056,.056,1.08,ink)
# Formwork joints and a recessed-looking intake along the service side.
for x in [-8.98, -7.94, -6.9, -5.86]:
    box(x,2.351,1.63,.016,.009,2.68,ink)
for y in [-2.31,-1.19,-.07,1.05,2.17]:
    box(-9.081,y,1.63,.009,.016,2.68,ink)
for z in [.39,2.91]:
    box(-9.083,-.07,z,.016,4.81,.022,ink)
    box(-7.42,2.351,z,3.29,.009,.022,ink)
box(-7.42,2.37,2.29,.82,.055,.58,ink)
for j in range(6):
    box(-7.42,2.409,2.065+j*.09,.75,.054,.035,concrete)

# A parked step-through bicycle. Share the existing finishes with the rail.
def cycle(x,z,offset=0):
    return (-7.36+x,-1.89+offset,3.10+z)

def tube(a,b,r=.019,finish=ink):
    bar(cycle(*a),cycle(*b),r,finish,n=6)

for hub in [-.54,.54]:
    rings = []
    for i in range(28):
        angle = 2*pi*i/28
        rings.append([bm.verts.new(cycle(hub+r*cos(angle),.35+r*sin(angle),d))
                      for r,d in [(.35,-.021),(.35,.021),(.304,.021),(.304,-.021)]])
    for i,ring in enumerate(rings):
        prev = rings[i-1]
        for j in range(4):
            face = bm.faces.new([prev[j],ring[j],ring[j-1],prev[j-1]])
            face.material_index = finishes.index(ink)
    for i in range(4):
        angle = pi*i/4
        dx,dz = .312*cos(angle),.312*sin(angle)
        tube((hub-dx,.35-dz),(hub+dx,.35+dz),.004,concrete)
    tube((hub,.35,-.06),(hub,.35,.06),.033)
tube((-.54,.35,-.05),(-.12,.285,-.05),.036)
tube((-.54,.35,-.05),(-.20,.74,-.05))
tube((-.12,.285),(-.24,.885))
tube((-.12,.285),(.42,.64),.028)
tube((-.16,.47),(.39,.76),.014)
tube((.54,.35,-.05),(.42,.64,-.05))
tube((.54,.35,.05),(.42,.64,.05))
tube((.42,.64,-.05),(.42,.64,.05))
tube((.42,.64),(.33,1.066))
tube((.33,1.066,-.28),(.33,1.066,.28))
for d in [-.28,.28]:
    tube((.33,1.066,d),(.19,1.078,d),.023)
box(*cycle(-.24,.91),.22,.16,.056,ink)
box(*cycle(-.57,.745),.39,.14,.026,ink)
tube((-.54,.35,.05),(-.71,.738,.05),.01)
tube((-.12,.285),(-.21,0,.24),.012)
tube((-.12,.285,-.085),(-.12,.285,.085),.075)
for d in [-1,1]:
    tube((-.12,.285,d*.085),(-.12,.285+d*.15,d*.085),.014)
    box(*cycle(-.12,.285+d*.15,d*.145),.075,.125,.027,ink)
shell = finish("Venue facade")
clad_facade(shell.data)

begin()
box(-3.74,-2.572,3.831,.65,.108,2.96,linen)
for i,letter in enumerate("VENUE"):
    z = 4.93 - i*.551
    if letter == 'V':
        bar((-3.89,-2.634,z+.206),(-3.73,-2.634,z-.21),.029,ink)
        bar((-3.728,-2.629,z-.204),(-3.59,-2.629,z+.21),.014,ink)
    elif letter == 'N':
        bar((-3.872,-2.634,z+.21),(-3.61,-2.634,z-.21),.025,ink)
    if letter in "ENU":
        box(-3.873,-2.638,z+(.041 if letter=='U' else 0),.043,.031,.34 if letter=='U' else .42,ink)
    if letter in "NU":
        box(-3.61,-2.634,z+(.041 if letter=='U' else 0),.022,.028,.34 if letter=='U' else .42,ink)
    if letter == "E":
        for dz in [-.2,0,.2]:
            box(-3.76,-2.634,z+dz,.26 if dz else .204,.029,.026,ink)
    if letter == 'U':
        for j in range(8):
            def arc(k):
                return (-3.74-.132*cos(k*pi/8),-2.629,z-.122-.083*sin(k*pi/8))
            bar(arc(j),arc(j+1),.016,ink)
sign = finish("VENUE vertical sign")

# Styling stations, arched glass, product shelf and pendant lights.
begin()
for x in [-2.2,.46]:
    box(x,.49,1.48,1.32,.154,2.25,linen)
    for y,r,mat in [(.401,.494,gold),(.37,.45,mirror)]:
        bar((x,y+.016,2.02),(x,y-.016,2.02),r,mat,n=24)
        box(x,y-.004,1.53,2*r,.035,1.05,mat)
    box(x,.18,1.096,1.42,.51,.077,wood)
    for side in [-1,1]:
        box(x+side*.54,.19,.72,.07,.29,.74,gold)
    for j in range(3):
        q = x-.56+j*.092
        bar((q,.083,1.13),(q,.083,1.32),.036,[sage,gold,linen][j])
        bar((q,.083,1.31),(q,.083,1.355),.021,ink)
for x in [-2.10,-.62,2.25]:
    bar((x,-1.15,5.36),(x,-1.15,3.72),.013,ink)
    # Reuse the station finishes so the fittings add no new surfaces.
    verts = [bm.verts.new(p + Vector((x,-1.15,3.52))) for p in points]
    for indices, metal in faces:
        face = bm.faces.new([verts[i] for i in indices])
        mat = gold if metal else lamp
        if mat not in finishes:
            finishes.append(mat)
        face.material_index = finishes.index(mat)
    bar((x,-.26,2.935),(x,-.26,2.871),.194,lamp,n=16)
box(2.44,-.91,.854,1.73,.655,1.025,wood)
box(2.44,-.91,1.38,1.8,.72,.061,linen)
for i in range(15):
    box(1.69+i*.107,-1.245,.861,.041,.039,.962,gold)
box(2.6,-.91,1.55,.47,.074,.29,ink)
for x in [-3.23,1.91]:
    bar((x,-1.69,.351),(x,-1.69,.753),.142,linen,.22)
    for i in range(7):
        a = i*2*pi/7
        bar((x,-1.69,.74),(x+.311*cos(a),-1.69+.311*sin(a),1.25+.16*cos(3*a)),.057,sage,.011)
station = finish("Arched mirrors and reception")

# Stylist in sage blouse and charcoal apron with scissors.
begin()
for s in [-1,1]:
    x = s*.121
    ball(x,-.044,.063,.071,.139,.066,ink)
    bar((x,0,.07),(s*.097,0,.87),.064,ink,.092)
bar((0,0,.72),(0,0,1.18),.215,ink,.142,n=16)
bar((0,0,1.07),(0,0,1.388),.142,sage,.194,n=16)
bar((0,0,1.338),(0,0,1.49),.071,skin)
box(0,-.157,1.21,.244,.065,.266,ink)
box(0,-.192,1.193,.117,.012,.034,gold)
for s in [-1,1]:
    bar((s*.099,-.164,1.293),(s*.103,-.088,1.397),.016,ink)
    a = (s*.17,0,1.314)
    b = (s*.266,-.068,1.082)
    c = (s*.172,-.324,1.21+s*.097)
    ball(*a,.078,.079,.081,sage)
    bar(a,b,.078,sage,.06)
    bar(b,c,.053,skin,.038)
    ball(*c,.055,.05,.072,skin)
    # Shear finger loops, hinged blades and pivot.
    for j in range(8):
        def loop(k):
            return (.17+s*.034+.029*cos(k*pi/4),-.378,1.296+.039*sin(k*pi/4))
        bar(loop(j),loop(j+1),.006,steel,n=6)
    bar((.17+s*.03,-.378,1.326),(.17,-.373,1.38),.009,steel)
    bar((.17,-.373,1.374),(.17+s*.071,-.368,1.556),.012,steel,.004)
ball(.17,-.384,1.384,.012,.009,.012,gold)
box(-.17,-.354,1.17,.022,.03,.24,ink)
for j in range(7):
    box(-.197,-.354,1.193+j*.014,.041,.013,.008,ink)
ball(0,-.016,1.578,.14,.143,.171,skin)
ball(0,.044,1.633,.176,.162,.178,hair)
# Sweep the fringe across the forehead and taper the side curls toward the ears.
fringe = bmesh.ops.create_uvsphere(bm,u_segments=12,v_segments=8,radius=1)['verts']
part(fringe,(-.058,-.095,1.703),(.066,.082,.14),hair,(1,-.15,.42))
for v in fringe:
    for f in v.link_faces:
        f.smooth = True
ball(.102,-.065,1.715,.082,.085,.064,hair)
verts = [bm.verts.new(Vector((p.x*1.14-.025,p.y+.043,p.z+1.787))) for p in knot_points]
for indices, tie in knot_faces:
    face = bm.faces.new([verts[i] for i in indices])
    face.material_index = finishes.index(sage if tie else hair)
    face.smooth = True
for s in [-1,1]:
    ball(s*.145,-.028,1.589,.043,.09,.121,hair)
    ball(s*.06,-.148,1.588,.015,.013,.022,ink,9)
    bar((s*.036,-.151,1.632),(s*.079,-.126,1.626),.007,wood,.005,n=7)
    ball(s*.146,-.088,1.484,.018,.02,.028,gold,9)
ball(0,-.155,1.547,.02,.022,.021,skin,9)
bar((-.032,-.143,1.514),(0,-.147,1.503),.007,wood)
bar((0,-.147,1.503),(.032,-.143,1.514),.007,wood)
stylist = finish("Blonde stylist")
stylist.location = (.858,-1.289,.36)

chair.rotation_euler.z = pi
chair.location = (.31,-1.315,.36)
other = chair.copy()
bpy.context.collection.objects.link(other)
other.location = (-2.2,-1.315,.36)
for item in [sign,station,stylist,chair,other]:
    item.parent = shell
# Closed facade solids only. Preserve two-sided glass and the custom stair finish.
for finish_mat in shell.data.materials:
    if finish_mat not in (glass, steel):
        finish_mat.use_backface_culling = True
save_assembly(shell,"Venue","venue.glb")
