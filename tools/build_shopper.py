"""Build a vintage open-sided shopping tricycle (Blender coordinates, nose at -Y)."""
import math
import os
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

project = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(project / 'tools'))
import build_vehicles as v

v.clear_scene()
root = bpy.data.objects.new("Shopping tricycle", None)
bpy.context.collection.objects.link(root)
red = v.material("Cherry red moulded shell", (.55,.021,.027),0.0,.36)
vinyl = v.material("Saddle vinyl", (.032,.028,.027),0,.6)
glass = v.material("Clear curved acrylic", (.65,.81,.86),.06,.15)
next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value=.26
mirror_glass = v.material("Silvered mirror glass", (.53,.61,.65),.85,.15)
amber = v.material("Amber indicator", (.95,.24,.015),.05,.25)
def box(name,pos,size,material,bevel=.018):
    return v.cube(name,pos,size,material,min(bevel,.36*min(size)),root)

def tube(name,a,b,radius,material):
    axis=Vector(b)-Vector(a)
    rod=v.cylinder(name,(Vector(a)+Vector(b))/2,radius,axis.length,material,False,16,root)
    rod.rotation_euler=axis.to_track_quat('Z','Y').to_euler()
    return rod

def nose_lamp(name,y,z,radius,depth,material):
    lamp=v.cylinder(name,(0,y,z),radius,depth,material,False,48,root)
    lamp.rotation_euler.x=math.pi/2

def panel_section(y, width, bottom, shoulder, crown):
    height = crown - bottom
    return [(x*width,y,bottom+h*height) for x,h in [
        (-.93,0),(-1,.14),(-1,.77),(-.94,.92),(-.72,.99),(0,1),
        (.72,.99),(.94,.92),(1,.77),(1,.14),(.93,0)]]

chassis = v.mesh_from_rings("Pressed chassis",[
    (-1.150,.332,.202,.46,.52),(-1.144,.352,.196,.46,.521),
    (-1.129,.371,.191,.467,.524),(-1.102,.391,.187,.477,.534),
    (-1.067,.414,.183,.492,.550),(-1.017,.444,.179,.509,.571),
    (-.94,.47,.17,.53,.59),(-.66,.46,.20,.50,.57),
],red,root,.012,panel_section)
v.mesh_from_rings("Seat pedestal and rear deck",[(.005,.42,.21,.50,.55),(.42,.425,.22,.52,.56),(.78,.385,.23,.51,.54),
    (1.02,.345,.24,.50,.525),(1.16,.315,.25,.48,.51)],red,root,.018,panel_section)
# The central lamp sits on a flat panel. Close-set sections roll its outer
# corners back into the sloping cheeks without narrowing the footwell.
bonnet = v.mesh_from_rings("Tilting wedge front",[(-1.18,.303,.428,.54,.65),
    (-1.174,.337,.422,.54,.654),(-1.157,.365,.421,.545,.661),
    (-1.127,.388,.427,.554,.671),(-1.06,.427,.44,.57,.69),
    (-.46,.47,.51,.80,.92),(-.25,.43,.54,.85,.95)],red,root,.015,panel_section)
# Hollow the underside from the driver side, keeping the outer cheeks and bonnet skin.
cutter = box("Footwell cavity",(0,-.35,.41),(.76,.60,.70),v.BLACK,.025)
bpy.context.view_layer.objects.active = bonnet
cut = bonnet.modifiers.new("Recess for knees and boots", 'BOOLEAN')
cut.operation = 'DIFFERENCE'
cut.object = cutter
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(cutter,do_unlink=True)
box("Pressed footwell floor",(0,-.315,.211),(.82,.73,.044),red,.018)
box("Rubber foot mat",(0,-.315,.238),(.765,.64,.010),v.RUBBER,.005)
# Raised diagonal treads leave a clear center channel and sweep grit toward the door.
tread_rubber = v.material("Textured foot mat rubber", (.056,.054,.050), 0.0, .86)
for side in (-1, 1):
    for index in range(10):
        y = -.554 + index * .048
        rings = []
        for x, sweep, scale in ((.091, 0, .45), (.113, .010, 1.0),
                                (.310, .062, 1.0), (.337, .071, .45)):
            rings.append([
                (side*x, y+sweep+dy*scale, .241+(z-.241)*scale)
                for dy, z in ((-.011,.240), (.011,.240), (.012,.245),
                              (.007,.251), (-.007,.251), (-.012,.245))
            ])
        v.profile_loft("Floor mat traction rib", rings, tread_rubber, root, unwrap=True)
fixed_parts = set(root.children) - {bonnet}
# Reinforcing returns frame the footwell opening on the underside of the lifted shell.
for side in (-1,1):
    return_rings = []
    for y,x,z in ((-.70,.351,.492),(-.60,.382,.508),(-.48,.402,.529),
                  (-.36,.399,.544),(-.266,.386,.551)):
        return_rings.append([(side*(x+dx),y,z+dz) for dx,dz in
                             ((-.012,0),(-.010,-.011),(.008,-.013),(.014,-.006),(.014,.008))])
    v.profile_loft("Bonnet footwell edge return",return_rings,red,root)
    box("Bonnet rubber stop",(side*.391,-.342,.532),(.030,.038,.017),v.RUBBER,.005)
# The rubber seat follows the bonnet; the spun bezel wraps around the glass edge.
for name, finish, section in [
    ("Headlight rubber gasket", v.RUBBER,
     [(.095,-1.179),(.108,-1.179),(.107,-1.189),(.103,-1.194),(.095,-1.194)]),
    ("Chrome headlight bezel", v.METAL,
     [(.094,-1.188),(.102,-1.188),(.102,-1.199),(.099,-1.207),
      (.093,-1.211),(.085,-1.211),(.084,-1.207),(.087,-1.202),(.090,-1.194)]),
]:
    angles = [math.tau*i/64 for i in range(64)]
    rings = [[(radius*math.cos(angle), y, .58+radius*math.sin(angle))
              for angle in angles] for radius,y in section+[section[0]]]
    v.profile_loft(name,rings,finish,root,close_ends=False)
