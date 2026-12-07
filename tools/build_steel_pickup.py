"""Build the Teslo Sybertrak with an open, ribbed pickup bed."""
from math import atan, cos, pi, sin, tau
from pathlib import Path
from mathutils import Matrix, Vector
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))

from build_reference_vehicles import Vehicle, bpy, v
from build_retro_van import trim


def pickup_tire_mesh(radius):
    """Build the sidewalls and recessed grooves as one closed tire casing."""
    # Axial position, depth below the tread crown, influence of the shoulder sipes.
    shoulder = [(0.113,.105,0),(.116,.073,0),(.115,.046,0),
                (.109,.025,.10),(.100,.013,.72),(.090,.006,1),
                (.077,.002,.90),(.068,.001,.55)]
    crown = [(.061,.002,1),(.057,.011,0),(.050,.011,0),(.046,0,1),
             (.025,0,1),(.020,.010,0),(.013,.010,0),(.009,0,1)]
    profile = shoulder + crown + [(-x,depth,cut) for x,depth,cut in reversed(crown)]
    profile += [(-x,depth,cut) for x,depth,cut in reversed(shoulder)]
    profile += [(-.096,.125,0),(.096,.125,0)]
    pitch_count = 36
    slots = [(0,0),(.37,0),(.47,.010),(.62,.010),(.72,0)]
    stride = pitch_count*len(slots)
    vertices = []
    for x,depth,cut in profile:
        for pitch in range(pitch_count):
            for offset,notch in slots:
                angle = tau*(pitch+offset+1.6*x)/pitch_count
                tread_radius = radius-depth-cut*notch
                vertices.append((x,tread_radius*sin(angle),tread_radius*cos(angle)))
    faces = []
    for row in range(len(profile)):
        next_row = (row+1)%len(profile)
        for column in range(stride):
            next_column = (column+1)%stride
            faces.append((row*stride+column,next_row*stride+column,
                          next_row*stride+next_column,row*stride+next_column))
    mesh = bpy.data.meshes.new("Closed pickup casing with transverse tread blocks")
    mesh.from_pydata(vertices,[],faces)
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    uv = mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        row,column = divmod(face.index,stride)
        for loop,(u,w) in zip(face.loop_indices,((column,row),(column,row+1),
                (column+1,row+1),(column+1,row))):
            uv.uv[loop].vector = (u/stride,w/len(profile))
        # Keep the sloping groove walls readable; sidewalls remain smooth.
        face.use_smooth = abs(profile[row][0]) > .100
    mesh.materials.append(v.RUBBER)
    return mesh


def plate(model, name, outline, thickness, finish):
    opposite = [tuple(a+b for a,b in zip(point,thickness)) for point in outline]
    part = v.profile_loft(name, [outline,opposite], finish, model.root, unwrap=True)
    for face in part.data.polygons:
        face.use_smooth = False
    return part


def bed_hardware(model, liner, polymer):
    for side in (-1, 1):
        model.box("Bed liner lower side return", (side*.908, 1.87, 1.039),
                  (.077, 1.82, .084), liner, .012)
        rail = model.box("Cargo rail channel", (side*.886, 1.86, 1.185),
                         (.046, 1.74, .068), polymer, .011)
        rail.rotation_euler.z = -side*.03
        for y in (1.19, 1.64, 2.09, 2.55):
            x = side*(.886 + (y-1.86)*.030)
            model.box("Cargo rail slot", (x-side*.024, y, 1.185),
                      (.012, .073, .027), v.BLACK, .005)
        for y in (1.21, 2.43):
            model.box("Tie-down mounting plate", (side*.782, y, 1.021),
                      (.138, .128, .039), polymer, .012)
            base = side*.805
            inner = side*.741
            points = [(base,y-.04,1.036),(inner,y-.031,1.070),
                      (inner,y+.031,1.070),(base,y+.04,1.036)]
            for start,end in zip(points, points[1:]):
                trim(model,"Folded steel tie-down ring",start,end,.010,v.METAL)
        trim(model, "Tonneau guide strip", (side*.815,.963,1.646),
             (side*.912,2.733,1.283), .017, polymer)
    model.box("Tailgate inner liner",(0,2.723,1.145),(1.72,.061,.274),liner,.022)
    for x in range(-5,6):
        model.box("Tailgate liner reinforcement rib",(x*.138,2.692,1.142),
                  (.034,.031,.208),polymer,.008)
    model.box("Tailgate threshold tread", (0,2.685,1.017),(1.68,.041,.046),polymer,.012)
    model.box("Tailgate camera recess",(0,2.834,1.233),(.124,.035,.060),polymer,.014)
    lens = model.disc("Tailgate camera lens",(0,2.856,1.233),.019,.015,model.window,False,20)
    lens.rotation_euler.x = pi/2
    model.box("Bed release pad",(.175,2.816,1.250),(.130,.041,.027),polymer,.008)
    model.box("Square tow receiver bezel",(0,2.810,.476),(.191,.126,.118),polymer,.021)
    model.box("Square tow receiver opening",(0,2.875,.477),(.095,.018,.065),v.BLACK,.008)



