"""Original fictional Porsje 917: curved low body and an open cut-off tail.

Run only in a dedicated background Blender process. References and open findings:
docs/model-reviews/porsje-917-1969-20261207.md
"""
from pathlib import Path
import sys
import math
import json
import bpy
import bmesh
import numpy as np
from mathutils import Euler, Vector
from mathutils.bvhtree import BVHTree

ROOT=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import build_vehicles as v
sys.path.insert(0,str(ROOT/'.agents/skills/blender-asset-qa/scripts'))
import qa_check

v.clear_scene()
root=bpy.data.objects.new('Porsje_917_1969',None)
bpy.context.collection.objects.link(root)
paint_white = (.46, .465, .434)
paint_green = (.012, .155, .037)
white = v.material('917 warm white fibreglass', paint_white, 0, .34)
green = v.material('917 fern green enamel', paint_green, 0, .33)
for finish in (white, green):
    shader = next(node for node in finish.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
    shader.inputs['Specular IOR Level'].default_value = .41
    shader.inputs['Coat Weight'].default_value = .26
    shader.inputs['Coat Roughness'].default_value = .24
amber=v.material('917 amber rear indicator',(.95,.23,.012),0,.22)
black=v.material('917 magnesium wheel paint',(.025,.028,.026),.18,.38)
rubber=v.material('917 racing rubber',(.018,.021,.022),0,.87)
metal=v.material('917 satin mechanical alloy',(.38,.40,.39),.72,.35)
glass=v.material('917 clear canopy glass',(.22,.31,.32),0,.12)
bsdf=next(n for n in glass.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
bsdf.inputs['Alpha'].default_value=.28
glass.surface_render_method='DITHERED'
glass.use_backface_culling = True
CANOPY_STATIONS=[(-.96,.28,.46,.025),(-.84,.46,.44,.22),(-.60,.55,.44,.39),(-.22,.58,.44,.48),(.18,.58,.44,.47),(.47,.50,.44,.34),(.68,.30,.46,.06)]


def mesh(name,verts,faces,finish,parent=root):
    data=bpy.data.meshes.new(name)
    data.from_pydata(verts,[],faces)
    data.update()
    bm=bmesh.new();bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(data);bm.free()
    ob=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(ob)
    ob.parent=parent
    data.materials.append(finish)
    for face in data.polygons:face.use_smooth=True
    return ob


def value(y,stations):
    for (a,x),(b,z) in zip(stations,stations[1:]):
        if a<=y<=b:
            t=(y-a)/(b-a);t=t*t*(3-2*t)
            return x+(z-x)*t
    return stations[0][1] if y<stations[0][0] else stations[-1][1]


def width(y):
    return value(y,[(-2.25,.78),(-2.05,.94),(-1.60,1.005),(-1.1,1.0165),(-.20,.94),(.65,.97),(1.2,1.0165),(1.65,1.005),(1.95,.98)])


def top(x,y):
    base=value(y,[(-2.25,.24),(-1.8,.35),(-1.1,.43),(-.1,.43),(.65,.46),(1.2,.53),(1.95,.69)])
    along=max(math.exp(-((y+1.10)/.78)**4),math.exp(-((y-1.20)/.90)**4))
    shoulder=math.exp(-((abs(x)-.85)/.53)**4)
    return base+(.68-base)*along*shoulder

# A dense, closed shell establishes curvature before trim and panel splits.
rings=[]
for j in range(97):
    y=-2.25+4.20*j/96;w=width(y)
    xs=[-w+(w-.45)*i/8 for i in range(9)]+[-.45+.90*i/16 for i in range(1,17)]+[.45+(w-.45)*i/8 for i in range(1,9)]
    ring=[(x,y,top(x,y)) for x in xs]
    flank=max(.19,min(.26,top(w,y)-.025))
    ring += [(w,y,flank),(w*.95,y,.17),(w*.84,y,.14)]
    ring += [(w*.84*(1-2*i/16),y,.14) for i in range(1,17)]
    ring += [(-w*.95,y,.17),(-w,y,flank)]
    rings.append(ring)
body=v.profile_loft('1969 curved fibreglass body',rings,white,root,unwrap=True)
body.data.materials.append(green)
for face in body.data.polygons:
    c=face.center
    if face.index<(len(rings)-1)*len(rings[0]) and c.y < -1.60 and abs(c.x)<.45:face.material_index=1

# Side-only wheel apertures preserve the centre chassis rather than tunnelling
# through the complete body. Cutters are disposable generator-owned objects.
wheel_well = v.material('917 inner wheel well', (.045, .038, .031), 0, .76)
body.data.materials.append(wheel_well)
wheel_well_slot = body.data.materials.find(wheel_well.name)
for y in [-1.10,1.20]:
    for side in [-1,1]:
        if y < 0:
            # Form the painted return at the mouth, with the original bore inside.
            arch_profile = [(.47,.343), (.52,.343), (.59,.343), (.68,.343),
                            (.77,.343), (.88,.343), (.985,.343), (.994,.344),
                            (1.003,.347), (1.012,.351), (1.029,.353), (1.29,.353)]
            arch_sections = []
            for x, radius in arch_profile:
                section = []
                for segment in range(96):
                    angle = math.tau * segment / 96
                    longitudinal = y + radius * math.cos(angle)
                    crown = .315 + radius * math.sin(angle)
                    if x < .88:
                        crown = min(crown, top(x, longitudinal)-.013)
                    section.append((side*x, longitudinal, crown))
                arch_sections.append(section)
            cut = v.profile_loft('Temporary rolled front arch cutter', arch_sections, wheel_well, None)
            cut.data.materials.append(white)
            for face in cut.data.polygons:
                if abs(face.center.x) > .985:
                    face.material_index = 1
        else:
            cut=v.cylinder('Temporary wheel arch cutter',(side*.92,y,.315),.343,.74,
                           wheel_well,axis_x=True,vertices=64)
        mod=body.modifiers.new('Side wheel opening','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cut
        mod.material_mode = 'TRANSFER'
        bpy.context.view_layer.objects.active=body;bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cut,do_unlink=True)

# Form a sealed wheelhouse under the painted skin. The inner shoulder falls
# toward the cockpit, so follow its slope across the wheel instead of laying a
# straight roof across the entire wheelwell.
for side in (-1, 1):
    liner_sections = []
    roof_widths = [.465, .482, .512, .55, .60, .67, .77, .87, .948]
    for index in range(49):
        angle = math.pi * index / 48
        y = -1.10 + .349 * math.cos(angle)
        crown = .315 + .349 * math.sin(angle)
        roof = []
        for x in roof_widths:
            running_height = crown + .015 - .012 * (x-roof_widths[0])/(roof_widths[-1]-roof_widths[0])
            roof.append((side*x, y, min(running_height, top(x,y)-.011)))
        liner_sections.append([
            (side*.465, y, .276), (side*.474, y, .276),
            *roof[1:],
            *[(x,y,z+.006) for x,y,z in reversed(roof)],
        ])
    v.profile_loft('Formed front inner fender', liner_sections, wheel_well, root)

cockpit_laminate = v.material('917 warm grey cockpit laminate', (.23, .216, .185), 0, .54)
body.data.materials.append(cockpit_laminate)
cockpit_slot = body.data.materials.find(cockpit_laminate.name)
cut_rings=[[(-w+.016,y,.25),(w-.016,y,.25),(w-.016,y,1.40),(-w+.016,y,1.40)] for y,w,z,h in CANOPY_STATIONS]
cut=v.profile_loft('Temporary fitted cockpit cutter',cut_rings,cockpit_laminate,None)
mod=body.modifiers.new('Open cockpit tub','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cut
mod.material_mode = 'TRANSFER'
bpy.context.view_layer.objects.active=body;bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.data.objects.remove(cut,do_unlink=True)

# The latest user photographs govern the open, cut-off rear. Do not retain
# the earlier closed long-tail block beneath the upper clamshell.
rear_laminate = v.material('917 exposed inner fibreglass', (.31, .23, .12), 0, .66)
underbody_cutter = v.profile_loft('Temporary rising rear underbody cutter', [
    [(-1.25, y, -.38), (1.25, y, -.38), (1.25, y, height), (-1.25, y, height)]
    for y, height in ((1.447, .581), (2.25, .696))
], rear_laminate, None)
# Shape the original engine-bay opening around the intake banks before
# making the other recesses in the shell.
engine_bay_sections = [
    (.60, .541), (.925, .541), (1.157, .602),
    (1.250, .565), (1.36, .541), (2.30, .541),
]
engine_bay_cutter = v.profile_loft('Temporary contoured engine bay cutter', [
    [(-.61, y, -.242), (.61, y, -.242), (.61, y, .5393), (.310, y, .5393),
     (.310, y, height), (-.310, y, height), (-.310, y, .5393), (-.61, y, .5393)]
    for y, height in engine_bay_sections
], black, None)
for label, cut in [
    ('Rear underbody opening', underbody_cutter),
    ('Open central engine bay', engine_bay_cutter),
]:
    mod = body.modifiers.new(label, 'BOOLEAN')
    mod.operation = 'DIFFERENCE'
    mod.solver = 'EXACT'
    mod.object = cut
    if cut == underbody_cutter:
        mod.material_mode = 'TRANSFER'
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cut, do_unlink=True)
# Flush cooling ducts widen toward the aft-facing throat in each shoulder.
duct_liner = v.material('917 graphite cooling duct liner', (.042, .052, .050), 0, .68)
for side in (-1, 1):
    center_x = side*.485
    duct_sections = []
    for y, half_width, depth in [
        (.832, .012, -.012), (.902, .021, .003), (.993, .038, .020),
        (1.084, .062, .043), (1.171, .084, .071), (1.209, .083, .071),
    ]:
        left, right = center_x-half_width, center_x+half_width
        duct_sections.append([
            (left, y, top(left, y)-depth), (right, y, top(right, y)-depth),
            (right, y, .90), (left, y, .90),
        ])
    cut = v.profile_loft('Temporary tapered cooling duct', duct_sections, duct_liner, None)
    mod = body.modifiers.new('Recessed rear cooling duct', 'BOOLEAN')
    mod.operation = 'DIFFERENCE'
    mod.solver = 'EXACT'
    mod.material_mode = 'TRANSFER'
    mod.object = cut
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cut, do_unlink=True)

duct_liner_slot = body.data.materials.find(duct_liner.name)

# The horizontal flat-twelve fan sits in an opening immediately behind the cockpit.
fan_y = .914
fan_recess = v.cylinder('Temporary cooling fan opening', (0, fan_y, .546),
                       .174, .38, black, axis_x=False, vertices=56)
mod = body.modifiers.new('Open flat-twelve cooling fan well', 'BOOLEAN')
mod.operation = 'DIFFERENCE'
mod.solver = 'EXACT'
mod.object = fan_recess
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.data.objects.remove(fan_recess, do_unlink=True)

sealed_beam_glass = v.material('917 warm sealed beam glass', (.65, .61, .47), .03, .14)
beam_shader = next(node for node in sealed_beam_glass.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
beam_shader.inputs['Alpha'].default_value = .46
sealed_beam_glass.surface_render_method = 'DITHERED'
sealed_beam_glass.use_backface_culling = True
reflector_chrome = v.material('917 spun headlamp reflector', (.53, .56, .57), .78, .23)
bulb_glass = v.material('917 warm bulb capsule', (.68, .59, .41), .18, .24, .08)
lamp_bezel = v.material('917 headlamp plated retaining ring', (.34, .35, .33), .78, .32)


def sealed_beam(center, radius):
    rotation = Euler((math.radians(30), 0, 0)).to_matrix()
    segments = 72
    # Carry the reflector from a shallow centre recess to a rolled silver lip.
    reflector_profile = [(.080,-.025), (.96,-.009), (.98,.008), (.90,.011),
                         (.82,.006), (.64,-.004), (.45,-.012), (.26,-.017), (.08,-.020)]
    reflector_rings = [
        [center + rotation @ Vector((radius*scale*math.cos(angle),
                                    radius*scale*math.sin(angle), depth))
         for angle in (index*math.tau/segments for index in range(segments))]
        for scale, depth in reflector_profile
    ]
    v.profile_loft('Headlamp concave silver reflector', reflector_rings, reflector_chrome, root)
    capsule = v.cylinder('917 headlamp bulb capsule', center + rotation @ Vector((0,0,-.011)),
                         radius*.102, .017, bulb_glass, axis_x=False, vertices=24, root=root)
    capsule.rotation_euler = rotation.to_euler()
    profile = [(.89, .012), (.89, .021), (.78, .027), (.66, .032),
               (.53, .036), (.40, .039), (.27, .041), (.13, .042)]
    vertices = []
    faces = []
    for scale, height in profile:
        for index in range(segments):
            angle = index*math.tau/segments
            x = scale*math.cos(angle)
            y = scale*math.sin(angle)
            flute = .00135 * (1-(scale/.89)**2) * math.cos(x*math.tau*6.5)
            vertices.append(center + rotation @ Vector((radius*x, radius*y, height + flute)))
    front = len(vertices)
    vertices.append(center + rotation @ Vector((0, 0, .04335)))
    faces.append(tuple(reversed(range(segments))))
    for row in range(len(profile)-1):
        for index in range(segments):
            following = (index+1) % segments
            faces.append((row*segments+index, row*segments+following,
                          (row+1)*segments+following, (row+1)*segments+index))
    last = (len(profile)-1)*segments
    for index in range(segments):
        faces.append((last+index, last+(index+1) % segments, front))
    mesh('Headlamp optical lens', vertices, faces, sealed_beam_glass)

    ring = [(.879, .009), (1.027, .009), (1.025, .019), (.980, .026),
            (.909, .026), (.879, .021)]
    vertices = []
    faces = []
    for scale, height in ring:
        for index in range(segments):
            angle = index*math.tau/segments
            vertices.append(center + rotation @ Vector((radius*scale*math.cos(angle),
                                                        radius*scale*math.sin(angle), height)))
    for row in range(len(ring)):
        next_row = (row+1) % len(ring)
        for index in range(segments):
            following = (index+1) % segments
            faces.append((row*segments+index, row*segments+following,
                          next_row*segments+following, next_row*segments+index))
    mesh('Headlamp retaining ring', vertices, faces, lamp_bezel)


cover_glass = v.material('917 clear headlamp acrylic', (.70, .77, .77), 0, .13)
cover_shader = next(node for node in cover_glass.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
cover_shader.inputs['Alpha'].default_value = .11
cover_glass.surface_render_method = 'DITHERED'
# The closed shell stays editable, but its back faces must not blend over the lamps.
cover_glass.use_backface_culling = True


def headlamp_acrylic(center_x, center_y):
    segments = 64
    rings = 10
    vertices = []
    faces = []
    for layer, offset in enumerate((.007, .011)):
        pole = len(vertices)
        vertices.append((center_x, center_y, top(center_x, center_y) + offset + .006))
        for ring in range(1, rings+1):
            t = ring / rings
            for index in range(segments):
                angle = math.tau * index / segments
                x = center_x + .165*t*math.cos(angle)
                y = center_y + .38*t*math.sin(angle)
                vertices.append((x, y, top(x, y) + offset + .006*(1-t*t)))
        for index in range(segments):
            following = (index+1) % segments
            faces.append((pole, pole+1+index, pole+1+following))
            for ring in range(1, rings):
                inner = pole+1+(ring-1)*segments
                outer = inner+segments
                faces.append((inner+index, outer+index, outer+following, inner+following))
        if layer:
            lower = 1+(rings-1)*segments
            upper = pole+lower
            for index in range(segments):
                following = (index+1) % segments
                faces.append((lower+index, upper+index, upper+following, lower+following))
    return mesh('Clear formed acrylic headlamp cover', vertices, faces, cover_glass)


# Lamp bowls are real recesses, with separate reflectors and curved covers.
for side in [-1,1]:
    outline=[(side*.77+.165*math.cos(k*math.tau/64),-1.78+.38*math.sin(k*math.tau/64)) for k in range(64)]
    cut=v.profile_loft('Temporary lamp bowl cutter',[[ (x,y,top(x,y)-.105) for x,y in outline],[(x,y,1.10) for x,y in outline]],black,None)
    mod=body.modifiers.new('Recessed lamp bowl','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cut
    bpy.context.view_layer.objects.active=body;bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cut,do_unlink=True)
    v.profile_loft('Black recessed headlamp bowl',[[ (x,y,top(x,y)-.103) for x,y in outline],[(x,y,top(x,y)-.096) for x,y in outline]],black,root)
    headlamp_acrylic(side*.77, -1.78)
    for yy,rr in [(-1.64,.10),(-1.98,.074)]:
        xx=side*.77;zz=top(xx,yy)-.058
        sealed_beam(Vector((xx, yy, zz)), rr)
    rim = [(x, y, top(x, y)+.010) for x, y in outline]
    v.pipe('Headlamp cover rubber seal', rim, .0045, black, root, closed=True)
    for index in (0, 8, 24, 32, 40, 56):
        x, y = outline[index]
        v.cylinder('Headlamp cover countersunk fixing', (x, y, top(x, y)+.013),
                   .0032, .0032, lamp_bezel, axis_x=False, vertices=12, root=root, bevel_segments=1)
# Amber indicators sit in the existing bowls instead of floating outside the nose.
for side in [-1,1]:
    xx=side*.77;yy=-2.055
    v.cube('917 front indicator',(xx,yy,top(xx,yy)-.018),(.064,.062,.025),amber,.009,root)
# Three low nose openings: centre oil cooler and paired brake ducts.
duct_matte = v.material('917 graphite brake duct lining', (.033, .041, .043), 0, .66)
cooler_alloy = v.material('917 dark aluminium cooler fins', (.20, .22, .21), .63, .49)
cooler_fins = []
body.data.materials.append(duct_matte)
front_duct_slot = body.data.materials.find(duct_matte.name)
oil_mouth_sections = []
oil_center_z = .190
for y, half_width, half_height, radius in [
    (-2.28,.327,.046,.023), (-2.25,.325,.045,.022),
    (-2.235,.322,.044,.022), (-2.218,.314,.043,.021),
    (-2.197,.301,.041,.019), (-2.081,.301,.041,.019),
]:
    ring = []
    for corner, (side_x, side_z) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
        for step in range(9):
            angle = (corner+step/8)*math.pi/2
            ring.append((side_x*(half_width-radius)+radius*math.cos(angle), y,
                         oil_center_z+side_z*(half_height-radius)+radius*math.sin(angle)))
    oil_mouth_sections.append(ring)
intake_centre = v.profile_loft('Temporary rounded oil cooler intake', oil_mouth_sections, green, None)
intake_centre.data.materials.append(duct_matte)
for face in intake_centre.data.polygons:
    if face.center.y > -2.216:
        face.material_index = 1
intake_cutters = [intake_centre]
for side in (-1, 1):
    sections = []
    for y, rx, rz in [(-2.28,.087,.042), (-2.25,.085,.041), (-2.237,.080,.039),
                       (-2.219,.071,.036), (-2.197,.062,.032), (-2.135,.055,.029),
                       (-2.097,.052,.027)]:
        sections.append([
            (side*(.483+.004*(y+2.25)) + rx*math.cos(angle), y, .194 + rz*math.sin(angle))
            for angle in (index*math.tau/48 for index in range(48))
        ])
    cut = v.profile_loft('Temporary tapered front brake duct', sections, white, None)
    cut.data.materials.append(duct_matte)
    for face in cut.data.polygons:
        if face.center.y > -2.215:
            face.material_index = 1
    intake_cutters.append(cut)
for cut in intake_cutters:
    mod = body.modifiers.new('Nose intake recess', 'BOOLEAN')
    mod.operation = 'DIFFERENCE'
    mod.solver = 'EXACT'
    mod.material_mode = 'TRANSFER'
    mod.object = cut
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cut, do_unlink=True)

for index in range(12):
    height = oil_center_z + (index-5.5)*.0057
    cooler_fins.append(v.cube('Oil cooler horizontal fin', (0, -2.115, height),
                              (.552, .025, .0018), cooler_alloy, 0, root))
for x in (-.286, .286):
    cooler_fins.append(v.cube('Oil cooler side header', (x, -2.114, oil_center_z),
                              (.025, .027, .067), cooler_alloy, .004, root))
for index in range(-12,13):
    cooler_fins.append(v.cube('Oil cooler vertical guard', (index*.022, -2.128, oil_center_z),
                              (.0021, .003, .073), cooler_alloy, .0005, root, bevel_segments=1))

v.cube('Cockpit chassis floor',(0,-.55,.217),(1.20,2.70,.074),black,.012,root)
joint_rubber = v.material('917 flexible joint rubber', (.028, .030, .028), 0, .68)
for side in [-1, 1]:
    v.cylinder('Rear half shaft', (side * .487, 1.20, .325), .024, .632, metal, root=root)
    v.cylinder('Rear gearbox output flange', (side * .202, 1.20, .325),
               .062, .034, metal, root=root)
    for center in [.27, .56]:
        boot_rings = []
        for offset, radius in [(-.047,.031),(-.035,.037),(-.024,.049),(-.010,.037),
                               (.004,.047),(.017,.035),(.030,.042),(.044,.029)]:
            boot_rings.append([(side * (center + offset), 1.20 + radius * math.cos(angle),
                                .325 + radius * math.sin(angle))
                               for angle in (math.tau * index / 32 for index in range(32))])
        v.profile_loft('Rear half shaft joint bellows', boot_rings, joint_rubber, root)


caliper_alloy = v.material('917 cast caliper alloy', (.22, .18, .13), .38, .52)
brake_steel = v.material('917 machined brake steel', (.29, .30, .30), .65, .42)
rim_lip = v.material('917 turned rim lip', (.24, .26, .26), .78, .29)
rotor_sweep = v.material('917 swept brake disc iron', (.29, .30, .30), .65, .50)
rotor_texture = bpy.data.images.new('917 concentric brake disc finish', width=128, height=4, alpha=False)
rotor_strip = []
for index in range(rotor_texture.size[0]):
    fraction = (index + .5) / rotor_texture.size[0]
    wear = .28 + .016 * math.sin(math.tau * 12 * fraction) + .008 * math.sin(math.tau * 23 * fraction)
    wear -= .055 * (1.0 - min(1.0, fraction * 18.0, (1.0 - fraction) * 18.0))
    rotor_strip.extend(tuple(1.055 * (wear * tint) ** (1 / 2.4) - .055
                             for tint in (.98, 1.0, 1.02)) + (1.0,))
rotor_texture.pixels.foreach_set(rotor_strip * rotor_texture.size[1])
rotor_texture.pack()
rotor_nodes = rotor_sweep.node_tree.nodes
rotor_shader = next(node for node in rotor_nodes if node.type == 'BSDF_PRINCIPLED')
rotor_image = rotor_nodes.new('ShaderNodeTexImage')
rotor_image.image = rotor_texture
rotor_image.extension = 'EXTEND'
rotor_sweep.node_tree.links.new(rotor_image.outputs['Color'], rotor_shader.inputs['Base Color'])

tread_groove = v.material('917 recessed tread rubber', (.009, .011, .012), 0, .91)

# Fine, staggered blocks on the wide rear tread, baked into periodic albedo and
# tangent-space normal maps. The rolling radius stays on the solid tyre mesh.
rear_tread = v.material('917 fine rear racing tread', (.023,.025,.025), 0, .84)
counts = (256, 1024)
u, v_coord = np.meshgrid((np.arange(counts[0])+.5)/counts[0],
                         (np.arange(counts[1])+.5)/counts[1])
hex_height = math.sqrt(3)
tile_x, tile_y = (u-.5)*8.6, v_coord*44*hex_height
column = np.rint(tile_x/1.5)
nearest = np.full(tile_x.shape, np.inf)
second = nearest.copy()
for offset in (-1,0,1):
    cx = column+offset
    row = np.rint(tile_y/hex_height - .5*(cx%2))
    for shift in (-1,0,1):
        cy = (row+shift+.5*(cx%2))*hex_height
        distance = (tile_x-1.5*cx)**2 + (tile_y-cy)**2
        second = np.minimum(second,np.maximum(nearest,distance))
        nearest = np.minimum(nearest,distance)
height_map = np.clip((second-nearest-.04)/.16,0,1)
height_map = height_map*height_map*(3-2*height_map)
du = np.gradient(height_map,axis=1)*1.6
dv = (np.roll(height_map,-1,axis=0)-np.roll(height_map,1,axis=0))*.8
length = np.sqrt(1+du*du+dv*dv)
tread_nodes = rear_tread.node_tree.nodes
tread_links = rear_tread.node_tree.links
tread_shader = next(n for n in tread_nodes if n.type == 'BSDF_PRINCIPLED')
tread_uv = tread_nodes.new('ShaderNodeUVMap')
tread_uv.uv_map = 'Rear tread coordinates'
tread_normal = tread_nodes.new('ShaderNodeNormalMap')
tread_normal.uv_map = tread_uv.uv_map
for name, data, color_space in [
    ('917 rear tread rubber', (.080+.095*height_map, .085+.096*height_map, .087+.097*height_map), 'sRGB'),
    ('917 rear tread relief', (.5-.5*du/length, .5-.5*dv/length, .5+.5/length), 'Non-Color'),
]:
    tex = bpy.data.images.new(name, width=counts[0], height=counts[1], alpha=False)
    tex.colorspace_settings.name = color_space
    rgba = np.stack((*data,np.ones_like(height_map)),axis=2).astype(np.float32)
    tex.pixels.foreach_set(rgba.ravel())
    tex.pack()
    sample = tread_nodes.new('ShaderNodeTexImage')
    sample.image = tex
    tread_links.new(tread_uv.outputs['UV'],sample.inputs['Vector'])
    if color_space == 'Non-Color':
        tread_links.new(sample.outputs['Color'],tread_normal.inputs['Color'])
        tread_links.new(tread_normal.outputs['Normal'],tread_shader.inputs['Normal'])
    else:
        tread_links.new(sample.outputs['Color'],tread_shader.inputs['Base Color'])

# Tyre toroids have a rounded shoulder, bead opening and true wheel-local pivots.
for y,r,half_track,tread_width in [(-1.10,.315,.84,.225),(1.20,.325,.80,.40)]:
    for side in [-1,1]:
        pivot=bpy.data.objects.new('Rolling wheel',None);bpy.context.collection.objects.link(pivot)
        pivot.parent=root
        # Raised moulding rings at the rim and shoulder, inside the original envelope.
        sidewall = [(.47, .64), (.492, .682), (.514, .695), (.515, .707),
                    (.502, .719), (.53, .78), (.54, .88), (.52, .909),
                    (.53, .920), (.524, .931), (.49, .942), (.47, .97), (.30, 1.)]
        profile = [(-depth, radius, 0) for depth, radius in sidewall]
        groove_floors = set()
        for center, phase in (((-.188, 1), (0, -1), (.188, 1)) if y < 0 else ()):
            profile.extend(((center-.021, 1, phase), (center-.011, .987, phase)))
            groove_floors.add(len(profile)-1)
            profile.extend(((center+.011, .987, phase), (center+.021, 1, phase)))
        profile.extend((depth, radius, 0) for depth, radius in reversed(sidewall))
        vertices = []
        segments = 64
        zigzag = (-.021, 0, .021, 0)
        for depth, radius, phase in profile:
            for index in range(segments):
                angle = math.tau*index/segments
                lateral = depth + phase*zigzag[index % len(zigzag)]
                vertices.append((lateral*tread_width, radius*r*math.cos(angle), radius*r*math.sin(angle)))
        faces = []
        for row in range(len(profile)):
            next_row = (row+1) % len(profile)
            for index in range(segments):
                following = (index+1) % segments
                faces.append((row*segments+index, row*segments+following,
                              next_row*segments+following, next_row*segments+index))
        tire = mesh('Road tire', vertices, faces, rubber, pivot)
        tire.data.materials.append(tread_groove if y < 0 else rear_tread)
        if y > 0:
            groove_floors.add(len(sidewall)-1)
        for face in tire.data.polygons:
            if face.index // segments in groove_floors:
                face.material_index = 1
        # Cylinder annulus and spokes remain at the axle origin; nothing is
        # parented with a world-space wheel offset and then offset a second time.
        hub=v.cylinder('Wheel central hub',(side*tread_width*.35,0,0),r*.23,tread_width*.20,black,root=pivot)
        for k in range(5):
            a=k*math.tau/5
            spoke=v.cube('Cast magnesium spoke',(side*tread_width*.45,r*.39*math.cos(a),r*.39*math.sin(a)),(tread_width*.09,r*.56,.045),black,.009,pivot)
            spoke.rotation_euler.x=a
        # A closed annular rim, with the tyre bead contacting its outside edge.
        rv=[];rf=[]
        rim_profile = [(.35,.68),(.47,.68),(.49,.661),(.49,.625),(.48,.61),(.35,.61)]
        for xx, rr in rim_profile:
            for k in range(64):
                a=k*math.tau/64;rv.append((side*xx*tread_width,rr*r*math.cos(a),rr*r*math.sin(a)))
        for j in range(len(rim_profile)):
            following = (j + 1) % len(rim_profile)
            for k in range(64):
                rf.append((j*64+k,j*64+(k+1)%64,following*64+(k+1)%64,following*64+k))
        rim = mesh('Deep rim annulus',rv,rf,black,pivot)
        rim.data.materials.append(rim_lip)
        for face in rim.data.polygons[64:3*64]:
            face.material_index = 1
        # A stepped centre-lock seat, wrench flats and a recessed spindle end.
        nut_base = tread_width * .45
        nut_profile = [
            (nut_base - .004, .109, False), (tread_width * .55, .128, False),
            (tread_width * .55 + .005, .109, True), (tread_width * .55 + .023, .109, True),
            (tread_width * .55 + .028, .094, True), (tread_width * .55 + .028, .063, False),
            (tread_width * .55 + .023, .055, False), (nut_base - .004, .055, False),
        ]
        nut_vertices = []
        nut_faces = []
        nut_segments = 48
        for depth, radius, hexagonal in nut_profile:
            for index in range(nut_segments):
                angle = math.tau * index / nut_segments
                offset = (angle % (math.pi / 3)) - math.pi / 6
                scale = math.cos(math.pi / 6) / math.cos(offset) if hexagonal else 1.0
                nut_vertices.append((side * depth, radius * r * scale * math.cos(angle),
                                     radius * r * scale * math.sin(angle)))
        for row in range(len(nut_profile)):
            next_row = (row + 1) % len(nut_profile)
            for index in range(nut_segments):
                next_index = (index + 1) % nut_segments
                nut_faces.append((row * nut_segments + index, row * nut_segments + next_index,
                                  next_row * nut_segments + next_index, next_row * nut_segments + index))
        nut = mesh('Centre lock nut', nut_vertices, nut_faces, metal, pivot)
        for face in nut.data.polygons[2*nut_segments:3*nut_segments]:
            face.use_smooth = False
        spindle_end = tread_width * .55 + .014
        v.cylinder('Recessed spindle end', (side * (spindle_end + nut_base) * .5, 0, 0),
                   r * .057, spindle_end - nut_base + .008, brake_steel,
                   vertices=24, root=pivot, bevel_segments=1)
        # Stepped rotor and hub flange share the tyre pivot, behind the spokes.
        # Emit only exposed faces of radial cells. The middle layer has
        # twelve solid ribs with open air passages between the two plates.
        depths = [.245, .266, .304, .325, .365]
        radii = [.19, .25, .42, .565]
        segments = 48
        occupied = set()
        for layer in range(4):
            for band in range(3):
                for segment in range(segments):
                    if (layer == 3 and band > 0) or (layer == 0 and band == 0):
                        continue
                    if layer == 1 and segment % 4 >= 1:
                        continue
                    occupied.add((layer, band, segment))
        rotor_vertices = []
        rotor_faces = []
        swept_faces = []
        vertex_indices = {}

        def rotor_vertex(layer, band, segment):
            key = (layer, band, segment % segments)
            if key not in vertex_indices:
                angle = math.tau * key[2] / segments
                radius = radii[band] * r
                vertex_indices[key] = len(rotor_vertices)
                rotor_vertices.append((side * depths[layer] * tread_width,
                                       radius * math.cos(angle), radius * math.sin(angle)))
            return vertex_indices[key]

        for layer, band, segment in sorted(occupied):
            following = segment + 1
            a, b = layer, layer + 1
            c, d = band, band + 1
            boundaries = [
                ((a-1,c,segment), [(a,c,segment),(a,d,segment),(a,d,following),(a,c,following)]),
                ((b,c,segment), [(b,c,segment),(b,c,following),(b,d,following),(b,d,segment)]),
                ((a,c-1,segment), [(a,c,segment),(a,c,following),(b,c,following),(b,c,segment)]),
                ((a,d,segment), [(a,d,segment),(b,d,segment),(b,d,following),(a,d,following)]),
                ((a,c,(segment-1)%segments), [(a,c,segment),(b,c,segment),(b,d,segment),(a,d,segment)]),
                ((a,c,following%segments), [(a,c,following),(a,d,following),(b,d,following),(b,c,following)]),
            ]
            for neighbor, corners in boundaries:
                if neighbor not in occupied:
                    if neighbor == (3, band, segment) and band > 0:
                        swept_faces.append(len(rotor_faces))
                    rotor_faces.append(tuple(rotor_vertex(*corner) for corner in corners))
        rotor = mesh('917 brake rotor', rotor_vertices, rotor_faces, brake_steel, pivot)
        rotor.data.materials.append(rotor_sweep)
        for face_index in swept_faces:
            rotor.data.polygons[face_index].material_index = 1
        carrier = bpy.data.objects.new('917 fixed caliper carrier', None)
        bpy.context.collection.objects.link(carrier)
        carrier.parent = pivot
        # Clear the spinning disc between the two cheeks and under the bridge.
        inner_cheek = depths[0] * tread_width - .0085
        outer_cheek = depths[3] * tread_width + .0085
        bridge_inner = inner_cheek - .009
        bridge_outer = tread_width * .34
        v.cube('Caliper bridge', (side * (bridge_inner + bridge_outer) * .5, r * .598, 0),
               (bridge_outer - bridge_inner, .013, .079), caliper_alloy, .004, carrier)
        for cheek in (inner_cheek, outer_cheek):
            v.cube('Caliper cheek', (side * cheek, r * .543, 0),
                   (.013, .034, .078), caliper_alloy, .006, carrier)
        for z in [-.022, .022]:
            v.cylinder('Caliper piston casting', (side * (outer_cheek + .0045), r * .542, z),
                       .013, .0095, caliper_alloy, vertices=12, root=carrier, bevel_segments=1)
        fitting_height = r * .543 + .017
        outer_union = outer_cheek - .007
        for seat in (inner_cheek, outer_union):
            fitting = v.cylinder('Caliper crossover union', (side * seat, fitting_height, .016),
                                 .004, .006, metal, axis_x=False, vertices=6,
                                 root=carrier, bevel_segments=1)
            fitting.rotation_euler = (math.pi / 2, math.radians(16), 0)
        pipe_height = r * .584
        v.pipe('Caliper crossover pipe', [
            (side * inner_cheek, fitting_height, .016),
            (side * inner_cheek, pipe_height, .035),
            (side * (inner_cheek + .004), pipe_height, .043),
            (side * (outer_union - .004), pipe_height, .043),
            (side * outer_union, pipe_height, .035),
            (side * outer_union, fitting_height, .016),
        ], .0022, metal, carrier)
        bleeder = v.cylinder('Caliper bleed nipple', (side * outer_union, fitting_height, -.016),
                             .0035, .006, metal, axis_x=False, vertices=6,
                             root=carrier, bevel_segments=1)
        bleeder.rotation_euler = (math.pi / 2, math.radians(16), 0)
        if y < 0:
            # The steering axis passes through both wishbone joints.
            v.profile_loft('Front cast steering upright', [
                [(side * (x + dx), dy, z)
                 for dx, dy in ((-w,-length), (w,-length), (w,length), (-w,length))]
                for z, x, w, length in [
                    (-.116, 0, .017, .024), (-.067, -.028, .025, .030),
                    (0, -.052, .034, .039), (.062, -.022, .025, .030),
                    (.115, 0, .017, .023),
                ]
            ], caliper_alloy, carrier)
            v.cylinder('Front stub axle', (side*.013, 0, 0), .034, .135, brake_steel,
                       root=carrier, vertices=24, bevel_segments=1)
            v.profile_loft('Front steering arm', [
                [(side * (x + dx), local_y, .005 + z)
                 for dx, z in ((-width,-height), (width,-height), (width,height), (-width,height))]
                for local_y, x, width, height in [
                    (-.099, -.065, .011, .010), (-.078, -.065, .016, .011),
                    (-.025, -.055, .019, .015), (.002, -.052, .017, .014),
                ]
            ], caliper_alloy, carrier)
            outer_joint = bpy.data.objects.new('917 outer steering joint', None)
            bpy.context.collection.objects.link(outer_joint)
            outer_joint.parent = carrier
            outer_joint.location = (side * -.065, -.088, .005)
        pivot.location=(side*half_track,y,r)

# Visible rear frame: a broad V around the transaxle, not a closed bumper.
def strut(label,a,b,radius=.016,finish=metal):
    a,b=Vector(a),Vector(b)
    ob=v.cylinder(label,(a+b)*.5,radius,(b-a).length,finish,axis_x=False,vertices=16,root=root)
    ob.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return ob
front_suspension_steel = v.material('917 front suspension satin steel', (.18, .19, .18), .68, .47)
front_link_mounts = [
    (.202, .447, -1.208, -.995),
    (.428, .477, -1.187, -1.017),
]
for side in (-1, 1):
    for z, inner_x, forward, aft in front_link_mounts:
        joint = (side*.84, -1.10, z)
        for mount_y in (forward, aft):
            pivot_point = (side * inner_x, mount_y, z)
            strut('Front wishbone branch', pivot_point, joint, .012, front_suspension_steel)
            bush = v.cylinder('Front wishbone chassis bush', pivot_point, .018, .036,
                              metal, axis_x=False, vertices=20, root=root, bevel_segments=1)
            bush.rotation_euler.x = math.pi / 2
        v.cylinder('Front wishbone ball joint', joint, .020, .022, metal,
                   axis_x=False, vertices=24, root=root, bevel_segments=1)
        strut('Front suspension frame rail', (side * inner_x, forward, z),
              (side * inner_x, aft, z), .014, front_suspension_steel)
    strut('Front suspension frame brace', (side*.447, -1.208, .202),
          (side*.477, -1.017, .428), .015, front_suspension_steel)
strut('Front chassis crossmember', (-.447,-1.208,.202), (.447,-1.208,.202), .022, front_suspension_steel)
v.cylinder('Front steering rack housing', (0, -1.188, .320), .024, .550,
           front_suspension_steel, root=root, vertices=24, bevel_segments=1)
for side in (-1, 1):
    inner_joint = bpy.data.objects.new('917 inner steering joint', None)
    bpy.context.collection.objects.link(inner_joint)
    inner_joint.parent = root
    inner_joint.location = (side * .329, -1.188, .320)
    strut('Steering rack gaiter', (side*.264, -1.188, .320),
          (side*.332, -1.188, .320), .018, rubber)
    strut('Steering rack mount', (side*.194, -1.208, .202),
          (side*.194, -1.188, .320), .012, front_suspension_steel)
    strut('917 steering tie rod', inner_joint.location,
          (side*.775, -1.188, .320), .008, metal)
for side in [-1,1]:
    strut('Lower rear chassis rail',(side*.58,.64,.19),(side*.58,1.94,.19))
    strut('Rear diagonal brace',(side*.90,1.91,.62),(side*.30,1.92,.17))
    strut('Rear longitudinal diagonal',(side*.30,1.92,.17),(side*.58,.65,.22))
strut('Lower rear cross tube',(-.60,1.92,.17),(.60,1.92,.17),.019)
strut('Upper rear cross tube',(-.93,1.91,.62),(.93,1.91,.62),.017)
# The open rear frame has two uprights flanking the spare wheel and
# gearbox. Their inward rake leaves both exhaust mouths in the clear.
rear_frame_steel = v.material('917 satin rear frame steel', (.135, .152, .153), .65, .46)
for side in (-1, 1):
    foot = Vector((side*.421,1.920,.170))
    shoulder = Vector((side*.487,1.910,.620))
    strut('Rear gearbox bay frame upright', foot, shoulder, .013, rear_frame_steel)
    axis = (shoulder-foot).normalized()
    for position in (foot + axis*.023, shoulder-axis*.023):
        ferrule = v.cylinder('Rear frame upright joint collar', position, .017, .024,
                             rear_frame_steel, axis_x=False, vertices=20, root=root, bevel_segments=1)
        ferrule.rotation_euler = axis.to_track_quat('Z', 'Y').to_euler()
hinge_steel = v.material('917 stamped hinge steel', (.23, .25, .26), .65, .43)
for side in (-1, 1):
    mount_x = side * .84
    v.cube('Rear clamshell hinge backing plate', (mount_x, 1.919, .649),
           (.084, .050, .010), hinge_steel, .003, root)
    v.cube('Rear clamshell hinge tube seat', (mount_x, 1.914, .619),
           (.066, .035, .021), hinge_steel, .004, root)
    for offset in (-.023, .023):
        ear = v.cube('Rear clamshell hinge ear', (mount_x + offset, 1.928, .632),
                     (.012, .041, .039), hinge_steel, .004, root)
        ear.rotation_euler.x = math.radians(-18)
    v.cylinder('Rear clamshell hinge knuckle', (mount_x, 1.944, .632), .012,
               .035, metal, root=root, vertices=24, bevel_segments=1)
    v.cylinder('Rear clamshell hinge pin', (mount_x, 1.944, .632), .006,
               .075, metal, root=root, vertices=16, bevel_segments=1)
fan_housing = v.material('917 amber resin fan shroud', (.56, .34, .090), 0, .48)
fan_blade = v.material('917 pale composite fan blades', (.73, .49, .151), 0, .43)
fan_sections = [(.155, .441), (.175, .442), (.193, .513),
                (.191, .542), (.166, .542), (.153, .524)]
fan_vertices = []
fan_faces = []
for radius, height in fan_sections:
    for index in range(56):
        angle = math.tau * index / 56
        fan_vertices.append((radius*math.cos(angle), fan_y+radius*math.sin(angle), height))
for row in range(len(fan_sections)):
    next_row = (row+1) % len(fan_sections)
    for index in range(56):
        following = (index+1) % 56
        fan_faces.append((row*56+index, row*56+following,
                          next_row*56+following, next_row*56+index))
mesh('Flat-twelve cooling fan shroud', fan_vertices, fan_faces, fan_housing)
v.cylinder('Cooling fan shadow and mounting plate', (0, fan_y, .437), .156, .016,
           black, axis_x=False, vertices=48, root=root)
fan_blades = []
for index in range(6):
    blade_angle = index * math.tau / 6
    sections = []
    for radius, sweep, chord, pitch in [
        (.033, -.15, .55, .013), (.065, -.11, .58, .015),
        (.112, .02, .44, .011), (.149, .20, .29, .007),
    ]:
        section = []
        for edge, thickness in [(-1, -1), (1, -1), (1, 1), (-1, 1)]:
            angle = blade_angle + sweep + edge*chord/2
            section.append((radius*math.cos(angle), fan_y+radius*math.sin(angle),
                            .500 + edge*pitch + thickness*.003))
        sections.append(section)
    fan_blades.append(v.profile_loft('Swept composite fan blade', sections, fan_blade, root))
fan_hub = v.cylinder('Cooling fan alloy hub', (0, fan_y, .503), .044, .034,
                     metal, axis_x=False, vertices=32, root=root)
fan_fastener = v.cylinder('Cooling fan centre fastener', (0, fan_y, .525), .016, .014,
                          metal, axis_x=False, vertices=6, root=root)
fan_pivot = bpy.data.objects.new('917 Cooling Fan Pivot', None)
bpy.context.collection.objects.link(fan_pivot)
fan_pivot.parent = root
fan_pivot.location = (0, fan_y, .503)
for part in [*fan_blades, fan_hub, fan_fastener]:
    part.parent = fan_pivot
    part.location -= fan_pivot.location

intake_casting = v.material('917 flat-twelve intake casting', (.19, .16, .12), .43, .58)
intake_composite = v.material('917 intake trumpet composite', (.36, .23, .097), 0, .51)
intake_throat = v.material('917 shaded intake throat', (.068, .046, .024), 0, .69)
intake_vertices = []
intake_faces = []
intake_profile = [
    (.018, .447), (.019, .483), (.022, .521), (.032, .548),
    (.032, .552), (.028, .552), (.019, .520), (.015, .475), (.014, .447),
]
intake_segments = 24
for side in (-1, 1):
    v.cube('Flat-twelve intake manifold bank', (side*.229, .914, .424),
           (.092, .515, .061), intake_casting, .013, root)
    for cylinder in range(6):
        inlet_y = .707 + cylinder*.083
        first = len(intake_vertices)
        for radius, height in intake_profile:
            rear_clearance = max(0, cylinder-3)
            center_x = side*(.229 + (height-.447)*(.12 - .25*rear_clearance))
            raised_height = height + (height-.447)*.14*rear_clearance
            for segment in range(intake_segments):
                angle = math.tau * segment / intake_segments
                intake_vertices.append((center_x + radius*math.cos(angle),
                                        inlet_y + radius*math.sin(angle), raised_height))
        for row in range(len(intake_profile)):
            next_row = (row+1) % len(intake_profile)
            for segment in range(intake_segments):
                following = (segment+1) % intake_segments
                intake_faces.append((first + row*intake_segments + segment,
                                     first + row*intake_segments + following,
                                     first + next_row*intake_segments + following,
                                     first + next_row*intake_segments + segment))
trumpets = mesh('Twelve open intake trumpets', intake_vertices, intake_faces, intake_composite)
trumpets.data.materials.append(intake_throat)
for face in trumpets.data.polygons:
    if face.index // intake_segments % len(intake_profile) >= 5:
        face.material_index = 1

ignition_red = v.material('917 deep red ignition insulation', (.43, .028, .016), 0, .54)
ignition_cap = v.material('917 dark phenolic distributor cap', (.105, .055, .025), 0, .53)
for side in (-1, 1):
    v.cylinder('Ignition distributor alloy base', (side*.264, 1.192, .457),
               .031, .031, metal, axis_x=False, vertices=24, root=root)
    v.cylinder('Ignition distributor phenolic cap', (side*.264, 1.192, .481),
               .030, .021, ignition_cap, axis_x=False, vertices=24, root=root)
    v.pipe('Ignition cable loom', [
        (side*.264, 1.192, .490), (side*.276, 1.181, .511),
        (side*.282, 1.158, .521), (side*.282, .979, .521),
        (side*.281, .790, .515), (side*.277, .716, .510),
    ], .008, ignition_red, root)
    for cylinder in range(6):
        inlet_y = .707 + cylinder*.083
        branch_z = .510 + .011 * min(cylinder/3, 1.0)
        plug_y = inlet_y + .014
        v.cylinder('Ignition plug rubber boot', (side*.260, plug_y, .462),
                   .008, .016, black, axis_x=False, vertices=12, root=root)
        v.pipe('Ignition cable branch', [
            (side*.281, inlet_y+.010, branch_z),
            (side*.276, plug_y, branch_z-.007),
            (side*.266, plug_y, branch_z-.022),
            (side*.260, plug_y, .467),
        ], .0038, ignition_red, root)
    for y, z in ((.828, .516), (1.000, .522)):
        v.cube('Ignition loom aluminium clip', (side*.282, y, z),
               (.021, .011, .019), metal, .003, root)

gearbox_cast = v.material('917 blasted gearbox casting', (.20, .21, .22), .45, .56)
gearbox_sections = [(.95, .19, .47), (1.48, .20, .49), (1.80, .14, .42), (1.94, .085, .36)]
v.profile_loft('Exposed cast transaxle',
               [[(-w,y,.20),(w,y,.20),(w,y,h),(-w,y,h)] for y,w,h in gearbox_sections],
               gearbox_cast, root)
# Follow the housing taper with the foot of each inset casting rib.
for side in [-1, 1]:
    for height in [.241, .285, .329]:
        rings = []
        for y, projection in [(1.57, .004), (1.62, .023), (1.80, .023), (1.92, .005)]:
            if y <= 1.80:
                case_half_width = .20 - .06 * (y - 1.48) / .32
            else:
                case_half_width = .14 - .055 * (y - 1.80) / .14
            rings.append([(side * (case_half_width + depth), y, height + rise)
                          for depth, rise in [(-.007,-.009),(projection,-.006),
                                              (projection,.006),(-.007,.009)]])
        v.profile_loft('Transaxle side casting rib', rings, gearbox_cast, root)
v.cube('Transaxle rear cover flange', (0, 1.940, .28),
       (.181, .016, .166), gearbox_cast, .007, root)
v.cube('Transaxle rear cover casting', (0, 1.956, .28),
       (.142, .025, .121), gearbox_cast, .012, root)
for lateral in [-.070, .070]:
    for height in [.219, .28, .341]:
        bolt = v.cylinder('Gearbox cover hex bolt', (lateral, 1.952, height),
                          .006, .009, metal, axis_x=False, vertices=6, root=root)
        bolt.rotation_euler.x = math.pi / 2
plug = v.cylinder('Gearbox inspection plug', (0, 1.972, .311),
                  .012, .012, metal, axis_x=False, vertices=6, root=root)
plug.rotation_euler.x = math.pi / 2
# The rear oil-pump housing projects from the lower face of the transaxle.
pump_y = 1.979
pump_z = .257
for label, y, radius, depth, finish, segments in [
    ('Oil pump mounting flange', pump_y, .043, .020, gearbox_cast, 24),
    ('Oil pump cast housing', 1.997, .033, .027, gearbox_cast, 32),
    ('Oil pump machined end cap', 2.013, .025, .009, metal, 32),
]:
    part = v.cylinder(label, (0, y, pump_z), radius, depth, finish,
                      axis_x=False, vertices=segments, root=root, bevel_segments=1)
    part.rotation_euler.x = math.pi / 2
for index in range(3):
    angle = math.tau * index / 3 + math.pi / 2
    bolt = v.cylinder('Oil pump flange screw',
                      (.036 * math.cos(angle), 1.990, pump_z + .036 * math.sin(angle)),
                      .004, .005, metal, axis_x=False, vertices=6, root=root)
    bolt.rotation_euler.x = math.pi / 2
# Rear-mounted period spare tyre above the differential; the centre stays open.
spare_profile = [(.19, .44), (.26, .44), (.273, .449), (.281, .463)]
spare_groove_rows = []
for height in (.480, .504, .529, .555, .581, .606, .630):
    spare_groove_rows.append(len(spare_profile) + 1)
    spare_profile.extend([
        (.282, height - .004), (.278, height - .002),
        (.278, height + .002), (.282, height + .004),
    ])
spare_profile.extend([(.281, .644), (.273, .659), (.26, .67), (.19, .67)])
spare_segments = 96
spare_vertices = []
spare_faces = []
for radius, height in spare_profile:
    for segment in range(spare_segments):
        angle = math.tau * segment / spare_segments
        spare_vertices.append((radius * math.cos(angle), 1.46 + radius * math.sin(angle), height))
for row in range(len(spare_profile)):
    next_row = (row + 1) % len(spare_profile)
    for segment in range(spare_segments):
        following = (segment + 1) % spare_segments
        spare_faces.append((row * spare_segments + segment, row * spare_segments + following,
                            next_row * spare_segments + following, next_row * spare_segments + segment))
spare_tire = mesh('Horizontal rear spare tyre', spare_vertices, spare_faces, rubber)
spare_tire.data.materials.append(tread_groove)
for row in spare_groove_rows:
    for index in range(row * spare_segments, (row + 1) * spare_segments):
        spare_tire.data.polygons[index].material_index = 1
# A shallow spare-wheel rim and a centre clamp sit inside the tyre opening.
spare_rim = [(.151, .593), (.195, .593), (.199, .634), (.166, .645), (.151, .629)]
rim_vertices = []
rim_faces = []
for radius, height in spare_rim:
    for segment in range(48):
        angle = math.tau * segment / 48
        rim_vertices.append((radius * math.cos(angle), 1.46 + radius * math.sin(angle), height))
for row in range(len(spare_rim)):
    following_row = (row + 1) % len(spare_rim)
    for segment in range(48):
        following = (segment + 1) % 48
        rim_faces.append((row * 48 + segment, row * 48 + following,
                          following_row * 48 + following, following_row * 48 + segment))
mesh('Spare wheel rim', rim_vertices, rim_faces, black)
for index in range(5):
    angle = math.tau * index / 5
    spoke = v.cube('Spare wheel spoke', (.105 * math.cos(angle), 1.46 + .105 * math.sin(angle), .611),
                   (.124, .030, .018), black, .006, root)
    spoke.rotation_euler.z = angle
v.cylinder('Spare wheel hub', (0, 1.46, .612), .061, .031, black,
           axis_x=False, vertices=24, root=root)
v.cylinder('Spare wheel retaining shaft', (0, 1.46, .547), .010, .197, metal,
           axis_x=False, vertices=16, root=root)
v.cylinder('Spare wheel clamp washer', (0, 1.46, .633), .036, .011, metal,
           axis_x=False, vertices=32, root=root)
v.cube('Spare wheel clamp grip', (0, 1.46, .647), (.076, .016, .014), metal, .005, root)
# Offset the retaining strap so the centre clamp remains accessible.
webbing = v.material('917 spare restraint webbing', (.24, .12, .036), 0, .88)
strap_y = 1.55
strap_profile = [
    (-.331, .524), (-.285, .590), (-.263, .645), (-.238, .674),
    (-.202, .680), (.202, .680), (.238, .674), (.263, .645),
    (.285, .590), (.331, .524),
]
v.profile_loft('Spare wheel retaining strap', [
    [(x, strap_y-.019, z-.006), (x, strap_y+.019, z-.006),
     (x, strap_y+.019, z+.006), (x, strap_y-.019, z+.006)]
    for x, z in strap_profile
], webbing, root)
strut('Spare wheel cradle cross tube', (-.345, strap_y, .431),
      (.345, strap_y, .431), .017)
for side in (-1, 1):
    strut('Spare cradle frame support', (side*.383, strap_y, .186),
          (side*.331, strap_y, .521), .015)
    v.cube('Spare restraint anchor tab', (side*.331, strap_y, .519),
           (.058, .047, .020), gearbox_cast, .004, root)
for dy in (-.023, .023):
    v.cube('Spare restraint buckle rail', (.104, strap_y+dy, .683),
           (.069, .008, .015), metal, .003, root)
for x in (.073, .104, .135):
    v.cube('Spare restraint buckle crossbar', (x, strap_y, .685),
           (.008, .046, .011), metal, .003, root)
suspension_tube = v.material('917 graphite rear suspension tubing', (.13,.145,.143), .67, .42)
for side in (-1, 1):
    lower_joint = Vector((side*.607, 1.197, .182))
    upper_joint = Vector((side*.598, 1.207, .479))
    v.profile_loft('Rear cast hub carrier', [
        [(side*.600+dx, 1.201+dy, z)
         for dx, dy in ((-w,-length), (w,-length), (w,length), (-w,length))]
        for z, w, length in ((.17,.019,.023), (.231,.030,.037), (.325,.039,.037),
                             (.410,.027,.039), (.486,.016,.025))
    ], gearbox_cast, root)
    for joint, mounts in [
        (lower_joint, ((side*.507,.971,.207), (side*.392,1.505,.186))),
        (upper_joint, ((side*.471,.999,.440), (side*.449,1.424,.456))),
    ]:
        for pivot in mounts:
            strut('Rear wishbone branch', pivot, joint, .012, suspension_tube)
            bush = v.cylinder('Rear wishbone chassis bush', pivot, .018, .035,
                              metal, axis_x=False, vertices=20, root=root, bevel_segments=1)
            bush.rotation_euler.x = math.pi/2
        v.cylinder('Rear upright ball joint cap', joint, .018, .027,
                   metal, axis_x=False, vertices=20, root=root, bevel_segments=1)
    strut('Rear upper suspension mounting brace', (side*.471,.999,.440),
          (side*.503,.999,.207), .014, suspension_tube)
    strut('Rear upper suspension mounting brace', (side*.449,1.424,.456),
          (side*.409,1.424,.19), .014, suspension_tube)

spring_steel = v.material('917 coated spring steel', (.23, .056, .016), .42, .39)


def suspension_spring(name, lower, axis, start, travel, radius, wire_radius, turns):
    lateral = Vector((1, 0, 0))
    lateral = (lateral - axis * lateral.dot(axis)).normalized()
    transverse = axis.cross(lateral)
    segments = turns*20
    sides = 8
    coil_vertices = []
    coil_faces = []
    for segment in range(segments + 1):
        fraction = segment / segments
        angle = fraction * turns * math.tau
        radial = math.cos(angle)*lateral + math.sin(angle)*transverse
        circumferential = axis.cross(radial)
        tangent = (circumferential*(radius*turns*math.tau) + axis*travel).normalized()
        cross_section = tangent.cross(radial)
        center = lower + axis*(start + fraction*travel) + radial*radius
        for index in range(sides):
            roll = index * math.tau / sides
            coil_vertices.append(center + wire_radius*(math.cos(roll)*radial +
                                                  math.sin(roll)*cross_section))
            if segment:
                current = segment*sides + index
                following = segment*sides + (index + 1) % sides
                coil_faces.append((current-sides, following-sides, following, current))
    coil_faces.append(tuple(reversed(range(sides))))
    coil_faces.append(tuple(range(segments*sides, (segments + 1)*sides)))
    mesh(name, coil_vertices, coil_faces, spring_steel)


for side in (-1, 1):
    lower = Vector((side*.615, -1.10, .225))
    upper = Vector((side*.502, -1.10, .494))
    axis = (upper - lower).normalized()
    strut('Front damper body', lower, lower + axis*.151, .019, brake_steel)
    strut('Front damper piston rod', lower + axis*.133, upper, .008, metal)
    for distance in (.038, .233):
        seat = lower + axis * distance
        strut('Front damper spring seat', seat - axis*.007, seat + axis*.007, .041, brake_steel)
    suspension_spring('Front helical suspension spring', lower, axis, .043, .185, .033, .0045, 7)
    strut('Front damper lower saddle', (side*.615, -1.165, .205),
          (side*.615, -1.034, .205), .016, front_suspension_steel)
    strut('Front damper lower eye', (side*.615, -1.10, .205), lower, .013, metal)
    for mount_y in (-1.187, -1.017):
        strut('Front damper upper brace', (side*.477, mount_y, .428),
              upper, .011, front_suspension_steel)

for side in (-1, 1):
    lower = Vector((side*.62, 1.30, .24))
    upper = Vector((side*.62, 1.38, .60))
    axis = (upper - lower).normalized()
    strut('Rear damper body', lower, lower + axis*.211, .025)
    strut('Rear damper piston rod', lower + axis*.18, upper, .011)
    for distance in (.044, .306):
        seat = lower + axis*distance
        strut('Rear damper spring seat', seat - axis*.010, seat + axis*.010, .055)
    strut('Rear damper lower bracket', (side*.58, 1.30, .19), lower, .020)
    strut('Rear damper upper brace', upper, (side*.72, 1.914, .485), .017)

    suspension_spring('Rear helical suspension spring', lower, axis, .052, .246, .045, .0065, 7)


def tail_flap(name, center, width, length, tilt_degrees):
    # Dense longitudinal sections preserve the shallow rise and thin lip.
    rotation = Euler((math.radians(tilt_degrees), 0, 0)).to_matrix()
    origin = Vector(center)
    panel_sections = []
    for index in range(13):
        along = index / 12
        half_width = width * .5 * (1.0 - .055*along)
        camber = .031*along**3
        thickness = .029 - .018*along
        y = (along - .5) * length
        bevel = min(.005, thickness*.28)
        section = [
            (-half_width+bevel, y, camber-thickness/2),
            (half_width-bevel, y, camber-thickness/2),
            (half_width, y, camber-thickness/2+bevel),
            (half_width, y, camber+thickness/2-bevel),
            (half_width-bevel, y, camber+thickness/2),
            (-half_width+bevel, y, camber+thickness/2),
            (-half_width, y, camber+thickness/2-bevel),
            (-half_width, y, camber-thickness/2+bevel),
        ]
        panel_sections.append([origin + rotation @ Vector(point) for point in section])
    v.profile_loft(name, panel_sections, white, root)
    for lateral in (-.30, .30):
        hinge_center = origin + rotation @ Vector((width*lateral, -.405*length, -.009))
        strut('Tail flap hinge barrel', hinge_center - Vector((.035, 0, 0)),
              hinge_center + Vector((.035, 0, 0)), .010)
        for offset in (-.36, -.22):
            along = offset + .5
            top_z = .031*along**3 + (.029 - .018*along)/2
            top = origin + rotation @ Vector((width*lateral, length*offset, top_z+.001))
            fastener = v.cylinder('Tail flap flush fastener', top, .007, .004, metal,
                                  axis_x=False, vertices=10, root=root, bevel_segments=1)
            fastener.rotation_euler.x = math.radians(tilt_degrees)
    return origin, rotation

exhaust_soot = v.material('917 dry exhaust soot', (.027, .023, .019), 0, .86)
exhaust_skin = v.material('917 brushed exhaust steel', (.33, .29, .24), .68, .47)
steel_shader = next(node for node in exhaust_skin.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
oxidation = exhaust_skin.node_tree.nodes.new('ShaderNodeVertexColor')
oxidation.layer_name = 'Exhaust oxidation'
exhaust_skin.node_tree.links.new(oxidation.outputs['Color'], steel_shader.inputs['Base Color'])
rear_red = v.material('Tail lamp 917 red optics', (.47, .008, .006), 0, .28)
rear_amber = v.material('917 amber rear optical lens', (.70, .20, .012), 0, .28)
rear_red_prisms = []
rear_amber_prisms = []
exhaust_stations = [
    # Lateral offset, longitudinal position, height, outer radius.
    (.223, 1.24, .385, .042),
    (.234, 1.37, .373, .047),
    (.256, 1.49, .359, .061),
    (.278, 1.60, .344, .066),
    (.293, 1.73, .331, .064),
    (.309, 1.88, .321, .060),
    (.310, 1.888, .321, .063),
    (.311, 1.911, .320, .063),
    (.312, 1.919, .320, .060),
    (.314, 1.950, .319, .059),
    (.316, 1.972, .318, .058),
    (.317, 1.986, .318, .057),
    (.318, 2.003, .317, .0565),
    (.319, 2.018, .317, .056),
    (.319, 2.020, .317, .055),
]
exhaust_tint = [
    (1.24, (.33, .29, .24)), (1.88, (.33, .29, .24)),
    (1.919, (.26, .21, .16)), (1.950, (.21, .137, .078)),
    (1.972, (.136, .097, .088)), (1.986, (.175, .143, .144)),
    (2.003, (.105, .094, .082)), (2.018, (.067, .055, .045)),
    (2.020, (.12, .102, .084)),
]
exhaust_color_channels = [
    [(distance, color[channel]) for distance, color in exhaust_tint] for channel in range(3)
]
for side in (-1, 1):
    sections = exhaust_stations + [
        (x, y, z, radius-.004)
        for x, y, z, radius in reversed(exhaust_stations)
    ]
    segment_count = 40
    vertices = []
    faces = []
    for x, y, z, radius in sections:
        for index in range(segment_count):
            angle = index * math.tau / segment_count
            vertices.append((side*x + radius*math.cos(angle), y, z + radius*math.sin(angle)))
    for row in range(len(sections)):
        following_row = (row+1) % len(sections)
        for index in range(segment_count):
            following = (index+1) % segment_count
            faces.append((row*segment_count+index, row*segment_count+following,
                          following_row*segment_count+following, following_row*segment_count+index))
    outlet = mesh('Open curved exhaust collector', vertices, faces, exhaust_skin)
    for finish in (metal, exhaust_soot):
        outlet.data.materials.append(finish)
    colors = outlet.data.color_attributes.new(name=oxidation.layer_name, type='FLOAT_COLOR', domain='POINT')
    for row, (_, y, _, _) in enumerate(sections):
        base_color = [value(y, channel) for channel in exhaust_color_channels]
        for index in range(segment_count):
            angle = index * math.tau / segment_count
            variation = 1.0 + .07 * math.sin(3 * angle + side * y * 18) + .025 * math.cos(7 * angle)
            colors.data[row * segment_count + index].color = (*(component * variation for component in base_color), 1.0)
    for face in outlet.data.polygons:
        row = face.index // segment_count
        if row >= len(exhaust_stations):
            face.material_index = 2
        elif row in (5, 6, 7):
            face.material_index = 1
    # Carry the collector from the gearbox flange, leaving the pump accessible.
    hanger_stations = [
        (.081, 1.941, .274, .010, .037),
        (.112, 1.932, .272, .011, .032),
        (.157, 1.913, .258, .011, .017),
        (.238, 1.902, .251, .013, .010),
        (.297, 1.902, .257, .016, .009),
        (.319, 1.902, .259, .014, .009),
    ]
    v.profile_loft('Formed gearbox exhaust cradle', [
        [(side * x, y + dy, z + dz)
         for dy, dz in ((-w, -h), (w, -h), (w, h), (-w, h))]
        for x, y, z, w, h in hanger_stations
    ], metal, root)
    for z in (.248, .297):
        bolt = v.cylinder('Exhaust cradle fixing', (side*.081, 1.952, z),
                          .006, .007, gearbox_cast, axis_x=False, vertices=6, root=root)
        bolt.rotation_euler.x = math.pi / 2
    tail_flap('Upswept outer tail flap', (side*.64, 1.853, .733), .70, .36, 22)
    # Keep the fin's foot inside the fender and ease it into the crest.
    fin_rings = []
    for y, rise, half_base in [
        (1.328,.013,.008), (1.390,.022,.012), (1.465,.036,.017),
        (1.543,.060,.019), (1.624,.086,.020), (1.735,.124,.019),
        (1.851,.173,.016), (1.951,.211,.014), (2.002,.202,.012),
        (2.018,.183,.010),
    ]:
        center_x = side*(width(y)-.031)
        foot = top(center_x, y) - .019
        shape = [
            (-1.0,0), (1.0,0), (.97,.13), (.80,.32), (.63,.57),
            (.42,.81), (.23,.95), (0,1.0), (-.23,.95), (-.42,.81),
            (-.63,.57), (-.80,.32), (-.97,.13),
        ]
        fin_rings.append([(center_x + x*half_base, y, foot + (.013 + .80*(rise-.013))*z) for x, z in shape])
    fin = v.profile_loft('Temporary faired rear outer fin', fin_rings, white, root)
    mod = body.modifiers.new('Integrate rear outer fin', 'BOOLEAN')
    mod.operation = 'UNION'
    mod.solver = 'EXACT'
    mod.object = fin
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(fin, do_unlink=True)
    mount_x = side*.73
    v.cube('Rear lamp support lug', (mount_x, 1.931, .601),
           (.112, .062, .068), gearbox_cast, .006, root)
    v.cube('Rear lamp carrier', (mount_x, 1.965, .559),
           (.235, .084, .092), black, .014, root)
    v.cube('Rear lamp satin bezel', (mount_x, 2.007, .559),
           (.217, .014, .078), metal, .011, root)
    v.cube('Rear lamp lens gasket', (mount_x, 2.015, .559),
           (.205, .008, .067), rubber, .009, root)
    for offset, finish, edges in [
        (-.044, rear_red, rear_red_prisms), (.044, rear_amber, rear_amber_prisms)
    ]:
        lens_x = mount_x + side*offset
        name = '917 rear indicator' if offset > 0 else 'Rear red brake lens'
        v.cube(name, (lens_x, 2.022, .559), (.081, .016, .057), finish, .007, root)
        for row in (-2, -1, 0, 1, 2):
            edges.append(v.cube('Rear lens horizontal prism', (lens_x, 2.030, .559 + row*.009),
                                (.070, .004, .0025), finish, .001, root))
    for offset in (-.097, .097):
        screw = v.cylinder('Rear lens retaining screw', (mount_x + offset, 2.020, .559),
                           .0036, .004, metal, axis_x=False, vertices=12, root=root)
        screw.rotation_euler.x = math.pi/2
centre_flap_origin, centre_flap_rotation = tail_flap(
    'Raised centre tail flap', (0, 1.75, .786), .55, .32, 19)
for side in (-1, 1):
    attachment = centre_flap_origin + centre_flap_rotation @ Vector((side*.23,.041,.006))
    strut('Centre flap mounting stay', (side*.23,1.91,.62), attachment, .012)

# Low racing cockpit, with the steering rim tilted toward the seated driver.
seat = v.material('917 deep red woven seat', (.30, .029, .020), 0, .88)
seat_edge = v.material('917 seat bolster fabric', (.24, .017, .014), 0, .81)
belt_webbing = v.material('917 charcoal harness webbing', (.033, .035, .031), 0, .88)
seat_x = -.22
squab_sections = []
for y, half_span, top_z, bottom_z, crown in [
    (-.204,.116,.320,.294,.012), (-.198,.138,.336,.280,.012),
    (-.184,.157,.352,.269,.010), (-.164,.173,.366,.265,.006),
    (-.080,.187,.371,.265,.001), (.066,.177,.367,.265,0),
    (.196,.154,.354,.265,0), (.223,.135,.337,.272,0),
]:
    thickness = top_z - bottom_z
    outline = [
        (-half_span+.023,bottom_z), (0,bottom_z), (half_span-.023,bottom_z),
        (half_span-.009,bottom_z+.10*thickness), (half_span,bottom_z+.29*thickness),
        (half_span,top_z-.25*thickness), (half_span-.007,top_z-.11*thickness),
        (half_span-.021,top_z-.035*thickness), (0,top_z),
        (-half_span+.021,top_z-.035*thickness), (-half_span+.007,top_z-.11*thickness),
        (-half_span,top_z-.25*thickness), (-half_span,bottom_z+.29*thickness),
        (-half_span+.009,bottom_z+.10*thickness),
    ]
    squab_sections.append([
        (seat_x+x, y-crown*(1-(x/half_span)**2), height)
        for x, height in outline
    ])
v.profile_loft('Racing seat rounded squab', squab_sections, seat, root)
for side in (-1, 1):
    x = seat_x + side*.098
    v.cube('Cockpit seat runner', (x,.011,.251), (.036,.450,.032),
           metal, .004, root)
    for y in (-.201, .205):
        v.cylinder('Seat floor mounting bolt', (x,y,.269), .008, .008,
                   gearbox_cast, axis_x=False, vertices=8, root=root, bevel_segments=1)
v.profile_loft('Racing seat reclined back cushion', [
    [(seat_x-w+.017,y-.048,z), (seat_x+w-.017,y-.048,z),
     (seat_x+w,y-.024,z), (seat_x+w,y+.023,z),
     (seat_x+w-.021,y+.043,z), (seat_x-w+.021,y+.043,z),
     (seat_x-w,y+.023,z), (seat_x-w,y-.024,z)]
    for z, y, w in ((.312,.183,.137), (.353,.194,.176), (.444,.216,.166),
                    (.536,.243,.155), (.625,.267,.146), (.675,.278,.119),
                    (.691,.278,.095))
], seat, root)
for side in (-1, 1):
    v.profile_loft('Racing seat side bolster', [
        [(seat_x+side*(lateral+offset),y,z+rise)
         for offset, rise in ((-.022,-.032), (.025,-.032), (.034,-.010),
                              (.026,.016), (-.014,.021), (-.030,0))]
        for y, lateral, z in ((-.152,.129,.345), (-.080,.147,.374),
                              (.029,.147,.391), (.138,.135,.391), (.192,.117,.368))
    ], seat_edge, root)
    v.profile_loft('Racing seat shoulder harness webbing', [
        [(seat_x+side*lateral+offset,y+depth,z)
         for offset, depth in ((-.015,-.002), (.015,-.002), (.015,.002), (-.015,.002))]
        for z, y, lateral in ((.405,.160,.111), (.458,.155,.098), (.545,.179,.091),
                              (.625,.203,.084), (.670,.211,.079), (.686,.249,.077))
    ], belt_webbing, root)
    v.cube('Racing harness adjuster', (seat_x+side*.093,.174,.550),
           (.037,.016,.023), metal, .003, root)

dash_fabric = v.material('917 matte dashboard fabric', (.027, .031, .031), 0, .86)
dashboard_sections = [
    (-.772, .340, .400, .481), (-.730, .401, .395, .519),
    (-.661, .435, .392, .555), (-.605, .432, .394, .561),
    (-.574, .419, .402, .556), (-.568, .407, .413, .550),
]
v.profile_loft('Racing dashboard shroud', [
    [(-width+.018,y,bottom), (width-.018,y,bottom),
     (width,y,bottom+.020), (width,y,height-.030),
     (width-.034,y,height-.006), (0,y,height),
     (-width+.034,y,height-.006), (-width,y,height-.030),
     (-width,y,bottom+.020)]
    for y, width, bottom, height in dashboard_sections
], dash_fabric, root)
v.cube('Dashboard auxiliary switch plate', (.273, -.566, .473),
       (.203, .012, .089), gearbox_cast, .010, root)
for index, x in enumerate((.200, .248, .296, .344)):
    mount = v.cylinder('Toggle switch mounting nut', (x, -.556, .468),
                       .009, .008, metal, axis_x=False, vertices=6, root=root)
    mount.rotation_euler.x = math.pi/2
    strut('Dashboard toggle lever', (x, -.553, .468),
          (x, -.535, .475 if index in (0, 3) else .462), .003)
    indicator = v.cylinder('Dashboard warning light jewel', (x, -.556, .496),
                           .006, .006, rear_red if index < 2 else rear_amber,
                           axis_x=False, vertices=16, root=root, bevel_segments=1)
    indicator.rotation_euler.x = math.pi/2
for x in (.184, .363):
    mount = v.cylinder('Switch plate countersunk mounting screw', (x, -.558, .437),
                       .004, .004, metal, axis_x=False, vertices=12, root=root, bevel_segments=1)
    mount.rotation_euler.x = math.pi/2

needle_red = v.material('917 vermilion tachometer needle', (.68, .035, .015), 0, .45)
for xx,rr in [(-.22,.067),(-.045,.043),(.09,.043)]:
    dial=v.cylinder('Round instrument bezel',(xx,-.563,.49),rr,.014,metal,axis_x=False,vertices=32,root=root)
    dial.rotation_euler.x=math.pi/2
    face=v.cylinder('Dark instrument dial',(xx,-.552,.49),rr*.87,.009,black,axis_x=False,vertices=32,root=root)
    face.rotation_euler.x=math.pi/2
    tachometer = rr > .05
    tick_count = 21 if tachometer else 11
    graduations = []
    for tick in range(tick_count):
        angle = math.radians(-135 + 270 * tick / (tick_count - 1))
        major = tick % (4 if tachometer else 2) == 0
        length = rr * (.15 if major else .08)
        radius = rr * .77 - length / 2
        mark = v.cube('Instrument graduation',
                      (xx + radius * math.sin(angle), -.547, .49 + radius * math.cos(angle)),
                      (.002 if major else .0012, .002, length), white, 0, root)
        mark.rotation_euler.y = angle
        graduations.append(mark)
    bpy.ops.object.select_all(action='DESELECT')
    for mark in graduations:
        mark.select_set(True)
    bpy.context.view_layer.objects.active = graduations[0]
    bpy.ops.object.join()
    if tachometer:
        needle_pivot = bpy.data.objects.new('917 Tachometer Pivot', None)
        bpy.context.collection.objects.link(needle_pivot)
        needle_pivot.parent = root
        needle_pivot.location = (xx, -.544, .49)
        zero = math.radians(135)
        v.pipe('Tachometer needle', [(0, 0, 0),
                                    (rr * .66 * math.sin(zero), 0, rr * .66 * math.cos(zero))],
               .002, needle_red, needle_pivot)
    else:
        instrument = 'Oil Pressure' if xx < 0 else 'Oil Temperature'
        needle_pivot = bpy.data.objects.new(f'917 {instrument} Pivot', None)
        bpy.context.collection.objects.link(needle_pivot)
        needle_pivot.parent = root
        needle_pivot.location = (xx, -.544, .49)
        zero = math.radians(135)
        v.pipe(f'{instrument} needle', [(0, 0, 0),
                                       (rr * .66 * math.sin(zero), 0, rr * .66 * math.cos(zero))],
               .0016, white, needle_pivot)
wheel_center = Vector((-.22, -.38, .565))
wheel_right = Vector((1, 0, 0))
wheel_up = Vector((0, -.045/.128, 1))
wheel_normal = wheel_up.cross(wheel_right).normalized()
rim = [
    wheel_center + .128*(wheel_right*math.cos(angle) + wheel_up*math.sin(angle))
    for angle in (index*math.tau/64 for index in range(64))
]
v.pipe('Steering wheel rim', rim, .012, rubber, root, closed=True)
spoke_finish = v.material('917 perforated steering spoke alloy', (.10, .12, .12), .45, .55)
for angle_degrees in (25, 155, 270):
    angle = math.radians(angle_degrees)
    radial = wheel_right*math.cos(angle) + wheel_up*math.sin(angle)
    tangent = (-wheel_right*math.sin(angle) + wheel_up*math.cos(angle)).normalized()
    spoke_sections = []
    for distance, half_width in ((.020, .013), (.043, .020), (.084, .017), (.121, .010)):
        center = wheel_center + radial*distance
        spoke_sections.append([
            center + tangent*width + wheel_normal*depth
            for width, depth in ((-half_width, -.0028), (half_width, -.0028),
                                 (half_width, .0028), (-half_width, .0028))
        ])
    spoke = v.profile_loft('Steering wheel perforated spoke', spoke_sections, spoke_finish, root)
    for distance, hole_radius in ((.059, .008), (.087, .006)):
        cutter = v.cylinder('Temporary steering spoke hole', wheel_center + radial*distance,
                            hole_radius, .030, black, axis_x=False, vertices=24, bevel_segments=0)
        cutter.rotation_euler = wheel_normal.to_track_quat('Z', 'Y').to_euler()
        mod = spoke.modifiers.new('Lightening hole', 'BOOLEAN')
        mod.operation = 'DIFFERENCE'
        mod.solver = 'EXACT'
        mod.object = cutter
        bpy.context.view_layer.objects.active = spoke
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
    # The punched sheet stays flat around the machined hole walls.
    for face in spoke.data.polygons:
        face.use_smooth = False


hub = v.cylinder('Steering wheel central hub', wheel_center + wheel_normal*.002,
                 .032, .018, spoke_finish, axis_x=False, vertices=36, root=root)
hub.rotation_euler = wheel_normal.to_track_quat('Z', 'Y').to_euler()
for index in range(6):
    angle = index*math.tau/6
    offset = .024*(wheel_right*math.cos(angle) + wheel_up*math.sin(angle))
    bolt = v.cylinder('Steering wheel hub fastener', wheel_center + offset + wheel_normal*.011,
                      .0036, .004, metal, axis_x=False, vertices=8, root=root, bevel_segments=1)
    bolt.rotation_euler = hub.rotation_euler

strut('Steering column', wheel_center, (-.22, -.67, .43), .015)
floor_alloy = v.material('917 dull cockpit aluminium', (.30, .32, .32), .47, .64)
v.cube('Driver aluminium footwell panel', (-.223,-.499,.257), (.392,.612,.010),
       floor_alloy, .004, root)
for side in (-1, 1):
    x = -.223 + side*.18
    v.cube('Footwell panel folded edge', (x,-.499,.264), (.016,.590,.012),
           floor_alloy, .003, root)
    for y in (-.767, -.495, -.241):
        v.cylinder('Footwell panel rivet', (x,y,.270), .0045, .004,
                   metal, axis_x=False, vertices=12, root=root, bevel_segments=1)

bulkhead_outline = [(-.456,.245), (.456,.245), (.467,.387), (.392,.514),
                    (.274,.563), (-.274,.563), (-.392,.514), (-.467,.387)]
v.profile_loft('Cockpit rear aluminium bulkhead', [
    [(x, y, z) for x, z in bulkhead_outline] for y in (.402, .422)
], floor_alloy, root)
for x in (-.375, .375):
    strut('Cockpit bulkhead brace', (x*.91,.392,.495), (x,.386,.261), .010)

# Period spaceframe tubes on the sill, backed by the exposed cockpit laminate.
sill_paint = v.material('917 satin cockpit frame paint', (.027, .031, .031), .23, .46)
for side in (-1, 1):
    frame_nodes = []
    for y, z in ((-.69,.324), (-.36,.397), (.28,.397), (.32,.324)):
        hit, landing, normal, _ = body.ray_cast(Vector((0,y,z)), Vector((side,0,0)))
        if not hit or not .42 < abs(landing.x) < .64:
            raise RuntimeError(f'Cockpit sill support misses cut wall at {side}, {y}, {z}')
        foot = v.cylinder('Cockpit sill tube mounting foot', landing + normal*.006,
                          .020, .018, sill_paint, axis_x=False, vertices=16, root=root)
        foot.rotation_euler = normal.to_track_quat('Z', 'Y').to_euler()
        frame_nodes.append(landing + normal*.021)
    v.pipe('Cockpit sill side frame', frame_nodes, .012, sill_paint, root)
    strut('Cockpit sill diagonal brace', frame_nodes[1], frame_nodes[-1], .009, sill_paint)

v.cube('Gear selector floor mounting shoe', (.12,.104,.267),
       (.115,.172,.030), floor_alloy, .007, root)
v.cube('Gear selector pivot casing', (.12,.105,.292),
       (.074,.094,.035), gearbox_cast, .008, root)
for y in (.052, .161):
    for x in (.077, .163):
        v.cylinder('Gear selector floor fastener', (x,y,.284), .0055, .005,
                   metal, axis_x=False, vertices=8, root=root, bevel_segments=1)
strut('Exposed selector linkage', (.12,.136,.284), (.12,.405,.272), .0075)
strut('Gear shift stalk', (.12, .10, .297), (.12, .04, .48), .009)
knob_wood = v.material('917 warm balsa gear knob', (.46, .26, .10), 0, .39)
v.profile_loft('Rounded balsa gear knob', [
    [(.12 + radius*math.cos(index*math.tau/32), .04 + radius*math.sin(index*math.tau/32), height)
     for index in range(32)]
    for radius, height in ((.010,.464), (.015,.467), (.021,.476), (.023,.489),
                           (.022,.498), (.016,.507), (.009,.511))
], knob_wood, root)
v.cylinder('Gear knob metal collar', (.12,.042,.463), .012, .012, metal,
           axis_x=False, vertices=24, root=root)

for xx in [-.29,-.19]:
    v.cube('Driver pedal',(xx,-.78,.29),(.055,.075,.015),metal,.006,root)
    strut('Pedal mounting arm',(xx,-.79,.25),(xx,-.78,.29),.008)

# Preserve the opening width at each body station and blend the height profile
# with monotone Hermite spans. Extra transverse sections follow the blend.
stations = CANOPY_STATIONS
station_y = [row[0] for row in stations]
station_h = [row[3] for row in stations]
gradients = [(h1-h0)/(y1-y0) for h0,h1,y0,y1 in
             zip(station_h, station_h[1:], station_y, station_y[1:])]
tangents = [gradients[0]]
for left, right in zip(gradients, gradients[1:]):
    tangents.append(2*left*right/(left+right) if left*right > 0 else 0)
tangents.append(gradients[-1])

roof_start, roof_end = -.203, .404
pillar_front, pillar_back = .296, .331
rear_header_end = .429
vent_front, vent_back = -.33, -.05
vent_first, vent_last = 24, 28
vent_border = .014
trim_stations = [roof_start, roof_end, pillar_front, pillar_back, rear_header_end,
                 vent_front-vent_border, vent_front, vent_back, vent_back+vent_border]
sample_y = sorted(set(station_y + trim_stations + [
    y0+(y1-y0)*step/8 for y0,y1 in zip(station_y, station_y[1:])
    for step in range(1,8)
]))
arc_steps = 32
canopy = []
for y in sample_y:
    span = next(index for index,end in enumerate(station_y[1:]) if y <= end)
    y0,w0,z0,h0 = stations[span]
    y1,w1,z1,h1 = stations[span+1]
    t = (y-y0)/(y1-y0)
    w = w0+(w1-w0)*t
    z = z0+(z1-z0)*t
    h = ((1+2*t)*(1-t)**2*h0 + (3-2*t)*t*t*h1
         + (y1-y0)*t*(1-t)*((1-t)*tangents[span]-t*tangents[span+1]))
    angles = [math.pi*k/arc_steps for k in range(arc_steps+1)]
    outer = [(w*math.cos(angle),y,z+h*math.sin(angle)) for angle in angles]
    inner = [((w-.005)*math.cos(angle),y,z+(h-.005)*math.sin(angle))
             for angle in reversed(angles)]
    canopy.append(outer+inner)
canopy_shell = v.profile_loft('Low 1969 canopy glazing', canopy, glass, root, unwrap=True)
canopy_shell.data.materials.append(white)
canopy_shell.data.materials.append(rubber)
ring_size = len(canopy[0])
roof_first, roof_last = arc_steps//3, arc_steps-arc_steps//3
vent_faces = []
for face in canopy_shell.data.polygons:
    row, column = divmod(face.index, ring_size)
    if row >= len(sample_y)-1:
        continue
    # Mirror the inner face to the same angular interval as the outer face.
    arc = column if column < arc_steps else ring_size - 2 - column
    if not 0 <= arc < arc_steps:
        continue
    y = sample_y[row]
    roof_arc = roof_first <= arc < roof_last
    if vent_front <= y < vent_back and vent_first <= arc < vent_last:
        vent_faces.append(face.index)
    elif (vent_front-vent_border <= y < vent_back+vent_border
          and vent_first-1 <= arc <= vent_last):
        face.material_index = 2
    elif roof_arc and roof_start <= y < roof_end:
        face.material_index = 1
    elif pillar_front <= y < pillar_back:
        # Keep the exposed face painted, with matte lining on the cabin side.
        face.material_index = 1 if column < arc_steps else 2
    elif roof_arc and roof_end <= y < rear_header_end:
        face.material_index = 2

# Close the edge of the opening through the glazing thickness. The passenger
# pane stays uninterrupted and the driver's vent is shown in its open position.
vent_start_row = sample_y.index(vent_front)
vent_end_row = sample_y.index(vent_back)
vent_corners = (
    [(vent_start_row, arc) for arc in range(vent_first, vent_last)]
    + [(row, vent_last) for row in range(vent_start_row, vent_end_row)]
    + [(vent_end_row, arc) for arc in range(vent_last, vent_first, -1)]
    + [(row, vent_first) for row in range(vent_end_row, vent_start_row, -1)]
)
bm = bmesh.new()
bm.from_mesh(canopy_shell.data)
bm.faces.ensure_lookup_table()
bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm, geom=[bm.faces[index] for index in vent_faces], context='FACES_ONLY')
uv_layer = bm.loops.layers.uv.verify()
for index, ((row0, arc0), (row1, arc1)) in enumerate(
        zip(vent_corners, vent_corners[1:] + vent_corners[:1])):
    outer0, outer1 = row0*ring_size+arc0, row1*ring_size+arc1
    inner0 = row0*ring_size+ring_size-1-arc0
    inner1 = row1*ring_size+ring_size-1-arc1
    edge = bm.faces.new([bm.verts[i] for i in (outer0, outer1, inner1, inner0)])
    edge.material_index = 2
    u0, u1 = index/len(vent_corners), (index+1)/len(vent_corners)
    for loop, uv in zip(edge.loops, ((u0,.01),(u1,.01),(u1,.02),(u0,.02))):
        loop[uv_layer].uv = uv
bmesh.ops.delete(bm, geom=[vertex for vertex in bm.verts if not vertex.link_edges], context='VERTS')
bmesh.ops.delete(bm, geom=[edge for edge in bm.edges if not edge.link_faces], context='EDGES')
bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
bm.to_mesh(canopy_shell.data)
bm.free()

glass_bvh = BVHTree.FromPolygons(
    [vertex.co for vertex in canopy_shell.data.vertices],
    [face.vertices[:] for face in canopy_shell.data.polygons],
)


def glass_surface(x, y, clearance):
    surface, normal, _, _ = glass_bvh.ray_cast(Vector((x, y, 1.20)), Vector((0, 0, -1)))
    if surface is None:
        raise RuntimeError(f'Canopy detail misses glass at {x:.3f}, {y:.3f}')
    return surface + normal * clearance


def canopy_seal(name, corners, radius, closed=False):
    points = []
    clearance = radius + .0016
    end = corners[1:] + (corners[:1] if closed else [])
    for (x0, y0), (x1, y1) in zip(corners, end):
        count = max(2, math.ceil(math.hypot(x1-x0, y1-y0) / .012))
        for index in range(count):
            t = index / count
            points.append(glass_surface(x0+(x1-x0)*t, y0+(y1-y0)*t, clearance))
    if not closed:
        points.append(glass_surface(*corners[-1], clearance))
    v.pipe(name, points, radius, rubber, root, closed=closed)


# The windshield widens at the cowl. The diagonal sides continue into the door glass.
windshield = [(-.388,-.859), (-.395,-.68), (-.359,-.40), (-.30,-.24),
              (-.20,-.211), (0,-.203), (.20,-.211), (.30,-.24),
              (.359,-.40), (.395,-.68), (.388,-.859), (.22,-.92),
              (0,-.938), (-.22,-.92)]
canopy_seal('Wraparound windscreen weather seal', windshield, .008, closed=True)
rear_glass = [(-.31,.453), (0,.453), (.31,.453), (.23,.614),
              (0,.634), (-.23,.614)]
canopy_seal('Rear window weather seal', rear_glass, .007, closed=True)

for side in [-1,1]:
    sill = [(side * w * .961, y) for y,w,_,_ in stations[1:-1]]
    canopy_seal('Door glass lower weather seal', sill, .007)
    seam_points = []
    for step in range(65):
        fraction = step / 64
        y = -.82 + 1.42 * fraction
        # Round the ends inward rather than ending on the shoulder edge.
        inset = .033 + .040 * max(0.0, 1.0 - min(fraction, 1-fraction) * 9.0) ** 2
        x = side * (width(y) - inset)
        hit, surface, normal, _ = body.ray_cast(Vector((x, y, 1.5)), Vector((0, 0, -1)))
        if not hit:
            raise RuntimeError("Door seam misses the body")
        seam_points.append(surface + normal * .0012)
    v.pipe('Door cut line', seam_points, .0027, black, root)
    for yy in [-1.50,-.56,.52,1.66]:
        xx=side*(width(yy)-.08)
        v.cylinder('Clamshell quarter turn fastener',(xx,yy,top(xx,yy)+.003),.011,.005,metal,axis_x=False,vertices=10,root=root,bevel_segments=1)
# Trace the removable access panel across the green and white nose.
panel_radius = .039
panel_outline = []
for center_x, center_y, start_angle in [
    (.259, -2.052, -90), (.259, -1.479, 0),
    (-.259, -1.479, 90), (-.259, -2.052, 180),
]:
    for index in range(7):
        angle = math.radians(start_angle + index*15)
        panel_outline.append(Vector((center_x + panel_radius*math.cos(angle),
                                     center_y + panel_radius*math.sin(angle))))
panel_seam = []
for start, finish in zip(panel_outline, panel_outline[1:]+panel_outline[:1]):
    steps = max(1, math.ceil((finish-start).length/.014))
    for index in range(steps):
        x, y = start.lerp(finish, index/steps)
        hit, surface, normal, _ = body.ray_cast(Vector((x,y,1.5)), Vector((0,0,-1)))
        if not hit:
            raise RuntimeError('Front access panel misses the body')
        panel_seam.append(surface + normal*.0010)
v.pipe('Front service panel seam', panel_seam, .0019, black, root, closed=True)
for x in (-.240, .240):
    for y in (-2.029, -1.504):
        hit, surface, normal, _ = body.ray_cast(Vector((x,y,1.5)), Vector((0,0,-1)))
        if not hit:
            raise RuntimeError('Front service panel fastener misses the body')
        rotation = normal.to_track_quat('Z','Y')
        head = v.cylinder('Front service panel quarter-turn head', surface+normal*.002,
                          .012, .006, metal, axis_x=False, vertices=24, root=root, bevel_segments=1)
        head.rotation_euler = rotation.to_euler()
        slot = v.cube('Temporary quarter-turn slot', surface+normal*.006,
                      (.013,.0034,.005), black, .0006)
        slot.rotation_euler = rotation.to_euler()
        notch = head.modifiers.new('Recessed quarter-turn slot', 'BOOLEAN')
        notch.operation = 'DIFFERENCE'
        notch.solver = 'EXACT'
        notch.material_mode = 'TRANSFER'
        notch.object = slot
        bpy.context.view_layer.objects.active = head
        bpy.ops.object.modifier_apply(modifier=notch.name)
        bpy.data.objects.remove(slot, do_unlink=True)
# The latch pockets follow the sloping shoulder skin.
for side in [-1, 1]:
    hit, surface, normal, _ = body.ray_cast(Vector((side * .731, .374, 1.5)),
                                           Vector((0, 0, -1)))
    if not hit:
        raise RuntimeError("Door latch pocket misses the body")
    rotation = normal.to_track_quat('Z', 'Y')
    cutter = v.cube('Temporary latch pocket', surface + normal * .003,
                    (.061, .124, .026), black, .009)
    cutter.rotation_euler = rotation.to_euler()
    pocket = body.modifiers.new('Recessed door latch pocket', 'BOOLEAN')
    pocket.operation = 'DIFFERENCE'
    pocket.solver = 'EXACT'
    pocket.object = cutter
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=pocket.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
    lever = v.cube('Recessed door latch lever', surface - normal * .0068,
                   (.023, .079, .008), metal, .003, root)
    lever.rotation_euler = rotation.to_euler()
# Single fender mirror, on the side of the seated driver.
mirror_x, mirror_y = -.79, -.72
found, foot, normal, _ = body.ray_cast(Vector((mirror_x, mirror_y, 1.5)), Vector((0, 0, -1)))
if not found:
    raise RuntimeError("Fender mirror misses the body")
mount = v.cylinder('Fender mirror mounting foot', foot + normal * .003,
                   .026, .012, black, axis_x=False, vertices=24, root=root)
mount.rotation_euler = normal.to_track_quat('Z', 'Y').to_euler()
mirror_head = foot + Vector((-.021, .016, .101))
strut('Fender mirror stalk', foot, mirror_head, .009)
v.cube('Fender mirror shell', mirror_head, (.105, .062, .069), black, .025, root, bevel_segments=5)
mirror_finish = v.material('917 mirror reflective insert', (.48, .54, .58), .92, .16)
v.cube('Fender mirror reflective insert', mirror_head + Vector((0, .032, 0)),
       (.079, .010, .046), mirror_finish, .005, root)
# Flush fuel filler over the left side tank.
found, filler_surface, filler_normal, _ = body.ray_cast(Vector((-.75, .53, 1.5)),
                                                        Vector((0, 0, -1)))
if not found:
    raise RuntimeError("Fuel filler recess misses the body")
filler_rotation = filler_normal.to_track_quat('Z', 'Y')
cutter = v.cylinder('Temporary fuel filler recess', filler_surface + filler_normal * .004,
                    .054, .035, black, axis_x=False, vertices=40)
cutter.rotation_euler = filler_rotation.to_euler()
recess = body.modifiers.new('Fuel filler well', 'BOOLEAN')
recess.operation = 'DIFFERENCE'
recess.solver = 'EXACT'
recess.object = cutter
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=recess.name)
bpy.data.objects.remove(cutter, do_unlink=True)
cap = v.cylinder('Recessed aluminium fuel cap', filler_surface - filler_normal * .008,
                 .041, .013, gearbox_cast, axis_x=False, vertices=40, root=root)
cap.rotation_euler = filler_rotation.to_euler()
grip = v.cube('Fuel cap grip', filler_surface - filler_normal * .001,
              (.053, .012, .008), metal, .003, root)
grip.rotation_euler = filler_rotation.to_euler()
for start_x, end_x, pivot_x in [(-.285, -.055, -.204), (.028, .270, .102)]:
    blade = []
    for index in range(13):
        t = index / 12
        blade.append(glass_surface(start_x + (end_x-start_x)*t, -.908 + .040*t, .0034))
    v.pipe('Parked windscreen rubber blade', blade, .004, rubber, root)
    pivot = glass_surface(pivot_x, -.946, .002)
    v.cylinder('Windscreen wiper pivot cap', pivot, .009, .011, black,
               axis_x=False, vertices=16, root=root, bevel_segments=1)
    elbow = glass_surface(pivot_x+.009, -.923, .010)
    attachment = blade[6] + Vector((0, 0, .003))
    v.pipe('Parked windscreen wiper arm', [pivot, elbow, attachment],
           .004, black, root)

# Soften the low outer corners without changing the apertures or the skin
# around the headlamp pockets. Work on the already cut front shell.
for vertex in body.data.vertices:
    x, y, z = vertex.co
    corner = min(1.0, max(0.0, (abs(x)-.57)/.205))
    forward = min(1.0, max(0.0, (-2.03-y)/.22))
    lower = min(1.0, max(0.0, (.241-z)/.101))
    blend = corner*corner*(3-2*corner) * forward*forward*(3-2*forward) * lower
    vertex.co.y += .069 * blend
    vertex.co.z += .028 * blend

# Keep the blockout editable and UV-valid, without claiming an export is ready.
bpy.ops.object.select_all(action='DESELECT')
for ob in root.children_recursive:
    if ob.type=='CURVE':
        ob.select_set(True);bpy.context.view_layer.objects.active=ob
        bpy.ops.object.convert(target='MESH');ob.select_set(False)
for ob in root.children_recursive:
    if ob.type=='MESH':
        bm=bmesh.new();bm.from_mesh(ob.data)
        bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00002)
        bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=.00001)
        # Unwrap the body with the same triangulation that the GLB will use.
        faces_to_triangulate = [
            face for face in bm.faces if len(face.verts) > (3 if ob == body else 4)
        ]
        bmesh.ops.triangulate(bm, faces=faces_to_triangulate)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        if ob.name.startswith('917 brake rotor'):
            for edge in bm.edges:
                if edge.is_manifold and edge.calc_face_angle() > math.radians(35):
                    edge.smooth = False
        if ob == body:
            # Keep the cut wall from pulling the painted panel's corner normals inward.
            for edge in bm.edges:
                materials = {face.material_index for face in edge.link_faces}
                if len(materials) > 1 and materials.intersection((wheel_well_slot, duct_liner_slot, front_duct_slot, cockpit_slot)):
                    edge.smooth = False
        bm.to_mesh(ob.data);bm.free()
        ob.select_set(True)
