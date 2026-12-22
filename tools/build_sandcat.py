"""Early Swedish police SandCat study; estimated dimensions pending a period drawing.

Run with Blender in an isolated background process. Reference links and limitations:
docs/model-reviews/a40-sandcat-20261211.md.
"""
import json
import math
import subprocess
import tempfile
from pathlib import Path
import sys
import bpy
import bmesh
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v

ROOT = Path(__file__).resolve().parents[1]
AXLES = (-1.68, 1.68)  # photograph estimate, not a certified F-450 dimension
RADIUS = .570


def empty(name, at=(0, 0, 0), parent=None):
    obj = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(obj)
    obj.location = at
    bpy.context.view_layer.update()
    if parent:
        v.attach(obj, parent)
    bpy.context.view_layer.update()
    return obj


def uv(obj):
    mesh = obj.data
    layer = mesh.uv_layers.active or mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        axes = sorted(range(3), key=lambda n: abs(face.normal[n]))[:2]
        for loop in face.loop_indices:
            point = mesh.vertices[mesh.loops[loop].vertex_index].co
            layer.data[loop].uv = (point[axes[0]], point[axes[1]])


def mesh(name, verts, faces, finish, parent, bevel=0):
    data = bpy.data.meshes.new(name)
    data.from_pydata(verts, [], faces)
    bm = bmesh.new()
    bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(data)
    bm.free()
    data.update()
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    data.materials.append(finish)
    v.attach(obj, parent)
    uv(obj)
    if bevel:
        mod = obj.modifiers.new("Panel edge radius", "BEVEL")
        mod.width, mod.segments = bevel, 2
        mod.use_clamp_overlap = True
        mod.harden_normals = True
        obj.modifiers.new("Panel normals", "WEIGHTED_NORMAL")
    return obj


def slab(name, points, thickness, finish, parent):
    normal = (Vector(points[1]) - Vector(points[0])).cross(Vector(points[2]) - Vector(points[0])).normalized()
    verts = [Vector(p) + normal * offset for offset in (-thickness / 2, thickness / 2) for p in points]
    count = len(points)
    faces = [tuple(reversed(range(count))), tuple(range(count, count * 2))]
    faces += [(i, (i + 1) % count, (i + 1) % count + count, i + count) for i in range(count)]
    return mesh(name, verts, faces, finish, parent)


def box(name, at, size, finish, parent, bevel=.02):
    return v.cube(name, at, size, finish, bevel, parent, bevel_segments=2)


def rod(name, start, end, radius, finish, parent):
    a, b = Vector(start), Vector(end)
    obj = v.cylinder(name, (a + b) / 2, radius, (b - a).length,
                     finish, axis_x=False, vertices=16, root=parent)
    obj.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
    return obj