def cabin_controls(model, polymer):
    """Squared rim, padded switch wings and two pedals, with no visible brand marks."""
    centre=Vector((.47,-1.24,1.311))
    right=Vector((1,0,0));normal=Vector((0,.905,.425)).normalized()
    up=right.cross(normal)
    basis=Matrix((right,normal,up)).transposed()
    def at(x=0,depth=0,z=0):
        return centre+right*x+normal*depth+up*z
    def box(name,position,size,finish,bevel=.012):
        part=model.box(name,at(*position),size,finish,bevel)
        part.rotation_euler=basis.to_euler()
        return part
    path=[]
    for i in range(64):
        angle=tau*i/64;c=cos(angle);h=sin(angle)
        x=.175*(1 if c>=0 else -1)*abs(c)**.55
        z=.144*(1 if h>=0 else -1)*abs(h)**.55
        path.append(at(x,0,z))
    vertices=[];faces=[]
    for i,point in enumerate(path):
        tangent=(path[(i+1)%64]-path[(i-1)%64]).normalized()
        radial=tangent.cross(normal).normalized()
        for j in range(12):
            angle=tau*j/12
            vertices.append(point+radial*(.014*cos(angle))+normal*(.017*sin(angle)))
    for i in range(64):
        for j in range(12):
            faces.append((i*12+j,((i+1)%64)*12+j,((i+1)%64)*12+(j+1)%12,i*12+(j+1)%12))
    mesh=bpy.data.meshes.new("Squared steering grip")
    mesh.from_pydata(vertices,[],faces);mesh.materials.append(polymer)
    rim=bpy.data.objects.new("Steering wheel rim",mesh)
    bpy.context.collection.objects.link(rim);v.attach(rim,model.root)
    for face in mesh.polygons:face.use_smooth=True
    uv=mesh.uv_layers.new(name="Grip UV")
    for face in mesh.polygons:
        i,j=divmod(face.index,12)
        for loop,point in zip(face.loop_indices,((i,j),(i+1,j),(i+1,j+1),(i,j+1))):
            uv.data[loop].uv=(point[0]/64,point[1]/12)
    box("Steering wheel padded horn hub",(0,.012,0),(.185,.065,.119),polymer,.024)
    for side in (-1,1):
        box("Steering wheel control wing",(side*.119,.014,.012),(.124,.050,.065),polymer,.015)
        roller=model.disc("Steering wheel scroll roller",at(side*.116,.045,.013),.011,.023,v.BLACK,True,20)
        for z in (-.013,.035):
            box("Steering wheel tactile key",(side*.149,.042,z),(.020,.009,.012),v.DARK,.004)
    box("Steering wheel lower spoke",(0,-.004,-.100),(.040,.042,.086),polymer,.012)
    trim(model,"Fixed steering column shroud",(.47,-1.41,1.255),at(0,-.030,0),.038,polymer)
    for name,x,width,z in [("Brake",.53,.115,.757),("Accelerator",.36,.063,.737)]:
        normal_p=Vector((0,cos(.22),sin(.22)))
        up_p=Vector((0,-sin(.22),cos(.22)))
        origin=Vector((x,-1.41,z))
        pad=model.box(name+" pedal pad",origin,(width,.025,.135),v.RUBBER,.014)
        pad.rotation_euler.x=.22
        if name=="Brake":
            trim(model,name+" pedal arm",(x,-1.54,1.19),origin-normal_p*.020,.012,polymer)
        else:
            model.box("Accelerator floor mounting plinth",(x,-1.397,.660),(.079,.100,.030),polymer,.008)
            model.disc("Accelerator lower hinge",(x,-1.395,.675),.014,.067,v.BLACK,True,20)
            for side in (-1,1):
                model.disc("Accelerator base fastener",(x+side*.025,-1.370,.677),.005,.003,v.METAL,False,6)
        for offset in (-.040,0,.040):
            rib=model.box(name+" pedal grip rib",origin+normal_p*.014+up_p*offset,
                          (width*.80,.009,.010),v.DARK,.003)
            rib.rotation_euler.x=.22



