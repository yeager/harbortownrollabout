"""Build the Chevray G-20 and its original airbrush-style side mural."""
from math import cos, pi, radians, sin, tau
from pathlib import Path
import tempfile
import subprocess
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))

from build_reference_vehicles import Vehicle, bpy, v


def panel(model, name, outline, thickness, finish):
    from mathutils import Vector
    points = [Vector(point) for point in outline]
    center = sum(points, Vector()) / len(points)
    rim = [point.lerp(center,.025) for point in points]
    offset = Vector(thickness)
    return v.profile_loft(name,[rim,[point+offset for point in rim]],
                          finish,model.root,unwrap=True)



def mural():
    # Draw the landscape in side elevation. The dark edge blends into the body.
    svg = '''<svg xmlns="http://www.w3.org/2000/svg" width="1600" height="576" viewBox="0 0 1600 576">
    <defs>
      <linearGradient id="sky" x2="0" y2="1" gradientUnits="objectBoundingBox">
        <stop stop-color="#131a35"/><stop offset=".58" stop-color="#793052"/><stop offset="1" stop-color="#eb6956"/>
      </linearGradient>
      <linearGradient id="sun" x2="0" y2="1">
        <stop stop-color="#fff4b1"/><stop offset="1" stop-color="#ff6949"/>
      </linearGradient>
      <radialGradient id="fade">
        <stop offset=".56" stop-color="white"/><stop offset="1" stop-color="black"/>
      </radialGradient>
      <mask id="blend"><ellipse cx="800" cy="288" rx="805" ry="316" fill="url(#fade)"/></mask>
    </defs>
    <rect width="1600" height="576" fill="#171c34"/>
    <g mask="url(#blend)">
    <rect width="1600" height="576" fill="url(#sky)"/>
    <circle cx="970" cy="242" r="141" fill="url(#sun)"/>
    <path d="M828 252h284m-280 25h270m-254 23h235" stroke="#dc6259" stroke-width="7"/>
    <g fill="#ffd7a3"><circle cx="477" cy="119" r="3"/><circle cx="615" cy="86" r="4"/><circle cx="1160" cy="131" r="3"/><path d="m694 136 5 15 15 5-15 5-5 15-5-15-15-5 15-5z"/></g>
    <path fill="#72445c" d="M0 400 320 315 441 332 550 252 624 265 706 335 789 310 899 361 1030 320 1130 341 1250 254 1314 265 1410 330 1600 380V576H0Z"/>
    <path fill="#be625d" d="m290 412 110-60 60-10 90-90 74 13-38 17-28 48-68 17-55 40z M1106 385l144-131 64 11-27 18-21 50-67 15-53 40z"/>
    <path fill="#23465c" d="M0 418 270 382 420 393 618 364 802 401 1030 365 1230 399 1450 376 1600 409V576H0Z"/>
    <path fill="#222742" d="M0 458 250 410 458 440 666 393 795 429 912 410 1204 430 1440 405 1600 463V576H0Z"/>
    <path fill="#3ba0a7" d="M885 403 950 408 847 436 921 458 753 521 638 539 820 457 762 433z"/>
    <path fill="#9ad8cb" d="M879 411 909 412 807 436 869 459 728 511 838 458 783 435z"/>
    <path fill="#151d33" d="M344 475v-87q0-12 9-12t9 12v27h14v-22q0-7 7-7t7 7v31q0 7-8 7h-20v44zm0-35h-19q-9 0-9-9v-22q0-7 7-7t7 7v17h14zm940 4v-75q0-9 8-9t8 9v32h11v-15q0-6 6-6t6 6v22q0 7-6 7h-17v29z"/>
    </g>
    </svg>'''
    with tempfile.TemporaryDirectory() as directory:
        source = Path(directory) / "Canyon.svg"
        target = source.with_suffix(".png")
        source.write_text(svg)
        subprocess.run(["rsvg-convert", str(source), "-o", str(target)], check=True)
        image = bpy.data.images.load(str(target))
        image.pack()
    finish = v.material("Canyon airbrush under clearcoat", (1,1,1), .16, .29)
    nodes = finish.node_tree.nodes
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    finish.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])
    return finish