bpy.context.view_layer.objects.active=body
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(64),island_margin=.01)
bpy.ops.object.mode_set(mode='OBJECT')
# Map the continuous tread band without a discontinuity at the angular seam.
for tire in [obj for obj in root.children_recursive
             if obj.type=='MESH' and obj.name.startswith('Road tire') and obj.parent.location.y > 0]:
    original_uv = tire.data.uv_layers.active
    mapped = tire.data.uv_layers.new(name=tread_uv.uv_map)
    for loop in tire.data.loops:
        mapped.data[loop.index].uv = original_uv.data[loop.index].uv
    for face in tire.data.polygons:
        if face.material_index != 1:
            continue
        for loop_index in face.loop_indices:
            x, y, z = tire.data.vertices[tire.data.loops[loop_index].vertex_index].co
            rotation = math.atan2(z,y) % math.tau
            if face.center.z < 0 and rotation < .01:
                rotation = math.tau
            mapped.data[loop_index].uv = (.5 + x/.24, rotation/math.tau)

# Lay out the swept faces after the shared unwrap, with U increasing radially.
for rotor in [part for part in root.children_recursive if part.name.startswith('917 brake rotor')]:
    sweep_uv = rotor.data.uv_layers.active
    for loop_uv in sweep_uv.data:
        loop_uv.uv.y *= .49
    outer_radius = max(math.hypot(vertex.co.y, vertex.co.z) for vertex in rotor.data.vertices)
    inner_radius = outer_radius * .25 / .565
    for face in rotor.data.polygons:
        if face.material_index != 1:
            continue
        for loop_index in face.loop_indices:
            vertex = rotor.data.vertices[rotor.data.loops[loop_index].vertex_index].co
            radius = math.hypot(vertex.y, vertex.z)
            angle = math.atan2(vertex.z, vertex.y) % math.tau
            if face.center.z < 0 and angle < .01:
                angle = math.tau
            sweep_uv.data[loop_index].uv = ((radius - inner_radius) / (outer_radius - inner_radius),
                                           .51 + .49 * angle / math.tau)