def wheelhouses(model, structures, axle, label, dimensions=(.430,.580,.615)):
    """Closed moulded liners and matching cavities in the surrounding structure."""
    import bmesh
    from math import acos
    finish=v.material("Matte wheelhouse polymer",(.027,.031,.035),0,.86)
    width,length,height=dimensions
    alpha0=acos((1.015-.860)/width)
    for side in (-1,1):
        vertices=[]
        for layer in (0,1):
            for i in range(16):
                alpha=alpha0+(pi-alpha0)*i/16
                for j in range(33):
                    beta=pi*j/32
                    point=Vector((side*(.860+width*cos(alpha)),
                                  axle+length*sin(alpha)*cos(beta),
                                  .447+height*sin(alpha)*sin(beta)))
                    normal=Vector((side*cos(alpha)/width,
                                   sin(alpha)*cos(beta)/length,
                                   sin(alpha)*sin(beta)/height)).normalized()
                    vertices.append(point+normal*(layer*.008))
            vertices.append(Vector((side*(.860-width-layer*.008),axle,.447)))
        layer_size=16*33+1
        skin=[]
        for i in range(15):
            skin.extend((i*33+j,(i+1)*33+j,(i+1)*33+j+1,i*33+j+1) for j in range(32))
        skin.extend((15*33+j,16*33,15*33+j+1) for j in range(32))
        faces=[tuple(reversed(face)) for face in skin]
        faces += [tuple(v+layer_size for v in face) for face in skin]
        boundary=list(range(33))+[i*33+32 for i in range(1,16)]+[16*33]+[i*33 for i in range(15,0,-1)]
        faces += [(a,b,b+layer_size,a+layer_size) for a,b in zip(boundary,boundary[1:]+boundary[:1])]
        mesh=bpy.data.meshes.new(label+" closed moulded wheelhouse")
        mesh.from_pydata(vertices,[],faces);mesh.materials.append(finish)
        bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(mesh);bm.free()
        liner=bpy.data.objects.new(label+" wheelhouse liner",mesh)
        bpy.context.collection.objects.link(liner);v.attach(liner,model.root)
        for face in mesh.polygons:face.use_smooth=True
        # Open the structural blocks around the actual hollow space, not just hide the tyre.
        bpy.ops.mesh.primitive_uv_sphere_add(segments=48,ring_count=24,
                    location=(side*.860,axle,.447))
        cutter=bpy.context.object
        cutter.name="Front wheel cavity cutter"
        cutter.scale=(width+.012,length+.012,height+.012)
        bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
        for part in structures:
            bpy.context.view_layer.objects.active=part
            for modifier in list(part.modifiers):
                bpy.ops.object.modifier_apply(modifier=modifier.name)
            modifier=part.modifiers.new("Swept front wheel cavity","BOOLEAN")
            modifier.operation="DIFFERENCE";modifier.solver="EXACT";modifier.object=cutter
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
    for part in structures:
        used={face.material_index for face in part.data.polygons}
        for index in reversed(range(len(part.data.materials))):
            if index not in used: part.data.materials.pop(index=index)
    # The untextured cut faces and liners need fresh UVs after the booleans.
    for part in list(structures)+[o for o in model.root.children if o.name.startswith(label+" wheelhouse liner")]:
        bpy.ops.object.select_all(action="DESELECT");part.select_set(True)
        bpy.context.view_layer.objects.active=part
        bpy.ops.object.mode_set(mode="EDIT");bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=.8,island_margin=.015)
        bpy.ops.object.mode_set(mode="OBJECT")



def wheel_barrel(model,pivot,side,finish):
    """Hollow bead seats connect the casing to the smaller geometric aero cover."""
    import bmesh
    profile=[(-.100,.325),(.100,.325),(.140,.310),(.160,.270),
             (.160,.248),(.140,.248),(.120,.286),(-.100,.286)]
    vertices=[(side*x,radius*cos(tau*j/64),radius*sin(tau*j/64))
              for x,radius in profile for j in range(64)]
    faces=[(i*64+j,((i+1)%len(profile))*64+j,
            ((i+1)%len(profile))*64+(j+1)%64,i*64+(j+1)%64)
           for i in range(len(profile)) for j in range(64)]
    mesh=bpy.data.meshes.new("Hollow wheel barrel")
    mesh.from_pydata(vertices,[],faces);mesh.materials.append(finish)
    bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(mesh);bm.free()
    part=bpy.data.objects.new("Wheel barrel and bead seats",mesh)
    bpy.context.collection.objects.link(part);part.parent=pivot
    for face in mesh.polygons:face.use_smooth=True
    uv=mesh.uv_layers.new(name="Barrel UV")
    for face in mesh.polygons:
        i,j=divmod(face.index,64)
        for loop,point in zip(face.loop_indices,((i,j),(i+1,j),(i+1,j+1),(i,j+1))):
            uv.data[loop].uv=(point[0]/len(profile),point[1]/64)
    hub=model.disc("Rotating wheel hub",(side*.065,0,0),.090,.170,finish,True,32,parent=pivot)
    hub.matrix_parent_inverse=Matrix.Identity(4)


def drive_support(model,finish,axle,label):
    model.box(label+" suspension crossmember",(0,axle,.580),(.840,.150,.120),finish,.018)
    model.box(label+" drive unit",(0,axle,.510),(.460,.220,.210),finish,.026)
    for side in (-1,1):
        model.disc(label+" driveshaft",(side*.530,axle,.447),.030,.660,finish,True,24)
        bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,
                       radius=.050,location=(side*.860,axle,.447))
        joint=bpy.context.object;joint.name=label+" outer CV joint"
        joint.data.materials.append(finish);v.attach(joint,model.root)
        for face in joint.data.polygons:face.use_smooth=True


