"""Generate the editable Volva HT-9 rapid-response SUV and its runtime GLB."""

from math import ceil, cos, pi, sin, sqrt, tau
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (BLUE_LAMP, DARK, METAL, RUBBER, OUT_DIR, SOURCE_DIR, attach, clear_scene,
                            cube, cylinder, export_vehicle, material, mesh_from_rings, profile_loft, text_obj)
from build_track_coupe import grid, tube
from batch_static_glb import batch_static_glb


# 2020 body dimensions in metres. In Blender the nose points along -Y.
WHEELBASE = 2.984
AXLES = (-1.51, -1.51 + WHEELBASE)
TIRE_RADIUS = .379
BODY = [
    (-2.4765, .782, .37, 1.06, 1.113),
    (-2.422, .860, .29, 1.12, 1.162),
    (-2.30, .917, .265, 1.16, 1.195),
    (-2.06, .943, .275, 1.179, 1.211),
    (-1.55, .959, .29, 1.204, 1.235),
    (-1.03, .959, .286, 1.218, 1.243),
    (-.48, .951, .286, 1.220, 1.243),
    (.26, .955, .286, 1.229, 1.25),
    (.86, .962, .285, 1.242, 1.259),
    (1.49, .968, .29, 1.263, 1.278),
    (1.95, .954, .295, 1.258, 1.280),
    (2.27, .927, .31, 1.225, 1.249),
    (2.423, .868, .371, 1.170, 1.212),
    (2.4765, .796, .425, 1.104, 1.145),
]


def body_section(y, width, sill, shoulder, bonnet):
    half = [
        (.82, sill), (.92, sill + .025), (.975, sill + .09),
        (.984, sill + .20), (.988, .68), (.996, .83),
        (1.0, shoulder - .15), (.976, shoulder - .075),
        (.944, shoulder), (.86, shoulder + .48*(bonnet-shoulder)),
        (.72, bonnet-.014), (.50, bonnet-.006), (.25, bonnet-.0015),
    ]
    # Crown the bonnet and return the bumper corners smoothly around the nose.
    nose_blend = max(0.0, 1.0-(y-BODY[0][0])/.20)**2
    def point(fraction, z):
        return (fraction*width, y + .028*fraction*fraction*nose_blend, z)
    section=[Vector((x*width,z)) for x,z in half]
    section=[Vector((-p.x,p.y)) for p in section]+[Vector((0,bonnet))]+list(reversed(section))
    rounded=[]
    for previous,corner,following in zip(section[-1:]+section[:-1],section,section[1:]+section[:1]):
        radius=min(.016,(previous-corner).length/3,(following-corner).length/3)
        entry=corner+(previous-corner).normalized()*radius
        exit=corner+(following-corner).normalized()*radius
        for t in (0.,.5,1.):
            p=(1-t)**2*entry+2*(1-t)*t*corner+t*t*exit
            rounded.append(point(p.x/width,p.y))
    return rounded


def form_wheel_arch_lips(body):
    """Integrate a shallow pressed flare into each existing arch, not an overlay."""
    for vertex in body.data.vertices:
        if abs(vertex.co.x)<.84:
            continue
        distance=min(abs(sqrt((vertex.co.y-axle)**2+(vertex.co.z-TIRE_RADIUS)**2)-.435) for axle in AXLES)
        if distance<.075:
            # Compact smooth falloff keeps the door and the arch continuous.
            strength=.008*(1-(distance/.075)**2)**2
            vertex.co.x+=strength*(1 if vertex.co.x>0 else -1)
    body.data.update()


def rounded_body_rings():
    """Monotone cubic sections preserve measured stations without corner kinks."""
    slopes = [[0.0]*4 for _ in BODY]
    for column in range(1, 5):
        secants = [(b[column]-a[column])/(b[0]-a[0]) for a,b in zip(BODY, BODY[1:])]
        slopes[0][column-1], slopes[-1][column-1] = secants[0], secants[-1]
        for i in range(1, len(BODY)-1):
            left, right = secants[i-1], secants[i]
            if left*right > 0:
                previous = BODY[i][0]-BODY[i-1][0]
                following = BODY[i+1][0]-BODY[i][0]
                a, b = 2*following+previous, following+2*previous
                slopes[i][column-1] = (a+b)/(a/left+b/right)
    rings = []
    for i,(start,end) in enumerate(zip(BODY, BODY[1:])):
        length = end[0]-start[0]
        samples = max(1, ceil(length/.10))
        for step in range(samples):
            t = step/samples
            h00, h10 = 2*t**3-3*t*t+1, t**3-2*t*t+t
            h01, h11 = -2*t**3+3*t*t, t**3-t*t
            values = [h00*start[c]+h10*length*slopes[i][c-1] +
                      h01*end[c]+h11*length*slopes[i+1][c-1] for c in range(1,5)]
            rings.append((start[0]+t*length, *values))
    return rings+[BODY[-1]]


def cut(body, cutter):
    bpy.context.view_layer.objects.active = body
    modifier = body.modifiers.new(cutter.name, "BOOLEAN")
    modifier.operation = "DIFFERENCE"
    modifier.solver = "EXACT"
    modifier.object = cutter
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


def panel(name, rows, finish, root, thickness=.009):
    part = grid(name, rows, finish)
    attach(part, root)
    solid = part.modifiers.new("Panel thickness", "SOLIDIFY")
    solid.thickness = thickness
    solid.offset = 0.0
    return part


def rod(name, points, radius, finish, root, closed=False):
    part = tube(name, points, radius, finish)
    part.data.use_fill_caps = not closed
    part.data.splines[0].use_cyclic_u = closed
    return attach(part, root)


def glass_material():
    glazing = material("Smoked blue glazing", (.065, .135, .17), .12, .17)
    surface = next(node for node in glazing.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    surface.inputs["Alpha"].default_value = .38
    return glazing


def center_word(text):
    limits = [vertex.co.x for vertex in text.data.vertices]
    text.data.transform(Matrix.Translation((-.5 * (min(limits) + max(limits)), 0, 0)))
    return text


def side_decals(body, root, green, orange):
    bpy.context.view_layer.update()
    shell = body.evaluated_get(bpy.context.evaluated_depsgraph_get())

    def project(side, y, z):
        hit, point, normal, _ = shell.ray_cast(Vector((side * 2, y, z)), Vector((-side, 0, 0)))
        return tuple(point + normal * .0045) if hit and abs(point.x) > .84 else None

    for side in (-1, 1):
        for row, (lower, upper) in enumerate(((.63, .825), (.829, 1.029))):
            for column in range(8):
                if (column + row) % 2:
                    continue
                start = -2.10 + column * .52
                vertices, faces, points = [], [], {}
                def emit(y0,y1,z0,z1,depth=0):
                    params=[(y0,z0),(y1,z0),(y1,z1),(y0,z1)]
                    cell=[project(side,*p) for p in params]
                    polygons=[cell] if None not in cell else []
                    if None in cell:
                        # Clip boundary triangles against the real panel opening;
                        # skipping a whole grid cell leaves a staircase at the arch.
                        for triangle in [(0,1,2),(0,2,3)]:
                            clipped=[]
                            for current,following in zip(triangle,triangle[1:]+triangle[:1]):
                                if cell[current] is not None: clipped.append(cell[current])
                                if (cell[current] is None)==(cell[following] is None): continue
                                inside,outside=(current,following) if cell[current] is not None else (following,current)
                                a,b=Vector(params[inside]),Vector(params[outside])
                                hit=cell[inside]
                                for _ in range(14):
                                    middle=(a+b)*.5
                                    sample=project(side,*middle)
                                    if sample is None: b=middle
                                    else: a,hit=middle,sample
                                clipped.append(hit)
                            if len(clipped)>=3: polygons.append(clipped)
                    # Leave the same clear shut gap in the film as in the letters.
                    split=[]
                    for polygon in polygons:
                        if max(v[1] for v in polygon)<=.167 or min(v[1] for v in polygon)>=.173:
                            split.append(polygon)
                            continue
                        for limit,less in [(.167,True),(.173,False)]:
                            clipped=[]
                            for a,b in zip(polygon,polygon[1:]+polygon[:1]):
                                inside_a=a[1]<=limit if less else a[1]>=limit
                                inside_b=b[1]<=limit if less else b[1]>=limit
                                if inside_a: clipped.append(a)
                                if inside_a!=inside_b:
                                    t=(limit-a[1])/(b[1]-a[1])
                                    clipped.append(tuple(Vector(a).lerp(Vector(b),t)))
                            if len(clipped)>=3: split.append(clipped)
                    for polygon in split:
                        for point in polygon:
                            if point not in points:
                                points[point]=len(vertices)
                                vertices.append(point)
                        corners=tuple(points[point] for point in polygon)
                        faces.append(corners if side>0 else corners[::-1])
                for i in range(16):
                    for j in range(48):
                        emit(start+.508*j/48,start+.508*(j+1)/48,
                             lower+(upper-lower)*i/16,lower+(upper-lower)*(i+1)/16)
                if faces:
                    mesh = bpy.data.meshes.new("Projected reflector")
                    mesh.from_pydata(vertices, [], faces)
                    mesh.materials.append(green)
                    part = bpy.data.objects.new("Green reflective checker", mesh)
                    bpy.context.collection.objects.link(part)
                    part.parent = root
                    # Reflective film is a single surface, with no visible sidewall at this scale.
        # The strip and its lettering sit on the door rocker between the wheel arches.
        cube("Orange rocker insert", (side * .921, -.018, .380), (.066, 1.89, .133), orange, .028, root)
        word = center_word(text_obj("Doctor side marking", "AKUTLÄKARE", (side * .95, .04, .506),
                                    .103, green, side, root, flat=True))
        word.rotation_euler.z += pi
        bpy.context.view_layer.update()
        frame, inverse = word.matrix_world.copy(), word.matrix_world.inverted()
        for vertex in word.data.vertices:
            location = frame @ vertex.co
            target = project(side, location.y, location.z)
            if target:
                vertex.co = inverse @ Vector(target)
        # Printed letters stop at the physical shut joint between the two doors.
        bm=bmesh.new();bm.from_mesh(word.data)
        normal=frame.to_3x3().transposed()@Vector((0,1,0))
        for cut_y in (.167,.173):
            bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                                  dist=1e-8,plane_co=inverse@Vector((0,cut_y,0)),plane_no=normal)
        remove=[f for f in bm.faces if .167-1e-7<(frame@f.calc_center_median()).y<.173+1e-7]
        bmesh.ops.delete(bm,geom=remove,context='FACES')
        bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
        bm.to_mesh(word.data);bm.free()



