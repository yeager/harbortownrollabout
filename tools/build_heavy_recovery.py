"""Build the fictional Volva Bargo 840 heavy wrecker in metres.
Reuses the game's editable tipper cab/wheel design through its verified GLB.
"""
import math,sys
from pathlib import Path
import bpy,bmesh
from mathutils import Vector,Matrix
sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body
ROOT=Path(__file__).resolve().parents[1]

def finish_cabinet_panels(obj):
    """Keep fabricated sheet faces planar instead of blending across sharp folds."""
    normals = obj.data.attributes.get('custom_normal')
    if normals is not None:
        obj.data.attributes.remove(normals)
    for face in obj.data.polygons:
        face.use_smooth = False
    if obj.get('cabinet_edge_radius_m') == .012:
        return
    bevel = obj.modifiers.get('Cabinet folded sheet edge radii')
    if bevel is None:
        bevel = obj.modifiers.new('Cabinet folded sheet edge radii', 'BEVEL')
    bevel.width = .012
    bevel.segments = 3
    bevel.limit_method = 'ANGLE'
    bevel.angle_limit = math.radians(30)
    bevel.use_clamp_overlap = True
    with bpy.context.temp_override(object=obj, active_object=obj,
                                   selected_objects=[obj], selected_editable_objects=[obj]):
        bpy.ops.object.modifier_apply(modifier=bevel.name)
    # Bevel interpolation can collapse tiny UV triangles at the wheel cutouts.
    # Repack the solid-colour sheet after applying the radii, before glTF export.
    unwrap_body(obj)
    obj['cabinet_edge_radius_m'] = .012
    obj.data.update()

def fit_locker_seals(root, finish):
    """Seat the locker leaves into a supported rubber perimeter mounting flange."""
    batch_name = 'Locker rubber mounting flanges'
    if bpy.data.objects.get(batch_name) is not None:
        return
    leaves = [obj for obj in root.children_recursive
              if obj.type == 'MESH' and obj.name.startswith('Locker inset door')]
    for obj in root.children_recursive:
        if obj.type != 'MESH':
            continue
        side = -1 if obj.location.x < 0 else 1
        if obj.name.startswith(('Locker latch backing', 'Locker hinge',
                                'Reflective service stripe', 'Recovery identity stripe')):
            obj.location.x = side * 1.279
        elif obj.name.startswith('Locker chrome paddle'):
            obj.location.x = side * 1.296
    gaskets = []
    for leaf in leaves:
        side = -1 if leaf.location.x < 0 else 1
        leaf.location.x = side * 1.254
        name = 'Locker rubber mounting flange ' + leaf.name
        if bpy.data.objects.get(name) is not None:
            continue
        gasket = v.cube(name, (side*1.250, leaf.location.y, leaf.location.z),
                        (.022, leaf.dimensions.y+.024, leaf.dimensions.z+.024),
                        finish, .007, root, bevel_segments=3)
        gasket.matrix_parent_inverse = Matrix.Identity(4)
        gaskets.append(gasket)
    # One shared material/mesh for all seals avoids twelve extra draw surfaces.
    if gaskets:
        bpy.ops.object.select_all(action='DESELECT')
        for gasket in gaskets:
            gasket.select_set(True)
        bpy.context.view_layer.objects.active = gaskets[0]
        bpy.ops.object.join()
        gaskets[0].name = batch_name
        unwrap_body(gaskets[0])