# Flutes are part of one lens mesh so the driving light still has one emitter.
lens_radius = .085
vertices = [(-lens_radius,-1.208,.58)]
faces = []
columns, rows = 64, 12
for column in range(1, columns):
    u = 2*column/columns-1
    half_height = math.sqrt(1-u*u)
    for row in range(rows+1):
        h = half_height*(2*row/rows-1)
        dome = max(0,1-u*u-h*h)
        flute = .002*(1-math.cos(math.tau*column/4))*math.sqrt(dome)
        vertices.append((lens_radius*u,-1.208-.012*dome-flute,.58+lens_radius*h))
        index = len(vertices)-1
        if row:
            if column == 1:
                faces.append((0,index-1,index))
            else:
                faces.append((index-rows-2,index-1,index,index-rows-1))
tip = len(vertices)
vertices.append((lens_radius,-1.208,.58))
for row in range(rows):
    faces.append((tip-rows-1+row,tip,tip-rows+row))
mesh = bpy.data.meshes.new("Fluted glass reflector lens")
mesh.from_pydata(vertices, [], faces)
mesh.materials.append(v.material("Fluted headlamp glass",(.46,.53,.52),.38,.20))
# Alternating reflector highlights remain readable when the flutes are subpixel.
reflection = mesh.color_attributes.new(name="Reflector",type="FLOAT_COLOR",domain="POINT")
for vertex, sample in zip(mesh.vertices, reflection.data):
    u = vertex.co.x / lens_radius
    height = (vertex.co.z-.58) / lens_radius
    ridge = .5 + .5*math.cos(math.pi*8*u)
    radius_squared = u*u+height*height
    centre = max(0.0,1-radius_squared)
    # Keep the optical centre bright while the inner lip reads as a darker ring.
    edge = max(0.0,min(1.0,(1-radius_squared)*6))
    reflector = .19+.24*centre+.32*ridge
    tone = .14+edge*reflector
    sample.color = (tone,tone*.97,tone*.90,1)
shader = mesh.materials[0].node_tree
color = shader.nodes.new("ShaderNodeVertexColor")
color.layer_name = reflection.name
shader.links.new(color.outputs["Color"],next(n for n in shader.nodes if n.type=="BSDF_PRINCIPLED").inputs["Base Color"])
lens = bpy.data.objects.new("Headlight lens",mesh)
bpy.context.collection.objects.link(lens)
lens.parent = root
horn_profile = [(.052,-1.145),(.061,-1.145),(.061,-1.162),
                (.058,-1.170),(.055,-1.173),(.049,-1.173),(.047,-1.167)]
horn_rings = [[(radius*math.cos(math.tau*i/48), y, .33+radius*math.sin(math.tau*i/48))
               for i in range(48)] for radius,y in horn_profile]
v.profile_loft("Horn grille rolled rim",horn_rings+[horn_rings[0]],v.METAL,root,close_ends=False)
nose_lamp("Horn grille recess",-1.153,.33,.051,.008,v.BLACK)
for index in range(-3,4):
    offset = index*.012
    half_height = math.sqrt(.049**2-offset**2)
    box("Horn grille vertical slat",(offset,-1.166,.33),
        (.0035,.006,2*half_height),v.METAL,.001)
for height in (-.020,.020):
    half_width = math.sqrt(.049**2-height**2)
    tube("Horn grille backing rail",(-half_width,-1.162,.33+height),
         (half_width,-1.162,.33+height),.002,v.DARK)

# The screen bows toward the nose at its centre and narrows under the roof.
def screen_point(u,t):
    return (u*(.418-.026*t),-.43+.33*t+.09*u*u,.916+.603*t-.018*u*u)
screen_columns, screen_rows = 41, 13
verts = [screen_point(2*i/(screen_columns-1)-1,j/(screen_rows-1))
         for j in range(screen_rows) for i in range(screen_columns)]
faces = [(a,a+1,a+1+screen_columns,a+screen_columns)
         for j in range(screen_rows-1) for i in range(screen_columns-1)
         for a in [j*screen_columns+i]]
mesh=bpy.data.meshes.new("Windscreen sheet")
mesh.from_pydata(verts,[],faces)
mesh.materials.append(glass)
screen=bpy.data.objects.new("Wraparound windscreen",mesh)
bpy.context.collection.objects.link(screen)
screen.parent=root
for f in mesh.polygons: f.use_smooth=True
# A continuous rubber channel follows all four edges of the curved acrylic.
edges = ([screen_point(i/20,0) for i in range(-20,20)] +
         [screen_point(1,j/12) for j in range(12)] +
         [screen_point(i/20,1) for i in range(20,-20,-1)] +
         [screen_point(-1,j/12) for j in range(12,0,-1)])
seal_path = [Vector(point) for point in edges]
seal_rings = []
for i, point in enumerate(seal_path):
    tangent = (seal_path[(i+1)%len(seal_path)]-seal_path[i-1]).normalized()
    across = tangent.cross(Vector((0,1,0))).normalized()
    depth = across.cross(tangent).normalized()
    seal_rings.append([point + across*(.013*math.cos(math.tau*j/12)) +
                       depth*(.010*math.sin(math.tau*j/12)) for j in range(12)])
v.profile_loft("Continuous windscreen seal",seal_rings+[seal_rings[0]],v.RUBBER,root,close_ends=False)
roof_sections = [
    (-.138,.365,1.490,1.510,1.540),(-.130,.386,1.489,1.513,1.548),
    (-.110,.404,1.493,1.522,1.554),(.02,.425,1.50,1.55,1.57),
    (.29,.428,1.54,1.57,1.59),(.45,.416,1.568,1.588,1.603),
    (.49,.400,1.577,1.590,1.604),(.502,.383,1.580,1.590,1.601),
]
v.mesh_from_rings("Overhanging canopy",roof_sections,red,root,.006,panel_section)
# An inset finishing strip closes the underside between the molded edges.
roof_trim = [(y,width-.009,bottom-.009,bottom,bottom+.007)
             for y,width,bottom,_,_ in roof_sections]
