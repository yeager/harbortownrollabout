"""Build three stylized Swedish emergency vehicles in Blender and export GLB assets."""
import bpy
import math
import os
from mathutils import Vector

ROOT_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT_DIR = os.path.join(ROOT_DIR, "vehicles")
SOURCE_DIR = os.path.join(ROOT_DIR, "source_blender")
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(SOURCE_DIR, exist_ok=True)

def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.cameras, bpy.data.lights):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)

def material(name, color, metallic=0.0, roughness=0.48, emission=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    if bsdf is None:
        nodes.clear()
        bsdf = nodes.new("ShaderNodeBsdfPrincipled")
        output = nodes.new("ShaderNodeOutputMaterial")
        mat.node_tree.links.new(bsdf.outputs["BSDF"], output.inputs["Surface"])
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = roughness
    if emission:
        bsdf.inputs["Emission Color"].default_value = (*color, 1.0)
        bsdf.inputs["Emission Strength"].default_value = emission
    return mat

PAINT_WHITE = material("Warm ceramic white", (0.89, 0.91, 0.87), 0.28, 0.27)
PAINT_RED = material("Rescue red enamel", (0.72, 0.035, 0.028), 0.22, 0.3)
PAINT_NAVY = material("Police midnight blue", (0.035, 0.105, 0.17), 0.3, 0.28)
PAINT_YELLOW = material("High visibility yellow", (0.91, 0.71, 0.035), 0.12, 0.38)
PAINT_LIME = material("Ambulance fluorescent yellow", (0.78, 0.91, 0.025), 0.08, 0.35)
PAINT_GREEN = material("Ambulance reflective green", (0.012, 0.18, 0.10), 0.06, 0.34)
POLICE_BLUE = material("Police reflective blue", (0.025, 0.19, 0.55), 0.12, 0.32)
GLASS = material("Blue grey safety glass", (0.10, 0.23, 0.29), 0.18, 0.19)
GLASS_HI = material("Glass reflection", (0.42, 0.63, 0.66), 0.12, 0.23)
RUBBER = material("Tire rubber", (0.025, 0.032, 0.034), 0.02, 0.87)
TREAD = material("Tire sidewall", (0.08, 0.095, 0.094), 0.02, 0.72)
METAL = material("Brushed equipment metal", (0.55, 0.61, 0.6), 0.75, 0.27)
DARK = material("Graphite trim", (0.075, 0.095, 0.09), 0.34, 0.35)
BLUE_LAMP = material("Emergency blue lens", (0.015, 0.22, 0.95), 0.05, 0.2, 1.2)
RED_LAMP = material("Emergency red lens", (0.92, 0.025, 0.018), 0.02, 0.2, 1.1)
HEADLAMP = material("LED headlamp", (0.95, 0.84, 0.56), 0.05, 0.15, 0.45)
TAIL_LAMP = material("Tail lamp", (0.75, 0.025, 0.015), 0.05, 0.2, 0.2)
BLACK = material("Lettering black", (0.025, 0.045, 0.05), 0.1, 0.35)
HOSE = material("Fire hose", (0.82, 0.72, 0.45), 0.0, 0.62)
PAINT_BLACK = material("Gloss black body paint", (0.012, 0.017, 0.022), 0.48, 0.2)
PAINT_SILVER = material("Traffic car silver", (0.53, 0.59, 0.61), 0.68, 0.24)
PAINT_BLUE_CAR = material("Traffic car deep blue", (0.025, 0.11, 0.32), 0.56, 0.24)

def attach(obj, root):
    obj.parent = root
    obj.matrix_parent_inverse = root.matrix_world.inverted()
    return obj

def pipe(name, points, radius, finish, parent, *, closed=False):
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = radius
    curve.bevel_resolution = 3
    curve.use_fill_caps = not closed
    spline = curve.splines.new("POLY")
    spline.points.add(len(points) - 1)
    spline.use_cyclic_u = closed
    for point, vertex in zip(spline.points, points):
        point.co = (*vertex, 1)
    node = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(node)
    node.parent = parent
    curve.materials.append(finish)

def cube(name, loc, dims, mat, bevel=0.06, root=None, *, bevel_segments=3):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if mat:
        obj.data.materials.append(mat)
    if bevel:
        mod = obj.modifiers.new("Soft manufactured edges", "BEVEL")
        mod.width = bevel
        mod.segments = bevel_segments
        mod.limit_method = "ANGLE"
        normal = obj.modifiers.new("Weighted highlights", "WEIGHTED_NORMAL")
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.modifier_apply(modifier=normal.name)
    if root:
        attach(obj, root)
    return obj

def cylinder(name, loc, radius, depth, mat, axis_x=True, vertices=32, root=None, *, bevel_segments=2):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    obj = bpy.context.object
    obj.name = name
    if axis_x:
        obj.rotation_euler[1] = math.pi / 2
    if mat:
        obj.data.materials.append(mat)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    bevel = obj.modifiers.new("Machined edge", "BEVEL")
    bevel.width = min(depth * 0.12, radius * 0.08)
    bevel.segments = bevel_segments
    obj.modifiers.new("Weighted highlights", "WEIGHTED_NORMAL")
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    bpy.ops.object.modifier_apply(modifier="Weighted highlights")
    if root:
        attach(obj, root)
    return obj

def mesh_from_rings(name, rings, mat, root=None, bevel=0.035, section=None):
    """Build a smooth longitudinal body from measured cross sections (Y is length)."""
    vertices = []
    for y, half_width, bottom, shoulder, crown in rings:
        if section:
            vertices.extend(section(y, half_width, bottom, shoulder, crown))
            continue
        # Rounded shoulders and roof create a real car-like cross section instead of a box.
        vertices.extend([
            (-half_width * 0.88, y, bottom), (-half_width, y, bottom + 0.12),
            (-half_width, y, shoulder - 0.16), (-half_width * 0.93, y, shoulder),
            (-half_width * 0.72, y, crown), (0, y, crown + 0.035),
            (half_width * 0.72, y, crown), (half_width * 0.93, y, shoulder),
            (half_width, y, shoulder - 0.16), (half_width, y, bottom + 0.12),
            (half_width * 0.88, y, bottom),
        ])
    faces = []
    n = len(vertices) // len(rings)
    faces.append(tuple(range(n)))
    for row in range(len(rings) - 1):
        for col in range(n):
            a = row * n + col
            b = row * n + (col + 1) % n
            faces.append((a, a + n, b + n, b))
    faces.append(tuple((len(rings) - 1) * n + i for i in reversed(range(n))))
    mesh = bpy.data.meshes.new(name + " precision surface")
    mesh.from_pydata(vertices, [], faces)
    import bmesh
    # Recalculate the surface normals as a single closed shell before smoothing.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    for poly in mesh.polygons:
        poly.use_smooth = True
    if bevel:
        mod = obj.modifiers.new("Controlled body edge highlights", "BEVEL")
        mod.width = bevel
        mod.segments = 3
        mod.limit_method = "ANGLE"
        obj.modifiers.new("Body highlight normals", "WEIGHTED_NORMAL")
    if root:
        attach(obj, root)
    return obj

def text_obj(name, body, loc, size, mat, side=0, root=None, *, flat=False, compact=False):
    curve = bpy.data.curves.new(name, "FONT")
    curve.body = body
    curve.size = size
    if flat:
        curve.resolution_u = 5
        curve.fill_mode = 'FRONT'
    else:
        curve.extrude = 0.002
        curve.bevel_depth = 0.001
        if compact:
            curve.resolution_u = 5
            curve.bevel_resolution = 1
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    obj.location = loc
    # Text baseline runs along the vehicle, with the glyphs upright on its sides.
    obj.rotation_euler = (math.pi / 2, 0, math.pi / 2 if side < 0 else -math.pi / 2)
    if mat:
        obj.data.materials.append(mat)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    if root:
        attach(obj, root)
    return obj

def pumper_running_gear(root,chassis):
    wheel_finish = material("Silver grey wheel enamel", (.43,.45,.46), .33, .48)
    stud_finish = material("Zinc plated fasteners", (.32,.33,.32), .72, .38)
    wheelhouse_finish = material("Moulded wheelhouse liner",(.042,.046,.048),.04,.74)
    for y in (-2.05,1.65):
        bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.562,depth=3.0,
            location=(0,y,.51),rotation=(0,math.pi/2,0))
        cutter=bpy.context.object
        cut=chassis.modifiers.new("Wheel well","BOOLEAN")
        cut.object=cutter
        cut.operation="DIFFERENCE"
        bpy.context.view_layer.objects.active=chassis
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
        recess = .105 if y > 0 else 0.0
        for side in (-1,1):
            def rings(profile):
                return [[(side*d,y+r*math.cos(i*math.tau/64),.51+r*math.sin(i*math.tau/64))
                         for i in range(64)] for d,r in profile]
            tire=[(.985,.30),(.970,.393),(.984,.466),(1.012,.502),
                  (1.041,.51),(1.078,.51),(1.084,.499),(1.091,.51),
                  (1.174,.51),(1.181,.499),(1.188,.51),(1.225,.51),
                  (1.25,.495),(1.278,.451),
                  # Raised mould lines and a thicker rim-protection rib in the outer sidewall.
                  (1.281,.437),(1.284,.435),(1.284,.432),(1.282,.430),
                  (1.284,.420),(1.287,.418),(1.287,.415),(1.286,.413),
                  (1.291,.389),(1.286,.343),(1.291,.338),(1.291,.332),
                  (1.285,.327),(1.283,.303)]
            profile_loft("All terrain tire",rings(tire+[tire[0]]),RUBBER,root,close_ends=False)
            lip = [(1.232,.308),(1.287,.309),(1.296,.298)]
            if recess:
                lip.extend([(1.275,.293),(1.229,.291),(1.189,.287)])
            lip.append((1.278-recess,.277))
            profile_loft("Alloy wheel rim",rings(lip),wheel_finish,root,close_ends=False)
            valve_angle = math.tau * .19
            radial = Vector((0, math.cos(valve_angle), math.sin(valve_angle)))
            valve_base = Vector((side*(1.287-.62*recess), y, .51)) + radial*.294
            valve_axis = (Vector((side,0,0)) - radial*.7).normalized()
            for label, radius, depth, offset, finish in (
                ("Tire valve grommet",.010,.009,.002,RUBBER),
                ("Tire valve stem",.0045,.024,.015,stud_finish),
                ("Tire valve cap",.006,.012,.027,DARK),
            ):
                valve = cylinder(label,valve_base+valve_axis*offset,radius,depth,
                                 finish,False,12,root)
                valve.rotation_euler = valve_axis.to_track_quat("Z","Y").to_euler()
            # Stamp each vent into a sector of the dished steel centre.
            vertices,faces=[],[]
            for i in range(8):
                center_angle=math.tau*(i+.5)/8
                base=len(vertices)
                for layer in range(3):
                    for j in range(32):
                        a=math.tau*j/32
                        u,v=math.cos(a),math.sin(a)
                        if layer==0:
                            edge=max(abs(u),abs(v))
                            angle=center_angle+(math.pi/8)*u/edge
                            r=.214+.063*v/edge
                            depth=1.278-.026*math.sin(math.pi*(r-.151)/.126)
                        else:
                            angle=center_angle+(.192 if layer==1 else .169)*u
                            r=.220+(.036 if layer==1 else .032)*v
                            depth=1.255 if layer==1 else 1.237
                        vertices.append((side*(depth-recess),y+r*math.cos(angle),.51+r*math.sin(angle)))
                for row in [base,base+32]:
                    for j in range(32):
                        k=(j+1)%32
                        face=(row+j,row+k,row+32+k,row+32+j)
                        faces.append(face if side<0 else face[::-1])
            mesh=bpy.data.meshes.new("Pierced steel centre")
            mesh.from_pydata(vertices,[],faces)
            mesh.materials.append(wheel_finish)
            for face in mesh.polygons: face.use_smooth=True
            dish=bpy.data.objects.new("Alloy wheel ventilated dish",mesh)
            bpy.context.collection.objects.link(dish)
            dish.parent=root
            cylinder("Brake disc",(side*(1.205-recess),y,.51),.268,.028,DARK,root=root)
            profile_loft("Alloy wheel bolt flange",rings([(1.278-recess,.151),(1.285-recess,.095)]),wheel_finish,root)
            if y < 0:
                profile_loft("Front axle hub cover",rings([(1.283,.105),(1.309,.106),
                    (1.337,.092),(1.345,.066),(1.346,.025)]),wheel_finish,root)
            else:
                cylinder("Center cap",(side*(1.296-recess),y,.51),.105,.082,DARK,root=root)
            bolts = []
            for i in range(10):
                angle=math.tau*i/10
                bolts.append(cylinder("Wheel bolt",(side*(1.292-recess),y+.139*math.cos(angle),.51+.139*math.sin(angle)),
                                      .018,.034,stud_finish,vertices=6,root=root,bevel_segments=1))
            bpy.ops.object.select_all(action="DESELECT")
            for bolt in bolts:
                bolt.select_set(True)
            bpy.context.view_layer.objects.active = bolts[0]
            bpy.ops.object.join()
            bolts[0].name = "Wheel bolt set"
            arch=[]
            for i in range(41):
                angle=.075+(math.pi-.15)*i/40
                arch.append([(side*d,y+r*math.cos(angle),.51+r*math.sin(angle))
                             for d,r in ((1.02,.549),(1.268,.549),(1.291,.556),
                                         (1.295,.573),(1.28,.588),(1.15,.600),(1.02,.583))])
            profile_loft("Wheel arch moulding",arch,DARK,root)
            # Wrap the liner over the tread with shallow pressed ribs and a returned lip.
            liner = []
            for index in range(65):
                # Set the end caps back from the moulding ends.
                angle = .104+(math.pi-.208)*index/64
                # The outer return meets the inner edge of the moulding.
                cross_section = [
                    (.734,.560), (.746,.546), (.851,.546),
                    (.874,.554), (.909,.555), (.932,.548), (.987,.548),
                    (1.004,.554), (1.027,.567), (1.038,.576),
                    (1.020,.584), (.989,.576), (.917,.569), (.748,.569),
                ]
                liner.append([(side*depth,y+radius*math.cos(angle),.51+radius*math.sin(angle))
                              for depth,radius in cross_section])
            profile_loft("Pumper moulded wheelhouse liner",liner,wheelhouse_finish,root,unwrap=True)

            cube("Mud flap",(side*1.14,y+.564,.421),(.259,.026,.25),RUBBER,.011,root)
            cube("Mud flap chassis bracket",(side*1.058,y+.575,.601),(.062,.053,.167),DARK,.008,root)
            cube("Mud flap clamp strip",(side*1.14,y+.582,.532),(.254,.019,.044),DARK,.006,root)
            for x in (1.046,1.14,1.234):
                bolt = cylinder("Mud flap clamp bolt",(side*x,y+.595,.532),.010,.010,
                                stud_finish,False,6,root)
                bolt.rotation_euler.x = math.pi/2

def lights(root, center_y=-0.85, z=2.68, length=1.15):
    cube("Roof light bar housing", (0, center_y, z), (length, 0.16, 0.19), DARK, 0.055, root)
    for x, name, mat in ((-length * 0.31, "FlashBlue_Left", BLUE_LAMP), (length * 0.31, "FlashRed_Right", BLUE_LAMP)):
        cube(name, (x, center_y - 0.01, z + 0.035), (length * 0.29, 0.19, 0.15), mat, 0.055, root)
    for x in (-0.47, 0.47):
        cube("Forward scene light", (x, center_y - 0.025, z + 0.09), (0.12, 0.06, 0.17), HEADLAMP, 0.035, root)

def markings(root, text, color=BLACK, z=1.4, y=0.1, side_offset=1.1, size=0.27):
    for side in (-1, 1):
        text_obj("Side identity", text, (side * side_offset, y, z), size, color, side, root)

def unwrap_ambulance_cab_shell(shell):
    # The painted shell uses a uniform finish. Unwrap the trimmed shell, including the cut faces.
    bpy.ops.object.select_all(action="DESELECT")
    shell.select_set(True)
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")