def nose(body,paint,trim,metal,white,amber,blue):
    # The Göteborg truck has broad horizontal slots flanked by side vents.
    box("Grille_recess",(0,-2.65,1.179),(1.30,.11,.603),trim,body,.045)
    for z in (.954,1.107,1.26):
        box("Grille_rib",(0,-2.717,z),(1.014,.089,.056),paint,body,.015)
    box("Grille_brow",(0,-2.691,1.467),(1.283,.122,.089),paint,body,.031)
    for side in (-1,1):
        box("Outer_grille_post",(side*.628,-2.703,1.185),(.061,.098,.565),paint,body,.017)
        box("Inner_grille_post",(side*.491,-2.704,1.175),(.05,.101,.527),paint,body,.016)
        for z in (1.01,1.08,1.15,1.22,1.29,1.36):
            box("Vent_vane",(side*.556,-2.718,z),(.105,.044,.018),trim,body,0)
        box("Flash_mount",(side*.31,-2.731,1.359),(.196,.079,.102),trim,body,.017)
        box("Grille_blue_module",(side*.31,-2.778,1.359),(.15,.024,.055),blue,body,.006)
        # Fold the wing down behind the lamp to close the gap under the hood.
        slab("Lamp_surround",[(side*x,-2.61,z) for x,z in
             [(.637,.952),(.954,.952),(.954,1.428),(.906,1.478),(.637,1.478)]],
             .124,paint,body)
        box("Headlamp_bezel",(side*.811,-2.648,1.183),(.32,.147,.419),trim,body,.026)
        box("Headlamp_lens",(side*.856,-2.733,1.25),(.155,.036,.159),white,body,.013)
        box("Turn_indicator",(side*.806,-2.734,1.054),(.26,.032,.077),amber,body,.008)
        box("Marker_return",(side*.969,-2.654,1.154),(.036,.122,.298),amber,body,.013)

    # Wrap the ends back to the wings. Rounded corners retain the body width.
    half=[(.68,-2.835),(.878,-2.812),(1.017,-2.75),(1.085,-2.653),
          (1.109,-2.543),(1.11,-2.357)]
    section=half+[(.93,-2.34),(-.93,-2.34)]+[(-x,y) for x,y in reversed(half)]
    verts=[(x*scale,y,z) for z,scale in [(.626,.954),(.76,1),(.969,1)] for x,y in section]
    n=len(section)
    faces=[tuple(range(n)),tuple(range(2*n,3*n))]
    for i in range(2*n):
        j=i+1 if (i+1)%n else i+1-n
        faces.append((i,j,j+n,i+n))
    mesh("Wraparound_bumper",verts,faces,trim,body,.016)

    def turned(name,origin,axis,profile,finish,count=12):
        # Shared rings for the drum grooves, roller ends and lamp rims.
        along=Vector(axis)
        across=along.orthogonal().normalized()
        up=along.cross(across)
        verts=[];faces=[]
        for index,(distance,radius) in enumerate(profile):
            for i in range(count):
                angle=math.tau*i/count
                verts.append(Vector(origin)+distance*along+radius*(across*math.cos(angle)+up*math.sin(angle)))
                if index:
                    a=index*count+i;b=index*count+(i+1)%count
                    faces.append((a-count,b-count,b,a))
        for base in (0,len(verts)-count):
            for i in range(1,count-1):
                faces.append((base,base+i,base+i+1))
        mesh(name,verts,faces,finish,body)

    # Driving lights on individual saddles with wire stone guards.
    for x in (-.31,.31):
        box("Spotlight_saddle",(x,-2.84,.99),(.103,.178,.148),trim,body,.014)
        turned("Spotlight_bucket",(x,-2.817,1.155),(0,-1,0),
               [(0,.082),(.053,.133),(.119,.143),(.128,.134)],trim,20)
        turned("Spotlight_rim",(x,-2.94,1.155),(0,-1,0),
               [(0,.133),(.023,.133),(.03,.126)],metal,20)
        rod("Auxiliary_high_beam",(x,-2.958,1.155),(x,-2.978,1.155),.116,white,body)
        for offset in (-.043,.043):
            turned("Stone_guard",(x,-2.984,1.155+offset),(1,0,0),[(-.122,.006),(.122,.006)],trim,8)
        for edge in (-1,1):
            box("Guard_clip",(x+edge*.121,-2.972,1.155),(.015,.035,.109),trim,body,.003)

    # Exposed drum between the cheeks with a four-roller fairlead below.
    box("Winch_tray",(0,-2.866,.754),(.659,.184,.056),trim,body,.013)
    profile=[(-.196,.075)]
    for i in range(-5,6):
        x=i*.032
        profile.extend([(x-.016,.077),(x,.086)])
    profile.extend([(.176,.077),(.196,.075)])
    turned("Wound_cable",(0,-2.89,.886),(1,0,0),profile,metal)
    for side in (-1,1):
        box("Winch_cheek",(side*.205,-2.886,.872),(.042,.194,.241),trim,body,.012)
        turned("Winch_drive",(side*.221,-2.894,.879),(side,0,0),
               [(0,.096),(.082,.096),(.103,.075)],trim)
        box("Roller_mount",(side*.143,-2.949,.746),(.056,.067,.153),trim,body,.006)
        turned("Fairlead_side",(side*.143,-2.989,.708),(0,0,1),[(0,.021),(.097,.021)],metal)
    for z in (.693,.821):
        turned("Fairlead_roller",(0,-2.974,z),(1,0,0),[(-.16,.022),(.16,.022)],metal)


def door_mirrors(body, trim, metal):
    """Build both sides with Bob before applying the vehicle calibration."""
    with tempfile.TemporaryDirectory() as work:
        path = Path(work) / "mirrors.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", path,
            ROOT / "tools/sandcat_mirrors.bob",
        ], text=True)
        parts = json.loads(result)["parts"]
        for name in ("mirror_caps", "mirror_panes"):
            part = parts[name]
            assert part["watertight"] and part["volume"] > 0, name
            assert part["components"] == 2 and part["genus"] == 0, name
            assert max(-part["bbox_min"][0], part["bbox_max"][0]) <= 1.38, name
        bpy.ops.import_scene.gltf(filepath=str(path))
    for name, finish in (("mirror_caps", trim), ("mirror_panes", metal)):
        obj = bpy.data.objects[name]
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        v.attach(obj, body)