v.mesh_from_rings("Canopy lower finishing strip",roof_trim,v.DARK,root,.003,panel_section)
for side in (-1,1):
    # Front edge follows the screen. The trailing edge flares into the roof.
    pillar_rings = []
    for t, depth in ((0,.10),(.25,.092),(.58,.087),(.78,.10),(.90,.15),(.97,.24),(1,.31)):
        x,y,z = screen_point(side,t)
        pillar_rings.append([(x+side*dx,y+dy,z+dz) for dx,dy,dz in
                             ((-.012,0,0),(.018,0,0),(.018,depth,.026*t),(-.012,depth,.026*t))])
    faces = [(0,3,2,1)]
    for row in range(len(pillar_rings)-1):
        for corner in range(4):
            a = row*4+corner
            b = row*4+(corner+1)%4
            faces.append((a,b,b+4,a+4))
    faces.append((24,25,26,27))
    pillar_mesh = bpy.data.meshes.new("Moulded screen surround")
    pillar_mesh.from_pydata([point for ring in pillar_rings for point in ring], [],
                            [face if side > 0 else face[::-1] for face in faces])
    pillar_mesh.materials.append(red)
    pillar = bpy.data.objects.new("Swept canopy pillar",pillar_mesh)
    bpy.context.collection.objects.link(pillar)
    pillar.parent = root
    edge = pillar.modifiers.new("Rounded moulding", 'BEVEL')
    edge.width = .007
    edge.segments = 3
    box("Mirror mounting pad",(side*.409,-.421,.919),(.046,.053,.025),v.RUBBER,.008)
    tube("Mirror stem",(side*.415,-.421,.923),(side*.507,-.445,1.057),.008,v.METAL)
    tube("Mirror adjustment joint",(side*.507,-.445,1.048),(side*.507,-.445,1.064),.014,v.DARK)
    # Rounded shells taper toward the front, with the silvered pane inside the rear lip.
    for name, finish, sections in [
        ("Wing mirror shell", v.DARK,
         [(-.478,.036,.024),(-.469,.055,.035),(-.446,.061,.038),
          (-.430,.059,.037),(-.427,.054,.032),(-.432,.049,.028),(-.437,.048,.027)]),
        ("Wing mirror glass", mirror_glass,
         [(-.438,.048,.027),(-.432,.050,.029),(-.430,.046,.026)]),
    ]:
        rings = []
        for y,width,height in sections:
            ring = []
            for i in range(48):
                angle = math.tau*i/48
                x, z = math.cos(angle), math.sin(angle)
                ring.append((side*.513+width*math.copysign(abs(x)**.65,x),
                             y,1.084+height*math.copysign(abs(z)**.65,z)))
            rings.append(ring)
        v.profile_loft(name,rings,finish,root)
    mount = box("Front indicator mounting arm",(side*.343,-1.151,.544),
                (.096,.046,.021),v.DARK,.006)
    mount.rotation_euler.z = side*.23
    box("Front indicator housing",(side*.380,-1.163,.544),(.103,.053,.060),v.DARK,.012)
    box("Front amber indicator",(side*.380,-1.193,.544),(.092,.025,.049),amber,.009)
# Both the arm and rubber blade sit on the outside of the bowed screen.
def wiper_point(u, t):
    return Vector(screen_point(u, t)) + Vector((0, -.018, 0))

pivot = wiper_point(-.58, 1.0)
blade_joint = wiper_point(-.09, .65)
spindle_base = Vector(screen_point(-.58, 1.0))
tube("Wiper spindle boot", spindle_base, spindle_base.lerp(pivot,.54), .024, v.RUBBER)
tube("Wiper spindle", spindle_base.lerp(pivot,.35), pivot, .018, v.METAL)
tube("Wiper spindle cap",pivot,pivot+Vector((0,-.008,0)),.013,v.DARK)
arm_axis = blade_joint - pivot
wiper_finish = v.material("Wiper arm satin finish",(.093,.103,.108),.46,.46)
arm = box("Wiper arm",(pivot+blade_joint)*.5,(.009,.008,arm_axis.length),
          wiper_finish,.002)
arm.rotation_euler = arm_axis.to_track_quat('Z','Y').to_euler()
joint = tube("Wiper blade swivel",blade_joint+Vector((0,-.006,0)),
             blade_joint+Vector((0,-.016,0)),.009,v.METAL)
bpy.context.view_layer.update()
v.attach(joint,arm)
for label,start,end in (
    ("Wiper blade lower",wiper_point(.15,.45),blade_joint),
    ("Wiper blade upper",blade_joint,wiper_point(-.33,.85)),
):
    carrier = tube(label,start,end,.0065,v.DARK)
    rubber_offset = Vector((0,.006,0))
    rubber = tube("Wiper rubber edge",start+rubber_offset,end+rubber_offset,.0045,v.BLACK)
    bpy.context.view_layer.update()
    v.attach(rubber,carrier)
# The bonnet, windscreen and roof lift as one shell about the nose.
hinge_center = Vector((0,-1.065,.44))
hinge_pocket = box("Hinge pocket cutter",(0,-1.040,.521),(.184,.130,.204),v.BLACK,.013)
hinge_pocket.rotation_euler.z = math.atan2(.57,.82)
bpy.context.view_layer.objects.active = chassis
hinge_cut = chassis.modifiers.new("Recess for canopy hinge", "BOOLEAN")
hinge_cut.operation = "DIFFERENCE"
hinge_cut.object = hinge_pocket
bpy.ops.object.modifier_apply(modifier=hinge_cut.name)
bpy.data.objects.remove(hinge_pocket,do_unlink=True)
hinge_axis = Vector((.82,.57,0)).normalized()
tube("Canopy hinge sleeve",hinge_center-.043*hinge_axis,
     hinge_center+.043*hinge_axis,.023,v.METAL)
box("Canopy hinge upper leaf",hinge_center+Vector((0,0,.018)),(.137,.064,.024),v.DARK,.006)
moving_parts = set(root.children) - fixed_parts
hinge = bpy.data.objects.new("EntryHinge",None)
bpy.context.collection.objects.link(hinge)
hinge.parent = root
hinge.location = hinge_center
for part in moving_parts:
    part.parent = hinge
    part.location -= hinge.location
tube("Canopy fixed hinge pin",hinge_center-.072*hinge_axis,
     hinge_center+.072*hinge_axis,.011,v.METAL)
for side in (-1,1):
    bearing = hinge_center+side*.057*hinge_axis
    tube("Canopy pivot bearing",bearing-.011*hinge_axis,bearing+.011*hinge_axis,.026,v.DARK)
    box("Canopy hinge chassis foot",bearing-Vector((0,0,.027)),(.042,.036,.028),v.DARK,.006)