def fit_ambulance_cab(root, shell):
    """Recess the front footwells while keeping the bonnet and outer sills continuous."""
    cutter = cube("Front cabin opening tool", (0, -1.02, 1.30),
                  (1.72, 1.62, .96), DARK, .045, root)
    bpy.context.view_layer.objects.active = shell
    opening = shell.modifiers.new("Front cabin and footwell", "BOOLEAN")
    opening.operation = "DIFFERENCE"
    opening.solver = "EXACT"
    opening.object = cutter
    bpy.ops.object.modifier_apply(modifier=opening.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
    unwrap_ambulance_cab_shell(shell)

    fabric = material("Ambulance slate seat fabric", (.10, .13, .15), 0, .87)
    trim = material("Ambulance cabin moulding", (.034, .044, .053), 0, .75)
    rubber = material("Ambulance nonslip footwell", (.046, .051, .054), 0, .92)
    cube("Ambulance cabin floor", (0, -1.02, .83), (1.69, 1.58, .045), rubber, .012, root)
    for side in (-1, 1):
        x = side * .50
        cube("Ambulance seat pedestal", (x, -.93, 1.006), (.29, .31, .315), trim, .026, root)
        cube("Ambulance seat cushion", (x, -.93, 1.172), (.44, .42, .112), fabric, .042, root)
        back = cube("Ambulance seat backrest", (x, -.72, 1.435), (.43, .125, .48), fabric, .045, root)
        back.rotation_euler.x = -.105
        cube("Ambulance seat head restraint", (x, -.67, 1.744), (.26, .10, .145), fabric, .034, root)
        for offset in (-.105, .105):
            cube("Ambulance seat rail", (x + offset, -.93, 1.106), (.038, .38, .031),
                 trim, .008, root)
    cube("Ambulance dashboard", (0, -1.68, 1.454), (1.69, .28, .155), trim, .045, root)
    cube("Ambulance instrument hood", (.50, -1.63, 1.546), (.40, .185, .091),
         trim, .027, root)
    bpy.ops.mesh.primitive_torus_add(major_radius=.159, minor_radius=.017,
                                    major_segments=40, minor_segments=10,
                                    location=(.50,-1.30,1.486), rotation=(math.radians(65),0,0))
    wheel = bpy.context.object
    wheel.name = "Ambulance steering rim"
    wheel.parent = root
    wheel.data.materials.append(trim)
    for face in wheel.data.polygons:
        face.use_smooth = True
    cube("Ambulance steering hub", (.50,-1.30,1.486), (.29,.058,.050), trim, .017, root)
    fit_ambulance_steering_column(root, trim)


def fit_ambulance_steering_column(root, trim):
    start = Vector((.50,-1.65,1.426))
    end = Vector((.50,-1.307,1.487))
    axis = end - start
    shaft = cylinder("Ambulance steering column", (start+end)*.5, .036, axis.length,
                     trim, axis_x=False, vertices=24)
    shaft.rotation_mode = "QUATERNION"
    shaft.rotation_quaternion = axis.to_track_quat("Z", "Y")
    attach(shaft, root)
    cube("Ambulance steering column shroud", (.50,-1.61,1.433), (.104,.13,.087),
         trim, .021, root)


def make_ambulance():
    root = bpy.data.objects.new("Ambulans | Pickup 9310", None)
    bpy.context.collection.objects.link(root)
    yellow = material("Ambulans citrongul", (0.47, 0.55, 0.068), 0.06, 0.34)
    orange = material("Orange frontreflex",(.98,.16,.012),.08,.31)
    front_chrome = material("Polished front chrome",(.86,.89,.92),.94,.16)
    glass = material("Röktonat glas", (0.018, 0.042, 0.056), 0.36, 0.13)
    mirror_glass = material("Ambulance mirror glass",(.42,.51,.56),.88,.14)
    cab_gap = material("Hyttens karossfog",(.12,.15,.043),0,.65)
    hatch_seal = material("Vårdmodulens lucktätning", (.031, .046, .025), .02, .74)
    hinge_metal = material("Vårdskåpets borstade gångjärnsstål", (.38,.42,.45), .72, .39)
    side_lettering = material("Ambulansdekalens blå folie", (.053, .235, .57), .06, .55, .08)
    running_light = material("Varselljusets vita diffusor",(.84,.91,.96),.04,.25,.55)
    optical_glass = material("Ambulance projector optic",(.28,.39,.45),.10,.14)
    lamp_cover = material("Ambulance clear headlamp cover",(.78,.87,.91),.0,.085)
    lamp_cover_bsdf = next(node for node in lamp_cover.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    lamp_cover_bsdf.inputs["Alpha"].default_value = .15

    def box(name, loc, dims, mat, radius=0.025):
        return cube(name, loc, dims, mat, radius, root)

    def wheel_cut(shell, y):
        bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=0.54, depth=3,
            location=(0, y, 0.47), rotation=(0, math.pi / 2, 0))
        cutter = bpy.context.object
        modifier = shell.modifiers.new("Hjulhus", "BOOLEAN")
        modifier.object = cutter
        modifier.operation = "DIFFERENCE"
        bpy.context.view_layer.objects.active = shell
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(cutter, do_unlink=True)

    box("Ram", (0,0,0.6), (1.45,5.9,0.19), BLACK)
    nose = mesh_from_rings("Huv och dörrplåt", [
        (-3.18,.84,.59,1.15,1.25), (-3.07,.98,.53,1.30,1.36),
        (-2.65,1.01,.50,1.35,1.40), (-1.97,1.02,.50,1.37,1.42),
        (-.28,1.01,.50,1.40,1.44)], yellow, root)
    wheel_cut(nose,-2.05)
    fit_ambulance_cab(root, nose)
    # The sloped windscreen and the front door glass share a narrow painted
    # A-pillar. Each belt follows the same aperture around both cab corners.
    vertices,faces,slots=[],[],[]
    for t in (0,.065,.12,.85,.92,1):
        front=-2.02+.73*t
        rear=-.29-.12*t
        half=.973-.112*t
        perimeter=[(0,front-.052),(.84*half,front),(.95*half,front+.038),
                   (half,front+.115),(half,rear-.13),(half*.98,rear),
                   (-half*.98,rear),(-half,rear-.13),(-half,front+.115),
                   (-.95*half,front+.038),(-.84*half,front)]
        base=len(vertices)
        for x,y in perimeter:
            z=1.405+.711*t+.033*(1-(x/half)**2)*t
            vertices.append((x,y,z))
        n=len(perimeter)
        if base:
            for k in range(n):
                q=(k+1)%n
                faces.append((base-n+k,base-n+q,base+q,base+k))
                slots.append(int(.12<t<=.92 and k in (0,1,3,7,9,10)))
    faces.append(tuple(range(len(vertices)-n,len(vertices))))
    slots.append(0)
    mesh=bpy.data.meshes.new("Hyttens glas och stolpar")
    mesh.from_pydata(vertices,[],faces)
    for finish in (yellow,glass):
        mesh.materials.append(finish)
    mesh.polygons.foreach_set("material_index",slots)
    cabin=bpy.data.objects.new("Förarhytt",mesh)
    bpy.context.collection.objects.link(cabin)
    cabin.parent=root
    def windscreen_point(x, z, clearance):
        hit, point, normal, _ = cabin.ray_cast((x,-3,z),(0,1,0))
        if not hit:
            raise ValueError("Ambulance wiper outside windscreen")
        return point + normal * clearance

    for side, x in (("left",-.53),("right",.16)):
        mount = windscreen_point(x,1.487,.014)
        spindle = cylinder("Windscreen wiper spindle " + side,mount,.024,.022,
                           RUBBER,axis_x=False,vertices=24,root=root)
        spindle.rotation_euler.x = math.pi * .75
        edge = [windscreen_point(x+dx,z,.013) for dx,z in
                ((.027,1.521),(.16,1.526),(.31,1.529),(.48,1.533))]
        rail = [point + Vector((0,-.007,.007)) for point in edge]
        pipe("Windscreen wiper rubber edge " + side,edge,.006,RUBBER,root)
        pipe("Windscreen wiper blade rail " + side,rail,.005,DARK,root)
        pipe("Windscreen wiper arm " + side,
             [mount,mount+Vector((.048,-.019,.045)),rail[1].lerp(rail[2],.5)],
             .008,DARK,root)

    # Raised modules are visible above the box body from the chase camera.
    for y in (.06, 2.77):
        for side in (-1, 1):
            x = .75*side
            box("Beacon mounting foot", (x,y,2.624), (.40,.21,.075), RUBBER, .024)
            box("Cobalt polycarbonate casing", (x,y,2.712), (.46,.24,.145), POLICE_BLUE,.045)
            phase = "FlashBlue" if side < 0 else "FlashRed"
            box(phase+"_RoofBeacon", (x,y,2.735), (.47,.25,.124), BLUE_LAMP,.040)
    # The module fairing projects over the roof at the front of the box.
    fairing=[]
    for y,w,base,top in ((-1.27,.76,2.164,2.183),(-1.18,.88,2.148,2.29),
                         (-.98,.95,2.14,2.445),(-.68,1.018,2.136,2.547),
                         (-.37,1.06,2.132,2.587),(-.212,1.077,2.13,2.598)):
        fairing.append([(x*w,y,base+(top-base)*h) for x,h in
                        ((-.90,0),(-1,.18),(-.99,.68),(-.91,.94),
                         (-.66,1),(.66,1),(.91,.94),(.99,.68),(1,.18),(.90,0))])
    fairing_shell = profile_loft("Vårdmodulens taköverhäng",fairing,yellow,root)
    fairing_joint = material("Taköverhängets foglist",(.086,.101,.048),0,.66)
    joint_path = [
        Vector(front).lerp(Vector(back), .45)
        for front, back in zip(fairing[-2][1:-1], fairing[-1][1:-1])
    ]
    pipe("Taköverhängets fog mot vårdmodulen",joint_path,.009,fairing_joint,root)
    optics_finish = material("Takpanelens röktonade optik",(.027,.050,.073),.24,.26)
    for side in (-1,1):
        vertices, faces = [], []
        columns = 25
        for row in range(13):
            fraction = row / 12
            for column in range(columns):
                across = column / (columns - 1)
                x = side * (.018 + .811 * across)
                swept_edge = .095 * across**4
                y = -1.182 + swept_edge + .225 * fraction
                hit, point, normal, _ = fairing_shell.ray_cast((x,y,3),(0,0,-1))
                if not hit:
                    raise ValueError("Roof optics panel outside the ambulance fairing")
                vertices.append(point + normal * .003)
                if row and column:
                    i = len(vertices) - 1
                    face = (i-columns-1, i-columns, i, i-1)
                    faces.append(face if side > 0 else face[::-1])
        mesh = bpy.data.meshes.new("Taköverhängets optikpanel")
        mesh.from_pydata(vertices, [], faces)
        mesh.materials.append(optics_finish)
        optics = bpy.data.objects.new("Taköverhängets optikpanel", mesh)
        bpy.context.collection.objects.link(optics)
        optics.parent = root
    def rear_outline(x,y,z,width,height,radius):
        outline = []
        for sx,sz,start in ((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
            for k in range(7):
                ang = math.radians(start+15*k)
                outline.append((x+sx*(width/2-radius)+radius*math.cos(ang),y,
                                z+sz*(height/2-radius)+radius*math.sin(ang)))
        return outline

    cell = box("Vårdmodul", (0,1.42,1.56), (2.21,3.35,2.1), yellow,.075)
    wheel_cut(cell,1.77)
    # Open the body shell behind the separate rear doors.
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0,1.62,1.615))
    void = bpy.context.object
    void.dimensions = (1.66,3.04,1.71)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    cavity = cell.modifiers.new("Patient compartment cavity", "BOOLEAN")
    cavity.object = void
    cavity.operation = "DIFFERENCE"
    bpy.context.view_layer.objects.active = cell
    bpy.ops.object.modifier_apply(modifier=cavity.name)
    bpy.data.objects.remove(void, do_unlink=True)
    interior = material("Patient compartment lining", (.69,.76,.76), .05,.54)
    box("Patient compartment floor", (0,1.60,.775), (1.65,2.95,.052), DARK,.006)
    box("Patient compartment bulkhead", (0,.145,1.61), (1.65,.061,1.62), interior,.012)
    for side in (-1,1):
        box("Patient compartment wall liner", (side*.812,1.58,1.60), (.036,2.82,1.59), interior,.013)
        box("Wheel arch enclosure", (side*.752,1.77,.884), (.151,1.02,.235), interior,.047)
        x = -.19 + side*.24
        box("Stretcher guide rail", (x,1.76,.830), (.115,2.28,.074), METAL,.012)
        box("Rail guide groove", (x,1.76,.868), (.043,2.15,.008), DARK,.004)
        for y in (.70,1.40,2.12,2.80):
            cylinder("Stretcher rail bolt", (x+.041,y,.869), .011,.007,
                     METAL,False,6,root)
    for y in (.92,2.52):
        box("Cot lock base", (-.19,y,.828), (.31,.19,.067), PAINT_RED,.012)
        for side in (-1,1):
            box("Cot latch jaw", (-.19+side*.075,y,.900), (.059,.124,.105), DARK,.012)
            box("Cot latch hook", (-.19+side*.051,y,.946), (.094,.063,.029), DARK,.010)
        box("Cot lock release paddle", (-.19,y+.105,.868), (.115,.085,.028), PAINT_RED,.009)
    box("Medical supplies cabinet", (.615,1.18,1.205), (.353,1.32,.81), interior,.023)
    for z in (.99,1.20,1.41):
        box("Cabinet drawer seal", (.435,1.18,z), (.020,1.25,.182), DARK,.009)
        box("Cabinet drawer", (.418,1.18,z), (.022,1.216,.154), PAINT_WHITE,.010)
        box("Recessed cabinet latch", (.403,1.10,z), (.020,.17,.054), DARK,.010)
        box("Cabinet latch paddle", (.389,1.10,z), (.018,.118,.020), METAL,.006)
        box("Cabinet label holder", (.401,1.37,z), (.013,.20,.049), METAL,.006)
        box("Cabinet label insert", (.392,1.37,z), (.008,.173,.035), PAINT_WHITE,.003)
    for side in (-1,1):
        for row in range(2):
            for col in range(4):
                if (row+col)%2: continue
                y = .20 + col*.81
                panel = box("Reflexfält", (side*1.106,y,.77+row*.35), (.008,.80,.35), PAINT_GREEN,.002)
                if abs(y-1.77)<.95: wheel_cut(panel,1.77)
            # Cast the decal onto the stamped door. The top course is forward
            # and the lower course aft, as on unit 3 26-9310.
            vertices,faces=[],[]
            for j in range(13):
                z=.615+row*.366+j*.362/12
                for k in range(9):
                    y=-.963-row*.542+k*.535/8
                    hit,point,normal,_=nose.ray_cast((side*2,y,z),(-side,0,0))
                    if not hit:
                        raise ValueError("Door marking outside pickup body")
                    vertices.append(point+normal*.003)
                    if j and k:
                        i=j*9+k
                        face=(i-10,i-9,i,i-1)
                        faces.append(face if side>0 else face[::-1])
            mesh=bpy.data.meshes.new("Formskuren dörrreflex")
            mesh.from_pydata(vertices,[],faces)
            mesh.materials.append(PAINT_GREEN)
            decal=bpy.data.objects.new("Dörrreflex",mesh)
            bpy.context.collection.objects.link(decal)
            decal.parent=root
        def side_outline(y,z,w,h,r,depth):
            return [(side*depth,u,v) for u,_,v in rear_outline(y,0,z,w,h,r)]
        window=[side_outline(1.62,2.02,w,h,r,d) for w,h,r,d in
                ((.87,.458,.077,1.104),(.866,.455,.076,1.117),
                 (.850,.438,.067,1.124),(.814,.404,.057,1.124),
                 (.803,.395,.054,1.116))]
        profile_loft("Vårdfönstrets gummilist",window,RUBBER,root,close_ends=False)
        profile_loft("Vårdfönstrets välvda glas",[window[-1],
            side_outline(1.62,2.02,.74,.345,.051,1.121),
            side_outline(1.62,2.02,.56,.23,.047,1.124)],glass,root)
        for left,right,latch in ((.03,.79,.64),(2.36,3.00,2.83)):
            mid=(left+right)*.5
            width=right-left
            frame=[side_outline(mid,1.445,width-dw,1.08-dw,r,d) for dw,r,d in
                   ((0,.024,1.112),(.005,.022,1.118),(.025,.014,1.118))]
            profile_loft("Luckans kantfog",frame,hatch_seal,root,close_ends=False)
            lock=[side_outline(latch,1.45,w,h,r,d) for w,h,r,d in
                  ((.121,.093,.017,1.107),(.121,.093,.017,1.122),
                   (.100,.072,.011,1.125),(.093,.064,.010,1.116))]
            profile_loft("Lucklåsets infattning",lock,BLACK,root,unwrap=True)
            pull_sections = [
                [(side*(depth+dx),latch+offset,1.458+dz) for dx,dz in (
                    (-.004,-.006),(.003,-.006),(.007,-.002),(.007,.005),
                    (.003,.008),(-.004,.008),
                )]
                for offset,depth in ((-.037,1.118),(-.028,1.124),
                                     (.028,1.124),(.037,1.118))
            ]
            profile_loft("Luckans dragspak",pull_sections,hinge_metal,root,unwrap=True)
            cylinder("Lucklåsets låscylinder",(side*1.120,latch,1.429),
                .009,.009,hinge_metal,vertices=16,root=root)
            box("Lucklåsets nyckelspår",(side*1.125,latch,1.429),
                (.003,.0035,.010),BLACK,.001)
            for height in (1.087,1.807):
                parts = []
                for offset in (-.032,.032):
                    parts.append(box("Gångjärnsblad",(side*1.118,left+offset,height),
                                     (.018,.053,.064),hinge_metal,.006))
                    for bolt_z in (-.017,.017):
                        parts.append(cylinder("Gångjärnsskruv",
                            (side*1.129,left+offset,height+bolt_z),
                            .006,.009,DARK,vertices=8,root=root))
                for pin_z,depth in [(-.024,.020),(0,.025),(.024,.020)]:
                    parts.append(cylinder("Gångjärnsled",(side*1.132,left,height+pin_z),
                        .016,depth,hinge_metal,axis_x=False,vertices=16,root=root))
                parts.append(cylinder("Gångjärnstapp",(side*1.132,left,height),
                    .007,.073,DARK,axis_x=False,vertices=12,root=root))

                # Batch a complete hinge while leaving each mounting assembly distinct.
                bpy.ops.object.select_all(action="DESELECT")
                for index,part in enumerate(parts):
                    column,row=index%4,index//4
                    for loop in part.data.uv_layers.active.data:
                        loop.uv=((column+.06+.88*loop.uv.x)/4,(row+.06+.88*loop.uv.y)/3)
                    part.select_set(True)
                bpy.context.view_layer.objects.active=parts[0]
                bpy.ops.object.join()
                parts[0].name="Vårdluckans gångjärn"
        for i in range(14):
            if i in (4,5,6):
                continue
            box("Övre reflex",(side*1.109,-.10+i*.23,2.49),(.009,.18,.075),PAINT_GREEN,.003)
        # Flat printed artwork on the module: six broad arms with a white
        # keyline and the staff and serpent centred above the service hatch.
        def side_decal(name,points,depth,finish):
            mesh=bpy.data.meshes.new(name)
            mesh.from_pydata([(side*depth,.36+side*u,2.19+v) for u,v in points],
                             [],[tuple(range(len(points)))])
            if mesh.polygons[0].normal.x*side<0:
                mesh.flip_normals()
            mesh.materials.append(finish)
            obj=bpy.data.objects.new(name,mesh)
            bpy.context.collection.objects.link(obj)
            obj.parent=root
        for scale,depth,finish in ((1,1.112,PAINT_WHITE),(.91,1.114,POLICE_BLUE)):
            star=[]
            for arm in range(6):
                angle=arm*math.tau/6
                for u,v in ((.049,.174),(-.049,.174),(-.049,.085)):
                    star.append((scale*(u*math.cos(angle)-v*math.sin(angle)),
                                 scale*(u*math.sin(angle)+v*math.cos(angle))))
            side_decal("Sjukvårdsstjärna",star,depth,finish)
        side_decal("Vårdsymbolens stav",[(-.005,-.107),(.005,-.107),
                   (.006,.108),(-.006,.108)],1.116,PAINT_WHITE)
        serpent=[]
        for i in range(25):
            t=i/24
            serpent.append((.025*(.55+.45*t)*math.sin(2.8*math.pi*t),-.085+.173*t))
        side_decal("Vårdsymbolens orm",[(u-.005,v) for u,v in serpent]+
                   [(u+.005,v) for u,v in reversed(serpent)],1.118,PAINT_WHITE)
        # Unit IDs are printed vinyl on the patient compartment.
        number=text_obj("Enhetsnummer på vårdmodul","3 26-9310",
                        (side*1.116,1.05,2.449),.121,PAINT_GREEN,-side,root,flat=True)
        extents=[v.co.x for v in number.data.vertices]
        number.location.y-=side*(min(extents)+max(extents))*.5
        label = text_obj("Ambulansdekal","AMBULANS",(side*1.123,1.54,1.58),.185,side_lettering,-side,root)
        label.data.transform(__import__("mathutils").Matrix.Translation((-sum(v.co.x for v in label.data.vertices)/len(label.data.vertices),0,0)))
        door_outline = [Vector((y,z)) for y,z in (
            (-1.70,1.385),(-1.60,1.14),(-1.45,.61),(-1.35,.554),
            (-.49,.554),(-.412,.612),(-.392,1.385))]
        seam_vertices, seam_faces = [], []
        for start,end in zip(door_outline,door_outline[1:]):
            offset = (end-start).orthogonal().normalized()*.004
            for step in range(13):
                center = start.lerp(end,step/12)
                for edge in (center-offset,center+offset):
                    hit,point,_,_ = nose.ray_cast((side*2,edge.x,edge.y),(-side,0,0))
                    if not hit:
                        raise ValueError("Cab door seam outside pickup body")
                    seam_vertices.append(point+Vector((side*.0045,0,0)))
                if step:
                    i = len(seam_vertices)-2
                    seam_faces.append((i-2,i-1,i+1,i))
        mesh = bpy.data.meshes.new("Hyttdörrens karossfog")
        mesh.from_pydata(seam_vertices,[],seam_faces)
        if mesh.polygons[0].normal.x*side < 0:
            mesh.flip_normals()
        mesh.materials.append(cab_gap)
        seam = bpy.data.objects.new("Hyttdörrens karossfog",mesh)
        bpy.context.collection.objects.link(seam)
        seam.parent = root
        box("Spegelfästets packning",(side*.948,-1.68,1.477),(.035,.128,.105),RUBBER,.014)
        box("Spegelarm",(side*1.059,-1.68,1.494),(.245,.068,.061),BLACK,.020)
        box("Spegelarmens led",(side*1.171,-1.68,1.526),(.088,.081,.096),BLACK,.022)
        box("Backspegelns hus",(side*1.177,-1.679,1.669),(.180,.150,.301),BLACK,.041)
        box("Spegelreflexens infattning",(side*1.177,-1.751,1.565),
            (.160,.020,.045),BLACK,.009)
        box("Orange spegelreflex",(side*1.177,-1.763,1.565),
            (.142,.010,.031),orange,.006)
        box("Spegelglasens gummilist",(side*1.177,-1.604,1.669),(.157,.019,.268),RUBBER,.024)
        box("Huvudspegelns glas",(side*1.177,-1.591,1.709),(.133,.012,.165),mirror_glass,.017)
        box("Vidvinkelspegelns glas",(side*1.177,-1.591,1.583),(.133,.012,.065),mirror_glass,.013)
        _, handle_contact, _, _ = nose.ray_cast((side*2,-.57,1.32),(-side,0,0))
        handle_x = handle_contact.x
        box("Dörrhandtagets packning",(handle_x+side*.006,-.57,1.32),
            (.025,.226,.073),RUBBER,.012)
        for handle_y in (-.653,-.485):
            box("Dörrhandtagets stöd",(handle_x+side*.022,handle_y,1.323),
                (.031,.033,.048),BLACK,.008)
        box("Dörrhandtagets grepp",(handle_x+side*.037,-.57,1.326),
            (.024,.173,.026),BLACK,.008)
        cylinder("Dörrens låscylinder",(handle_x+side*.020,-.466,1.296),
                 .011,.020,METAL,vertices=16,root=root)
        box("Fotstegets bärprofil",(side*.992,-.99,.466),(.275,1.31,.066),METAL,.022)
        box("Fotstegets halkskydd",(side*1.024,-.99,.505),(.195,1.22,.019),RUBBER,.009)
        for rib in range(13):
            box("Fotstegets greppkant",(side*1.023,-1.53+rib*.09,.518),
                (.149,.015,.009),DARK,.004)
        for support_y in (-1.425,-.565):
            box("Fotstegets konsol",(side*.864,support_y,.428),(.29,.079,.069),DARK,.012)
        for end_y in (-1.62,-.36):
            box("Fotstegets ändstycke",(side*.994,end_y,.464),(.274,.071,.072),BLACK,.018)
        front_arch = []
        front_liner = []
        for i in range(49):
            theta = .15 + (math.pi-.30)*i/48
            dy, dz = math.cos(theta), math.sin(theta)
            hit, lip, _, _ = nose.ray_cast((side*1.5,-2.05+.57*dy,.47+.57*dz),(-side,0,0))
            if not hit:
                raise ValueError("Front wheel trim misses ambulance fender")
            outer = abs(lip.x)
            front_arch.append([(side*(outer+depth),-2.05+r*dy,.47+r*dz)
                               for depth,r in ((-.019,.537),(.005,.537),(.016,.546),
                                               (.019,.569),(.008,.585),(-.011,.583))])
            front_liner.append([(side*depth,-2.05+r*dy,.47+r*dz)
                                for depth,r in ((.728,.534),(outer-.013,.534),
                                                (outer-.013,.543),(.728,.543))])
        profile_loft("Främre skärmkant",front_arch,RUBBER,root)
        profile_loft("Innerskärm fram",front_liner,RUBBER,root)
        profile_loft("Hjulhusets innervägg",[
            [(side*depth,-2.05+.541*math.cos(theta),.47+.541*math.sin(theta))
             for theta in (.15+(math.pi-.30)*i/48 for i in range(49))]
            for depth in (.721,.734)
        ],RUBBER,root)
        # The module arch has a moulded lip that returns inside the wheel
        # opening. The deeper rear splash flap sits inboard of the trim.
        arch=[]
        liner=[]
        for i in range(49):
            theta=.065+(math.pi-.130)*i/48
            ring=[]
            for radius,depth in ((.537,1.025),(.530,1.094),(.532,1.119),
                                 (.541,1.131),(.566,1.133),(.588,1.118),
                                 (.592,1.102),(.573,1.099)):
                y=1.77+radius*math.cos(theta)
                z=.47+radius*math.sin(theta)
                ring.append((side*depth,y,z))
            arch.append(ring)
            liner.append([(side*depth,1.77+r*math.cos(theta),.47+r*math.sin(theta))
                          for depth,r in ((.752,.525),(1.09,.525),(1.09,.536),(.752,.536))])
        profile_loft("Innerskärm bak",liner,RUBBER,root)
        profile_loft("Vårdmodulens skärmkant",arch,RUBBER,root)
        flap=[]
        for z,y,width in ((.253,2.361,.095),(.263,2.361,.129),
                          (.362,2.343,.133),(.515,2.324,.137),(.550,2.321,.129)):
            flap.append([(side*(.957+dx*width),y+dy,z)
                         for dx,dy in ((-1,-.011),(1,-.011),(1,.011),(-1,.011))])
        profile_loft("Stänkskydd bak",flap,RUBBER,root)
        for y in (-2.05,1.77):
            def axle_rings(profile):
                return [[(side*depth,y+radius*math.cos(i*math.tau/64),
                          .47+radius*math.sin(i*math.tau/64)) for i in range(64)]
                        for depth,radius in profile]
            tire=[(.80,.292),(.787,.346),(.796,.409),(.817,.452),
                  (.838,.470),(.856,.470),(.874,.470),(.880,.460),(.887,.470),
                  (.930,.470),(.974,.470),(.981,.460),(.988,.470),(1.015,.470),
                  (1.044,.470),(1.065,.451),(1.087,.403),(1.094,.346),(1.082,.292)]
            tread_rings = []
            # Offset the slots across the crown so the three ribs have staggered blocks.
            for depth,radius in tire+[tire[0]]:
                tread_depth = .009 if radius >= .470 else (.004 if .450 <= radius <= .453 else 0)
                rib_offset = 0 if depth < .880 else (.46 if depth < .981 else 0)
                skew = (depth-.93)*3.8 + rib_offset if tread_depth else 0
                ring = []
                for block in range(48):
                    for offset,cut in ((0,0),(.08,1),(.21,1),(.29,0),(.63,0)):
                        angle = (block+offset+skew)*math.tau/48
                        radial = radius-cut*tread_depth
                        ring.append((side*depth,y+radial*math.cos(angle),.47+radial*math.sin(angle)))
                tread_rings.append(ring)
            profile_loft("Däck",tread_rings,RUBBER,root,close_ends=False)
            rim=profile_loft("Aluminiumfälg",axle_rings([(.998,.274),(1.065,.293),
                (1.084,.300),(1.094,.292),(1.091,.279),(1.073,.261),
                (1.059,.228),(1.065,.183),(1.091,.148),(1.095,.103)]),METAL,root)
            for i in range(8):
                angle=i*math.tau/8
                hole_y=y+.219*math.cos(angle)
                hole_z=.47+.219*math.sin(angle)
                bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=.044,depth=.18,
                    location=(side*1.055,hole_y,hole_z),rotation=(0,math.pi/2,0))
                punch=bpy.context.object
                cut=rim.modifiers.new("Ventilationshål","BOOLEAN")
                cut.object=punch
                cut.operation="DIFFERENCE"
                bpy.context.view_layer.objects.active=rim
                bpy.ops.object.modifier_apply(modifier=cut.name)
                bpy.data.objects.remove(punch,do_unlink=True)
                cylinder("Wheel bolt",(side*1.100,y+.122*math.cos(angle),
                    .47+.122*math.sin(angle)),.018,.029,DARK,vertices=6,root=root)
            profile_loft("Brake disc",axle_rings([
                (.962,.119),(.962,.249),(.968,.256),(.981,.256),
                (.984,.247),(.984,.142),(1.014,.129),(1.014,.102),
            ]),METAL,root)
            box("Ambulance brake caliper",(side*.987,y+.228,.552),
                (.093,.071,.123),DARK,.018)
            box("Ambulance brake caliper bridge",(side*1.028,y+.232,.552),
                (.018,.054,.074),METAL,.008)
            # Fit the valve on the outer lip between two ventilation holes.
            valve_angle = math.pi/8
            radial = Vector((0,math.cos(valve_angle),math.sin(valve_angle)))
            valve_base = Vector((side*1.087,y,.47)) + radial*.279
            valve_axis = (Vector((side,0,0)) - .64*radial).normalized()
            for name,radius,length,offset,finish in (
                ("Tire valve grommet",.011,.010,.002,RUBBER),
                ("Tire valve stem",.005,.028,.017,METAL),
                ("Tire valve cap",.007,.012,.034,DARK),
            ):
                valve = cylinder(name,valve_base+valve_axis*offset,radius,length,finish,
                                 axis_x=False,vertices=16,root=root)
                valve.rotation_euler = valve_axis.to_track_quat('Z','Y').to_euler()
            cylinder("Wheel hub",(side*1.106,y,.47),.082,.066,METAL,root=root)
        # Wrap the stacked optical units around the front wing. Each
        # reflector opens toward the road with its bulb behind the rim.
        def lamp_loop(cx,cz,width,height,stand):
            ring=[]
            for i in range(32):
                a=math.tau*i/32
                c,sn=math.cos(a),math.sin(a)
                x=cx+width*.5*math.copysign(abs(c)**.43,c)
                z=cz+height*.5*math.copysign(abs(sn)**.43,sn)
                y=-3.185+.135*max(0,(x-.70)/.28)**2
                ring.append((side*x,y-stand,z))
            return ring
        profile_loft("Strålkastarhus",[
            lamp_loop(.737,1.065,w,h,d) for w,h,d in
            ((.407,.298,-.045),(.405,.298,.010),(.389,.285,.019))],BLACK,root,unwrap=True)
        profile_loft("Strålkastarhusets kromram", [
            lamp_loop(.708,1.065,w,h,d) for w,h,d in
            ((.344,.291,.013),(.343,.290,.024),(.337,.279,.032),
             (.322,.259,.032),(.320,.257,.020))
        ],front_chrome,root,close_ends=False, unwrap=True)
        profile_loft("Strålkastarnas kromavdelare", [
            lamp_loop(.708,1.064,w,h,d) for w,h,d in
            ((.322,.008,.016),(.322,.008,.048),(.312,.005,.051))
        ],front_chrome,root,unwrap=True)
        # A thin front shell leaves an air gap over the optical stack.
        cover_rings = [
            lamp_loop(.708,1.065,w,h,d) for w,h,d in
            ((.332,.270,.033),(.333,.271,.050),(.327,.265,.061),
             (.291,.235,.066),(.198,.160,.071),(.095,.076,.074))
        ]
        cover_shell = profile_loft("Ambulance headlamp molded cover",cover_rings,
                                   lamp_cover,root,close_ends=False)
        import bmesh
        shell_mesh = bmesh.new()
        shell_mesh.from_mesh(cover_shell.data)
        shell_mesh.verts.ensure_lookup_table()
        last = shell_mesh.verts[-32:]
        cap = shell_mesh.faces.new(last)
        bmesh.ops.triangulate(shell_mesh, faces=[cap])
        bmesh.ops.recalc_face_normals(shell_mesh,faces=list(shell_mesh.faces))
        shell_mesh.to_mesh(cover_shell.data)
        shell_mesh.free()
        thickness = cover_shell.modifiers.new("Polycarbonate thickness","SOLIDIFY")
        thickness.thickness = .002
        thickness.offset = 0.0
        bpy.context.view_layer.objects.active = cover_shell
        bpy.ops.object.modifier_apply(modifier=thickness.name)
        # Separate the front, back, and rim islands, including the thin edge faces.
        uv = cover_shell.data.uv_layers.new(name="Cover UV")
        grid_size = math.ceil(math.sqrt(len(cover_shell.data.polygons)))
        for face in cover_shell.data.polygons:
            column, row = face.index % grid_size, face.index // grid_size
            for index, loop in enumerate(face.loop_indices):
                angle = math.tau * index / len(face.loop_indices)
                uv.data[loop].uv = ((column+.5+.39*math.cos(angle))/grid_size,
                                    (row+.5+.39*math.sin(angle))/grid_size)
        for height in (.996,1.132):
            profile_loft("Skiktad reflektor",[
                lamp_loop(.708,height,w,h,d) for w,h,d in
                ((.308,.126,.019),(.307,.124,.035),(.301,.116,.044),
                 (.270,.098,.043),(.225,.084,.035),(.169,.071,.025),
                 (.078,.045,.023))],front_chrome,root,unwrap=True)
            profile_loft("Projektorlinsens mörka infattning",[
                lamp_loop(.708,height,w,h,d) for w,h,d in
                ((.145,.080,.024),(.144,.079,.035),(.128,.068,.039),
                 (.108,.056,.039),(.109,.057,.032))
            ],DARK,root,close_ends=False,unwrap=True)
            profile_loft("Strålkastarlins",[
                lamp_loop(.708,height,w,h,d) for w,h,d in
                ((.120,.064,.025),(.109,.060,.036),(.056,.037,.045))],optical_glass,root,unwrap=True)
        turn_signal=material("Bärnstensfärgat blinkersglas",(.91,.255,.012),.12,.23)
        for height in (.996,1.132):
            # The white guide runs below each projector and turns up beside it.
            guide_stations = [
                (.583,-.052,-.039),(.650,-.052,-.039),(.700,-.052,-.039),
                (.755,-.052,-.039),(.799,-.052,-.039),(.804,-.052,-.034),
                (.813,-.043,.032),(.820,-.036,.032),(.827,-.029,.032),
            ]
            profile_loft("Vinklat varselljus",[
                [(side*x,-3.185+.135*max(0,(x-.70)/.28)**2-depth,height+z)
                 for depth,z in ((.035,low),(.049,low),(.049,high),(.035,high))]
                for x,low,high in guide_stations
            ],running_light,root,unwrap=True)
        # Form the optical ribs within the lens mesh used by the blink animation.
        indicator_stations = [(-.128,.010,.027),(-.122,.019,.033)]
        for rib in range(-4,5):
            z = rib*.024
            indicator_stations.extend(((z-.009,.024,.034),
                                       (z,.024,.037),
                                       (z+.009,.024,.034)))
        indicator_stations.extend(((.122,.019,.033),(.128,.010,.027)))
        profile_loft("Front amber indicator",[
            [(side*x,-3.185+.135*max(0,(x-.70)/.28)**2-depth,1.067+z)
             for x,depth in (
                 (.905-width,.016),(.905-width,relief-.008),
                 (.905-width*.69,relief),(.905+width*.69,relief),
                 (.905+width,relief-.008),(.905+width,.016))]
            for z,width,relief in indicator_stations
        ],turn_signal,root,unwrap=True)
        bezel=box("Främre blåljusinfattning",(side*.64,-1.093,2.377),
                  (.285,.044,.106),BLACK,.018)
        bezel.rotation_euler.x=-.84
        # Place the lenses and captive screws on the sloping housing face.
        face_rotation = bezel.rotation_euler.to_matrix()
        face_origin = Vector((side*.64,-1.114,2.396))
        backplate = box("Blåljusets mörka bakstycke",face_origin,(.246,.013,.074),DARK,.009)
        backplate.rotation_euler = bezel.rotation_euler
        for module in range(4):
            center = face_origin + face_rotation @ Vector(((module-1.5)*.059,-.008,0))
            lens = box("FlashBlue_Module",center,(.051,.017,.058),BLUE_LAMP,.007)
            lens.rotation_euler = bezel.rotation_euler
        for x in (-.130,.130):
            center = face_origin + face_rotation @ Vector((x,-.008,0))
            screw = cylinder("Blåljuskassettens fästskruv",center,.005,.004,METAL,
                             axis_x=False,vertices=16,root=root)
            screw.rotation_euler = (face_rotation @ Vector((0,-1,0))).to_track_quat('Z','Y').to_euler()
    def rear_panel(name,x,y,z,width,height,radius,finish):
        outline=rear_outline(x,y,z,width,height,radius)
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(outline,[],[tuple(reversed(range(len(outline))))])
        mesh.materials.append(finish)
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent=root
        return obj

    def rear_vinyl(name, lines, depth, baseline, size, finish, *, header=False):
        # Keep individual cut letters on the flat door skins. Viewed from
        # behind, the reading direction runs towards decreasing Blender X.
        points, faces = [], []
        for body, alignment in lines:
            glyphs = text_obj(name, body, (0,0,0), size, finish, flat=True)
            data = glyphs.data
            xs = [v.co.x for v in data.vertices]
            offset = (min(xs)+max(xs))*.5
            if alignment == "left_door":
                offset = max(xs)+.046
            elif alignment == "right_door":
                offset = min(xs)-.046
            start = len(points)
            points.extend((offset-v.co.x, depth, baseline+v.co.y) for v in data.vertices)
            faces.extend(tuple(start+i for i in face.vertices) for face in data.polygons)
            bpy.data.objects.remove(glyphs, do_unlink=True)
            bpy.data.meshes.remove(data)
        if header:
            # Taper the reflective strips above the loading lights.
            for side in (-1, 1):
                start = len(points)
                points.extend((side*x, depth, z) for x,z in (
                    (.289,2.482), (.691,2.482), (.691,2.519), (.289,2.532)))
                indices = tuple(range(start, start+4))
                faces.append(indices[::-1] if side > 0 else indices)
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(points, [], faces)
        mesh.materials.append(finish)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = root

    seal = material("EPDM door seals",(.014,.020,.022),.04,.62)
    amber = material("Amber signal optic",(.88,.32,.024),.18,.23)
    for side in (-1,1):
        x=side*.412
        rear_panel("Bakdörrens tätning",x,3.099,1.51,.818,1.68,.068,seal)
        rings=[rear_outline(x,y,1.51,w,h,r) for y,w,h,r in
               ((3.100,.795,1.654,.059),(3.104,.789,1.647,.054),
                (3.109,.776,1.635,.053),(3.110,.755,1.614,.052))]
        profile_loft("Pressad dörrplåt",rings,yellow,root)
        rear_panel("Infattning vårdfönster",x,3.111,1.999,.603,.445,.079,seal)
        rear_panel("Tonat bakglas",x,3.115,1.999,.564,.406,.065,glass)
        for row in range(2):
            for col in range(2):
                if (row+col+int(side>0))%2==0:
                    rear_panel("Grön bakreflex",x+(col-.5)*.381,3.116,.885+row*.276,.378,.269,.009,PAINT_GREEN)
        for z in (.91,1.98):
            box("Gångjärnsblad",(side*.793,3.121,z),(.102,.023,.086),METAL,.012)
            for i in (-1,0,1):
                cylinder("Gångjärnstapp",(side*.827,3.146,z+i*.044),.021,.040,
                         DARK if i==0 else METAL,axis_x=False,vertices=16,root=root)
            for dz in (-.022,.022):
                screw=cylinder("Gångjärnsskruv",(side*.765,3.136,z+dz),
                               .008,.006,DARK,axis_x=False,vertices=8,root=root)
                screw.rotation_euler.x=math.pi/2
        lamp_x=side*.951
        profile_loft("Baklykta hållare",[
            rear_outline(lamp_x,y,1.09,w,h,r) for y,w,h,r in
            ((3.096,.191,.492,.048),(3.110,.195,.495,.050),
             (3.126,.183,.482,.045),(3.130,.173,.473,.040))],seal,root,unwrap=True)
        for z,finish in ((1.225,amber),(1.084,TAIL_LAMP),(.952,GLASS_HI)):
            profile_loft("Baklyktans krominfattning", [
                rear_outline(lamp_x,y,z,w,h,r) for y,w,h,r in (
                    (3.125,.169,.124,.021),(3.133,.170,.124,.021),
                    (3.137,.165,.119,.019),(3.138,.155,.108,.015),
                    (3.129,.152,.106,.014))
            ],front_chrome,root,close_ends=False,unwrap=True)
            # Cross sections curve around the outer corners. Microprisms on
            # the face catch glancing light across each sealed optical unit.
            rings=[]
            for j in range(37):
                u=j/18-1
                h=.0525*(1-.34*max(0,(abs(u)-.70)/.30)**2)
                bulge=.013*(1-u*u)
                prism=.0025*(j%3==1)
                rings.append([(lamp_x+u*.075,depth,z+v*h) for v,depth in
                    ((-1,3.129),(-.94,3.138+bulge),(-.73,3.141+bulge+prism),
                     (0,3.144+bulge+prism),(.73,3.141+bulge+prism),
                     (.94,3.138+bulge),(1,3.129))])
            name = "Rear indicator lens" if finish == amber else "Kombinationslykta"
            profile_loft(name,rings,finish,root,unwrap=True)
        rear_panel("Blåljuskassett",side*.884,3.101,2.45,.345,.131,.037,seal)
        rear_panel("Blå optik",side*.884,3.105,2.45,.295,.087,.023,glass)
        for i in range(4):
            rear_panel("FlashBlue_Rear",side*.884+(i-1.5)*.063,3.113,2.45,.045,.056,.010,BLUE_LAMP)
    rear_vinyl("Bakre ambulansmärkning", [("AMBU","left_door"), ("LANS","right_door")],
               3.112, 1.52, .255, POLICE_BLUE)
    rear_vinyl("Enhetsnummer bak", [("3 26-9310","centre")], 3.098, 2.441, .128,
               PAINT_GREEN, header=True)
    rear_panel("Infällt dörrgrepp",-.117,3.124,1.355,.142,.085,.024,seal)
    for x in (-.155,-.069):
        box("Låsspakens infästning",(x,3.134,1.359),(.024,.027,.034),seal,.006)
    box("Låsspak",(-.112,3.141,1.359),(.090,.029,.024),METAL,.009)
    lock=cylinder("Låscylinder bak",(-.116,3.132,1.327),.010,.012,METAL,False,16,root)
    lock.rotation_euler.x=math.pi/2
    box("Nyckelspår bak",(-.116,3.139,1.327),(.010,.003,.0025),BLACK,.001)
    plate_finish = material("Tryckt registreringsskylt AXL 310", (.89,.91,.87), .18, .34)
    plate_nodes = plate_finish.node_tree.nodes
    artwork = plate_nodes.new("ShaderNodeTexImage")
    plate_path = os.path.join(SOURCE_DIR, "ambulance_front_plate.png")
    if not os.path.isfile(plate_path):
        plate_path = os.path.join(OUT_DIR, "ambulance_ambulance_front_plate.png")
    artwork.image = bpy.data.images.load(plate_path, check_existing=True)
    artwork.image.name = "ambulance_front_plate.png"
    artwork.image.pack()
    plate_shader = next(node for node in plate_nodes if node.type == "BSDF_PRINCIPLED")
    plate_finish.node_tree.links.new(artwork.outputs["Color"], plate_shader.inputs["Base Color"])
    def printed_plate(name, x, y, z, *, rear=False):
        plate = profile_loft(name, [
            rear_outline(0,depth,0,width,height,radius)
            for depth,width,height,radius in (
                (.014,.450,.088,.006),(.004,.453,.090,.006),
                (0,.452,.089,.006))
        ],plate_finish,root,unwrap=True)
        plate.location = (x,y,z)
        if rear:
            plate.rotation_euler.z = math.pi
        return plate

    # Mount the plate on one leaf so the centre seam stays clear.
    rear_panel("Skylthållare",.413,3.124,.795,.47,.117,.012,seal)
    printed_plate("Registreringsskylt bak",.413,3.137,.795,rear=True)
    for x in (.283,.543):
        box("Skyltbelysningens hus",(x,3.134,.884),(.080,.048,.025),DARK,.006)
        box("Skyltbelysningens diffusor",(x,3.141,.870),(.058,.028,.007),GLASS_HI,.003)
    step_finish = material("Borstad aluminium på laststeget", (.55,.60,.63), .82, .33)
    step_sections = []
    for i in range(-24, 25):
        x = i * (1.07 / 24)
        taper = (abs(i) / 24) ** 10
        step_sections.append([
            (x,y - .049 * taper * rear,z)
            for y,z,rear in ((3.019,.469,0),(3.033,.538,0),(3.054,.552,0),
                            (3.222,.552,1),(3.254,.546,1),(3.269,.524,1),
                            (3.263,.480,1),(3.242,.457,1),(3.053,.454,0))
        ])
    profile_loft("Laststegets aluminiumprofil",step_sections,step_finish,root,unwrap=True)
    for row in range(3):
        y = 3.081 + row * .056
        for side in (-1,1):
            box("Laststegets halkskydd",(side*.489,y,.556),(.949,.021,.009),RUBBER,.003)
    reflector = material("Röd prismareflex",(.64,.018,.011),.16,.27)
    for side in (-1,1):
        x=side*.871
        profile_loft("Stötfångarreflexens ram", [
            rear_outline(x,y,.504,width,height,radius)
            for y,width,height,radius in (
                (3.252,.236,.055,.010),(3.269,.236,.055,.010),
                (3.277,.226,.050,.008))
        ],BLACK,root,unwrap=True)
        sections = []
        for i in range(-30, 31):
            u = i / 30
            inset = .007 * abs(u) ** 8
            prism = .0015 * (i % 3 == 0) * (1 - abs(u) ** 10)
            sections.append([
                (x + .102 * u,y,.504 + z * (.017 - inset))
                for y,z in ((3.273,-.86),(3.280,-1),(3.285,-.82),
                            (3.287 + prism,-.62),(3.287 + prism,.62),
                            (3.285,.82),(3.280,1),(3.273,.86))
            ])
        profile_loft("Röd stötfångarreflex",sections,reflector,root,unwrap=True)
    # A pressed chrome surround narrows below the stacked headlamps.
    def grille_loop(width,height,depth):
        ring=[]
        for x,_,z in rear_outline(0,0,1.059,width,height,.046):
            ring.append((x*(1+.09*(z-1.059)/height),depth+.050*x*x,z))
        return ring
    profile_loft("Kylarmaskering",[
        grille_loop(w,h,d) for w,h,d in ((1.115,.365,-3.17),(1.110,.360,-3.210),
            (1.092,.345,-3.225),(1.045,.303,-3.225),(1.025,.289,-3.200))],
        front_chrome,root,close_ends=False,unwrap=True)
    # Extend the dark backing into the tapered corners without covering the fins.
    backing = grille_loop(1.115,.346,-3.193)
    mesh = bpy.data.meshes.new("Kylarnätets mörka bakstycke")
    mesh.from_pydata([(x,-3.193,z) for x,_,z in backing],[],[tuple(range(len(backing)))])
    mesh.materials.append(RUBBER)
    panel = bpy.data.objects.new("Kylarnätets mörka bakstycke",mesh)
    bpy.context.collection.objects.link(panel)
    panel.parent = root
    grille_finish = material("Grafitgrå grillinsats",(.035,.041,.042),.24,.36)
    for row in (.978,1.040,1.169):
        for column in range(-2,3):
            x=column*.192
            y=-3.215+.048*x*x
            opening=[rear_outline(x,y+offset,row,w,h,r) for offset,w,h,r in
                     ((.027,.181,.057,.020),(0,.181,.057,.020),
                      (-.004,.158,.038,.015),(.018,.146,.031,.012))]
            profile_loft("Grillöppningens kant",opening,grille_finish,root,close_ends=False,unwrap=True)
    for side, flash in ((-1, "FlashBlue_Grille"), (1, "FlashRed_Grille")):
        x = side * .384
        box("Grillblåljusets gummiram",(x,-3.216,1.040),(.150,.025,.043),BLACK,.008)
        box("Grillblåljusets tonade glas",(x,-3.230,1.040),(.124,.010,.030),GLASS,.005)
        for module in range(4):
            box(flash,(x+(module-1.5)*.028,-3.236,1.040),
                (.022,.006,.020),BLUE_LAMP,.004)
    # A single recessed cooling core is visible through the grille apertures.
    core_vertices, core_faces = [], []
    for fin in range(37):
        x = (fin-18)*.026
        start = len(core_vertices)
        for offset,y in ((-.006,-3.194),(-.002,-3.201),(.003,-3.198),(.007,-3.194)):
            core_vertices.extend(((x+offset,y,.950),(x+offset,y,1.193)))
        for edge in range(0,6,2):
            a = start+edge
            core_faces.append((a,a+2,a+3,a+1))
    core_mesh = bpy.data.meshes.new("Kylarnätets veckade lameller")
    core_mesh.from_pydata(core_vertices,[],core_faces)
    core_mesh.materials.append(grille_finish)
    core = bpy.data.objects.new("Kylarnätets veckade lameller",core_mesh)
    bpy.context.collection.objects.link(core)
    core.parent = root
    crossbar_sections = []
    for i in range(-24, 25):
        x = i * .02175
        outer = (abs(i) / 24) ** 6
        depth = -3.225 + .048 * x * x + .012 * outer
        center = 1.105 + .008 * outer
        height_scale = 1.0 - .29 * outer
        crossbar_sections.append([
            (x, depth + y, center + z * height_scale)
            for y, z in ((.014,-.023),(.001,-.024),(-.009,-.018),
                         (-.014,-.010),(-.014,.009),(-.008,.020),
                         (.002,.024),(.014,.019))
        ])
    profile_loft("Välvd kromribba",crossbar_sections,front_chrome,root,unwrap=True)
    rings=[]
    for x in (-.990,-.976,-.933,-.85,-.71,-.49,-.27,0,.27,.49,.71,.85,.933,.976,.990):
        u=abs(x)
        sweep=.025*u*u+.240*u**9
        top=.842+.025*u
        low=.628+.074*u**7
        rings.append([(x,-3.261+sweep+dy,z) for dy,z in
                     ((.197,low+.025),(.068,low),(.013,low+.012),
                      (-.007,low+.047),(-.013,top-.045),(.002,top-.011),
                      (.036,top),(.165,top-.006))])
    bumper = profile_loft("Pressad kromstötfångare",rings,front_chrome,root,unwrap=True)
    # The apron returns behind the bumper at the corners and carries a
    # separate polished skid lip across its lower centre.
    apron_sections = []
    skid_sections = []
    for i in range(-24, 25):
        x = i * .041
        fraction = abs(x) / .984
        y = -3.235 + .045 * fraction**2 + .198 * fraction**8
        bottom = .493 + .083 * fraction**7
        top = .650 + .070 * fraction**7
        apron_sections.append([
            (x,y+.135,top), (x,y+.015,top), (x,y-.012,top-.037),
            (x,y-.016,bottom+.040), (x,y+.004,bottom+.010),
            (x,y+.049,bottom), (x,y+.144,bottom+.018),
        ])
        if abs(i) <= 19:
            raised_end = .030 * (abs(i) / 19)**8
            z = bottom + .013 + raised_end
            skid_sections.append([
                (x,y+.034,z-.009), (x,y-.005,z-.005),
                (x,y-.013,z+.010), (x,y-.010,z+.029),
                (x,y+.019,z+.035), (x,y+.035,z+.026),
            ])
    apron = profile_loft("Främre luftstyrda spoilern",apron_sections,RUBBER,root,unwrap=True)
    profile_loft("Spoilerns polerade nederkant",skid_sections,front_chrome,root,unwrap=True)
    # Follow the curvature of the apron so the surround stays seated at each end.
    def apron_inlet(width, height, radius, depth):
        return [(x,y+.045*(abs(x)/.984)**2,.579+z)
                for x,y,z in rear_outline(0,depth,0,width,height,radius)]

    profile_loft("Spoilerns luftintag, svart botten",[
        apron_inlet(w,h,r,y) for y,w,h,r in (
            (-3.247,.806,.076,.018),(-3.260,.800,.071,.016))
    ],BLACK,root,unwrap=True)
    profile_loft("Spoilerns luftintag, kromsarg",[
        apron_inlet(w,h,r,y) for y,w,h,r in (
            (-3.245,.824,.091,.022),(-3.260,.819,.088,.021),
            (-3.269,.806,.077,.017),(-3.269,.785,.057,.014),
            (-3.257,.782,.054,.013),(-3.245,.794,.066,.016),
            (-3.245,.824,.091,.022))
    ],front_chrome,root,close_ends=False,unwrap=True)
    for z in (.563,.579,.595):
        profile_loft("Spoilerns vinklade lamell",[
            [(x,y+.045*(abs(x)/.984)**2,z+dz)
             for y,dz in ((-3.258,-.004),(-3.264,-.002),(-3.263,.003),(-3.258,.005))]
            for x in (-.376,-.296,-.148,0,.148,.296,.376)
        ],DARK,root,unwrap=True)
    # The outer lamp cassettes follow the rising, swept face of the apron.
    fog_optic = material("Spoilerlampans klara optik", (.72,.81,.85), .24,.21)
    for side in (-1,1):
        def fog_loop(width, height, radius, depth):
            ring = []
            for x,_,z in rear_outline(side*.645,0,.573,width,height,radius):
                hit,point,_,_ = apron.ray_cast((x,-4,z),(0,1,0))
                if not hit:
                    raise ValueError("Fog lamp outside ambulance apron")
                ring.append((x,point.y-depth,z))
            return ring

        profile_loft("Spoilerlampa gummihus",[
            fog_loop(w,h,r,d) for w,h,r,d in (
                (.227,.087,.018,-.012),(.225,.085,.017,.007),
                (.214,.077,.015,.013))
        ],BLACK,root,unwrap=True)
        profile_loft("Spoilerlampa kromram",[
            fog_loop(w,h,r,d) for w,h,r,d in (
                (.210,.073,.014,.011),(.207,.071,.014,.018),
                (.198,.062,.012,.022),(.179,.049,.009,.022),
                (.174,.045,.009,.015),(.210,.073,.014,.011))
        ],front_chrome,root,close_ends=False,unwrap=True)
        profile_loft("Spoilerlampa lins",[
            fog_loop(w,h,r,d) for w,h,r,d in (
                (.173,.044,.008,.013),(.174,.045,.009,.020),
                (.157,.039,.008,.024))
        ],fog_optic,root,unwrap=True)

    for side in (-1,1):
        vertices, faces = [], []
        for row in range(13):
            height = row/12
            for column in range(49):
                across = column/48
                inner = .568+.063*abs(height-.63)
                x = side*(inner+(.961-inner)*across)
                z = .678+.113*height+.038*across**3
                hit,point,_,_ = bumper.ray_cast((x,-4,z),(0,1,0))
                if not hit:
                    raise ValueError("Reflective marking outside ambulance bumper")
                vertices.append(point+Vector((0,-.003,0)))
                if row and column:
                    i=len(vertices)-1
                    face=(i-50,i-49,i,i-1)
                    faces.append(face if side>0 else face[::-1])
        mesh = bpy.data.meshes.new("Formskuren stötfångarreflex")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(orange)
        decal = bpy.data.objects.new("Formskuren stötfångarreflex",mesh)
        bpy.context.collection.objects.link(decal)
        decal.parent = root
    box("LED-rampens hus",(0,-3.243,.895),(.91,.074,.075),BLACK,.016)
    for index in range(5):
        box("LED-rampens kylfläns",(0,-3.268+index*.012,.934),
            (.802,.004,.009),DARK,.0015)
    for side in (-1,1):
        x = side*.403
        box("LED-rampens fästfot",(x,-3.227,.840),(.069,.100,.010),DARK,.004)
        box("LED-rampens fästbygel",(x,-3.260,.858),(.048,.028,.043),DARK,.004)
        cylinder("LED-rampens fästbult",(x,-3.201,.848),.009,.007,METAL,
                 axis_x=False,vertices=6,root=root)
    # The modules share a sealed face, with the gasket set outside their optics.
    profile_loft("LED-rampens glaspackning",[
        rear_outline(0,y,.895,width,height,radius)
        for y,width,height,radius in (
            (-3.272,.894,.067,.012),(-3.294,.892,.065,.010),
            (-3.296,.862,.054,.008),(-3.285,.858,.052,.007))
    ],RUBBER,root,close_ends=False,unwrap=True)
    for index in range(12):
        x=(index-5.5)*.071
        profile_loft("LED-rampens reflektor", [
            rear_outline(x,y,.895,width,height,radius)
            for y,width,height,radius in (
                (-3.274,.058,.048,.008),(-3.286,.058,.048,.008),
                (-3.291,.054,.044,.007),(-3.289,.046,.039,.006),
                (-3.283,.035,.030,.005))
        ],front_chrome,root,unwrap=True)
        # The oval optic narrows toward its convex face.
        angles = [step * math.tau / 24 for step in range(24)]
        profile_loft("LED-rampens välvda lins", [
            [(x + .020 * scale * math.cos(angle), depth,
              .895 + .016 * scale * math.sin(angle)) for angle in angles]
            for depth, scale in ((-3.286, .92), (-3.290, 1),
                                 (-3.295, .88), (-3.298, .56), (-3.299, .18))
        ],GLASS_HI,root,unwrap=True)
    vertices, faces = [], []
    columns = 177
    rows = 25
    for row in range(rows):
        for col in range(columns):
            x = (col-(columns-1)*.5)*.010
            edge = max(0,abs(x)-.75)*.34
            shoulder = min(1.0,max(0.0,(abs(x)-.36)/.11))
            y = -3.086+edge+row/(rows-1)*(.132+.184*shoulder)
            hit,point,normal,_ = nose.ray_cast((x,y,2),(0,0,-1))
            if not hit:
                raise ValueError("Hood marking outside ambulance body")
            vertices.append(point+normal*.004)
            if row and col:
                i = len(vertices)-1
                faces.append((i-columns-1,i-columns,i,i-1))
    mesh = bpy.data.meshes.new("Sammanhängande huvreflex")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(orange)
    decal = bpy.data.objects.new("Sammanhängande huvreflex",mesh)
    bpy.context.collection.objects.link(decal)
    decal.parent = root
    # The raised intake blends back into the hood, with a forward-facing grille.
    scoop_sections = []
    for y,width,bottom,top in ((-2.877,.66,1.389,1.486),
                               (-2.81,.69,1.389,1.503),
                               (-2.56,.68,1.405,1.482),
                               (-2.34,.60,1.414,1.427)):
        scoop_sections.append(rear_outline(0,y,(bottom+top)/2,width,top-bottom,.006))
    profile_loft("Motorhuvens luftintag",scoop_sections,yellow,root)
    box("Luftintagets infattning",(0,-2.881,1.450),(.615,.021,.048),METAL,.010)
    box("Luftintagets mörka öppning",(0,-2.894,1.450),(.583,.009,.033),BLACK,.006)
    for vane in range(-4,5):
        box("Luftintagets vertikala stöd",(vane*.059,-2.898,1.450),(.006,.008,.027),DARK,.002)
    for z in (1.443,1.456):
        blade = box("Luftintagets horisontella lamell",(0,-2.901,z),
                    (.559,.013,.004),DARK,.001)
        blade.rotation_euler.x = math.radians(12)
    box("Nedre luftintagets bakstycke",(0,-3.278,.683),(.97,.014,.071),BLACK,.016)
    profile_loft("Nedre luftintagets profilerade ram",[
        rear_outline(0,y,.683,width,height,radius)
        for y,width,height,radius in (
            (-3.270,.990,.077,.018),(-3.286,.990,.077,.018),
            (-3.302,.963,.068,.014),(-3.302,.938,.052,.011),
            (-3.283,.926,.049,.010))
    ],RUBBER,root,close_ends=False)
    for x in (-.221,-.110,0,.110,.221):
        box("Nedre luftintagets lodräta stöd",(x,-3.288,.683),
            (.006,.009,.048),DARK,.001)
    for z in (.668,.683,.698):
        box("Nedre luftintagets lamell",(0,-3.294,z),(.665,.011,.005),DARK,.002)
    for side in (-1,1):
        x=side*.409
        box("Dimljusets infattning",(x,-3.291,.683),(.105,.023,.055),BLACK,.011)
        profile_loft("Dimljusets reflektor", [
            rear_outline(x,y,.683,width,height,radius)
            for y,width,height,radius in (
                (-3.294,.078,.039,.006),(-3.304,.082,.041,.007),
                (-3.311,.078,.037,.006))
        ],METAL,root,unwrap=True)
        profile_loft("Dimljusets polerade kromram", [
            rear_outline(x,y,.683,width,height,radius)
            for y,width,height,radius in (
                (-3.296,.108,.056,.010),(-3.306,.107,.055,.010),
                (-3.315,.102,.049,.008),(-3.316,.088,.040,.007),
                (-3.308,.086,.038,.006))
        ],front_chrome,root,close_ends=False,unwrap=True)
        profile_loft("Dimljusets glas",[
            rear_outline(x,y,.683,width,height,radius)
            for y,width,height,radius in (
                (-3.308,.068,.032,.006),(-3.315,.068,.032,.006),
                (-3.320,.062,.028,.006),(-3.323,.053,.022,.005))
        ],GLASS_HI,root,unwrap=True)
        for rib in range(-2,3):
            box("Dimljusets optiska räffla",(x+rib*.009,-3.3255,.683),
                (.0014,.006,.017),METAL,.0004)
    profile_loft("Främre skylthållare", [
        rear_outline(0,y,.769,width,height,radius)
        for y,width,height,radius in (
            (-3.265,.482,.108,.011),(-3.285,.482,.108,.011),
            (-3.297,.472,.100,.009),(-3.299,.455,.087,.007),
            (-3.286,.448,.081,.006))
    ],front_chrome,root,close_ends=False,unwrap=True)
    printed_plate("Registreringsskylt fram",0,-3.308,.769)
    for x in (-.161,.207):
        for z in (.734,.804):
            head = cylinder("Främre skyltens fästskruv",(x,-3.309,z),.0045,.005,METAL,
                            axis_x=False,vertices=16,root=root)
            head.rotation_euler.x = math.pi/2
            box("Främre skyltens skruvspår",(x,-3.312,z),(.005,.0015,.0012),DARK,.0003)
    return root

