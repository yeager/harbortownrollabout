"""Blender 5.3, run from game root with blender -b -P tools/build_harly.py."""
import bpy, bmesh
from math import sin, cos, pi, tau, radians
from mathutils import Vector
from pathlib import Path
from collections import defaultdict

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path.cwd()
bpy.context.preferences.filepaths.save_version = 0
groups = defaultdict(lambda: ([], []))
def finish(name, rgb, metal, rough, glow=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes.get('Principled BSDF')
    m.diffuse_color = (*rgb,1)
    for k,v in [('Base Color',m.diffuse_color),('Metallic',metal),('Roughness',rough),
                ('Emission Color',m.diffuse_color),('Emission Strength',glow)]:
        b.inputs[k].default_value = v
    return m

red = finish('Oxblood candy',(.48,.017,.013),.42,.22)
gold = finish('Champagne inlay',(.94,.58,.21),.55,.27)
steel = finish('Machined alloy',(.5,.52,.56),.62,.36)
chrome = finish('Nickel chrome',(.86,.88,.92),.78,.16)
black = finish('Enamel',(.014,.019,.022),.32,.27)
iron = finish('Graphite cast',(.047,.051,.056),.48,.5)
rubber = finish('Tyre',(.015,.016,.018),0,.76)
hide = finish('Saddle leather',(.045,.019,.012),0,.56)
lamp = finish('Headlight',(.92,.9,.72),.16,.19,.5)
tail = finish('Ruby',(.65,.006,.003),.2,.22,.35)
amber = finish('Amber',(.95,.19,.008),.16,.24)
def node(name, p):
    ob = bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(ob)
    ob.location = p
    ob.empty_display_size = .02
    return ob

steering = False
def skin(m, rings, label='', parent=None, closed=False):
    vs,fs = groups[parent or (fork if steering else None),label or m.name,m]
    n = len(rings[0])
    start = len(vs)
    for row in rings:
        vs.extend(row)
    for i in range(len(rings) if closed else len(rings)-1):
        a,b = start+i*n,start+((i+1)%len(rings))*n
        for j in range(n):
            k = (j+1)%n
            fs.append((a+j,a+k,b+k,b+j))
    if not closed:
        fs.extend([tuple(range(start,start+n)),tuple(range(len(vs)-n,len(vs)))])

def angles(n):
    return [tau*i/n for i in range(n)]

def tube(m, pts, r, n=12, label='', parent=None):
    pts = list(map(Vector,pts))
    rows = []
    u = None
    for i,p in enumerate(pts):
        d = (pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized()
        u = d.orthogonal().normalized() if u is None else (u-d*u.dot(d)).normalized()
        v = d.cross(u)
        radius = r[i] if isinstance(r,list) else r
        rows.append([p+radius*(u*cos(a)+v*sin(a)) for a in angles(n)])
    skin(m,rows,label,parent)

def line(m,a,b,r,*args):
    tube(m,[a,b],r,*args)

def loft(m,stations,power=1,label=''):
    def f(x): return abs(x)**power * (-1 if x<0 else 1)
    skin(m,[[(w*f(cos(a)),y,z+h*f(sin(a))) for a in angles(40)] for y,z,w,h in stations],label)

fork = node("Harly fork",(0,-.52,0))
for front,y,r,w in [(True,-.8325,.341,.08),(False,.8325,.349,.12)]:
    wheel = node('Rolling wheel '+('front' if front else 'rear'),(0,y,r))
    def lathe(m, profile,label=''):
        skin(m,[[(x,s*cos(a),s*sin(a)) for a in angles(64)] for x,s in profile],label,wheel,True)
    lathe(rubber,[(w*cos(a),(.223+r)/2+(r-.223)*.5*sin(a)) for a in angles(24)],'Road tire')
    lathe(steel,[(-.032,.04),(-.019,.199),(-w*.68,.223),(-w*.65,.24),(w*.65,.24),(w*.68,.223),(.019,.199),(.032,.04)])
    line(iron,(-w,0,0),(w,0,0),.052,32,'Hub',wheel)
    for s in (-1,1):
        for x,t,rad in [(w*.68,.231,.008),(.023,.195,.005),(.032,.063,.006)]:
            lathe(chrome,[(s*x+rad*cos(a),t+rad*sin(a)) for a in angles(8)])
        for a in angles(18):
            line(black,(s*.019,.177*cos(a),.177*sin(a)),(s*.025,.177*cos(a),.177*sin(a)),.013,10,'Wheel ports',wheel)
        x = s*(w+.012)
        if s == 1:
            lathe(steel,[(x-.004,.071),(x-.004,.146),(x+.004,.146),(x+.004,.071)])
            for a in angles(32):
                line(iron,(x,.133*cos(a),.133*sin(a)),(x+.008,.133*cos(a),.133*sin(a)),.004,6,'Rotor perforations',wheel)
        line(chrome,(x-s*.015,0,0),(x+s*.039,0,0),.029,16,'Axle nut',wheel)
    steering = front
    if front:
        wheel.parent = fork
        wheel.location -= fork.location
    # Folded mudguard, with a returned lip on each side.
    rows=[]
    for i in range(49):
        a = radians((-57 if front else -73)+i*(125 if front else 132)/48)
        rows.append([(w*1.21*cos(b),y+t*sin(a),r+t*cos(a)) for t0 in [.016,.009]
                     for j in (range(17) if t0==.016 else reversed(range(17)))
                     for b in [j*pi/16] for t in [r+t0-.041*(1-sin(b))]])
    skin(red,rows,'Rolled fenders')
    for s in [-1,1]:
        line(steel,(s*(w+.032),y,r),(s*(w+.032),y+.088,r+.293),.012)
        if not front:
            for z in [.17,.52]:
                line(black,(s*.149,.09,z),(s*.149,y,r),.028)
            line(chrome,(s*.148,.29,.49),(s*.148,.82,.657),.019)
        else:
            x=s*.112
            tube(chrome,[(x,y+.61*t,r+t) for t in [-.028,0,.255,.265,.29,.31,.615,.625]],
                 [.027,.039,.039,.035,.034,.049,.049,.043],32)
            line(black,(x,y+.16,.61),(x,y+.175,.632),.042,24)
for s in [-1,1]:
    x=s*.117
    tube(black,[(x,-.44,.817),(x,-.49,.38),(x,-.43,.16),(x,.23,.16),(x,.48,.53),(x,.21,.65),(x,-.44,.817)],.029)
    line(chrome,(s*.12,-.18,.212),(s*.304,-.18,.212),.016)
    line(rubber,(s*.205,-.18,.213),(s*.311,-.18,.213),.023)
    node('Peg'+('Left' if s>0 else 'Right'),(s*.26,-.18,.215))
    steering = True
    tube(chrome,[(0,-.466,.94),(s*.12,-.466,.947),(s*.19,-.428,1.016),(s*.27,-.354,1.038),(s*.47,-.233,1.029)],.016,16)
    line(rubber,(s*.34,-.312,1.035),(s*.475,-.23,1.029),.022,20)
    grip = node('Grip'+('Left' if s>0 else 'Right'),(s*.404,-.27,1.033))
    grip.parent = fork
    grip.location -= fork.location
    line(iron,(s*.30,-.338,1.037),(s*.339,-.312,1.037),.034)
    line(chrome,(s*.31,-.34,1.03),(s*.46,-.297,1.017),.008)
    line(chrome,(s*.316,-.342,1.047),(s*.365,-.392,1.147),.007)
    for m,dy,rad in [(chrome,0,.054),(steel,.013,.049)]:
        line(m,(s*.365,-.408+dy,1.147),(s*.365,-.392+dy,1.147),rad,32)
    line(chrome,(s*.121,-.506,.856),(s*.213,-.506,.856),.012)
    for yy,zz in [(-.515,.856),(1.095,.568)]:
        steering = yy < 0
        line(black,(s*.126,yy+.018,zz),(s*.206,yy+.018,zz),.017)
        line(amber,(s*.206,yy-.019,zz),(s*.206,yy+.04,zz),.031,20,'Harly indicator lens '+str(yy)+' '+str(s))
loft(red,[(-.497,.796,.045,.045),(-.45,.798,.136,.092),(-.389,.793,.172,.12),(-.31,.793,.19,.128),(-.19,.783,.185,.126),(-.08,.761,.164,.108),(.054,.719,.105,.068),(.119,.684,.045,.035)],.85,'Teardrop tank')
for s in [-1,1]:
    tube(gold,[(s*x,y,z) for x,y,z in [(.138,-.45,.80),(.174,-.389,.798),(.192,-.31,.788),(.187,-.19,.774),(.166,-.08,.751),(.106,.054,.712)]],.004)
    line(chrome,(s*.181,-.251,.813),(s*.201,-.251,.813),.057,40)
    line(black,(s*.201,-.251,.813),(s*.205,-.251,.813),.049,40)
    text=bpy.data.curves.new('Tank script','FONT')
    text.body='HARLY\nDUNDERSSON'
    text.align_x=text.align_y='CENTER'
    text.size=.014
    text.extrude=.0006
    text.materials.append(gold)
    ob=bpy.data.objects.new('Tank badge',text)
    bpy.context.collection.objects.link(ob)
    ob.location=(s*.206,-.251,.813)
    ob.rotation_euler=(pi/2,0,s*pi/2)
    bpy.context.view_layer.objects.active=ob
    bpy.ops.object.convert(target='MESH')
line(chrome,(0,-.26,.905),(0,-.26,.932),.059,40)
line(black,(0,-.26,.930),(0,-.26,.935),.051,40)
line(gold,(0,-.26,.937),(.031,-.28,.937),.002)
loft(hide,[(.044,.676,.059,.03),(.114,.655,.105,.039),(.233,.636,.166,.039),(.31,.645,.176,.045),(.382,.682,.165,.062),(.449,.731,.14,.054),(.57,.763,.12,.038),(.75,.777,.11,.033),(.815,.769,.086,.02)],.73)
node('RiderSeat',(0,.203,.676))
loft(black,[(.055,.43,.144,.146),(.34,.436,.148,.173),(.45,.53,.115,.084)],.45)
# Crankcase and two finned cylinder banks, 45 degrees apart.
line(iron,(-.157,-.062,.319),(.157,-.062,.319),.149,48)
for s in [-1,1]:
    for x,rad,m in [(.147,.134,chrome),(.164,.113,black),(.173,.084,steel)]:
        line(m,(s*x,-.062,.319),(s*(x+.021),-.062,.319),rad,40)
    def bank(t,x=0):
        return (x,-.062+s*.383*t,.319+.924*t)
    line(black,bank(.095),bank(.343),.103,32)
    for i in range(12):
        t=.123+.017*i
        line(steel,bank(t),bank(t+.005),.116,32)
    tube(chrome,[bank(t) for t in [.317,.328,.376,.39]],[.109,.121,.121,.097],12)
    for shift in [-.036,.036]:
        tube(chrome,[(x,y+shift,z) for x,y,z in [bank(.098,-.098),bank(.327,-.119)]],.008)
    for a in angles(8):
        line(steel,(s*.182,-.062+.1*cos(a),.319+.1*sin(a)),(s*.191,-.062+.1*cos(a),.319+.1*sin(a)),.007,6)
    z=.206 if s<0 else .30
    tube(chrome,[bank(.294,-.065),(-.148,-.062+s*.23,.565),(-.194,-.062+s*.275,.52),(-.204,-.062+s*.275,z+.076),(-.208,-.008+s*.275,z),(-.208,.42,z)],.032,24)
    tube(chrome,[(-.208,y,z) for y in [.31,.39,.935,.96]],[.032,.044,.044,.042],32)
    line(black,(-.208,.959,z),(-.208,.963,z),.035,32)
line(chrome,(-.123,-.079,.508),(-.209,-.079,.508),.105,48)
line(black,(-.209,-.079,.508),(-.214,-.079,.508),.082,48)
line(chrome,(-.214,-.079,.508),(-.217,-.079,.508),.061,48)
steering = True
loft(chrome,[(-.684,.856,.119,.101),(-.617,.858,.157,.122),(-.50,.864,.154,.115),(-.445,.865,.106,.08)],.65)
for m,y,r in [(black,-.693,.101),(chrome,-.706,.094),(lamp,-.714,.082)]:
    line(m,(0,y+.016,.856),(0,y,.856),r,48,'Headlamp optic' if m==lamp else '')
line(chrome,(-.08,-.715,.856),(.08,-.715,.856),.006)
steering = False
line(iron,(-.124,1.094,.561),(.124,1.094,.561),.036)
line(tail,(-.072,1.119,.568),(.072,1.119,.568),.032,24,'Tail lens')
for (parent,label,m),(vs,fs) in groups.items():
    mesh=bpy.data.meshes.new(label)
    mesh.from_pydata(vs,[],fs)
    assert not mesh.validate(),label
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    assert all(e.is_manifold for e in bm.edges),label
    for f in bm.faces: f.smooth=True
    for e in bm.edges: e.smooth=e.calc_face_angle()<.66
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(m)
    if label == "Rolled fenders":
        mesh.materials.append(gold)
        for face in mesh.polygons:
            if face.index < 48*34 and face.index % 34 in (16,33): face.material_index = 1
    ob=bpy.data.objects.new(label,mesh)
    bpy.context.collection.objects.link(ob)
    ob.parent=parent
    if parent == fork: ob.location = -fork.location
bpy.ops.wm.save_as_mainfile(filepath=str(out/'source_blender/harly.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'vehicles/harly.glb'),export_format='GLB',export_yup=True)