welt = v.material("Ivory seat piping", (.72,.62,.44), 0,.52)
# Keep the seating height and round the cushion outward toward the stitched edge.
cushion_rings = []
for z, width, length in (
    (.550,.268,.170),(.557,.290,.190),(.574,.303,.202),
    (.589,.305,.207),(.594,.307,.208),(.599,.305,.207),
    (.615,.298,.200),(.632,.276,.179),(.641,.227,.139),
):
    corner = .066
    ring = []
    for side, end, start in ((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
        for step in range(7):
            angle = math.radians(start + step*15)
            ring.append((side*(width-corner)+corner*math.cos(angle),
                         .18+end*(length-corner)+corner*math.sin(angle),z))
    cushion_rings.append(ring)
cushion = v.profile_loft("Seat cushion",cushion_rings,vinyl,root,unwrap=True)
cushion.data.materials.append(welt)
for face in cushion.data.polygons[:-2]:
    face.use_smooth = True
    if face.index // len(cushion_rings[0]) in (3,4):
        face.material_index = 1
# Upholstery sections run from the padded face to the shallow rear shell.
outline = []
for cx, cz, start in ((.235,.19,0),(-.235,.19,90),(-.235,-.19,180),(.235,-.19,270)):
    for step in range(7):
        angle = math.radians(start + step*15)
        x = cx + .065*math.cos(angle)
        z = cz + .065*math.sin(angle)
        outline.append((x*(1-.09*(z+.255)/.51), z))
vertices, faces = [], []
sections = [(.68,-.066),(.90,-.054),(.98,-.034),(1,0),(.96,.033),(.84,.049)]
count = len(outline)
for ring, (scale, depth) in enumerate(sections):
    for i, (x,z) in enumerate(outline):
        vertices.append((x*scale, depth-.012*(x/.30)**2, z*scale))
        if ring:
            prev = (ring-1)*count
            j = (i+1)%count
            faces.append((prev+i,ring*count+i,ring*count+j,prev+j))
faces.extend([tuple(range(count)),tuple(reversed(range(len(vertices)-count,len(vertices))))])
mesh = bpy.data.meshes.new("Padded backrest")
mesh.from_pydata(vertices, [], faces)
mesh.materials.append(vinyl)
back = bpy.data.objects.new("Upright seat back",mesh)
bpy.context.collection.objects.link(back)
back.parent = root
back.location = (0,.407,.85)
back.rotation_euler.x = -.19
for face in mesh.polygons:
    face.use_smooth = True
seam = [Vector((x,-.012*(x/.30)**2,z)) for x,z in outline]
for i, point in enumerate(seam):
    tube("Backrest welt", back.location+back.rotation_euler.to_matrix()@point,
         back.location+back.rotation_euler.to_matrix()@seam[(i+1)%count], .005, welt)
tube("Steering column",(0,-.42,.245),(0,-.13,.85),.022,v.DARK)
tube("Handlebar",(-.25,-.13,.85),(.25,-.13,.85),.017,v.METAL)
for side in (-1,1):
    tube("Handle grip",(side*.18,-.13,.85),(side*.255,-.13,.85),.024,v.BLACK)
# Fixed fibreglass arches leave clearance for the tyres at full steering lock.
for side in (-1, 1):
    vertices = []
    faces = []
    arch_profile = ((.29,.285),(.31,.290),(.47,.291),(.500,.288),
                    (.524,.282),(.539,.272),(.544,.261),(.541,.252),
                    (.534,.249),(.525,.251))
    strips = len(arch_profile)
    for step in range(49):
        angle = math.radians(-12 + step * 204 / 48)
        for x, radius in arch_profile:
            vertices.append((side*x, -.72-radius*math.cos(angle), .227+radius*math.sin(angle)))
        if step:
            for strip in range(strips-1):
                i = (step-1)*strips+strip
                face = (i,i+1,i+strips+1,i+strips)
                faces.append(face if side > 0 else face[::-1])
    mesh = bpy.data.meshes.new("Rolled wheel arch")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(red)
    arch = bpy.data.objects.new("Front mudguard", mesh)
    bpy.context.collection.objects.link(arch)
    arch.parent = root
    for face in mesh.polygons:
        face.use_smooth = True
    shell = arch.modifiers.new("Pressed lip", 'SOLIDIFY')
    shell.thickness = .004
    edge = arch.modifiers.new("Rounded cut ends", 'BEVEL')
    edge.width = .002
    edge.segments = 3
    # Unwrap the rolled edges along with the shell during the UV pass below.
    bpy.context.view_layer.objects.active = arch
    for modifier in (shell.name, edge.name):
        bpy.ops.object.modifier_apply(modifier=modifier)


def wheel_surface(name, center, profile, material, side=1, *, tread=False):
    segments = 192 if tread else 48
    vertices = []
    faces = []
    for ring, (radius, depth) in enumerate(profile):
        for index in range(segments):
            angle = math.tau*index/segments
            surface_radius = radius
            if tread:
                # Stagger the diagonal shoulder cuts on opposite sides of the tread.
                phase = (index + round(depth*150) + (4 if depth < 0 else 0)) % 8
                if phase == 0 and .027 <= abs(depth) <= .053:
                    surface_radius -= .003 if abs(depth) < .053 else .001
            vertices.append((side*depth,surface_radius*math.cos(angle),
                             surface_radius*math.sin(angle)))
            if ring:
                a = (ring-1)*segments+index
                b = (ring-1)*segments+(index+1)%segments
                face = (a,b,b+segments,a+segments)
                faces.append(face if side > 0 else face[::-1])
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(material)
    wheel_part = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(wheel_part)
    wheel_part.parent = root
    wheel_part.location = center
    for polygon in mesh.polygons:
        polygon.use_smooth = True

# Section from the centre of the tread to the bead at the steel rim.
shoulder = [(.227,.005),(.223,.006),(.223,.008),(.227,.009),
            (.226,.021),(.221,.023),(.221,.025),(.225,.027),
            (.223,.039),(.218,.041),(.218,.043),(.222,.045),
            (.218,.053),(.209,.060),(.195,.065),(.177,.069),
            (.153,.068),(.135,.064),(.131,.059)]
rubber_profile = [(r,-d) for r,d in reversed(shoulder)] + shoulder
rim_profile = [(.138,.064),(.138,.075),(.133,.079),(.128,.076),(.124,.070),
               (.115,.068),(.110,.071),(.104,.072),(.086,.070),(.062,.065),
               (.048,.066),(.038,.076),(.030,.079)]
for x,y in ((-.429,-.72),(.429,-.72),(0,.89)):
    wheel_surface("Performance tire",(x,y,.227),rubber_profile,v.RUBBER,tread=True)
    for side in (-1,1):
        wheel_surface("Wheel hub",(x,y,.227),rim_profile,v.METAL,side)
        v.cylinder("Center cap",(x+side*.080,y,.227),.031,.017,v.DARK,True,32,root)
        for i in range(8):
            angle = math.tau*(i+.5)/8
            hub_y, hub_z = y+.094*math.cos(angle), .227+.094*math.sin(angle)
            v.cylinder("Wheel hub vent collar",(x+side*.071,hub_y,hub_z),
                       .013,.005,v.METAL,True,16,root)
            v.cylinder("Wheel hub vent inset",(x+side*.074,hub_y,hub_z),
                       .010,.002,v.DARK,True,16,root)
        for i in range(4):
            angle = math.tau*i/4
            v.cylinder("Wheel bolt",(x+side*.069,y+.049*math.cos(angle),
                       .227+.049*math.sin(angle)),.007,.012,v.METAL,True,6,root)
        # Model the seat, stem and faceted dust cap in one continuous mesh.
        base = Vector((x+side*.070,y,.350))
        axis = Vector((side,0,-.45)).normalized()
        across = Vector((0,1,0))
        up = axis.cross(across)
        rim_sections = []
        for distance,radius in (
            (0,.007),(.004,.007),(.008,.0038),(.016,.0038),
            (.017,.0054),(.025,.0054),(.027,.0046),
        ):
            rim_sections.append([
                base+axis*distance+radius*(across*math.cos(angle)+up*math.sin(angle))
                for angle in (math.tau*i/12 for i in range(12))
            ])
        valve = v.profile_loft("Wheel hub valve assembly",rim_sections,v.RUBBER,root,unwrap=True)
        valve.data.materials.append(v.METAL)
        for face in valve.data.polygons:
            if 48 <= face.index < 72 or face.index == len(valve.data.polygons)-1:
                face.material_index = 1
                face.use_smooth = False
# Tapered wire basket on the rear deck.
for z,w,front,rear in ((.55,.30,.53,1.05),(.72,.345,.49,1.12)):
    rear_width = w-.055
    corners=[(-w,front,z),(w,front,z),(rear_width,rear,z),(-rear_width,rear,z)]
    corners = [Vector(point) for point in corners]
    path = []
    for i, corner in enumerate(corners):
        start = corner + (corners[i-1] - corner).normalized() * .075
        end = corner + (corners[(i+1)%4] - corner).normalized() * .075
        for step in range(7):
            t = step / 6
            path.append(start.lerp(corner,t).lerp(corner.lerp(end,t),t))
    curve = bpy.data.curves.new("Bent steel rail", "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = .009
    curve.bevel_resolution = 2
    rim = curve.splines.new("POLY")
    rim.points.add(len(path)-1)
    rim.use_cyclic_u = True
    for point, position in zip(rim.points, path):
        point.co = (*position,1)
    obj = bpy.data.objects.new("Basket rim",curve)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    curve.materials.append(v.METAL)
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.convert(target="MESH")
for side in (-1,1):
    for i in range(7):
        t=.14+.72*i/6
        tube("Basket wire",(side*(.30-.055*t),.53+.52*t,.55),(side*(.345-.055*t),.49+.63*t,.72),.005,v.METAL)
# The rear wall stops luggage sliding out, while four padded feet support the lower rail.
for i in range(-3,4):
    fraction = i/4
    tube("Basket rear wire",(.245*fraction,1.05,.55),
         (.290*fraction,1.12,.72),.005,v.METAL)
# A forward grille keeps loose cargo away from the back of the rider.
for x in (-.230,-.115,0,.115,.230):
    tube("Basket front upright",(x,.530,.549),(x,.490,.719),.0055,v.METAL)
for side in (-1,1):
    tube("Basket side reinforcement",(side*.314,.553,.634),(side*.272,1.043,.634),.007,v.METAL)
    box("Cargo eye mounting plate",(side*.199,.906,.535),(.075,.052,.018),v.DARK,.005)
    bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=6,
        location=(side*.199,.906,.563),rotation=(math.pi/2,0,0),
        major_radius=.019,minor_radius=.0045)
    ring = bpy.context.object
    ring.name = "Cargo lashing eye"
    ring.data.materials.append(v.METAL)
    ring.parent = root
for side in (-1,1):
    for y, deck_top in ((.62,.556),(.96,.532)):
        rail_x = side*(.30-.055*(y-.53)/.52)
        foot = (rail_x-side*.025,y,deck_top)
        box("Basket foot rubber pad",foot,(.050,.052,.009),v.RUBBER,.004)
        box("Basket foot plate",(foot[0],y,deck_top+.006),(.043,.042,.007),v.METAL,.004)
        tube("Basket support bracket",(foot[0],y,deck_top+.006),
             (rail_x,y,.550),.008,v.METAL)
        v.cylinder("Basket foot bolt",(foot[0]-side*.012,y,deck_top+.011),
                   .005,.004,v.DARK,False,6,root)
# The filler cap sits beside the forward air intake, inside the luggage rail.
v.cylinder("Filler gasket",(.19,.56,.559),.040,.009,v.RUBBER,False,32,root)
v.cylinder("Filler cap",(.19,.56,.577),.035,.030,v.METAL,False,32,root)
for rib in range(12):
    angle = math.tau * rib / 12
    x = .19 + .035*math.cos(angle)
    y = .56 + .035*math.sin(angle)
    tube("Cap grip",(x,y,.568),(x,y,.585),.0025,v.METAL)
# The deck itself forms the basket floor, leaving the two air intakes visible.
for y, z in ((.53,.559),(.78,.549)):
    v.cylinder("Deck vent bezel",(0,y,z),.094,.012,v.METAL,False,40,root)
    v.cylinder("Deck vent recess",(0,y,z+.008),.085,.009,v.BLACK,False,40,root)
    for row in range(-5,6):
        offset = row*.015
        chord = math.sqrt(.084**2-offset**2)
        tube("Deck grille wire",(offset,y-chord,z+.014),(offset,y+chord,z+.014),.002,v.METAL)
        tube("Deck grille wire",(-chord,y+offset,z+.016),(chord,y+offset,z+.016),.002,v.METAL)
# The grab rail bends into its feet and carries a separate rubber grip.
grab_path = [(-.140,1.108,.515),(-.140,1.135,.577),
             (-.136,1.146,.592),(-.122,1.153,.600),
             (.122,1.153,.600),(.136,1.146,.592),
             (.140,1.135,.577),(.140,1.108,.515)]
grab_rail = bpy.data.curves.new("Bent rear grab rail", "CURVE")
grab_rail.dimensions = "3D"
grab_rail.bevel_depth = .009
grab_rail.bevel_resolution = 3
grab_rail.use_fill_caps = True
grab_rail.materials.append(v.METAL)
grab_spline = grab_rail.splines.new("POLY")
grab_spline.points.add(len(grab_path)-1)
for point, position in zip(grab_spline.points,grab_path):
    point.co = (*position,1)
grab = bpy.data.objects.new("Rear grab rail",grab_rail)
bpy.context.collection.objects.link(grab)
grab.parent = root
bpy.ops.object.select_all(action="DESELECT")
grab.select_set(True)
bpy.context.view_layer.objects.active = grab
bpy.ops.object.convert(target="MESH")
box("Rear grab handle grip",(0,1.153,.600),(.237,.026,.027),v.RUBBER,.011)
for side in (-1,1):
    box("Grab rail mounting foot",(side*.140,1.108,.515),(.046,.036,.014),v.DARK,.006)
    v.cylinder("Grab rail mounting screw",(side*.154,1.104,.524),
               .004,.003,v.METAL,False,12,root)
# The rear side panels taper inward. Seat the engine vents flush on that slope.
vent_dark = v.material("Vent inner baffles", (.072,.082,.084), .28,.67)
vent_wire = v.material("Dulled galvanised vent mesh", (.22,.25,.25), .65,.48)
for side in (-1, 1):
    vent_y = .65
    slope = (.425 - .385) / (.78 - .42)
    recess = box("Recess behind cooling slots",(side*.405,vent_y,.387),
                 (.012,.335,.132),v.BLACK,.006)
    recess.rotation_euler.z = side*math.atan(slope)
    for z in (.345,.373,.401,.429):
        baffle = box("Cooling vent inner baffle",(side*.410,vent_y,z),
                     (.011,.319,.013),vent_dark,.003)
        baffle.rotation_euler = (0,side*.34,side*math.atan(slope))
    surround = []
    for depth,width,height,radius in [
        (.408,.177,.076,.012),(.422,.177,.076,.012),
        (.427,.173,.072,.011),(.427,.162,.062,.008),
        (.420,.159,.059,.007),(.412,.159,.059,.007),
    ]:
        outline = []
        for y_sign,z_sign,start in ((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for step in range(7):
                angle = math.radians(start+step*15)
                u = y_sign*(width-radius)+radius*math.cos(angle)
                h = z_sign*(height-radius)+radius*math.sin(angle)
                outline.append((side*(depth-u*slope),vent_y+u,.387+h))
        surround.append(outline)
    v.profile_loft("Rolled side vent frame",surround+[surround[0]],v.METAL,root,close_ends=False)
    # All wires share one mesh per panel to keep the grille cheap to draw.
    wires = bpy.data.curves.new("Square wire grille", 'CURVE')
    wires.dimensions = '3D'
    wires.bevel_depth = .0013
    wires.bevel_resolution = 0
    wires.materials.append(vent_wire)
    for vertical, count in ((True,13),(False,5)):
        for index in range(-count,count+1):
            offset = index*.012
            spline = wires.splines.new('POLY')
            spline.points.add(1)
            for point, end in zip(spline.points,(-1,1)):
                u,h = (offset,end*.062) if vertical else (end*.162,offset)
                wire_depth = .420 if vertical else .417
                point.co = (side*(wire_depth-u*slope),vent_y+u,.387+h,1)
    grille = bpy.data.objects.new("Engine intake wire mesh",wires)
    bpy.context.collection.objects.link(grille)
    grille.parent = root
    bpy.context.view_layer.objects.active = grille
    bpy.ops.object.select_all(action='DESELECT')
    grille.select_set(True)
    bpy.ops.object.convert(target='MESH')
    for offset in (-.166,.166):
        x = side*(.428-offset*slope)
        fastener = v.cylinder("Vent frame fastener", (x,vent_y+offset,.387),
                              .006,.009,v.METAL,True,12,root)
        fastener.rotation_euler.z = side*math.atan(slope)
downpipe_finish = v.material("Heat-aged exhaust steel", (.30,.25,.19), .82, .44)
inlet_finish = v.material("Exhaust transition steel", (.38,.37,.31), .82, .35)
silencer_finish = v.material("Satin exhaust steel", (.46,.46,.43), .85, .34)
outlet_finish = v.material("Polished exhaust outlet steel", (.66,.67,.67), .92, .23)
tube("Exhaust downpipe",(.34,.24,.32),(.426,.34,.213),.020,downpipe_finish)
tube("Exhaust inlet",(.426,.34,.213),(.426,.52,.198),.020,inlet_finish)
tube("Silencer",(.426,.51,.198),(.426,1.01,.202),.042,silencer_finish)
strap_angles = [math.radians(115 + 310 * index / 32) for index in range(33)]
for y in (.59,.93):
    center_z = .198 + (y-.51)*.008
    for label, radii, half_width, finish in (
        ("Silencer clamp liner", (.0415,.046), .014, v.RUBBER),
        ("Formed silencer clamp", (.045,.049), .011, v.METAL),
    ):
        outline = []
        for radius, angles in zip(radii, (strap_angles, strap_angles[::-1])):
            arc = [(radius*math.cos(angle),radius*math.sin(angle)) for angle in angles]
            if label == "Formed silencer clamp":
                arc = [(arc[0][0],.064), *arc, (arc[-1][0],.064)]
            outline.extend(arc)
        v.profile_loft(label, [
            [(.426+x,depth,center_z+z) for x,z in outline]
            for depth in (y-half_width,y+half_width)
        ],finish,root,unwrap=True)
    box("Exhaust mounting tab",(.392,y,center_z+.069),(.055,.027,.012),v.METAL,.004)
    box("Exhaust rubber isolator",(.393,y,center_z+.091),(.022,.026,.037),v.RUBBER,.005)
    v.cylinder("Exhaust hanger bolt",(.426,y,center_z+.057),.006,.050,v.DARK,True,6,root)
    v.cylinder("Exhaust hanger washer",(.451,y,center_z+.057),.009,.006,v.METAL,True,16,root)

# Punch the cooling slots through a single formed guard.
guard_finish = v.material("Satin stainless heat shield", (.44,.46,.48), .76,.38)
for y in (.644,.909):
    tube("Heat shield spacer",(.459,y,.199),(.485,y,.199),.013,v.METAL)
guard = box("Perforated exhaust heat shield",(.487,.776,.201),
            (.013,.323,.082),guard_finish,.004)
for index in range(8):
    y = .659 + index * .0335
    punch = box("Cooling slot punch",(.487,y,.201),
                (.060,.017,.049),guard_finish,.006)
    bpy.context.view_layer.objects.active = guard
    slot = guard.modifiers.new("Cooling slot", 'BOOLEAN')
    slot.operation = 'DIFFERENCE'
    slot.object = punch
    bpy.ops.object.modifier_apply(modifier=slot.name)
    bpy.data.objects.remove(punch,do_unlink=True)
for y in (.644,.909):
    bolt = v.cylinder("Heat shield mounting screw",(.494,y,.201),
                      .0055,.004,v.DARK,False,12,root)
    bolt.rotation_euler.y = math.pi/2
outlet_base = Vector((.426,1.006,.202))
outlet_axis = Vector((0,.114,-.008)).normalized()
outlet_up = Vector((1,0,0)).cross(outlet_axis)
outlet_profile = [(0,.022),(.109,.022),(.114,.021),(.116,.019),
                  (.115,.0175),(.111,.017),(.008,.017),(0,.017)]
outlet_rings = []
for distance,radius in outlet_profile:
    center = outlet_base + distance*outlet_axis
    outlet_rings.append([
        center + radius*Vector((1,0,0))*math.cos(math.tau*i/48) +
        radius*outlet_up*math.sin(math.tau*i/48) for i in range(48)
    ])
v.profile_loft("Rolled exhaust outlet",outlet_rings+[outlet_rings[0]],outlet_finish,root,close_ends=False)
tube("Recessed exhaust bore",outlet_base+.007*outlet_axis,
     outlet_base+.009*outlet_axis,.017,v.BLACK)
# A trailing rubber flap hangs from the deck behind the single rear tyre.
flap_sections = [
    (.296,1.129,.108),(.270,1.155,.110),(.220,1.158,.109),
    (.148,1.164,.106),(.109,1.179,.101),(.102,1.182,.093),
]
flap_rings = [[(-width,y-.005,z),(width,y-.005,z),
               (width,y+.005,z),(-width,y+.005,z)]
              for z,y,width in flap_sections]
v.profile_loft("Curved rear mud flap",flap_rings,v.RUBBER,root)
box("Mud flap retaining strip",(0,1.165,.270),(.222,.018,.026),v.METAL,.005)
for x in (-.080,0,.080):
    screw = v.cylinder("Mud flap retaining rivet",(x,1.176,.270),
                        .004,.004,v.DARK,False,12,root)
    screw.rotation_euler.x = math.pi/2
box("Tail lamp gasket",(0,1.158,.43),(.161,.020,.077),v.RUBBER,.013)
box("Tail lamp housing",(0,1.173,.43),(.153,.024,.069),v.DARK,.012)
# Mold the vertical prisms into the red lens so they light with the whole optic.
tail_lens_sections = []
for i in range(49):
    u = i/24-1
    half_height = .028 - .009*max(0,(abs(u)-.78)/.22)**2
    ridge = .0015*(1-math.cos(math.tau*i/4))*(1-u*u)
    tail_lens_sections.append([(u*.070,y,.43+h*half_height) for y,h in (
        (1.182,-.87),(1.186,-1),(1.195,-.84),(1.198+ridge,-.66),
        (1.201+ridge,0),(1.198+ridge,.66),(1.195,.84),(1.186,1),(1.182,.87),
    )])
v.profile_loft("Tail lamp fluted lens",tail_lens_sections,v.TAIL_LAMP,root)
for side in (-1,1):
    box("Rear indicator housing",(side*.237,1.157,.423),(.099,.037,.057),v.DARK,.009)
    box("Rear indicator lens",(side*.237,1.18,.423),(.088,.018,.047),amber,.008)
box("Rear registration bracket",(0,1.162,.342),(.242,.015,.077),v.DARK,.006)
def printed_enamel(panel, width, height, background, lettering, *, country_field=False):
    """Rasterize Blender's own font into a packed print on the panel's rear face."""
    columns = 768
    rows = round(columns * height / width)
    rgb = np.broadcast_to(np.array(background, dtype=np.float32), (rows, columns, 3)).copy()
    if country_field:
        rgb[:, :round(columns*.115)] = (.10,.27,.54)
    for inscription, center_x, center_y, span, color in lettering:
        font = bpy.data.curves.new("Panel lettering outline", "FONT")
        font.body = inscription
        font.resolution_u = 10
        text = bpy.data.objects.new("Artwork raster source", font)
        bpy.context.collection.objects.link(text)
        evaluated = text.evaluated_get(bpy.context.evaluated_depsgraph_get())
        glyphs = evaluated.to_mesh()
        glyphs.calc_loop_triangles()
        points = np.array([(vertex.co.x, vertex.co.y) for vertex in glyphs.vertices])
        low, high = points.min(axis=0), points.max(axis=0)
        points = (points - (low+high)*.5) * (span*columns/(high[0]-low[0]))
        points += (center_x*columns, center_y*rows)
        for tri in glyphs.loop_triangles:
            triangle = points[list(tri.vertices)]
            x0,y0 = np.floor(triangle.min(axis=0)).astype(int)
            x1,y1 = np.ceil(triangle.max(axis=0)).astype(int)
            x0,x1 = max(0,x0), min(columns,x1)
            y0,y1 = max(0,y0), min(rows,y1)
            x,y = np.meshgrid(np.arange(x0,x1)+.5,np.arange(y0,y1)+.5)
            sides = [(right[0]-left[0])*(y-left[1]) - (right[1]-left[1])*(x-left[0])
                     for left,right in zip(triangle,np.roll(triangle,-1,axis=0))]
            inside = np.logical_and.reduce([side>=0 for side in sides])
            inside |= np.logical_and.reduce([side<=0 for side in sides])
            rgb[y0:y1,x0:x1][inside] = color
        evaluated.to_mesh_clear()
        bpy.data.objects.remove(text,do_unlink=True)
        bpy.data.curves.remove(font)
    pixels = np.ones((rows,columns,4),dtype=np.float32)
    pixels[:,:,:3] = rgb
    image = bpy.data.images.new(panel.name+" artwork",width=columns,height=rows,alpha=False)
    image.pixels.foreach_set(pixels.ravel())
    image.pack()
    finish = v.material(panel.name+" printed enamel",(1,1,1),.08,.44)
    panel.data.materials.append(finish)
    uv = panel.data.uv_layers.new(name="Rear enamel artwork")
    for face in panel.data.polygons:
        if face.normal.y > .85:
            face.material_index = 1
        for loop_index in face.loop_indices:
            local = panel.data.vertices[panel.data.loops[loop_index].vertex_index].co
            uv.data[loop_index].uv = (.5-local.x/width,.5+local.z/height)
    texture = finish.node_tree.nodes.new("ShaderNodeTexImage")
    texture.image = image
    texture.extension = "EXTEND"
    coordinates = finish.node_tree.nodes.new("ShaderNodeUVMap")
    coordinates.uv_map = uv.name
    shader = next(node for node in finish.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    finish.node_tree.links.new(coordinates.outputs["UV"],texture.inputs["Vector"])
    finish.node_tree.links.new(texture.outputs["Color"],shader.inputs["Base Color"])


plate = box("Rear registration plate",(0,1.171,.342),(.231,.007,.068),v.PAINT_WHITE,.005)
printed_enamel(plate,.231,.068,(.94,.934,.89),
               [("SHP 073",.553,.51,.73,(.066,.071,.074)),
                ("S",.056,.29,.035,(.92,.94,.96))],country_field=True)
for x in (-.106,.106):
    screw = v.cylinder("Registration mounting screw",(x,1.177,.364),
                       .003,.003,v.METAL,False,12,root)
    screw.rotation_euler.x = math.pi/2
badge = box("Norrsjö Shoppa rear badge",(0,1.163,.483),(.246,.010,.030),v.DARK,.004)
printed_enamel(badge,.246,.030,(.14,.156,.160),
               [("NORRSJÖ SHOPPA",.50,.50,.89,(.84,.85,.82))])
# Unwrap the final bevel geometry so glTF does not inherit collapsed UV corners.
body_panels = [bpy.data.objects[name] for name in ("Tilting wedge front", "Pressed chassis")]
bpy.ops.object.select_all(action="DESELECT")
for panel in body_panels:
    panel.select_set(True)
bpy.context.view_layer.objects.active = body_panels[0]
bpy.ops.object.convert(target="MESH")
bonnet = bpy.data.objects["Tilting wedge front"]
triangulation = bonnet.modifiers.new("Triangulate curved panel for UV", "TRIANGULATE")
triangulation.keep_custom_normals = True
bpy.context.view_layer.objects.active = bonnet
bpy.ops.object.modifier_apply(modifier=triangulation.name)
repair_uv = {"Tilting wedge front", "Pressed chassis", "Rear grab rail",
             "Perforated exhaust heat shield"}
unwrap_parts = [part for part in root.children_recursive
                if part.type == "MESH" and (not part.data.uv_layers or part.name in repair_uv)]
bpy.ops.object.select_all(action="DESELECT")
for part in unwrap_parts:
    part.select_set(True)
bpy.context.view_layer.objects.active = unwrap_parts[0]
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.015)
bpy.ops.object.mode_set(mode="OBJECT")
# Reserve a narrow island strip for acute bevel triangles that the unwrap collapses.
bonnet_uv = bonnet.data.uv_layers.active
for loop in bonnet_uv.data:
    loop.uv *= .97
repair_index = 0
for face in bonnet.data.polygons:
    loops = list(face.loop_indices)
    points = [bonnet_uv.data[index].uv for index in loops]
    double_area = sum(left.cross(right) for left,right in zip(points,points[1:]+points[:1]))
    if abs(double_area) >= 1e-10:
        continue
    y = .010 + repair_index*.010
    for loop_index, point in zip(loops, ((.980,y),(.988,y),(.980,y+.008))):
        bonnet_uv.data[loop_index].uv = point
    repair_index += 1
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(project / "source_blender" / "ShoppingTrike.blend"))
v.export_vehicle(root,"shopping_trike.glb")
if os.getenv("SHOPPER_PORTRAIT"):
    scene=bpy.context.scene
    scene.render.engine = 'CYCLES'
    scene.cycles.samples = 24
    scene.cycles.use_denoising = True
    for position, power, size in [((2,-4,5),420,4),((-3,-1,3),260,3),((1,3,4),350,3)]:
        bpy.ops.object.light_add(type='AREA', location=position)
        lamp = bpy.context.object
        lamp.rotation_euler = (Vector((0,0,.7))-lamp.location).to_track_quat('-Z','Y').to_euler()
        lamp.data.energy = power
        lamp.data.size = size
    scene.render.film_transparent=True
    bpy.ops.object.camera_add(location=(4,-3.9,2.3))
    camera=bpy.context.object
    camera.rotation_euler=(Vector((0,0,.79))-camera.location).to_track_quat('-Z','Y').to_euler()
    camera.data.type='ORTHO'
    camera.data.ortho_scale=4.55
    scene.camera=camera
    scene.render.resolution_x=768
    scene.render.resolution_y=384
    scene.render.resolution_percentage=100
    scene.render.filepath=os.environ['SHOPPER_PORTRAIT']
    bpy.ops.render.render(write_still=True)