def fit_taxi_front(root):
    body = next(part for part in root.children if part.name.startswith("SUV continuous"))
    chrome = material("Taxi satin grille surround", (.44,.48,.51), .76,.24)
    plastic = material("Taxi molded intake plastic", (.023,.028,.034), .12,.48)
    shadow = material("Taxi radiator recess", (.009,.012,.014), .1,.61)

    def skin_depth(x,z):
        hit, point, _, _ = body.ray_cast((x,-4,z),(0,1,0))
        if not hit:
            raise ValueError(f"Taxi fascia missed at {x:.3f}, {z:.3f}")
        return point.y

    def add_intake(name, width, height, center, frame_finish, vertical):
        import bmesh

        outline = []
        for i in range(32):
            a = i * math.tau / 32
            c, v = math.cos(a), math.sin(a)
            outline.append((math.copysign(abs(c)**.44,c), math.copysign(abs(v)**.44,v)))

        def rim(scale, inset):
            points = []
            for u,v in outline:
                x = u * width * scale
                z = center + v * height * scale
                points.append((x, skin_depth(x,z)+inset,z))
            return points

        opening = rim(.942,0)
        back = max(y for _,y,_ in opening) + .13
        cut = profile_loft(f"{name} opening cutter",
                           [[(x,depth,z) for x,_,z in opening] for depth in (-2.80,back)],
                           shadow,root)
        lining = profile_loft(f"{name} radiator backing",[rim(.938,.091),rim(.938,.095)],
                               shadow,root,unwrap=True)
        for face in lining.data.polygons:
            face.use_smooth = False
        profiles = ((1.008,.003),(1,-.005),(.978,-.012),(.938,-.012),
                    (.906,.003),(.898,.032),(.924,.048),(.976,.027),(1.008,.003))
        surround = profile_loft(f"{name} surround",[rim(scale,inset) for scale,inset in profiles],
                                frame_finish,root,close_ends=False,unwrap=True)
        mesh = bmesh.new()
        mesh.from_mesh(surround.data)
        bmesh.ops.remove_doubles(mesh,verts=list(mesh.verts),dist=.00001)
        bmesh.ops.recalc_face_normals(mesh,faces=list(mesh.faces))
        mesh.to_mesh(surround.data)
        mesh.free()

        def fit_blade(label, a, b):
            dx,dz = b[0]-a[0], b[1]-a[1]
            length = math.hypot(dx,dz)
            nx,nz = -.005 * dz/length, .005 * dx/length
            rings = []
            for step in range(9):
                t = step/8
                x,z = a[0]+dx*t, a[1]+dz*t
                y = skin_depth(x,z)
                rings.append([(x+nx,y+.018,z+nz),(x-nx,y+.018,z-nz),
                              (x-nx,y+.045,z-nz),(x+nx,y+.045,z+nz)])
            blade = profile_loft(label,rings,plastic,root,unwrap=True)
            for face in blade.data.polygons:
                face.use_smooth = False

        if vertical:
            for i in range(-9,10):
                x = i * width * .089
                reach = height * .92 * (1-(abs(x)/(width*.92))**(1/.44))**.44
                fit_blade(f"{name} vertical vane",(x,center-reach),(x,center+reach))
        else:
            for i in range(-2,3):
                z = i * height * .315
                reach = width * .92 * (1-(abs(z)/(height*.92))**(1/.44))**.44
                fit_blade(f"{name} horizontal vane",(-reach,center+z),(reach,center+z))
        return cut

    cutters = [add_intake("Taxi upper grille",.438,.080,1.046,chrome,True),
               add_intake("Taxi lower intake",.595,.082,.802,plastic,False)]
    for cutter in cutters:
        modifier = body.modifiers.new("Taxi molded fascia opening","BOOLEAN")
        modifier.operation = "DIFFERENCE"
        modifier.object = cutter
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

    depth = min(skin_depth(x,.930) for x in (-.26,0,.26))
    cube("Taxi plate carrier",(0,depth-.006,.930),(.525,.032,.099),plastic,.010,root)
    cube("Taxi front registration plate",(0,depth-.024,.930),(.505,.012,.081),PAINT_WHITE,.006,root)
    cube("Taxi plate blue strip",(-.230,depth-.031,.930),(.021,.002,.071),POLICE_BLUE,.001,root)
    lettering = text_obj("Taxi front registration lettering","AXL 060",(0,depth-.032,.930),
                         .071,BLACK,root=root,flat=True)
    lettering.rotation_euler = (math.pi/2,0,0)
    center = sum((Vector(v) for v in lettering.bound_box),Vector()) / 8
    lettering.location -= lettering.rotation_euler.to_matrix() @ center


def fit_taxi_rear_valance(root):
    bumper = next(part for part in root.children if part.name.startswith("Wraparound rear bumper"))
    polymer = material("Taxi molded rear valance", (.035,.039,.042), .04,.72)
    stations = sorted({-.885 + 1.77 * index / 64 for index in range(65)}
                      | {-.612 + .012 * index for index in range(-7,8)})
    sections = []
    for x in stations:
        corner = (abs(x) / .885)**8
        top = .466 + .023*corner
        hit, skin, _, _ = bumper.ray_cast((x,4,top),(0,-1,0))
        if not hit:
            raise ValueError(f"Taxi rear valance missed the bumper at {x:.3f}")
        notch = .048 * max(0, 1 - ((x+.612)/.091)**2)**1.5
        bottom = .320 + .071*corner + notch
        back = skin.y
        sections.append([(x, back + depth, z) for depth,z in (
            (-.033,top-.009),(-.003,top),(.006,top-.007),(.009,top-.020),
            (.005,bottom+.040),(-.012,bottom+.014),(-.036,bottom),
            (-.114,bottom+.006),(-.115,bottom+.064),(-.047,top-.026),
        )])
    profile_loft("Taxi rear valance with exhaust relief",sections,polymer,root,unwrap=True)


def fit_taxi_exhaust(root):
    steel = material("Taxi exhaust aluminized steel",(.31,.33,.34),.75,.39)
    lip = material("Taxi exhaust rolled edge",(.37,.39,.39),.78,.27)
    soot = material("Taxi exhaust carbon",(.018,.021,.022),.15,.69)

    muffler_rings = []
    for y, scale in ((1.85,.85),(1.872,1),(1.91,1),(2.174,1),(2.225,1),(2.245,.85)):
        ring = []
        for i in range(24):
            angle = i*math.tau/24
            c,v = math.cos(angle),math.sin(angle)
            ring.append((-.53+scale*.183*math.copysign(abs(c)**.54,c),
                         y,.251+scale*.046*math.copysign(abs(v)**.54,v)))
        muffler_rings.append(ring)
    profile_loft("Taxi rear silencer",muffler_rings,steel,root,unwrap=True)

    # Model the pipe wall all the way around the rolled outlet.
    pipe_stations = (
        (-.53,2.214,.453,.031),(-.54,2.265,.452,.031),
        (-.57,2.325,.444,.031),(-.603,2.400,.425,.031),
        (-.612,2.494,.418,.031),(-.612,2.569,.424,.032),
        (-.612,2.624,.425,.032),(-.612,2.629,.425,.029),
        (-.612,2.624,.425,.027),(-.612,2.563,.424,.027),
        (-.612,2.493,.418,.027),(-.603,2.400,.425,.027),
        (-.57,2.325,.444,.027),(-.54,2.265,.452,.027),
        (-.53,2.214,.453,.027),(-.53,2.214,.453,.031),
    )
    rings = []
    for x,y,z,r in pipe_stations:
        lift = .067 * min(1, max(0, (y - 2.40) / .205))
        drop = .205 - lift
        rings.append([(x+r*math.cos(i*math.tau/24),y,z-drop+r*math.sin(i*math.tau/24))
                      for i in range(24)])
    pipe = profile_loft("Taxi single round tailpipe",rings,steel,root,close_ends=False,unwrap=True)
    import bmesh
    mesh = bmesh.new()
    mesh.from_mesh(pipe.data)
    bmesh.ops.remove_doubles(mesh,verts=list(mesh.verts),dist=.00001)
    bmesh.ops.recalc_face_normals(mesh,faces=list(mesh.faces))
    mesh.to_mesh(pipe.data)
    mesh.free()
    pipe.data.materials.append(lip)
    pipe.data.materials.append(soot)
    for face in pipe.data.polygons:
        course = face.index // 24
        face.material_index = 2 if course >= 8 else 1 if course >= 5 else 0
    for x in (-.70,-.35):
        cube("Taxi exhaust rubber hanger",(x,2.166,.306),(.031,.064,.047),RUBBER,.009,root)


def fit_taxi_tail_lamps(root):
    roof = next(part for part in root.children if part.name == "Roof and cabin")
    red = material("Taxi rear ruby lens",(.44,.024,.021),.08,.24,.14)
    indicator = material("Taxi rear clear indicator optic",(.46,.43,.36),.12,.25)
    reverse = material("Taxi rear reverse reflector",(.58,.65,.66),.22,.23)
    seal = material("Taxi tail lamp perimeter gasket",(.021,.022,.024),.08,.57)

    # Follow the measured rear corner without projecting through the
    # quarter panel across the gap between the glass and tailgate.
    courses = ((.818,2.553),(.90,2.586),(1.00,2.630),(1.076,2.651),
               (1.107,2.596),(1.16,2.482),(1.22,2.427),(1.30,2.319),
               (1.40,2.183),(1.451,2.108))

    def skin(z):
        for (lower,near),(upper,far) in zip(courses,courses[1:]):
            if z <= upper:
                return near + (far-near)*(z-lower)/(upper-lower)
        return courses[-1][1]

    for side in (-1,1):
        for label, top, bottom, finish in (
            ("Taxi lower red tail lens",.964,.818,red),
            ("Taxi lower reversing lens",1.022,.971,reverse),
            ("Taxi upper red carrier",1.100,1.030,red),
            ("Taxi rear indicator lens",1.173,1.107,indicator),
            ("Taxi upper pillar red lens",1.451,1.180,red),
        ):
            def lens_rings(inset, relief, width_factor, depth):
                rings = []
                stations = 25 if label == "Taxi upper pillar red lens" else 13
                for i in range(stations):
                    t = i/(stations-1)
                    z = bottom+inset + (top-bottom-2*inset)*t
                    upper = max(0,(z-1.024)/.427)
                    center_x = .775-.119*upper
                    width = (.061-.026*upper) * width_factor
                    edge_round = min(t,1-t)*12
                    width *= .75+.25*min(1,edge_round)
                    ring = []
                    for j in range(20):
                        angle = j*math.tau/20
                        x = side*(center_x+width*math.cos(angle))
                        wrap = -.017*math.cos(angle)*width_factor
                        seat = skin(z)+wrap
                        if label == "Taxi upper pillar red lens":
                            hit, point, _, _ = roof.ray_cast((x,4,z),(0,-1,0))
                            if not hit or point.y < 1.95:
                                raise ValueError(f"Taxi upper rear lamp missed the pillar at {x:.3f}, {z:.3f}")
                            seat = point.y
                        elif finish == indicator:
                            seat += .012
                        ring.append((x,seat+relief+depth*math.sin(angle),z))
                    rings.append(ring)
                return rings
            if finish != indicator:
                profile_loft("Taxi rear lamp gasket",lens_rings(0,0,1.0,.006),seal,root,unwrap=True)
            relief = .027 if label == "Taxi upper pillar red lens" else .019
            profile_loft(label,lens_rings(.004,relief,.89,.010),finish,root,unwrap=True)

    plate = next(part for part in root.children if part.name == "Registration plate")
    bpy.context.view_layer.update()
    corners = [plate.matrix_local @ Vector(point) for point in plate.bound_box]
    midpoint = sum(corners, Vector()) / len(corners)
    rear = max(point.y for point in corners)
    lettering = text_obj("Taxi rear registration lettering","AXL 060",(0,rear+.002,midpoint.z),
                         .071,BLACK,root=root,flat=True)
    lettering.rotation_euler = (math.pi/2,0,math.pi)
    center = sum((Vector(v) for v in lettering.bound_box),Vector()) / 8
    lettering.location -= lettering.rotation_euler.to_matrix() @ center

    hatch = next(part for part in root.children if part.name == "Split tailgate")
    lens_y = rear+.034
    diffuser = material("Taxi frosted plate lamp glass",(.68,.70,.65),.0,.38)
    screw = material("Taxi plate lamp screw steel",(.34,.36,.38),.68,.37)
    for x in (-.148,.148):
        hit, seat, _, _ = hatch.ray_cast((x,lens_y,midpoint.z),(0,0,1))
        if not hit:
            raise ValueError("Taxi plate lamp missed the underside of the hatch lip")
        cube("Taxi rear plate lamp housing",(x,lens_y,seat.z+.003),
             (.088,.029,.019),seal,.006,root)
        cube("Rear plate lamp diffuser",(x,lens_y,seat.z-.008),
             (.051,.021,.005),diffuser,.002,root)
        for offset in (-.034,.034):
            cylinder("Taxi rear plate lamp screw",(x+offset,lens_y,seat.z-.008),
                     .0038,.003,screw,False,12,root)


def fit_taxi_spoiler_lamp(root):
    spoiler = next(part for part in root.children if part.name == "Tailgate roof spoiler")
    seal = material("Taxi spoiler lamp graphite bezel",(.028,.031,.034),.16,.46)
    optic = material("Taxi spoiler brake lamp ruby lens",(.37,.021,.022),.06,.22)

    def swept_profile(width, height, depths):
        rings = []
        for i in range(25):
            u = 2*i/24-1
            x = u * width
            taper = 1-.22*abs(u)**10
            ring = []
            for side, depth in depths:
                z = 1.532 + side*height*taper
                hit, point, _, _ = spoiler.ray_cast((x,4,z),(0,-1,0))
                if not hit:
                    raise ValueError(f"Taxi spoiler lamp missed its seat at {x:.3f}, {z:.3f}")
                ring.append((x,point.y+depth,z))
            rings.append(ring)
        return rings

    profile_loft("Taxi spoiler lamp bezel",swept_profile(.248,.010,(
        (-1,-.002),(-1,.001),(-.78,.004),(.78,.004),(1,.001),(1,-.002),
    )),seal,root,unwrap=True)
    profile_loft("Centre brake lamp",swept_profile(.235,.007,(
        (-.89,.006),(-1,.009),(-.76,.011),(.76,.011),(1,.009),(.89,.006),
    )),optic,root,unwrap=True)