def build_side_panel_joints(body, root, bezel):
    """Surface-following shadow joints; the four doors remain static panels."""
    bpy.context.view_layer.update()
    shell = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())

    def joint(name, side, outline, closed=False):
        if not closed and len(outline) > 2:
            # Round the stamped corner transitions before projecting onto the skin.
            smooth = [outline[0]]
            for previous, corner, following in zip(outline, outline[1:], outline[2:]):
                before, centre, after = Vector(previous), Vector(corner), Vector(following)
                radius = min(.025, (before-centre).length/3, (after-centre).length/3)
                entry = centre+(before-centre).normalized()*radius
                exit = centre+(after-centre).normalized()*radius
                for step in range(5):
                    t = step/4
                    smooth.append(tuple((1-t)**2*entry+2*(1-t)*t*centre+t*t*exit))
            outline = smooth+[outline[-1]]
        path = []
        pairs = list(zip(outline, outline[1:] + outline[:1] if closed else outline[1:]))
        for start, end in pairs:
            distance = (Vector(end)-Vector(start)).length
            count = max(1, ceil(distance/.025))
            for i in range(count):
                y,z = Vector(start).lerp(Vector(end), i/count)
                point, normal, _, _ = shell.ray_cast(Vector((side*2,y,z)), Vector((-side,0,0)))
                if point is None or abs(point.x) < .84:
                    raise ValueError(f"Door joint misses side skin: {name}, {y}, {z}")
                # Clear the safety film while remaining within the contact tolerance.
                path.append(tuple(point + normal*.0034))
        if not closed:
            y,z = outline[-1]
            point, normal, _, _ = shell.ray_cast(Vector((side*2,y,z)), Vector((-side,0,0)))
            if point is None:
                raise ValueError(f"Door joint endpoint misses side skin: {name}")
            path.append(tuple(point + normal*.0034))
        seam = rod(name, path, .0016, bezel, root, closed=closed)
        seam.data.bevel_resolution = 1

    for side in (-1,1):
        joint("Front door outer shut joint", side, [
            (-1.12,1.207),(-1.105,1.07),(-1.09,.94),(-1.00,.77),
            (-.97,.59),(-.935,.49),(-.91,.46),(-.86,.452),(.17,.452)])
        joint("Shared B pillar door joint", side, [(.17,1.235),(.17,.452)])
        joint("Rear door outer shut joint", side, [
            (1.20,1.247),(1.18,1.08),(1.105,.94),(.965,.79),
            (.94,.67),(.94,.54),(.923,.485),(.895,.46),(.85,.452),(.17,.452)])
    # The fuel flap sits on the right rear quarter, clear of the wheel opening.
    centre_y, centre_z = 1.90,1.11
    outline = []
    for cy,cz,start in [(.082,.045,0),(-.082,.045,90),(-.082,-.045,180),(.082,-.045,270)]:
        for angle in range(start,start+91,15):
            a = angle*pi/180
            outline.append((centre_y+cy+.018*cos(a),centre_z+cz+.018*sin(a)))
    joint("Fuel flap perimeter shadow joint", 1, outline, closed=True)