def fit_identity_bands(root):
    """Split thin painted bands at door seals and follow each supporting sheet."""
    batch_name = 'Recovery painted identity bands'
    if bpy.data.objects.get(batch_name) is not None:
        return []
    sources = [obj for obj in root.children_recursive
               if obj.type == 'MESH' and obj.name.startswith('Recovery identity stripe')]
    leaves = [obj for obj in root.children_recursive
              if obj.type == 'MESH' and obj.name.startswith('Locker inset door')]
    pieces, supports = [], []
    for source in sources:
        side = -1 if source.location.x < 0 else 1
        low, high = source.location.y-source.dimensions.y/2, source.location.y+source.dimensions.y/2
        z, height = source.location.z, source.dimensions.z
        intervals = [(low, high)]
        for leaf in leaves:
            if leaf.location.x*side < 0 or abs(leaf.location.z-z)+height/2 > leaf.dimensions.z/2:
                continue
            edge_low, edge_high = leaf.location.y-leaf.dimensions.y/2, leaf.location.y+leaf.dimensions.y/2
            # The leaf has a 12 mm rounded rim: stay on its flat face.
            a, b = max(low, edge_low+.014), min(high, edge_high-.014)
            if b > a:
                supports.append((side,a,b,abs(leaf.location.x)+leaf.dimensions.x/2,leaf.name,z,height))
            # Keep paint off the rubber flange, including a 2 mm margin.
            cut_low, cut_high = edge_low-.014, edge_high+.014
            remaining = []
            for start,end in intervals:
                if cut_high <= start or cut_low >= end:
                    remaining.append((start,end))
                else:
                    if cut_low > start: remaining.append((start,cut_low))
                    if cut_high < end: remaining.append((cut_high,end))
            intervals = remaining
        for start,end in intervals:
            if end-start > .001:
                supports.append((side,start,end,1.24,'cabinet',z,height))
    if not sources:
        return []
    finish = sources[0].data.materials[0]
    for side,start,end,surface,label,z,height in supports:
        piece = v.cube('Identity paint segment', (side*(surface+.0007),(start+end)/2,z),
                       (.0012,end-start,height),finish,0,root)
        piece.matrix_parent_inverse = Matrix.Identity(4)
        pieces.append(piece)
    bpy.ops.object.select_all(action='DESELECT')
    for piece in pieces: piece.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    bpy.ops.object.join()
    pieces[0].name = batch_name
    unwrap_body(pieces[0])
    for source in sources: bpy.data.objects.remove(source,do_unlink=True)
    return supports

def batch_fixed_locker_hardware(root):
    """Batch only fixed cabinet trim; moving rigs and lamp identities stay separate."""
    groups = {
        'Fixed locker metal hardware': ('Locker hinge', 'Locker chrome paddle'),
        'Fixed locker latch backings': ('Locker latch backing',),
        'Fixed locker reflective strips': ('Reflective service stripe',),
    }
    result = {}
    for name, prefixes in groups.items():
        objects = [obj for obj in root.children_recursive
                   if obj.type == 'MESH' and obj.name.startswith(prefixes)]
        if not objects:
            continue
        assert all(obj.parent == root and not obj.children for obj in objects)
        finishes = {slot.material for obj in objects for slot in obj.material_slots if slot.material}
        assert len(finishes) == 1, (name, finishes)
        bpy.ops.object.select_all(action='DESELECT')
        for obj in objects: obj.select_set(True)
        bpy.context.view_layer.objects.active = objects[0]
        count = len(objects)
        bpy.ops.object.join()
        batch = objects[0]
        batch.name = name
        unwrap_body(batch)
        result[name] = count
    return result