def fit_taxi_center_stack(root):
    # The upper vent sits in the dash. Separate audio and climate housings
    # continue down towards the tunnel, with their controls facing the seats.
    graphite = material("Taxi molded dash graphite", (.069,.076,.079), .05,.55)
    satin = material("Taxi control markings", (.43,.48,.48), .12,.48)
    display = material("Taxi radio display glass", (.064,.143,.126), .12,.30)
    hazard = material("Taxi hazard switch red", (.48,.047,.034), 0,.49)

    def panel(label, x, z, width, height, finish, depth=.012, outset=0):
        y = -.628 + (1.553 - z)*.19 + outset
        part = cube("Taxi center stack " + label, (x,y,z-.343), (width,depth,height),
                    finish, min(.009,height*.17,depth*.28), root)
        part.rotation_euler.x = .188
        return part

    panel("carrier", 0,1.385,.405,.306,graphite,.132)
    panel("vent frame", 0,1.507,.379,.078,BLACK,.027,.071)
    for x in (-.105,.105):
        for z in (1.487,1.500,1.513,1.526):
            panel("vent vane", x,z,.142,.004,graphite,.015,.087)
        panel("vent thumb tab", x,1.509,.026,.013,satin,.017,.096)
    panel("hazard switch", 0,1.505,.040,.035,hazard,.014,.091)

    panel("audio bezel", 0,1.414,.375,.094,BLACK,.020,.071)
    panel("disc slot", 0,1.445,.180,.006,DARK,.011,.084)
    panel("radio display", 0,1.422,.144,.021,display,.011,.085)
    for x in (-.061,-.037,-.013,.013,.037,.061):
        panel("preset key", x,1.389,.020,.010,graphite,.011,.086)
    panel("climate bezel", 0,1.310,.374,.103,BLACK,.020,.071)
    for x in (-.048,0,.048):
        panel("air direction button", x,1.327,.036,.022,graphite,.011,.085)
        panel("auxiliary switch", x,1.287,.033,.012,graphite,.011,.085)
    for x in (-.144,.144):
        for z,radius in ((1.414,.020),(1.322,.027)):
            dial = cylinder("Taxi center stack rotary knob",
                            (x,-.628+(1.553-z)*.19+.091,z-.343),
                            radius,.021,graphite,False,24,root)
            dial.rotation_euler.x = math.pi/2+.188
            panel("dial index", x,z+radius*.53,.003,.008,satin,.006,.104)


def fit_taxi_instruments(root):
    graphite = material("Taxi molded dash graphite", (.069,.076,.079), .05,.55)
    dial_face = material("Taxi matte instrument dial", (.034,.040,.043), .02,.71)
    markings = material("Taxi instrument markings", (.75,.79,.78), 0,.49)
    needle = material("Taxi instrument needle red", (.65,.097,.049), .03,.42)
    shell = [(-.185,-.049),(.185,-.049),(.181,.025),(.156,.063),
             (.105,.089),(-.105,.089),(-.156,.063),(-.181,.025)]
    profile_loft("Taxi instrument hood", [
        [(x*.91+.48,-.80,z*.85+1.215) for x,z in shell],
        [(x+.48,-.643,z+1.215) for x,z in shell],
        [(x*.98+.48,-.609,z*.98+1.215) for x,z in shell],
    ],graphite,root,unwrap=True)
    for x,z,radius in ((.351,1.23,.029),(.43,1.245,.052),
                       (.544,1.245,.052),(.621,1.23,.029)):
        bezel = cylinder("Taxi instrument dial surround",(x,-.605,z),
                         radius,.012,BLACK,False,32,root)
        bezel.rotation_euler.x = math.pi/2
        face = cylinder("Taxi instrument dial face",(x,-.597,z),
                        radius*.89,.009,dial_face,False,32,root)
        face.rotation_euler.x = math.pi/2
        for index in range(9):
            angle = math.radians(-135+index*33.75)
            radius_to_mark = radius*.72
            tick = cube("Taxi instrument graduation",
                        (x+radius_to_mark*math.sin(angle),-.591,z+radius_to_mark*math.cos(angle)),
                        (.0018,.003,radius*.14),markings,.0005,root,bevel_segments=1)
            tick.rotation_euler.y = angle
        angle = math.radians(-131)
        pointer = cube("Taxi instrument needle",
                       (x+radius*.30*math.sin(angle),-.587,z+radius*.30*math.cos(angle)),
                       (.0024,.004,radius*.68),needle,.0008,root,bevel_segments=1)
        pointer.rotation_euler.y = angle


def make_taxi():
    root=make_bwm(PAINT_BLACK,"Sjöstad kombitaxi", estate_lamps=True)
    # Rework the donor wheelbase into a low estate with a long, upright tail.
    for obj in list(root.children):
        if any(key in obj.name.lower() for key in ("kidney","radiator","grille surround","roundel",
                "enamel badge","ruby light","smoked rear lamp","registration axl","bumper air inlet",
                "radar cover","lower grille fin","outer duct partition","outer bumper air curtain",
                "air curtain louvre","front plate","exhaust surround","rolled exhaust tip","exhaust bore",
                "centre brake lamp","curved instrument screen")) or (
                obj.name.startswith("Blue registration band") and obj.location.y < 0):
            bpy.data.objects.remove(obj,do_unlink=True)
            continue
        frame=obj.matrix_local.copy()
        inverse=frame.inverted()
        for v in obj.data.vertices:
            p=frame@v.co
            p.y*=1.06
            if p.z>.79:
                p.z=.79+(p.z-.79)*.81
                p.y+=.23*min(1,max(0,(p.y-.55)/1.4))*min(1,(p.z-.79)/.63)
            if obj.name.startswith("Centre tunnel"):
                p.y=.236+(p.y-.236)*.60
            v.co=inverse@p
    fit_taxi_front(root)
    fit_taxi_exhaust(root)
    fit_taxi_rear_valance(root)
    fit_taxi_tail_lamps(root)
    fit_taxi_spoiler_lamp(root)
    fit_taxi_center_stack(root)
    fit_taxi_instruments(root)
    for side in (-1,1):
        for label,z,size in (("TAXI",.87,.16),("SJÖSTAD",.78,.078)):
            letters=text_obj("Taxi door lettering",label,(side*.947,-.49,z),size,PAINT_WHITE,-side,root)
            xs=[v.co.x for v in letters.data.vertices]
            letters.location.y-=side*(min(xs)+max(xs))*.5
        for index in range(2):
            sweep=[]
            for i in range(17):
                t=i/16
                y=.01+1.13*t
                z=.93-.33*math.sin(math.pi*t)+index*.07*math.sin(math.pi*t)
                sweep.append([(side*(.947+dx),y,z+dz) for dx,dz in
                              ((0,0),(.003,.011),(.004,.025),(0,.024))])
            profile_loft("Green leaf livery",sweep,PAINT_GREEN,root)
    cube("Taxi roof plinth",(0,.05,1.605),(.54,.32,.044),BLACK,.015,root)
    roof=next(obj for obj in root.children if obj.name.startswith("Roof and cabin"))
    for x in (-.164,.164):
        for y in (-.133,.233):
            hit, point, _, _ = roof.ray_cast((x,y,2.5),(0,0,-1))
            if not hit:
                raise ValueError("Taxi roof sign mounting tab outside roof")
            cube("Taxi sign rubber pad",(x,y,point.z+.006),(.092,.074,.018),RUBBER,.008,root)
            cube("Taxi sign mounting tab",(x,y,point.z+.020),(.082,.070,.016),DARK,.005,root)
            cylinder("Taxi sign fixing bolt",(x,y,point.z+.032),.010,.010,METAL,False,6,root)
    diffuser = material("Taxi sign frosted opal", (.91, .85, .68), 0, .58)
    cube("Taxi sign perimeter seal",(0,.05,1.626),(.531,.263,.019),RUBBER,.008,root)
    cube("Taxi roof sign",(0,.05,1.686),(.52,.25,.145),diffuser,.032,root)
    for x in (-.254,.254):
        cube("Taxi sign end cap",(x,.05,1.686),(.030,.226,.120),DARK,.012,root)
    for side in (-1,1):
        sign=text_obj("Taxi roof lettering","TAXI",(0,.05+side*.128,1.653),.105,BLACK,root=root)
        sign.rotation_euler=(math.pi/2,0,math.pi if side>0 else 0)
        xs=[v.co.x for v in sign.data.vertices]
        sign.location.x=side*(min(xs)+max(xs))*.5
    return root

def make_police():
    root = make_bwm(PAINT_WHITE, "Polis | patrullbil", patrol=True)
    skin = next(obj for obj in root.children if obj.name.startswith("SUV continuous"))
    bpy.context.view_layer.update()
    surface = skin.evaluated_get(bpy.context.evaluated_depsgraph_get())
    foil_blue=material("Patrol cobalt reflective film",(.009,.058,.39),.08,.30)
    foil_yellow=material("Patrol fluorescent lemon film",(.86,.98,.016),.03,.35)
    for side in (-1,1):
        for row in range(2):
            for col in range(8):
                points=[]
                faces=[]
                previous={}
                # Sample the vertical shoulder crease too. A tall flat quad cuts into the door.
                for j in range(13):
                    y=-1.90+.48*(col+j/12)
                    column={}
                    for h in range(9):
                        z=.854+row*.16+.158*h/8
                        hit,pt,normal,_=surface.ray_cast((side*2,y,z),(-side,0,0))
                        if not hit or normal.x*side<.30:
                            continue
                        column[h]=len(points)
                        # Settle foil corners tightly against the panel.
                        relief = .0018 if j in (0, 12) and h == 0 else .0045
                        points.append(tuple(pt + normal * relief))
                        if h-1 in column and h in previous and h-1 in previous:
                            face=(previous[h-1],column[h-1],column[h],previous[h])
                            faces.append(face if side>0 else face[::-1])
                    previous=column
                if not faces: continue
                mesh=bpy.data.meshes.new("Reflexfolie")
                mesh.from_pydata(points,[],faces)
                mesh.materials.append(foil_blue if (row+col)%2 else foil_yellow)
                patch=bpy.data.objects.new("Blågul reflex",mesh)
                bpy.context.collection.objects.link(patch)
                patch.parent=root
    # Conform the lettering to the bonnet crown so every glyph sits on the paint.
    lettering=text_obj("Bonnet police lettering","POLIS",(0,0,0),.29,foil_blue,root=root,flat=True)
    lettering.rotation_euler=(0,0,0)
    xs=[v.co.x for v in lettering.data.vertices]
    midpoint=(min(xs)+max(xs))*.5
    for v in lettering.data.vertices:
        x=v.co.x-midpoint
        y=-1.91+v.co.y
        hit,point,_,_=surface.ray_cast((x,y,3),(0,0,-1))
        if not hit: raise ValueError("Patrol lettering outside bonnet")
        v.co=(x,y,point.z+.0017)
    for side in (-1,1):
        label=text_obj("Door police lettering","POLIS",(0,0,0),.235,foil_blue,root=root,flat=True)
        xs=[v.co.x for v in label.data.vertices]
        mid=(min(xs)+max(xs))*.5
        label.rotation_euler=(0,0,0)
        for v in label.data.vertices:
            y=-.30+side*(v.co.x-mid)
            z=.653+v.co.y
            hit,point,_,_=surface.ray_cast((side*2,y,z),(-side,0,0))
            if not hit: raise ValueError(f"Patrol lettering outside door {y} {z}")
            v.co=(point.x+.0018*side,y,z)
    roof=next(obj for obj in root.children if obj.name.startswith("Roof and cabin"))
    def roof_z(x,y):
        hit,point,_,_=roof.ray_cast((x,y,3),(0,0,-1))
        if not hit: raise ValueError("Patrol equipment outside roof")
        return point.z
    antenna_z=roof_z(0,1.50)
    cylinder("Dispatch antenna foot",(0,1.50,antenna_z+.020),.040,.035,DARK,False,24,root)
    cylinder("Dispatch antenna seal",(0,1.50,antenna_z+.007),.044,.015,RUBBER,False,24,root)
    cylinder("Dispatch antenna collar",(0,1.50,antenna_z+.035),.018,.018,METAL,False,12,root)
    cylinder("Radio whip",(0,1.50,antenna_z+.221),.006,.38,DARK,False,12,root)
    for x in [-.19,.19]:
        cube("Front warning light bracket",(x,-2.484,.845),(.112,.038,.060),BLACK,.009,root)
        cube("FlashBlue_Grille" if x<0 else "FlashRed_Grille",(x,-2.509,.845),(.088,.016,.033),BLUE_LAMP,.006,root)
    y=-.08
    base=roof_z(0,y)+.042
    for x in [-.43,.43]:
        foot=roof_z(x,y)
        cube("Patrol lightbar foot",(x,y,(foot+base)*.5),(.11,.16,base-foot+.01),RUBBER,.009,root)
        for offset in [-.092,.092]:
            underlay=roof_z(x,y+offset)
            cube("Lightbar mounting tab",(x,y+offset,underlay+.007),
                 (.082,.046,.020),DARK,.006,root)
            cylinder("Lightbar foot fastener",(x,y+offset,underlay+.021),
                     .012,.012,METAL,False,6,root)
    shell=[]
    for elevation,w,d in [(0,.60,.099),(.012,.633,.126),(.069,.627,.124),(.085,.602,.104)]:
        ring=[]
        for i in range(48):
            a=math.tau*i/48
            c,sn=math.cos(a),math.sin(a)
            ring.append((w*math.copysign(abs(c)**.45,c),y+d*math.copysign(abs(sn)**.45,sn),base+elevation))
        shell.append(ring)
    profile_loft("Patrol lightbar extrusion",shell,DARK,root)
    for side in [-1,1]:
        for i in range(5):
            x=side*(.10+.104*i)
            for face in [-1,1]:
                depth=y+face*(.124-.010*(abs(x)/.59)**4)
                cube("Blue lens surround",(x,depth,base+.042),(.100,.018,.055),foil_blue,.008,root)
                cube("FlashBlue_Left" if side<0 else "FlashRed_Right",
                     (x,depth+face*.011,base+.043),(.083,.009,.038),BLUE_LAMP,.004,root)
    rear=text_obj("Bakluckans märkning","POLIS",(.28,2.49,1.03),.18,POLICE_BLUE,root=root)
    rear.rotation_euler=(math.pi/2,0,math.pi)
    return root

def make_police_suv():
    from police_suv_body import build
    return build()


def rear_prismatic_lens(name, x, z, height, finish, root):
    """Moulded lens with a shallow convex face and individual reflector facets."""
    vertices, faces = [], []
    columns, rows = 14, round(height / .007)
    for row in range(rows + 1):
        v = 2 * row / rows - 1
        for column in range(columns + 1):
            u = 2 * column / columns - 1
            # Soften the outline where the lens meets the rubber gasket.
            width = .0635 - .004 * abs(v) ** 8
            vertices.append((x + width*u, 3.127 + .009*(1-u*u) + .003*(1-v*v),
                             z + height*v/2))
    for row in range(rows):
        for column in range(columns):
            a = row*(columns+1) + column
            corners = (a, a+columns+1, a+columns+2, a+1)
            center = [sum(vertices[i][axis] for i in corners)/4 for axis in range(3)]
            center[1] += .00038
            tip = len(vertices)
            vertices.append(center)
            faces.extend((i, corners[(k+1)%4], tip) for k,i in enumerate(corners))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    lens = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(lens)
    lens.parent = root
    mesh.materials.append(finish)


def fit_fire_speedometer(root):
    x, y, z = .57, -2.823, 2.125
    # Keep the dial above the steering rim from the seated driving position.
    binnacle = next(part for part in root.children if part.name.startswith("Driver instrument binnacle"))
    binnacle.location.z += .12
    # Preserve dial clearance at the steering wheel while lowering the hood toward the glass.
    corners = [vertex.co.copy() for vertex in binnacle.data.vertices]
    front = min(v.y for v in corners)
    rear = max(v.y for v in corners)
    bottom = min(v.z for v in corners)
    top = max(v.z for v in corners)
    for vertex in binnacle.data.vertices:
        forward = (rear - vertex.co.y) / (rear - front)
        upper = (vertex.co.z - bottom) / (top - bottom)
        vertex.co.z -= .105 * forward * upper
    for name, depth, radius, finish in (
            ("Speedometer bezel", 0, .110, METAL),
            ("Speedometer dial", .006, .102, BLACK)):
        dial = cylinder(name, (x, y+depth, z), radius, .009, finish, False, 48, root)
        dial.rotation_euler.x = math.pi / 2
    for index in range(25):
        angle = math.radians(-135 + index*270/24)
        major = index % 4 == 0
        radius = .084 if major else .089
        mark = cube("Speed graduation", (x-radius*math.sin(angle), y+.014,
                    z+radius*math.cos(angle)), (.003, .003, .019 if major else .009),
                    HEADLAMP, .001, root)
        mark.rotation_euler.y = -angle
    for speed in range(0, 121, 20):
        angle = math.radians(-135 + speed*270/120)
        label = text_obj("Speed dial numeral", str(speed),
                         (x-.059*math.sin(angle), y+.014, z+.059*math.cos(angle)-.005),
                         .018, HEADLAMP, root=root, flat=True)
        label.rotation_euler = (math.pi/2, 0, math.pi)
        label.location.x += max(v.co.x for v in label.data.vertices)*.5
    needle = cube("Fire speed needle", (x, y+.020, z), (.005, .004, .075),
                  PAINT_RED, .001, root)
    for vertex in needle.data.vertices:
        vertex.co.z += .033
    needle.rotation_euler.y = math.radians(135)
    hub = cylinder("Speedometer spindle", (x, y+.024, z), .010, .007, DARK, False, 16, root)
    hub.rotation_euler.x = math.pi / 2


def fit_fire_cab_headliner(root):
    liner = material("Crew cab headliner fabric", (.48, .46, .42), 0, .92)
    headliner = cube("Moulded headliner", (0, -2.10, 3.028), (1.93, 2.16, .065), liner, .032, root)
    # Set the front edge back further at the corners of the swept windshield.
    for vertex in headliner.data.vertices:
        front_weight = max(0.0, min(1.0, -vertex.co.y / 1.08))
        corner_weight = (abs(vertex.co.x) / .965) ** 2
        vertex.co.y += front_weight * (.045 + .155 * corner_weight)
    cube("Overhead console", (0, -2.94, 2.981), (1.78, .34, .095), liner, .043, root)
    for x in (-.55, .55):
        cube("Cab reading light bezel", (x, -2.93, 2.933), (.157, .091, .015), DARK, .007, root)
        cube("Cab reading light diffuser", (x, -2.93, 2.922), (.134, .069, .012), HEADLAMP, .006, root)
    for x in (-.24, .24):
        cube("Overhead vent recess", (x, -2.95, 2.932), (.20, .084, .013), BLACK, .006, root)
        for row in range(4):
            cube("Overhead vent slat", (x, -2.98 + row*.018, 2.924),
                 (.185, .008, .008), DARK, .003, root)


def shape_fire_cab_roof(root):
    # Raise the stamped upper shell above the windscreen seal. The rear
    # tapers beneath the ladder; the beacon stays level on the front crown.
    beacon_parts = ("Beacon mounting", "Blue beacon lens", "Blue optic bezel",
                    "LED reflector", "FlashBlue_", "FlashRed_", "Forward scene lamp")
    cabin = next(part for part in root.children if part.name == "Fire crew cab")
    for part in root.children:
        if part.name.startswith(beacon_parts):
            part.location.z += .14
        elif part.name == "Fire crew cab":
            frame = part.matrix_local.copy()
            inverse = frame.inverted()
            for vertex in part.data.vertices:
                point = frame @ vertex.co
                height = max(0, min(1, (point.z - 2.93) / .13))
                front = max(0, min(1, (-point.y - .85) / 1.3))
                crown = 1 - .18 * min(1, abs(point.x) ** 4)
                point.z += height * (.075 + .065 * front) * crown
                vertex.co = inverse @ point
    cabin.data.update()
    bpy.context.view_layer.update()
    roof_frame = cabin.matrix_local
    roof_inverse = roof_frame.inverted()
    roof_down = roof_inverse.to_3x3() @ Vector((0,0,-1))
    for foot in (part for part in root.children if part.name.startswith("Beacon mounting foot")):
        frame = foot.matrix_local
        inverse = frame.inverted()
        low = min(vertex.co.z for vertex in foot.data.vertices)
        high = max(vertex.co.z for vertex in foot.data.vertices)
        for vertex in foot.data.vertices:
            point = frame @ vertex.co
            hit, seat, _, _ = cabin.ray_cast(roof_inverse @ Vector((point.x,point.y,4)),roof_down)
            if not hit:
                raise ValueError("Fire engine beacon foot outside the cab roof")
            contact = (roof_frame @ seat).z - .002
            fraction = (vertex.co.z - low) / (high - low)
            point.z = contact + fraction * (point.z - contact)
            vertex.co = inverse @ point