# Project the racing paint directly onto the shell without raised decals.
def racing_roundel(material, uv_name, background, scale_x, scale_y, border=None):
    image = bpy.data.images.new(material.name, width=256, height=256, alpha=True)
    image.colorspace_settings.name = 'sRGB'
    palette = [
        tuple(1.055 * channel ** (1 / 2.4) - .055 for channel in color) + (1.0,)
        for color in (background, (.018, .020, .019), (.60, .587, .53), border or background)
    ]
    pixels = []
    for row in range(256):
        y = ((row + .5) / 256 - .5) * scale_y
        for column in range(256):
            x = ((column + .5) / 256 - .5) * scale_x
            one = -.38 < x < -.23 and -.50 < y < .50
            one |= -.53 < x < -.23 and .32 < y < .50
            seven = -.04 < x < .46 and .34 < y < .50
            seven |= -.50 < y <= .34 and abs(x - (.12 + .31 * y)) < .085
            radius_squared = x*x + y*y
            color = palette[2]
            if radius_squared > 1:
                color = palette[0]
            elif one or seven:
                color = palette[1]
            elif border and radius_squared > .77:
                color = palette[3]
            pixels.extend(color)
    image.pixels.foreach_set(pixels)
    image.pack()
    nodes = material.node_tree.nodes
    links = material.node_tree.links
    texture = nodes.new('ShaderNodeTexImage')
    texture.image = image
    texture.extension = 'EXTEND'
    coordinates = nodes.new('ShaderNodeUVMap')
    coordinates.uv_map = uv_name
    links.new(coordinates.outputs['UV'], texture.inputs['Vector'])
    shader = next(node for node in nodes if node.type == 'BSDF_PRINCIPLED')
    links.new(texture.outputs['Color'], shader.inputs['Base Color'])