def lower_headlamps(model, bumper, front_structure, polymer):
    """Curved recessed housings, clear shields and four light cells per side."""
    from build_doctor_suv import cut
    optic=v.material("Headlamp optical glass",(.38,.47,.54),.12,.19)
    cover=v.material("Clear headlamp shield",(.30,.39,.45),.02,.16)
    next(n for n in cover.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.18
    reflector=v.material("Satin lamp reflector",(.38,.43,.48),.82,.24)
    def face_y(u): return -2.856+.14*u**4
    def volume(name,side,front,depth,height,finish,width=.540):
        rows=[]
        for i in range(17):
            u=i/16;x=.695+width*(u-.5)
            y=face_y(u)+front
            h=height*(.84+.16*sin(pi*u))
            rows.append([(side*x,y,.762-h/2),(side*x,y+depth,.762-h/2),
                         (side*x,y+depth,.762+h/2),(side*x,y,.762+h/2)])
        return v.profile_loft(name,rows,finish,model.root,unwrap=True)
    for part in (bumper,front_structure):
        bpy.context.view_layer.objects.active=part
        for modifier in list(part.modifiers):bpy.ops.object.modifier_apply(modifier=modifier.name)
    for side in (-1,1):
        for part in (bumper,front_structure):
            cut(part,volume("Lower headlamp body opening",side,-.020,.21,.100,None,.554))
        housing=volume("Curved lower headlamp housing",side,0,.120,.084,polymer)
        cut(housing,volume("Lower headlamp internal aperture",side,-.025,.112,.060,None,.508))
        # The back wall supports each reflector block and the shield touches its rim.
        cells=[]
        for index in range(4):
            u=.17+index*.22;x=side*(.425+.540*u);y=face_y(u)
            base=model.box("Lower lamp reflector block",(x,y+.068,.762),
                           (.096,.068,.046),reflector,.009)
            cell=model.box("Headlamp light cell",(x,y+.031,.762),
                           (.070,.016,.029),optic,.006)
            # Approximate the local bend at each optical cell.
            angle=side*atan(4*.14*u**3/.540)
            for part in (base,cell):part.rotation_euler.z=angle
            cells.append(cell)
        bpy.ops.object.select_all(action="DESELECT")
        for part in cells:part.select_set(True)
        bpy.context.view_layer.objects.active=cells[0]
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.join()
        bpy.context.object.name="Headlamp lens"
        volume("Headlamp protective cover",side,-.007,.010,.072,cover,.528)
    import bmesh
    parts=[bumper,front_structure]+[o for o in model.root.children
            if o.name.startswith(("Curved lower headlamp housing","Headlamp lens"))]
    for part in parts:
        for face in part.data.polygons:face.material_index=0
        while len(part.data.materials)>1:part.data.materials.pop(index=1)
        bm=bmesh.new();bm.from_mesh(part.data)
        bmesh.ops.triangulate(bm,faces=[face for face in bm.faces if len(face.verts)>4])
        bm.to_mesh(part.data);bm.free()
        if part==bumper:
            for face in part.data.polygons:face.use_smooth=False
            part.data.normals_split_custom_set([(0.0,0.0,0.0)]*len(part.data.loops))
        bpy.ops.object.select_all(action="DESELECT");part.select_set(True)
        bpy.context.view_layer.objects.active=part
        bpy.ops.object.mode_set(mode="EDIT");bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(angle_limit=.8,island_margin=.015)
        bpy.ops.object.mode_set(mode="OBJECT")


def centre_console(m):
    """Two blind cup wells and a separate padded armrest on a supported console."""
    from build_doctor_suv import cut
    shell=v.material("Matte console polymer",(.027,.030,.034),0,.68)
    padding=v.material("Soft console armrest",(.037,.041,.046),0,.78)
    console=m.box("Central console",(0,-.386,.777),(.30,.96,.267),shell,.025)
    for y in (-.63,-.49):
        cutter=v.cylinder("Cup well cutter",(0,y,.905),.047,.18,None,
                          axis_x=False,vertices=48)
        cut(console,cutter)
        for index in range(3):
            angle=index*tau/3
            grip=m.box("Cupholder flexible grip",(.0435*cos(angle),y+.0435*sin(angle),.860),
                       (.012,.009,.073),shell,.003)
            grip.rotation_euler.z=angle
    for face in console.data.polygons:face.material_index=0
    while len(console.data.materials)>1:console.data.materials.pop(index=1)
    import bmesh
    bm=bmesh.new();bm.from_mesh(console.data)
    bmesh.ops.triangulate(bm,faces=[face for face in bm.faces if len(face.verts)>4])
    bm.to_mesh(console.data);bm.free()
    bpy.ops.object.select_all(action="DESELECT");console.select_set(True)
    bpy.context.view_layer.objects.active=console
    bpy.ops.object.mode_set(mode="EDIT");bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=.8,island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
    m.box("Padded console armrest",(0,-.165,.940),(.274,.41,.068),padding,.025)
    # The lid is closed; its reveal remains visible above the rigid base.
    m.box("Armrest lid lower seam",(0,-.165,.914),(.279,.414,.010),v.BLACK,.004)


def front_seat(m, side, y, polymer, rail_finish):
    """Continuous padded surfaces with lateral bolsters and floor-mounted slides."""
    upholstery=bpy.data.materials.get("Charcoal seat upholstery") or v.material("Charcoal seat upholstery",(.045,.049,.054),0,.74)
    centre=bpy.data.materials.get("Seat centre upholstery") or v.material("Seat centre upholstery",(.035,.039,.043),0,.82)
    x=side*.46
    cushions=[]
    for dy,w,top,bottom,rise in [(-.24,.19,.810,.780,.010),(-.22,.25,.850,.763,.018),
              (-.16,.265,.870,.758,.026),(.08,.26,.870,.758,.030),
              (.19,.23,.862,.771,.023),(.24,.18,.825,.795,.010)]:
        corner=min(.025,(top-bottom)*.24)
        profile=[(-.84,bottom),(-.98,bottom+corner),(-1,top-corner),
                 (-.94,top+rise*.6),(-.76,top+rise),(-.60,top+.004),
                 (-.30,top-.002),(0,top),(.30,top-.002),(.60,top+.004),
                 (.76,top+rise),(.94,top+rise*.6),(1,top-corner),
                 (.98,bottom+corner),(.84,bottom)]
        cushions.append([(x+fraction*w,y+dy,z) for fraction,z in profile])
    cushion=v.profile_loft("Front contoured seat cushion",cushions,upholstery,m.root,unwrap=True)
    backs=[]
    for z,w in [(.868,.18),(.91,.23),(.99,.255),(1.15,.255),
                (1.28,.235),(1.35,.215),(1.37,.17)]:
        cy=y+.205+.15*(z-1.13)
        profile=[(-.85,.075),(-1,.040),(-1,-.025),(-.90,-.085),
                 (-.72,-.120),(-.57,-.090),(-.30,-.074),(0,-.080),
                 (.30,-.074),(.57,-.090),(.72,-.120),(.90,-.085),
                 (1,-.025),(1,.040),(.85,.075)]
        backs.append([(x+fraction*w,cy+dy,z) for fraction,dy in profile])
    back=v.profile_loft("Front contoured seat back",backs,upholstery,m.root,unwrap=True)
    for obj in [cushion,back]:
        obj.data.materials.append(centre);obj.data.update()
        for face in obj.data.polygons:
            middle=abs(face.center.x-x)<.15
            front=face.normal.z>.3 if obj==cushion else face.normal.y<-.3
            if middle and front:face.material_index=1
        smooth=obj.modifiers.new("Soft padded surface","SUBSURF")
        smooth.levels=1;smooth.render_levels=1
        bpy.context.view_layer.objects.active=obj
        bpy.ops.object.modifier_apply(modifier=smooth.name)
    for dx in [-.14,.14]:
        m.box("Front seat slide rail",(x+dx,y,.681),(.055,.42,.065),rail_finish,.009)
    m.box("Front seat mounting pedestal",(x,y,.735),(.40,.35,.055),polymer,.012)
    m.box("Seat head restraint",(x,y+.238,1.425),(.25,.13,.16),upholstery,.043)


def rear_bench(m, polymer, rail_finish):
    """Three padded places on a shared base; centre head support raised."""
    upholstery=bpy.data.materials["Charcoal seat upholstery"]
    centre=bpy.data.materials["Seat centre upholstery"]
    release=v.material("Rear belt release red",(.60,.015,.020),0,.52)
    m.box("Rear bench floor base",(0,.43,.728),(1.49,.44,.160),polymer,.022)
    for x,width in [(-.486,.265),(0,.216),(.486,.265)]:
        cushions=[]
        for dy,scale,top,bottom in [(-.25,.93,.825,.795),(-.23,1,.880,.785),
                (-.16,1,.892,.780),(.10,1,.882,.780),(.21,.99,.872,.790),
                (.245,.94,.838,.810)]:
            corner=min(.022,(top-bottom)*.24)
            profile=[(-.85,bottom),(-.98,bottom+corner),(-1,top-corner),
                     (-.88,top+.012),(-.65,top+.020),(-.50,top),
                     (0,top-.004),(.50,top),(.65,top+.020),
                     (.88,top+.012),(1,top-corner),(.98,bottom+corner),(.85,bottom)]
            cushions.append([(x+fraction*width*scale,.42+dy,z) for fraction,z in profile])
        cushion=v.profile_loft("Rear bench contoured cushion",cushions,upholstery,m.root,unwrap=True)
        top=1.34 if x==0 else 1.375
        backs=[]
        for z,scale in [(.855,.97),(.89,1),(1.03,1),(1.21,.99),(top-.035,.94),(top,.89)]:
            cy=.625+.14*(z-1.10)
            profile=[(-.85,.065),(-1,.035),(-1,-.025),(-.89,-.075),
                     (-.65,-.095),(-.48,-.070),(0,-.076),(.48,-.070),
                     (.65,-.095),(.89,-.075),(1,-.025),(1,.035),(.85,.065)]
            backs.append([(x+fraction*width*scale,cy+dy,z) for fraction,dy in profile])
        back=v.profile_loft("Rear bench sculpted backrest",backs,upholstery,m.root,unwrap=True)
        for obj in (cushion,back):
            obj.data.materials.append(centre);obj.data.update()
            for face in obj.data.polygons:
                front=face.normal.z>.3 if obj==cushion else face.normal.y<-.3
                if abs(face.center.x-x)<width*.52 and front:face.material_index=1
            smooth=obj.modifiers.new("Soft rear upholstery","SUBSURF")
            smooth.levels=1;smooth.render_levels=1
            bpy.context.view_layer.objects.active=obj
            bpy.ops.object.modifier_apply(modifier=smooth.name)
        if x:
            contour=[(-.118,1.365),(.118,1.365),(.142,1.400),(.135,1.480),
                     (.10,1.505),(-.10,1.505),(-.135,1.480),(-.142,1.400)]
            rings=[[(x+dx*scale,y,1.435+(z-1.435)*scale) for dx,z in contour]
                   for y,scale in [(.615,.94),(.632,1),(.748,.94)]]
            v.profile_loft("Rear integrated outer head support",rings,upholstery,m.root,unwrap=True)
        else:
            for dx in (-.065,.065):
                v.cylinder("Rear centre headrest post",(dx,.668,1.355),.006,.090,
                           rail_finish,False,16,m.root)
            m.box("Rear centre raised head support",(0,.668,1.435),(.21,.135,.14),upholstery,.026)
    for x in (-.242,.178,.247):
        stem=m.box("Rear buckle mounting stem",(x,.57,.844),(.022,.035,.060),polymer,.004)
        stem.rotation_euler.z=.17
        m.box("Rear belt buckle housing",(x,.57,.889),(.043,.058,.040),polymer,.008)
        m.box("Rear belt release button",(x,.57,.911),(.028,.035,.008),release,.002)


def stainless_finish(finish):
    """Exportable fine, non-directional stainless roughness and normal maps."""
    import numpy as np
    size=512
    rng=np.random.default_rng(90731)
    grain=rng.normal(size=(size,size))
    for _ in range(2):
        grain=(4*grain+np.roll(grain,1,0)+np.roll(grain,-1,0)
               +np.roll(grain,1,1)+np.roll(grain,-1,1))/8
    grain/=grain.std()
    roughness=np.clip(.43+.018*grain,.39,.47)
    dx=(np.roll(grain,-1,1)-np.roll(grain,1,1))*.025
    dy=(np.roll(grain,-1,0)-np.roll(grain,1,0))*.025
    normal=np.stack((-dx,-dy,np.ones_like(grain)),axis=-1)
    normal/=np.linalg.norm(normal,axis=-1,keepdims=True)
    def packed_image(name,rgb):
        image=bpy.data.images.new(name,size,size,alpha=False)
        image.colorspace_settings.name="Non-Color"
        rgba=np.concatenate((rgb,np.ones((size,size,1))),axis=-1).astype(np.float32)
        image.pixels.foreach_set(rgba.ravel())
        image.pack()
        return image
    rough_image=packed_image("Fine orbital stainless roughness",np.repeat(roughness[:,:,None],3,axis=2))
    normal_image=packed_image("Fine orbital stainless tangent normal",normal*.5+.5)
    nodes=finish.node_tree.nodes;links=finish.node_tree.links
    shader=next(node for node in nodes if node.type=="BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value=(.52,.54,.56,1)
    finish.diffuse_color=(.52,.54,.56,1)
    shader.inputs["Metallic"].default_value=1.0
    shader.inputs["Roughness"].default_value=.43
    shader.inputs["Coat Weight"].default_value=0
    uv=nodes.new("ShaderNodeTexCoord")
    for image,socket in [(rough_image,"Roughness"),(normal_image,"Normal")]:
        texture=nodes.new("ShaderNodeTexImage");texture.image=image;texture.extension="REPEAT"
        links.new(uv.outputs["UV"],texture.inputs["Vector"])
        if socket=="Normal":
            decode=nodes.new("ShaderNodeNormalMap");decode.inputs["Strength"].default_value=.16
            links.new(texture.outputs["Color"],decode.inputs["Color"])
            links.new(decode.outputs["Normal"],shader.inputs["Normal"])
        else:links.new(texture.outputs["Color"],shader.inputs[socket])


def build():
    m = Vehicle("Teslo Sybertrak", (.43,.46,.49))
    steel = m.paint
    stainless_finish(steel)
    polymer = v.material("Textured graphite cladding",(.026,.034,.045),.13,.53)
    wheel_metal = v.material("Satin wheel and driveline metal",(.12,.14,.16),.72,.43)
    bedmat = v.material("Dark bed liner",(.040,.049,.061),.18,.56)
    glass = v.material("Blue tinted laminated glass",(.092,.188,.236),.10,.17)
    glazing = next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    glazing.inputs["Alpha"].default_value = .36
    drl = v.material("Ice white running light",(.68,.86,1),.18,.25)
    emitter = next(node for node in drl.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    emitter.inputs["Emission Color"].default_value = (.58,.76,1,1)
    emitter.inputs["Emission Strength"].default_value = 1.4
    radius = .445
    tire_mesh = pickup_tire_mesh(radius)
    front, rear = -1.8175, 1.8175
    m.box("Underfloor battery enclosure",(0,0,.43),(1.60,2.40,.24),polymer,.066)
    cabin_floor=m.box("Cab floor",(0,-.2925,.59),(1.83,2.455,.12),bedmat)
    bed_pan=m.box("Bed pan",(0,1.87,.94),(1.75,1.82,.14),bedmat)
    for x in range(-7,8):
        # Outer ribs stop either side of the wheelhouse rather than share its cut face.
        spans=[(.99,1.22),(2.42,2.75)] if abs(x)==7 else [(.99,2.75)]
        for start,end in spans:
            m.box("Longitudinal bed rib",(x*.109,(start+end)/2,1.015),
                  (.038,end-start,.021),polymer,.006)
    front_structure=m.box("Front insulation and bonnet structure",(0,-2.06375,.83),(1.83,1.0875,.49),polymer)
    plate(m,"Flat stainless bonnet",[(-.946,-2.80,1.164),(.946,-2.80,1.164),
         (.944,-1.97,1.372),(-.944,-1.97,1.372)],(0,0,-.045),steel)
    m.box("Stainless front face",(0,-2.795,.974),(1.988,.065,.331),steel,.018)
    bumper=m.box("Front energy absorber",(0,-2.73,.588),(1.986,.245,.37),polymer,.057)
    m.box("Recessed cooling slot",(0,-2.854,.566),(1.53,.042,.125),v.BLACK,.019)
    for z in (.529,.554,.579):
        m.box("Cooling slot blade",(0,-2.878,z),(1.48,.022,.010),bedmat)
    m.box("Front full width lamp carrier",(0,-2.825,1.148),(1.98,.061,.071),v.BLACK,.021)
    m.box("Full width daytime light",(0,-2.861,1.151),(1.93,.017,.029),drl,.007)
    lower_headlamps(m,bumper,front_structure,polymer)
    for side in (-1,1):
        m.box("Front side amber marker",(side*1.012,-2.74,.841),(.021,.139,.034),m.orange)
        y_outline = [(-2.78,.74),(-2.42,.51),(-2.39,.51),(-2.26,.81),
            (-2.12,1.02),(-1.54,1.02),(-1.29,.70),(-1.25,.515),
            (1.24,.515),(1.31,.71),(1.53,1.015),(2.12,1.015),
            (2.38,.67),(2.42,.61),(2.78,.66),(2.79,1.287),
            (.98,1.327),(-1.97,1.365),(-2.80,1.157)]
        plate(m,"Cut stainless side panel",[(side*1.005,y,z) for y,z in y_outline],
              (-side*.068,0,0),steel)
        plate(m,"Tapered pickup sail panel",[(side*x,y,z) for x,y,z in
              [(.936,.93,1.327),(.851,.92,1.685),(1.004,2.79,1.287)]],
              (-side*.095,0,-.013),steel)
        for axle in (front,rear):
            pivot = m.wheel(side,.86,axle,radius,.267)
            tire = next(part for part in pivot.children if part.name.startswith("Road tire"))
            blank = tire.data
            tire.data = tire_mesh
            tire.rotation_euler = (0,0,0)
            tire.name = "Road tire"
            bpy.data.meshes.remove(blank)
            for part in list(pivot.children):
                if part != tire:
                    bpy.data.objects.remove(part,do_unlink=True)
            cover = m.disc("Faceted wheel cover",(side*.139,0,0),.259,.052,polymer,segments=12,parent=pivot)
            cap = m.disc("Hex wheel centre",(side*.167,0,0),.103,.030,bedmat,segments=6,parent=pivot)
            for part in (cover,cap):
                part.matrix_parent_inverse = Matrix.Identity(4)
            for index in range(6):
                angle = index * pi / 3.0
                insert = m.box("Satin wheel inset",(side*.166,.177*sin(angle),.177*cos(angle)),
                    (.013,.079,.12),v.METAL,.012,pivot)
                insert.matrix_parent_inverse = Matrix.Identity(4)
                insert.rotation_euler.x = -angle
            wheel_barrel(m,pivot,side,wheel_metal)
        for axle,profile in ((front,y_outline[2:8]),(rear,y_outline[8:14])):
            inner = [(side*1.056,y+(.014 if y<axle else -.014),z-.015) for y,z in profile]
            outer = [(side*1.056,y+(.065 if y>axle else -.065),z+.074)
                     for y,z in profile]
            plate(m,"Continuous folded arch cladding",outer+list(reversed(inner)),
                  (-side*.077,0,0),polymer)
        m.box("Graphite rocker trim",(side*.978,-.001,.509),(.138,2.53,.110),polymer,.022)
        for y in (-1.29,-.09,.92):
            m.box("Door shutline",(side*1.007,y,.925),(.004,.009,.785),v.BLACK)
        for y in (-.22,.79):
            m.box("Flush door release",(side*1.009,y,1.267),(.010,.146,.039),bedmat,.004)
        panes = [
            [(.976,-1.91,1.367),(.826,-.65,1.976),(.845,-.14,1.877),(.985,-.14,1.343)],
            [(.846,-.105,1.868),(.870,.887,1.679),(.986,.885,1.328),(.985,-.105,1.342)]
        ]
        for pane in panes:
            plate(m,"Side laminated pane",[(side*x,y,z) for x,y,z in pane],(-side*.009,0,0),glass)
        rim = [(side*x,y,z) for x,y,z in [
            (.976,-1.91,1.367),(.826,-.65,1.976),(.870,.887,1.679),(.986,.885,1.328),
        ]]
        for a,b in zip(rim,rim[1:]):
            trim(m,"Window aperture trim",a,b,.019,polymer)
        trim(m,"B pillar",(side*.844,-.126,1.875),(side*.990,-.126,1.342),.024,polymer)
        m.box("Mirror arm",(side*1.034,-1.47,1.364),(.180,.131,.073),polymer)
        plate(m,"Triangular mirror housing",[(side*x,y,z) for x,y,z in [
            (1.037,-1.557,1.386),(1.183,-1.491,1.426),(1.142,-1.396,1.565),(1.025,-1.421,1.407)]],
            (0,.056,-.009),polymer)
        m.box("Mirror glass",(side*1.102,-1.352,1.452),(.111,.016,.081),v.METAL,.012)
        front_seat(m,side,-.86,polymer,wheel_metal)
    rear_bench(m,polymer,wheel_metal)
    plate(m,"Large raked windshield",[(-.974,-1.972,1.365),(.974,-1.972,1.365),
        (.826,-.65,1.978),(-.826,-.65,1.978)],(0,.01,-.014),glass)
    plate(m,"Opaque roof panel",[(-.826,-.65,1.978),(.826,-.65,1.978),
        (.870,.904,1.688),(-.870,.904,1.688)],(0,0,-.048),steel)
    plate(m,"Bed side rear glass",[(-.844,.919,1.672),(.844,.919,1.672),
        (.899,.936,1.335),(-.899,.936,1.335)],(0,-.016,0),glass)
    m.box("Cab rear bulkhead",(0,.935,1.183),(1.78,.056,.269),steel)
    # The long blade parks along the left edge of the windshield.
    spindle = m.disc("Wiper spindle cap",(.897,-1.929,1.399),.032,.028,polymer,segments=20)
    spindle.rotation_euler.x = .434
    trim(m,"Wiper arm heel",(.897,-1.929,1.411),(.898,-1.788,1.491),.018,polymer)
    trim(m,"Wiper arm",(.898,-1.788,1.491),(.873,-1.310,1.711),.011,polymer)
    trim(m,"Wiper blade backbone",(.921,-1.849,1.453),(.835,-.786,1.946),.009,polymer)
    trim(m,"Wiper rubber lip",(.921,-1.846,1.440),(.835,-.783,1.933),.007,v.BLACK)
    trim(m,"Wiper blade coupling",(.873,-1.310,1.711),(.877,-1.310,1.690),.018,polymer)
    m.box("Instrument shelf",(0,-1.53,1.239),(1.77,.52,.139),polymer,.038)
    screen = m.box("Central display",(0,-1.355,1.381),(.475,.047,.259),v.BLACK,.020)
    screen.rotation_euler.x = -.18
    centre_console(m)
    cabin_controls(m, polymer)
    m.box("Tailgate outer skin",(0,2.782,1.139),(1.867,.080,.291),steel,.019)
    m.box("Lower tailgate valance",(0,2.761,.814),(1.887,.106,.245),polymer,.026)
    m.box("Rear bumper",(0,2.726,.60),(1.96,.233,.247),polymer,.049)
    m.box("Rear lamp carrier",(0,2.81,1.285),(1.901,.050,.054),v.BLACK)
    tail = v.material("Tail lamp red diffuser",(.52,.018,.028),.18,.27)
    m.box("Rear lamp full width band",(0,2.840,1.289),(1.853,.018,.026),tail,.008)
    for side in (-1,1):
        m.box("Rear red reflector",(side*.806,2.852,.640),(.217,.020,.041),m.red)
        m.box("Rear indicator lens",(side*.806,2.836,.700),(.217,.035,.034),m.orange,.006)
        m.box("Reversing lens",(side*.484,2.847,.591),(.153,.024,.036),v.HEADLAMP)
    m.box("Rear registration plate",(0,2.847,.595),(.324,.032,.100),v.HEADLAMP,.009)
    bed_hardware(m, bedmat, polymer)
    wheelhouses(m, (cabin_floor,front_structure),front,"Front")
    wheelhouses(m, (bed_pan,),rear,"Rear",(.30,.53,.58))
    drive_support(m,wheel_metal,front,"Front")
    drive_support(m,wheel_metal,rear,"Rear")
    for side in (-1,1):
        m.box("Rear subframe mounting tower",(side*.30,rear,.765),(.10,.12,.43),wheel_metal,.016)
    # Metric planar UVs avoid stretching the isotropic grain into streaks.
    # Bake four repeats/metre; Godot drops transforms on these texture channels.
    processed_meshes=set()
    for obj in bpy.data.objects:
        if obj.type!="MESH" or obj.data in processed_meshes:
            continue
        mesh=obj.data
        active=mesh.uv_layers.active
        # Boolean primitives can leave a stale UV layer ahead of the unwrapped
        # one. Keep the active map and give it a locale-independent export name.
        for name in [layer.name for layer in mesh.uv_layers if layer!=active]:
            mesh.uv_layers.remove(mesh.uv_layers[name])
        active.name="UVMap"
        active.active_render=True
        if steel in mesh.materials[:]:
            world=obj.matrix_world
            for face in mesh.polygons:
                normal=world.to_3x3()@face.normal
                axis=max(range(3),key=lambda index:abs(normal[index]))
                u,w=[index for index in range(3) if index!=axis]
                for loop in face.loop_indices:
                    point=world@mesh.vertices[mesh.loops[loop].vertex_index].co
                    active.uv[loop].vector=(point[u]*4,point[w]*4)
        processed_meshes.add(mesh)
    m.output("teslo_sybertrak")


if __name__ == "__main__":
    build()