def rear_ladder(body, trim):
    # Estimated from the Göteborg rear view. Stay inside the lightbar height
    # and boarding step overhang before applying the vehicle calibration.
    for x in (-.55, .55):
        slab("Ladder_stringer", [(x, 2.96, .68), (x, 3.08, .68),
                                 (x, 2.78, 2.42), (x, 2.66, 2.42)], .065, trim, body)
        box("Ladder_upper_mount", (x, 2.67, 2.37), (.075, .14, .065), trim, body, .006)
        # Sweep one tube from the top mount, over the rack edge and back
        # into the stringer. The arc angle gives the local section normal.
        path = [(2.69, 2.37, math.pi)]
        for i in range(9):
            angle = math.pi * (1 - i / 8)
            path.append((2.88 + .19 * math.cos(angle), 2.64 + .19 * math.sin(angle), angle))
        for i in range(5):
            angle = -math.pi * i / 8
            path.append((2.99 + .17 * math.cos(angle), 1.41 + .17 * math.sin(angle), angle))
        path.append((2.91, 1.24, -math.pi / 2))
        verts, faces = [], []
        segments = 8
        for ring, (y, z, angle) in enumerate(path):
            for i in range(segments):
                theta = math.tau * i / segments
                offset = .024 * math.sin(theta)
                verts.append((x + .024 * math.cos(theta), y + offset * math.cos(angle),
                              z + offset * math.sin(angle)))
                if ring:
                    a = ring * segments + i
                    b = ring * segments + (i + 1) % segments
                    faces.append((a - segments, b - segments, b, a))
        for base in (0, len(verts) - segments):
            for i in range(1, segments - 1):
                faces.append((base, base + i, base + i + 1))
        mesh("Ladder_grab_rail", verts, faces, trim, body)
    for z in (.82, 1.18, 1.54, 1.90, 2.26):
        y = 3.02 - .30 * (z - .68) / 1.74
        box("Ladder_tread", (0, y, z), (1.07, .14, .05), trim, body, .005)


def instrument_dial(name, x, z, radius, face, bezel, markings, parent, ticks):
    segments = 24
    ring_vertices = []
    plate_vertices = [Vector((x, -.668, z))]
    for index in range(segments):
        angle = index * math.tau / segments
        dx, dz = math.sin(angle), math.cos(angle)
        # Keep the bezel and markings within the asset QA contact tolerance of
        # the face, while leaving more than 1 mm between parallel surfaces.
        ring_vertices.extend((Vector((x + dx * radius, -.6698, z + dz * radius)),
                              Vector((x + dx * (radius + .006), -.6698, z + dz * (radius + .006)))))
        plate_vertices.append(Vector((x + dx * radius, -.668, z + dz * radius)))
    ring_faces = []
    plate_faces = []
    for index in range(segments):
        following = (index + 1) % segments
        ring_faces.append((2 * index, 2 * index + 1, 2 * following + 1, 2 * following))
        plate_faces.append((0, index + 1, following + 1))
    mesh(name + "_bezel", ring_vertices, ring_faces, bezel, parent)
    mesh(name + "_face", plate_vertices, plate_faces, face, parent)
    vertices = []
    faces = []
    for index in range(ticks):
        angle = math.radians(220 - index * 260 / (ticks - 1))
        inner = radius * (.77 if ticks > 6 and index % 3 == 0 else .84)
        outer = radius * .94
        half_width = .0013 if ticks > 6 else .0007
        start = Vector((x + math.sin(angle) * inner, -.6661, z + math.cos(angle) * inner))
        end = Vector((x + math.sin(angle) * outer, -.6661, z + math.cos(angle) * outer))
        tangent = Vector((math.cos(angle), 0, -math.sin(angle))) * half_width
        first = len(vertices)
        vertices.extend((start - tangent, end - tangent, end + tangent, start + tangent))
        faces.append((first, first + 1, first + 2, first + 3))
    mesh(name + "_ticks", vertices, faces, markings, parent)


def join_parts(objects, name):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in objects:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.object.join()
    result = bpy.context.object
    result.name = name
    return result