nose_uv = body.data.uv_layers.new(name='Racing paint')
for loop in body.data.loops:
    point = body.data.vertices[loop.vertex_index].co
    nose_uv.data[loop.index].uv = (.5 + point.x / .90, .5 + (point.y + 1.86) / .65)
racing_roundel(green, nose_uv.name, paint_green, .90 / .242, .65 / .205)

flank = white.copy()
flank.name = '917 flank racing paint'
body.data.materials.append(flank)
flank_slot = body.data.materials.find(flank.name)
flank_uv = nose_uv
for face in body.data.polygons:
    center = face.center
    side = math.copysign(1, center.x)
    if (face.material_index != 0 or abs(center.x) < .85 or
            face.normal.x * side < .45 or not -.70 < center.y < .45):
        continue
    face.material_index = flank_slot
    for index in face.loop_indices:
        point = body.data.vertices[body.data.loops[index].vertex_index].co
        flank_uv.data[index].uv = (.5 + side * (point.y + .15) / .68,
                                   .5 + (point.z - .343) / .22)
racing_roundel(flank, flank_uv.name, paint_white, .68 / .188, .22 / .078, border=paint_green)
# Use a continuous shading normal across the rolled nose lip. The Boolean
# openings keep their own normals, so reflections do not bleed into the ducts.
def lip_blend(fraction):
    t = min(1.0, max(0.0, fraction))
    return t*t*(3-2*t)