def build_tail_lamps(body, root, deep_red, red, white):
    bpy.context.view_layer.update()
    shell = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())

    def skin(x,z):
        point, normal, _, _ = shell.ray_cast(Vector((x,3,z)), Vector((0,-1,0)))
        if point is None:
            raise ValueError(f"Tail lamp misses body at {x}, {z}")
        return point, normal

    def closed_mesh(name, verts, faces, finish):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.delete(bm, geom=[edge for edge in bm.edges if not edge.link_faces], context="EDGES")
        bmesh.ops.delete(bm, geom=[vertex for vertex in bm.verts if not vertex.link_edges], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(finish)
        part = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(part)
        attach(part, root)
        return part

    def patch(name, outline, finish, front=.010, back=-.012, rings=8):
        # A triangular fan follows the curved corner without a non-planar n-gon.
        edge = []
        for a,b in zip(outline,outline[1:]+outline[:1]):
            steps = max(1,ceil((Vector(a)-Vector(b)).length/.045))
            edge.extend([Vector(a).lerp(Vector(b),i/steps) for i in range(steps)])
        cx = sum(p.x for p in edge)/len(edge)
        cz = sum(p.y for p in edge)/len(edge)
        n = len(edge)
        centre = Vector((cx,cz))
        samples = [skin(cx,cz)]
        for ring in range(1,rings+1):
            samples.extend([skin(p.x,p.y) for p in
                            [centre.lerp(v,ring/rings) for v in edge]])
        layer = len(samples)
        verts = [point+normal*depth for depth in (front,back) for point,normal in samples]
        front_faces = [(0,1+i,1+(i+1)%n) for i in range(n)]
        for ring in range(rings-1):
            a,b = 1+ring*n,1+(ring+1)*n
            for i in range(n):
                j = (i+1)%n
                front_faces.extend([(a+i,b+i,b+j),(a+i,b+j,a+j)])
        faces = front_faces+[tuple(layer+v for v in reversed(face)) for face in front_faces]
        edge_start = 1+(rings-1)*n
        faces += [(edge_start+i,layer+edge_start+i,layer+edge_start+(i+1)%n,
                   edge_start+(i+1)%n) for i in range(n)]
        return closed_mesh(name,verts,faces,finish)

    def ribbon(name, path, half_width, front, back, finish):
        verts = []
        for i,(point,normal) in enumerate(path):
            before, after = path[max(0,i-1)][0], path[min(len(path)-1,i+1)][0]
            across = (after-before).normalized().cross(normal).normalized()*half_width
            verts.extend([point-across+normal*front,point+across+normal*front,
                          point+across+normal*back,point-across+normal*back])
        faces = [(3,2,1,0)]
        for i in range(len(path)-1):
            faces.extend([(4*i+j,4*i+(j+1)%4,4*(i+1)+(j+1)%4,4*(i+1)+j)
                          for j in range(4)])
        faces.append(tuple(range(len(verts)-4,len(verts))))
        return closed_mesh(name,verts,faces,finish)

    for side in (-1,1):
        outline = [(side*x,z) for x,z in [(.695,1.137),(.771,1.181),
                   (.846,1.148),(.864,1.012),(.839,.903),(.718,.903),(.700,.941)]]
        patch("Tail lamp contoured lower housing",outline,deep_red)
        patch("Tail lamp lower red optical field",[(side*x,z) for x,z in
              [(.796,.932),(.838,.936),(.841,1.023),(.797,1.027)]],red,.015,.009)
        patch("Tail lamp clear reverse strip",[(side*x,z) for x,z in
              [(.792,1.052),(.842,1.052),(.840,1.068),(.792,1.068)]],white,.016,.009,rings=1)
        path = []
        bottom, top = Vector((side*.818,2.224,1.286)), Vector((side*.733,1.926,1.681))
        tangent = (top-bottom).normalized()
        normal = Vector((side*.60,.80,0))
        normal = (normal-tangent*normal.dot(tangent)).normalized()
        for t in (.96,.70,.35,.04):
            path.append((bottom.lerp(top,t)+normal*.030,normal))
        # Bridge the waist gasket outside the corner. A rearward ray above this
        # point hits the horizontal shoulder and pulls the strip into the rear deck.
        path.append((Vector((side*.837,2.273,1.282)),Vector((side*.6,.8,0))))
        lower = [(.835,1.225),(.825,1.185),(.758,1.130),(.739,1.080),
                 (.738,.960),(.739,.923),(.767,.906)]
        for a,b in zip(lower,lower[1:]+lower[-1:]):
            steps = max(1,ceil((Vector(a)-Vector(b)).length/.025))
            for i in range(steps):
                x,z = Vector(a).lerp(Vector(b),i/steps)
                point, normal = skin(side*x,z)
                path.append((point+normal*.004,normal))
        ribbon("Tail lamp flat pillar lens surround",path,.027,.010,-.013,deep_red)
        light_path = list(path)
        for end,other in [(0,1),(-1,-2)]:
            point,normal = path[end]
            light_path[end] = (point+(path[other][0]-point).normalized()*.004,normal)
        ribbon("Tail lamp flat red light guide",light_path,.010,.016,.008,red)


def build_rear(body, root, yellow, orange, red, white, bezel, alloy):
    # A shallow spoiler caps the steep rear window. The dark lower edge hides the washer.
    spoiler = cube("Rear roof spoiler", (0, 1.994, 1.719), (1.51, .352, .081), yellow, .038, root)
    spoiler.rotation_euler.x = -.105
    cube("Spoiler dark underside", (0, 2.107, 1.679), (1.38, .20, .032), bezel, .014, root)
    cube("High mounted stop lens", (0, 2.209, 1.688), (.643, .032, .022), red, .009, root)
    pivot = cylinder("Rear wiper spindle", (-.164, 2.249, 1.326), .032, .040, bezel,
                     False, 24, root)
    pivot.rotation_euler.x = pi / 2
    rod("Rear wiper arm", [(-.164, 2.272, 1.329), (-.092, 2.262, 1.361),
        (.166, 2.250, 1.374)], .014, bezel, root)
    rod("Rear wiper blade", [(-.004, 2.236, 1.365), (.194, 2.228, 1.377),
        (.406, 2.207, 1.389)], .010, DARK, root)
    rod("Tailgate panel shut line", [(-.717, 2.481, 1.117), (-.705, 2.481, .831),
        (-.675, 2.481, .656), (-.586, 2.481, .622), (.586, 2.481, .622),
        (.675, 2.481, .656), (.705, 2.481, .831), (.717, 2.481, 1.117)], .0048, bezel, root)
    cube("Tailgate inset handle", (0, 2.491, .916), (.235, .025, .049), bezel, .010, root)
    cube("Tailgate rear camera window", (-.107, 2.505, .905), (.038, .014, .031),
         DARK, .005, root)
    title = center_word(text_obj("Volva tailgate badge", "V O L V A", (0, 2.480, 1.004),
                                 .058, alloy, root=root, flat=True))
    title.rotation_euler = (pi / 2, 0, pi)
    cube("Moulded dark rear valance", (0, 2.43, .438), (1.63, .155, .201), bezel, .052, root)
    rod("Rear bumper satin load edge", [(-.685, 2.473, .606), (-.53, 2.504, .583),
        (.53, 2.504, .583), (.685, 2.473, .606)], .006, alloy, root)
    deep_red = material("Dark red rear optical housing", (.235, .006, .012), .04, .23)
    build_tail_lamps(body, root, deep_red, red, white)
    for side in (-1, 1):
        s = float(side)
        reflector = cube("Rear bumper red reflector", (s * .623, 2.504, .529),
                         (.222, .024, .036), red, .010, root)
        reflector.rotation_euler.z = -s * .13
        trim = cube("Metal rear outlet bezel", (s * .637, 2.501, .399), (.240, .065, .087),
                    alloy, .023, root)
        cut(trim, cube("Rear outlet opening", (s * .637, 2.519, .399), (.195, .116, .053),
                       None, .014))
        cube("Exhaust dark inner wall", (s * .637, 2.472, .400), (.208, .018, .059),
             DARK, .010, root)
        rod("Orange rear corner marking", [(s * .43, 2.511, .510), (s * .71, 2.501, .512),
            (s * .81, 2.462, .546)], .012, orange, root)
    for x in (-.68, -.32, .32, .68):
        sensor = cylinder("Rear proximity sensor", (x, 2.480, .664), .015, .012, yellow, False, 20, root)
        sensor.rotation_euler.x = pi / 2


def build_headlamps(body, root, bezel, alloy, white):
    # Cross-sections follow the nose into the wing; the outboard lens tapers
    # upward instead of being a rotated rectangular block on the bumper.
    sections = [(.505, -2.482, 1.008, 1.145),
                (.625, -2.473, 1.013, 1.155),
                (.755, -2.477, 1.035, 1.169),
                (.847, -2.435, 1.064, 1.179),
                (.910, -2.272, 1.125, 1.177)]

    def volume(name, side, front_offset, depth, finish, inset=0):
        verts = []
        for x, y, low, high in sections:
            front_y = -2.65 if finish is None else y+front_offset
            verts.extend([(side*x, front_y, low+inset),
                          (side*x, front_y, high-inset),
                          (side*x, y+depth, high-inset),
                          (side*x, y+depth, low+inset)])
        faces = [(3, 2, 1, 0)]
        for i in range(len(sections)-1):
            for j in range(4):
                faces.append((4*i+j, 4*i+(j+1)%4,
                              4*(i+1)+(j+1)%4, 4*(i+1)+j))
        faces.append(tuple(range(len(verts)-4, len(verts))))
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        bm = bmesh.new(); bm.from_mesh(mesh)
        bmesh.ops.delete(bm, geom=[edge for edge in bm.edges if not edge.link_faces], context="EDGES")
        bmesh.ops.delete(bm, geom=[vertex for vertex in bm.verts if not vertex.link_edges], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh); bm.free()
        part = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(part)
        if finish: mesh.materials.append(finish)
        return attach(part, root)

    lens = material("Clear headlamp polycarbonate", (.65, .78, .88), .0, .13)
    surface = next(n for n in lens.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    surface.inputs["Alpha"].default_value = .14
    for side in (-1, 1):
        cut(body, volume("Headlamp body recess", side, -.015, .115, None))
        housing = volume("Swept headlamp optical housing", side, .006, .100, bezel, .003)
        bevel = housing.modifiers.new("Moulded lamp edge", "BEVEL")
        bevel.width = .003; bevel.segments = 2
        housing.modifiers.new("Optical housing normals", "WEIGHTED_NORMAL")
        volume("Clear curved headlamp lens", side, -.004, -.001, lens, .009)
        # A horizontal blade and a short downward branch form the daytime guide.
        guide = [(side*x, y-.011, high-.041) for x,y,low,high in sections]
        rod("Swept headlamp daytime blade", guide, .008, white, root)
        rod("Headlamp daytime downward branch",
            [(side*.755, -2.488, 1.128), (side*.755, -2.488, 1.057)],
            .007, white, root)
        for x,y,low,high in sections[1:4]:
            # Separate reflector chamber and bright optical centre below the blade.
            optic = cube("Headlamp lower reflector chamber", (side*x, y-.001, low+.028),
                         (.060, .018, .035), alloy, .010, root)
            optic.rotation_euler.z = side*(.12 if x < .7 else .48)
            centre = cube("Headlamp LED optical centre", (side*x, y-.012, low+.028),
                          (.030, .006, .018), white, .005, root)
            centre.rotation_euler.z = optic.rotation_euler.z


def build_bumper_intakes(body, root, bezel, alloy, white):
    """Recessed air ducts with wall thickness, backing and separate louvres."""
    bpy.context.view_layer.update()
    # Keep an independent snapshot: applying each cut replaces the body mesh.
    shell = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())

    def skin_y(x, z):
        point, _, _, _ = shell.ray_cast(Vector((x, -3, z)), Vector((0, 1, 0)))
        if point is None:
            raise ValueError(f"Bumper opening misses body at {x}, {z}")
        return point.y

    shapes = [("Central lower intake", [(-.555, .625), (.555, .625),
                                        (.495, .440), (-.495, .440)])]
    for side in (-1, 1):
        shapes.append((f"Corner air duct {side}",
                       [(side*.550, .711), (side*.782, .700),
                        (side*.835, .484), (side*.610, .480)]))
    # Sample the uncut bumper, so each lip follows the real curved skin.
    surfaces = [[skin_y(x,z) for x,z in boundary] for _,boundary in shapes]

    def make_mesh(name, verts, faces, finish):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.delete(bm, geom=[edge for edge in bm.edges if not edge.link_faces], context="EDGES")
        bmesh.ops.delete(bm, geom=[vertex for vertex in bm.verts if not vertex.link_edges], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        part = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(part)
        if finish:
            mesh.materials.append(finish)
        return attach(part, root)

    for (name, boundary), front in zip(shapes, surfaces):
        n = len(boundary)
        verts = [(x,y-.07,z) for (x,z),y in zip(boundary,front)]
        verts += [(x,y+.12,z) for (x,z),y in zip(boundary,front)]
        walls = [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
        cutter = make_mesh(name+" cutter", verts,
                           [tuple(range(n-1,-1,-1)),tuple(range(n,2*n))]+walls, None)
        cut(body, cutter)
        # A cup, rather than a solid block: open mouth and an inset dark back wall.
        centre_x = sum(x for x,z in boundary)/n
        centre_z = sum(z for x,z in boundary)/n
        # A true perpendicular inset keeps the thick cup walls inside the cutout.
        orientation=1 if sum(a[0]*b[1]-b[0]*a[1] for a,b in zip(boundary,boundary[1:]+boundary[:1]))>0 else -1
        inner=[]
        for previous,point,following in zip(boundary[-1:]+boundary[:-1],boundary,boundary[1:]+boundary[:1]):
            previous,point,following=Vector(previous),Vector(point),Vector(following)
            before=(point-previous).normalized();after=(following-point).normalized()
            normal=orientation*Vector((-before.y,before.x))
            bisector=(normal+orientation*Vector((-after.y,after.x))).normalized()
            inner.append(tuple(point+bisector*(.006/bisector.dot(normal))))
        verts = [(x,y-.002,z) for (x,z),y in zip(inner,front)]
        verts += [(x,y+.084,z) for (x,z),y in zip(inner,front)]
        cup = make_mesh(name+" moulded inner walls", verts,
                        walls+[tuple(range(n,2*n))], DARK)
        solid = cup.modifiers.new("Duct wall thickness", "SOLIDIFY")
        solid.thickness = .004
        solid.offset = 0
        rod(name+" mouth seal", [(x,y-.006,z) for (x,z),y in zip(boundary,front)],
            .0055, bezel, root, closed=True)
        bottom, top = min(z for x,z in boundary), max(z for x,z in boundary)
        for row in range(4):
            z = bottom + .036 + row*(top-bottom-.07)/3
            cuts = []
            for (x0,z0),(x1,z1) in zip(inner,inner[1:]+inner[:1]):
                if min(z0,z1) <= z < max(z0,z1):
                    cuts.append(x0+(x1-x0)*(z-z0)/(z1-z0))
            left, right = min(cuts)+.001, max(cuts)-.001
            x = (left+right)/2
            cube(name+" horizontal louvre", (x,skin_y(x,z)+.024,z),
                 (right-left,.039,.010), bezel,.003,root)
        if name.startswith("Corner"):
            x = sum(x for x,z in boundary)/n
            z = bottom+.027
            cube(name+" lower lamp bezel", (x,skin_y(x,z)+.011,z),
                 (.156,.022,.031),alloy,.007,root)
            cube(name+" lower lamp lens", (x,skin_y(x,z)-.003,z),
                 (.138,.008,.017),white,.005,root)


def build_front_fittings(body, root, yellow, bezel):
    # Fit the small fittings to the finished skin, then drill their concealed seats.
    bpy.context.view_layer.objects.active=body
    for modifier in list(body.modifiers):
        bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.context.view_layer.update()
    shell = BVHTree.FromObject(body, bpy.context.evaluated_depsgraph_get())

    def on_skin(origin, direction, offset=.0008):
        point, normal, _, _ = shell.ray_cast(Vector(origin), Vector(direction))
        if point is None:
            raise ValueError(f"Front fitting misses body: {origin}")
        return point+normal*offset, normal

    # Fine shadow joints, projected onto the crowned bonnet rather than floating
    # straight lines above it. The bonnet remains a static closed panel.
    nose = []
    for i in range(25):
        x = -.75 + 1.5*i/24
        y = -2.35 + .035*(x/.75)**2
        nose.append(tuple(on_skin((x,y,2), (0,0,-1))[0]))
    rod("Bonnet front shut joint", nose, .0016, bezel, root)
    for side in (-1, 1):
        points = []
        for i in range(17):
            t = i/16
            x, y = side*(.75+.055*t), -2.315+1.115*t
            points.append(tuple(on_skin((x,y,2), (0,0,-1))[0]))
        rod("Bonnet wing shut joint", points, .0016, bezel, root)

        # A painted washer lid with a narrow perimeter gasket.
        outline = [(-.039,-.021),(.039,-.021),(.048,-.012),(.048,.012),
                   (.039,.021),(-.039,.021),(-.048,.012),(-.048,-.012)]
        rim, face = [], []
        for dx,dz in outline:
            point, normal = on_skin((side*.699+dx,-3,.902+dz), (0,1,0))
            rim.append(tuple(point))
            face.append(tuple(point+normal*.0022))
        rod("Headlamp washer lid gasket", rim, .0015, bezel, root, closed=True)
        mesh = bpy.data.meshes.new("Washer lid stamped face")
        mesh.from_pydata(face, [], [tuple(range(len(face)))])
        mesh.materials.append(yellow)
        lid = bpy.data.objects.new("Painted headlamp washer lid", mesh)
        bpy.context.collection.objects.link(lid)
        attach(lid, root)
        solid = lid.modifiers.new("Washer lid thickness", "SOLIDIFY")
        solid.thickness = .003
        solid.offset = 0

        for x,z in [(side*.455,.718), (side*.873,.762)]:
            point, normal = on_skin((x,-3,z), (0,1,0), 0)
            bpy.ops.mesh.primitive_cylinder_add(vertices=32,radius=.0155,depth=.03,
                                                location=point-normal*.010)
            pocket=bpy.context.object
            pocket.name="Parking sensor recessed seat"
            pocket.rotation_euler=normal.to_track_quat('Z','Y').to_euler()
            cut(body,pocket)
            for name,radius,depth,offset,finish in [
                ("Front parking sensor seal",.014,.004,.0005,bezel),
                ("Painted front parking sensor",.0105,.004,.0035,yellow)]:
                cap = cylinder(name, point+normal*offset, radius, depth,
                               finish, False, 24, root)
                cap.rotation_euler = normal.to_track_quat('Z','Y').to_euler()

    blue = material("Blue grille warning optics unlit", (.025,.13,.32), .08,.19)
    for side in (-1, 1):
        for z in (.889,.990):
            x = side*.255
            cube("Grille warning module fixing plate", (x,-2.4625,z),
                 (.124,.075,.025),bezel,.005,root)
            cube("Grille warning module housing", (x,-2.506,z),
                 (.112,.028,.034),bezel,.008,root)
            for step in (-1,0,1):
                cube("Grille warning module optical cell", (x+step*.031,-2.521,z),
                     (.023,.008,.019),blue,.005,root)

def build_side_glazing(root, bottom, top, glass, bezel):
    privacy=material("Rear privacy safety glass",(.032,.060,.074),.06,.20)
    next(n for n in privacy.node_tree.nodes if n.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.68

    def inset_polygon(points,distance):
        result=[]
        for previous,point,following in zip(points[-1:]+points[:-1],points,points[1:]+points[:1]):
            previous,point,following=Vector(previous),Vector(point),Vector(following)
            before=(point-previous).normalized();after=(following-point).normalized()
            n1=Vector((-before.y,before.x));n2=Vector((-after.y,after.x))
            bisector=(n1+n2).normalized()
            result.append(point+bisector*(distance/bisector.dot(n1)))
        rounded=[]
        for previous,point,following in zip(result[-1:]+result[:-1],result,result[1:]+result[:1]):
            radius=min(.028,(previous-point).length/3,(following-point).length/3)
            entry=point+(previous-point).normalized()*radius
            exit=point+(following-point).normalized()*radius
            for i in range(5):
                t=i/4
                rounded.append((1-t)**2*entry+2*(1-t)*t*point+t*t*exit)
        dense=[]
        for start,end in zip(rounded,rounded[1:]+rounded[:1]):
            count=max(1,ceil((end-start).length/.075))
            dense.extend(start.lerp(end,i/count) for i in range(count))
        return dense

    for side in (-1,1):
        for name,indices,finish in [("Front door curved safety glass",(0,1,2),glass),
                                    ("Rear door privacy glass",(2,3),privacy),
                                    ("Fixed rear quarter privacy glass",(3,4),privacy)]:
            lower=[Vector(bottom[i]) for i in indices]
            upper=[Vector(top[i])-Vector((0,0,.009)) for i in indices]
            # Give the stamped B/C/D pillars real width and keep the rubber lips clear.
            if indices[0] in (2,3):
                lower[0].y+=.023;upper[0].y+=.023
            if indices[-1] in (2,3,4):
                lower[-1].y-=.023;upper[-1].y-=.023
            outline=[(p.y,p.z) for p in lower+list(reversed(upper))]
            boundary=inset_polygon(outline,.025)

            def row(points,u):
                station=min(len(points)-2,int(u*(len(points)-1)))
                weight=u*(len(points)-1)-station
                return points[station].lerp(points[station+1],weight), (points[station+1]-points[station])*(len(points)-1)

            def surface(y,z):
                u=min(1.,max(0.,(y-lower[0].y)/(lower[-1].y-lower[0].y)))
                v=min(1.,max(0.,(z-lower[0].z)/(upper[-1].z-lower[0].z)))
                for _ in range(20):
                    low,dl=row(lower,u);high,dh=row(upper,u)
                    point=low.lerp(high,v);du=dl.lerp(dh,v);dv=high-low
                    dy,dz=point.y-y,point.z-z
                    if abs(dy)+abs(dz)<1e-8: break
                    determinant=du.y*dv.z-du.z*dv.y
                    if abs(determinant)<1e-9: raise ValueError("Degenerate side glazing surface")
                    u=min(1.,max(0.,u-(dy*dv.z-dz*dv.y)/determinant))
                    v=min(1.,max(0.,v-(du.y*dz-du.z*dy)/determinant))
                point=row(lower,u)[0].lerp(row(upper,u)[0],v)
                if abs(point.y-y)+abs(point.z-z)>.00001: raise ValueError("Side glazing projection failed")
                return (side*(point.x+.004*sin(pi*u)*sin(pi*v)),y,z)

            centre=sum(boundary,Vector((0,0)))/len(boundary)
            vertices=[surface(*centre)]
            for radius in (.25,.5,.75,1.):
                vertices.extend(surface(*(centre.lerp(point,radius))) for point in boundary)
            count=len(boundary)
            faces=[(0,1+i,1+(i+1)%count) for i in range(count)]
            for ring in range(3):
                inner,outer=1+ring*count,1+(ring+1)*count
                faces.extend((inner+i,outer+i,outer+(i+1)%count,inner+(i+1)%count) for i in range(count))
            if side<0: faces=[face[::-1] for face in faces]
            mesh=bpy.data.meshes.new(name);mesh.from_pydata(vertices,[],faces);mesh.materials.append(finish)
            part=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(part);part.parent=root
            for face in mesh.polygons: face.use_smooth=True
            solid=part.modifiers.new("Laminated glazing thickness","SOLIDIFY");solid.thickness=.006;solid.offset=-1
            # Seat the outer rubber lip in front of the laminate's back face.
            lip=[Vector(surface(*point))+Vector((side*.0045,0,0)) for point in boundary]
            channel=rod("Moulded side window rubber channel",lip,.008,RUBBER,root,closed=True)
            channel.data.bevel_resolution=1




def build_cabin_roof(root, finish):
    """A thin, crowned roof skin with smooth longitudinal station transitions."""
    stations=[(-.605,.747,1.683,1.694),(-.40,.79,1.730,1.748),
              (.15,.803,1.745,1.776),(1.31,.783,1.730,1.757),
              (1.94,.741,1.673,1.694)]
    slopes=[]
    for i,station in enumerate(stations):
        previous,following=stations[max(0,i-1)],stations[min(len(stations)-1,i+1)]
        slopes.append([(following[c]-previous[c])/(following[0]-previous[0]) for c in (1,2,3)])
    rings=[]
    for i,(a,b) in enumerate(zip(stations,stations[1:])):
        steps=max(2,ceil((b[0]-a[0])/.075))
        for step in range(steps):
            t=step/steps;length=b[0]-a[0]
            values=[(2*t**3-3*t*t+1)*a[c]+(t**3-2*t*t+t)*length*slopes[i][c-1]
                    +(-2*t**3+3*t*t)*b[c]+(t**3-t*t)*length*slopes[i+1][c-1]
                    for c in (1,2,3)]
            rings.append((a[0]+length*t,*values))
    rings.append(stations[-1])
    def section(y,width,low,eave,peak):
        front=max(0.,1-(y-stations[0][0])/.205)
        rear=max(0.,1-(stations[-1][0]-y)/.63)
        upper=[(width*u,y+.052*(rear-front)*(1-u*u),eave+(peak-eave)*(1-u*u))
               for u in [i/8 for i in range(-8,9)]]
        return upper+[(x,y,z-.018) for x,y,z in reversed(upper)]
    def height(x,y):
        y=min(rings[-1][0],max(rings[0][0],y))
        index=next((i for i in range(len(rings)-1) if rings[i+1][0]>=y),len(rings)-2)
        a,b=rings[index],rings[index+1]
        weight=(y-a[0])/(b[0]-a[0])
        width,eave,peak=[a[c]+(b[c]-a[c])*weight for c in (1,2,3)]
        fraction=min(1.,abs(x)/width)
        return eave+(peak-eave)*(1-fraction*fraction)
    mesh_rings=[(y,width,eave-.018,eave,peak) for y,width,eave,peak in rings]
    roof=mesh_from_rings("Painted steel roof",mesh_rings,finish,root,bevel=.003,section=section)
    # Close each curved end with planar vertical strips, rather than a non-planar n-gon.
    bm=bmesh.new();bm.from_mesh(roof.data);bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[face for face in bm.faces if len(face.verts)>4],context="FACES_ONLY")
    for offset in (0,(len(mesh_rings)-1)*34):
        for i in range(16):
            bm.faces.new([bm.verts[offset+j] for j in (i,i+1,32-i,33-i)])
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(roof.data);bm.free()
    return roof,height


def build_formed_pillars(root,bottom,top,finish,roof_height):
    """Shallow stamped profiles instead of circular rods around the glazing."""
    for side in (-1,1):
        for index,width in [(0,.060),(2,.072),(3,.068),(4,.090)]:
            a,b=Vector(bottom[index]),Vector(top[index])
            tangent=(b-a).normalized()
            across=Vector((0,-tangent.z,tangent.y)).normalized()
            vertices=[]
            profile=[(-.018,-.40),(-.012,-.5),(.007,-.5),(.016,-.40),
                     (.016,.40),(.007,.5),(-.012,.5),(-.018,.40)]
            for i in range(13):
                t=i/12
                centre=a.lerp(b,t)
                centre.x+=.004*sin(pi*t)
                centre+=tangent*((t-.5)*.012)
                for depth,fraction in profile:
                    point=centre+Vector((depth,0,0))+across*(width*fraction)
                    point.z=min(point.z,roof_height(point.x,point.y)+.001)
                    vertices.append((side*point.x,point.y,point.z))
            count=len(profile)
            faces=[tuple(range(count-1,-1,-1)),tuple(range(12*count,13*count))]
            for row in range(12):
                faces.extend((row*count+j,row*count+(j+1)%count,
                              (row+1)*count+(j+1)%count,(row+1)*count+j) for j in range(count))
            mesh=bpy.data.meshes.new("Stamped cabin pillar")
            mesh.from_pydata(vertices,[],faces)
            bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
            bm.to_mesh(mesh);bm.free();mesh.materials.append(finish)
            part=bpy.data.objects.new("Formed cabin pillar",mesh)
            bpy.context.collection.objects.link(part);attach(part,root)
            for face in mesh.polygons: face.use_smooth=True


def build_wheels(root, bezel, alloy):
    """20-inch hollow rims, paired spokes and 275/45-scale tire sections."""
    steel = material("Satin brake steel", (.24,.255,.27), .78,.40)
    cast = material("Rough cast brake caliper", (.085,.095,.105), .35,.66)
    liner = material("Matte wheelhouse liner", (.022,.026,.030), .0,.88)

    def revolve(name, profile, finish, pivot, side, segments=64):
        vertices, faces = [], []
        for x,radius in profile:
            vertices.extend((side*x,radius*cos(tau*i/segments),radius*sin(tau*i/segments))
                            for i in range(segments))
        for ring in range(len(profile)):
            following = (ring+1)%len(profile)
            for i in range(segments):
                j = (i+1)%segments
                faces.append((ring*segments+i,ring*segments+j,following*segments+j,following*segments+i))
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(finish)
        obj = bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = pivot
        # Closed radial sections may have either winding after mirroring.
        bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
        for face in mesh.polygons: face.use_smooth=True
        return obj

    def spoke(name, outline, angle, side, pivot, finish, front, depth):
        vertices=[]
        for back in (True,False):
            for radius,tangent in outline:
                x=front-.025*(.25-radius)/.18-(depth if back else 0)
                vertices.append((side*x,radius*cos(angle)-tangent*sin(angle),
                                 radius*sin(angle)+tangent*cos(angle)))
        count=len(outline)
        faces=[tuple(reversed(range(count))),tuple(range(count,2*count))]
        faces.extend((i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count))
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(vertices,[],faces);mesh.materials.append(finish)
        obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj);obj.parent=pivot
        bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
        edge=obj.modifiers.new("Cast spoke edge radius","BEVEL");edge.width=.002;edge.segments=2
        obj.modifiers.new("Spoke weighted normals","WEIGHTED_NORMAL")
        return obj

    tire_profile=[(-.118,.254),(-.132,.272),(-.1375,.302),(-.135,.338),(-.123,.365),(-.106,TIRE_RADIUS)]
    for centre in (-.074,-.026,.026,.074):
        tire_profile.extend([(centre-.005,TIRE_RADIUS),(centre-.003,TIRE_RADIUS-.004),
                             (centre+.003,TIRE_RADIUS-.004),(centre+.005,TIRE_RADIUS)])
    tire_profile.extend([(.106,TIRE_RADIUS),(.123,.365),(.135,.338),(.1375,.302),(.132,.272),(.118,.254)])
    rim_profile=[(-.105,.235),(-.121,.250),(-.121,.259),(-.110,.262),(-.099,.249),
                 (.108,.249),(.116,.258),(.128,.258),(.132,.251),(.122,.241),(.088,.232),(-.105,.232)]
    outline=[(.066,-.025),(.135,-.023),(.244,-.055),(.250,-.036),(.153,0),
             (.250,.036),(.244,.055),(.135,.023),(.066,.025)]
    face_outline=[(.070+(r-.070)*.96,t*.72) for r,t in outline]
    for axle,longitudinal in zip(AXLES,("Front","Rear")):
        for side in (-1,1):
            pivot=bpy.data.objects.new(f"Wheel {longitudinal} {'L' if side > 0 else 'R'}",None)
            bpy.context.collection.objects.link(pivot);pivot.parent=root
            pivot.location=(side*.835,axle,TIRE_RADIUS)
            revolve("Rounded touring tire with four drainage grooves",tire_profile,RUBBER,pivot,side)
            revolve("Graphite hollow rim barrel",rim_profile,bezel,pivot,side)
            revolve("Machined rim bead lip",[(.124,.248),(.124,.257),(.128,.260),
                    (.134,.256),(.134,.251),(.129,.248)],alloy,pivot,side)
            rotor_radius=.183 if longitudinal=="Front" else .170
            revolve("Brake friction ring",[(.048,.071),(.048,rotor_radius),(.060,rotor_radius),(.060,.071)],steel,pivot,side)
            def wheel_cylinder(name,x,radius,width,finish,vertices=32):
                item=cylinder(name,(side*x,0,0),radius,width,finish,True,vertices)
                item.parent=pivot
                return item
            wheel_cylinder("Rotor mounting bell",.052,.081,.026,cast)
            wheel_cylinder("Recessed five-bolt hub",.095,.074,.026,bezel)
            for index in range(5):
                angle=tau*index/5+pi/2
                spoke("Cast paired spoke",outline,angle,side,pivot,bezel,.126,.033)
                spoke("Diamond cut paired spoke face",face_outline,angle,side,pivot,alloy,.131,.006)
                angle+=pi/5
                for name,radius,x,width,finish,segments in [
                    ("Wheel bolt recess",.012,.108,.006,bezel,16),
                    ("Hexagonal wheel bolt",.0085,.114,.008,steel,6)]:
                    bolt=wheel_cylinder(name,x,radius,width,finish,segments)
                    bolt.location.y=.054*cos(angle);bolt.location.z=.054*sin(angle)
            wheel_cylinder("Centre cap satin ring",.114,.040,.012,alloy)
            wheel_cylinder("Plain graphite centre cap",.122,.034,.010,bezel)
            # A clipped inner shield closes the yellow body behind the open spokes.
            arc=[(-.38+(pi+.76)*i/40) for i in range(41)]
            points=[(.430*cos(a),TIRE_RADIUS+.430*sin(a)) for a in arc]
            vertices=[(side*x,axle+y,z) for x in (.573,.593) for y,z in points]
            count=len(points)
            faces=[tuple(reversed(range(count))),tuple(range(count,2*count))]
            faces.extend((i,(i+1)%count,(i+1)%count+count,i+count) for i in range(count))
            mesh=bpy.data.meshes.new("Wheelhouse inner shield")
            mesh.from_pydata(vertices,[],faces);mesh.materials.append(liner)
            shield=bpy.data.objects.new("Fixed matte wheelhouse inner shield",mesh)
            bpy.context.collection.objects.link(shield);shield.parent=root
            bm=bmesh.new();bm.from_mesh(mesh);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
            # The caliper belongs to the stationary axle, not the rolling wheel pivot.
            cube("Fixed brake caliper casting",(side*.878,axle+.139,TIRE_RADIUS+.012),
                 (.054,.066,.136),cast,.018,root)
            cube("Fixed brake caliper bridge",(side*.878,axle+.117,TIRE_RADIUS+.012),
                 (.054,.030,.091),cast,.009,root)



def build_dashboard_vents(root, dashboard, bezel, alloy):
    """Four recessed vertical outlets with horizontal vanes and an adjusting tab."""
    vent_plastic=material("Matte air outlet plastic",(.025,.028,.031),0,.68)
    def stack_section(z,width,front,back,unused):
        radius=.018
        points=[]
        for x,y,a in [(width-radius,front-radius,pi/2),
                      (width-radius,back+radius,0),
                      (-width+radius,back+radius,-pi/2),
                      (-width+radius,front-radius,-pi)]:
            for i in range(5):
                angle=a-i*pi/8
                points.append((x+radius*cos(angle),y+radius*sin(angle),z))
        return points
    stations=[(.860,.14,-.360,-.790,0),(.910,.23,-.580,-.820,0),
              (.960,.25,-.650,-.870,0),(1.150,.25,-.690,-.900,0)]
    # Monotone cubic interpolation rounds the knee without overshooting its envelope.
    slopes=[[0.0]*4 for _ in stations]
    for column in range(1,5):
        secants=[(b[column]-a[column])/(b[0]-a[0]) for a,b in zip(stations,stations[1:])]
        slopes[0][column-1]=secants[0];slopes[-1][column-1]=secants[-1]
        for i in range(1,len(stations)-1):
            left,right=secants[i-1:i+1]
            if left*right>0:
                before=stations[i][0]-stations[i-1][0]
                after=stations[i+1][0]-stations[i][0]
                slopes[i][column-1]=3*(before+after)/((2*after+before)/left+(after+2*before)/right)
    rings=[]
    for i,(a,b) in enumerate(zip(stations,stations[1:])):
        distance=b[0]-a[0]
        for step in range(8):
            t=step/8
            values=[(2*t**3-3*t*t+1)*a[col]+(t**3-2*t*t+t)*distance*slopes[i][col-1]
                    +(-2*t**3+3*t*t)*b[col]+(t**3-t*t)*distance*slopes[i+1][col-1]
                    for col in range(1,5)]
            rings.append((a[0]+t*distance,*values))
    rings.append(stations[-1])
    stack=mesh_from_rings("Integrated centre dashboard stack",rings,
        bezel,root,bevel=0,section=stack_section)
    for face in stack.data.polygons:face.use_smooth=False
    bpy.context.view_layer.objects.active=dashboard
    union=dashboard.modifiers.new("Joined centre dashboard structure","BOOLEAN")
    union.operation="UNION";union.solver="EXACT";union.object=stack
    bpy.ops.object.modifier_apply(modifier=union.name)
    bpy.data.objects.remove(stack,do_unlink=True)
    for side in (-1,1):
        for center,height in [(.144,.220),(.680,.240)]:
            x=side*center;z=1.131 if center<.5 else 1.123
            width=.065 if center<.5 else .075
            setback=.023 if center<.5 else .010
            cut(dashboard,cube("Dashboard outlet opening",(x,-.70,z),
                               (width-.004,.30,height-.006),None,.004))
            frame=cube("Dashboard vent metallic rim",(x,-.625-setback,z),
                       (width,.070,height),alloy,.006,root)
            cut(frame,cube("Dashboard vent aperture",(x,-.625-setback,z),
                           (width-.008,.15,height-.012),None,.003))
            while len(frame.data.materials)>1:frame.data.materials.pop(index=1)
            frame.data.materials.append(vent_plastic)
            frame.data.update()
            for face in frame.data.polygons:
                face.material_index=0 if face.center.y>=.028 else 1
            cube("Dashboard vent dark back",(x,-.662-setback,z),
                 (width-.005,.018,height-.010),vent_plastic,.004,root)
            count=10
            for index in range(count):
                blade=cube("Dashboard vent horizontal vane",(x,-.638-setback,z+(index-(count-1)/2)*.019),
                           (width-.010,.039,.009),vent_plastic,.002,root)
                blade.rotation_euler.x=.22
            cube("Dashboard vent adjusting tab",(x,-.609-setback,z),(.023,.021,.014),alloy,.004,root)
    for face in dashboard.data.polygons:face.material_index=0
    while len(dashboard.data.materials)>1:dashboard.data.materials.pop(index=1)
    for side in (-1,1):
        cube("Brushed dashboard crossbar",(side*.41425,-.66,1.095),
             (.4715,.020,.033),alloy,.009,root)


def build_centre_controls(root, bezel, alloy):
    """Static home key and media/defrost rail, attached below the portrait display."""
    key_plastic=material("Centre control matte plastic",(.017,.020,.023),0,.52)
    symbol=material("Ivory control markings",(.72,.76,.78),0,.65)
    hazard=material("Hazard triangle red",(.62,.018,.025),0,.50)
    cube("Display home key",(0,-.606,.999),(.046,.014,.012),key_plastic,.003,root)
    cube("Home key horizontal mark",(0,-.597,.999),(.020,.004,.0025),symbol,.0008,root)
    cube("Centre media control rail",(0,-.624,.947),(.292,.040,.042),alloy,.007,root)
    cube("Media rail dark inset",(0,-.601,.947),(.264,.012,.026),key_plastic,.004,root)
    knob=cylinder("Audio volume satin grip",(0,-.589,.947),.018,.016,
                  alloy,axis_x=False,vertices=40,root=root)
    knob.rotation_euler.x=pi/2
    face=cylinder("Audio volume dark face",(0,-.579,.947),.0145,.006,
                  key_plastic,axis_x=False,vertices=40,root=root)
    face.rotation_euler.x=pi/2
    # Six separate keys with original, language-independent pictograms.
    for x,kind in [(-.109,'hazard'),(-.075,'front defrost'),(-.041,'rear defrost'),
                   (.041,'previous'),(.075,'next'),(.109,'glovebox')]:
        cube("Centre control key "+kind,(x,-.592,.947),(.028,.012,.021),key_plastic,.003,root)
        y=-.5835
        if kind=='hazard':
            rod("Hazard outline",[(x-.007,y,.941),(x+.007,y,.941),(x,y,.954)],
                .0013,hazard,root,closed=True)
        elif 'defrost' in kind:
            rod("Defrost window outline",[(x-.008,y,.942),(x-.008,y,.950),
                 (x+.008,y,.950),(x+.008,y,.942)],.0010,symbol,root)
            for offset in [-.004,0,.004]:
                rod("Defrost heat stroke",[(x+offset,y,.939),(x+offset+.001,y,.946)],
                    .0008,symbol,root)
        elif kind in ['previous','next']:
            direction=1 if kind=='next' else -1
            rod("Track chevron",[(x-direction*.003,y,.942),(x+direction*.004,y,.947),
                (x-direction*.003,y,.952)],.0011,symbol,root)
        else:
            rod("Glovebox outline",[(x-.007,y,.949),(x+.007,y,.949),
                 (x+.006,y,.942),(x-.006,y,.942)],.0010,symbol,root,closed=True)


def build_tunnel_console(root, alloy):
    """Closed tunnel, twin cup wells, leather selector and separate padded lid."""
    shell=material("Console satin polymer",(.023,.027,.031),0,.62)
    inset=material("Console dark control inset",(.016,.020,.023),0,.36)
    leather=bpy.data.materials["Front seat charcoal leather"]
    rubber=material("Console well rubber",(.017,.020,.022),0,.82)
    markings=material("Console ivory symbols",(.70,.74,.77),0,.65)
    rings=[]
    for y,width,top,bottom in [(-.56,.128,.906,.874),(-.53,.163,.930,.870),
              (-.44,.180,1.000,.870),(.31,.180,1.000,.870),(.35,.160,.980,.880)]:
        radius=min(.018,(top-bottom)*.24)
        outline=[(-width+radius,bottom),(-width,bottom+radius),(-width,top-radius),
                 (-width+radius,top),(width-radius,top),(width,top-radius),
                 (width,bottom+radius),(width-radius,bottom)]
        rings.append([(x,y,z) for x,z in outline])
    body=profile_loft("Console tunnel body",rings,shell,root)
    deck=cube("Console satin top frame",(0,-.16,1.007),(.330,.56,.018),alloy,.013,root)
    for part in (body,deck):
        cut(part,cube("Console storage pocket cutter",(-.075,-.15,1.035),
                      (.142,.46,.220),None,.014))
    cube("Console storage floor mat",(-.075,-.15,.931),(.132,.447,.012),rubber,.010,root)
    cup_floor=material("Console cup bottom insert",(.003,.004,.005),0,.92)
    for y in (-.22,-.07):
        rings=[]
        for radius,z in [(.044,.937),(.048,1.014),(.041,1.014),(.036,.942)]:
            rings.append([(-.075+radius*cos(tau*i/40),y+radius*sin(tau*i/40),z) for i in range(40)])
        well=profile_loft("Console closed cup well",rings,rubber,root)
        well.data.materials.append(cup_floor);well.data.update()
        for face in well.data.polygons:
            if abs(face.normal.z)>.95:face.use_smooth=False
            if face.normal.z>.95 and face.center.z<.95:face.material_index=1
    cube("Console power socket mount",(-.075,-.330,.950),(.09,.075,.026),shell,.007,root)
    cylinder("Console power socket cap",(-.075,-.330,.967),.015,.008,rubber,False,32,root)
    cube("Console driver control inset",(.078,-.13,1.020),(.134,.48,.012),inset,.009,root)
    bezel=cube("Selector metallic aperture frame",(.078,-.270,1.032),(.104,.180,.018),alloy,.009,root)
    cut(bezel,cube("Selector aperture cutter",(.078,-.270,1.07),(.075,.150,.12),None,.008))
    rings=[]
    for z,width,length in [(1.034,.036,.064),(1.047,.037,.061),(1.058,.030,.055),
                           (1.069,.032,.052),(1.087,.021,.037),(1.103,.018,.024)]:
        y=-.270-.018*(z-1.034)/.069
        outline=[(-width+.008,-length),(-width,-length+.008),(-width,length-.008),
                 (-width+.008,length),(width-.008,length),(width,length-.008),
                 (width,-length+.008),(width-.008,-length)]
        rings.append([(.078+x,y+dy,z) for x,dy in outline])
    profile_loft("Selector folded leather gaiter",rings,leather,root)
    cube("Selector padded grip",(.078,-.290,1.128),(.063,.078,.073),leather,.016,root)
    for side in (-1,1):
        cube("Selector satin side cheek",(.078+side*.0315,-.290,1.126),(.006,.064,.045),alloy,.008,root)
    cylinder("Console rotary engine dial",(.078,-.112,1.036),.024,.020,alloy,False,48,root)
    cylinder("Console engine dial dark face",(.078,-.112,1.048),.0195,.006,inset,False,48,root)
    cube("Console mode roller base",(.078,-.026,1.030),(.052,.030,.012),inset,.004,root)
    cube("Console drive mode roller",(.078,-.026,1.044),(.050,.027,.016),alloy,.005,root)
    for y in (.042,.078):
        cube("Console brake control key",(.078,y,1.029),(.053,.030,.012),inset,.004,root)
        points=[(.078+.008*cos(tau*i/24),y+.008*sin(tau*i/24),1.0365) for i in range(24)]
        rod("Console brake symbol ring",points,.001,markings,root,closed=True)
    cube("Console armrest rigid support",(0,.255,1.014),(.312,.30,.052),shell,.015,root)
    cube("Console armrest lid seam",(0,.255,1.042),(.318,.304,.008),rubber,.007,root)
    cube("Console padded armrest lid",(0,.255,1.081),(.324,.308,.074),leather,.025,root)
    for part in (body,deck,bezel):
        for face in part.data.polygons:face.material_index=0
        while len(part.data.materials)>1:part.data.materials.pop(index=1)


def build_front_seat(root, side, base_finish, rail_finish):
    """Comfort-style padding with raised bolsters and a tapered shoulder."""
    leather=bpy.data.materials.get("Front seat charcoal leather") or material("Front seat charcoal leather",(.035,.039,.043),0,.58)
    centre=bpy.data.materials.get("Front seat matte centre") or material("Front seat matte centre",(.045,.048,.052),0,.70)
    x=side*.433
    y=.072
    rings=[]
    for dy,width,top,bottom,rise in [(-.250,.15,.943,.918,.005),
            (-.232,.21,.990,.899,.018),(-.160,.225,1.000,.895,.025),
            (.090,.228,.987,.895,.028),(.210,.198,.975,.902,.020),
            (.245,.16,.950,.922,.005)]:
        corner=min(.022,(top-bottom)*.24)
        profile=[(-.83,bottom),(-.98,bottom+corner),(-1,top-corner),
                 (-.93,top+rise*.6),(-.76,top+rise),(-.58,top+.002),
                 (-.28,top-.003),(0,top),(.28,top-.003),(.58,top+.002),
                 (.76,top+rise),(.93,top+rise*.6),(1,top-corner),
                 (.98,bottom+corner),(.83,bottom)]
        rings.append([(x+fraction*width,y+dy,z) for fraction,z in profile])
    cushion=profile_loft("Front sculpted cushion",rings,leather,root)
    rings=[]
    for z,width in [(.940,.160),(.968,.200),(1.080,.224),(1.230,.226),
                    (1.360,.218),(1.425,.181),(1.453,.142),(1.459,.130)]:
        cy=y+.199+.15*(z-1.197)
        profile=[(-.85,.065),(-1,.035),(-1,-.025),(-.90,-.080),
                 (-.72,-.120),(-.54,-.080),(-.28,-.065),(0,-.074),
                 (.28,-.065),(.54,-.080),(.72,-.120),(.90,-.080),
                 (1,-.025),(1,.035),(.85,.065)]
        rings.append([(x+fraction*width,cy+dy,z) for fraction,dy in profile])
    back=profile_loft("Front sculpted backrest",rings,leather,root)
    for obj in (cushion,back):
        obj.data.materials.append(centre);obj.data.update()
        for face in obj.data.polygons:
            middle=abs(face.center.x-x)<.13
            front=face.normal.z>.3 if obj==cushion else face.normal.y<-.3
            if middle and front:face.material_index=1
        smooth=obj.modifiers.new("Soft upholstery subdivision","SUBSURF")
        smooth.levels=1;smooth.render_levels=1
        bpy.context.view_layer.objects.active=obj
        bpy.ops.object.modifier_apply(modifier=smooth.name)
    for dx in (-.135,.135):
        cube("Front seat floor rail",(x+dx,y,.887),(.045,.39,.036),rail_finish,.007,root)
    cube("Front seat lower trim",(x,y,.912),(.378,.36,.040),base_finish,.012,root)
    cube("Front padded head restraint",(x,y+.239,1.482),(.242,.153,.182),leather,.057,root)


def build_door_trim(root, bezel, upholstery, alloy):
    """Four separate padded cards, with supported pulls and window controls."""
    for side in (-1,1):
        for front,center in [(True,-.36),(False,.70)]:
            length=.98 if front else .94
            cube("Interior door card",(side*.780,center,1.015),(.086,length,.370),
                 bezel,.035,root)
            cube("Padded door insert",(side*.733,center,1.067),(.030,length-.14,.155),
                 upholstery,.023,root)
            cube("Door armrest",(side*.707,center+.06,1.020),(.145,.53,.075),
                 upholstery,.029,root)
            cube("Window switch bezel",(side*.676,center-.08,1.061),(.075,.20,.020),
                 bezel,.007,root)
            for offset in ((-.045,.035) if front else (0,)):
                cube("Window rocker switch",(side*.676,center-.08+offset,1.074),
                     (.045,.046,.014),bezel,.004,root)
            release_y=center-(.10 if front else .21)
            cube("Interior release recess",(side*.729,release_y,1.160),
                 (.036,.211,.075),bezel,.019,root)
            rod("Interior release lever",[(side*.729,release_y-.07,1.160),
                (side*.709,release_y-.03,1.160),(side*.709,release_y+.06,1.160),
                (side*.727,release_y+.08,1.160)],.009,alloy,root)
            cube("Door upper trim rail",(side*.773,center,1.207),(.100,length-.02,.029),
                 alloy,.010,root)


def build_door_mirror(root, side, bezel, orange):
    """Form the mirror cup around a recessed, independently finished glass."""
    outline=[Vector(point) for point in [(-.071,-.036),(-.055,-.052),(.043,-.050),
              (.075,-.028),(.076,.031),(.047,.054),(-.045,.055),(-.073,.033)]]
    contour=[]
    for previous,corner,following in zip(outline[-1:]+outline[:-1],outline,outline[1:]+outline[:1]):
        radius=min(.012,(previous-corner).length/3,(following-corner).length/3)
        entry=corner+(previous-corner).normalized()*radius
        exit=corner+(following-corner).normalized()*radius
        for step in range(5):
            t=step/4
            contour.append(entry.lerp(corner,t).lerp(corner.lerp(exit,t),t))
    def ring(y,scale):
        return [(side*(.997+point.x*scale),y,1.24+point.y*scale) for point in contour]
    shell=profile_loft("Mirror body",[ring(y,scale) for y,scale in [
        (-1.033,.22),(-1.026,.52),(-1.002,.86),(-.968,1),(-.855,1),(-.831,.98)]],bezel,root)
    cut(shell,profile_loft("Mirror glass pocket",[ring(-.875,.83),ring(-.780,.83)],bezel,root))
    silver=bpy.data.materials.get("Mirror reflective silver") or material("Mirror reflective silver",(.73,.79,.82),1,.06)
    profile_loft("Door mirror glass",[ring(-.841,.81),ring(-.835,.81)],silver,root)
    rod("Mirror glass edge gasket",ring(-.833,.82),.0015,bezel,root,closed=True)
    mount=cylinder("Mirror glass backing mount",(side*.997,-.858,1.24),.032,.040,bezel,False,24,root)
    mount.rotation_euler.x=pi/2

    def ribbon(name,low,high,finish):
        points=[]
        # Sample in both directions: a single vertical span cuts through
        # the curved cup between its end points, even when both hit the shell.
        columns=32
        rows=8
        for row in range(rows+1):
            z=low+(high-low)*row/rows
            for index in range(columns+1):
                x=-.055+.110*index/columns
                hit,point,_,_=shell.ray_cast((side*(.997+x),-1.20,1.24+z),(0,1,0))
                if not hit:raise ValueError(f"Mirror ribbon misses shell: {x}, {z}")
                points.append(point)
        count=len(points)
        verts=[point+Vector((0,-offset,0)) for offset in (.0035,.0015) for point in points]
        faces=[]
        stride=columns+1
        for row in range(rows):
            for index in range(columns):
                a=row*stride+index;b=a+1;c=b+stride;d=a+stride
                faces.extend([(a,b,c,d),(count+d,count+c,count+b,count+a)])
        boundary=(list(range(stride))+
                  [row*stride+columns for row in range(1,rows+1)]+
                  list(range(rows*stride+columns-1,rows*stride-1,-1))+
                  [row*stride for row in range(rows-1,0,-1)])
        for a,b in zip(boundary,boundary[1:]+boundary[:1]):
            faces.append((a,count+a,count+b,b))
        mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.materials.append(finish)
        obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj);attach(obj,root)
    ribbon("Mirror orange safety film",-.032,-.010,orange)
    lens=bpy.data.materials.get("Mirror opal signal lens") or material("Mirror opal signal lens",(.63,.70,.72),.04,.24)
    ribbon("Mirror indicator lens",-.004,.003,lens)


def build_lower_dashboard(root, soft_finish, carpet):
    # The upper lip meets the existing dash while the lower edge recedes into the footwell.
    rings = []
    for x, depth, base in ((.105, -.642, .946), (.135, -.619, .928),
                           (.33, -.612, .915), (.57, -.615, .918),
                           (.737, -.631, .938), (.775, -.665, .968)):
        rings.append([
            (x, -.701, 1.111), (x, depth - .025, 1.099),
            (x, depth, 1.063), (x, depth - .010, base + .050),
            (x, depth - .057, base), (x, -.756, base + .012),
            (x, -.774, 1.078),
        ])
    for side, name in ((1, "Driver lower dashboard"), (-1, "Passenger lower dashboard")):
        mirrored = [[(x * side, y, z) for x, y, z in ring] for ring in rings]
        trim = profile_loft(name, mirrored, soft_finish, root)
        edge = trim.modifiers.new("Soft lower trim edge", "BEVEL")
        edge.width = .008
        edge.segments = 3
        toe_board = cube(name + " footwell lining", (side * .435, -.812, .918),
                         (.620, .066, .131), carpet, .020, root)
        toe_board.rotation_euler.x = -.20


def build_steering_spoke(root, center, outline, finish):
    count = len(outline)
    vertices = [center + Vector((x, depth - .25 * z, z))
                for depth in (-.014, .018) for x, z in outline]
    faces = [tuple(reversed(range(count))), tuple(range(count, 2 * count))]
    for index in range(count):
        following = (index + 1) % count
        faces.append((index, following, following + count, index + count))
    mesh = bpy.data.meshes.new("Tapered steering spoke")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    spoke = bpy.data.objects.new("Tapered steering spoke", mesh)
    bpy.context.collection.objects.link(spoke)
    mesh.materials.append(finish)
    attach(spoke, root)
    bevel = spoke.modifiers.new("Moulded spoke edge radius", "BEVEL")
    bevel.width = .004
    bevel.segments = 3


def build():
    root = bpy.data.objects.new("Volva HT-9", None)
    bpy.context.collection.objects.link(root)
    yellow = material("Fluorescent yellow lacquer", (.81, .94, .08), .08, .31)
    green = material("Teal reflective sheeting", (.009, .235, .179), .06, .36)
    orange = material("Orange red safety film", (.93, .12, .025), .03, .32)
    bezel = material("Gloss graphite", (.022, .027, .031), .23, .28)
    glass = glass_material()
    red = material("Rear red light guides", (.67, .012, .022), .11, .26, .27)
    white = material("Cool white light guides", (.82, .93, 1.0), .04, .21, .5)
    alloy = material("Diamond cut alloy", (.52, .57, .60), .68, .25)
    cabin_alloy = material("Cabin satin aluminium", (.31, .34, .36), .57, .46)
    wheel_trim = material("Steering wheel satin graphite", (.043, .048, .052), .12, .48)
    soft_dashboard = material("Soft charcoal dashboard", (.024, .027, .030), 0, .72)
    upholstery = material("Anthracite seat textile", (.055, .061, .067), .0, .87)
    display = material("Display glass", (.009, .032, .046), .08, .26, .15)
    body = mesh_from_rings("Stamped panels", rounded_body_rings(), yellow, root, bevel=0, section=body_section)
    # The crowned end caps are non-planar; explicit fans avoid an ambiguous n-gon diagonal.
    bm=bmesh.new();bm.from_mesh(body.data)
    bmesh.ops.poke(bm,faces=[face for face in bm.faces if len(face.verts)>4])
    bm.to_mesh(body.data);bm.free()
    for axle in AXLES:
        for side in (-1, 1):
            cutter = cylinder("Wheel housing cut", (side * .875, axle, TIRE_RADIUS), .424, .60,
                              None, vertices=56)
            cut(body, cutter)
    form_wheel_arch_lips(body)
    cut(body, cube("Cabin volume", (0, .46, 1.31), (1.53, 3.19, 1.08), None, .13))
    cut(body, cube("Recess behind grille", (0, -2.49, .935), (1.01, .30, .326), None, .056))
    build_headlamps(body, root, bezel, alloy, white)
    build_bumper_intakes(body, root, bezel, alloy, white)
    build_side_panel_joints(body, root, bezel)
    edge = body.modifiers.new("Stamped edge rounding", "BEVEL")
    edge.width = .008
    edge.segments = 2
    edge.limit_method = "ANGLE"
    edge.angle_limit = .52
    body.modifiers.new("Weighted body normals", "WEIGHTED_NORMAL")

    grille = cube("Recessed graphite grille frame", (0, -2.453, .935), (1.02, .070, .335), bezel, .033, root)
    cut(grille, cube("Grille aperture", (0, -2.453, .935), (.936, .17, .258), None, .036))
    cube("Radiator core", (0, -2.349, .934), (.96, .031, .278), DARK, .014, root)
    for z in (.817, 1.051):
        cube("Grille vane cross support", (0, -2.418, z), (.944, .091, .032),
             bezel, .005, root)
    for slot in range(-9, 10):
        y = -2.475 + .028 * (1 - (slot / 10) ** 2)
        cube("Satin grille vane", (slot * .047, y, .935), (.018, .080, .254 - .0015 * abs(slot)),
             bezel, .006, root)
    build_front_fittings(body, root, yellow, bezel)
    side_decals(body, root, green, orange)
    cube("Number plate backing", (0, -2.506, .693), (.47, .026, .111), bezel, .010, root)
    cube("Number plate", (0, -2.523, .693), (.44, .012, .091), white, .008, root)
    reg = text_obj("Front fleet plate", "MED 90A", (0, -2.5325, .663), .061, bezel, root=root, flat=True)
    center_word(reg)
    reg.rotation_euler = (pi / 2, 0, 0)
    for side in (-1, 1):
        s = float(side)
        rod("Orange front apron", [(s * .37, -2.493, .467), (s * .58, -2.497, .377),
            (s * .808, -2.447, .452)], .025, orange, root)

    hood_label = center_word(text_obj("Bonnet doctor marking", "AKUTLÄKARE", (0, -2.046, 1.215),
                                      .121, green, root=root, flat=True))
    hood_label.rotation_euler = (0, 0, 0)
    bpy.context.view_layer.update()
    shell = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    for vertex in hood_label.data.vertices:
        location = hood_label.location + vertex.co
        hit, surface, _, _ = shell.ray_cast(Vector((location.x, location.y, 2.0)), Vector((0, 0, -1)))
        if hit:
            vertex.co.z = surface.z + .0021 - hood_label.location.z
    cube("Bonnet medical badge", (0, -1.637, 1.237), (.307, .307, .020), green, .034, root)
    for width, length in ((.172, .047), (.047, .172)):
        cube("Bonnet medical cross", (0, -1.637, 1.249), (width, length, .009), white, .008, root)
    # The window line changes pitch at the windscreen, B-pillar and tailgate.
    bottom = [(.865, -1.13, 1.218), (.907, -.54, 1.229), (.912, .17, 1.242),
              (.899, 1.20, 1.266), (.818, 2.224, 1.286)]
    top = [(.744, -.59, 1.699), (.791, -.38, 1.737), (.799, .17, 1.751),
           (.788, 1.20, 1.742), (.733, 1.926, 1.681)]
    roof,roof_height=build_cabin_roof(root, yellow)
    build_formed_pillars(root, bottom, top, yellow, roof_height)
    build_side_glazing(root, bottom, top, glass, bezel)
    for side in (-1, 1):
        def on_side(position):
            return side * position[0], position[1], position[2]
        rod("Window waist gasket", [on_side(point) for point in bottom], .018, bezel, root)
        rail_points=[(side*.685,y,roof_height(.685,y)+lift)
                     for y,lift in [(-.39,.012),(-.27,.065),(1.40,.065),(1.58,.012)]]
        rod("Roof side rail",rail_points,.018,bezel,root)
        for y in (.0, .98):
            cube("Door handle", (side * .951, y, 1.087), (.070, .165, .043), bezel, .018, root)
        # Door-mounted pedestal and a short neck support the mirror shell.
        cube("Door mirror mounting pedestal", (side * .899, -.93, 1.195),
             (.061, .113, .095), bezel, .015, root)
        rod("Door mirror support neck", [(side * .913, -.93, 1.205),
            (side * .961, -.93, 1.221)], .027, bezel, root)
        build_door_mirror(root,side,bezel,orange)
    for index, name in [(0, "Raked front windscreen"), (-1, "Tailgate glass")]:
        lower, upper = bottom[index], top[index]
        rows = []
        for row_index,point in enumerate((lower, upper)):
            row=[]
            for u in (-1, -.75, -.5, -.25, 0, .25, .5, .75, 1):
                x=point[0]*u
                y=point[1]+(-1 if index==0 else 1)*.052*(1-u*u)
                z=min(point[2],roof_height(x,y)-.004) if row_index==1 else point[2]
                row.append((x,y,z))
            rows.append(row)
        panel(name, rows if index == -1 else rows[::-1], glass, root)
    build_rear(body, root, yellow, orange, red, white, bezel, alloy)
    cube("Tailgate plate trim", (0, 2.462, .828), (.61, .060, .153), bezel, .026, root)
    cube("Tailgate registration face", (0, 2.499, .829), (.421, .015, .087), white, .008, root)
    label = text_obj("Rear fleet plate", "MED 90A", (0, 2.510, .799), .058, bezel, root=root, flat=True)
    center_word(label)
    label.rotation_euler = (pi / 2, 0, pi)
    cube("Blue lightbar mounting feet", (0, -.16, 1.771), (.78, .135, .051), bezel, .015, root)
    cube("Low-profile lightbar housing", (0, -.16, 1.825), (1.37, .168, .083), bezel, .024, root)
    for side in (-1, 1):
        cube("Blue lightbar outer lens", (side * .491, -.165, 1.84), (.337, .168, .061),
             material("Blue warning lens unlit", (.039, .168, .31), .08, .20), .018, root)
        for index in range(5):
            cube("Lightbar LED cell", (side * (.35 + index * .062), -.249, 1.833),
                 (.036, .015, .026), BLUE_LAMP, .004, root)

    build_wheels(root, bezel, alloy)

    cube("Cabin floor and sill lining", (0, .47, .826), (1.48, 3.09, .104), upholstery, .060, root)
    dashboard=cube("Sculpted dashboard upper pad", (0, -.889, 1.145), (1.56, .47, .212), soft_dashboard, .093, root)
    build_dashboard_vents(root,dashboard,soft_dashboard,cabin_alloy)
    build_lower_dashboard(root, soft_dashboard, upholstery)
    cube("Portrait display surround", (0, -.641, 1.109), (.197, .068, .252), bezel, .024, root)
    # Nine-inch 4:3 panel in portrait orientation: 137.16 x 182.88 mm.
    display_diagonal=9*.0254
    cube("Portrait touchscreen", (0, -.603, 1.110),
         (display_diagonal*3/5, .014, display_diagonal*4/5), display, .008, root)
    build_centre_controls(root,bezel,cabin_alloy)
    cube("Rounded raised instrument cowl", (.437, -.644, 1.244),
         (.297, .109, .164), soft_dashboard, .022, root)
    cube("Instrument display", (.437, -.590, 1.282),
         (.266, .015, .084), display, .011, root)
    for side in (-1, 1):
        build_front_seat(root,side,bezel,alloy)
        for y in (1.104,):
            cube("Contoured seat cushion", (side * .433, y, .921), (.441, .506, .156), upholstery, .075, root)
            back = cube("Seat back with side bolster", (side * .433, y + .199, 1.197), (.438, .164, .515),
                        upholstery, .075, root)
            back.rotation_euler.x = -.10
            cube("Seat head restraint", (side * .433, y + .239, 1.482), (.242, .153, .182), upholstery, .057, root)
    build_door_trim(root,bezel,upholstery,cabin_alloy)
    wheel_center = Vector((.45, -.464, 1.204))
    steering = bpy.data.objects.new("DoctorSteeringPivot", None)
    bpy.context.collection.objects.link(steering)
    steering.location = wheel_center
    attach(steering, root)
    bpy.context.view_layer.update()
    wheel_points = [wheel_center + Vector((.169 * cos(tau * i / 44),
                    -.042 * sin(tau * i / 44), .167 * sin(tau * i / 44))) for i in range(44)]
    rod("Three-spoke steering rim", wheel_points, .018, upholstery, steering, closed=True)
    for side in (-1, 1):
        outline = [(side * x, z) for x, z in
                   [(.053, -.032), (.143, -.020), (.164, -.012),
                    (.164, .012), (.133, .025), (.053, .031)]]
        build_steering_spoke(steering, wheel_center, outline, wheel_trim)
        for z in (-.011, .011):
            key = cube("Steering thumb button", wheel_center + Vector((side * .111, .020 - .25 * z, z)),
                       (.028, .009, .014), soft_dashboard, .003, steering)
            key.rotation_euler.x = .245
    build_steering_spoke(steering, wheel_center,
                         [(-.039, -.041), (-.018, -.161), (.018, -.161), (.039, -.041)], wheel_trim)
    cube("Padded steering hub", wheel_center, (.164, .062, .119), upholstery, .035, steering)
    build_tunnel_console(root,cabin_alloy)
    cube("Medical drawer cabinet", (0, 1.814, 1.015), (1.30, .62, .365), DARK, .052, root)
    for side in (-1, 1):
        cube("Drawer face", (side * .309, 2.126, 1.013), (.596, .035, .262), alloy, .018, root)
        cube("Medical pack", (side * .350, 1.816, 1.267), (.446, .326, .142),
             red if side > 0 else green, .034, root)
    return root


def finish_meshes(vehicle):
    """Clean manufactured seams and lay out untextured parts for later material work."""
    bpy.ops.object.select_all(action="DESELECT")
    parts = [obj for obj in vehicle.children_recursive if obj.type in {"MESH", "CURVE"}]
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.convert(target="MESH")
    for obj in parts:
        mesh = obj.data
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=1e-5)
        bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=1e-5)
        if any(len(face.verts) > 4 for face in bm.faces):
            bmesh.ops.triangulate(bm, faces=[face for face in bm.faces if len(face.verts) > 4],
                                  ngon_method="BEAUTY")
        for face in list(bm.faces):
            if face.calc_area() < 1e-9:
                bm.faces.remove(face)
        bmesh.ops.delete(bm, geom=[edge for edge in bm.edges if not edge.link_faces], context="EDGES")
        bmesh.ops.delete(bm, geom=[vertex for vertex in bm.verts if not vertex.link_edges], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(mesh)
        bm.free()
        mesh.update()
        uv = mesh.uv_layers.active or mesh.uv_layers.new(name="Panel UV")
        size = ceil(sqrt(len(mesh.polygons)))
        for face in mesh.polygons:
            normal = face.normal
            axis = max(range(3), key=lambda i: abs(normal[i]))
            u, v = [i for i in range(3) if i != axis]
            points = [mesh.vertices[mesh.loops[index].vertex_index].co for index in face.loop_indices]
            low_u, low_v = min(point[u] for point in points), min(point[v] for point in points)
            extent = max(max(point[u] for point in points) - low_u, max(point[v] for point in points) - low_v, 1e-6)
            for index, point in zip(face.loop_indices, points):
                uv.data[index].uv = ((face.index % size + .10 + .80 * (point[u] - low_u) / extent) / size,
                                     (face.index // size + .10 + .80 * (point[v] - low_v) / extent) / size)


if __name__ == "__main__":
    clear_scene()
    vehicle = build()
    finish_meshes(vehicle)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / "doctor_suv.blend"), compress=True)
    export_vehicle(vehicle, "doctor_suv.glb")
    batch_static_glb(Path(OUT_DIR) / "doctor_suv.glb",
                     ("Doctor side marking", "Bonnet doctor marking",
                      "Three-spoke steering rim", "Padded steering hub",
                      "Driver lower dashboard", "Passenger lower dashboard"))