def calibrate(root):
    """Apply period envelope estimates in geometry; never leave scaled pivots.

    Registered width excludes mirrors; the period tire diameter is calculated
    from 285/70R19.5. Wheelbase remains a photograph estimate.
    """
    envelope = Vector((2.22 / 2.42, 5.20 / 6.23, 2.60 / 2.885))
    tire_radius = (19.5 * .0254 + 2 * .285 * .70) / 2
    wheel_roots = [o for o in root.children_recursive if o.type == "EMPTY" and o.name.startswith(("Front_wheel_", "Rear_wheel_"))]
    assert len(wheel_roots) == 4, "Four axle-centered wheel pivots; steering anchors are not wheels"
    wheel_meshes = {o for pivot in wheel_roots for o in pivot.children_recursive if o.type == "MESH"}
    bpy.context.view_layer.update()
    for obj in [o for o in root.children_recursive if o.type == "MESH"]:
        transform = obj.matrix_world.copy()
        inverse = transform.inverted()
        for point in obj.data.vertices:
            world = transform @ point.co
            if obj in wheel_meshes:
                pivot = obj.parent
                center = pivot.matrix_world.translation
                target = Vector((center.x * envelope.x, center.y * envelope.y, tire_radius))
                world = target + (world - center) * (tire_radius / RADIUS)
            else:
                world = Vector((world.x * envelope.x, world.y * envelope.y, world.z * envelope.z))
            point.co = inverse @ world
    # Reparent while keeping transformed geometry in place, then update anchors.
    for obj in [o for o in root.children_recursive if o.type == "MESH"]:
        obj.parent = root
        obj.matrix_parent_inverse = root.matrix_world.inverted()
    for pivot in wheel_roots:
        center = pivot.matrix_world.translation.copy()
        pivot.location = Vector((center.x * envelope.x, center.y * envelope.y, tire_radius))
        pivot.matrix_parent_inverse.identity()
    bpy.context.view_layer.update()
    for obj in [o for o in root.children if o.type == "MESH"]:
        if "_wheel_" in obj.name:
            pivot = next(p for p in wheel_roots if obj.name == p.name + "_mesh")
            world = obj.matrix_world.copy();obj.parent=pivot;obj.matrix_world=world
    for anchor in [o for o in root.children_recursive if o.type == "EMPTY" and "anchor" in o.name]:
        at = anchor.matrix_world.translation.copy()
        anchor.location = Vector((at.x * envelope.x, at.y * envelope.y, at.z * envelope.z))
        anchor.matrix_parent_inverse.identity()
    root["nominal_length_m"] = 5.20
    root["nominal_width_without_mirrors_m"] = 2.22
    root["nominal_height_m"] = 2.60
    root["tire_radius_m"] = tire_radius
    root["dimension_status"] = "Period 5.20/2.22/2.60 m envelope; estimated wheelbase; 285/70R19.5 tires"