lip_normals = [Vector((0,0,0)) for _ in body.data.loops]
for face in body.data.polygons:
    if face.material_index not in (0, 1) or face.center.y > -2.12:
        continue
    for loop in face.loop_indices:
        vertex = body.data.vertices[body.data.loops[loop].vertex_index]
        x, y, z = vertex.co
        blend = lip_blend((-2.12-y)/.11) * lip_blend((.279-z)/.044)
        if blend <= 0:
            continue
        outward = math.copysign(.64*lip_blend((abs(x)-.54)/.25), x)
        curved = Vector((outward, -1.0, 10.0*(z-.211))).normalized()
        lip_normals[loop] = body.data.corner_normals[loop].vector.lerp(curved, blend).normalized()
body.data.normals_split_custom_set(lip_normals)
del lip_normals

bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'source_blender/porsje_917_1969.blend'))
report=qa_check.run(objects=[ob.name for ob in root.children_recursive if ob.type=='MESH'],profile='game')
out=ROOT/'.cache/porsje-917';out.mkdir(parents=True,exist_ok=True)
(out/'blockout-qa.json').write_text(json.dumps(report,indent=2,default=str))
print('917_BLOCKOUT',json.dumps({'errors':len(report['errors']),'warnings':len(report['warnings']),'objects':len(report['objects'])}))