def make_fire_engine():
    cab_red = material("Fire appliance vermilion enamel", (.62, .027, .021), .025, .44)
    root = bpy.data.objects.new("Fire engine | Swedish Rescue Pumper", None)
    bpy.context.collection.objects.link(root)
    root.empty_display_type = "CUBE"
    # Heavy chassis, tall cab, side equipment lockers and deck-mounted hose reels.
    chassis=cube("Ladder chassis", (0, 0.12, 1.11), (2.32, 5.95, 0.91), cab_red, 0.18, root)
    # Rolled shoulders and raised parapets enclose the equipment deck.
    deck=[]
    for y,w in ((-.70,1.065),(-.65,1.103),(-.56,1.114),(2.74,1.114),(2.91,1.10),(2.98,1.065)):
        deck.append([(x*w,y,z) for x,z in ((-.98,1.32),(-1,1.40),(-1,2.53),
                   (-.985,2.61),(-.93,2.64),(-.89,2.63),(-.87,2.55),
                   (.87,2.55),(.89,2.63),(.93,2.64),(.985,2.61),(1,2.53),(1,1.40),(.98,1.32))])
    profile_loft("Rescue body with raised roof edges",deck,cab_red,root)
    # Share edges between the glass and the cab skin. The windshield bends
    # around the front pillars and rakes back under the roof header.
    vertices,faces,finishes=[],[],[]
    for z,w,front,rear in ((1.12,1.025,-2.89,-.74),(1.17,1.086,-2.945,-.71),
            (1.62,1.105,-2.958,-.71),(1.73,1.104,-2.948,-.71),
            (1.78,1.099,-2.937,-.71),(2.04,1.09,-2.873,-.715),
            (2.425,1.06,-2.765,-.731),(2.469,1.054,-2.746,-.737),
            (2.51,1.051,-2.736,-.740),(2.55,1.044,-2.721,-.748),
            (2.576,1.031,-2.704,-.759),(2.598,1.007,-2.680,-.775),
            (2.610,.973,-2.650,-.796),(2.617,.930,-2.615,-.822)):
        half=[(0,front-.039),(.53*w,front-.031),(.84*w,front),
              (.92*w,front+.036),(.973*w,front+.103),(w,front+.188),
              (w,-1.615),(w,-1.542),(w,-.858),(.985*w,rear)]
        outline=half+[(-x,y) for x,y in reversed(half[1:])]
        n=len(outline)
        base=len(vertices)
        # The front door sill climbs towards the B pillar. The rear door
        # starts a separate sweep and rises again towards the crew compartment.
        sill_lift = (0,0,0,0,0,0,.13,.075,.185,.185)
        for k,(x,y) in enumerate(outline):
            station = min(k,n-k)
            lift = sill_lift[station] if z in (1.73,1.78) else 0
            vertices.append((x,y,z+lift))
        if base:
            for k in range(n):
                q=(k+1)%n
                faces.append((base-n+k,base-n+q,base+q,base+k))
                counterpart=min(k,n-1-k)
                glazed=counterpart in (0,1,2,5,7)
                finishes.append(1 if glazed and 1.78<z<=2.425 else
                                2 if glazed and z in (1.78,2.469) else 0)
    faces.extend((tuple(reversed(range(n))),tuple(range(len(vertices)-n,len(vertices)))))
    finishes.extend((0,0))
    mesh=bpy.data.meshes.new("Crew cab glazing and steelwork")
    mesh.from_pydata(vertices,[],faces)
    truck_glass=material("Laminated panoramic truck glass",(.015,.034,.048),.045,.095)
    shader=next(node for node in truck_glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    shader.inputs["Alpha"].default_value=.60
    for finish in (cab_red,truck_glass,RUBBER):
        mesh.materials.append(finish)
    mesh.polygons.foreach_set("material_index",finishes)
    for face in mesh.polygons:
        face.use_smooth = face.material_index == 1 or face.center.z > 2.47
    cabin=bpy.data.objects.new("Fire crew cab",mesh)
    bpy.context.collection.objects.link(cabin)
    cabin.parent=root
    # Fit each vertical rubber channel to the same stations as the glazing.
    window_edges = ((5, "front"), (6, "pillar"), (7, "pillar"), (8, "rear"))
    for side in (-1, 1):
        for station, edge in window_edges:
            lower = Vector(vertices[4 * n + station])
            waist = Vector(vertices[5 * n + station])
            upper = Vector(vertices[6 * n + station])
            channel = []
            for point in (lower.lerp(waist, .04), lower.lerp(waist, .5), waist,
                          waist.lerp(upper, .45), waist.lerp(upper, .8),
                          waist.lerp(upper, .98)):
                ring = []
                for dy, rise in ((-.006, -.001), (-.004, .004), (.004, .004), (.006, -.001)):
                    hit, surface, _, _ = cabin.ray_cast(
                        (side * 1.5, point.y + dy, point.z), (-side, 0, 0))
                    if not hit:
                        raise ValueError(f"{edge} window channel outside crew cab")
                    ring.append((surface.x + side * rise, surface.y, surface.z))
                channel.append(ring)
            profile_loft(f"Crew door window {edge} seal", channel, RUBBER, root)
    upholstery=material("Fire crew woven graphite",(.065,.080,.084),.02,.8)
    cube("Crew cab floor",(0,-1.78,1.45),(2.03,1.91,.09),DARK,.035,root)
    for x in [-.57,.57]:
        for y in [-2.12,-1.13]:
            cube("Crew seat cushion",(x,y,1.63),(.49,.46,.12),upholstery,.049,root)
            back=cube("Crew seat back",(x,y+.177,1.87),(.485,.124,.47),upholstery,.045,root)
            back.rotation_euler.x=-.10
            cube("Crew head restraint",(x,y+.203,2.16),(.30,.12,.16),upholstery,.044,root)
    cube("Crew dashboard top",(0,-2.628,1.80),(1.96,.376,.135),DARK,.054,root)
    cube("Driver instrument binnacle",(.57,-2.535,1.90),(.47,.23,.17),BLACK,.046,root)
    bpy.ops.mesh.primitive_torus_add(location=(.57,-2.37,1.902),rotation=(math.radians(49),0,0),
                                    major_radius=.168,minor_radius=.015,major_segments=36,minor_segments=10)
    steering=bpy.context.object
    steering.name="Crew cab steering rim"
    steering.data.materials.append(RUBBER)
    steering.parent=root
    cube("Crew steering crossbar",(.57,-2.37,1.902),(.32,.035,.045),DARK,.012,root)
    cube("Dispatch terminal casing",(-.072,-2.53,1.911),(.27,.067,.157),BLACK,.016,root)
    cube("Dispatch terminal display",(-.072,-2.491,1.915),(.242,.012,.129),GLASS_HI,.006,root)
    shutter_finish = material("Satin silver shutter slats", (.76,.79,.80), .24, .42)
    def shutter_hardware(center, outward, width, height):
        # Local coordinates run along the slats, out from the face and upwards.
        nx,ny=outward
        def fitting(name, along, depth, up, span, thickness, rise, finish, bevel):
            x,y,z=center
            loc=(x+nx*depth-ny*along,y+ny*depth+nx*along,z+up)
            dims=(thickness,span,rise) if nx else (span,thickness,rise)
            return cube(name,loc,dims,finish,bevel,root)
        # The folded bottom rail holds a replaceable seal against the sill.
        fitting("Shutter bottom extrusion",0,.013,.036,
                width-.052,.033,.052,shutter_finish,.006)
        fitting("Shutter bottom weather seal",0,.012,.007,
                width-.058,.027,.014,RUBBER,.004)
        for end in (-1,1):
            fitting("Shutter guide rail",end*(width/2-.013),.007,height/2,
                    .026,.026,height,METAL,.005)
            fitting("Lift handle bracket",end*width*.36,.035,.086,
                    .032,.077,.068,METAL,.009)
        fitting("Shutter lift handle",0,.067,.088,width*.75,.028,.032,METAL,.010)
        fitting("Shutter lock bezel",0,.012,.153,.074,.025,.064,DARK,.010)
        fitting("Shutter lock barrel",0,.027,.153,.043,.009,.036,METAL,.004)
        fitting("Shutter keyway",0,.032,.153,.007,.003,.020,BLACK,.001)
    side_reflector = material("Amber side reflector acrylic", (.68,.23,.014), .14, .28)
    for side in (-1,1):
        for y in (-.10,1.08,2.26):
            low = 1.19 if y > 0 else .91
            high = 2.47
            cube("Locker gasket",(side*1.119,y,(high+low)/2),(.045,1.16,high-low),BLACK,.018,root)
            cube("Roller shutter",(side*1.147,y,(high+low)/2),(.041,1.11,high-low-.045),shutter_finish,.015,root)
            for row in range(2):
                for col in range(4):
                    finish = PAINT_YELLOW if (row+col)%2 else cab_red
                    cube("Locker reflective check",(side*1.171,y+(col-1.5)*.274,1.63+row*.155),
                         (.007,.274,.155),finish,.001,root,bevel_segments=1)
            # The bottom extrusion forms the first break in the slat profile.
            for rib in range(2,int((high-low)/.081)):
                cube("Shutter seam",(side*1.176,y,low+rib*.081),(.006,1.10,.006),DARK,0,root)
            shutter_hardware((side*1.168,y,low+.023),(side,0),1.11,high-low-.046)
        for y,z in ((-.63,.84),(.49,.86),(2.83,.86)):
            cube("Side reflector gasket",(side*1.151,y,z),(.045,.150,.068),RUBBER,.010,root)
            cube("Amber side reflector lens",(side*1.178,y,z),(.018,.126,.049),side_reflector,.008,root)
        for row in range(2):
            for col in range(8):
                y = -2.63+col*.246
                finish = PAINT_YELLOW if (row+col)%2 else cab_red
                for front,rear in ((-2.735,-1.623),(-1.597,-.755)):
                    start=max(front+.009,y-.119)
                    end=min(rear-.009,y+.119)
                    if end>start:
                        cube("Crew door reflective check",(side*1.176,(start+end)/2,1.31+row*.14),
                             (.008,end-start,.137),finish,.003,root)
        for start,end in ((-.75,.71),(1.57,1.92)):
            cube("High visibility lower trim",(side*1.164,(start+end)/2,.95),
                 (.018,end-start,.075),PAINT_YELLOW,.006,root)
        # The two pressed door skins bridge the wider lower apron and the
        # narrower window sill. Leave a visible shut line between the doors.
        for front,rear in ((-2.735,-1.623),(-1.597,-.755)):
            courses=[]
            for z,d,inset in ((1.153,1.159,.034),(1.177,1.167,.015),
                              (1.246,1.168,.006),(1.347,1.160,.004),
                              (1.446,1.164,.004),(1.495,1.171,.005),
                              (1.523,1.172,.005),(1.572,1.128,.006),
                              (1.626,1.121,.007),(1.699,1.122,.010),
                              (1.724,1.107,.016)):
                courses.append([(side*x,y,z) for x,y in
                    ((1.093,front+inset),(d-.005,front+inset),(d,front+inset+.022),
                     (d,rear-inset-.022),(d-.005,rear-inset),(1.093,rear-inset))])
            panel=profile_loft("Pressed crew door panel",courses,cab_red,root)
            handle_y=rear-.147
            pocket=cube("Handle pocket former",(side*1.134,handle_y,1.656),
                        (.050,.202,.095),None,.021)
            cut=panel.modifiers.new("Stamped handle recess","BOOLEAN")
            cut.operation="DIFFERENCE"
            cut.object=pocket
            bpy.context.view_layer.objects.active=panel
            bpy.ops.object.modifier_apply(modifier=cut.name)
            bpy.data.objects.remove(pocket,do_unlink=True)
            cube("Door handle cup",(side*1.109,handle_y,1.656),(.005,.181,.078),BLACK,.002,root)
            for end in (-1,1):
                cube("Latch pivot",(side*1.117,handle_y+end*.069,1.67),(.017,.022,.023),DARK,.004,root)
            cube("Recessed latch grip",(side*1.123,handle_y,1.67),(.013,.150,.023),DARK,.006,root)
            cube("Door pull satin insert", (side*1.130, handle_y, 1.674),
                 (.004, .122, .009), METAL, .002, root)
            if front < -2:
                lock_y = handle_y + .054
                lock = cylinder("Front door key cylinder", (side*1.113, lock_y, 1.635),
                                .010, .005, METAL, False, 16, root)
                lock.rotation_euler.y = math.pi / 2
                cube("Front door key slot", (side*1.116, lock_y, 1.635),
                     (.002, .009, .003), BLACK, .0008, root)
        # Recess the entry behind the front wheel and expose the step treads.
        recess=cube("Entry recess tool",(side*1.175,-1.088,.792),(.337,.650,.600),None,.044)
        cut=chassis.modifiers.new("Crew entry recess","BOOLEAN")
        cut.object=recess
        cut.operation="DIFFERENCE"
        bpy.context.view_layer.objects.active=chassis
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(recess,do_unlink=True)
        cube("Entry kick panel",(side*1.016,-1.088,.856),(.021,.571,.417),RUBBER,.012,root)
        for z,d in ((.548,1.129),(.828,1.091)):
            cube("Crew entry tread",(side*d,-1.088,z),(.201,.600,.042),METAL,.012,root)
            for i in range(6):
                cube("Tread grip",(side*d,-1.32+i*.093,z+.022),(.163,.028,.009),DARK,.004,root)
        for label, text, center_y, size in (
                ("Cab unit number","711",-2.37,.170),
                ("Cab identity","RÄDDNINGSTJÄNST",-1.29,.059)):
            marking=text_obj(label,text,(side*1.137,center_y,1.583),
                             size,PAINT_WHITE,-side,root,flat=True)
            xs=[vertex.co.x for vertex in marking.data.vertices]
            marking.location.y-=side*(min(xs)+max(xs))*.5
            # Seat the decal against the pressed skin along the window sill.
            for vertex in marking.data.vertices:
                z = marking.location.z + vertex.co.y
                span = min(1,max(0,(z-1.572)/.054))
                panel_x = 1.128 + span*(1.121-1.128)
                vertex.co.z = panel_x + .0015 - abs(marking.location.x)
        for z in (1.93,2.36):
            cube("Mirror bracket foot",(side*1.09,-2.56,z),(.085,.135,.084),RUBBER,.023,root)
            bracket=cube("Swept mirror bracket",(side*1.22,-2.60,z),(.29,.048,.042),BLACK,.014,root)
            bracket.rotation_euler.z=-side*.25
        cube("Mirror carrier",(side*1.34,-2.64,2.15),(.046,.052,.49),BLACK,.016,root)
        for label,z,w,h,tilt,bulge in (("Main",2.245,.213,.305,.035,.006),
                                       ("Wide angle",1.987,.203,.145,.29,.017)):
            # Convex glass and its lip share an outline, tilted towards the driver.
            def mirror_ring(scale, depth):
                ring=[]
                for i in range(40):
                    c=math.cos(math.tau*i/40)
                    sn=math.sin(math.tau*i/40)
                    x=w*.5*scale*math.copysign(abs(c)**.51,c)
                    v=h*.5*scale*math.copysign(abs(sn)**.51,sn)
                    y=depth+.17*x
                    ring.append((side*(1.345+x),-2.635+y*math.cos(tilt)+v*math.sin(tilt),
                                 z+v*math.cos(tilt)-y*math.sin(tilt)))
                return ring
            profile_loft(label+" mirror shell",[mirror_ring(k,d) for k,d in
                         ((.60,-.084),(.90,-.074),(1,-.043),(1,.035),(.95,.048))],BLACK,root)
            profile_loft(label+" mirror glass",[mirror_ring(k,d) for k,d in
                         ((.88,.049),(.70,.050+bulge*.5),(.38,.050+bulge*.9),(.04,.050+bulge))],METAL,root)
        # Wiper blades parked along the lower sweep of the panoramic screen.
        blade=[]
        for i in range(9):
            t=i/8
            x=side*(.063+.82*t)
            z=1.815+.066*t
            y=-2.983+.024*t*t+.26*(z-1.78)
            blade.append([(x,y+dy,z+dz) for dy,dz in ((-.010,0),(0,.009),(.009,0),(0,-.009))])
        profile_loft("Crew cab wiper blade",blade,RUBBER,root)
        arm=[]
        for distance,height,depth,radius in (
                (.23,1.781,-3.000,.014),(.27,1.790,-3.004,.012),
                (.36,1.816,-2.993,.009),(.47,1.847,-2.973,.008)):
            arm.append([(side*distance,depth+dy*radius,height+dz*radius)
                        for dy,dz in ((-1,-.5),(1,-.5),(1,.5),(-1,.5))])
        profile_loft("Cab wiper linkage",arm,DARK,root)
        cube("Cab wiper spindle cap",(side*.23,-3.000,1.779),
             (.050,.030,.026),RUBBER,.009,root)
    # The pumper carries one front axle and one rear axle.
    pumper_running_gear(root,chassis)
    cube("Rear pump compartment",(0,2.75,1.81),(2.15,.46,1.22),cab_red,.065,root)
    for side in (-1,1):
        x = side*.51
        cube("Rear shutter surround",(x,3.065,1.80),(.998,.08,1.57),BLACK,.025,root)
        cube("Rear roller blind",(x,3.115,1.80),(.952,.03,1.51),shutter_finish,.014,root)
        for row in range(2):
            for col in range(4):
                finish = PAINT_YELLOW if (row+col)%2 else cab_red
                cube("Rear reflective check",(x+(col-1.5)*.23,3.135,1.72+row*.145),
                     (.23,.008,.145),finish,.001,root)
        # A shallow folded lip catches light along each aluminium slat.
        # Run the profile through both reflective rows as on the full-size shutter.
        verts, faces = [], []
        for rib in range(1, 35):
            z = 1.045 + rib * 1.51 / 35
            face = len(verts)
            for depth, height in ((3.140, z-.002), (3.143, z), (3.140, z+.002)):
                verts.extend(((x-.474, depth, height), (x+.474, depth, height)))
            faces.extend(((face, face+2, face+3, face+1),
                          (face+2, face+4, face+5, face+3)))
        mesh = bpy.data.meshes.new("Rolled shutter lips")
        mesh.from_pydata(verts, [], faces)
        mesh.update()
        lips = bpy.data.objects.new("Rear shutter slat lips", mesh)
        bpy.context.collection.objects.link(lips)
        lips.parent = root
        lips.data.materials.append(shutter_finish)
        shutter_hardware((x,3.130,1.045),(0,1),.952,1.51)
    # Rear-facing work lights above the pump lockers, clear of the shutter tracks.
    for side in (-1,1):
        x = side*.99
        cube("Rear work light bracket",(x,3.07,2.59),(.14,.13,.055),METAL,.012,root)
        cube("Rear floodlight casing",(x,3.13,2.69),(.21,.12,.18),BLACK,.024,root)
        cube("Rear floodlight glazing",(x,3.193,2.69),(.175,.012,.146),GLASS_HI,.015,root)
        for row in (-1,0,1):
            for column in (-1,0,1):
                cube("Floodlight reflector",(x+column*.05,3.201,2.69+row*.04),
                     (.033,.008,.023),PAINT_WHITE,.006,root)
    # Each strip is cast across the face, turning back towards the two front corners.
    def fascia(name, half_width, height, thickness, depth, corner_rise, finish):
        rings = []
        for i in range(33):
            t = i / 16 - 1
            u = abs(t)
            x = t * half_width
            y = depth + .055*u*u + .14*u**6
            z = height + corner_rise * u**3
            rings.append([(x,y+dy,z+dz*thickness) for dy,dz in
                          ((.11,-.45),(.024,-.50),(0,-.38),(-.009,.12),
                           (.003,.38),(.026,.50),(.11,.42))])
        return profile_loft(name,rings,finish,root)

    # Raised shoulders sweep from the windscreen corners into the lamp aprons.
    for side in (-1,1):
        cheek = []
        for z,inner,outer,depth in (
            (.78,.65,1.065,-3.098),(.85,.62,1.095,-3.122),
            (1.08,.66,1.105,-3.115),(1.18,.72,1.102,-3.093),
            (1.39,.80,1.103,-3.070),(1.54,.85,1.10,-3.048),
            (1.67,.92,1.09,-3.014),(1.74,1.00,1.075,-2.964)):
            cheek.append([(side*x,depth+dy,z) for x,dy in (
                (inner,.12),(inner,.022),(inner+.016,.003),
                (inner+(outer-inner)*.65,.018),(outer-.016,.056),
                (outer,.094),(outer,.24),(inner,.24))])
        profile_loft("Sculpted cab corner apron",cheek,cab_red,root)
        seal = []
        for z,w,y in ((1.78,1.099,-2.937),(2.04,1.09,-2.873),(2.425,1.06,-2.765)):
            seal.append([(side*w*x,y+dy,z) for x,dy in
                         ((.91,.014),(.94,.033),(.978,.079),(.994,.128),
                          (.985,.145),(.95,.075),(.91,.045))])
        profile_loft("Wraparound windshield perimeter",seal,RUBBER,root)
    fascia("Windshield scuttle",1.075,1.769,.044,-2.997,.022,RUBBER)
    fascia("Cab brow over windshield",1.05,2.465,.08,-2.84,.012,BLACK)
    fascia("Reflective eyebrow",.976,2.512,.024,-2.850,.010,PAINT_YELLOW)
    fascia("Upper cab pressing",1.09,1.64,.25,-3.065,.085,cab_red)
    radiator_finish = material("Shadowed radiator core",(.012,.014,.016),.03,.87)
    for z,width,depth in ((1.37,.80,-3.086),(1.124,.73,-3.115)):
        # A rolled trapezoidal mouth surrounds a perforated, recessed insert.
        outline = [(-.89,-.088),(-.82,-.108),(.82,-.108),(.89,-.088),
                   (.995,.060),(1,.085),(.965,.100),(-.965,.100),
                   (-1,.085),(-.995,.060)]
        rings = []
        for scale_x,scale_z,setback in ((1,1,.010),(.985,.95,-.008),
                                        (.960,.80,-.010),(.925,.72,.033)):
            rings.append([(x*width*scale_x,depth+setback+.052*x*x,
                           z+dz*scale_z+.015*x*x) for x,dz in outline])
        profile_loft("Rolled intake surround",rings,RUBBER,root,close_ends=False)
        back = [[(x*width*.94,depth+dy+.052*x*x,z+dz*.76+.015*x*x)
                 for x,dz in outline] for dy in (.045,.055)]
        radiator = profile_loft("Radiator shadow behind screen",back,radiator_finish,root)
        for face in radiator.data.polygons:
            face.use_smooth = False
        stripe = []
        for station in range(25):
            x = width*.81*(station/12-1)
            curve = (x/width)**2
            y = depth-.014+.052*curve
            h = z-.098+.015*curve
            stripe.append([(x,y+dy,h+dz) for dy,dz in
                           ((0,-.008),(0,.008),(.003,.008),(.003,-.008))])
        profile_loft("Reflective lower intake rim",stripe,PAINT_YELLOW,root)
        vertices,faces=[],[]
        pitch=.032
        for row in range(4):
            h=z-.045+row*.029
            for col in range(-26,27):
                center=(col+.5*(row%2))*pitch
                if abs(center)+pitch/2 > width*(.85+.026*row): continue
                base=len(vertices)
                for radius in (.018,.014):
                    for j in range(6):
                        angle=math.tau*j/6+math.pi/2
                        x=center+radius*math.cos(angle)
                        vertices.append((x,depth+.027+.052*(x/width)**2,
                                         h+radius*math.sin(angle)+.015*(x/width)**2))
                for j in range(6):
                    k=(j+1)%6
                    faces.append((base+j,base+k,base+6+k,base+6+j))
        mesh=bpy.data.meshes.new("Stamped intake screen")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(DARK)
        insert=bpy.data.objects.new("Honeycomb intake insert",mesh)
        bpy.context.collection.objects.link(insert)
        insert.parent=root
    for side in (-1,1):
        # The marker follows the sloping cheek below the windscreen.
        for name, finish, lens in (("Upper corner marker housing", BLACK, False),
                                   ("Upper corner running lamp", HEADLAMP, True)):
            sections = []
            for u, z, height in ((.755,1.632,.012),(.79,1.652,.057),
                                 (.875,1.680,.084),(.995,1.692,.108),(1.05,1.684,.080)):
                depth = -3.079 + .105*((u-.755)/.295)**2
                if lens:
                    z += height*.18
                    height *= .32
                    depth -= .009
                sections.append([(side*u,depth+dy,z+height*dz) for dy,dz in
                                 ((0,-.45),(-.004,.29),(.004,.5),(.027,.45),(.027,-.5))])
            profile_loft(name, sections, finish, root)
    for x in [-.56,.56]:
        cube("Beacon mounting foot",(x,-2.32,2.634),(.119,.191,.077),RUBBER,.018,root)
    layers=[]
    for z,w,d in [(2.665,.807,.115),(2.677,.847,.144),(2.709,.852,.147),
                  (2.786,.832,.137),(2.803,.799,.109)]:
        ring=[]
        for i in range(48):
            angle=i*math.tau/48
            c,sn=math.cos(angle),math.sin(angle)
            ring.append((w*math.copysign(abs(c)**.40,c),
                         -2.32+d*math.copysign(abs(sn)**.40,sn),z))
        layers.append(ring)
    profile_loft("Beacon mounting tray",layers[:3],DARK,root)
    lens=material("Blue polycarbonate beacon cover",(.12,.35,.82),.08,.14)
    next(node for node in lens.node_tree.nodes if node.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.25
    lens.surface_render_method="BLENDED"
    shell=[[(x*1.025,-2.32+(y+2.32)*1.19,z+.009) for x,y,z in ring]
           for ring in layers[2:]]
    profile_loft("Blue beacon lens",shell,lens,root)
    smoked_blue=material("Unlit blue LED optics",(.012,.063,.31),.18,.20)
    for side in [-1,1]:
        lit_dies=[]
        for i in range(5):
            x=side*(.224+.125*i)
            for face in [-1,1]:
                y=-2.32+face*(.119-.010*(abs(x)/.8)**4)
                cube("Blue optic bezel",(x,y,2.749),(.118,.025,.065),smoked_blue,.010,root,bevel_segments=1)
                for offset in (-.036,0,.036):
                    loc=(x+offset,y+face*.014,2.750)
                    cube("LED reflector",loc,(.027,.008,.036),METAL,.002,root,bevel_segments=1)
                    lit_dies.append(cube("LED emitter",(loc[0],loc[1]+face*.005,loc[2]),
                                         (.021,.004,.028),BLUE_LAMP,.001,root,bevel_segments=1))
        # Switch all thirty dies on this half together in the game.
        bpy.ops.object.select_all(action="DESELECT")
        for die in lit_dies:
            die.select_set(True)
        bpy.context.view_layer.objects.active=lit_dies[0]
        bpy.ops.object.join()
        lit_dies[0].name="FlashBlue_Left" if side<0 else "FlashRed_Right"
    cube("Forward scene lamp surround",(0,-2.462,2.747),(.300,.025,.080),BLACK,.009,root)
    cube("Forward scene lamp diffuser",(0,-2.479,2.747),(.276,.014,.048),HEADLAMP,.006,root)
    for x in (-.82,.82):
        cube("Deck rail",(x,1.06,2.728),(.046,3.52,.049),METAL,.014,root)
        for y in (-.62,.50,1.66,2.78):
            cube("Deck stanchion",(x,y,2.645),(.041,.04,.164),DARK,.008,root)
    for y in (-.58,2.56):
        cube("Ladder carrier",(0,y,2.64),(1.37,.106,.152),DARK,.018,root)
    for level in range(2):
        w=.33-.052*level
        z=2.747+.088*level
        for side in (-1,1):
            cube("Extension ladder stile",(side*w,.77,z),(.042,4.14,.070),METAL,.009,root)
        for i in range(14):
            cube("Extension ladder rung",(0,-1.17+i*.297+.09*level,z),
                 (2*w,.042,.030),METAL,.008,root)
    cover=material("Clear fire engine lamp cover",(.70,.83,.87),.03,.09)
    shader=next(node for node in cover.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    shader.inputs["Alpha"].default_value=.19
    projector_glass = material("Clear graphite projector lens",(.27,.34,.37),.38,.12)
    headlamp_pockets = []
    for x in (-0.82, 0.82):
        side=1 if x>0 else -1
        # The lens cluster wraps back towards the cab corner. Set each
        # reflector behind a rolled chrome edge in a common rubber housing.
        def light_ring(cx,cz,w,h,depth,corner=.24):
            ring=[]
            for i in range(32):
                angle=i*math.tau/32
                c,sn=math.cos(angle),math.sin(angle)
                u=cx+.5*w*math.copysign(abs(c)**corner,c)
                sweep=(u-.86)/.24
                z=cz-.445+.035*sweep+.5*h*(1-.25*sweep)*math.copysign(abs(sn)**corner,sn)
                ring.append((side*u,depth-.060+.080*((u-.63)/.48)**2,z))
            return ring
        pocket = [light_ring(.866,1.424,.499,.302,d) for d in (-3.24,-2.94)]
        headlamp_pockets.append(profile_loft("Lamp pocket cutter",pocket,RUBBER,root))
        shell=[light_ring(.866,1.424,w,h,d) for w,h,d in
               ((.490,.296,-2.93),(.494,.297,-3.030),(.482,.280,-3.052),(.455,.246,-3.044))]
        profile_loft("Cab headlamp seal",shell,RUBBER,root)
        for cx,w in ((.763,.179),(.945,.156)):
            optic=[light_ring(cx,1.448,w*f,.155*f,d,corner=.58) for f,d in
                   ((1,-3.050),(.94,-3.061),(.81,-3.047),(.63,-3.027))]
            profile_loft("Cab reflector",optic,METAL,root,close_ends=False)
            profile_loft("Cab projector",[
                light_ring(cx,1.448,w*f,.155*f,d,corner=.58) for f,d in
                ((.64,-3.036),(.52,-3.052),(.26,-3.061))],projector_glass,root)
        cover_rings=[light_ring(.861,1.447,w,h,d) for w,h,d in
                     ((.469,.252,-3.060),(.465,.248,-3.067),(.452,.239,-3.073))]
        profile_loft("Swept transparent headlamp cover",cover_rings,cover,root)
        amber=material("Amber cab signal",(.88,.235,.012),.12,.23)
        profile_loft("Cab amber signal",[
            light_ring(.865,1.335,w,h,d) for w,h,d in
            ((.369,.030,-3.052),(.365,.028,-3.055),(.352,.023,-3.058))],amber,root)
        x = side*1.075
        cube("Rear combination lamp seal",(x,3.071,1.47),(.148,.088,.435),RUBBER,.019,root)
        for label,z,height,finish in (
                ("Rear indicator lens",1.610,.105,amber),
                ("Tail lamp",1.468,.167,TAIL_LAMP),
                ("Reversing lens",1.319,.097,GLASS_HI)):
            rear_prismatic_lens(label, x, z, height, finish, root)
    bumper=[]
    for x in (-1.13,-1.11,-1.04,-.88,-.69,-.54,0,.54,.69,.88,1.04,1.11,1.13):
        u=abs(x)/1.13
        setback=.031*u*u+.235*u**7
        low=.355+.115*u**5
        fold=max(0,min(1,(abs(x)-.54)/.22))
        belt=.676+.075*u**3
        bumper.append([(x,-3.115+setback+dy,z) for dy,z in
                       ((.265,low+.029),(.064,low),(.015,low+.025),(-.012,low+.078),
                        (-.014,belt-.052),(.037*fold-.014,belt-.012),
                        (.038*fold-.014,belt+.010),(-.015,belt+.032),
                        (-.018,.934),(-.007,1.013),(.021,1.052),(.060,1.062),(.264,1.030))])
    bumper_shell = profile_loft("Wraparound crew cab bumper",bumper,cab_red,root)
    aprons = [part for part in root.children if part.name.startswith("Sculpted cab corner apron")]
    for pocket in headlamp_pockets:
        for panel in [bumper_shell, *aprons]:
            cut = panel.modifiers.new("Recess for lamp housing", "BOOLEAN")
            cut.object = pocket
            cut.operation = "DIFFERENCE"
            bpy.context.view_layer.objects.active = panel
            bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(pocket, do_unlink=True)
    # Lower cooling mouth flares towards the number plate.
    for name, finish, levels in (
            ("Lower intake surround", RUBBER, ((.565,.746),(.588,.765),(.804,.630),(.817,.610))),
            ("Lower intake grille", DARK, ((.641,.695),(.657,.684))),
            ("Lower intake grille", DARK, ((.719,.651),(.735,.640))),
            ("Lower intake reflective lip", PAINT_YELLOW, ((.818,.613),(.840,.598)))):
        sections = []
        for z, half_width in levels:
            depth = -3.149 if finish == RUBBER else -3.163
            sections.append([(u*half_width,depth+.027*u*u+offset,z)
                             for u,offset in ((-1,.021),(-1,.005),(-.85,0),(0,0),
                                              (.85,0),(1,.005),(1,.021),(0,.024))])
        profile_loft(name,sections,finish,root)
    for side in (-1,1):
        # A recessed foothold below each lamp gives the crew access to the windscreen.
        x = side*.84
        cube("Cab bumper foothold recess",(x,-3.063,1.127),(.35,.105,.131),RUBBER,.032,root)
        cube("Cab bumper step lip",(x,-3.105,1.073),(.365,.116,.027),METAL,.011,root)
        for rib in range(5):
            cube("Step tread ridge",(x+(rib-2)*.061,-3.114,1.088),
                 (.018,.071,.009),DARK,.003,root)
        cube("Fog light seal",(side*.862,-3.076,.606),(.210,.042,.128),BLACK,.023,root)
        cube("Fog lens",(side*.862,-3.101,.606),(.164,.016,.077),GLASS_HI,.018,root)
    cube("Number plate plinth",(0,-3.147,.49),(.49,.035,.13),BLACK,.014,root)
    cube("Reflective registration plate",(0,-3.170,.49),(.46,.010,.104),PAINT_WHITE,.007,root)
    cube("Rear registration plinth",(-.63,3.15,.89),(.51,.026,.137),BLACK,.009,root)
    cube("Rear registration plate",(-.63,3.168,.89),(.484,.012,.114),PAINT_WHITE,.005,root)
    for x in (-.78, -.48):
        cube("Pumper rear plate lamp housing",(x,3.143,.984),(.091,.118,.035),DARK,.008,root)
        cube("Pumper rear plate lamp lens",(x,3.178,.965),(.069,.043,.008),GLASS_HI,.003,root)
    plate_blue = material("Registration blue", (.015,.07,.43), .12, .35)
    for center_x, face_y, center_z, facing in ((0,-3.175,.49,1),(-.63,3.174,.89,-1)):
        heading = 0 if facing == 1 else math.pi
        strip_x = center_x - facing*.204
        cube("Blue country band",(strip_x,face_y-facing*.001,center_z),
             (.039,.003,.096),plate_blue,.002,root)
        for label, value, x, z, size, ink in (
                ("Fleet registration","SJT 711",center_x-facing*.161,center_z-.030,.078,BLACK),
                ("Country code","S",strip_x-facing*.008,center_z-.035,.023,PAINT_WHITE)):
            letters = text_obj(label,value,(x,face_y-facing*.006,z),size,ink,root=root,compact=True)
            letters.rotation_euler = (math.pi/2,0,heading)
        # The carrier supports the lower edge and two screws retain the upper corners.
        for side in (-1,1):
            x = center_x + side*.176
            for label,radius,depth,offset,finish,segments in (
                ("Plate screw backing washer",.008,.004,.002,DARK,20),
                ("Plate screw head",.0054,.004,.005,METAL,16),
            ):
                part = cylinder(label,(x,face_y-facing*offset,center_z+.041),
                                radius,depth,finish,False,segments,root,bevel_segments=1)
                part.rotation_euler.x = math.pi/2
            lower_edge = center_z - (.052 if facing > 0 else .057)
            cube("Plate holder lower clip",(x,face_y-facing*.002,lower_edge),
                 (.027,.016,.013),DARK,.004,root)
        for star in range(12):
            angle = star*math.tau/12
            cube("European plate emblem",
                 (strip_x+.011*math.cos(angle),face_y-facing*.004,center_z+.018+.011*math.sin(angle)),
                 (.003,.002,.003),PAINT_YELLOW,0,root)
    cube("Rear step crossmember",(0,3.05,.81),(2.19,.16,.14),DARK,.022,root)
    for side in (-1,1):
        x=side*.65
        for offset in (-.31,.31):
            bracket=cube("Footboard support",(x+offset,3.18,.718),
                         (.042,.37,.050),METAL,.006,root)
            bracket.rotation_euler.x=-.40
        # Open galvanized grating lets the ground show through the steps.
        bars=[]
        for edge in (-1,1):
            bars.append(cube("Step channel",(x,3.30+edge*.148,.681),(.92,.020,.045),METAL,.007,root))
        for i in range(23):
            bars.append(cube("Step bearing bar",(x+(i-11)*.041,3.30,.683),
                 (.012,.286,.038),METAL,.003,root,bevel_segments=1))
        for i in range(4):
            bars.append(cube("Step cross rod",(x,3.20+i*.066,.693),(.91,.009,.012),METAL,.003,root,bevel_segments=1))
        bpy.ops.object.select_all(action="DESELECT")
        for bar in bars:
            bar.select_set(True)
        bpy.context.view_layer.objects.active=bars[0]
        bpy.ops.object.join()
        bars[0].name="Galvanized rear footboard"
    cube("Tow hitch flange",(0,3.143,.79),(.23,.065,.194),cab_red,.014,root)
    for x in [-.076,.076]:
        for z in [.729,.851]:
            bolt = cylinder("Tow flange bolt",(x,3.183,z),.018,.020,METAL,False,6,root)
            bolt.rotation_euler.x = math.pi/2
    cube("Trailer socket bracket",(.191,3.152,.79),(.116,.052,.121),DARK,.009,root)
    for y, radius, finish, name in [
            (3.189,.047,METAL,"Trailer socket rim"),
            (3.207,.040,BLACK,"Trailer socket weather cap")]:
        socket = cylinder(name,(.191,y,.79),radius,.018,finish,False,32,root)
        socket.rotation_euler.x = math.pi/2
    cube("Trailer socket cap hinge",(.191,3.206,.833),(.043,.023,.017),DARK,.004,root)
    cube("Tow hitch drawbar",(0,3.255,.743),(.12,.246,.065),cab_red,.015,root)
    cylinder("Tow ball neck",(0,3.344,.800),.024,.099,METAL,False,24,root)
    bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,radius=.043,
                                         location=(0,3.344,.856))
    ball=bpy.context.object
    ball.name="Tow ball"
    ball.data.materials.append(METAL)
    for polygon in ball.data.polygons:
        polygon.use_smooth=True
    attach(ball,root)
    # Lengthen the equipment bay between axles without distorting the wheels.
    bpy.context.view_layer.update()
    for part in root.children:
        frame=part.matrix_local.copy()
        inverse=frame.inverted()
        for vertex in part.data.vertices:
            point=frame@vertex.co
            point.z += .46 * max(0,min(1,(point.z-1.75)/.75))
            point.y+=.82*max(0,min(1,(point.y+1.44)/1.98))-.41
            vertex.co=inverse@point
    shape_fire_cab_roof(root)
    fit_fire_cab_headliner(root)
    fit_fire_speedometer(root)
    # These trim pieces never move independently in the game. Keep shutter
    # seams, locker markings, lenses and ladder parts separate: fire_locker.gd
    # addresses those by name when a compartment opens or a light changes.
    for label in ("LED reflector", "Blue optic bezel", "Tread grip", "European plate emblem"):
        parts = [part for part in root.children if part.type == "MESH" and
                 (part.name == label or part.name.startswith(label + "."))]
        if len(parts) < 2:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for part in parts:
            part.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        parts[0].name = "Grouped " + label
    return root

def profile_loft(name, rings, finish, parent, close_ends=True, *, unwrap=False):
    """Join a sequence of equal-sized cross sections into a smooth surface."""
    import bmesh
    width = len(rings[0])
    vertices = [point for ring in rings for point in ring]
    faces = []
    for row in range(len(rings)-1):
        for i in range(width):
            k=row*width
            j=(i+1)%width
            faces.append((k+i,k+j,k+width+j,k+width+i))
    if close_ends:
        faces.extend([tuple(reversed(range(width))),tuple(range(len(vertices)-width,len(vertices)))])
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    if unwrap:
        uv = mesh.uv_layers.new(name="UVMap")
        side_count = width * (len(rings) - 1)
        for face in mesh.polygons:
            if face.index < side_count:
                row, column = divmod(face.index, width)
                for loop, (r, c) in zip(face.loop_indices, (
                    (row, column), (row, column + 1),
                    (row + 1, column + 1), (row + 1, column),
                )):
                    uv.uv[loop].vector = (
                        .025 + .70 * r / (len(rings) - 1),
                        .025 + .95 * c / width,
                    )
                continue
            # Project each cap in the plane where its normal is most direct.
            normal_axis = max(range(3), key=lambda axis: abs(face.normal[axis]))
            u, v = [axis for axis in range(3) if axis != normal_axis]
            points = [vertices[index] for index in face.vertices]
            low_u, high_u = min(point[u] for point in points), max(point[u] for point in points)
            low_v, high_v = min(point[v] for point in points), max(point[v] for point in points)
            base_v = .05 if face.index == side_count else .55
            for loop, point in zip(face.loop_indices, points):
                uv.uv[loop].vector = (
                    .77 + .20 * (point[u] - low_u) / (high_u - low_u),
                    base_v + .40 * (point[v] - low_v) / (high_v - low_v),
                )
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(finish)
    for poly in mesh.polygons:
        poly.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=parent
    return obj

def add_traffic_instrument_graphics(root):
    """Project static instrument and route graphics onto the curved display."""
    finishes = [
        material("Instrument ice blue", (.19,.64,.92), 0,.39),
        material("Instrument neutral scale", (.55,.65,.71), 0,.47),
        material("Instrument route mint", (.26,.77,.58), 0,.48),
    ]
    for finish in finishes:
        shader = next(node for node in finish.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
        shader.inputs["Emission Color"].default_value = shader.inputs["Base Color"].default_value
        shader.inputs["Emission Strength"].default_value = .38

    vertices, faces, palette = [], [], []

    def stroke(start, end, width, finish):
        a,b = Vector(start),Vector(end)
        across = Vector((a.y-b.y,b.x-a.x)).normalized()*width*.5
        first = len(vertices)
        for x,z in (a-across,b-across,b+across,a+across):
            y = -.716 + .077*((x-.38)/.65)**2 + .016 - .013*(z-1.719)/.127
            vertices.append((x,y+.00175,z))
        faces.append((first+3,first+2,first+1,first))
        palette.append(finish)

    for x in (.365,.545):
        origin = Vector((x,1.773))
        for index in range(18):
            def mark(angle, radius):
                return origin + radius*Vector((math.cos(angle),math.sin(angle)))
            angle = math.radians(-38 + index*14)
            stroke(mark(angle,.048),mark(angle+.20,.048),.004,0 if index < 11 else 1)
            if index % 3 == 0:
                stroke(mark(angle,.036),mark(angle,.040),.0025,1)
        stroke(origin,origin+Vector((.020,.024)),.004,1)
        stroke((x-.017,1.744),(x+.017,1.744),.005,0)

    route = [(-.210,1.746),(-.132,1.767),(-.064,1.752),(.031,1.798),(.126,1.793)]
    streets = [((-.211,1.806),(.165,1.829)),((-.193,1.730),(.191,1.743)),
               ((-.162,1.819),(-.090,1.788)),((.019,1.728),(.041,1.766)),
               ((.111,1.814),(.184,1.799))]
    for start,end in streets:
        stroke(start,end,.003,1)
    for index,(start,end) in enumerate(zip(route,route[1:])):
        a,b = Vector(start),Vector(end)
        stroke(a.lerp(b, .035 if index else 0), b.lerp(a, .035), .006,2)

    mesh = bpy.data.meshes.new("Curved display graphics")
    mesh.from_pydata(vertices,[],faces)
    for finish in finishes:
        mesh.materials.append(finish)
    uv = mesh.uv_layers.new(name="Display graphics UV")
    for face,finish in zip(mesh.polygons,palette):
        face.material_index = finish
        for loop,index in zip(face.loop_indices, face.vertices):
            x,_,z = vertices[index]
            uv.data[loop].uv = ((x+.26)/.98, (z-1.719)/.127)
    graphics = bpy.data.objects.new("Curved display graphics",mesh)
    bpy.context.collection.objects.link(graphics)
    graphics.parent = root


def make_bwm(color, name="BWM Y5 N70i", *, patrol=False, estate_lamps=False):
    silver_cabin = color == PAINT_SILVER
    traffic_cabin = color == PAINT_BLUE_CAR or silver_cabin
    detailed_cabin = patrol or color == PAINT_BLACK or traffic_cabin
    registration = {PAINT_BLUE_CAR: "AXL 061", PAINT_SILVER: "AXL 062"}.get(color, "AXL 060")
    grille_edge_finish = material("Satin graphite grille edges", (0.12, 0.135, 0.14), 0.58, 0.33)
    grille_rim_finish = DARK
    grille_vane_finish = DARK
    grille_rib_finish = DARK
    if name.startswith("BWM Y5 N70i"):
        color = color.copy()
        color.name = f"{name} body finish"
        paint = next(node for node in color.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
        paint.inputs["Metallic"].default_value *= .65
        paint.inputs["Roughness"].default_value = .32
        grille_rim_finish = material("Smoked satin grille surround", (.076,.085,.091), .36, .45)
        grille_vane_finish = material("Dark grille vane sides", (.022,.026,.029), .08, .52)
        grille_edge_finish = material("Graphite grille vane faces", (.041,.049,.055), .24, .46)
        grille_rib_finish = RUBBER
    indicator_finish = material("Smoked amber indicator lens", (0.22, 0.10, 0.03), 0.10, 0.31)
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    root.empty_display_type = "CUBE"
    # Front is -Y. The main shell uses a series of cross-sections for a tapered nose,
    # broad shoulder, rounded roof corners and a subtly pinched rear.
    def panel_section(y, width, bottom, shoulder, crown):
        arch = max(math.exp(-((y-axle)/.55)**2) for axle in (-1.52,1.55))
        hip = shoulder - .21 + .10*arch + .035*y
        approach = max(0,min(1,(-y-1.76)/.64))
        sill = bottom-.23 + .242*approach**2*(3-2*approach)
        # Curve inward below the belt and return to the sill. The hood ridge
        # narrows towards the nose and disappears under the windshield.
        ridge = .43+.28*max(0,min(1,(y+2.5)/1.36))
        hood = max(0,min(1,(-y-.98)/.35))
        nose_blend = max(0,min(1,(y+2.50)/.34))
        relief = hood*(.016+.075*nose_blend*(3-2*nose_blend)*nose_blend**2)
        door = math.exp(-((y-.08)/1.0)**4)
        scallop = .048*door
        flank = [(.84,sill),(.945,sill+.035),(.98,sill+.10),
                 (.967-.45*scallop,sill+.17+.095*door),
                 (.951-scallop+.017*arch,hip-.29+.047*door),
                 (.983-.21*scallop,hip-.10),(1,hip-.023),
                 (1,hip),(.994,hip+.035),(.974,shoulder-.025),
                 (.926,shoulder+.025),(.83,crown-.005),
                 (ridge+.062,crown+.009),(ridge+.024,crown+.014+.72*relief),
                 (ridge,crown+.014+relief),(ridge-.05,crown+.016+.91*relief),
                 (ridge*.56,crown+.024+.70*relief)]
        return ([(-x*width,y,z) for x,z in flank] + [(0,y,crown+.035+.64*relief)] +
                [(x*width,y,z) for x,z in reversed(flank)])

    body = mesh_from_rings("SUV continuous sculpted body", [
        (-2.50, .86, .66, 1.37, 1.485), (-2.48, .94, .65, 1.38, 1.49),
        (-2.43, 1.005, .635, 1.42, 1.515), (-2.31, 1.06, 0.61, 1.48, 1.55),
        (-1.88, 1.09, 0.62, 1.49, 1.56), (-1.52, 1.13, 0.61, 1.51, 1.59), (-1.20, 1.12, 0.61, 1.52, 1.60),
        (-0.28, 1.12, 0.61, 1.53, 1.57), (0.82, 1.11, 0.62, 1.51, 1.55),
        (1.75, 1.07, 0.64, 1.45, 1.48), (2.28, 1.04, 0.62, 1.56, 1.61),
        (2.455, .985, .665, 1.53, 1.585), (2.48, 0.97, 0.67, 1.52, 1.58),
    ], color, root, 0, section=panel_section)
    # Smooth the longitudinal control cage before cutting the four wheel wells.
    curvature = body.modifiers.new("Formed body panels", "SUBSURF")
    curvature.levels = 2
    bpy.context.view_layer.objects.active = body
    bpy.ops.object.modifier_apply(modifier=curvature.name)
    # The glasshouse has a high roof, sharply raked windshield, and descending rear screen.
    # Loft a continuous glazed cabin; the aperture frames share its vertices.
    privacy = material("Graphite solar glass", (.018,.030,.036), .43,.13)
    vertices, faces, slots = [], [], []
    levels = [0,.045,.10,.19,.31,.80,.90,.96,1]
    def roof_height(x,y):
        return 2.32-.069*(x/.82)**2-.030*((y-.62)/1.24)**2

    for t in levels:
        width = 1.00 - .105*t - .075*t*t
        front = -1.20 + .75*t + .12*t**9
        rear = 2.38 - .42*t - .16*t**5
        corners = [(front+.13,-width),(front+.055,-width*.95),(front,-width*.80),
                   (front-.055,0),(front,width*.80),(front+.055,width*.95),(front+.13,width)]
        # The quarter-light narrows into the D-pillar at both ends. Pull its
        # lower corner forward to form the return visible in the side photo.
        quarter_end = .875 - .065*max(0,1-t/.30)**2 - .036*t**6
        side_stations = [.31,.34,.64,.665,quarter_end]
        corners += [(front+(rear-front)*u,width) for u in side_stations]
        corners += [(rear-.17,width),(rear-.07,width*.96),(rear,width*.81),
                    (rear+.035,0),(rear,-width*.81),(rear-.07,-width*.96),(rear-.17,-width)]
        corners += [(front+(rear-front)*u,-width) for u in reversed(side_stations)]
        for y,x in corners:
            # The D-pillars tuck in above the haunch. Lift the sill
            # towards the rear quarter window and crown the roof across its width.
            quarter = max(0,min(1,(y-.85)/1.45))
            x *= 1-.065*quarter**2
            crown = .068*t*(1-(x/width)**2)
            vertices.append((x,y,1.52+.73*t+.095*quarter**2*(1-t)+crown-.030*t**3*((y-.62)/1.24)**2))
    n=len(corners)
    for row in range(len(levels)-1):
        for k in range(n):
            q=(k+1)%n
            faces.append((row*n+k,row*n+q,(row+1)*n+q,(row+1)*n+k))
            glazed = .10 <= levels[row] < .90 and k in (2,3,6,8,10,14,15,19,21,23)
            rear_glass = k in (8,10,14,15,19,21)
            slots.append((2 if rear_glass and detailed_cabin else 1) if glazed else 0)
    # Fill the roof with crowned courses, keeping the perimeter welded to the pillars.
    top_start=(len(levels)-1)*n
    previous=top_start
    for scale in (.76,.48,.19):
        current=len(vertices)
        for x,y,_ in vertices[top_start:top_start+n]:
            x*=scale
            y=.62+(y-.62)*scale
            vertices.append((x,y,roof_height(x,y)))
        for k in range(n):
            q=(k+1)%n
            faces.append((previous+k,previous+q,current+q,current+k))
            slots.append(0)
        previous=current
    faces.append(tuple(range(previous,previous+n)))
    slots.append(0)
    mesh=bpy.data.meshes.new("Continuous glazing and pillars")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(color)
    mesh.materials.append(privacy)
    if detailed_cabin:
        rear_tint=privacy.copy()
        rear_tint.name="Rear privacy glazing"
        rear_tint.surface_render_method="BLENDED"
        rear_shader = next(node for node in rear_tint.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
        rear_shader.inputs["Base Color"].default_value = (.009,.017,.021,1)
        rear_shader.inputs["Alpha"].default_value = .85
        mesh.materials.append(rear_tint)
    mesh.polygons.foreach_set("material_index",slots)
    for face in mesh.polygons: face.use_smooth=True
    shell=bpy.data.objects.new("Roof and cabin",mesh)
    bpy.context.collection.objects.link(shell)
    shell.parent=root
    bpy.context.view_layer.update()
    windshield = shell.evaluated_get(bpy.context.evaluated_depsgraph_get())
    def windshield_point(x,z):
        hit,point,_,_=windshield.ray_cast((x,-3,z),(0,1,0))
        if not hit:
            raise ValueError("Wiper outside windshield")
        return point
    for start,end,rise in ((-.78,-.04,.029),(-.03,.77,.057)):
        rings=[]
        for i in range(13):
            t=i/12
            point=windshield_point(start+(end-start)*t,1.608+rise*t+.009*math.sin(math.pi*t))
            width=.009+.005*math.sin(math.pi*t)
            rings.append([(point.x,point.y-.014+dy,point.z+dz) for dy,dz in
                          ((-.009,0),(0,-width),(.006,0),(0,width))])
        profile_loft("Windscreen wiper blade",rings,RUBBER,root)
        arm=[]
        arm_start = .29
        if root.name.startswith("BWM Y5 N70i"):
            # Keep the spindle near the end of the parked blade so the blade lifts clear of the cowl.
            arm_start = .08
            pivot = windshield_point(start + (end - start) * arm_start, 1.573)
            for label, radius, thickness, outset, finish in (
                ("Windscreen wiper spindle seal", .028, .024, .009, RUBBER),
                ("Windscreen wiper spindle cap", .020, .014, .027, DARK),
            ):
                fitting = cylinder(label, (pivot.x, pivot.y - outset, pivot.z),
                                   radius, thickness, finish, axis_x=False, vertices=24, root=root)
                fitting.rotation_euler.x = math.pi / 2
        for t in (0,.35,.70,1):
            point=windshield_point(start+(end-start)*(arm_start+(.57-arm_start)*t),1.573+(.048+rise*.57)*t)
            arm.append([(point.x,point.y-.020+dy,point.z+dz) for dy,dz in
                        ((-.007,-.008),(.007,-.008),(.007,.008),(-.007,.008))])
        profile_loft("Wiper arm",arm,DARK,root)
    if detailed_cabin:
        privacy.surface_render_method = "BLENDED"
        next(node for node in privacy.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .39
        leather = (material("Patrol seat fabric",(.068,.082,.091),.01,.79) if patrol else
                   material("Silver SUV slate upholstery",(.18,.19,.20),.01,.67) if silver_cabin else
                   material("Mocha leather",(.135,.069,.043),.02,.54))
        trim = material("Cabin charcoal", (.024,.025,.026), .02,.68)
        # Open the body between the bulkhead and rear shelf so the
        # footwells and cushions are visible below the window line.
        cavity=cube("Cabin opening tool",(0,.43,1.93),(1.80,2.94,1.62),trim,.115,root)
        cut=body.modifiers.new("Cabin tub","BOOLEAN")
        cut.object=cavity
        cut.operation="DIFFERENCE"
        cut.material_mode="TRANSFER"
        bpy.context.view_layer.objects.active=body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cavity,do_unlink=True)
        cube("Carpeted floor",(0,.43,1.144),(1.61,2.71,.042),trim,.02,root)
        cube("Centre tunnel",(0,-.27,1.335),(.30,.98,.35),trim,.065,root)
        cube("Leather armrest",(0,-.035,1.53),(.32,.48,.105),leather,.048,root)
        if not patrol:
            cube("Rear load cover",(0,1.78,1.51),(1.75,.70,.08),trim,.035,root)
        for side in (-1,1):
            cube("Interior door armrest",(side*.825,.28,1.43),(.13,2.22,.10),trim,.045,root)
            if traffic_cabin:
                bezel = cube("Window control satin surround",(side*.821,-.43,1.482),
                             (.093,.231,.018),grille_edge_finish if silver_cabin else METAL,
                             .008,root,bevel_segments=2)
                cube("Window control recessed carrier",bezel.location+Vector((0,0,.008)),
                     (.080,.216,.013),BLACK,.005,root,bevel_segments=2)
                for y in (-.485,-.399) if side > 0 else (-.45,):
                    for inset in (.020,.055) if side > 0 else (.037,):
                        x = side*(.783+inset)
                        rocker = cube("Window control rocker",(x,y,1.500),
                                      (.029,.041,.013),trim,.004,root,bevel_segments=1)
                        rocker.rotation_euler.x = -.19
                        cube("Window control satin grip",(x,y-.012,1.509),
                             (.024,.007,.004),METAL,.0015,root,bevel_segments=1)
                if silver_cabin and side > 0:
                    cylinder("Mirror adjustment dial",(.821,-.523,1.503),
                             .012,.013,trim,False,16,root,bevel_segments=1)
                    cube("Mirror adjustment dial index",(.821,-.526,1.510),
                         (.011,.004,.003),METAL,.001,root,bevel_segments=1)
                    cube("Rear window lock switch",(.821,-.349,1.499),
                         (.025,.018,.009),trim,.003,root,bevel_segments=1)
        dash_sections=[]
        for x in (-.87,-.79,-.53,-.21,.09,.36,.60,.79,.87):
            taper=abs(x/.87)**3
            dash_sections.append([(x,y+.06*taper,z-.034*taper) for y,z in
                ((-.97,1.63),(-.88,1.703),(-.68,1.707),(-.54,1.674),
                 (-.544,1.615),(-.58,1.574),(-.71,1.535),(-.94,1.55))])
        profile_loft("Padded dashboard",dash_sections,trim,root,unwrap=traffic_cabin)
        display_glass=material("Instrument display glass",(.012,.024,.032),.27,.19)
        display_sections=[]
        for i in range(17):
            x=-.26+i*.98/16
            y=-.716+.077*((x-.38)/.65)**2
            display_sections.append([(x,y+dy,z) for dy,z in
                    ((-.022,1.704),(-.034,1.843),(-.013,1.855),(.003,1.846),
                     (.016,1.719),(.010,1.704))])
        profile_loft("Curved instrument screen",display_sections,display_glass,root,unwrap=traffic_cabin)
        if traffic_cabin:
            add_traffic_instrument_graphics(root)
        vent_offset = .030 if traffic_cabin else 0
        for side in (-1,1):
            cube("Dashboard vent",(side*.697,-.532 + vent_offset,1.636),(.195,.018,.041),BLACK,.008,root)
            for z in (1.635,1.646):
                cube("Vent blade",(side*.697,-.517 + vent_offset,z),(.165,.017,.004),DARK,.001,root)
        for y in (.05,1.15):
            for x in (-.48,.48):
                cube("Seat cushion",(x,y-.185,1.36),(.52,.51,.16),leather,.073,root)
                rings=[]
                for z,w,depth,lean in ((1.33,.235,.083,-.045),(1.45,.272,.10,-.020),(1.57,.24,.09,0),(1.65,.27,.095,.005),
                        (1.82,.25,.073,.039),(1.92,.205,.061,.057),(1.95,.15,.047,.065)):
                    rings.append([(x+w*math.cos(i*math.tau/24),
                        y+lean+depth*math.sin(i*math.tau/24)-.056*abs(math.cos(i*math.tau/24))**3,z)
                        for i in range(24)])
                profile_loft("Contoured seat back",rings,leather,root,unwrap=traffic_cabin)
                cube("Padded head restraint",(x,y+.043,2.015),(.32,.17,.19),leather,.062,root)
        bpy.ops.mesh.primitive_torus_add(major_radius=.157,minor_radius=.021,
            major_segments=36,minor_segments=10,location=(.48,-.37,1.77),
            rotation=(math.radians(110),0,0))
        wheel = bpy.context.object
        wheel.name = "Steering wheel rim"
        wheel.parent = root
        wheel.data.materials.append(trim)
        for face in wheel.data.polygons:
            face.use_smooth=True
        # Work in the tilted plane of the rim so the thumb controls stay
        # flush with the spokes and face the seated driver.
        def steering_point(x,h,depth):
            return (.48+x,-.37-.342*h+.940*depth,1.77+.940*h+.342*depth)
        hub=[]
        for depth,radius in ((-.027,.056),(-.017,.072),(.010,.073),(.027,.065),(.033,.052)):
            hub.append([steering_point(radius*math.cos(i*math.tau/32),
                radius*.89*math.sin(i*math.tau/32),depth) for i in range(32)])
        profile_loft("Steering wheel airbag pad",hub,trim,root,unwrap=traffic_cabin)
        for side in (-1,1):
            arm=[]
            for x,h,thickness in ((.047,-.009,.025),(.081,-.006,.028),
                                   (.113,-.002,.022),(.153,.008,.015)):
                arm.append([steering_point(side*x,h+thickness*math.sin(i*math.tau/12),
                           .006+.014*math.cos(i*math.tau/12)) for i in range(12)])
            profile_loft("Steering wheel thumb control pod",arm,BLACK,root,unwrap=traffic_cabin)
            for x in (.084,.109):
                for h in (-.012,.004):
                    key=cube("Steering wheel thumb key",steering_point(side*x,h,.021),
                             (.020,.005,.011),trim,.002,root)
                    key.rotation_euler.x=math.radians(20)
        if patrol:
            cargo_cavity = cube("Patrol cargo opening tool",(0,1.87,1.56),
                                (1.66,1.02,.92),trim,.055,root)
            cargo_cut = body.modifiers.new("Patrol cargo cavity","BOOLEAN")
            cargo_cut.object = cargo_cavity
            cargo_cut.operation = "DIFFERENCE"
            cargo_cut.material_mode = "TRANSFER"
            bpy.context.view_layer.objects.active = body
            bpy.ops.object.modifier_apply(modifier=cargo_cut.name)
            bpy.data.objects.remove(cargo_cavity,do_unlink=True)
            cube("Cargo organizer floor",(0,1.886,1.139),(1.43,.75,.057),trim,.012,root)
            for x in (-.70,.03,.70):
                cube("Cargo organizer divider",(x,1.886,1.273),(.048,.75,.227),DARK,.012,root)
            cube("Cargo organizer front wall",(0,1.529,1.273),(1.43,.045,.227),DARK,.011,root)
            cube("Cargo organizer retention lip",(0,2.246,1.224),(1.43,.039,.127),DARK,.010,root)
            cone_orange = material("Traffic cone orange",(.95,.153,.018),.02,.61)
            for x in (-.47,-.22):
                cube("Traffic cone rubber base",(x,2.171,1.29),(.226,.063,.22),BLACK,.015,root)
                rings = [[(x+r*math.cos(i*math.tau/24),y,1.29+r*math.sin(i*math.tau/24))
                          for i in range(24)] for y,r in ((2.142,.092),(1.76,.020),(1.741,.016))]
                profile_loft("Stowed traffic cone",rings,cone_orange,root)
                band = [[(x+r*math.cos(i*math.tau/24),y,1.29+r*math.sin(i*math.tau/24))
                         for i in range(24)] for y,r in ((2.016,.06845),(1.949,.0559))]
                profile_loft("Cone reflective collar",band,PAINT_WHITE,root,close_ends=False)
            vest = material("Folded high visibility fabric",(.83,.94,.036),0,.85)
            for z in (1.20,1.245):
                cube("Folded visibility vest",(.36,1.88,z),(.47,.37,.050),vest,.016,root)
            for x in (.238,.482):
                cube("Vest reflective tape",(x,1.88,1.271),(.035,.35,.006),PAINT_WHITE,.002,root)
            cube("Dispatch screen mount",(.14,-.68,1.54),(.075,.10,.17),trim,.015,root)
            cube("Dispatch screen bezel",(.14,-.68,1.65),(.34,.046,.20),BLACK,.019,root)
            cube("Dispatch map display",(.14,-.654,1.65),(.304,.009,.162),GLASS_HI,.004,root)
            cube("Radio console pedestal",(0,-.31,1.457),(.24,.43,.24),trim,.023,root)
            for x in (-.134,.134):
                cube("Radio mounting bracket",(x,-.35,1.616),(.030,.188,.089),METAL,.007,root)
                cylinder("Radio bracket screw",(x,-.292,1.664),.011,.010,DARK,False,8,root)
            cube("Patrol radio chassis",(0,-.35,1.627),(.245,.211,.085),BLACK,.012,root)
            cube("Radio display",(-.018,-.241,1.640),(.101,.008,.031),GLASS_HI,.003,root)
            for x in (-.068,-.035,-.002,.031):
                cube("Radio preset key",(x,-.238,1.609),(.020,.010,.009),METAL,.002,root)
            for x in (-.093,.091):
                dial = cylinder("Radio control dial",(x,-.231,1.635),.019,.025,DARK,False,20,root)
                dial.rotation_euler.x = math.pi/2
            cube("Microphone clip base",(.146,-.235,1.575),(.027,.053,.092),METAL,.006,root)
            cube("Hand microphone",(.167,-.214,1.580),(.049,.058,.103),BLACK,.015,root)
            cube("Microphone push-to-talk key",(.194,-.215,1.587),(.012,.035,.038),DARK,.004,root)
            for z in (1.577,1.588,1.599,1.610):
                cube("Microphone grille slot",(.167,-.184,z),(.028,.004,.003),METAL,.001,root)
            coil = [(.167+.014*math.cos(i*math.tau/8),-.214+.014*math.sin(i*math.tau/8),
                     1.337-i*.0013) for i in range(49)]
            pipe("Coiled microphone lead",coil+[(.142,-.246,1.465),(.098,-.251,1.600)],.004,RUBBER,root)
            bpy.ops.object.select_all(action="DESELECT")
            lead = next(part for part in root.children if part.name.startswith("Coiled microphone lead"))
            lead.select_set(True)
            bpy.context.view_layer.objects.active = lead
            bpy.ops.object.convert(target="MESH")
        for side in (-1,1):
            lower=[]
            for h,x,w in ((-.045,.034,.012),(-.073,.029,.010),(-.116,.017,.009),(-.150,.012,.012)):
                lower.append([steering_point(side*x+w*math.cos(i*math.tau/12),h,
                             .009*math.sin(i*math.tau/12)) for i in range(12)])
            profile_loft("Steering wheel lower fork",lower,DARK,root,unwrap=traffic_cabin)
    spoiler_sections=[]
    for x in (-.83,-.77,-.52,0,.52,.77,.83):
        end=(abs(x)/.83)**3
        spoiler_sections.append([(x,y-.085*end,z-.028*end) for y,z in
                                 ((1.72,2.224),(1.76,2.281),(1.91,2.294),
                                  (2.056,2.264),(2.044,2.222),(1.94,2.215))])
    profile_loft("Tailgate roof spoiler",spoiler_sections,color,root,unwrap=traffic_cabin)
    if root.name.startswith("BWM Y5 N70i"):
        for label, finish, half_width, half_height, outset in (
            ("Centre stop lamp bezel", DARK, .326, .017, .010),
            ("Centre brake lamp", TAIL_LAMP, .310, .010, .015),
        ):
            rings = []
            optical_lens = traffic_cabin and label == "Centre brake lamp"
            stations = 41 if optical_lens else 9
            for station in range(stations):
                u = 2*station/(stations-1) - 1
                x = half_width*u
                taper = (abs(x) / .83) ** 3
                depth = 2.052 - .085 * taper + outset
                height = 2.249 - .028 * taper
                edge = half_height * (.65 if station in (0, stations-1) else 1.0)
                if optical_lens:
                    optic = depth + (.0018 if station % 2 else 0)
                    rings.append([
                        (x, depth-.022, height-edge), (x,depth-.004,height-edge),
                        (x, optic,height-edge*.68), (x,optic,height+edge*.68),
                        (x,depth-.004,height+edge), (x,depth-.022,height+edge),
                    ])
                else:
                    rings.append([(x, depth + y, height + z) for y, z in (
                        (-.022, -edge), (0, -edge), (0, edge), (-.022, edge),
                    )])
            profile_loft(label, rings, finish, root, unwrap=traffic_cabin)
    else:
        cube("Centre brake lamp",(0,2.043,2.25),(.62,.015,.022),TAIL_LAMP,.007,root)
    rear_screen = shell.evaluated_get(bpy.context.evaluated_depsgraph_get())
    def rear_screen_depth(x, z):
        hit, point, _, _ = rear_screen.ray_cast((x,3,z),(0,-1,0))
        if not hit:
            raise ValueError("Rear wiper outside glazing")
        return point.y

    # A tapered pivot cover carries the arm above the spring-curved blade.
    if root.name.startswith("BWM Y5 N70i"):
        pivot_x, pivot_z = .008, 1.656
        pivot_depth = rear_screen_depth(pivot_x, pivot_z)
        fittings = [
            ("Rear wiper pivot seal", .041, .021, .008, RUBBER),
            ("Rear wiper pivot collar", .029, .029, .020, DARK),
        ]
        if traffic_cabin:
            fittings.append(("Rear wiper spindle cap", .024, .012, .038, BLACK))
        for label, radius, thickness, outset, finish in fittings:
            fitting = cylinder(label, (pivot_x, pivot_depth + outset, pivot_z),
                               radius, thickness, finish, axis_x=False, vertices=24, root=root)
            fitting.rotation_euler.x = math.pi / 2
    for name, finish, stations in [
        ("Tailgate wiper blade",RUBBER,[
            (-.22,1.669,.007,.012),(-.10,1.675,.012,.014),
            (.17,1.692,.014,.015),(.40,1.699,.011,.014),(.48,1.70,.006,.011)]),
        ("Tailgate wiper arm",material("Graphite wiper moulding",(.012,.014,.016),.0,.62),[
            (-.034,1.652,.018,.021),(-.009,1.657,.035,.047),
            (.05,1.663,.033,.051),(.10,1.678,.022,.041),
            (.18,1.692,.015,.033),(.24,1.695,.010,.025)])]:
        rings=[]
        for x,z,width,stand in stations:
            ring=[]
            for k in range(12):
                angle=math.tau*k/12
                height=z+width*math.sin(angle)
                depth=rear_screen_depth(x,height)+stand*(1+.45*math.cos(angle))
                ring.append((x,depth,height))
            rings.append(ring)
        profile_loft(name,rings,finish,root,unwrap=traffic_cabin)
    if traffic_cabin:
        # The replaceable rubber edge is seated against the glass underneath the carrier.
        insert = []
        for x,z in ((-.216,1.665),(-.10,1.671),(.17,1.686),(.40,1.693),(.474,1.696)):
            depth = rear_screen_depth(x,z)
            insert.append([(x,depth + y,z + h) for y,h in (
                (.001,-.003),(.007,-.004),(.012,-.001),
                (.012,.004),(.006,.006),(.001,.003),
            )])
        profile_loft("Rear wiper rubber insert",insert,BLACK,root,unwrap=True)

    # The tailgate skin sweeps out beneath the glass, folds above the
    # plate pocket, then returns to the bumper with a shallow lower crease.
    vertices, faces = [], []
    columns = [-1,-.94,-.72,-.51,-.43,-.39,0,.39,.43,.51,.72,.94,1]
    for z, width, bulge, pocket in [
            (.79,.73,.008,0),(.84,.78,.024,0),(.94,.81,.051,0),
            (1.03,.83,.056,0),(1.08,.84,.063,.018),(1.12,.85,.066,.050),
            (1.29,.86,.065,.050),(1.33,.86,.077,.016),
            (1.35,.86,.081,0),(1.39,.85,.063,0),(1.43,.84,.035,0),
            (1.51,.84,.025,0),(1.55,.82,.005,0)]:
        start = len(vertices)
        for i,u in enumerate(columns):
            shoulder = max(0,min(1,(.51-abs(u))/.12))
            y = 2.483 + bulge*(1-u*u) - pocket*shoulder
            vertices.append((width*u,y,z+.014*u*u))
            if start and i:
                n = start+i
                count = len(columns)
                faces.append((n-count-1,n-1,n,n-count))
    mesh = bpy.data.meshes.new("Pressed tailgate outer skin")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(color)
    for face in mesh.polygons:
        face.use_smooth=True
    if traffic_cabin:
        hatch_uv = mesh.uv_layers.new(name="UVMap")
        for loop in mesh.loops:
            point = mesh.vertices[loop.vertex_index].co
            hatch_uv.data[loop.index].uv = ((point.x+.88)/1.76, (point.z-.78)/.80)
    hatch = bpy.data.objects.new("Split tailgate",mesh)
    bpy.context.collection.objects.link(hatch)
    hatch.parent=root
    bpy.context.view_layer.update()
    hatch_skin = hatch.evaluated_get(bpy.context.evaluated_depsgraph_get())
    cube("Plate frame",(0,2.509,1.204),(.59,.012,.154),BLACK,.005,root)
    cube("Registration plate",(0,2.517,1.204),(.56,.007,.132),PAINT_WHITE,.003,root)
    if root.name.startswith("BWM Y5 N70i"):
        seam_vertices = []
        seam_faces = []
        for station in range(29):
            x = .815 * (station / 14 - 1)
            for offset in (-.0028, .0028):
                z = 1.056 + .012 * (x / .815) ** 2 + offset
                hit, point, _, _ = hatch_skin.ray_cast((x, 3, z), (0, -1, 0))
                if not hit:
                    raise ValueError("Lower tailgate seam missed the hatch skin")
                seam_vertices.append((x, point.y + .002, z))
            if station:
                i = station * 2
                seam_faces.append((i - 2, i - 1, i + 1, i))
        seam_mesh = bpy.data.meshes.new("Lower tailgate shut line")
        seam_mesh.from_pydata(seam_vertices, [], seam_faces)
        seam_mesh.materials.append(BLACK)
        seam = bpy.data.objects.new("Lower tailgate shut line", seam_mesh)
        bpy.context.collection.objects.link(seam)
        seam.parent = root
        for x in (-.18, .18):
            cube("Rear plate lamp housing", (x, 2.526, 1.303),
                 (.091, .040, .024), DARK, .006, root)
            cube("Rear plate lamp diffuser", (x, 2.539, 1.291),
                 (.069, .020, .008), PAINT_WHITE, .003, root)
        if traffic_cabin:
            # The camera and release sit between the two registration lamps.
            hit, seat, _, _ = hatch_skin.ray_cast((0,3,1.311),(0,-1,0))
            if not hit:
                raise ValueError("Rear camera missed the registration recess")
            cube("Tailgate release surround",(0,seat.y+.010,seat.z),
                 (.190,.035,.038),RUBBER,.009,root)
            cube("Tailgate release switch",(-.027,seat.y+.027,seat.z),
                 (.103,.012,.022),DARK,.004,root)
            camera_at = seat + Vector((.064,.032,-.004))
            axis = Vector((0,.975,-.222)).normalized()
            lens_finish = material("Rear camera optical glass",(.046,.112,.166),.32,.19)
            for label, radius, depth, offset, finish in (
                ("Tailgate camera bezel",.019,.017,0,DARK),
                ("Tailgate camera lens collar",.012,.007,.010,METAL),
                ("Tailgate camera lens",.008,.005,.014,lens_finish),
            ):
                part = cylinder(label,camera_at+axis*offset,radius,depth,finish,
                                axis_x=False,vertices=24,root=root)
                part.rotation_euler = axis.to_track_quat("Z", "Y").to_euler()
    # Project the gaps onto the pressed door skin at each height.
    bpy.context.view_layer.update()
    surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
    def skin_point(side, y, z):
        hit, point, _, _ = surface.ray_cast((side*2,y,z),(-side,0,0))
        if not hit:
            raise ValueError(f"Door outline missed body at {y}, {z}")
        return (point.x+side*.003,y,z)

    if silver_cabin:
        # Project the rounded fuel flap gap onto the rear quarter above the wheel.
        vertices, faces = [], []
        count = 64
        for index in range(count):
            angle = math.tau * index / count
            along = math.copysign(abs(math.cos(angle))**.45, math.cos(angle))
            high = math.copysign(abs(math.sin(angle))**.45, math.sin(angle))
            for half_width, half_height in ((.108,.081),(.104,.077)):
                vertices.append(skin_point(1,1.69+half_width*along,1.31+half_height*high))
            outer, inner = 2*index, 2*index+1
            next_outer = 2*((index+1) % count)
            faces.append((outer,next_outer,next_outer+1,inner))
        mesh = bpy.data.meshes.new("Fuel filler flap seam")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(RUBBER)
        uv = mesh.uv_layers.new(name="UVMap")
        for face in mesh.polygons:
            u0, u1 = face.index/count, (face.index+1)/count
            for loop, point in zip(face.loop_indices, ((u0,0),(u1,0),(u1,1),(u0,1))):
                uv.data[loop].uv = point
        flap = bpy.data.objects.new("Fuel filler flap seam",mesh)
        bpy.context.collection.objects.link(flap)
        flap.parent = root

    handle_cutters=[]
    for side in (-1, 1):
        # Follow the curved outer hood edge from the lamp to the cowl.
        edge_points, quads = [], []
        for station in range(33):
            t = station/32
            y = -2.43 + 1.36*t
            x = .665+.265*math.sin(t*math.pi/2)
            for offset in (-.004,.004):
                hit, point, normal, _ = surface.ray_cast((side*(x+offset),y,2.5),(0,0,-1))
                if not hit:
                    raise ValueError("Bonnet seam outside front wing")
                edge_points.append(point + normal*.002)
            if station:
                k = 2*station
                face = (k-2,k-1,k+1,k)
                quads.append(face if side>0 else face[::-1])
        seam_mesh = bpy.data.meshes.new("Bonnet edge")
        seam_mesh.from_pydata(edge_points,[],quads)
        seam_mesh.materials.append(RUBBER)
        seam = bpy.data.objects.new("Bonnet shut line",seam_mesh)
        bpy.context.collection.objects.link(seam)
        seam.parent=root
        # Form the wheel opening flange from the skin before the bore is cut.
        for axle in (-1.52,1.55):
            vertices, faces = [], []
            for station in range(49):
                angle = .15+(math.pi-.30)*station/48
                for radius, proud in ((.542,.001),(.548,.012),(.568,.019),
                                      (.594,.012),(.618,.001)):
                    y = axle+radius*math.cos(angle)
                    z = .48+radius*math.sin(angle)
                    x,_,_=skin_point(side,y,z)
                    vertices.append((x+side*proud,y,z))
                if station:
                    for j in range(4):
                        k=(station-1)*5+j
                        face=(k,k+1,k+6,k+5)
                        faces.append(face if side>0 else face[::-1])
            mesh=bpy.data.meshes.new("Pressed wheel arch flange")
            mesh.from_pydata(vertices,[],faces)
            mesh.materials.append(color)
            for poly in mesh.polygons:
                poly.use_smooth=True
            flange=bpy.data.objects.new("Painted wheel arch return",mesh)
            bpy.context.collection.objects.link(flange)
            flange.parent=root
        seams = [
            [(-1.03,1.47),(-1.05,1.31),(-1.00,1.12),(-.94,.88),(-.92,.57)],
            [(.12,1.50),(.11,1.30),(.10,1.10),(.09,.84),(.08,.57)],
            [(1.29,1.49),(1.32,1.32),(1.30,1.17),(1.17,1.03),(1.03,.89),(.97,.57)],
        ]
        vertices, faces = [], []
        for path in seams:
            if root.name.startswith("BWM Y5 N70i"):
                # Resample on the curved skin so long quads cannot cut through the door.
                samples = []
                for (y0,z0), (y1,z1) in zip(path, path[1:]):
                    steps = math.ceil(math.hypot(y1-y0, z1-z0) / .025)
                    samples.extend((y0+(y1-y0)*i/steps, z0+(z1-z0)*i/steps) for i in range(steps))
                path = samples + path[-1:]
            start = len(vertices)
            for y,z in path:
                for offset in (-.006,.006):
                    x, along, height = skin_point(side, y + offset, z)
                    if patrol and .8 < z < 1.25:
                        x += side * .007
                    vertices.append((x, along, height))
            for i in range(start,len(vertices)-2,2):
                quad = (i,i+1,i+3,i+2)
                faces.append(quad if side<0 else quad[::-1])
        mesh = bpy.data.meshes.new("Door shut lines")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(RUBBER)
        gaps = bpy.data.objects.new("Front and rear door gaps",mesh)
        bpy.context.collection.objects.link(gaps)
        gaps.parent=root
        for center_y in (-.035,1.12):
            x,_,z = skin_point(side,center_y,1.39)
            # Cut a shallow oval finger cup into the painted door panel.
            bpy.ops.mesh.primitive_uv_sphere_add(segments=32,ring_count=16,
                location=(x+side*.014,center_y,z))
            tool=bpy.context.object
            tool.scale=(.049,.108,.053)
            bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
            for face in tool.data.polygons:
                face.use_smooth=True
            handle_cutters.append(tool)
            rings=[]
            for along,relief,width in ((-.131,.003,.010),(-.118,.012,.018),
                    (-.091,.029,.023),(-.051,.041,.021),(.026,.045,.018),
                    (.078,.039,.019),(.105,.022,.022),(.117,.003,.015)):
                y=center_y+along
                skin_x,_,_=skin_point(side,y,z)
                rings.append([(skin_x+side*(relief+.012*math.cos(i*math.tau/12)),y,
                    z+.013+width*math.sin(i*math.tau/12)) for i in range(12)])
            pull = profile_loft("Painted bridge door pull",rings,color,root)
            if center_y < 0 and root.name.startswith("BWM Y5 N70i"):
                sensor_outline = ((.046,-.005),(.078,-.005),(.082,-.002),(.082,.002),
                                  (.078,.005),(.046,.005),(.042,.002),(.042,-.002))
                sensor_vertices = []
                for along, height in (*sensor_outline, (.062,0)):
                    hit, point, normal, _ = pull.ray_cast(
                        (side * 1.6, center_y + along, z + .013 + height), (-side, 0, 0))
                    if not hit:
                        raise ValueError("Keyless sensor outside door pull")
                    sensor_vertices.append(point + normal * .0016)
                sensor_mesh = bpy.data.meshes.new("Keyless door sensor")
                center = len(sensor_outline)
                sensor_faces = [(center, i, (i + 1) % center)[::side] for i in range(center)]
                sensor_mesh.from_pydata(sensor_vertices, [], sensor_faces)
                sensor_mesh.materials.append(DARK)
                sensor = bpy.data.objects.new("Keyless door sensor", sensor_mesh)
                bpy.context.collection.objects.link(sensor)
                sensor.parent = root
        sill_rings=[]
        for y,width,height in ((-1.04,.045,.04),(-.84,.085,.09),
                (-.38,.091,.082),(.50,.094,.075),(.94,.085,.09),(1.10,.047,.044)):
            sill_rings.append([(side*(1.025+dx*width),y,.56+dz*height)
                               for dx,dz in ((0,0),(.9,.1),(1,.46),(.66,1),(0,.94))])
        profile_loft("Formed sill extension",sill_rings,DARK,root)
        def mirror_ring(y,w,h):
            ring=[]
            for i in range(40):
                angle=math.tau*i/40
                c,sn=math.cos(angle),math.sin(angle)
                dx=w*math.copysign(abs(c)**.70,c)
                dz=h*math.copysign(abs(sn)**.69,sn)
                ring.append((side*(1.105+dx),y+.17*dx,1.68+dz+.09*dx))
            return ring
        cap=[mirror_ring(y,w,h) for y,w,h in ((-1.025,.040,.029),
             (-1.005,.092,.053),(-.965,.135,.072),(-.916,.155,.082),
             (-.855,.157,.081),(-.821,.151,.076))]
        profile_loft("Mirror painted housing",cap,color,root)
        if registration in ("AXL 061", "AXL 062"):
            # Run the repeater along the outer shoulder of the swept housing.
            optic_rings = []
            for y, width, radius in (
                (-1.005, .092, .003), (-.992, .106, .008),
                (-.965, .135, .009), (-.916, .155, .009),
                (-.875, .156, .007), (-.865, .157, .003),
            ):
                optic_rings.append([
                    (side * (1.105 + width - .001 + radius * math.cos(angle)),
                     y + .17 * width,
                     1.68 + .09 * width - .009 + radius * math.sin(angle))
                    for angle in (math.tau * i / 12 for i in range(12))
                ])
            profile_loft("Mirror indicator optic", optic_rings, indicator_finish,
                         root, unwrap=True)
        if root.name.startswith("BWM Y5 N70i"):
            # Follow the housing loft so the cap joint stays flush around the shell.
            cap_joint = [
                mirror_ring(-.855, .157, .081),
                mirror_ring(-.853, .158, .082),
                mirror_ring(-.850, .158, .082),
                mirror_ring(-.848, .156, .080),
            ]
            profile_loft("Mirror cap joint", cap_joint, RUBBER, root, close_ends=False)
        lip=[cap[-1],mirror_ring(-.814,.151,.076),mirror_ring(-.806,.146,.073),
             mirror_ring(-.806,.138,.065),mirror_ring(-.814,.137,.064)]
        profile_loft("Mirror glass seal",lip,RUBBER,root,close_ends=False)
        # Use a shallow quadratic crown with a closed rim. A tiny final cap
        # keeps the center normals continuous without a collapsed ring.
        glass = [mirror_ring(-.816, .137, .064)]
        for fraction in (1.0, .85, .70, .55, .40, .25, .12, .04):
            crown = .0035 * (1 - fraction**2)
            glass.append(mirror_ring(-.814 + crown, .137*fraction, .064*fraction))
        profile_loft("Convex mirror glass", glass,
            material("Silvered mirror",(.62,.70,.74),.96,.085), root)
        stalk=[]
        for x,y,z,w,h in ((.956,-.932,1.592,.057,.037),(.992,-.919,1.603,.051,.031),
                          (1.041,-.893,1.620,.039,.026),(1.075,-.882,1.641,.043,.033)):
            stalk.append([(side*x,y+w*math.cos(i*math.tau/16),z+h*math.sin(i*math.tau/16))
                          for i in range(16)])
        profile_loft("Swept mirror mount",stalk,BLACK,root)
        rail=[]
        for y,width,height in ((-.34,.018,.009),(-.29,.028,.033),(-.16,.034,.053),
                (.18,.035,.064),(.72,.034,.067),(1.32,.033,.055),
                (1.61,.030,.036),(1.72,.017,.009)):
            x=side*(.71-.027*((y-.65)/1.06)**2)
            z=roof_height(x,y)
            rail.append([(x+width*math.cos(i*math.tau/12),y,
                          z+height*.48+height*.52*math.sin(i*math.tau/12)) for i in range(12)])
        profile_loft("Integrated roof rail",rail,DARK,root)
        cube("Front fender trim", (side * 1.08, -1.37, 1.03), (0.05, 0.18, 0.05), DARK, 0.045, root)
    if root.name.startswith("BWM Y5 N70i"):
        antenna_seal = []
        antenna_shell = []
        roof_surface = shell.evaluated_get(bpy.context.evaluated_depsgraph_get())
        for y, half_width, height in (
            (1.42,.004,.005), (1.44,.024,.014), (1.48,.040,.037),
            (1.54,.045,.073), (1.59,.043,.112), (1.62,.036,.120),
            (1.655,.027,.074), (1.685,.014,.018), (1.695,.003,.005),
        ):
            hit, point, _, _ = roof_surface.ray_cast((0,y,3), (0,0,-1))
            if not hit:
                raise ValueError("Shark fin antenna outside roof")
            z = point.z
            antenna_seal.append([(x,y,z+offset) for x, offset in (
                (-half_width-.003,-.003), (half_width+.003,-.003),
                (half_width+.002,.004), (-half_width-.002,.004),
            )])
            antenna_shell.append([(x,y+.002,z+offset) for x, offset in (
                (-half_width,.002), (half_width,.002), (half_width*.82,height*.49),
                (half_width*.31,height*.94), (0,height), (-half_width*.31,height*.94),
                (-half_width*.82,height*.49),
            )])
        profile_loft("Shark fin antenna seal", antenna_seal, RUBBER, root)
        profile_loft("Painted shark fin antenna", antenna_shell, color, root)
    def fascia(name, side, profile, y, mat, thickness=.11):
        # Return each outer corner towards the wheel arch in plan view.
        vertices = [(side*x, y+.085*x**3+depth, z)
                    for depth in (0,thickness) for x,z in profile]
        n = len(profile)
        faces = [tuple(range(n)), tuple(reversed(range(n,2*n)))]
        faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(vertices,[],faces)
        import bmesh
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        obj = bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = root
        mesh.materials.append(mat)

    for side in (-1,1):
        kidney = [(.018,1.48),(.055,1.53),(.36,1.55),(.50,1.52),(.54,1.46),
                  (.52,1.24),(.47,1.16),(.38,1.12),(.07,1.12),(.034,1.16)]
        # Round the kidney perimeter and sweep a satin lip with a recessed
        # inner wall. Keep the rear edge tucked under the bonnet.
        outline = kidney
        for _ in range(2):
            rounded = []
            for i,(x,z) in enumerate(outline):
                nx,nz = outline[(i+1)%len(outline)]
                rounded.extend(((.75*x+.25*nx,.75*z+.25*nz),
                                (.25*x+.75*nx,.25*z+.75*nz)))
            outline = rounded
        vertices,faces = [],[]
        count = len(outline)
        for scale,y in ((1,-2.493),(.996,-2.516),(.978,-2.529),
                        (.942,-2.529),(.924,-2.519),(.912,-2.503)):
            for x,z in outline:
                vertices.append((side*(.275+(x-.275)*scale),
                                 y+.075*x**3,1.306+(z-1.33)*scale))
        for row in range(5):
            for i in range(count):
                q=(i+1)%count
                face=(row*count+i,row*count+q,(row+1)*count+q,(row+1)*count+i)
                faces.append(face if side<0 else face[::-1])
        mesh=bpy.data.meshes.new("Rolled kidney grille rim")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(grille_rim_finish)
        for poly in mesh.polygons:
            poly.use_smooth=True
        rim=bpy.data.objects.new("Satin grille surround",mesh)
        bpy.context.collection.objects.link(rim)
        rim.parent=root
        inner=[(.275+(x-.275)*.925,1.306+(z-1.33)*.925) for x,z in outline]
        # Sample both edges of the aperture so each vane terminates at the rim.
        def aperture_limits(x):
            hits = []
            for (a,h),(b,k) in zip(inner,inner[1:]+inner[:1]):
                if min(a,b) <= x < max(a,b):
                    hits.append(h+(k-h)*(x-a)/(b-a))
            return min(hits),max(hits)

        vertices,faces = [],[]
        left,right = min(x for x,_ in inner),max(x for x,_ in inner)
        for j in range(33):
            x = left+.0001+(right-left-.0002)*j/32
            for z in aperture_limits(x):
                vertices.append((side*x,-2.505+.075*x**3,z))
            if j:
                k=2*j
                face=(k-2,k,k+1,k-1)
                faces.append(face if side>0 else face[::-1])
        mesh=bpy.data.meshes.new("Radiator recess")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(RUBBER)
        grille=bpy.data.objects.new("Radiator shadow",mesh)
        bpy.context.collection.objects.link(grille)
        grille.parent=root
        # Thin cooling ribs sit behind the paired blades, clipped to the aperture.
        rib_vertices, rib_faces = [], []
        for z in (1.18,1.215,1.25,1.285,1.32,1.355,1.39,1.425,1.46):
            edges = [a+(z-h)*(b-a)/(k-h)
                     for (a,h),(b,k) in zip(inner,inner[1:]+inner[:1])
                     if min(h,k) <= z < max(h,k)]
            if len(edges) != 2:
                continue
            lo, hi = sorted(edges)
            base = len(rib_vertices)
            for j in range(9):
                x = lo+(hi-lo)*j/8
                depth = -2.507+.075*x**3
                rib_vertices.extend([(side*x,depth,z-.003),(side*x,depth-.002,z+.003)])
                if j:
                    i = base+2*j
                    face = (i-2,i,i+1,i-1)
                    rib_faces.append(face if side>0 else face[::-1])
        mesh = bpy.data.meshes.new("Radiator cooling ribs")
        mesh.from_pydata(rib_vertices,[],rib_faces)
        mesh.materials.append(grille_rib_finish)
        ribs = bpy.data.objects.new("Radiator cooling ribs",mesh)
        bpy.context.collection.objects.link(ribs)
        ribs.parent = root
        vertices,faces=[],[]
        for i in range(10):
            # Five paired M blades follow the bowed face of each kidney.
            x=.082+(i//2)*.092+(i%2)*.026
            low,high=aperture_limits(x)
            base=len(vertices)
            for j in range(9):
                t=j/8
                bow=math.sin(math.pi*t)
                for k in range(8):
                    angle=k*math.tau/8
                    vertices.append((side*(x+.012*bow+.007*math.cos(angle)),
                        -2.513+.075*x**3-.012*bow+.005*math.sin(angle),low+(high-low)*t))
            for j in range(8):
                for k in range(8):
                    p=base+8*j
                    face=(p+k,p+(k+1)%8,p+8+(k+1)%8,p+8+k)
                    faces.append(face if side>0 else face[::-1])
        mesh=bpy.data.meshes.new("Cambered grille vanes")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(grille_vane_finish)
        mesh.materials.append(grille_edge_finish)
        for poly in mesh.polygons:
            poly.use_smooth=True
            # The forward facets catch light while the sides stay dark.
            if poly.index % 8 in (5, 6):
                poly.material_index = 1
        slats=bpy.data.objects.new("Kidney grille vanes",mesh)
        bpy.context.collection.objects.link(slats)
        slats.parent=root
        # Cast onto the curved corner from a front-quarter angle. The outer
        # end wraps onto the wing where a front-facing projection would miss.
        direction = Vector((-side*.65,1,0)).normalized()
        def lamp_point(u,v,clearance):
            height = 1.295+.054*u+v*.147
            origin = Vector((side*(.55+.60*u+.65),-3.5,height))
            hit,point,_,_ = surface.ray_cast(origin,direction)
            if not hit:
                raise ValueError(f"Headlamp projection missed at {u}, {v}")
            return point-direction*clearance

        def lamp_patch(label, outline, clearance, finish, dome=0, thickness=0):
            vertices = [lamp_point(u,v,clearance) for u,v in outline]
            mesh = bpy.data.meshes.new(label)
            count = len(vertices)
            faces = [tuple(range(count))]
            if dome:
                perimeter = vertices.copy()
                centre = sum(perimeter,Vector()) / count
                uv_center = sum((Vector(point) for point in outline), Vector((0,0))) / count
                faces.clear()
                for row,(radius,depth) in enumerate(((.78,.58),(.45,.88),(.12,.99))):
                    if thickness:
                        for u,v in outline:
                            point = uv_center.lerp(Vector((u,v)),radius)
                            vertices.append(lamp_point(point.x,point.y,clearance+dome*depth))
                    else:
                        vertices.extend(centre+(p-centre)*radius-direction*dome*depth for p in perimeter)
                    for i in range(count):
                        j=(i+1)%count
                        faces.append((row*count+i,row*count+j,(row+1)*count+j,(row+1)*count+i))
                if thickness:
                    vertices.append(lamp_point(uv_center.x,uv_center.y,clearance+dome))
                    faces.extend((3*count+i,3*count+(i+1)%count,4*count) for i in range(count))
                else:
                    faces.append(tuple(range(3*count,4*count)))
            mesh.from_pydata(vertices,[],faces)
            if dome:
                for polygon in mesh.polygons:
                    polygon.use_smooth = True
            mesh.update()
            if mesh.polygons[0].normal.dot(direction)>0:
                mesh.flip_normals()
            mesh.materials.append(finish)
            element = bpy.data.objects.new(label,mesh)
            bpy.context.collection.objects.link(element)
            element.parent=root
            if thickness:
                shell = element.modifiers.new("Optic wall thickness", "SOLIDIFY")
                shell.thickness = thickness
                bpy.context.view_layer.objects.active = element
                bpy.ops.object.modifier_apply(modifier=shell.name)
                uv = element.data.uv_layers.new(name="Optic UV")
                grid = math.ceil(math.sqrt(len(element.data.polygons)))
                for face in element.data.polygons:
                    column, row = face.index % grid, face.index // grid
                    for index, loop in enumerate(face.loop_indices):
                        angle = math.tau * index / len(face.loop_indices)
                        uv.data[loop].uv = ((column+.5+.39*math.cos(angle))/grid,
                                            (row+.5+.39*math.sin(angle))/grid)

        vertices, faces = [], []
        for station in range(33):
            u = station/32
            taper = max(0,1-u/.17,(u-.78)/.22)**2
            low, high = .46*taper, 1-.36*taper
            for row in range(5):
                t = row/4
                vertices.append(lamp_point(u,low+(high-low)*t,.009+.006*math.sin(t*math.pi)))
                if station and row:
                    k = len(vertices)-1
                    faces.append((k-6,k-1,k,k-5))
        mesh = bpy.data.meshes.new("Continuous lamp housing")
        mesh.from_pydata(vertices,[],faces)
        mesh.update()
        if mesh.polygons[0].normal.dot(direction)>0:
            mesh.flip_normals()
        for poly in mesh.polygons:
            poly.use_smooth=True
        mesh.materials.append(BLACK)
        housing=bpy.data.objects.new("Smoked headlamp housing",mesh)
        bpy.context.collection.objects.link(housing)
        housing.parent=root
        if estate_lamps:
            # The older estate uses two recessed reflector bowls and an amber
            # outer indicator in place of the donor model's LED chevrons.
            reflector = material("Estate polished reflector", (.41,.45,.48), .76, .24)
            bulb = material("Estate halogen bulb", (.43,.40,.34), .13, .22)
            amber = material("Estate indicator amber", (.58,.17,.027), .12, .26)
            cover = material("Estate clear headlight cover", (.73,.82,.88), 0.0, .13)
            next(node for node in cover.node_tree.nodes
                 if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .12
            for u, width, height, beam in ((.25,.134,.30,"Main"),(.57,.158,.347,"Dipped")):
                def optic_outline(rx, ry, shape):
                    points = []
                    for i in range(24):
                        angle = i*math.tau/24
                        c, y = math.cos(angle), math.sin(angle)
                        points.append((u+rx*math.copysign(abs(c)**shape,c),
                                       .53+ry*math.copysign(abs(y)**shape,y)))
                    return points
                lamp_patch("Estate reflector bowl",optic_outline(width,height,.55),.049,
                           reflector,dome=-.030,thickness=.002)
                lamp_patch(f"Estate {beam} beam bulb",optic_outline(.031,.105,1),.024,
                           bulb,dome=.016,thickness=.002)
            lamp_patch("Estate front amber indicator lens",[(.766,.26),(.901,.34),(.947,.52),
                       (.913,.72),(.829,.83),(.767,.77)],.022,amber,dome=.012,thickness=.002)
            bottom, top = [], []
            for station in range(25):
                u = .025 + station * .95 / 24
                taper = max(0,1-u/.17,(u-.78)/.22)**2
                bottom.append((u,.46*taper+.035))
                top.append((u,.965-.36*taper))
            lamp_patch("Estate clear headlight cover",bottom+top[::-1],.057,cover,
                       dome=.013,thickness=.002)
        else:
            for start,end in ((.10,.33),(.34,.60),(.61,.84)):
                lamp_patch("Upper optical trim",[(start,.915),(end,.915),(end,.948),(start,.948)],
                           .020,METAL,thickness=.011)
            for u in (.14,.52):
                lamp_patch("Daytime LED chevron",[(u,.11),(u+.045,.11),(u+.12,.49),
                           (u+.055,.91),(u+.01,.91),(u+.067,.49)],.027,HEADLAMP,thickness=.020)
                lamp_patch("Projector bezel",[(u+.13,.29),(u+.24,.29),(u+.26,.54),
                           (u+.23,.68),(u+.14,.68),(u+.12,.52)],.020,METAL,thickness=.011)
                lamp_patch("Projector lens",[(u+.15,.34),(u+.225,.34),(u+.238,.53),
                           (u+.22,.62),(u+.15,.62),(u+.138,.52)],.0208,GLASS,dome=.026)
            if patrol or root.name.startswith("BWM Y5 N70i"):
                lamp_patch("Front amber indicator", [(.73,.75),(.90,.73),(.94,.78),
                           (.91,.86),(.73,.87)], .024, indicator_finish,thickness=.017)
        duct = [(.015,1.005),(.49,1.014),(.68,1.09),(.80,1.145),(.85,1.115),
                (.845,.755),(.75,.695),(.045,.695)]
        # Blend each corner over a fixed distance so the long lower edge
        # keeps its straight run while the small upper corners remain round.
        rounded=[]
        for i,corner in enumerate(duct):
            v=Vector(corner)
            prev=Vector(duct[i-1])-v
            nxt=Vector(duct[(i+1)%len(duct)])-v
            span=min(.034,prev.length*.34,nxt.length*.34)
            start=v+prev.normalized()*span
            end=v+nxt.normalized()*span
            for step in range(6):
                t=step/5
                rounded.append(start*(1-t)**2+2*t*(1-t)*v+t*t*end)
        vertices, faces, finishes = [], [], []
        profiles=[(1,.009),(.994,.003),(.982,0),(.971,.003),
                  (.96,.011),(.92,.036),(.88,.057)]
        for scale,setback in profiles:
            for x,z in rounded:
                x=.44+(x-.44)*scale
                z=.91+(z-.91)*scale
                vertices.append((side*x,-2.592+.085*x**3+setback,z))
        n=len(rounded)
        for row in range(len(profiles)-1):
            for i in range(n):
                q=(i+1)%n
                face=(row*n+i,row*n+q,(row+1)*n+q,(row+1)*n+i)
                faces.append(face if side<0 else face[::-1])
                finishes.append(int(row>=4))
        backing=tuple(range(len(vertices)-n,len(vertices)))
        faces.append(backing if side<0 else backing[::-1])
        finishes.append(2)
        mesh=bpy.data.meshes.new("Recessed air inlet")
        mesh.from_pydata(vertices,[],faces)
        for mat in (color,DARK,RUBBER):
            mesh.materials.append(mat)
        mesh.polygons.foreach_set("material_index",finishes)
        for polygon in mesh.polygons:
            polygon.use_smooth=polygon.material_index!=2
        inlet = bpy.data.objects.new("Bumper air inlet",mesh)
        bpy.context.collection.objects.link(inlet)
        inlet.parent=root
        # The centre sensor cover interrupts the fins under the plate.
        fascia("Radar cover surround",side,[(0,.716),(.124,.716),(.168,.904),
               (.143,.946),(0,.946)],-2.567,DARK,.022)
        fascia("Radar cover face",side,[(0,.729),(.115,.729),(.153,.900),
               (.134,.931),(0,.931)],-2.570,BLACK,.012)
        for x in (.226,.338,.453):
            fascia("Lower grille fin",side,[(x,.731),(x+.009,.731),
                   (x+.067,.984),(x+.054,.984)],-2.549,BLACK,.024)
        fascia("Outer duct partition",side,[(.546,.715),(.575,.715),
               (.695,1.083),(.661,1.073)],-2.579,DARK,.035)
        # The outer air curtain turns inward at its foot. Project each rim
        # vertex onto the cheek so its visible depth follows the bodywork.
        def cheek_vertex(x,z,depth):
            hit,point,normal,_ = surface.ray_cast((side*x,-3.4,z),(0,1,0))
            if not hit:
                raise ValueError("Air curtain outside bumper cheek")
            return point+normal*depth
        # Shape the painted cheek between the headlamp and duct. The ridge
        # sweeps outward and up, then rolls back into the original wing.
        courses=[]
        for column in range(25):
            u=column/24
            x=.535+.45*u
            fold=1.108+.125*u+.043*math.sin(math.pi*u)
            edge=math.sin(math.pi*u)**1.4
            course=[]
            for dz,relief in ((-.059,0),(-.042,.007),(-.018,.031),(0,.046),
                              (.018,.043),(.047,.028),(.078,.012),(.100,0)):
                course.append(cheek_vertex(x,fold+dz,edge*relief-.001))
            courses.append(course)
        width=len(courses[0])
        vertices=[point for course in courses for point in course]
        faces=[]
        for column in range(len(courses)-1):
            for row in range(width-1):
                i=column*width+row
                face=(i,i+width,i+width+1,i+1)
                faces.append(face if side>0 else face[::-1])
        mesh=bpy.data.meshes.new("Swept headlamp shoulder")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(color)
        for polygon in mesh.polygons:
            polygon.use_smooth=True
        shoulder=bpy.data.objects.new("Painted bumper cheek",mesh)
        bpy.context.collection.objects.link(shoulder)
        shoulder.parent=root
        # Build the slot in horizontal courses so the recessed face follows
        # the wing all the way around the bumper corner.
        courses=[(.658,.819,.879),(.667,.828,.936),(.683,.850,.949),
                 (.710,.875,.954),(.747,.887,.958),(.825,.890,.960),
                 (.930,.893,.961),(1.035,.895,.962),(1.125,.896,.964),
                 (1.145,.898,.962),(1.154,.902,.955),(1.160,.923,.947)]
        vertices,faces,slots=[],[],[]
        samples=((0,.002),(.045,.008),(.10,.012),(.16,.008),(.21,.004),
                 (.50,.004),(.79,.004),(.84,.008),(.90,.012),(.955,.008),(1,.002))
        stride=len(samples)
        for row,(z,left,right) in enumerate(courses):
            for u,depth in samples:
                vertices.append(cheek_vertex(left+(right-left)*u,z,depth))
            if row:
                for k in range(stride-1):
                    i=(row-1)*stride+k
                    quad=(i,i+1,i+1+stride,i+stride)
                    faces.append(quad if side>0 else quad[::-1])
                    slots.append(0 if k in (0,9) else 1 if k in (1,2,7,8) else 2)
        mesh=bpy.data.meshes.new("Air curtain return")
        mesh.from_pydata(vertices,[],faces)
        for finish in (color,DARK,RUBBER):
            mesh.materials.append(finish)
        mesh.polygons.foreach_set("material_index",slots)
        for polygon in mesh.polygons:
            polygon.use_smooth=True
        curtain=bpy.data.objects.new("Outer bumper air curtain",mesh)
        bpy.context.collection.objects.link(curtain)
        curtain.parent=root
        if silver_cabin:
            uv = mesh.uv_layers.new(name="Air curtain UV")
            for loop in mesh.loops:
                row, column = divmod(loop.vertex_index, stride)
                uv.data[loop.index].uv = (samples[column][0], row / (len(courses)-1))
        for z in (.790,.895,1.000,1.105):
            blade=[]
            if silver_cabin:
                profile = ((-.010,.004),(-.008,.021),(.005,.024),(.011,.013),(.009,.004))
                span = (.898,.919,.941,.957)
            else:
                profile = ((-.005,.007),(0,.014),(.005,.012),(.004,.006))
                span = (.902,.925,.953)
            for x in span:
                blade.append([cheek_vertex(x,z+dz,relief) for dz,relief in profile])
            vane = profile_loft("Air curtain louvre",blade,DARK,root,unwrap=silver_cabin)
            if silver_cabin:
                vane.data.materials.append(grille_edge_finish)
                for face in vane.data.polygons[:-2]:
                    if face.index % len(profile) in (1,2):
                        face.material_index = 1
        # Sweep each lens along the tailgate and around the quarter panel.
        stations = [(.34,2.493,.038),(.43,2.496,.078),(.64,2.499,.089),
                    (.70,2.499,.094),(.755,2.498,.118),(.83,2.497,.14),(.92,2.492,.145),(.978,2.464,.135),
                    (1.005,2.393,.105),(1.027,2.29,.065),(1.032,2.23,.012)]
        rear_lamp_layers = [
                ("Smoked rear lamp carrier",BLACK,0,1,0),
                ("Upper ruby light guide",TAIL_LAMP,.25,.27,.006),
                ("Lower ruby light guide",TAIL_LAMP,-.24,.23,.004),
        ]
        if patrol or root.name.startswith("BWM Y5 N70i"):
            rear_lamp_layers.append(("Rear indicator lens", indicator_finish, 0, .16, .008))
        for label, finish, band, thickness, outset in rear_lamp_layers:
            vertices, faces = [], []
            lens_stations = stations[5:9] if label == "Rear indicator lens" else stations
            for x,y,h in lens_stations:
                # The two light guides exchange levels at the tailgate shoulder.
                crossing = max(-1.0,min(1.0,(.755-x)/.085))
                z = 1.395 + .055*x + h*band*crossing
                for edge in (-.5,.5):
                    height = z+h*edge*thickness
                    hit, point, _, _ = hatch_skin.ray_cast((side*x,3,height),(0,-1,0))
                    depth = max(y,point.y+.009) if hit else y
                    vertices.append((side*(x+(outset+.002)*x),depth+outset+.002,height))
            for i in range(0,len(vertices)-2,2):
                face = (i,i+1,i+3,i+2)
                faces.append(face if side>0 else face[::-1])
            mesh = bpy.data.meshes.new(label)
            mesh.from_pydata(vertices,[],faces)
            mesh.materials.append(finish)
            lamp = bpy.data.objects.new(label,mesh)
            bpy.context.collection.objects.link(lamp)
            lamp.parent=root
        # Sloping trim surrounds the paired outlets in each bumper corner.
        soot = material("Carbon inside exhaust", (.004,.004,.005), .03,.84)
        perimeter = [(-.20,-.062),(-.157,.079),(-.118,.095),(.154,.095),
                     (.190,.071),(.155,-.064),(.121,-.086),(-.173,-.086)]
        vertices, faces = [], []
        for scale,depth in ((1,2.534),(.95,2.550),(.86,2.550),(.80,2.531)):
            for x,z in perimeter:
                vertices.append((side*(.735+scale*x),depth,.607+scale*z))
        for row in range(3):
            for i in range(8):
                j=(i+1)%8
                face=(row*8+i,row*8+j,row*8+j+8,row*8+i+8)
                faces.append(face if side<0 else face[::-1])
        faces.append(tuple(range(24,32))[::-side])
        mesh=bpy.data.meshes.new("Recessed exhaust bezel")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(DARK)
        mesh.materials.append(soot)
        for face in mesh.polygons:
            face.use_smooth = face.index < 24
            face.material_index = int(face.index >= 16)
        bezel=bpy.data.objects.new("Exhaust surround",mesh)
        bpy.context.collection.objects.link(bezel)
        bezel.parent=root
        for offset in (-.066,.066):
            if root.name.startswith("BWM Y5 N70i"):
                tip_x = side * .735 + offset
                rings = []
                for depth, radius in ((2.528, .051), (2.560, .054), (2.568, .051),
                                      (2.568, .046), (2.561, .043), (2.532, .043)):
                    rings.append([(tip_x + radius * math.cos(i * math.tau / 24), depth,
                                   .61 + radius * math.sin(i * math.tau / 24)) for i in range(24)])
                profile_loft("Rolled exhaust tip", rings, METAL, root, close_ends=False)
                bore = cylinder("Exhaust bore", (tip_x, 2.533, .61), .0435, .003, soot,
                                axis_x=False, vertices=24, root=root)
                bore.rotation_euler.x = math.pi / 2
                continue
            exhaust_tip = cylinder("Rolled exhaust tip",(side*.735+offset,2.537,.61),.053,.019,DARK,
                            axis_x=False,vertices=32,root=root)
            exhaust_tip.rotation_euler.x=math.pi/2
            bore = cylinder("Exhaust bore",(side*.735+offset,2.546,.61),.046,.003,soot,
                            axis_x=False,vertices=32,root=root)
            bore.rotation_euler.x=math.pi/2
        # Fit the air breather to the curved wing, just aft of the wheel opening.
        def vent_vertex(y,z,relief):
            hit,location,_,_ = body.ray_cast((side*2,y,z),(-side,0,0))
            if not hit:
                raise ValueError("Air breather outside wing")
            return (location.x+side*relief,y,z)
        outline = [(-.978,.775),(-.948,.747),(-.892,.756),(-.826,1.074),
                   (-.835,1.101),(-.890,1.075),(-.944,1.031)]
        rings=[]
        for scale,relief in [(1,.004),(.98,.014),(.84,.019),(.78,.007)]:
            rings.append([vent_vertex(-.90+(y+.90)*scale,.925+(z-.925)*scale,relief)
                          for y,z in outline])
        profile_loft("Fender breather bezel",rings,DARK,root,close_ends=False)
        pocket=material("Breather recess",(.006,.007,.008),.05,.63)
        profile_loft("Fender breather recess",[rings[-1],
            [vent_vertex(y,z,.004) for _,y,z in rings[-1]]],pocket,root)
        for z in (.845,.905,.965,1.025):
            y=-.927+(z-.845)*.23
            blade=[]
            for delta in (-.025,.025):
                blade.append([vent_vertex(y+delta,z+dz,depth) for dz,depth in
                              ((-.006,.009),(.003,.016),(.007,.014),(.003,.008))])
            profile_loft("Fender breather louvre",blade,DARK,root)

    for tool in handle_cutters:
        cut=body.modifiers.new("Stamped finger cup","BOOLEAN")
        cut.object=tool
        cut.operation="DIFFERENCE"
        bpy.context.view_layer.objects.active=body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(tool,do_unlink=True)

    # Sweep the bumper moulding across the tail. Its painted shoulder curls
    # around the quarter panels while the lower insert rises under the boot.
    def bumper_section(x, *_):
        u = abs(x)/1.045
        wrap = .039*u*u + .255*u**10
        rise = .034*u**5
        profile = [(2.19,.51),(2.38,.49),(2.49,.50),(2.513,.535),
                   (2.517,.635),(2.523,.691),(2.546,.726),(2.554,.766),
                   (2.543,.798),(2.511,.812),(2.423,.817),(2.19,.796)]
        return [(x, y-wrap, z+rise) for y,z in profile]

    # Seat each surround and its pipes on the swept bumper face.
    bpy.context.view_layer.update()
    for part in root.children:
        if part.name.startswith(("Exhaust surround","Rolled exhaust tip","Exhaust bore")):
            frame = part.matrix_local.copy()
            inverse = frame.inverted()
            for vertex in part.data.vertices:
                point = frame @ vertex.co
                u = abs(point.x)/1.045
                point.y -= .039*u*u + .255*u**10
                point.z += .034*u**5
                vertex.co = inverse @ point

    sections = [(1.045*i/28,0,0,0,0) for i in range(-28,29)]
    bumper = mesh_from_rings("Wraparound rear bumper",sections,
        material("Rear bumper anthracite", (.014,.016,.019),.18,.44),
        root,.008,section=bumper_section)
    bumper.data.materials.append(color)
    for face in bumper.data.polygons:
        # The upper rub strip catches a continuous body-coloured highlight.
        face.material_index = int(face.center.z > .728)
    if registration in ("AXL 061", "AXL 062"):
        # Align the four sensor faces to the local curvature of the rub strip.
        for x in (-.655, -.265, .265, .655):
            height = bumper_section(x)[7][2]
            hit, point, normal, _ = bumper.ray_cast((x, 3, height), (0, -1, 0))
            if not hit:
                raise ValueError("Parking sensor outside the bumper")
            if normal.y < 0:
                normal.negate()
            for label, radius, depth, offset, finish in (
                ("Parking sensor gasket", .022, .007, .001, RUBBER),
                ("Parking sensor face", .0175, .006, .005, color),
            ):
                sensor = cylinder(label, point + normal * offset, radius, depth,
                                  finish, axis_x=False, vertices=24, root=root)
                sensor.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
    if root.name.startswith("BWM Y5 N70i"):
        # Protect the exposed bumper shoulder immediately behind the hatch.
        tread_finish = material("Textured cargo sill", (.029,.033,.036), .13,.58)
        for label, half_span, depth, length, lift, finish in (
            ("Rear loading sill guard", .735, 2.527, .044, .002, tread_finish),
            ("Rear loading sill inner rib", .709, 2.517, .004, .003, DARK),
            ("Rear loading sill outer rib", .715, 2.534, .004, .002, DARK),
        ):
            rings = []
            for step in range(41):
                x = half_span * (step / 20 - 1)
                section = bumper_section(x)
                wrap = 2.19 - section[0][1]
                end_taper = min(1, max(.18, (half_span - abs(x)) / .035))
                edge = length * .5 * end_taper
                ring = []
                for y_offset, z_offset in ((-edge,0),(edge,0),(edge,.003),(-edge,.003)):
                    y = depth + y_offset - wrap
                    hit, point, _, _ = bumper.ray_cast((x,y,1.5),(0,0,-1))
                    if not hit:
                        raise ValueError("Rear loading sill outside the bumper")
                    ring.append((x,y,point.z + lift + z_offset))
                rings.append(ring)
            profile_loft(label, rings, finish, root)
        reflector_finish = material("Red rear reflector", (.42, .012, .018), .10, .30)
        for side in (-1, 1):
            for label, finish, inner, outer, half_height, outset in (
                ("Rear reflector bezel", DARK, .742, .930, .024, .010),
                ("Rear reflector lens", reflector_finish, .757, .916, .015, .016),
            ):
                rings = []
                for step in range(7):
                    x = side * (inner + (outer - inner) * step / 6)
                    section = bumper_section(x)
                    _, depth, centre = section[7]
                    height = half_height * (.72 if step in (0, 6) else 1.0)
                    rings.append([(x, depth + y, centre + z) for y, z in (
                        (outset - .023, -height), (outset, -height),
                        (outset, height), (outset - .023, height),
                    )])
                profile_loft(label, rings, finish, root)
        diffuser_finish = material("Textured rear diffuser", (.025, .030, .034), .14, .61)
        diffuser_profile = [(2.375, .483), (2.490, .487), (2.528, .514),
                            (2.531, .576), (2.508, .597), (2.470, .563)]
        rings = []
        for x in (-.51, -.47, -.32, 0, .32, .47, .51):
            wrap = .039 * (abs(x) / 1.045) ** 2
            rings.append([(x, y - wrap, z + .020 * (abs(x) / .51) ** 4)
                          for y, z in diffuser_profile])
        profile_loft("Rear diffuser insert", rings, diffuser_finish, root)
        for x in (-.34, -.17, .17, .34):
            blade = [(2.397, .475), (2.518, .450), (2.543, .476),
                     (2.543, .548), (2.492, .560)]
            profile_loft("Rear diffuser strake",
                         [[(x + edge, y, z) for y, z in blade] for edge in (-.013, .013)],
                         diffuser_finish, root)
    # A swept lower edge follows the bumper corners back to the wings.
    vertices, faces = [], []
    for i in range(33):
        x = (i-16)/16
        y = -2.55+.17*abs(x)**2
        z = .65+.056*abs(x)**3
        vertices.extend([(x,y,z),(x,y+.15,z+.018),(x,y+.15,z-.018),(x,y,z-.029)])
        if i:
            for j in range(4):
                k = 4*i
                faces.append((k-4+j,k-4+(j+1)%4,k+(j+1)%4,k+j))
    mesh=bpy.data.meshes.new("Swept front spoiler")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(DARK)
    spoiler=bpy.data.objects.new("Front lower splitter",mesh)
    bpy.context.collection.objects.link(spoiler)
    spoiler.parent=root
    if root.name.startswith("BWM Y5 N70i"):
        shield_finish = material("Bead-blasted underbody aluminum", (.24,.26,.27), .64,.43)
        shield_stations = [(-2.47,.47,.625),(-2.36,.59,.586),
                           (-2.12,.62,.571),(-1.72,.59,.574),(-1.58,.50,.601)]
        profile_loft("Front engine protection plate", [
            [(-width,y,z+.025),(-width*.91,y,z),(width*.91,y,z),
             (width,y,z+.025),(width,y,z+.044),(-width,y,z+.044)]
            for y,width,z in shield_stations
        ], shield_finish, root)
        for side in (-1, 1):
            for y, z in ((-2.32,.580),(-1.76,.569)):
                cylinder("Protection plate fixing bolt", (side*.49,y,z), .014,.018,
                         DARK, False, 6, root)
    wheel_housing_finish = None
    if root.name.startswith("BWM Y5 N70i"):
        wheel_housing_finish = material("Textured charcoal wheel housing", (.018, .019, .020), 0, .92)
    for y in (-1.52, 1.55):
        for side in (-1, 1):
            bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.54, depth=.62,
                location=(side*1.04,y,.48), rotation=(0,math.pi/2,0))
            cutter = bpy.context.object
            cut = body.modifiers.new("Wheel housing", "BOOLEAN")
            cut.object = cutter
            cut.operation = "DIFFERENCE"
            if wheel_housing_finish is not None:
                cutter.data.materials.append(wheel_housing_finish)
                cut.material_mode = "TRANSFER"
            bpy.context.view_layer.objects.active = body
            bpy.ops.object.modifier_apply(modifier=cut.name)
            bpy.data.objects.remove(cutter, do_unlink=True)
            tire_rings=[]
            for offset,radius in ((-.132,.364),(-.144,.412),(-.132,.448),
                    (-.107,.472),(-.085,.480),(-.059,.480),(-.055,.472),
                    (-.051,.480),(.048,.480),(.052,.472),(.056,.480),
                    (.085,.480),(.108,.473),(.130,.452),(.144,.414),(.134,.364)):
                tire_rings.append([(side*(.93+offset),y+radius*math.sin(i*math.tau/64),
                                    .48+radius*math.cos(i*math.tau/64)) for i in range(64)])
            profile_loft("Performance tire",tire_rings+[tire_rings[0]],RUBBER,root,close_ends=False)
            def wheel_shell(name, profile, finish):
                rings = [[(side*depth,y+radius*math.sin(i*math.tau/64),
                           .48+radius*math.cos(i*math.tau/64)) for i in range(64)]
                         for depth,radius in profile]
                return profile_loft(name,rings,finish,root,close_ends=False)

            wheel_shell("Diamond cut rim",[(1.058,.381),(1.079,.382),
                (1.086,.375),(1.083,.364),(1.066,.359)],METAL)
            wheel_shell("Anthracite wheel barrel",[(1.077,.363),(1.042,.353),
                (.935,.348),(.856,.354)],BLACK)
            if root.name.startswith("BWM Y5 N70i"):
                angle = math.pi / 5
                radial = Vector((0, math.sin(angle), math.cos(angle)))
                valve_base = Vector((side * 1.075, y, .48)) + radial * .365
                valve_axis = (Vector((side, 0, 0)) - radial * .55).normalized()
                for label, radius, depth, offset, finish in (
                    ("Tire valve grommet", .012, .012, .003, RUBBER),
                    ("Tire valve stem", .005, .030, .018, METAL),
                    ("Tire valve cap", .007, .013, .033, DARK),
                ):
                    valve = cylinder(label, valve_base + valve_axis * offset,
                                     radius, depth, finish, axis_x=False, vertices=12, root=root)
                    valve.rotation_euler = valve_axis.to_track_quat("Z", "Y").to_euler()
            rotor_profile = [(.978,.178),(.978,.275),(.982,.282),(1.002,.282),
                             (1.006,.275),(1.006,.178),(.978,.178)]
            rotor_finish = material("Rotor swept steel", (.23,.22,.21), .82, .43)
            if root.name.startswith("BWM Y5 N70i"):
                # Recess concentric machining lines into the swept face.
                grooves = [(depth, radius + offset)
                           for radius in (.264, .249, .234, .219, .204)
                           for depth, offset in ((1.006,.002), (1.004,0), (1.006,-.002))]
                rotor_profile[5:5] = grooves
                rotor_finish = material("Satin brake rotor steel", (.28,.29,.30), .58, .48)
            wheel_shell("Brake disc friction ring", rotor_profile, rotor_finish)
            cylinder("Brake disc hat",(side*1.003,y,.48),.181,.041,DARK,vertices=48,root=root)
            if root.name.startswith("BWM Y5 N70i"):
                # The casting wraps over the rotor edge, leaving clearance on both faces.
                profile = ((.931,.239),(.943,.222),(.969,.222),(.969,.288),
                           (1.015,.288),(1.015,.222),(1.051,.222),
                           (1.068,.244),(1.065,.285),(1.049,.311),
                           (.948,.311),(.931,.291))
                caliper_rings = []
                for angle, taper in ((-.36,.020),(-.30,.008),(-.20,0),
                                     (.27,0),(.39,.008),(.45,.020)):
                    ring = []
                    for depth, radius in profile:
                        r = radius + taper * (.5 - (radius - .222) / .089)
                        ring.append((side * depth, y + r * math.cos(angle), .48 + r * math.sin(angle)))
                    caliper_rings.append(ring[::side])
                profile_loft("Red brake caliper casting", caliper_rings, PAINT_RED, root)
            else:
                cube("Red brake caliper",(side*1.034,y+.225,.51),(.062,.094,.212),PAINT_RED,.029,root)
            for lug in range(5):
                angle = math.tau*lug/5
                cylinder("Wheel bolt",(side*1.133,y+.085*math.sin(angle),
                    .48+.085*math.cos(angle)),.014,.016,DARK,vertices=6,root=root)
            vertices, faces, finishes = [], [], []
            for spoke in range(5):
                angle = spoke*math.tau/5
                for branch in (-1,1):
                    # A broad heel at the hub tapers into two swept, polished fingers.
                    base = len(vertices)
                    sections = ((.052,.012,.025,1.121),(.096,.018,.026,1.122),
                                (.15,.022,.022,1.131),(.20,.032,.019,1.137),
                                (.242,.048,.016,1.133),(.31,.074,.014,1.114),
                                (.357,.089,.012,1.088))
                    contour = ((-1,-.023),(-1,-.009),(-.76,-.003),
                               (.27,.004),(.83,.005),(1,.001),(1,-.020))
                    count = len(contour)
                    for radius,spread,width,offset in sections:
                        radius += branch * .0018
                        for edge, depth in contour:
                            tangent = branch*(spread + edge*width)
                            vertices.append((side*(offset+depth),
                                y+radius*math.sin(angle)+tangent*math.cos(angle),
                                .48+radius*math.cos(angle)-tangent*math.sin(angle)))
                    for row in range(len(sections)-1):
                        for k in range(count):
                            i = base+count*row
                            j = (k+1)%count
                            faces.append((i+k,i+j,i+count+j,i+count+k))
                            finishes.append(int(k in (3,4)))
                    for row in (0,len(sections)-1):
                        faces.append(tuple(base+row*count+i for i in range(count)))
                        finishes.append(0)
            mesh = bpy.data.meshes.new("Split spoke forging")
            mesh.from_pydata(vertices,[],faces)
            import bmesh
            bm = bmesh.new()
            bm.from_mesh(mesh)
            bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
            bm.to_mesh(mesh)
            bm.free()
            mesh.materials.append(material("Graphite wheel forging",(.024,.026,.029),.65,.26))
            mesh.materials.append(METAL)
            mesh.polygons.foreach_set("material_index",finishes)
            wheel = bpy.data.objects.new("Five double spokes",mesh)
            bpy.context.collection.objects.link(wheel)
            wheel.parent=root
            cylinder("Centre cap",(side*1.139,y,.48),.071,.018,BLACK,root=root)
            cylinder("Blue hub enamel",(side*1.152,y,.48),.036,.008,POLICE_BLUE,root=root)
    glass_stations = ((-.12,.49),(-.08,.545),(.02,.563),(.62,.566),(1.17,.555),(1.24,.535),(1.27,.48))
    glass_rings=[]
    for y,w in glass_stations:
        top=[(x*w,y,roof_height(x*w,y)+.006) for x in (-1,-.75,-.5,-.25,0,.25,.5,.75,1)]
        glass_rings.append(top+[(x,y,z-.013) for x,y,z in reversed(top)])
    profile_loft("Panoramic sunroof",glass_rings,privacy,root)
    if root.name.startswith("BWM Y5 N70i"):
        # Seal the perimeter along the glass crown and cover the joint between panes.
        front_y, front_width = glass_stations[0]
        rear_y, rear_width = glass_stations[-1]
        perimeter = [(w,y) for y,w in reversed(glass_stations)]
        perimeter += [(front_width*i/4,front_y) for i in range(3,-4,-1)]
        perimeter += [(-w,y) for y,w in glass_stations]
        perimeter += [(rear_width*i/4,rear_y) for i in range(-3,4)]
        seal_loops = []
        for width, height in ((-.010,.007),(0,.011),(.012,.003)):
            seal_loops.append([
                (x,y,roof_height(x,y)+height)
                for x,y in ((x * (1+width/.55), .575+(y-.575)*(1+width/.695))
                            for x,y in perimeter)
            ])
        profile_loft("Panoramic roof perimeter seal",seal_loops,RUBBER,root,close_ends=False)
        pane_joint = []
        for x in (-.561,-.425,-.283,-.142,0,.142,.283,.425,.561):
            pane_joint.append([(x,y,roof_height(x,y)+height) for y,height in (
                (.609,.005),(.611,.010),(.629,.010),(.631,.005),
            )])
        profile_loft("Panoramic roof pane divider",pane_joint,DARK,root)
    if root.name.startswith("BWM Y5 N70i"):
        cube("Front plate holder", (0, -2.531, 1.035), (.754, .108, .208), DARK, .022, root)
    cube("Front plate", (0, -2.596, 1.035), (0.72, 0.035, 0.18), PAINT_WHITE, 0.025, root)
    for rear, depth, height, width in [(True,2.52175,1.204,.56),(False,-2.615,1.035,.72)]:
        facing = -1 if rear else 1
        cube("Blue registration band",(-facing*width*.445,depth,height),
             (width*.09,.002,.12),POLICE_BLUE,.001,root)
        glyphs = bpy.data.curves.new("Registration glyphs","FONT")
        glyphs.body = registration
        glyphs.size = .12
        glyphs.align_x = "CENTER"
        glyphs.align_y = "CENTER"
        lettering = bpy.data.objects.new("Registration " + registration,glyphs)
        bpy.context.collection.objects.link(lettering)
        lettering.parent = root
        lettering.location = (facing*.025,depth,height)
        lettering.rotation_euler = (math.pi/2,0,math.pi if rear else 0)
        glyphs.materials.append(BLACK)
        bpy.ops.object.select_all(action="DESELECT")
        lettering.select_set(True)
        bpy.context.view_layer.objects.active = lettering
        bpy.ops.object.convert(target="MESH")
    # Map the styling mesh to metres. Within each arch, use the same
    # longitudinal and vertical scale so wheels and cutouts stay circular.
    height_scale = 1.765 / 2.3175
    front_axle, rear_axle = -1.52, 1.55
    stations = [(-2.59, -2.38)]
    for old, new in ((front_axle,-1.4875), (rear_axle,1.4875)):
        stations.extend((old+d,new+d*height_scale) for d in (-.56,.56))
    stations.append((2.57,2.555))
    def longitudinal(y):
        for (a,b),(c,d) in zip(stations,stations[1:]):
            if y <= c:
                return b+(y-a)*(d-b)/(c-a)
        return stations[-1][1]
    bpy.context.view_layer.update()
    for part in root.children:
        frame = part.matrix_local.copy()
        inverse = frame.inverted()
        rigid_plate = part.name.startswith(("Front plate","Blue registration band","Registration AXL"))
        for vertex in part.data.vertices:
            point = frame @ vertex.co
            # Carry the bonnet, kidney rims and lamps together over the nose.
            # The centre projects ahead of the swept-back outer cheeks.
            nose = max(0,min(1,(-point.y-1.78)/.63))
            nose = nose*nose*(3-2*nose)
            if root.name.startswith("BWM Y5 N70i"):
                # The bumper sweep starts ahead of the wheel opening at its outer edge.
                arch_side = max(0, min(1, (abs(point.x)-.64)/.09))
                arch_radius = math.hypot(point.y-front_axle, point.z-.48)
                arch_blend = max(0, min(1, (arch_radius-.54)/.21))
                nose *= 1 - arch_side * (1-arch_blend*arch_blend*(3-2*arch_blend))
            across = 0 if rigid_plate else min(1,abs(point.x)/1.05)
            point.y += nose*(.23*across**2-.055)
            bonnet = max(0,min(1,(point.z-1.02)/.50))
            point.z += nose*bonnet*(.068*(1-across**2)+.032*across**5)
            point.x *= 2.004 / 2.296
            point.y = longitudinal(point.y)
            point.z *= height_scale
            vertex.co = inverse @ point

    if silver_cabin:
        bpy.ops.object.select_all(action="DESELECT")
        body.select_set(True)
        bpy.context.view_layer.objects.active = body
        for modifier in list(body.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        while body.data.uv_layers:
            body.data.uv_layers.remove(body.data.uv_layers[0])
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.017)
        bpy.ops.object.mode_set(mode="OBJECT")

    return root

def polish_scene(vehicles, traffic_variants):
    # A clean showroom layout in the editable .blend file.
    for index, root in enumerate(vehicles):
        root.location.x = (index - 1.5) * 8.0
    for index, root in enumerate(traffic_variants):
        root.location = (60, index * 8, 0)
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.scene.render.engine = "BLENDER_EEVEE"
    bpy.context.scene.render.resolution_x = 1200
    bpy.context.scene.render.resolution_y = 720
    bpy.context.scene.render.resolution_percentage = 100
    bpy.context.scene.render.image_settings.file_format = "PNG"
    floor = material("Studio floor", (0.105, 0.145, 0.155), 0.12, 0.7)
    cube("Studio floor", (0, 0, -0.18), (80, 80, 0.28), floor, 0.04)
    bay = material("Parking bay lines", (0.68, 0.73, 0.68), 0.05, 0.6)
    for x in (-16, -8, 0, 8, 16):
        cube("Display bay line", (x, 0, -0.032), (0.045, 9.8, 0.018), bay, 0.008)
    for y in (-4.9, 4.9):
        cube("Display bay line", (0, y, -0.032), (27, 0.045, 0.018), bay, 0.008)
    bpy.ops.object.camera_add(location=(17, -27, 17))
    camera = bpy.context.object
    camera.name = "Vehicle collection camera"
    target = Vector((0, 0.15, 1.05))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 34
    bpy.context.scene.camera = camera
    for name, loc, energy, size, color in (
        ("Large softbox", (0, -8, 16), 5200, 11, (0.79, 0.87, 1.0)),
        ("Warm fill", (-11, 3, 10), 3100, 9, (1.0, 0.79, 0.59)),
        ("Rim light", (10, 5, 12), 3900, 8, (0.62, 0.79, 1.0)),
    ):
        bpy.ops.object.light_add(type="AREA", location=loc)
        light = bpy.context.object
        light.name = name
        light.data.energy = energy
        light.data.shape = "DISK"
        light.data.size = size
        light.data.color = color
        light.rotation_euler = (Vector((0, 0, 1.2)) - light.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.world.color = (0.12, 0.16, 0.17)
    bpy.context.scene.view_settings.view_transform = "AgX"
    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "vehicle_preview.png")
    bpy.context.scene.camera.data.lens = 42
    bpy.context.scene.render.film_transparent = False
    bpy.ops.render.render(write_still=True)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE_DIR, "Axels_Utryckningsfordon.blend"))

def render_bwm_detail():
    """Create a high resolution close-up render from the same front three-quarter view as the reference."""
    clear_scene()
    hero = make_bwm(PAINT_BLACK)
    hero.name = "BWM Y5 N70i | reference study"
    floor_mat = material("Warm grey photographic cyclorama", (0.18, 0.19, 0.19), 0.08, 0.74)
    cube("Seamless studio floor", (0, 0, -0.19), (40, 40, 0.32), floor_mat, 0.08)
    bpy.ops.object.camera_add(location=(9.6, -12.8, 6.1))
    camera = bpy.context.object
    target = Vector((0, 0.0, 1.22))
    camera.rotation_euler = (target - camera.location).to_track_quat("-Z", "Y").to_euler()
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = 7.4
    bpy.context.scene.camera = camera
    for name, loc, energy, size, color in (
        ("Front softbox", (2, -7, 7), 1800, 5.0, (0.83, 0.89, 1.0)),
        ("Warm side strip", (6, 2, 5), 1500, 4.0, (1.0, 0.82, 0.64)),
        ("Roof rim", (-4, 4, 6), 2100, 3.5, (0.69, 0.81, 1.0)),
        ("Grille fill", (-1, -5, 2.8), 500, 2.4, (1.0, 0.94, 0.84)),
    ):
        bpy.ops.object.light_add(type="AREA", location=loc)
        light = bpy.context.object
        light.name = name
        light.data.energy = energy
        light.data.shape = "DISK"
        light.data.size = size
        light.data.color = color
        light.rotation_euler = (Vector((0, 0, 1.15)) - light.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.render.engine = "BLENDER_EEVEE"
    bpy.context.scene.render.resolution_x = 1600
    bpy.context.scene.render.resolution_y = 1000
    bpy.context.scene.render.resolution_percentage = 100
    bpy.context.scene.render.image_settings.file_format = "PNG"
    bpy.context.scene.view_settings.view_transform = "AgX"
    bpy.context.scene.world.color = (0.12, 0.13, 0.14)
    bpy.context.scene.render.filepath = os.path.join(OUT_DIR, "luxury_suv_reference_study.png")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.render.render(write_still=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE_DIR, "luxury_suv_reference_study.blend"))

def export_vehicle(root, filename):
    bpy.ops.object.select_all(action="DESELECT")
    root.location = (0, 0, 0)
    root.select_set(True)
    for child in root.children_recursive:
        child.select_set(True)
    bpy.context.view_layer.objects.active = root
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT_DIR, filename), export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_texcoords=True, export_normals=True, export_materials="EXPORT")

def build_suv_asset(filename):
    """Build one vehicle in isolation so service nodes keep their original names."""
    import sys
    if os.path.dirname(__file__) not in sys.path:
        sys.path.insert(0, os.path.dirname(__file__))
    from suv_finish import prepare
    clear_scene()
    makers = {
        "polisbil": make_police,
        "luxury_suv": lambda: make_bwm(PAINT_BLACK),
        "traffic_suv_blue": lambda: make_bwm(PAINT_BLUE_CAR, "BWM Y5 N70i / Deep blue"),
        "traffic_suv_silver": lambda: make_bwm(PAINT_SILVER, "BWM Y5 N70i / Arctic silver"),
    }
    root = makers[filename]()
    prepare(root)
    bpy.context.preferences.filepaths.save_version = 0
    if filename in ("polisbil", "luxury_suv"):
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE_DIR, filename + ".blend"))
    export_vehicle(root, filename + ".glb")


def main():
    clear_scene()
    ambulance = make_ambulance()
    police = make_police()
    fire = make_fire_engine()
    bwm_black = make_bwm(PAINT_BLACK)
    bwm_silver = make_bwm(PAINT_SILVER, "BWM Y5 N70i / Arctic silver")
    bwm_blue = make_bwm(PAINT_BLUE_CAR, "BWM Y5 N70i / Deep blue")
    export_vehicle(make_taxi(), "taxi.glb")
    export_vehicle(ambulance, "ambulance.glb")
    export_vehicle(police, "polisbil.glb")
    export_vehicle(fire, "brandbil.glb")
    export_vehicle(bwm_black, "luxury_suv.glb")
    export_vehicle(bwm_silver, "traffic_suv_silver.glb")
    export_vehicle(bwm_blue, "traffic_suv_blue.glb")
    polish_scene([ambulance, police, fire, bwm_black], [bwm_silver, bwm_blue])
    render_bwm_detail()
    print("Built Blender source, three emergency vehicles, and a BWM Y5 N70i with traffic variants in", OUT_DIR)

if __name__ == "__main__":
    import sys
    if "--suv" in sys.argv:
        build_suv_asset(sys.argv[sys.argv.index("--suv") + 1])
    else:
        main()