def build():
    v.clear_scene()
    paint = v.material("Sandcat_midnight_blue", (.028, .047, .082), .12, .37)
    trim = v.material("Sandcat_black_armor_trim", (.018, .022, .027), .05, .62)
    rubber = v.material("Sandcat_tire_rubber", (.023, .025, .028), 0, .85)
    metal = v.material("Sandcat_satin_steel", (.30, .33, .36), .8, .32)
    glass = v.material("Sandcat_armored_glass", (.035, .080, .105), .15, .16)
    bsdf=next(n for n in glass.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    bsdf.inputs["Alpha"].default_value=.38
    glass.diffuse_color=(.035,.080,.105,.38)
    glass.surface_render_method="DITHERED"
    gold=v.material("Sandcat_original_crest_gold",(.83,.51,.035),.50,.34)
    amber = v.material("Sandcat_amber_lens", (.95, .25, .015), .02, .25)
    white = v.material("Sandcat_white_lens", (.82, .86, .88), .08, .20)
    blue = v.material("Sandcat_blue_lens", (.012, .08, .65), .05, .21)
    instrument_blue = v.material("Sandcat_instrument_blue", (.13, .25, .36), .04, .52)
    red = v.material("Sandcat_red_lens", (.55, .013, .018), .03, .27)
    olive = v.material("Sandcat_jerrycan", (.12, .16, .055), .12, .59)
    root = empty("Foord_Sandcat_development")
    root["development_status"] = "Playable development vehicle; final model quality under review"
    root["dimension_status"] = "Provisional photograph estimates, early Swedish F-450 variant"
    body = empty("Body", parent=root)
    for x in (-.48, .48):
        box("Chassis_rail", (x, 0, .64), (.18, 5.0, .23), trim, body)
    for y in AXLES:
        rod("Axle", (-1.00, y, RADIUS), (1.00, y, RADIUS), .10, trim, body)
        v.cylinder("Differential", (0, y, RADIUS), .19, .45, trim, root=body)
        for side in (-1, 1):
            center = Vector((side * .97, y, RADIUS))
            pivot = empty(("Front" if y < 0 else "Rear") + ("_wheel_L" if side < 0 else "_wheel_R"), center, root)
            profile = [(-.175,.32),(-.175,.43),(-.135,.535),(.135,.535),(.175,.43),(.175,.32)]
            verts = [center + Vector((x, math.sin(i*math.tau/48)*r, math.cos(i*math.tau/48)*r)) for x,r in profile for i in range(48)]
            faces = [(j*48+i,j*48+(i+1)%48,((j+1)%len(profile))*48+(i+1)%48,((j+1)%len(profile))*48+i) for j in range(len(profile)) for i in range(48)]
            tire = mesh("Tire", verts, faces, rubber, pivot)
            for face in tire.data.polygons: face.use_smooth = True
            parts = [tire]
            for i in range(32):
                a = i*math.tau/32
                for flank in (-1,1):
                    lug = box("Tread", center+Vector((flank*.088,-math.sin(a)*.545,math.cos(a)*.545)), (.17,.105,.05),rubber,pivot,.004)
                    lug.rotation_euler.x = a
                    parts.append(lug)
            parts.append(v.cylinder("Rim",center,.325,.34,metal,root=pivot))
            parts.append(v.cylinder("Hub",center+Vector((side*.17,0,0)),.15,.06,trim,root=pivot))
            for i in range(10):
                a=i*math.tau/10
                bolt = v.cylinder("Wheel_bolt",center+Vector((side*.177,math.sin(a)*.23,math.cos(a)*.23)),.024,.028,metal,vertices=8,root=pivot)
                # The inboard end face is covered by the rim, so discard it.
                bm = bmesh.new()
                bm.from_mesh(bolt.data)
                bm.normal_update()
                hidden_caps = [face for face in bm.faces if len(face.verts) == 8 and face.normal.z * -side > .99]
                if len(hidden_caps) != 1:
                    raise RuntimeError(f"Expected one inboard wheel-bolt cap, got {len(hidden_caps)}")
                bmesh.ops.delete(bm, geom=hidden_caps, context='FACES_ONLY')
                bm.to_mesh(bolt.data)
                bm.free()
                bolt.data.update()
                parts.append(bolt)
            join_parts(parts,pivot.name+"_mesh")
    # Lower body uses open wheel wells, rather than a solid box through the tires.
    box("Cab_floor", (0,.56,.91),(1.85,3.55,.18),trim,body)
    for side in (-1,1):
        x=side*1.01
        box("Between_axles_armor",(x,0,1.08),(.09,1.90,.43),paint,body)
        box("Rear_quarter_lower",(x,2.38,1.17),(.09,.40,.48),paint,body)
        # Faceted belt-to-roof profile, windshield rake and narrow quarter lights.
        lower=[(x,-1.06,1.29),(x,2.59,1.29),(side*.92,2.59,2.46),(side*.92,-.50,2.46),(x,-1.06,1.85)]
        armor=slab("Side_armor",lower,.075,paint,body)
        # Actual window openings are cut through the armor, with recessed glazing.
        windows=[(-.91,.37,1.82,2.31),(.49,1.47,1.85,2.31),(1.64,2.38,2.02,2.29)]
        for n,(a,b,lo,hi) in enumerate(windows):
            points=[(side*1.0,a,lo),(side*1.0,b,lo),(side*.935,b-.08,hi),(side*.935,a+.20,hi)]
            cutter=slab("Window_cutter",points,.5,trim,body)
            if armor:
                mod=armor.modifiers.new("Armored_window_opening","BOOLEAN");mod.operation="DIFFERENCE";mod.solver="EXACT";mod.object=cutter
                bpy.context.view_layer.objects.active=armor
                bpy.ops.object.modifier_apply(modifier=mod.name)
            bpy.data.objects.remove(cutter,do_unlink=True)
            slab("Armored_window",points,.025,glass,body)
            for i,point in enumerate(points):
                rod("Armored_window_gasket",point,points[(i+1)%len(points)],.018,trim,body)
        for y in (-.91,.43,1.53):
            rod("Door_seam",(side*1.055,y,1.31),(side*1.00,y,1.85),.009,trim,body)
            for z in (1.41,1.76):
                box("Exposed_door_hinge",(side*1.025,y,z),(.075,.12,.065),trim,body,.007)
        for y in (.16,1.28):
            box("Door_handle",(side*1.02,y,1.77),(.05,.17,.045),trim,body,.006)
        rod("Side_step",(side*1.10,-1.02,.68),(side*1.10,1.06,.68),.055,metal,body)
        for y in (-.80,.85):
            rod("Step_mount",(side*.80,y,.79),(side*1.10,y,.68),.045,trim,body)
        # Curved armored fender lips, with a clear wheel opening.
        for y in AXLES:
            steps=20
            vv=[]
            for xx in (side*.91,side*1.21):
                for radius in (.64,.73):
                    vv += [(xx,y+math.cos(i*math.pi/steps)*radius,RADIUS+.04+math.sin(i*math.pi/steps)*radius) for i in range(steps+1)]
            N=steps+1
            ff=[]
            for i in range(steps):
                ff.extend([(i,i+1,N+i+1,N+i),(2*N+i,3*N+i,3*N+i+1,2*N+i+1),(i,2*N+i,2*N+i+1,i+1),(N+i,N+i+1,3*N+i+1,3*N+i)])
            ff += [(0,N,3*N,2*N),(N-1,3*N-1,4*N-1,2*N-1)]
            mesh("Fender_arch",vv,ff,trim,body)
    windshield=slab("Windshield_frame",[(-1.04,-1.075,1.80),(1.04,-1.075,1.80),(.93,-.50,2.47),(-.93,-.50,2.47)],.08,paint,body)
    front_points=[(-.84,-.982,1.91),(.84,-.982,1.91),(.78,-.586,2.37),(-.78,-.586,2.37)]
    cutter=slab("Windshield_cutter",front_points,.40,trim,body)
    mod=windshield.modifiers.new("Actual_windshield_opening","BOOLEAN");mod.operation="DIFFERENCE";mod.solver="EXACT";mod.object=cutter
    bpy.context.view_layer.objects.active=windshield;bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cutter,do_unlink=True)
    slab("Front_glass",front_points,.025,glass,body)
    for i,point in enumerate(front_points):
        rod("Windshield_gasket",point,front_points[(i+1)%4],.021,trim,body)
    for x in (-.48,.48):
        rod("Wiper_arm",(x,-1.03,1.87),(x-.12,-.83,2.13),.012,trim,body)
        rod("Wiper_blade",(x-.30,-.83,2.13),(x+.07,-.83,2.13),.016,trim,body)
    box("Roof",(0,1.05,2.48),(1.90,3.14,.12),paint,body)
    rear_wall=box("Rear_wall",(0,2.58,1.86),(2.02,.11,1.25),paint,body)
    for x in (-.47,.47):
        cutter=box("Rear_window_cutter",(x,2.58,2.03),(.67,.40,.43),trim,body,0)
        mod=rear_wall.modifiers.new("Rear_window_opening","BOOLEAN");mod.operation="DIFFERENCE";mod.object=cutter
        bpy.context.view_layer.objects.active=rear_wall;bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
    for x in (-.47,.47):
        box("Rear_door_window",(x,2.646,2.03),(.67,.03,.43),glass,body,.006)
        box("Rear_tail_lamp",(x*1.8,2.66,1.20),(.13,.055,.20),red,body,.016)
        # Exposed rear-door hinge barrels and recessed pull latches.
        for z in (1.39, 2.26):
            box("Rear_door_hinge",(x*1.96,2.665,z),(.095,.105,.115),metal,body,.012)
        box("Rear_door_latch_recess",(x*.22,2.645,1.16),(.14,.035,.075),trim,body,.009)
        box("Rear_door_pull",(x*.22,2.665,1.16),(.095,.042,.024),metal,body,.006)
    # Sloped hood, recognizable tall grille and separate headlamp pockets.
    slab("Hood",[(-.92,-2.62,1.48),(.92,-2.62,1.48),(1.02,-1.05,1.83),(-1.02,-1.05,1.83)],.10,paint,body)
    for side in (-1,1):
        slab("Hood_side",[(side*.92,-2.62,1.02),(side*1.02,-1.05,1.10),(side*1.02,-1.05,1.83),(side*.92,-2.62,1.48)],.08,paint,body)
    nose(body,paint,trim,metal,white,amber,blue)
    # Rack, white-center lightbar and rear boarding step/ladder.
    for x in (-.82,.82):
        for y in (-.22,2.20):
            rod("Rack_leg",(x,y,2.51),(x,y,2.69),.035,trim,body)
        rod("Rack_side",(x,-.32,2.70),(x,2.29,2.70),.035,trim,body)
    for y in (-.30,.38,1.10,1.78,2.27):
        rod("Rack_crossmember",(-.84,y,2.70),(.84,y,2.70),.035,trim,body)
    box("Lightbar_base",(0,-.16,2.77),(1.52,.25,.07),metal,body,.025)
    box("Lightbar_white_center",(0,-.16,2.84),(.38,.23,.09),white,body,.014)
    for x in (-.49,.49):
        box("Lightbar_blue_end",(x,-.16,2.84),(.58,.23,.09),blue,body,.025)
    # Two compact forward-facing lamps mount directly to the rack's front corners.
    for x in (-.82,.82):
        box("Roof_spot_plinth",(x,-.30,2.55),(.19,.18,.31),trim,body,.009)
        housing=v.cylinder("Roof_spot_housing",(x,-.30,2.70),.108,.155,trim,axis_x=False,vertices=20,root=body)
        housing.rotation_euler.x=math.pi/2
        lens=v.cylinder("Roof_spot_lens",(x,-.389,2.70),.082,.012,white,axis_x=False,vertices=20,root=body)
        lens.rotation_euler.x=math.pi/2
    box("Rear_bumper",(0,2.73,.79),(2.16,.22,.23),trim,body)
    # Match tools/sandcat_step.bob. Keep the two finishes in their existing
    # draw groups and embed each reflector halfway into its 45-degree facet.
    slab("Boarding_step", [
        (-.93, 2.70, .65), (.93, 2.70, .65), (.93, 3.10, .65),
        (.81, 3.22, .65), (-.81, 3.22, .65), (-.93, 3.10, .65),
    ], .09, metal, body)
    for side in (-1, 1):
        reflector = box("Step_reflector", (side*.87, 3.16, .65), (.15, .016, .07), red, body, 0)
        reflector.rotation_euler.z = -side * math.pi / 4
    rear_ladder(body, trim)
    for side in (-1,1):
        box("Jerrycan_bracket",(side*1.09,2.16,1.65),(.16,.52,.62),trim,body)
        box("Jerrycan",(side*1.19,2.16,1.72),(.18,.42,.55),olive,body,.035)
        for yy in (2.01,2.31):
            rod("Jerrycan_handle_leg",(side*1.19,yy,1.96),(side*1.19,yy,2.05),.022,olive,body)
        rod("Jerrycan_handle",(side*1.19,2.01,2.05),(side*1.19,2.31,2.05),.022,olive,body)
        for flip in (-1,1):
            rod("Jerrycan_pressed_rib",(side*1.283,2.03,1.72-flip*.15),(side*1.283,2.29,1.72+flip*.15),.012,olive,body)
        # Original game crest, distinct from the real police coat of arms.
        pts=[(side*1.054,-.03,1.40),(side*1.054,.11,1.46),(side*1.054,.11,1.70),
             (side*1.054,-.17,1.70),(side*1.054,-.17,1.46)]
        slab("Original_crest_gold_border",pts,.012,gold,body)
        small=[(side*1.063,-.03+(pt[1]+.03)*.78,1.56+(pt[2]-1.56)*.78) for pt in pts]
        slab("Original_crest_blue_field",small,.012,blue,body)
        for yy in (-.11,-.03,.05):
            box("Original_crest_gold_mark",(side*1.075,yy,1.57),(.012,.036,.065),gold,body,.002)
    door_mirrors(body, trim, metal)
    # Seats and floor retained for fit checks. Driver rig/runtime integration follow.
    for x in (-.47,.47):
        box("Front_seat_base",(x,-.12,1.16),(.47,.52,.29),trim,body)
        box("Front_seat_back",(x,.14,1.56),(.47,.13,.61),trim,body)
        empty("Driver_seat_anchor" if x>0 else "Passenger_seat_anchor",(x,-.12,1.305),root)
    for x in (-.68,.68):
        box("Dashboard_bracket",(x,-.75,1.30),(.12,.22,.70),trim,body)
    box("Dashboard",(0,-.80,1.63),(1.72,.31,.22),trim,body)
    empty("Steering_wheel_anchor",(.47,-.54,1.69),root)
    # Lower rim toward driver (+Y), upper rim toward windshield (-Y).
    bpy.ops.mesh.primitive_torus_add(major_radius=.17,minor_radius=.018,major_segments=40,minor_segments=8,
        location=(.47,-.54,1.69),rotation=(math.radians(-65),0,0))
    wheel=bpy.context.object;wheel.name="Steering_rim";wheel.data.materials.append(trim);v.attach(wheel,body)
    rod("Steering_column",(.47,-.82,1.55),(.47,-.54,1.69),.035,trim,body)
    box("Steering_hub",(.47,-.54,1.69),(.28,.055,.055),trim,body,.012)
    box("Instrument_binnacle",(.47,-.79,1.80),(.47,.19,.22),trim,body)
    for name, x in (("Speedometer", .385), ("Tachometer", .555)):
        instrument_dial(name, x, 1.785, .061, instrument_blue, metal, white, body, 11)
    for index, x in enumerate((.31, .415, .525, .63)):
        instrument_dial("Auxiliary_gauge_%d" % index, x, 1.875, .021,
                        instrument_blue, metal, white, body, 5)
    for y in (1.25,):
        for x in (-.58,0,.58):
            box("Crew_seat_pedestal",(x,y,1.10),(.36,.39,.30),trim,body)
            box("Crew_seat_cushion",(x,y,1.30),(.46,.48,.12),trim,body)
            box("Crew_seat_back",(x,y+.20,1.63),(.46,.12,.58),trim,body)
    for side in (-1,1):
        empty("Police_word_anchor_L" if side<0 else "Police_word_anchor_R",(side*1.065,1.05,1.62),root)
    empty("Police_word_anchor_rear",(0,2.65,1.65),root)
    # F-450 donor layout: circular outer vents, central audio and climate stack.
    box("Center_console",(0,-.70,1.48),(.47,.35,.37),trim,body)
    for x in (-.79,.16,.75):
        vent=v.cylinder("Round_dashboard_vent",(x,-.625,1.74),.063,.055,metal,axis_x=False,vertices=24,root=body)
        vent.rotation_euler.x=math.pi/2
        for z in (1.72,1.75,1.78):
            rod("Vent_louver",(x-.045,-.590,z),(x+.045,-.590,z),.008,trim,body)
    box("Radio_panel",(0,-.512,1.62),(.31,.035,.16),trim,body,.008)
    box("Radio_display",(0,-.490,1.66),(.19,.012,.042),glass,body,.002)
    for x in (-.12,.12):
        knob=v.cylinder("Radio_knob",(x,-.494,1.60),.023,.025,metal,axis_x=False,vertices=16,root=body)
        knob.rotation_euler.x=math.pi/2
    for x in (-.105,0,.105):
        knob=v.cylinder("Climate_knob",(x,-.512,1.43),.029,.025,trim,axis_x=False,vertices=16,root=body)
        knob.rotation_euler.x=math.pi/2
    empty("Footwell_floor_anchor",(.47,-.58,1.0),root)
    empty("Driver_eye_anchor",(.47,-.12,2.07),root)
    # Merge fixed geometry by finish; retain wheel pivots and their separate geometry.
    # This avoids hundreds of draw calls for rack bars, bolts and trim.
    fixed=[o for o in body.children_recursive if o.type=="MESH" and not o.name.startswith(("Steering_rim","Steering_hub","Lightbar_blue_end","Grille_blue_module","Headlamp_lens","Auxiliary_high_beam"))]
    groups={}
    for obj in fixed:
        groups.setdefault(tuple(m.name for m in obj.data.materials),[]).append(obj)
    for index,parts in enumerate(groups.values()):
        merged=join_parts(parts,"Sandcat_fixed_%02d"%index)
        v.attach(merged,body)
    for obj in [o for o in root.children_recursive if o.type=="MESH"]:
        used={p.material_index for p in obj.data.polygons}
        for slot in reversed(range(len(obj.data.materials))):
            if slot not in used: obj.data.materials.pop(index=slot)
    for obj in root.children_recursive:
        if obj.type=="MESH": uv(obj)
    calibrate(root)
    bpy.context.preferences.filepaths.save_version=0
    source=ROOT/"source_blender/sandcat.blend";source.parent.mkdir(exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=str(source))
    # Export remains a development asset until final model review passes.
    args=sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
    if "--qa-scripts" in args:
        qa_path=Path(args[args.index("--qa-scripts")+1])
        sys.path.insert(0,str(qa_path))
        import qa_check
        report=qa_check.run(objects=[o.name for o in root.children_recursive if o.type=="MESH"],profile="game")
        if not report["pass"]: raise RuntimeError("Sandcat export rejected: " + str(report["errors"]))
        v.export_vehicle(root,"sandcat.glb")
    else:
        print("SOURCE_ONLY: review with blender-asset-qa; pass -- --qa-scripts <skill/scripts> to gate export")
    print("SANDCAT_PLAYABLE_DEVELOPMENT",len(root.children_recursive),source)


if __name__=="__main__": build()