def radial_tire_mesh(radius):
    """Build the sidewalls and recessed grooves as one closed tire casing."""
    # Axial position, depth below the tread crown, influence of the shoulder sipes.
    shoulder = [(0.113,.105,0),(.116,.073,0),(.115,.046,0),
                (.109,.025,.10),(.100,.013,.72),(.090,.006,1),
                (.077,.002,.90),(.068,.001,.55)]
    crown = [(.061,.002,0),(.057,.009,0),(.050,.009,0),(.046,0,0),
             (.025,0,0),(.020,.008,0),(.013,.008,0),(.009,0,0)]
    profile = shoulder + crown + [(-x,depth,cut) for x,depth,cut in reversed(crown)]
    profile += [(-x,depth,cut) for x,depth,cut in reversed(shoulder)]
    profile += [(-.096,.125,0),(.096,.125,0)]
    pitch_count = 36
    slots = [(0,0),(.37,0),(.47,.007),(.62,.007),(.72,0)]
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
    mesh = bpy.data.meshes.new("Closed radial profile with tread grooves")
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
        face.use_smooth = True
    mesh.materials.append(v.RUBBER)
    return mesh


def sealed_beam(model, side, chrome):
    """H6054-size glass with integral vertical optical ribs and a retaining rim."""
    from math import sqrt
    from build_doctor_suv import cut
    x=side*.743;z=1.040
    surround=model.box("Headlamp bucket",(x,-2.544,1.026),(.358,.095,.284),chrome,.018)
    cut(surround,v.cube("Headlamp surround aperture",(x,-2.544,z),(.246,.20,.198),None,.014))
    pocket=model.box("Sealed beam dark mounting pocket",(x,-2.566,z),(.238,.050,.190),v.BLACK,.012)
    cut(pocket,v.cube("Reflector pocket cavity",(x,-2.596,z),(.207,.09,.150),None,.010))
    rim=model.box("Sealed beam retaining rim",(x,-2.603,z),(.2188,.042,.1608),chrome,.011)
    cut(rim,v.cube("Retaining rim opening",(x,-2.603,z),(.1958,.10,.1378),None,.008))
    optic=bpy.data.materials.get("Prismatic sealed beam glass") or v.material("Prismatic sealed beam glass",(.83,.88,.90),0,.16)
    next(node for node in optic.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value=.24
    width,height=.2008,.1428
    cols,rows=40,8
    vertices=[]
    for back in [False,True]:
        for row in range(rows+1):
            dz=(row/rows*2-1)*height/2
            radius=.010
            edge=width/2 if abs(dz)<=height/2-radius else width/2-radius+sqrt(max(0,radius**2-(abs(dz)-(height/2-radius))**2))
            for col in range(cols+1):
                dx=(col/cols*2-1)*edge
                crown=.003*(1-(dx/(width/2))**2)*(1-(dz/(height/2))**2)
                flute=.0013*(1-cos(tau*dx/.010))
                y=-2.618 if back else -2.624-crown+flute
                vertices.append((x+dx,y,z+dz))
    stride=cols+1;layer=stride*(rows+1);faces=[]
    for row in range(rows):
        for col in range(cols):
            a=row*stride+col
            faces.append((a,a+1,a+stride+1,a+stride))
            faces.append((a+layer,a+stride+layer,a+stride+1+layer,a+1+layer))
    perimeter=list(range(stride))+[r*stride+cols for r in range(1,rows+1)]
    perimeter+=list(range(rows*stride+cols-1,rows*stride-1,-1))+[r*stride for r in range(rows-1,0,-1)]
    for a,b in zip(perimeter,perimeter[1:]+perimeter[:1]):faces.append((a,a+layer,b+layer,b))
    mesh=bpy.data.meshes.new("Closed H6054 optical surface");mesh.from_pydata(vertices,[],faces);mesh.update()
    lens=bpy.data.objects.new("Headlamp lens",mesh);bpy.context.collection.objects.link(lens)
    lens.parent=model.root;mesh.materials.append(optic)
    import bmesh
    bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
    reflector_finish=bpy.data.materials.get("Aluminized sealed beam reflector") or v.material("Aluminized sealed beam reflector",(.72,.77,.81),.94,.16)
    def ring(y,w,h):
        points=[];radius=min(w,h)*.22
        for cx,cz,start in [(w-radius,h-radius,0),(-w+radius,h-radius,pi/2),
                            (-w+radius,-h+radius,pi),(w-radius,-h+radius,3*pi/2)]:
            for i in range(5):
                angle=start+i*pi/8
                points.append((x+cx+radius*cos(angle),y,z+cz+radius*sin(angle)))
        return points
    inside=[]
    for i in range(9):
        t=i/8
        inside.append((-2.610+.053*t,
                       sqrt(.096**2*(1-t)+.013**2*t),
                       sqrt(.066**2*(1-t)+.010**2*t)))
    profiles=inside+[(y+(.003 if i else 0),w+.004,h+.004)
                     for i,(y,w,h) in reversed(list(enumerate(inside)))]
    vertices=[point for args in profiles for point in ring(*args)];count=20;faces=[]
    middle=len(inside)-1
    pairs=[(i,i+1) for i in range(len(profiles)-1) if i!=middle]+[(len(profiles)-1,0)]
    for a,b in pairs:
        for k in range(count):
            nxt=(k+1)%count;faces.append((a*count+k,b*count+k,b*count+nxt,a*count+nxt))
    faces.extend([tuple(range(middle*count,(middle+1)*count)),
                  tuple(range((middle+1)*count,(middle+2)*count))])
    bowl_mesh=bpy.data.meshes.new("Closed thin reflector bowl");bowl_mesh.from_pydata(vertices,[],faces);bowl_mesh.update()
    bowl=bpy.data.objects.new("Sealed beam reflector",bowl_mesh);bpy.context.collection.objects.link(bowl)
    bowl.parent=model.root;bowl_mesh.materials.append(reflector_finish)
    bm=bmesh.new();bm.from_mesh(bowl_mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(bowl_mesh);bm.free()
    for face in bowl_mesh.polygons:face.use_smooth=len(face.vertices)==4
    pin=v.cylinder("Sealed beam filament support",(x,-2.578,z),.003,.040,
                   chrome,axis_x=False,vertices=12,root=model.root)
    pin.rotation_euler.x=pi/2
    model.box("Sealed beam filament",(x,-2.598,z),(.018,.008,.006),v.HEADLAMP,.002)
    for part in [surround,rim,lens,pocket,bowl]:
        for face in part.data.polygons:face.material_index=0
        while len(part.data.materials)>1:part.data.materials.pop(index=1)
        bpy.ops.object.select_all(action="DESELECT");part.select_set(True);bpy.context.view_layer.objects.active=part
        bpy.ops.object.mode_set(mode="EDIT");bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.quads_convert_to_tris(quad_method="BEAUTY",ngon_method="BEAUTY")
        bpy.ops.uv.smart_project(angle_limit=.8,island_margin=.015)
        bpy.ops.object.mode_set(mode="OBJECT")


def headlamp_adjusters(model, chrome):
    """Share the eight retaining screws and their dark slots across two meshes."""
    screw_vertices, screw_faces = [], []
    slot_vertices, slot_faces = [], []
    for side in (-1, 1):
        for dx in (-.140, .140):
            for dz in (-.100, .100):
                x, z = side * .743 + dx, 1.040 + dz
                first = len(screw_vertices)
                for y, radius in ((-2.593, .0065), (-2.600, .006)):
                    screw_vertices.extend((x + radius * cos(tau * i / 12), y,
                                           z + radius * sin(tau * i / 12)) for i in range(12))
                screw_faces.append(tuple(first + i for i in reversed(range(12))))
                for i in range(12):
                    j = (i + 1) % 12
                    screw_faces.append((first + i, first + j, first + 12 + j, first + 12 + i))
                screw_faces.append(tuple(first + 12 + i for i in range(12)))
                first = len(slot_vertices)
                slot_vertices.extend(((x - .0045, -2.601, z - .001),
                                      (x + .0045, -2.601, z - .001),
                                      (x + .0045, -2.601, z + .001),
                                      (x - .0045, -2.601, z + .001)))
                slot_faces.append((first, first + 1, first + 2, first + 3))
    for name, vertices, faces, finish in (
            ("Headlamp retaining screw heads", screw_vertices, screw_faces, chrome),
            ("Headlamp screw slots", slot_vertices, slot_faces, v.BLACK)):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(vertices, [], faces)
        mesh.update()
        part = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(part)
        part.parent = model.root
        mesh.materials.append(finish)


def recessed_grille(model, shell, chrome):
    """Open slatted insert with a duct, recessed core and bolted top tabs."""
    from build_doctor_suv import cut
    from build_camping_models import unwrap_body
    import bmesh
    frame=model.box("Grille frame",(0,-2.580,1.021),(1.13,.098,.30),chrome,.010)
    cut(frame,v.cube("Grille frame opening",(0,-2.580,1.021),
                     (1.047,.24,.237),None,.008))
    cut(shell,v.cube("Body grille recess",(0,-2.60,1.021),
                     (1.100,.50,.286),None,.008))
    duct_finish=v.material("Matte grille duct",(.018,.021,.024),0,.83)
    core_finish=v.material("Dark radiator metal",(.049,.057,.061),.58,.65)
    duct=model.box("Recessed grille duct",(0,-2.460,1.021),(1.084,.210,.270),duct_finish,.010)
    cut(duct,v.cube("Grille duct through opening",(0,-2.460,1.021),
                    (1.023,.30,.213),None,.008))
    model.box("Radiator dark backing",(0,-2.343,1.021),(1.047,.020,.237),duct_finish,.006)
    # One mesh of closed fins keeps the grille detail to one draw surface.
    verts=[];faces=[]
    for index in range(32):
        x=-.483+index*.966/31;start=len(verts)
        verts.extend((x+dx,-2.364+dy,1.021+dz)
                     for dx,dy,dz in [(-.002,-.011,-.0965),(.002,-.011,-.0965),
                                     (.002,.011,-.0965),(-.002,.011,-.0965),
                                     (-.002,-.011,.0965),(.002,-.011,.0965),
                                     (.002,.011,.0965),(-.002,.011,.0965)])
        faces.extend(tuple(start+i for i in face) for face in
                     [(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)])
    mesh=bpy.data.meshes.new("Radiator vertical fins");mesh.from_pydata(verts,[],faces)
    fins=bpy.data.objects.new("Radiator vertical fins",mesh);bpy.context.collection.objects.link(fins)
    fins.parent=model.root;mesh.materials.append(core_finish)
    for x in (-.35,0,.35):
        model.box("Grille slat vertical carrier",(x,-2.585,1.021),(.014,.070,.239),duct_finish,.003)
    for row in range(5):
        model.box("Grille horizontal bar",(0,-2.618,.933+row*.046),(1.066,.026,.015),chrome,.004)
    for x in (-.48,-.16,.16,.48):
        model.box("Grille upper mounting tab",(x,-2.475,1.182),(.045,.14,.026),duct_finish,.004)
        bolt=v.cylinder("Grille retaining screw",(x,-2.632,1.156),.007,.008,
                        chrome,axis_x=False,vertices=8,root=model.root)
        bolt.rotation_euler.x=pi/2
    for x in (-.46,.46):
        model.box("Grille lower mounting tab",(x,-2.475,.860),(.045,.14,.026),duct_finish,.004)
        bolt=v.cylinder("Grille lower retaining screw",(x,-2.632,.887),.007,.008,
                        chrome,axis_x=False,vertices=8,root=model.root)
        bolt.rotation_euler.x=pi/2
    for part in (frame,shell,duct,fins):
        for face in part.data.polygons:face.material_index=0
        while len(part.data.materials)>1:part.data.materials.pop(index=1)
        bm=bmesh.new();bm.from_mesh(part.data)
        bmesh.ops.triangulate(bm,faces=list(bm.faces))
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(part.data);bm.free()
        unwrap_body(part)


def build():
    m = Vehicle("Chevray G-20 Midnight Canyon", (.0086,.0116,.0343))
    chrome = v.material("Polished brightwork", (.68,.72,.78), .88,.22)
    copper = v.material("Copper pinstripe", (.57,.16,.064), .60,.31)
    glass = v.material("Cab glazing", (.19,.28,.34), .04,.15)
    next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .30
    axle, radius = 1.5875, .365
    tire_mesh = radial_tire_mesh(radius)
    lower = [(-2.55,.839,.51,1.14,1.185),(-2.53,.877,.47,1.18,1.228),
             (-2.49,.931,.43,1.215,1.269),(-2.41,.973,.398,1.243,1.300),
             (-2.29,.995,.38,1.262,1.325),(-1.60,1.01,.36,1.30,1.36),
             (-1.30,1.01,.36,1.32,1.36),(.80,1.01,.36,1.32,1.36),
             (2.25,1.01,.37,1.32,1.35),(2.38,1.00,.38,1.319,1.35),
             (2.46,.975,.402,1.309,1.345),(2.50,.936,.43,1.295,1.335)]
    def section(y, x, bottom, shoulder, top):
        return [(x*f,y,z) for f,z in [
            (-.88,bottom),(-.98,bottom+.10),(-1,.58),(-1,shoulder-.03),
            (-.985,shoulder),(-.944,(shoulder+top)*.5),(-.86,top-.009),
            (-.64,top+.010),(0,top+.022),(.64,top+.010),(.86,top-.009),
            (.944,(shoulder+top)*.5),(.985,shoulder),(1,shoulder-.03),
            (1,.58),(.98,bottom+.10),(.88,bottom)]]
    shell = v.profile_loft("Pressed lower body", [section(*s) for s in lower], m.paint, m.root)
    for side in (-1,1):
        for y in (-axle,axle):
            bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.411,depth=.68,
                                               location=(side*1.04,y,radius),rotation=(0,pi/2,0))
            cutter = bpy.context.object
            cut = shell.modifiers.new("Wheel opening","BOOLEAN")
            cut.object = cutter
            bpy.context.view_layer.objects.active = shell
            bpy.ops.object.modifier_apply(modifier=cut.name)
            bpy.data.objects.remove(cutter,do_unlink=True)
            pivot = m.wheel(side,.89,y,radius,.23)
            tire = next(part for part in pivot.children if part.name.startswith("Road tire"))
            blank_mesh = tire.data
            tire.data = tire_mesh
            tire.rotation_euler = (0,0,0)
            tire.name = "Road tire with cut tread"
            bpy.data.meshes.remove(blank_mesh)
    from build_doctor_suv import cut as cut_footwell
    for side in (-1, 1):
        cutter = m.box("Cab footwell cut", (side*.48,-1.28,1.30), (.66,1.10,.82), None)
        cut_footwell(shell, cutter)
        m.box("G-20 footwell liner", (side*.48,-1.28,.905), (.644,1.085,.03), v.DARK, .012)
        for rail in (-.17, .17):
            m.box("Cab seat pedestal rail", (side*.48+rail,-1.06,1.035),
                  (.055,.35,.23), v.BLACK, .012)
    import bmesh
    mesh = bmesh.new()
    mesh.from_mesh(shell.data)
    bmesh.ops.remove_doubles(mesh,verts=list(mesh.verts),dist=.00015)
    bmesh.ops.recalc_face_normals(mesh,faces=list(mesh.faces))
    mesh.to_mesh(shell.data)
    mesh.free()
    while len(shell.data.materials) > 1:
        shell.data.materials.pop(index=1)
    bevel = shell.modifiers.new("Pressed wheel arch lips","BEVEL")
    bevel.width, bevel.segments = .009, 2
    bevel.harden_normals = True
    bpy.ops.object.select_all(action="DESELECT")
    shell.select_set(True)
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.0005)
    bpy.ops.mesh.quads_convert_to_tris(quad_method="BEAUTY",ngon_method="BEAUTY")
    bpy.ops.mesh.dissolve_degenerate(threshold=.00035)
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
    normals = shell.modifiers.new("Panel shading","WEIGHTED_NORMAL")
    normals.keep_sharp = True
    m.box("Chassis", (0,0,.37),(1.41,4.52,.23),v.DARK,.05)
    # The upper cargo section leaves a clear opening around the driver.
    m.box("Cargo conversion shell",(0,.90,1.70),(2.018,3.20,.79),m.paint,.112)
    # Roll the gutters into a shallow crown and taper both ends in plan.
    roof_stations = [(-1.352,.82,2.108),(-1.319,.884,2.151),
                     (-1.260,.932,2.172),(-1.14,.955,2.182),
                     (2.22,.955,2.182),(2.37,.949,2.169),
                     (2.46,.907,2.145),(2.497,.842,2.112)]
    roof_rings = [[(x*width,y,z if z is not None else crown) for x,z in (
        (-.83,2.009),(-.98,2.027),(-1,2.054),(-.974,2.088),
        (-.89,crown-.023),(-.60,crown-.006),(0,None),(.60,crown-.006),
        (.89,crown-.023),(.974,2.088),(1,2.054),(.98,2.027),(.83,2.009)
    )] for y,width,crown in roof_stations]
    v.profile_loft("Rolled roof with shallow crown",roof_rings,m.paint,m.root,unwrap=True)
    finish = mural()
    for side in (-1,1):
        points = [(side*1.012,y,z) for y,z in [(-.59,.81),(2.34,.81),(2.34,1.96),(-.59,1.96)]]
        if side < 0:
            points.reverse()
        mesh = bpy.data.meshes.new("Side airbrush UV")
        mesh.from_pydata(points,[],[(0,1,2,3)])
        uv = mesh.uv_layers.new()
        for loop in mesh.loops:
            _,y,z = points[loop.vertex_index]
            u = (y+.59)/2.93
            uv.uv[loop.index].vector = (u if side > 0 else 1-u,(z-.81)/1.15)
        art = bpy.data.objects.new("Midnight Canyon side mural",mesh)
        bpy.context.collection.objects.link(art)
        art.parent = m.root
        mesh.materials.append(finish)
        for z in (.735,.773):
            m.box("Copper belt pinstripe",(side*1.009,.72,z),(.009,3.38,.009),copper)
        outline = [(side*x,y,z) for x,y,z in [
            (.973,-1.96,1.36),(.899,-1.25,2.033),(.939,-.72,2.033),(.994,-.72,1.36)]]
        panel(m,"Cab side glass",outline,(-side*.012,0,0),glass)
        for a,b in zip(outline[1:],outline[2:]+outline[:1]):
            trim(m,"Window gasket",a,b,.024,v.BLACK)
        trim(m,"Vent window divider", (side*.992,-1.68,1.36),(side*.931,-1.12,2.035),.012,chrome)
        m.box("Door handle",(side*1.025,-.80,1.22),(.046,.18,.044),chrome)
        trim(m,"Mirror stalk",(side*.978,-1.66,1.44),(side*1.11,-1.69,1.56),.028,chrome)
        m.box("Door mirror",(side*1.13,-1.68,1.61),(.21,.105,.148),chrome,.032)
        m.box("Aluminium running board",(side*.99,-.08,.40),(.22,2.03,.074),chrome)
        m.box("Rear lamp bezel",(side*.828,2.506,1.035),(.224,.088,.29),v.BLACK)
        m.box("Tail lamp lens",(side*.828,2.55,1.086),(.176,.028,.163),m.red)
        m.box("Reverse lamp lens",(side*.828,2.55,.974),(.176,.028,.044),v.HEADLAMP)
        m.box("Front indicator lens",(side*.743,-2.553,.846),(.257,.043,.082),m.orange)
        sealed_beam(m,side,chrome)
        m.box("Cab seat cushion",(side*.48,-1.06,1.21),(.49,.46,.12),v.DARK)
        seat = m.box("Cab seat back",(side*.48,-.88,1.49),(.47,.13,.54),v.DARK)
        seat.rotation_euler.x = -.14
        m.box("Cab headrest",(side*.48,-.84,1.79),(.28,.11,.15),v.DARK)
    headlamp_adjusters(m, chrome)
    wind = [(-.964,-1.98,1.354),(.964,-1.98,1.354),(.900,-1.25,2.043),(-.900,-1.25,2.043)]
    panel(m,"Windscreen",wind,(0,.014,0),glass)
    for a,b in zip(wind,wind[1:]+wind[:1]):
        trim(m,"Windscreen rubber seal",a,b,.027,v.BLACK)
    for x in (-.57,.22):
        trim(m,"Wiper arm",(x,-1.99,1.37),(x+.31,-1.81,1.54),.012,v.BLACK)
        trim(m,"Wiper blade",(x+.12,-1.85,1.50),(x+.49,-1.77,1.58),.014,v.BLACK)
    m.box("Dashboard",(0,-1.72,1.37),(1.81,.49,.16),v.DARK)
    m.box("Instrument cluster", (.48, -1.56, 1.493), (.37, .17, .187), v.BLACK)
    x, z = .55, 1.506
    dial = m.disc("G20 speedometer face", (x, -1.470, z), .073, .012, v.DARK, False, 48)
    dial.rotation_euler.x = pi / 2
    for step in range(17):
        angle = radians(-45 + step * 270 / 16)
        length = .012 if step % 4 == 0 else .006
        radius = .066 - length / 2
        tick = m.box("G20 speedometer graduation",
                     (x + radius * cos(angle), -1.464, z + radius * sin(angle)),
                     (length, .006, .0017), v.HEADLAMP, .0003)
        tick.rotation_euler.y = -angle
    pivot = bpy.data.objects.new("G20 speedometer pivot", None)
    bpy.context.collection.objects.link(pivot)
    pivot.parent = m.root
    needle = m.box("G20 speedometer needle",
                   (.026 * cos(radians(-45)), 0, .026 * sin(radians(-45))),
                   (.056, .002, .003), m.orange, .0005, pivot)
    needle.rotation_euler.y = radians(45)
    cap = m.disc("G20 speedometer hub", (0, 0, 0), .008, .008, v.BLACK, False, 16, pivot)
    cap.rotation_euler.x = pi / 2
    pivot.location = (x, -1.456, z)
    fuel = m.disc("G20 fuel gauge", (.411, -1.470, 1.518), .033, .010, v.DARK, False, 32)
    fuel.rotation_euler.x = pi / 2
    m.box("G20 fuel gauge pointer", (.411, -1.462, 1.530), (.002, .002, .022), m.orange, .0005)
    trim(m,"Steering column",(.48,-1.65,1.34),(.48,-1.37,1.48),.032,v.BLACK)
    bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=10,
        location=(.48,-1.37,1.48),major_radius=.167,minor_radius=.017,
        rotation=(pi*115/180,0,0))
    wheel = bpy.context.object
    wheel.name = "Steering wheel rim"
    wheel.parent = m.root
    wheel.data.materials.append(v.BLACK)
    m.box("Steering wheel spoke",(.48,-1.37,1.48),(.34,.024,.038),v.BLACK)
    recessed_grille(m,shell,chrome)
    m.box("Original grille emblem",(0,-2.644,1.022),(.12,.032,.089),copper).rotation_euler.y = pi/4
    for end in (-1,1):
        m.box("Wraparound chrome bumper",(0,end*2.52,.54),(1.965,.27,.198),chrome,.067)
        m.box("Bumper rubber insert",(0,end*2.66,.552),(1.70,.022,.042),v.BLACK)
    for side in (-1,1):
        x = side*.457
        m.box("Rear door glass gasket",(x,2.497,1.68),(.76,.064,.53),v.BLACK,.066)
        m.box("Rear door privacy glass",(x,2.537,1.68),(.694,.024,.466),m.window,.084)
        for z in (.92,1.95):
            m.box("External rear hinge",(side*.89,2.524,z),(.10,.059,.066),chrome)
    m.box("Rear door centre seam",(0,2.509,1.23),(.014,.019,1.34),v.BLACK)
    m.box("Rear door latch",(-.09,2.522,1.295),(.092,.062,.12),chrome)
    for x in (.47,.74):
        trim(m,"Ladder upright",(x,2.60,.72),(x,2.60,2.109),.022,chrome)
        trim(m,"Ladder upper hook",(x,2.60,2.109),(x,2.34,2.109),.022,chrome)
        trim(m,"Ladder bumper mount",(x,2.60,.72),(x,2.48,.72),.022,chrome)
    for rung in range(5):
        z=.86+rung*.254
        trim(m,"Ladder rung",(.47,2.60,z),(.74,2.60,z),.018,chrome)
    m.box("Registration plate",(-.44,2.654,.59),(.362,.022,.108),v.HEADLAMP)
    m.output("chevray_g20")
    return m


def trim(model, name, start, end, radius, finish):
    from mathutils import Vector
    a,b = Vector(start),Vector(end)
    part = v.cylinder(name,(a+b)*.5,radius,(b-a).length,finish,False,12,model.root)
    part.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()


if __name__ == "__main__":
    build()