def build():
    v.clear_scene()
    bpy.ops.import_scene.gltf(filepath=str(ROOT/'vehicles/tipper.glb'))
    bpy.context.view_layer.update()
    donor=list(bpy.data.objects)
    front_wheels=[o for o in donor if o.type=='EMPTY' and o.name.startswith('Wheel') and abs(o.matrix_world.translation.y+2.77)<.02]
    rear_wheels=[o for o in donor if o.type=='EMPTY' and o.name.startswith('Wheel') and abs(o.matrix_world.translation.y-1.74)<.02]
    assert len(front_wheels)==2 and len(rear_wheels)==2
    root=bpy.data.objects.new('Volva Bargo 840',None);bpy.context.collection.objects.link(root)
    red=v.material('Bargo ruby recovery enamel',(.52,.018,.026),.18,.29)
    yellow=v.material('Bargo rescue yellow enamel',(.93,.65,.025),.08,.32)
    dark=v.material('Bargo satin equipment steel',(.028,.033,.039),.30,.54)
    metal=v.material('Bargo zinc and brushed steel',(.42,.47,.49),.76,.31)
    amber=v.material('Bargo amber beacon glass',(.98,.36,.025),.06,.22)
    ruby=v.material('Bargo ruby rear lens',(.55,.015,.022),.05,.27)
    white=v.material('Bargo reflective ivory',(.81,.85,.77),.08,.43)
    glass=v.material('Bargo work light lens',(.73,.80,.83),.02,.16)
    def part(name,at,size,mat=dark,bevel=.02,parent=root):
        o=v.cube(name,at,size,mat,min(bevel,min(size)*.3),parent,bevel_segments=2)
        o.matrix_parent_inverse=Matrix.Identity(4)
        return o
    def pivot(name,at,parent=root):
        o=bpy.data.objects.new(name,None);bpy.context.collection.objects.link(o);o.parent=parent;o.location=at;return o
    def beam(name,a,b,width,depth,mat=metal,parent=root):
        a,b=Vector(a),Vector(b);o=part(name,(a+b)*.5,(width,depth,(b-a).length),mat,.012,parent)
        o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler();return o
    def pin(name,at,radius,depth,mat=metal,parent=root):
        o=v.cylinder(name,at,radius,depth,mat,vertices=16,root=parent)
        o.matrix_parent_inverse=Matrix.Identity(4)
        return o
    wheel_desc=set()
    for w in front_wheels+rear_wheels:wheel_desc.update(w.children_recursive)
    for o in donor:
        if o.type!='MESH' or o in wheel_desc:continue
        points=[o.matrix_world@Vector(p) for p in o.bound_box]
        if max(p.y for p in points)>=-1.4 or 'mural' in o.name.lower() or o.name.startswith(('Leaf spring axle clamp','Steering tie rod','Cab step carrier','Cab access step','Step grip','Front bumper','Lower bumper','Lower air intake','Lower intake louvre','Recessed tow cover','Projector headlight','Tipper headlamp','Front amber indicator')):continue
        world=o.matrix_world.copy();o.parent=None;o.matrix_world=world;o.location.y-=.60;v.attach(o,root)
        for slot in o.material_slots:
            if slot.material and 'Petrol blue cab enamel' in slot.material.name:slot.material=red
    for side in (-1,1):
        front=next(w for w in front_wheels if w.matrix_world.translation.x*side>0)
        rear=next(w for w in rear_wheels if w.matrix_world.translation.x*side>0)
        for index,y in enumerate((-3.37,-1.87,2.10,3.50)):
            template=front if index<2 else rear
            centre=template.matrix_world.translation.copy()
            rolling=pivot('Rolling wheel '+str(side)+' '+str(index),(centre.x,y,centre.z))
            bpy.context.view_layer.update()
            for old in template.children_recursive:
                if old.type!='MESH':continue
                obj=old.copy();obj.data=old.data;bpy.context.collection.objects.link(obj)
                obj.parent=None;obj.matrix_world=old.matrix_world.copy();obj.location.y+=y-centre.y
                if old.name.startswith('Däck'):obj.name='Road tire '+str(side)+' '+str(index)
                v.attach(obj,rolling)
    for o in donor:
        if o.parent==root:continue
        bpy.data.objects.remove(o,do_unlink=True)
    optic=v.material('Bargo clear headlamp polycarbonate',(.64,.74,.79),0,.12)
    shader=next(n for n in optic.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    shader.inputs['Alpha'].default_value=.18
    chrome=v.material('Bargo vacuum metallised headlamp reflector',(.64,.69,.72),.92,.17)
    filament=v.material('Bargo headlamp capsule',(.80,.77,.66),0,.24)
    def recess(obj,x):
        cutter=v.cube('Temporary headlamp recess',(x,-4.54,1.30),(.312,.30,.526),None,.021,None,bevel_segments=3)
        mod=obj.modifiers.new('Headlamp mounting recess','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cutter
        bpy.context.view_layer.objects.active=obj;bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
    for obj in list(root.children):
        if obj.type=='MESH' and obj.name.startswith('Cab pressed lower shell'):
            for side in (-1,1): recess(obj,side*.97)
    for side in (-1,1):
        x=side*.97
        case=part('Heavy headlamp rear housing',(x,-4.535,1.30),(.35,.19,.58),dark,.032)
        cavity=v.cube('Temporary lamp cavity',(x,-4.66,1.30),(.295,.27,.52),None,.018,None,bevel_segments=3)
        mod=case.modifiers.new('Open optical chamber','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cavity
        bpy.context.view_layer.objects.active=case;bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cavity,do_unlink=True)
        for z in (1.445,1.235):
            # Closed, thin reflector bowl; radial walls face into the cavity.
            profile=[(.026,-4.55),(.054,-4.595),(.091,-4.620),(.095,-4.615),(.058,-4.585),(.029,-4.544)]
            verts=[];faces=[]
            for i in range(32):
                angle=i*math.tau/32
                verts.extend((x+r*math.cos(angle),y,z+r*math.sin(angle)) for r,y in profile)
            for i in range(32):
                for j in range(len(profile)):
                    faces.append((i*6+j,((i+1)%32)*6+j,((i+1)%32)*6+(j+1)%6,i*6+(j+1)%6))
            mesh=bpy.data.meshes.new('Concave reflector bowl');mesh.from_pydata(verts,[],faces);mesh.materials.append(chrome);mesh.update()
            # Smooth around each cone without blurring the optical ring breaks.
            for face in mesh.polygons: face.use_smooth=True
            for edge in mesh.edges:
                edge.use_edge_sharp=(edge.vertices[0]%6==edge.vertices[1]%6)

            bowl=bpy.data.objects.new('Heavy headlamp reflector bowl',mesh);bpy.context.collection.objects.link(bowl);bowl.parent=root
            socket=part('Heavy headlamp bulb socket',(x,-4.537,z),(.054,.048,.054),dark,.010)
            capsule=v.cylinder('Heavy headlamp emitter',(x,-4.576,z),.012,.045,filament,axis_x=False,vertices=16,root=root)
            capsule.rotation_euler.x=math.pi/2
        part('Heavy headlamp optical divider',(x,-4.573,1.341),(.288,.095,.013),dark,.004)
        part('Heavy indicator reflector',(x,-4.565,1.079),(.28,.075,.075),chrome,.009)
        part('Heavy front indicator lens',(x,-4.611,1.079),(.26,.021,.055),amber,.006)
        part('Heavy headlamp clear cover',(x,-4.635,1.30),(.322,.014,.552),optic,.006)
    # Formed bumper with continuous corner returns instead of stacked blocks.
    sections=[]
    for i in range(33):
        x=-1.26+2.52*i/32;r=abs(x)/1.26
        front=-4.70+.34*r**6;back=front+.28
        low=.39+.08*r*r;high=.98-.03*r*r
        sections.append([(x,front+.03,low),(x,front,low+.03),(x,front,high-.025),(x,front+.025,high),
                         (x,back-.025,high),(x,back,high-.025),(x,back,low+.03),(x,back-.03,low)])
    bumper=v.profile_loft('Formed wraparound front bumper',sections,red,root,unwrap=True)
    cutter=v.cube('Temporary lower grille opening',(0,-4.55,.68),(1.68,.66,.20),None,.028,None,bevel_segments=3)
    cut=bumper.modifiers.new('Recessed lower grille opening','BOOLEAN');cut.operation='DIFFERENCE';cut.solver='EXACT';cut.object=cutter
    bpy.context.view_layer.objects.active=bumper;bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(cutter,do_unlink=True)
    part('Lower grille recessed backing',(0,-4.43,.68),(1.72,.035,.23),dark,.018)
    for z in (.625,.685,.745): part('Lower grille horizontal vane',(0,-4.665,z),(1.60,.085,.020),metal,.006)
    for x in (-.58,-.29,0,.29,.58): part('Lower grille vertical support',(x,-4.535,.68),(.025,.20,.20),dark,.006)
    strip=part('Bumper upper cab mounting strip',(0,-4.47,.985),(2.12,.25,.09),red,.026)
    for side in (-1,1): recess(strip,side*.97)
    for side in (-1,1):
        x=side*.99;r=abs(x)/1.26
        front=-4.70+.34*r**6
        angle=math.atan(side*6*.34*r**5/1.26)
        normal=Vector((math.sin(angle),-math.cos(angle),0))
        surface=Vector((x,front,.66))
        for name,offset,size,finish in (
            ('Bumper tow cover gasket',.010,(.19,.035,.18),dark),
            ('Bumper tow eye cover',.033,(.15,.018,.14),red),
            ('Bumper tow cover pull',.047,(.06,.015,.025),metal)):
            cover=part(name,surface+normal*offset,size,finish,.009)
            cover.rotation_euler.z=angle
    for side in (-1,1):
        part('Heavy chassis rail',(side*.58,.35,.72),(.15,9.3,.32),dark)
        for z in (.54,.90):part('Heavy rail flange',(side*.58,.35,z),(.23,9.3,.045),dark,.01)
    for y in (-3.4,-1.8,-.4,1.3,2.8,4.4):part('Frame crossmember',(0,y,.72),(1.35,.17,.22),dark)
    for y in (-1.87,2.1,3.5):
        pin('Heavy axle beam',(0,y,.51),.085,1.85,dark)
        for side in (-1,1):
            part('Axle spring pack',(side*.65,y,.74),(.16,.86,.10),dark)
            for offset in (-.32,.32):beam('Axle suspension stay',(side*.65,y+offset,.90),(side*.82,y,.55),.045,.045,metal)
    def arch_cut(obj,y,radius=.585):
        bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=radius,depth=3.4,location=(0,y,.51),rotation=(0,math.pi/2,0))
        cutter=bpy.context.object
        mod=obj.modifiers.new('True wheel opening','BOOLEAN');mod.operation='DIFFERENCE';mod.solver='EXACT';mod.object=cutter
        bpy.context.view_layer.objects.active=obj;bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
    def wheel_arch(side,y):
        # Folded section with a rolled outer edge, not a flat rectangular crown.
        for name,inner,outer,x0,x1,finish in (
            ('Moulded wheel arch liner',.552,.589,1.015,1.277,dark),
            ('Rolled recovery wheel arch',.590,.681,1.12,1.305,red)):
            rings=[]
            for i in range(41):
                angle=-.23+(math.pi+.46)*i/40
                profile=[(x0,inner),(x1-.016,inner),(x1,inner+.018),(x1,outer-.018),(x1-.016,outer),(x0,outer)]
                rings.append([(side*x,y+r*math.cos(angle),.51+r*math.sin(angle)) for x,r in profile])
            v.profile_loft(name,rings,finish,root,unwrap=True)
    for obj in list(root.children):
        if obj.type=='MESH' and obj.name.startswith('Cab pressed lower shell'): arch_cut(obj,-3.37)
    for side in (-1,1):
        for y in (-3.37,-1.87,2.1,3.5): wheel_arch(side,y)
        # Access steps sit ahead of the first axle, clear of the second steer axle.
        part('Recessed cab step carrier',(side*1.10,-4.25,.78),(.20,.39,.66),dark,.035)
        for z in (.43,.70,.97):
            part('Formed aluminium cab tread',(side*1.235,-4.25,z),(.34,.34,.06),metal,.018)
            for offset in (-.105,0,.105):
                part('Cab tread anti slip rib',(side*1.24,-4.25+offset,z+.035),(.26,.021,.014),dark,.004)
        panel=part('Contoured recovery lower valance',(side*1.215,1.45,.735),(.15,6.1,.61),red,.045)
        for y in (-1.87,2.1,3.5): arch_cut(panel,y)
        # Lower service doors and stamped belt add depth between the axles.
        for y in (-.45,.65):
            part('Lower locker shadow seal',(side*1.295,y,.75),(.016,.91,.39),dark,.012)
            part('Lower locker pressed face',(side*1.309,y,.75),(.018,.85,.33),red,.016)
            part('Lower locker recessed latch',(side*1.323,y+.29,.78),(.012,.10,.07),metal,.006)
        for y in (2.1,3.5):
            # Flexible flaps are supported at the back edge of each arch.
            part('Heavy axle rubber spray flap',(side*1.075,y+.65,.32),(.43,.055,.34),dark,.012)
        part('Lower rear skirt return',(side*1.14,4.52,.83),(.28,.11,.45),red,.03)
    # Closed side cabinets step down to the working deck at the rear.
    for side in (-1,1):
        x=side*1.03
        rings=[]
        for y,top in ((-1.64,2.95),(-.8,2.95),(2.55,2.80),(3.50,1.78),(4.5,1.48)):
            rings.append([(side*.72,y,1.04),(side*1.24,y,1.04),(side*1.24,y,top),(side*.72,y,top)])
        body=v.profile_loft('Heavy recovery cabinet body',rings,yellow,root,unwrap=True)
        for y in (-1.87,2.1,3.5): arch_cut(body,y)
        for index,y in enumerate((-1.12,-.23,.66,1.55,2.44,3.63)):
            top=2.78 if index<4 else 2.45 if index==4 else 1.53
            door=part('Locker inset door',(side*1.265,y,(1.24+top)*.5),(.035,.79,top-1.24),yellow,.012)
            part('Locker latch backing',(side*1.29,y+.24,1.47),(.024,.12,.17),dark,.009)
            part('Locker chrome paddle',(side*1.307,y+.24,1.47),(.012,.065,.09),metal,.004)
            for z in ((1.39,top-.12) if top>1.65 else (1.39,)):
                part('Locker hinge',(side*1.29,y-.31,z),(.025,.055,.10),metal,.006)
            part('Reflective service stripe',(side*1.29,y,1.94 if index<5 else 1.38),(.012,.53,.07),white,.002)
        part('Recovery deck edge',(side*1.18,3.65,1.05),(.17,1.80,.18),red)
        part('Cab yellow recovery band',(side*1.19,-3.22,1.64),(.024,1.8,.24),yellow,.008)
        for y in (-3.85,-1.2,.7,2.55,4.35):
            part('Amber side marker',(side*(1.215 if y< -2 else 1.255),y,1.64 if y< -2 else 1.18),(.035,.09,.045),amber,.009)
    part('Heavy recovery working deck',(0,2.7,1.04),(1.45,3.6,.15),dark)
    for y in (1.3,1.7,2.1,2.5,2.9,3.3,3.7,4.1):part('Deck anti slip strip',(0,y,1.119),(1.35,.04,.018),metal,.004)
    boom=pivot('Heavy boom pivot',(0,.30,1.65))
    beam('Main recovery boom',(0,0,0),(0,3.7,.50),.45,.43,red,boom)
    beam('Telescopic recovery boom',(0,2.9,.39),(0,4.0,.54),.29,.29,metal,boom)
    for side in (-1,1):
        pin('Recovery winch drum',(side*.29,.7,1.64),.19,.42,dark)
        for turn in range(13):pin('Wound recovery wire',(side*.29,.7,1.64),.195,.012,metal).location.x=side*.29+(turn-6)*.026
        beam('Boom hydraulic barrel',(side*.33,.5,1.14),(side*.33,2.1,1.77),.12,.12,red)
        beam('Boom hydraulic rod',(side*.33,1.9,1.69),(side*.33,2.7,1.98),.06,.06,metal)
    lift=pivot('Heavy underlift pivot',(0,4.50,.62))
    part('Underlift outer telescope',(0,.83,0),(.32,1.66,.25),dark,.035,lift)
    part('Underlift inner telescope',(0,1.72,0),(.23,.90,.17),metal,.018,lift)
    part('Underlift crosshead',(0,2.12,0),(2.1,.19,.18),dark,.025,lift)
    for side in (-1,1):
        part('Underlift axle fork',(side*.72,2.10,.14),(.16,.30,.29),metal,.02,lift)
        pin('Underlift crosshead hinge',(side*.24,.06,0),.075,.18,metal,lift)
    # Stow vertically; the mission controller unfolds this pivot for loading.
    lift.rotation_euler.x=math.radians(78)
    for side in (-1,1):
        leg=pivot('Heavy stabiliser '+str(side),(side*.94,4.18,.72))
        part('Stabiliser slide',(0,0,.14),(.28,.29,.68),dark,.03,leg)
        part('Stabiliser rod',(0,0,-.17),(.17,.18,.45),metal,.014,leg)
        part('Stabiliser swivel shoe',(0,0,-.40),(.55,.50,.10),dark,.025,leg)
        part('Rear lamp column',(side*1.16,4.61,1.19),(.20,.15,.65),red)
        part('Heavy rear indicator lens',(side*1.16,4.69,1.46),(.12,.025,.055),amber,.007)
        for z in (.98,1.17,1.36):
            lamp=pin('Heavy rear tail lens',(side*1.16,4.69,z),.055,.035,ruby);lamp.rotation_euler=(math.pi/2,0,0)
    part('Rear recovery crossmember',(0,4.60,.55),(2.40,.22,.20),metal)
    for x in (-.85,.85):
        part('Roof beacon mounting foot',(x,-3.2,3.36),(.12,.25,.10),dark)
    part('Heavy amber roof lightbar',(0,-3.2,3.46),(1.95,.28,.14),amber,.045)
    for side in (-1,1):
        for y,z in ((-3.85,3.45),(3.75,1.72)):
            if y>0: beam('Rear worklight pedestal',(side*.87,y,1.12),(side*.87,y,z),.065,.065,metal)
            part('Heavy worklight housing',(side*.87,y,z),(.23,.14,.15),dark)
            part('Heavy worklight lens',(side*.87,y-.08,z),(.18,.016,.105),glass,.007)
    # Original recovery identity stripes, without manufacturer or company logos.
    for side in (-1,1):
        for y in (-.7,.7):
            part('Recovery identity stripe',(side*1.295,y,2.47),(.016,1.05,.18),red,.005)
    fit_locker_seals(root, dark)
    fit_identity_bands(root)
    # Imported seam vertices and collapsed donor bevel triangles must be cleaned
    # before this derived source is reviewed; preserve intentional texture UVs.
    for o in list(root.children_recursive):
        if o.type!='MESH': continue
        o.data=o.data.copy()
        bm=bmesh.new();bm.from_mesh(o.data)
        bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00001)
        if o.name.startswith('Cab pressed lower shell'):
            # Resolve Boolean n-gons before export, so glTF cannot introduce
            # a collapsed triangle along the curved wheel/lamp recesses.
            bmesh.ops.triangulate(bm,faces=list(bm.faces))
        bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=.00001)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        if bm.calc_volume(signed=True)<0: bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
        bm.to_mesh(o.data);bm.free();o.data.update()
        if o.name.startswith('Heavy recovery cabinet body'):
            finish_cabinet_panels(o)
        used=sorted({face.material_index for face in o.data.polygons})
        if o.data.materials and len(used)<len(o.data.materials):
            finishes=[o.data.materials[index] for index in used]
            indices=[used.index(face.material_index) for face in o.data.polygons]
            o.data.materials.clear()
            for finish in finishes: o.data.materials.append(finish)
            for face,index in zip(o.data.polygons,indices): face.material_index=index
        # Solid-colour mechanical parts need a valid unwrap too.
        textured=any(slot.material and slot.material.use_nodes and any(n.type=='TEX_IMAGE' for n in slot.material.node_tree.nodes) for slot in o.material_slots)
        if not textured: unwrap_body(o)
    batch_fixed_locker_hardware(root)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'source_blender/heavy_recovery.blend'))
    v.export_vehicle(root,'heavy_recovery.glb')

if __name__=='__main__':build()