def join_export_parts(parts, name):
    """Batch same-material siblings without changing the editable source file."""
    if len(parts) < 2:
        return
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    bpy.context.object.name = name


if not report['errors']:
    for wheel in [part for part in root.children if part.name.startswith('Rolling wheel')]:
        spokes = [part for part in wheel.children if part.name.startswith('Cast magnesium spoke')]
        join_export_parts(spokes, 'Cast magnesium spokes')
        for carrier in list(wheel.children):
            if carrier.name.startswith('917 fixed caliper carrier'):
                join_export_parts([part for part in carrier.children if part.type == 'MESH'],
                                  '917 brake caliper assembly')
    join_export_parts([part for part in root.children if part.name.startswith('Spare wheel spoke')],
                      'Spare wheel spokes')
    join_export_parts(rear_red_prisms, 'Red rear lens prisms')
    join_export_parts(rear_amber_prisms, 'Amber rear lens prisms')
    join_export_parts(fan_blades, 'Cooling fan impeller')
    join_export_parts([part for part in root.children if part.name.startswith('Ignition cable')],
                      'Flat-twelve ignition harness')
    join_export_parts(cooler_fins, 'Front oil cooler core and guard')
    static_detail_batches = {
        'Front suspension links and frame': ('Front wishbone branch', 'Front suspension frame', 'Front chassis crossmember'),
        'Front suspension joints and bushes': ('Front wishbone chassis bush', 'Front wishbone ball joint'),
        'Rear suspension frame links': ('Rear wishbone branch', 'Rear upper suspension mounting brace'),
        'Rear suspension fitting caps': ('Rear wishbone chassis bush', 'Rear upright ball joint cap'),
        'Gearbox cover bolts': ('Gearbox cover hex bolt',),
        'Oil pump flange screws': ('Oil pump flange screw',),
        'Exhaust cradle fixings': ('Exhaust cradle fixing',),
        'Tail flap fixings': ('Tail flap flush fastener',),
        'Cockpit floor rivets': ('Footwell panel rivet', 'Gear selector floor fastener'),
        'Clamshell quarter turn fixings': ('Clamshell quarter turn fastener',),
    }
    for name, prefixes in static_detail_batches.items():
        by_material = {}
        for part in root.children:
            if part.type == 'MESH' and part.name.startswith(prefixes):
                by_material.setdefault(tuple(part.data.materials), []).append(part)
        for parts in by_material.values():
            join_export_parts(parts, name)
    v.export_vehicle(root, 'porsje_917.glb')
