"""Build the museum towing tractor. Blender Z up, nose along negative Y."""
import sys
from math import cos, sin, pi
import bpy
from mathutils import Vector

source, output = sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
body = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
body.location.z = .92
white = body.active_material


def finish(name, rgb, rough=.42, metal=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    inputs = m.node_tree.nodes.get('Principled BSDF').inputs
    inputs['Base Color'].default_value = (*rgb, 1)
    inputs['Roughness'].default_value = rough
    inputs['Metallic'].default_value = metal
    return m


rubber = finish('Rubber', (.018,.021,.024), .83)
steel = finish('Brushed alloy', (.42,.46,.49), .31,.63)
dark = finish('Graphite', (.055,.076,.097), .52,.24)
glass = finish('Smoked glass', (.046,.126,.174), .14,.32)
glass.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value = .42
glass.surface_render_method = 'BLENDED'
yellow = finish('Reflector', (.99,.59,.018), .33)
red = finish('Safety red', (.78,.022,.012), .32)
parts = [body]


def add(mat, bevel=0):
    o = bpy.context.object
    o.data.materials.append(mat)
    if bevel:
        b = o.modifiers.new('Rolled edge', 'BEVEL')
        b.width, b.segments = bevel, 2
        b.harden_normals = True
    parts.append(o)
    return o


def box(pos, size, mat=white, bevel=0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    o = bpy.context.object
    for v in o.data.vertices:
        v.co = [a*b for a,b in zip(v.co, size)]
    return add(mat, bevel)


def rod(a, b, r, mat, n=12):
    a,b = Vector(a),Vector(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=n, radius=r, depth=(a-b).length,
        location=(a+b)/2, rotation=(b-a).to_track_quat('Z','Y').to_euler())
    o = add(mat)
    for f in o.data.polygons:
        f.use_smooth = len(f.vertices) == 4
    return o


def prism(points, axis, low, high, mat):
    verts = []
    for end in (low, high):
        for a,b in points:
            v = [a,b]
            v.insert(axis,end)
            verts.append(v)
    n = len(points)
    faces = [list(range(n)), list(range(n,2*n))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    mesh = bpy.data.meshes.new('Formed plate')
    mesh.from_pydata(verts,[],faces)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    o = bpy.data.objects.new('Plate',mesh)
    bpy.context.collection.objects.link(o)
    mesh.materials.append(mat)
    parts.append(o)


def combine(label, items):
    bpy.ops.object.select_all(action='DESELECT')
    for o in items:
        o.select_set(True)
    bpy.context.view_layer.objects.active = items[0]
    bpy.ops.object.convert(target='MESH')
    bpy.ops.object.join()
    bpy.context.object.name = label


# Low chassis, curved wheel cutouts and flush access covers.
box((0,0,.91),(1.72,6.48,1.12), dark,.07)
for side in [-1,1]:
    y = side*2.00
    profile = [(y-.89,.27),(y-.89,1.56),(y+.89,1.56),(y+.89,.27),
               (y+.84,.27)]
    profile += [(y+.84*cos(i*pi/24),.71+.81*sin(i*pi/24)) for i in range(25)]
    profile.append((y-.84,.27))
    prism(profile,0,-1.47,1.47,white)
    box((0,side*3.1,.895),(2.94,.44,1.33),white,.045)
    for x in [-1,1]:
        box((x*1.472,side*.975,.52),(.013,.052,.13),dark,.006)
        box((x*1.482,side*.975,.49),(.012,.036,.034),yellow)
        rod((x*1.46,side*3.1,1.26),(x*1.485,side*3.1,1.26),.072,steel)
        rod((x*1.481,side*3.1,1.26),(x*1.49,side*3.1,1.26),.048,yellow)
for y in [-1.6,-.54,.54,1.6,2.66]:
    box((0,y,1.566),(2.82,1.045,.032),steel,.012)
    for x in [-.93,.93]:
        box((x,y,1.588),(.84,1.012,.025),white,.01)
        box((x,y+.39,1.605),(.20,.039,.012),dark)
    for j in range(10):
        box((0,y-.315+j*.07,1.585),(.69,.032,.009),dark)
# Front driving station and wraparound glazing.
cab_start = len(parts)
box((0,-3.54,.87),(2.54,.98,.90),white,.06)
box((0,-3.52,1.303),(2.63,1.12,.10),dark,.02)
box((0,-3.52,1.943),(2.63,1.12,.062),dark,.016)
box((0,-4.062,1.63),(.079,.06,.60),dark)
box((0,-3.04,1.625),(2.6,.18,.62),dark)
box((0,-3.92,1.372),(2.47,.24,.093),dark,.018)
for side in [-1,1]:
    box((side*1.275,-4.036,1.63),(.092,.12,.60),dark,.015)
    box((side*.672,-3.274,1.494),(.50,.115,.38),rubber,.048)
    box((side*.672,-3.275,1.727),(.30,.122,.14),rubber,.038)
    box((side*1.302,-3.48,1.63),(.066,.06,.59),dark)
box((0,-3.5,2.005),(2.77,1.25,.094),white,.04)
for side in [-1,1]:
    box((side*.653,-4.087,1.63),(1.23,.008,.568),glass)
    box((side*.647,-2.954,1.78),(1.16,.038,.295),glass,.014)
    box((side*1.321,-3.53,1.64),(.008,.93,.57),glass)
    box((side*1.34,-3.52,1.64),(.022,.035,.55),rubber)
    box((side*1.283,-3.595,.98),(.034,.768,.482),white,.015)
    box((side*1.31,-3.30,1.15),(.028,.15,.038),dark)
    rod((side*1.23,-4.05,1.9),(side*1.437,-4.19,1.9),.022,dark)
    box((side*1.43,-4.19,1.71),(.112,.084,.385),rubber,.035)
    box((side*1.43,-4.141,1.71),(.091,.018,.349),steel,.008)
    rod((side*.21,-4.115,1.315),(side*.68,-4.115,1.50),.013,rubber)
    rod((side*.49,-4.122,1.47),(side*1.09,-4.122,1.56),.018,rubber)
    for k in range(2):
        box((side*1.353,-3.65,.38+.185*k),(.212,.75,.062),steel,.014)
# Front helm, inclined toward the left seat.
rod((-.672,-3.93,1.35),(-.672,-3.766,1.505),.033,dark)
bpy.ops.mesh.primitive_torus_add(major_radius=.167,minor_radius=.017,major_segments=32,
    minor_segments=8,location=(-.672,-3.766,1.505),rotation=(-.81,0,0))
add(rubber)
for i in range(3):
    a = 2*pi*i/3
    rod((-.672,-3.766,1.505),(-.672+.167*cos(a),-3.766+.115*sin(a),1.505-.121*sin(a)),.012,dark)
# Fit the complete cab and mirrors to the specified height above the step.
for o in parts[cab_start:]:
    scale = (1.755-.30)/(2.052-.30)
    for vertex in o.data.vertices:
        world = o.matrix_basis @ vertex.co
        world.z = .30 + (world.z-.30)*scale
        vertex.co = o.matrix_basis.inverted() @ world
box((0,-4.036,.856),(1.05,.026,.29),dark,.012)
for i in range(6):
    box((0,-4.055,.758+.038*i),(.965,.024,.014),steel)
for side in [-1,1]:
    box((side*.913,-4.038,.86),(.54,.022,.296),steel,.01)
    box((side*.913,-4.054,.86),(.495,.021,.252),white,.008)
    box((side*.913,-4.073,.932),(.145,.019,.035),dark,.008)
    box((side*1.27,-4.051,.806),(.063,.044,.23),red,.018)
    for i in range(5):
        box((side*1.475,-.35+i*.135,1.22),(.015,.073,.098),dark,.007)
# Rear control platform, lamps, tow pins and hazard stripes.
box((0,3.717,.48),(2.92,.81,.41),white,.04)
box((0,3.71,.69),(2.82,.74,.033),dark)
box((.81,3.63,.949),(.60,.54,.51),white,.04)
rod((.81,3.62,1.18),(.81,3.68,1.40),.043,dark)
bpy.ops.mesh.primitive_torus_add(major_radius=.182,minor_radius=.018,major_segments=32,
    minor_segments=8,location=(.81,3.68,1.4),rotation=(.35,0,0))
add(rubber)
for i in range(3):
    a=i*2*pi/3
    rod((.81,3.68,1.4),(.81+.18*cos(a),3.68+.17*sin(a),1.4+.062*sin(a)),.012,dark)
for x in [-.93,.93]:
    box((x,3.327,1.28),(.81,.048,.42),dark,.021)
    for j in range(6):
        box((x,3.357,1.14+.055*j),(.68,.012,.014),rubber)
    rod((x,3.06,1.60),(x,3.06,1.715),.065,yellow)
for side in [-1,1]:
    y=side*4.101
    box((0,y,.477),(2.96,.122,.39),yellow,.021)
    for j in range(14):
        x=-1.38+j*.198
        d=.088 if x<0 else -.088
        prism([(x,.291),(x+.098,.291),(x+.098+d,.661),(x+d,.661)],1,y-.067,y+.067,rubber)
    for x in [-1.118,1.118]:
        box((x,y+side*.078,.485),(.34,.051,.267),dark,.023)
        for dx in [-.083,.083]:
            rod((x+dx,y+side*.097,.488),(x+dx,y+side*.115,.488),.062,red if side>0 or dx<0 else white,20)
    for z in [.38,.585]:
        box((0,side*4.265,z),(.32,.30,.066),red,.025)
    rod((0,side*4.33,.293),(0,side*4.33,.72),.054,steel)
    rod((0,side*4.33,.69),(0,side*4.33,.742),.078,red)
def wheel(x, y):
    """Turn a tyre, recessed rim and cap around one common axle."""
    side = 1 if x > 0 else -1
    profile = [
        (-.25,.04,0), (-.25,.61,0), (-.216,.68,0), (-.165,.71,0),
        (-.091,.71,0), (-.078,.69,0), (-.065,.71,0),
        (.065,.71,0), (.078,.69,0), (.091,.71,0), (.165,.71,0), (.224,.687,0), (.268,.61,0), (.276,.51,0),
        (.258,.395,0), (.278,.385,1), (.28,.347,1), (.238,.318,2),
        (.237,.291,1), (.269,.26,1), (.269,.14,1), (.314,.121,1),
        (.322,.04,1)]
    count = 32
    verts, faces = [], []
    for i,(offset,radius,_) in enumerate(profile):
        for j in range(count):
            angle = 2*pi*j/count
            verts.append((offset,radius*cos(angle),radius*sin(angle)))
            if i:
                a = (i-1)*count+j
                b = (i-1)*count+(j+1)%count
                faces.append((a,b,b+count,a+count))
    mesh = bpy.data.meshes.new("Recessed road wheel")
    mesh.from_pydata(verts,[],faces)
    for mat in (rubber,steel,dark):
        mesh.materials.append(mat)
    for f in mesh.polygons:
        f.material_index = profile[f.index//count+1][2]
        f.use_smooth = True
    o = bpy.data.objects.new("Wheel",mesh)
    bpy.context.collection.objects.link(o)
    o.location = (x,y,.71)
    if x < 0:
        o.rotation_euler.z = pi
    parts.append(o)
    rod((x-.245,y,.71),(x+.245,y,.71),.09,dark,16)
    rod((x+.305*side,y,.71),(x+.324*side,y,.71),.055,steel,16)


combine('Aircraft towing tractor',parts)
for side in [-1,1]:
    for y in [-2,2]:
        parts.clear()
        x=side*1.16
        wheel(x, y)
        for j in range(10):
            a=j*pi/5
            z=.71+.216*sin(a)
            rod((x+side*.263,y+.216*cos(a),z),(x+side*.301,y+.216*cos(a),z),.026,dark,6)
        combine('Wheel',parts)
bpy.ops.export_scene.gltf(filepath=output,export_format='GLB',export_yup=True)
