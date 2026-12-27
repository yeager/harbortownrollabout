"""Build reusable Swedish town buildings and vegetation for Harbor Town Rollabout."""
import bpy
import math
import os
import random
import subprocess
import tempfile
from mathutils import Matrix, Vector

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "environment")
SOURCE = os.path.join(ROOT, "source_blender")
os.makedirs(OUT, exist_ok=True)
os.makedirs(SOURCE, exist_ok=True)

def clear():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)

def mat(name, color, metallic=0, rough=0.65):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1)
    m.use_nodes = True
    bsdf = next(node for node in m.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1)
    bsdf.inputs["Metallic"].default_value = metallic
    bsdf.inputs["Roughness"].default_value = rough
    return m

RED_WOOD = mat("Falun red painted timber", (0.43, 0.065, 0.038))
RED_DARK = mat("Deep red timber detail", (0.29, 0.035, 0.025))
CREAM = mat("Warm Swedish plaster", (0.82, 0.76, 0.62))
WHITE = mat("Warm white trim", (0.91, 0.89, 0.80))
BRICK = mat("Rust red brick", (0.42, 0.18, 0.12))
TILE = mat("Dark graphite roof tile", (0.11, 0.15, 0.17), 0.1)
COPPER = mat("Aged copper roof", (0.13, 0.29, 0.26), 0.6, 0.36)
GLASS = mat("Reflective blue window glass", (0.12, 0.28, 0.34), 0.23, 0.2)
GLASS_HI = mat("Window reflection", (0.48, 0.66, 0.68), 0.1, 0.24)
TEAL = mat("Clinic teal sign band", (0.03, 0.34, 0.38), 0.1)
MORTAR = mat("Stone foundation", (0.22, 0.25, 0.24))
WOOD = mat("Oiled oak", (0.36, 0.23, 0.12))
METAL = mat("Galvanized steel", (0.45, 0.52, 0.5), 0.68, 0.32)
GREEN = mat("Leaf green", (0.065, 0.17, 0.040), 0, 0.86)
GREEN_LIGHT = mat("Sunlit leaves", (0.16, 0.31, 0.062), 0, 0.84)
GREEN_DARK = mat("Deep leaves", (0.034, 0.095, 0.030), 0, 0.9)
BARK = mat("Natural bark", (0.24, 0.14, 0.075), 0, 0.88)
PINE = mat("Spruce needles", (0.030, 0.092, 0.053), 0, 0.9)
PINE_LIGHT = mat("Spruce tips", (0.056, 0.153, 0.079), 0, 0.9)
YELLOW = mat("Fire station warning yellow", (0.95, 0.63, 0.045), 0.08, 0.4)
RED = mat("Fire station rescue red", (0.68, 0.035, 0.025), 0.12, 0.34)
BIKE_FRAME = mat("Bicycle frame teal", (0.025, 0.28, 0.33), 0.28, 0.3)
BIKE_TIRE = mat("Bicycle tire rubber", (0.025, 0.03, 0.032), 0, 0.85)
RIDER_JACKET = mat("Cyclist high visibility jacket", (0.91, 0.36, 0.025), 0, 0.42)
RIDER_PANTS = mat("Cyclist dark trousers", (0.075, 0.12, 0.16), 0, 0.7)
HELMET = mat("Cyclist helmet", (0.88, 0.89, 0.86), 0.04, 0.36)
DARK = mat("Bicycle component graphite", (0.06, 0.08, 0.08), 0.1, 0.55)

def parent(obj, root):
    obj.parent = root
    obj.matrix_parent_inverse = root.matrix_world.inverted()
    return obj

def box(name, loc, dims, material, bevel=0.04, root=None, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dims
    obj.rotation_euler = rotation
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if material:
        obj.data.materials.append(material)
    if bevel:
        b = obj.modifiers.new("Weather softened edges", "BEVEL")
        b.width = bevel
        b.segments = 3
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.modifier_apply(modifier=b.name)
        n = obj.modifiers.new("Weighted normals", "WEIGHTED_NORMAL")
        bpy.ops.object.modifier_apply(modifier=n.name)
    if root:
        parent(obj, root)
    return obj

def cylinder(name, loc, radius, depth, material, root, vertices=24, *, bevel_width=.035):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth, location=loc)
    obj = bpy.context.object
    obj.name = name
    if material:
        obj.data.materials.append(material)
    bevel = obj.modifiers.new("Rounded edge", "BEVEL")
    bevel.width = bevel_width
    bevel.segments = 2
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    if root:
        parent(obj, root)
    return obj

def text(name, words, loc, size, material, root, side_front=True):
    curve = bpy.data.curves.new(name, "FONT")
    curve.body = words
    curve.size = size
    curve.extrude = 0.003
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    obj.location = loc
    obj.rotation_euler = (math.pi / 2, 0, 0 if side_front else math.pi)
    obj.data.materials.append(material)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.ops.object.convert(target="MESH")
    obj = bpy.context.object
    parent(obj, root)
    return obj

def window(root, x, y, z, width=1.35, height=1.55):
    box("Window reveal", (x, y, z), (width + 0.18, 0.13, height + 0.18), WHITE, 0.035, root)
    box("Insulated glazing", (x, y - 0.075, z), (width, 0.055, height), GLASS, 0.035, root)
    box("Window mullion", (x, y - 0.12, z), (0.055, 0.035, height), WHITE, 0.014, root)
    box("Window transom", (x, y - 0.12, z), (width, 0.035, 0.055), WHITE, 0.014, root)
    box("Stone sill", (x, y - 0.11, z - height * 0.5 - 0.13), (width + 0.24, 0.17, 0.12), MORTAR, 0.025, root)
    box("Glass reflection", (x - width * 0.24, y - 0.15, z + height * 0.16), (0.045, 0.018, height * 0.58), GLASS_HI, 0.01, root)

def pitched_roof(root, width, depth, eaves, rise, roofmat):
    span = width * 0.5
    slope_len = math.sqrt(span * span + rise * rise)
    angle = math.atan2(rise, span)
    box("Left pitched roof", (-width * 0.25, 0, eaves + rise * 0.5), (slope_len + 0.25, depth + 0.55, 0.22), roofmat, 0.07, root, (0, -angle, 0))
    box("Right pitched roof", (width * 0.25, 0, eaves + rise * 0.5), (slope_len + 0.25, depth + 0.55, 0.22), roofmat, 0.07, root, (0, angle, 0))
    cylinder("Ridge cap", (0, 0, eaves + rise + 0.08), 0.12, depth + 0.63, roofmat, root, 12)

def build_bakery_flues(root):
    clay = mat("Bakery chimney terracotta", (.42,.167,.084), 0, .74)
    dark_clay = mat("Bakery chimney sooted interior", (.063,.039,.028), 0, .91)
    section = [(.167,9.485),(.165,9.778),(.190,9.826),(.183,9.867),
               (.124,9.869),(.115,9.832),(.117,9.485)]
    segments = 24
    for y in (2.34,2.86):
        vertices = [
            (4.2 + radius*math.cos(angle), y + radius*math.sin(angle), z)
            for radius,z in section
            for angle in (math.tau*i/segments for i in range(segments))
        ]
        faces = []
        for row in range(len(section)):
            following = (row+1) % len(section)
            for index in range(segments):
                turn = (index+1) % segments
                faces.append((row*segments+index,row*segments+turn,
                              following*segments+turn,following*segments+index))
        mesh = bpy.data.meshes.new("Open clay flue")
        mesh.from_pydata(vertices, [], faces)
        mesh.materials.append(clay)
        mesh.materials.append(dark_clay)
        uv = mesh.uv_layers.new(name="UVMap")
        for face in mesh.polygons:
            row, index = divmod(face.index, segments)
            face.material_index = int(row >= 4)
            face.use_smooth = row in (0,1,2,4,5)
            for corner, loop in enumerate(face.loop_indices):
                uv.uv[loop].vector = (
                    (index + (corner in (1,2)))/segments,
                    (row + (corner >= 2))/len(section),
                )
        flue = bpy.data.objects.new(mesh.name, mesh)
        bpy.context.collection.objects.link(flue)
        parent(flue, root)


def build_bakery_chimney_bond(root):
    mortar = mat("Bakery lime mortar", (.325,.272,.219), rough=.92)
    box("Chimney mortar core", (4.2,2.6,8.1), (.879,.979,2.5), mortar,.008,root)
    brick_colors = [
        (.43,.151,.093), (.47,.173,.107), (.39,.123,.082),
        (.50,.195,.123), (.37,.140,.092), (.32,.109,.072),
    ]
    palette = [mat(f"Bakery fired brick {i+1}", color, rough=.78+.021*i)
               for i,color in enumerate(brick_colors)]
    rng = random.Random(563)
    vertices, faces, finishes = [], [], []
    for side in range(4):
        angle = math.pi*.5*side
        outward = Vector((round(math.cos(angle)),round(math.sin(angle)),0))
        along = Vector((-outward.y,outward.x,0))
        span, depth = (1.0,.90) if side % 2 == 0 else (.90,1.0)
        origin = Vector((4.2,2.6,0)) + outward*(depth*.5)
        for course in range(22):
            rise = 7.103 + course*.1015
            pitch = span*.25
            offset_course = (course+side)%2
            shift = offset_course * pitch*.5
            # Alternate the return at each corner so the brick courses interlock.
            clearance = .017 if offset_course else .003
            for index in range(-1,4):
                left = max(-span*.5+clearance, -span*.5+index*pitch+shift+.004)
                right = min(span*.5-clearance, -span*.5+(index+1)*pitch+shift-.004)
                if right <= left:
                    continue
                first = len(vertices)
                crown = rng.uniform(-.002,.002)
                for distance,inset in ((-.013,0),(-.003,0),(crown,.0025)):
                    for u,z in ((left+inset,rise+inset),(right-inset,rise+inset),
                                (right-inset,rise+.091-inset),(left+inset,rise+.091-inset)):
                        vertices.append(origin + along*u + outward*distance + Vector((0,0,z)))
                tone = rng.choice((0,0,1,1,2,3,4) if course < 19 else (0,1,2,4,5,5))
                faces.append(tuple(first+i for i in (3,2,1,0)))
                finishes.append(tone)
                for layer in range(2):
                    for edge in range(4):
                        low = first + layer*4
                        following = (edge+1)%4
                        faces.append((low+edge,low+following,low+4+following,low+4+edge))
                        finishes.append(tone)
                faces.append(tuple(first+i for i in (8,9,10,11)))
                finishes.append(tone)
    mesh = bpy.data.meshes.new("Staggered chimney brickwork")
    mesh.from_pydata(vertices,[],faces)
    for finish in palette:
        mesh.materials.append(finish)
    atlas = mesh.uv_layers.new(name="Chimney brick UV")
    columns = math.ceil(math.sqrt(len(faces)))
    for face,finish in zip(mesh.polygons,finishes):
        face.material_index = finish
        row,col = divmod(face.index,columns)
        for loop,(u,v) in zip(face.loop_indices,((.05,.05),(.95,.05),(.95,.95),(.05,.95))):
            atlas.data[loop].uv = ((col+u)/columns,(row+v)/columns)
    brickwork = bpy.data.objects.new("Staggered chimney brickwork",mesh)
    bpy.context.collection.objects.link(brickwork)
    parent(brickwork,root)


def build_bakery_door_hardware(door):
    brass = mat("Bakery satin brass", (.51, .33, .13), .65, .34)
    brushed = mat("Bakery brushed brass kick plate", (.38, .25, .11), .59, .46)
    fastener = mat("Bakery darkened brass screws", (.22, .137, .055), .60, .40)
    box("Bakery door backplate", (.565,-5.993,1.175), (.105,.018,.425),
        brass,.005,door)
    for z in (1.03,1.32):
        mount = cylinder("Bakery pull standoff",(.565,-6.037,z),.023,.081,
                         brass,door,vertices=18,bevel_width=.005)
        mount.rotation_euler.x = math.pi / 2
    cylinder("Bakery rounded door pull",(.565,-6.082,1.175),.019,.348,
             brass,door,vertices=24,bevel_width=.009)
    box("Bakery door kick plate",(0,-5.994,.525),(1.19,.018,.286),
        brushed,.004,door)
    for x,z in ((-.557,.414),(.557,.414),(-.557,.635),(.557,.635),
                (.565,.988),(.565,1.365)):
        screw = cylinder("Bakery door hardware screw",(x,-6.004,z),.009,.008,
                         fastener,door,vertices=12,bevel_width=.001)
        screw.rotation_euler.x = math.pi / 2


def build_bakery():
    root = bpy.data.objects.new("Town house | Bageriet", None)
    bpy.context.collection.objects.link(root)
    box("Stone foundation", (0, 0, 0.34), (13.0, 11.6, 0.68), MORTAR, 0.07, root)
    box("Timber house shell", (0, 0, 3.15), (12.7, 11.3, 5.7), RED_WOOD, 0.10, root)
    casing = mat("Bakery painted cream trim", (.85, .72, .52), 0, .66)
    display_back = mat("Bakery display shadow", (.10, .061, .041))
    bread_crust = mat("Bakery golden crust", (.51, .21, .047), 0, .81)
    display_glass = mat("Bakery display glass", (.57, .70, .69), .02, .19)
    glass_shader = next(node for node in display_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    glass_shader.inputs["Alpha"].default_value = .17
    display_glass.surface_render_method = "BLENDED"

    for z in [0.89 + i * .29 for i in range(17)]:
        box("Front cladding course", (0, -5.652, z), (12.36, .035, .031), RED_DARK, .005, root)
        for side in (-1, 1):
            box("Side cladding course", (side*6.353, 0, z), (.035, 11.02, .031), RED_DARK, .005, root)
    for x in (-6.22, 6.22):
        box("White corner board", (x, -5.673, 3.28), (.21, .098, 5.34), WHITE, .017, root)
    for x in (-4.08, 0, 4.08):
        box("Upper window surround", (x, -5.664, 4.64), (1.66, .113, 1.65), casing, .018, root)
        box("Insulated glazing", (x, -5.736, 4.64), (1.42, .065, 1.43), GLASS, .012, root)
        box("Upper window mullion", (x, -5.783, 4.64), (.066, .068, 1.46), casing, .007, root)
        box("Upper window sill", (x, -5.756, 3.856), (1.76, .25, .079), WHITE, .011, root)

    for x in (-4.08, 4.08):
        box("Shop window surround", (x, -5.69, 2.26), (3.14, .16, 2.07), casing, .021, root)
        box("Shop window recess", (x, -5.791, 2.26), (2.91, .062, 1.83), display_back, .012, root)
        box("Shop window sill", (x, -5.94, 1.27), (3.25, .366, .099), WOOD, .018, root)
        for side in (-1, 1):
            box("Shop window jamb", (x+side*1.443, -5.881, 2.258), (.084, .224, 1.85), casing, .012, root)
        box("Insulated glazing display", (x, -6.007, 2.269), (2.861, .024, 1.805),
            display_glass, 0, root)
        box("Display transom", (x, -6.019, 2.78), (2.92, .071, .052), casing, .006, root)
        for row in range(2):
            z = 1.61 + row*.55
            box("Oak bread shelf", (x, -5.895, z), (2.86, .2, .055), WOOD, .012, root)
            for i in range(6):
                height = .117 + .017*((i+row)%3)
                bpy.ops.mesh.primitive_uv_sphere_add(
                    segments=12, ring_count=6, location=(x-1.10+i*.439, -5.911, z+.024+height/2))
                loaf = bpy.context.object
                loaf.name = "Bread in the window"
                loaf.dimensions = (.32 if row == 0 else .25, .151, height)
                bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
                loaf.data.materials.append(bread_crust)
                for face in loaf.data.polygons:
                    face.use_smooth = True
                parent(loaf, root)

    # The playable entrance uses these two mesh names for its door placement.
    door = box("Bakery glazed door", (0, -5.9, 1.55), (1.3, .18, 2.5), WOOD, .035, root)
    build_bakery_door_hardware(door)
    box("Door glass", (0, -6.012, 1.85), (.84, .062, 1.45), GLASS, .016, root)
    box("Bakery awning", (0, -6.25, 3.15), (4.0, 1.1, .14), RED_DARK, .025, root, (.12, 0, 0))
    for x in (-1.6, -.8, 0, .8, 1.6):
        box("Awning stripe", (x, -6.26, 3.227), (.38, 1.04, .025), casing, .007, root, (.12, 0, 0))
    # Continue the stripe boundaries down onto a single, scalloped fabric valance.
    edges = [-1.988] + [x + offset for x in (-1.6, -.8, 0, .8, 1.6)
                        for offset in (-.19, .19)] + [1.988]
    stations = [(edges[0], 3.0)]
    for left, right in zip(edges, edges[1:]):
        for step in range(1, 9):
            fraction = step / 8
            stations.append((left + (right-left)*fraction, 3.0 - .082*math.sin(math.pi*fraction)))
    vertices = [(x,y,z) for x,bottom in stations
                for y,z in ((-6.794,bottom),(-6.775,bottom),(-6.775,3.126),(-6.794,3.126))]
    faces = [(3,2,1,0)]
    for station in range(len(stations)-1):
        base = 4*station
        for side in range(4):
            following = (side+1)%4
            faces.append((base+side,base+following,base+following+4,base+side+4))
    faces.append(tuple(range(len(vertices)-4,len(vertices))))
    mesh = bpy.data.meshes.new("Scalloped awning fabric")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(mat("Awning burgundy canvas", (.22,.042,.034), 0, .86))
    mesh.materials.append(mat("Awning cream canvas", (.74,.61,.43), 0, .86))
    valance = bpy.data.objects.new("Scalloped awning valance",mesh)
    bpy.context.collection.objects.link(valance)
    parent(valance,root)
    for face in mesh.polygons[1:-1]:
        face.material_index = ((face.index-1)//32)%2
    bpy.ops.object.select_all(action="DESELECT")
    valance.select_set(True)
    bpy.context.view_layer.objects.active = valance
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    for side in (-1, 1):
        box("Awning bracket", (side*1.72, -5.93, 2.99), (.085, .57, .192), RED_DARK, .013, root)
        box("Awning mounting plate", (side*1.72,-5.671,2.99),
            (.185,.047,.245), DARK,.012,root)
        for z in (2.91,3.07):
            screw = cylinder("Awning mounting bolt", (side*1.78,-5.700,z),
                             .017,.018,METAL,root,vertices=6,bevel_width=.002)
            screw.rotation_euler.x = math.pi*.5
    sign = text("Bakery sign", "BAGERI  •  KAFFE", (-3.1, -6.0, 5.66), .52, WHITE, root)
    box("Bakery signboard", (0, -5.799, 5.9), (6.4, .372, .60), RED_DARK, .027, root)
    bpy.context.view_layer.objects.active = sign
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Put the gable infill in the asset so street variants share the closed roof.
    gable_mesh = bpy.data.meshes.new("Bakery gable mesh")
    profile = [(-6.34, 5.94), (6.34, 5.94), (6.34, 6.17), (0, 8.29), (-6.34, 6.17)]
    gable_mesh.from_pydata(
        [(x, y, z) for y in (-5.64, 5.64) for x, z in profile],
        [], [(0, 1, 2, 3, 4), (9, 8, 7, 6, 5),
             (5, 6, 1, 0), (6, 7, 2, 1), (7, 8, 3, 2), (8, 9, 4, 3), (9, 5, 0, 4)],
    )
    gable_mesh.materials.append(RED_WOOD)
    gable = bpy.data.objects.new("Bakery timber gables", gable_mesh)
    bpy.context.collection.objects.link(gable)
    parent(gable, root)
    bpy.ops.object.select_all(action="DESELECT")
    gable.select_set(True)
    bpy.context.view_layer.objects.active = gable
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")

    half_span, rise = 6.55, 2.15
    seam_finish = mat("Bakery folded graphite steel", (.091, .124, .143), .28, .36)
    for side in (-1, 1):
        slope_length = math.hypot(half_span, rise)
        roof = box("Graphite pitched roof", (side*half_span/2, 0, 7.225),
            (slope_length-.034, 12.30, .20), TILE, .035, root,
            (0, side*math.atan2(rise, half_span), 0))
        # Close off the eave below the sheet metal and cap its exposed end grain.
        box("Bakery painted fascia", (side*6.524, 0, 6.043),
            (.094, 12.22, .199), casing, .012, root)
        box("Bakery recessed timber soffit", (side*6.418, 0, 5.974),
            (.148, 12.13, .047), WOOD, .006, root)
        box("Bakery folded eave drip", (side*6.561, 0, 6.130),
            (.085, 12.24, .061), seam_finish, .006, root)
        roof_rotation = roof.rotation_euler.to_matrix()
        seams = []
        for index in range(-10, 11):
            y = index * .56
            spans = [(-slope_length/2+.18, slope_length/2-.09)]
            if side > 0 and abs(y - 2.6) < .52:
                # Break the folds at the chimney so the flashing can lie flat.
                inner = (3.72 - half_span/2) * slope_length / half_span
                outer = (4.68 - half_span/2) * slope_length / half_span
                spans = [(spans[0][0], inner), (outer, spans[0][1])]
            for start, finish in spans:
                a, b = sorted((side*start, side*finish))
                centre = roof.location + roof_rotation @ Vector(((a+b)/2, y, .122))
                seams.append(box("Roof sheet fold", centre, (b-a, .034, .052),
                                 seam_finish, 0, root, roof.rotation_euler))
        bpy.ops.object.select_all(action="DESELECT")
        for seam in seams:
            seam.select_set(True)
        bpy.context.view_layer.objects.active = seams[0]
        bpy.ops.object.join()
        bpy.context.object.name = "Standing seams on roof slope"
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.008)
        bpy.ops.object.mode_set(mode="OBJECT")
        if side > 0:
            chimney_offset = (4.2 - half_span/2) * slope_length / half_span
            flashing_centre = roof.location + roof_rotation @ Vector((chimney_offset, 2.6, .108))
            box("Chimney base flashing", flashing_centre, (1.16, 1.15, .028),
                seam_finish, .004, root, roof.rotation_euler)
            for y in (2.084,3.116):
                counterflashing = roof.location + roof_rotation @ Vector((chimney_offset,y,.200))
                box("Chimney side counterflashing", counterflashing, (.958,.053,.196),
                    seam_finish, .007, root, roof.rotation_euler)
            for offset in (-.486,.486):
                counterflashing = roof.location + roof_rotation @ Vector((chimney_offset+offset,2.6,.201))
                box("Chimney end counterflashing", counterflashing, (.058,1.016,.194),
                    seam_finish, .007, root, roof.rotation_euler)
    box("Horizontal ridge cover", (0, 0, 8.425), (.29, 12.33, .115), TILE, .036, root)
    build_bakery_chimney_bond(root)
    box("Chimney cap", (4.2, 2.6, 9.40), (1.1, 1.2, .22), TILE, .03, root)
    build_bakery_flues(root)
    return root

def build_clinic():
    root = bpy.data.objects.new("Civic building | Vårdcentralen", None)
    bpy.context.collection.objects.link(root)
    foundation = box("Foundation", (0, 0, 0.35), (13.8, 13.0, 0.7), MORTAR, 0.06, root)
    facade = box("Clinic facade", (0, 0, 4.8), (13.5, 12.7, 8.9), CREAM, 0.12, root)
    bpy.ops.mesh.primitive_cube_add(size=1, location=(0,-5.24,1.42))
    opening = bpy.context.object
    for shell, width, depth in ((foundation, 3.34, 3.60), (facade, 3.29, 3.54)):
        opening.dimensions = (width,depth,2.52)
        bpy.context.view_layer.update()
        cut = shell.modifiers.new("Recessed entrance opening", "BOOLEAN")
        cut.object = opening
        bpy.context.view_layer.objects.active = shell
        bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(opening, do_unlink=True)
    clinic_frame = mat("Clinic dark anodised frame", (.083, .19, .18), .28)
    for z in (1.45, 3.78, 5.75, 7.72):
        for x in (-4.7, -1.6, 1.6, 4.7):
            if z == 1.45 and abs(x) < 2:
                continue
            box("Clinic window surround", (x, -6.365, z), (1.94, .106, 1.35), clinic_frame, .013, root)
            box("Clinic window pane", (x, -6.43, z), (1.77, .05, 1.18), GLASS, .009, root)
            box("Clinic window mullion", (x, -6.463, z), (.051, .043, 1.18), clinic_frame, .005, root)
            box("Clinic window sill", (x, -6.423, z-.675), (2.02, .203, .080), MORTAR, .012, root)
    for side in (-1, 1):
        for y in (-3.4, -.35, 2.7):
            for z in (3.78, 5.75, 7.72):
                box("Clinic side window surround", (side*6.765, y, z), (.106, 1.94, 1.35),
                    clinic_frame, .013, root)
                box("Clinic side window pane", (side*6.83, y, z), (.05, 1.77, 1.18), GLASS, .009, root)
    # Upper bays on the rear elevation are framed together by stone bands.
    for z in (3.78, 5.75, 7.72):
        box("Rear continuous stone sill", (0, 6.405, z-.676),
            (12.52, .183, .092), MORTAR, .012, root)
        for x in (-4.65, -1.55, 1.55, 4.65):
            box("Rear window reveal", (x, 6.375, z), (1.98, .115, 1.39),
                clinic_frame, .014, root)
            box("Rear courtyard glazing", (x, 6.446, z), (1.78, .050, 1.19),
                GLASS, .009, root)
            box("Rear window mullion", (x, 6.486, z), (.049, .045, 1.23),
                clinic_frame, .006, root)
            box("Rear window drip cap", (x, 6.435, z+.713), (2.03, .168, .053),
                METAL, .009, root)
    for x in (-6.22, 6.22):
        box("Rear downpipe", (x, 6.438, 4.67), (.093,.101,9.10), METAL, .019, root)
        for z in (1.30, 3.24, 5.45, 7.84):
            box("Rear downpipe bracket", (x, 6.423, z), (.138,.147,.044),
                clinic_frame, .008, root)
    box("Service entrance surround", (0, 6.427, 1.20), (1.91,.179,2.36),
        clinic_frame, .016, root)
    for x in (-.424, .424):
        box("Service door leaf", (x, 6.535, 1.205), (.818,.055,2.20),
            TEAL, .010, root)
        box("Service door kick plate", (x, 6.566, .292), (.727,.023,.24),
            METAL, .006, root)
        box("Service door pull", (x*.21, 6.600, 1.17), (.042,.074,.264),
            METAL, .008, root)
    box("Service entrance threshold", (0, 6.547, .062), (1.96,.205,.117),
        MORTAR, .012, root)
    box("Service entrance lintel", (0, 6.497, 2.416), (2.12,.182,.098),
        MORTAR, .014, root)
    for x in (-4.27, 4.27):
        box("Service ventilation frame", (x, 6.383, 1.45), (1.26,.118,.63),
            clinic_frame, .016, root)
        for index in range(5):
            grille = box("Service ventilation blade", (x, 6.449, 1.25+.095*index),
                (1.12,.063,.029), METAL, .005, root)
            grille.rotation_euler.x = -.20
    for side in (-1, 1):
        box("Clinic teal band", (side*4.43, -6.406, 2.32), (4.11, .13, .32), TEAL, .017, root)
    for side in (-1, 1):
        box("Clinic entrance jamb", (side*1.665,-6.45,1.406), (.088,.234,2.522),
            clinic_frame,.009,root)
    box("Clinic sliding door header", (0,-6.461,2.77), (3.42,.272,.205),
        clinic_frame,.024,root)
    box("Sliding drive service cover", (0,-6.608,2.764), (3.22,.029,.130),
        TEAL,.006,root)
    entrance_glass = mat("Clinic clear entrance glass", (.34,.64,.65), .11, .19)
    entrance_shader = next(n for n in entrance_glass.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    entrance_shader.inputs["Alpha"].default_value = .25
    lobby_floor = mat("Clinic lobby terrazzo", (.36,.38,.35), 0,.72)
    lobby_wood = mat("Clinic lobby pale oak", (.48,.30,.15), 0,.58)
    lobby_light = mat("Clinic lobby warm opal diffuser", (.91,.83,.65), 0,.36)
    light_shader = next(n for n in lobby_light.node_tree.nodes if n.type == 'BSDF_PRINCIPLED')
    light_shader.inputs["Emission Color"].default_value = (1,.82,.59,1)
    light_shader.inputs["Emission Strength"].default_value = 1.4
    box("Vestibule floor", (0,-5.13,.124), (3.34,2.94,.086),lobby_floor,.007,root)
    box("Vestibule entrance mat", (0,-6.02,.173), (2.49,.89,.018),clinic_frame,.006,root)
    box("Vestibule rear oak panel", (0,-3.53,1.40), (3.27,.10,2.47),lobby_wood,.009,root)
    box("Vestibule rear door frame", (-.69,-3.60,1.28), (1.15,.095,2.23),clinic_frame,.012,root)
    box("Vestibule rear door", (-.69,-3.66,1.28), (.99,.045,2.09),TEAL,.009,root)
    box("Vestibule rear door pull", (-.35,-3.707,1.175), (.042,.076,.25),METAL,.009,root)
    for y in (-4.95,-4.40):
        box("Vestibule bench leg", (1.32,y,.305), (.28,.071,.28),clinic_frame,.008,root)
    box("Vestibule bench seat", (1.31,-4.675,.455), (.49,.94,.064),lobby_wood,.016,root)
    box("Vestibule bench back", (1.53,-4.675,.68), (.085,.94,.298),lobby_wood,.015,root)
    for y in (-5.85,-4.64):
        box("Vestibule ceiling luminaire", (0,y,2.646), (1.75,.118,.07),clinic_frame,.011,root)
        box("Vestibule opal diffuser", (0,y,2.601), (1.64,.077,.031),lobby_light,.010,root)
    for x in (-1.285,-.425,.425,1.285):
        sliding = abs(x) < 1
        y = -6.585 if sliding else -6.535
        label = "Sliding entrance" if sliding else "Fixed entrance"
        box(f"{label} glazing", (x,y,1.485), (.757,.035,2.25), entrance_glass,.009,root)
        for side in (-1, 1):
            box(f"{label} vertical stile",(x+side*.399,y,1.445),(.045,.054,2.44),
                clinic_frame,.008,root)
        box(f"{label} upper rail",(x,y,2.640),(.775,.057,.066),clinic_frame,.008,root)
        box(f"{label} lower shoe",(x,y,.276),(.775,.058,.172),clinic_frame,.008,root)
        for marker in range(5):
            box("Glazing safety marker",(x+(marker-2)*.128,y-.021,1.38),
                (.082,.009,.038),WHITE,.003,root)
    for y in (-6.629,-6.562):
        box("Recessed threshold guide",(0,y,.171),(3.36,.035,.038),METAL,.007,root)
    box("Door sensor housing", (0,-6.628,2.744), (.28,.063,.078),clinic_frame,.009,root)
    box("Door sensor lens", (0,-6.662,2.744), (.235,.011,.036),GLASS,.004,root)
    box("Entrance canopy", (0, -6.98, 3.05), (4.8, 1.33, .24), TEAL, .045, root)
    for x in (-1.99, 1.99):
        box("Canopy post", (x, -7.46, 1.55), (.126, .126, 2.81), METAL, .012, root)
    box("Entrance landing", (0, -6.98, .075), (4.37, 1.28, .15), MORTAR, .025, root)
    for i in range(8):
        box("Tactile paving rib", (-.385+i*.11, -7.47, .151), (.031, .22, .02), WHITE, .003, root)
    sign = text("Clinic sign", "VÅRDCENTRAL", (-3.5, -6.52, 8.53), 0.53, TEAL, root)
    bpy.context.view_layer.objects.active = sign
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    box("Flat roof coping", (0, 0, 9.40), (14.1, 13.3, .40), WHITE, .06, root)
    roofing = mat("Clinic mineral bitumen membrane", (.072, .077, .081), 0, .89)
    coping = mat("Clinic folded zinc parapet cap", (.29, .35, .37), .48, .42)
    box("Roof membrane", (0, 0, 9.615), (13.58, 12.78, .044), roofing, .011, root)
    for side in (-1, 1):
        box("Parapet long wall", (side*6.86, 0, 9.767), (.275, 12.89, .365), WHITE, .026, root)
        box("Parapet short wall", (0, side*6.43, 9.767), (13.46, .275, .365), WHITE, .026, root)
        box("Parapet long coping", (side*6.86, 0, 9.965), (.352, 12.52, .073), coping, .015, root)
        box("Parapet short coping", (0, side*6.435, 9.965), (14.07, .347, .073), coping, .015, root)
        box("Membrane upstand on long wall", (side*6.718, 0, 9.72), (.036, 12.51, .20),
            roofing, .009, root)
        box("Membrane upstand on short wall", (0, side*6.289, 9.72), (13.39, .036, .20),
            roofing, .009, root)
    for x, y in ((-3.65, -2.72), (4.38, 3.82)):
        box("Roof drain membrane collar", (x, y, 9.648), (.74, .74, .032), roofing, .014, root)
        cylinder("Roof drain steel flange", (x, y, 9.671), .214, .03, METAL,
            root, bevel_width=.008)
        cylinder("Roof drain dark well", (x, y, 9.689), .151, .023, roofing,
            root, bevel_width=.006)
        for offset in (-.096, -.048, 0, .048, .096):
            span = 2 * math.sqrt(.153**2 - offset**2)
            box("Roof drain strainer bar", (x+offset, y, 9.708), (.019, span, .020),
                METAL, .005, root)
    box("Roof ventilation enclosure", (2.8, 1.95, 9.91), (2.22, 1.68, .68), clinic_frame, .037, root)
    for i in range(4):
        box("Roof ventilation louvre", (2.8, 1.092, 9.69+i*.127), (1.83, .067, .055),
            METAL, .009, root)
    return root

def build_fire_station_wall_vents(root):
    vent = bpy.data.objects.new("Fire station facade vents", None)
    bpy.context.collection.objects.link(vent)
    parent(vent,root)
    surround = mat("Facade vent coated aluminium", (.22,.25,.26), .49,.47)
    blades = mat("Facade vent satin aluminium", (.32,.35,.36), .57,.41)
    recess = mat("Facade vent shadow", (.029,.035,.036), .04,.84)
    screen = mat("Facade vent black wire", (.066,.075,.078), .41,.65)
    for x in (-4.03,4.03):
        z = 6.37
        box("Facade vent recessed backing",(x,-6.911,z),(1.19,.042,.70),recess,.009,vent)
        for side in (-1,1):
            box("Facade vent frame jamb",(x+side*.599,-6.955,z),
                (.085,.101,.776),surround,.010,vent)
            box("Facade vent frame crossbar",(x,-6.955,z+side*.354),
                (1.13,.101,.068),surround,.010,vent)
        for row in range(7):
            box("Facade vent angled blade",(x,-6.956,z+(row-3)*.094),
                (1.138,.102,.026),blades,.006,vent,(.43,0,0))
        for index in range(13):
            box("Facade vent vertical screen wire",(x+(index-6)*.086,-6.939,z),
                (.009,.008,.654),screen,.002,vent)
        for dx in (-.599,.599):
            for dz in (-.290,.290):
                screw = cylinder("Facade vent frame screw",(x+dx,-7.007,z+dz),
                                 .013,.013,METAL,vent,12,bevel_width=.002)
                screw.rotation_euler.x = math.pi / 2


def build_fire_station():
    root = bpy.data.objects.new("Fire station | Brandstationen", None)
    bpy.context.collection.objects.link(root)
    box("Station foundation", (0, 0, 0.36), (16.4, 14.0, 0.72), MORTAR, 0.06, root)
    box("Red brick fire station", (0, 0, 3.85), (16.0, 13.7, 6.4), RED, 0.09, root)
    frame = mat("Firehouse graphite joinery", (.073,.096,.107), .38)
    for x in (-4.65, 0, 4.65):
        box("Garage door inset", (x, -6.863, 2.37), (4.11, .13, 3.64), frame, .028, root)
        box("Roller door", (x, -6.952, 2.39), (3.77, .086, 3.45), WHITE, .025, root)
        for z in (.90, 1.24, 1.58, 1.92, 2.26, 2.60, 3.68, 3.98):
            box("Roller door seam", (x, -6.998, z), (3.71, .022, .024), frame, .004, root)
        for offset in (-1.35, -.45, .45, 1.35):
            box("Garage glazing frame", (x+offset, -7.011, 3.18), (.77,.07,.45), frame,.019,root)
            box("Garage glazing pane", (x+offset, -7.052, 3.18), (.67,.031,.34), GLASS,.009,root)
        for offset in (-1.974, 1.974):
            box("Garage warning stripe", (x+offset, -6.933, 2.37), (.097, .035, 3.38), YELLOW, .008, root)
    sign = text("Fire house sign", "RÄDDNINGSTJÄNSTEN", (-4.3, -6.94, 6.78), .46, WHITE, root)
    bpy.context.view_layer.objects.active = sign
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")

    box("Station roof", (0, 0, 7.24), (16.4, 14.1, .40), TILE, .055, root)
    rooflight_cover = mat("Firehouse opal rooflight", (.49, .63, .67), .10, .25)
    for x in (-4.65, 0, 4.65):
        box("Smoke vent roof flashing", (x, -2.95, 7.47), (1.84, 1.64, .076), frame, .018, root)
        box("Smoke vent insulated curb", (x, -2.95, 7.60), (1.60, 1.40, .25), METAL, .026, root)
        box("Smoke vent lid frame", (x, -2.95, 7.768), (1.73, 1.53, .125), frame, .027, root)
        box("Smoke vent opal dome", (x, -2.95, 7.88), (1.53, 1.33, .29), rooflight_cover, .136, root)
        for offset in (-.48, .48):
            box("Smoke vent hinge leaf", (x+offset, -2.20, 7.69),
                (.18, .090, .182), frame, .014, root)
            pin = cylinder("Smoke vent hinge pin", (x+offset, -2.151, 7.758),
                           .033, .202, METAL, root, 16, bevel_width=.004)
            pin.rotation_euler = (0, math.pi/2, 0)
    box("Drying tower", (6.05, 2.7, 9.56), (3.8, 4.1, 4.31), RED_WOOD, .07, root)
    box("Tower cap flashing", (6.05, 2.7, 11.83), (3.96, 4.26, .24), TILE, .036, root)
    tower_boards = [
        mat("Tower painted timber", rgb, 0, roughness)
        for rgb, roughness in (
            ((.36,.096,.065),.76), ((.40,.112,.075),.72), ((.38,.103,.071),.78),
        )
    ]
    board_groups = [([], []) for _ in tower_boards]

    def tower_board(x, y, low, high, width, depth, finish):
        vertices, faces = board_groups[finish]
        base = len(vertices)
        edge = .005
        outline = [
            (-width,-depth+edge),(-width+edge,-depth),(width-edge,-depth),(width,-depth+edge),
            (width,depth-edge),(width-edge,depth),(-width+edge,depth),(-width,depth-edge),
        ]
        vertices.extend((x+dx,y+dy,z) for z in (low,high) for dx,dy in outline)
        faces.extend((base+i,base+(i+1)%8,base+(i+1)%8+8,base+i+8) for i in range(8))
        faces.extend((tuple(base+i for i in reversed(range(8))),
                      tuple(base+i+8 for i in range(8))))

    for side in (-1, 1):
        for index in range(16):
            y = 2.7 + (index-7.5)*.25
            tower_board(6.05+side*1.903,y,7.452,11.704,.022,.116,(index+side)%3)
        for index in range(15):
            x = 6.05 + (index-7)*.247
            # Cut the front boards at the two ventilation surrounds.
            runs = ((7.452,8.05),(9.11,9.84),(10.90,11.704)) if side < 0 and abs(index-7) <= 6 else ((7.452,11.704),)
            for low, high in runs:
                tower_board(x,2.7+side*2.053,low,high,.115,.022,index%3)
        for end in (-1, 1):
            box("Drying tower corner cover",(6.05+side*1.89,2.7+end*2.04,9.575),
                (.106,.106,4.27),RED_WOOD,.010,root)
    for (vertices, faces), finish in zip(board_groups, tower_boards):
        mesh = bpy.data.meshes.new("Drying tower timber cladding")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(finish)
        cladding = bpy.data.objects.new("Drying tower timber cladding",mesh)
        bpy.context.collection.objects.link(cladding)
        parent(cladding,root)
        bpy.ops.object.select_all(action="DESELECT")
        cladding.select_set(True)
        bpy.context.view_layer.objects.active = cladding
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.008)
        bpy.ops.object.mode_set(mode="OBJECT")
    for z in (8.58, 10.37):
        box("Tower ventilation surround", (6.05, .638, z), (2.76,.11,1.07), MORTAR, .018, root)
        box("Tower ventilation recess", (6.05, .573, z), (2.53,.042,.86), frame, .012, root)
        for offset in (-.30,-.18,-.06,.06,.18,.30):
            box("Tower horizontal louvre", (6.05,.538,z+offset), (2.46,.079,.049), METAL, .007, root,
                (.17,0,0))
    box("Aerial base", (6.78, 2.76, 11.98), (.41,.41,.13), frame, .021, root)
    box("Tower aerial", (6.78, 2.76, 12.52), (.047,.047,1.07), METAL, .007, root)

    for x in (-6.05, -2.02, 2.02, 6.05):
        box("Station upper window surround", (x,-6.865,6.36), (1.51,.115,.85), frame,.016,root)
        box("Station upper window pane", (x,-6.940,6.36), (1.36,.055,.69), GLASS,.010,root)
        box("Station upper window mullion", (x,-6.980,6.36), (.055,.041,.72), frame,.007,root)
        box("Station upper window sill", (x,-6.905,5.917), (1.64,.225,.079), MORTAR,.013,root)
    for side in (-1, 1):
        for y in (-4.2, -.9, 2.4, 5.2):
            box("Side clerestory surround", (side*8.01,y,5.58), (.12,1.83,.87), frame,.014,root)
            box("Side clerestory pane", (side*8.086,y,5.58), (.051,1.64,.72), GLASS,.009,root)
            box("Side clerestory mullion", (side*8.123,y,5.58), (.043,.062,.76), frame,.006,root)
            box("Side clerestory sill", (side*8.086,y,5.13), (.25,1.93,.077), MORTAR,.013,root)
    build_fire_station_wall_vents(root)
    return root

def build_library_side_entry(root, frame):
    door_y = -1.775
    door_frame = mat("Side entrance oiled oak", (.38,.235,.12), .04, .40)
    landing = mat("Side entrance granite", (.32,.35,.34), 0, .74)
    box("Side entrance limestone portal", (-6.623,door_y,1.91),
        (.17,1.86,2.52), MORTAR, .031, root)
    box("Side entrance dark reveal", (-6.723,door_y,1.91),
        (.061,1.65,2.35), frame, .018, root)
    for leaf in (-1, 1):
        y = door_y + leaf * .397
        box("Side entrance door leaf", (-6.762,y,1.87),
            (.061,.775,2.21), door_frame, .016, root)
        box("Side entrance upper glazing", (-6.803,y,2.10),
            (.028,.625,1.53), GLASS, .012, root)
        box("Side entrance glazing bar", (-6.825,y,2.12),
            (.025,.633,.041), door_frame, .006, root)
        handle_y = door_y + leaf * .119
        for z in (1.43, 1.70):
            box("Side entrance handle mount", (-6.811,handle_y,z),
                (.065,.035,.038), METAL, .005, root)
        box("Side entrance pull", (-6.847,handle_y,1.565),
            (.035,.029,.326), METAL, .009, root)
        box("Side entrance kick plate", (-6.799,y,.922),
            (.018,.599,.16), METAL, .005, root)
        box("Side entrance canopy bracket", (-6.873,door_y + leaf*.715,2.99),
            (.468,.053,.17), frame, .008, root, (0,-.17,0))
    box("Side entrance copper canopy", (-6.939,door_y,3.126),
        (.744,1.93,.11), COPPER, .023, root, (0,-.09,0))
    box("Side entrance canopy downlight", (-7.068,door_y,3.066),
        (.148,.174,.031), CREAM, .009, root)
    stair_profile = [(-6.716,0)]
    for step in range(4):
        x = -7.86 + .245*step
        stair_profile.extend(((x,.17*step), (x,.17*(step+1))))
    stair_profile.append((-6.716,.68))
    count = len(stair_profile)
    stair_mesh = bpy.data.meshes.new("Side entrance granite steps")
    stair_mesh.from_pydata(
        [(x, door_y + offset, z) for offset in (-.94,.94) for x,z in stair_profile],
        [], [tuple(range(count)),tuple(reversed(range(count,2*count)))] + [
            (i,i+count,(i+1)%count+count,(i+1)%count) for i in range(count)
        ],
    )
    stairs = bpy.data.objects.new(stair_mesh.name, stair_mesh)
    bpy.context.collection.objects.link(stairs)
    parent(stairs, root)
    stair_mesh.materials.append(landing)
    bpy.ops.object.select_all(action="DESELECT")
    stairs.select_set(True)
    bpy.context.view_layer.objects.active = stairs
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.025)
    bpy.ops.object.mode_set(mode="OBJECT")


def build_library_rainwater_goods(root):
    from build_vehicles import profile_loft

    copper = mat("Weathered copper rainwater fittings", (.19, .32, .27), .52, .43)
    clamp = mat("Dark patinated gutter brackets", (.09, .16, .14), .48, .48)
    angles = [math.pi * i / 16 for i in range(17)]
    gutter_profile = [(radius * math.cos(angle), -radius * math.sin(angle))
                      for radius, samples in ((.134, angles), (.121, angles[::-1]))
                      for angle in samples]
    pipe_angles = [math.tau * i / 24 for i in range(24)]
    for side in (-1, 1):
        gutter_x = side * 6.84
        profile_loft("Half-round copper gutter", [
            [(gutter_x + dx, y, 6.014 + dz) for dx, dz in gutter_profile]
            for y in (-6.60, 6.60)
        ], copper, root, unwrap=True)
        for y in (-5.85, -3.90, -1.95, 0, 1.95, 3.90, 5.85):
            box("Gutter support bracket", (side * 6.79, y, 5.866),
                (.18, .043, .048), clamp, .007, root)
        for y in (-5.72, 5.72):
            pipe_x = side * 6.70
            profile_loft("Copper downpipe with offset elbow", [
                [(x + radius * math.cos(angle), y + radius * math.sin(angle), z)
                 for angle in pipe_angles]
                for x, z, radius in (
                    (gutter_x, 5.916, .075), (gutter_x, 5.756, .063),
                    (side * 6.81, 5.678, .061), (side * 6.73, 5.57, .061),
                    (pipe_x, 5.49, .061), (pipe_x, .43, .061),
                    (side * 6.75, .32, .061), (side * 6.84, .26, .061),
                )
            ], copper, root, unwrap=True)
            for z in (1.05, 2.45, 3.80, 5.20):
                box("Downpipe anchor", (side * 6.643, y, z),
                    (.128, .108, .061), clamp, .007, root)
                cylinder("Downpipe collar", (pipe_x, y, z), .070, .041,
                         clamp, root, 24, bevel_width=.004)


def build_library():
    root = bpy.data.objects.new("Civic building | Stadsbiblioteket", None)
    bpy.context.collection.objects.link(root)
    frame = mat("Library window graphite", (.072, .091, .088), .35)
    shadow = mat("Library display recess", (.049, .064, .059))
    masonry = mat("Library clay masonry", (.42,.18,.12))
    display_glass = mat("Tinted library display glass", (.46, .71, .72), .03, .17)
    next(node for node in display_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .18
    display_glass.surface_render_method = "BLENDED"
    books = [
        mat("Library blue book cloth", (.068, .29, .41)),
        mat("Library ochre book cloth", (.69, .36, .088)),
        mat("Library red book cloth", (.56, .12, .085)),
        CREAM,
    ]
    box("Stone base", (0, 0, .34), (13.6, 13.0, .68), MORTAR, .045, root)
    box("Brick library", (0, 0, 3.28), (13.2, 12.7, 5.2), masonry, .055, root)

    spines = []
    for x in (-4.65, -1.65, 1.65, 4.65):
        before_bay = set(root.children)
        box("Stone window surround", (x, -6.35, 3.35), (2.38, .155, 3.12), MORTAR, .024, root)
        box("Recess behind display", (x, -6.452, 3.35), (2.20, .068, 2.95), shadow, .012, root)
        for side in (-1, 1):
            box("Metal jamb", (x+side*1.11, -6.57, 3.35), (.075, .205, 2.95), frame, .009, root)
        box("Granite sill", (x, -6.53, 1.81), (2.4, .32, .127), MORTAR, .024, root)
        box("Granite lintel", (x, -6.52, 4.86), (2.4, .28, .125), MORTAR, .023, root)
        box("Upper glazing", (x, -6.548, 4.01), (2.17, .065, 1.51), GLASS, .012, root)
        box("Glazing mullion", (x, -6.604, 4.013), (.056, .064, 1.554), frame, .007, root)
        box("Horizontal transom", (x, -6.588, 3.232), (2.15, .137, .063), frame, .008, root)
        box("Lower display glazing", (x, -6.649, 2.557), (2.16, .018, 1.28), display_glass, 0, root)
        for row in range(2):
            shelf_z = 2.06 + row*.55
            box("Display shelf", (x, -6.541, shelf_z), (2.14, .152, .052), WOOD, .007, root)
            for i in range(9):
                height = .19 + .041*((3*i+row) % 4)
                spines.append(box("Visible book spine", (x-.96+.161*i, -6.546, shelf_z+.025+height/2),
                    (.106+.013*(i%3), .12, height), books[(i+2*row) % len(books)], 0, root))
            # Set two covers face-out on each shelf, with the brightest cover toward the aisle.
            for offset, finish, height in ((.57, books[(row+1) % 4], .321),
                                            (.87, books[(row+2) % 4], .264)):
                cover_x = x + offset
                center_z = shelf_z + .027 + height/2
                spines.append(box("Face-out display book", (cover_x,-6.554,center_z),
                    (.226,.037,height), finish, .003, root))
                spines.append(box("Visible book page block", (cover_x,-6.529,center_z-.004),
                    (.209,.022,height-.016), CREAM, .003, root))
                spines.append(box("Display cover illustration", (cover_x,-6.574,center_z-.025),
                    (.144,.005,height*.43), books[(row+3) % 4], .001, root))
                for line in (0,1):
                    spines.append(box("Display cover title line", (cover_x,-6.574,center_z+height*.31-line*.019),
                        (.118-line*.027,.005,.009), CREAM, .001, root))

        if abs(x) < 2:
            # Keep the outer jamb fixed and clear the inner jamb from the portal.
            outer_edge = math.copysign(2.84,x)
            for part in set(root.children)-before_bay:
                part.location.x = outer_edge + (part.location.x-outer_edge)*.78
                part.data.transform(Matrix.Diagonal((.78,1,1,1)))

    # Keep one mesh with a separate UV tile for each display part.
    bpy.ops.object.select_all(action="DESELECT")
    columns = 16
    rows = math.ceil(len(spines)/columns)
    for index, spine in enumerate(spines):
        for loop in spine.data.uv_layers.active.data:
            u, v = loop.uv
            loop.uv = ((index % columns + .04 + .92*u)/columns,
                       (index // columns + .04 + .92*v)/rows)
        spine.select_set(True)
    bpy.context.view_layer.objects.active = spines[0]
    bpy.ops.object.join()
    spines[0].name = "Book display contents"

    box("Library entry surround", (0, -6.41, 1.58), (1.92, .192, 2.87), MORTAR, .03, root)
    box("Library entry recess", (0, -6.52, 1.57), (1.72, .071, 2.58), frame, .016, root)
    bronze = mat("Satin entrance bronze", (.41,.29,.16), .72, .39)
    for side in (-1, 1):
        leaf_x = side * .416
        box("Entry door leaf", (leaf_x, -6.573, 1.486), (.785, .085, 2.26), WOOD, .019, root)
        box("Entry door glass", (leaf_x, -6.627, 1.71), (.66, .05, 1.6), GLASS, .012, root)
        for edge in (-1, 1):
            box("Entry glazing vertical bead",(leaf_x+edge*.322,-6.653,1.71),
                (.031,.034,1.60),WOOD,.006,root)
            box("Entry glazing horizontal bead",(leaf_x,-6.655,1.71+edge*.787),
                (.616,.032,.029),WOOD,.006,root)
        box("Entry glazing crossbar",(leaf_x,-6.659,1.98),(.628,.037,.046),WOOD,.008,root)
        pull_x = side*.112
        for z in (1.025,1.325):
            box("Entry pull mounting plate",(pull_x,-6.623,z),(.046,.029,.052),
                frame,.010,root)
            box("Entry pull offset support",(pull_x,-6.672,z),(.025,.077,.025),
                bronze,.007,root)
        cylinder("Entry bronze pull",(pull_x,-6.709,1.175),.018,.360,bronze,root,20,bevel_width=.006)
        box("Entry door kick plate",(leaf_x,-6.624,.523),(.654,.021,.206),
            bronze,.007,root)
        for offset in (-.275,.275):
            screw = cylinder("Entry kick plate fastener",(leaf_x+offset,-6.635,.523),
                .007,.006,frame,root,12,bevel_width=.001)
            screw.rotation_euler.x = math.pi*.5
        box("Canopy bracket", (side*.875, -6.75, 2.81), (.063, .66, .21), frame, .009, root)
    box("Entry threshold", (0, -6.65, .18), (1.91, .35, .34), MORTAR, .025, root)
    box("Reading room canopy", (0, -6.77, 3.008), (2.34, .94, .19), COPPER, .028, root)
    box("Canopy folded drip edge", (0, -7.234, 2.934), (2.23, .046, .058),
        COPPER, .009, root)
    for x in (-.64, .64):
        box("Canopy downlight housing", (x, -6.98, 2.907), (.185, .19, .035),
            frame, .012, root)
        box("Canopy downlight diffuser", (x, -6.98, 2.889), (.129, .132, .012),
            CREAM, .004, root)
    sign = text("Library sign", "BIBLIOTEK", (-2.0, -6.55, 5.15), 0.58, WHITE, root)
    bpy.context.view_layer.objects.active = sign
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")

    # Gable ventilators and projecting eaves give the side walls depth.
    for side in (-1, 1):
        for y in (-3.55, 0, 3.55):
            box("Side limestone surround", (side*6.6, y, 3.2), (.15, 1.56, 1.97), MORTAR, .025, root)
            box("Side glazing", (side*6.69, y, 3.2), (.08, 1.37, 1.74), GLASS, .015, root)
            box("Side window mullion", (side*6.741, y, 3.2), (.053, .055, 1.78), frame, .006, root)
    build_library_side_entry(root, frame)
    box("Eaves", (0, 0, 5.89), (13.57, 13.06, .23), MORTAR, .044, root)
    roof_width, roof_depth, rise = 13.6, 13.0, 1.6
    half_span = roof_width/2
    # Fill the triangular roof volume while leaving a narrow copper overhang.
    gable_mesh = bpy.data.meshes.new("Brick gable")
    end = 6.37
    profile = [(-6.60, 5.94), (6.60, 5.94), (0, 7.60)]
    gable_mesh.from_pydata(
        [(x, y, z) for y in (-end, end) for x, z in profile],
        [], [(0, 1, 2), (5, 4, 3), (3, 4, 1, 0), (4, 5, 2, 1), (5, 3, 0, 2)],
    )
    gable_mesh.materials.append(masonry)
    gable = bpy.data.objects.new("Brick gable", gable_mesh)
    bpy.context.collection.objects.link(gable)
    parent(gable, root)
    bpy.ops.object.select_all(action="DESELECT")
    gable.select_set(True)
    bpy.context.view_layer.objects.active = gable
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.02)
    bpy.ops.object.mode_set(mode="OBJECT")
    pitch = math.atan2(rise, half_span)
    slope_length = math.hypot(half_span, rise)
    seam_finish = mat("Raised copper seams", (.23, .42, .34), .34)
    for side in (-1, 1):
        rotation = (0, side*pitch, 0)
        box("Pitched copper roof", (side*half_span/2, 0, 6.85),
            (slope_length-.034, roof_depth+.40, .18), COPPER, .03, root, rotation)
        for panel in range(-7, 8):
            box("Copper standing seam",
                (side*(half_span/2+.096*math.sin(pitch)), panel*.86, 6.85+.096*math.cos(pitch)),
                (slope_length-.19, .035, .028), seam_finish, .005, root, rotation)
    box("Copper ridge cap", (0, 0, 7.688), (.26, 13.43, .115), COPPER, .03, root)
    build_library_rainwater_goods(root)
    return root

def build_deciduous_tree(seed=9310, spread=1.0):
    root = bpy.data.objects.new("Tree | Deciduous", None)
    bpy.context.collection.objects.link(root)
    rng = random.Random(seed)
    broad_crown = spread > 1.0
    vertices, faces, palette = [], [], []
    leaf_outline = ((.06,.50),(.28,.80),(.66,.93),(.96,.50),(.66,.07),(.28,.20))
    if not broad_crown:
        # The petiole meets the notch between the two basal lobes.
        leaf_outline = ((.18,.50),(.08,.72),(.28,.92),(.63,.78),
                        (.96,.50),(.63,.22),(.28,.08),(.08,.28))
    leaf_edges = len(leaf_outline)

    def branch(start, end, base, tip, *, collar=False, curved=False, twig=False):
        axis = (end - start).normalized()
        u = axis.orthogonal().normalized()
        v = axis.cross(u)
        first = len(vertices)
        rings = [(0.0, base, 0.0), (1.0, tip, 0.0)]
        sides = 8
        if collar:
            # The collar swells near the trunk, then fades into the branch taper.
            sides = 12
            rings = [(0.0, base, 0.0), (.115, base*1.20, -.017),
                     (.24, base*.99, -.032), (.51, base*.72, -.041),
                     (.78, base*.49 + tip*.43, -.025), (1.0, tip, 0.0)]
        elif twig:
            sides = 5
            rings = [(0.0,base,0.0), (.48,base*.69,-.011), (1.0,tip,0.0)]
        elif curved:
            rings = [(0.0, base, 0.0), (.24, base*.85, -.013),
                     (.63, base*.48 + tip*.32, -.021), (1.0, tip, 0.0)]
        lower_oak_branch = collar and broad_crown and start.z < 2.90
        if lower_oak_branch:
            # Broaden the underside of the junction as it comes out of the trunk.
            rings = [(0.0,base,0.0), (.085,base*1.25,-.026),
                     (.16,base*1.24,-.035), (.27,base*.99,-.036),
                     (.51,base*.72,-.041), (.78,base*.49+tip*.43,-.025),
                     (1.0,tip,0.0)]
        for position, radius, sag in rings:
            centre = start.lerp(end, position) + Vector((0,0,sag))
            for n in range(sides):
                angle = n * math.tau / sides
                contour = radius * (1 + .10*math.cos(3*angle + position)) if collar else radius
                radial = u * math.cos(angle) + v * math.sin(angle)
                if lower_oak_branch:
                    underside = max(0.0,-radial.z)
                    contour *= 1 + .26 * underside * max(0.0,1-position/.36)
                vertices.append(centre + contour * radial)
        for row in range(len(rings)-1):
            ring = first + row*sides
            for n in range(sides):
                k = (n + 1) % sides
                faces.append((ring+n, ring+k, ring+k+sides, ring+n+sides))
                palette.append(0)

    # Keep the trunk continuous from the irregular root flare to the crown.
    trunk_rings = ((0,0,0,.225),(.055,0,0,.219),(.14,.004,.002,.205),
                   (.29,.010,.003,.185),(.48,.017,.005,.177),(.70,.022,.008,.168),
                   (.93,.026,.011,.162),(1.22,.025,.014,.155),(1.55,.014,.010,.144),
                   (1.85,0,0,.135),(2.35,-.019,.008,.116),
                   (3.35,-.013,.004,.082),(4.30,-.025,-.006,.059),(5.4,0,0,.028))
    linden = seed == 9310 and spread == 1.0
    if linden:
        # Sample vertical changes in fissures without altering the trunk profile.
        rings = []
        for lower, upper in zip(trunk_rings, trunk_rings[1:]):
            subdivisions = max(1, math.ceil((upper[0]-lower[0])/.12)) if upper[0] <= 2.35 else 1
            for sample in range(subdivisions):
                rings.append(tuple(a+(b-a)*sample/subdivisions for a,b in zip(lower,upper)))
        trunk_rings = (*rings,trunk_rings[-1])

    def plate_fissure(angle, height):
        wavering = 12*angle + .41*math.sin(5*angle + 3.7*height) + .28*height
        return (.5+.5*math.cos(wavering))**9

    roots = ((.22, .155, .57), (1.69, .114, .43),
             (3.17, .142, .61), (4.53, .096, .36), (5.46, .122, .49))
    trunk_sides = 48 if linden else 36
    for z, x, y, radius in trunk_rings:
        for side in range(trunk_sides):
            angle = side * math.tau / trunk_sides
            # Broader buttresses converge towards the trunk as they leave the ground.
            root_strength = max(0, 1-z/.68) ** 2
            flare = root_strength * (
                .077 * max(0, math.cos(5*angle + .55 + z)) ** 1.5
                + .026 * max(0, math.cos(3*angle - .8))
            )
            if linden:
                # The buttresses bend around the trunk and taper to the ground
                # at different distances instead of forming an even skirt.
                flare = sum(
                    extension * max(0, 1-z/height)**2
                    * max(0, math.cos(angle-bearing-.34*z))**18
                    for bearing, extension, height in roots
                )
            grain = angle + .027*z + .015*math.sin(5*angle + 2.4*z)
            bark_ridge = min(1, radius/.14) * (
                .011 * math.sin(11*grain + .4*math.sin(3*angle))
                + .006 * math.cos(17*grain + .39*z)
            )
            if broad_crown:
                bark_ridge += min(1, radius/.14) * .012 * math.cos(
                    15 * angle + .65 * math.sin(3 * z + 4 * angle)
                )
            if linden:
                bark_ridge -= .008 * min(1, radius/.14) * plate_fissure(angle,z)
            distance = radius + flare + bark_ridge
            vertices.append((x+distance*math.cos(angle), y+distance*math.sin(angle), z))
    for ring in range(len(trunk_rings)-1):
        for side in range(trunk_sides):
            a = ring*trunk_sides+side
            b = ring*trunk_sides+(side+1)%trunk_sides
            faces.append((a,b,b+trunk_sides,a+trunk_sides))
            palette.append(0)
    trunk_vertex_count = len(vertices)
    for i in range(26):
        angle = i * 2.39996 + rng.uniform(-.18,.18)
        direction = Vector((math.cos(angle), math.sin(angle), 0))
        origin = Vector((0,0,1.85 + .13*i))
        length = spread * (1.0-i/34) * rng.uniform(1.65,2.25)
        joint = origin + direction*length*.55 + Vector((0,0,.65))
        branch(origin, joint, .093*(1-i/35), .045, collar=True)
        for fork in [-.6,0,.6]:
            radial = Vector((math.cos(angle+fork),math.sin(angle+fork),0))
            end = joint + radial*length*.59 + Vector((0,0,rng.uniform(.56,1.1)))
            # Start the side shoots on the shoulder of their parent branch.
            shoulder = Vector((-direction.y,direction.x,0)) * (fork*.046)
            branch(joint+shoulder,end,.035 if fork else .043,.009,curved=True)
            if spread > 1:
                twig_side = Vector((-radial.y,radial.x,0))
                for fraction, sign in ((.42,-1),(.70,1)):
                    twig_root = (joint+shoulder).lerp(end,fraction) - Vector((0,0,.017))
                    twig_tip = twig_root + radial*.19 + twig_side*sign*(.23+.055*length)
                    twig_tip.z += .19 + .025*math.sin(i + fork + fraction)
                    branch(twig_root,twig_tip,.012*(1.15-fraction),.0025,twig=True)
            for leaf in range(76):
                offset = Vector((rng.gauss(0,.32),rng.gauss(0,.32),rng.gauss(0,.30)))
                centre = joint.lerp(end,rng.uniform(.48,1.13)) + offset
                yaw = rng.uniform(0,math.tau)
                if spread > 1:
                    # Stagger nearby blades without moving the leaf clusters.
                    yaw += .23 * math.sin(leaf*2.39996 + i)
                blade = Vector((math.cos(yaw),math.sin(yaw),rng.uniform(-.8,.8)))*rng.uniform(.09,.17)
                if spread > 1:
                    blade.z += .021 * math.cos(leaf*2.39996 + 1.7*i)
                width = Vector((-blade.y,blade.x,.025))*.48
                first = len(vertices)
                normal = blade.cross(width).normalized()
                for u, v in leaf_outline:
                    curl = .009 * math.sin(leaf*2.39996+i+u*3) * abs(2*v-1)
                    vertices.append(centre + blade*(2*u-1) + width*(2*v-1) + normal*curl)
                vertices.append(centre + normal*(.036 if broad_crown else .013))
                tint = rng.choice((1,1,2,3)) if offset.z > 0 else rng.choice((1,2,2))
                for edge in range(leaf_edges):
                    faces.append((first+leaf_edges,first+(edge+1)%leaf_edges,first+edge))
                    palette.append(tint)
    mesh = bpy.data.meshes.new("Förgrenad krona och blad")
    mesh.from_pydata(vertices,[],faces)
    uv = mesh.uv_layers.new(name="Bark and leaf atlas")
    silhouette_uv = mesh.uv_layers.new(name="Oak leaf silhouette", do_init=False) if broad_crown else None
    bark_faces = sum(len(face) == 4 for face in faces)
    tile_count = bark_faces + (len(faces)-bark_faces)//leaf_edges
    columns = math.ceil(math.sqrt(tile_count))
    bark_index = 0
    leaf_triangle = 0
    for polygon in mesh.polygons:
        if polygon.loop_total == 3:
            leaf, edge = divmod(leaf_triangle, leaf_edges)
            leaf_triangle += 1
            tile = bark_faces+leaf
            corners = ((.50,.49), leaf_outline[(edge+1)%leaf_edges], leaf_outline[edge])
        else:
            tile = bark_index
            bark_index += 1
            corners = ((.06,.08),(.94,.08),(.94,.96),(.06,.96))
        column, row = tile % columns, tile // columns
        for loop, (u,v) in zip(polygon.loop_indices, corners):
            uv.data[loop].uv = ((column+u)/columns, (row+v)/columns)
            if silhouette_uv is not None:
                silhouette_uv.data[loop].uv = (u,v)
    bark = BARK
    if broad_crown or linden:
        # Bake bark colour into the mesh so it survives glTF export.
        bark = BARK.copy()
        bark.name = "Natural bark with oak pigment" if broad_crown else "Natural bark with linden pigment"
        nodes = bark.node_tree.nodes
        pigment = nodes.new("ShaderNodeVertexColor")
        pigment.layer_name = "BarkPigment"
        shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
        bark.node_tree.links.new(pigment.outputs["Color"], shader.inputs["Base Color"])
        colors = mesh.color_attributes.new(name="BarkPigment", type="FLOAT_COLOR", domain="POINT")
        bark_vertices = {index for face, material in zip(faces, palette)
                         if material == 0 for index in face}
        for index in bark_vertices:
            x, y, z = vertices[index]
            angle = math.atan2(y, x)
            grooves = .84 + .16 * math.sin(11 * angle + .42 * z)
            flecks = max(0, math.sin(7 * angle + z) * math.cos(8 * z - 3 * angle)) ** 2
            moss = .30 * max(0, 1 - z / .90) * (.5 + .5 * math.cos(3 * angle - .9))
            if broad_crown:
                grooves = .74 + .26 * math.cos(15 * angle + .65 * math.sin(3 * z + 4 * angle))
                lichen = max(0, math.cos(4 * angle + 2 * z) * math.sin(5 * z - 7 * angle)) ** 3
                colors.data[index].color = (
                    .18 * grooves + .14 * lichen - .042 * moss,
                    .139 * grooves + .16 * lichen + .115 * moss,
                    .102 * grooves + .12 * lichen + .021 * moss,
                    1.0,
                )
                continue
            if index < trunk_vertex_count:
                fissure = plate_fissure(angle,z)
                mottling = .032 * math.sin(5*angle+z*2.7) * math.cos(8*z-3*angle)
                tone = .186 + mottling - .079*fissure + .04*flecks
                colors.data[index].color = (
                    tone + .013 - .070*moss,
                    tone - .013 + .067*moss,
                    tone - .038 - .018*moss,
                    1.0,
                )
            else:
                colors.data[index].color = (
                    .24*grooves + .042*flecks,
                    .135*grooves + .031*flecks,
                    .084*grooves + .022*flecks,
                    1.0,
                )
        for index in set(range(len(vertices))) - bark_vertices:
            colors.data[index].color = (1.0, 1.0, 1.0, 1.0)
    for surface in [bark,GREEN,GREEN_DARK,GREEN_LIGHT]:
        mesh.materials.append(surface)
    mesh.polygons.foreach_set("material_index",palette)
    trunk_faces = (len(trunk_rings)-1) * trunk_sides
    for face in mesh.polygons:
        if not broad_crown or (face.material_index == 0 and (face.index >= trunk_faces or bark != BARK)):
            face.use_smooth = True
    tree = bpy.data.objects.new("Kajträd",mesh)
    bpy.context.collection.objects.link(tree)
    tree.parent = root
    return root

def build_pine():
    from build_vehicles import profile_loft

    root = bpy.data.objects.new("Tree | Scandinavian spruce", None)
    bpy.context.collection.objects.link(root)
    rng = random.Random(654)
    # The shallow roots emerge as ridges in one continuous bark surface.
    roots = ((.18,.21), (1.21,.17), (2.52,.25), (3.77,.16), (4.91,.23))
    trunk_sections = []
    for z, base_radius, root_weight in (
        (-.025,.163,1.00),(.024,.158,.95),(.071,.151,.60),
        (.135,.146,.29),(.233,.139,.11),(.385,.135,0),
        (1.20,.118,0),(3.00,.080,0),(6.00,.018,0),
    ):
        ring = []
        for column in range(40):
            angle = math.tau * column / 40
            rib = sum(length * max(0, math.cos(angle-heading)) ** 28
                      for heading, length in roots)
            radius = base_radius * (1 + .047 * math.sin(3*angle + .4)) + root_weight * rib
            ring.append((radius * math.cos(angle),radius * math.sin(angle),z))
        trunk_sections.append(ring)
    trunk = profile_loft("Avsmalnande granstam",trunk_sections,BARK,root,unwrap=True)
    for face in trunk.data.polygons:
        face.use_smooth = face.loop_total == 4
    wood = [trunk]
    vertices,faces,shades = [],[],[]
    branch_vertices, branch_faces = [], []
    up = Vector((0,0,1))
    cones = []
    cone_finish = mat("Mature spruce cone scales", (.28,.139,.058), 0,.79)

    def woody_branch(points, radii):
        sides = 8
        first = len(branch_vertices)
        for index, (centre, radius) in enumerate(zip(points, radii)):
            tangent = (points[min(index+1,len(points)-1)] - points[max(index-1,0)]).normalized()
            across = up.cross(tangent).normalized()
            normal = tangent.cross(across)
            for step in range(sides):
                angle = math.tau*step/sides
                branch_vertices.append(centre+radius*(across*math.cos(angle)+normal*math.sin(angle)))
        for row in range(len(points)-1):
            for step in range(sides):
                a = first+row*sides+step
                b = first+row*sides+(step+1)%sides
                branch_faces.append((a,b,b+sides,a+sides))
        branch_faces.append(tuple(reversed(range(first,first+sides))))
        last = first+(len(points)-1)*sides
        branch_faces.append(tuple(range(last,last+sides)))

    def spray(a,b,span,shade,centerline=None):
        axis = b-a
        across = axis.cross(up).normalized()
        first = len(vertices)
        # Stagger the ribs on either edge and taper to a narrow terminal shoot.
        for j in range(8):
            t = j/7
            mid = centerline(t) if centerline else a+axis*t+up*(.040*math.sin(t*math.pi))
            spread = span*(.075 + .925*math.sin(t*math.pi)**.76)*(1.12-.29*t)
            left = spread*(.90 if j%2 else .50)
            right = spread*(.60 if j%2 else .87)
            sweep = axis*.039*math.sin(t*math.pi)
            vertices.extend((mid-across*left+sweep-up*left*.74, mid,
                             mid+across*right+sweep-up*right*.93))
        for j in range(7):
            k = first+j*3
            faces.extend(((k,k+3,k+4,k+1),(k+1,k+4,k+5,k+2)))
            tip_shade = int(shade and j >= 4)
            shades.extend((tip_shade,tip_shade))
    # Give these two crowded shoots more fall to clear their neighbouring sprays.
    shoot_droop = {(1, 3, 8, 1): .037, (11, 2, 1, 1): .035}
    for level in range(19):
        h = .78+level*.30
        for n in range(8):
            angle = math.tau*n/8+level*2.4+rng.uniform(-.18,.18)
            along = Vector((math.cos(angle),math.sin(angle),0))
            side = along.cross(up)
            reach = (1.95*(1-level/20)**.80)*rng.uniform(.76,1.11)
            start = up*(h+rng.uniform(-.12,.12))
            def spine(t):
                return start+along*reach*t+up*reach*(.19*t-.34*math.sin(t*math.pi))
            if level < 4:
                root_radius = .047 - level*.006
                woody_branch([start+along*.082-up*.055, spine(.20)-up*.041,
                              *(spine(t)-up*.018 for t in (.40,.62,.82))],
                             [root_radius,root_radius*.83,root_radius*.63,root_radius*.39,.006])
            spray(start,spine(1),min(.156,reach*.15),1,spine)
            if level in (6, 8, 10, 13) and n in (0, 3, 5):
                attachment = spine(.76)
                cone_top = attachment + side*.065 - up*.025
                woody_branch([attachment, cone_top], [.011,.004])
                length = .143 + .017*((level+n) % 4)
                sections = []
                scale_rows = ((0,.009),(.12,.026),(.22,.038),(.34,.034),
                              (.42,.041),(.53,.035),(.61,.039),(.72,.031),
                              (.79,.033),(.89,.022),(.95,.018),(1,.007))
                for row, (position, radius) in enumerate(scale_rows):
                    center = cone_top + along * (.043*position) - up*(length*position)
                    sections.append([
                        center + Vector((radius*math.cos(theta), radius*math.sin(theta), 0))
                        for theta in (math.tau*(column + .28*(row % 2))/14 for column in range(14))
                    ])
                cones.append(profile_loft("Hanging spruce cone", sections, cone_finish, root, unwrap=True))
            for j in range(1,9):
                t = j/10
                for sign in (-1,1):
                    width = reach*(.31*(1-t)+.07)*rng.uniform(.8,1.25)
                    tip = spine(t)+side*sign*width+along*(width*.68)-up*(width*.58)
                    tip.z -= shoot_droop.get((level, n, j, sign), 0.0)
                    if level < 2 and j in (2,4,6):
                        fork = spine(t)
                        woody_branch([fork-up*.018,fork.lerp(tip,.29)-up*.011,
                                      fork.lerp(tip,.70)-up*.013],
                                     [.012,.008,.003])
                    shoot_root = spine(t)+side*sign*.007
                    # Short shoots near the leader are packed more tightly.
                    spacing = .96 - .44 * (level/18)**3
                    spray(shoot_root,tip,min(.048+.053*(1-t),width*.43)*spacing,
                          int(rng.random()>.62))
    mesh=bpy.data.meshes.new("Granens hängande barrskott")
    mesh.from_pydata(vertices,[],faces)
    uv = mesh.uv_layers.new(name="Barrskott")
    columns = math.ceil(math.sqrt(len(faces)/14))
    for face in mesh.polygons:
        spray_index, strip_face = divmod(face.index, 14)
        column, row = spray_index % columns, spray_index // columns
        step, side = divmod(strip_face, 2)
        left, right = .06+side*.44, .50+side*.44
        low, high = .06+step*.126, .06+(step+1)*.126
        for loop, (u,v) in zip(face.loop_indices, ((left,low),(left,high),(right,high),(right,low))):
            uv.data[loop].uv = ((column+u)/columns, (row+v)/columns)
    for finish in (PINE,PINE_LIGHT):
        mesh.materials.append(finish)
    mesh.polygons.foreach_set("material_index",shades)
    crown=bpy.data.objects.new("Oregelbundna grengrenar",mesh)
    bpy.context.collection.objects.link(crown)
    crown.parent=root
    branch_mesh = bpy.data.meshes.new("Bärande grangrenar")
    branch_mesh.from_pydata(branch_vertices,[],branch_faces)
    branch_mesh.materials.append(BARK)
    for face in branch_mesh.polygons:
        face.use_smooth = face.loop_total == 4
    branches = bpy.data.objects.new("Bärande grangrenar",branch_mesh)
    bpy.context.collection.objects.link(branches)
    branches.parent = root
    wood.append(branches)
    bpy.ops.object.select_all(action="DESELECT")
    for part in wood:
        part.select_set(True)
    bpy.context.view_layer.objects.active = trunk
    bpy.ops.object.join()
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.object.select_all(action="DESELECT")
    for index, cone in enumerate(cones):
        for loop in cone.data.uv_layers.active.data:
            u, v = loop.uv
            loop.uv = ((index % 4 + u)/4, (index // 4 + v)/3)
        cone.select_set(True)
    bpy.context.view_layer.objects.active = cones[0]
    bpy.ops.object.join()
    cones[0].name = "Hanging spruce cones"
    return root

def tube_between(root, name, start, end, radius, material):
    a, b = Vector(start), Vector(end)
    direction = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=12, radius=radius, depth=direction.length, location=(a + b) * 0.5)
    obj = bpy.context.object
    obj.name = name
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(direction.normalized())
    obj.data.materials.append(material)
    bevel = obj.modifiers.new("Tube edge", "BEVEL")
    bevel.width = min(radius * .2, direction.length * .20)
    bevel.segments = 2
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    return parent(obj, root)

def sphere(name, loc, scale, material, root):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=20, ring_count=12, radius=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.scale = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(material)
    for face in obj.data.polygons: face.use_smooth = True
    return parent(obj, root)

def cycle_mudguard_shell(root, name, hub, start_angle, sweep):
    # The folded sides clear the tire and the stays fix the guard to the frame.
    section = ((-.043,.517),(-.035,.530),(0,.535),(.035,.530),
               (.043,.517),(.040,.512),(.033,.525),(0,.530),
               (-.033,.525),(-.040,.512))
    segments = 28
    vertices, faces = [], []
    width = len(section)
    for row in range(segments + 1):
        angle = math.radians(start_angle + sweep*row/segments)
        vertices.extend((x,hub[1]+radius*math.cos(angle),hub[2]+radius*math.sin(angle))
                        for x,radius in section)
        if row:
            start = (row-1)*width
            for edge in range(width):
                next_edge = (edge+1)%width
                faces.append((start+edge,start+next_edge,start+next_edge+width,start+edge+width))
    faces.extend((tuple(reversed(range(width))),
                  tuple(range(segments*width,(segments+1)*width))))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    guard = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(guard)
    parent(guard,root)
    mesh.materials.append(DARK)
    bpy.context.view_layer.objects.active = guard
    bpy.ops.object.select_all(action="DESELECT")
    guard.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.017)
    bpy.ops.object.mode_set(mode="OBJECT")
    for face in mesh.polygons:
        face.use_smooth = len(face.vertices) == 4

def build_cycle_mudguard(root, rear):
    cycle_mudguard_shell(root, "Folded rear mudguard", rear, 16, 120)
    for side in (-1,1):
        tube_between(root,"Rear mudguard stay",(side*.062,rear[1],rear[2]),
                     (side*.040,rear[1]+.475,.705),.007,METAL)
    tube_between(root,"Mudguard seat-stay clip",(-.08,.342,.878),(.08,.342,.878),.018,METAL)

def build_cycle_front_mudguard(root, front):
    cycle_mudguard_shell(root, "Folded front mudguard", front, 44, 93)
    for side in (-1,1):
        tip = (side*.037,front[1]+.527*math.cos(math.radians(49)),
               front[2]+.527*math.sin(math.radians(49)))
        tube_between(root,"Front mudguard stay",(side*.094,front[1]+.010,front[2]+.011),
                     tip,.0065,METAL)
        bolt = cylinder("Front mudguard stay screw",(side*.044,tip[1],tip[2]),
                        .009,.016,DARK,root,12,bevel_width=.002)
        bolt.rotation_euler.y = math.pi*.5
    box("Front mudguard crown clip",(0,-.631,.998),(.054,.028,.034),
        METAL,.005,root)



def build_cycle_carrier(root, rear):
    carrier = mat("Pannier carrier satin aluminum", (.093,.112,.118), .49,.42)
    for side in (-1,1):
        x = side*.105
        tube_between(root,"Carrier deck side rail",(x,.482,1.049),
                     (x,1.001,1.049),.011,carrier)
        tube_between(root,"Carrier seat-post stay",(side*.034,.253,1.048),
                     (x,.504,1.049),.009,carrier)
        tube_between(root,"Carrier dropout support",(side*.089,rear[1]+.007,.492),
                     (x,.813,1.044),.010,carrier)
        box("Carrier dropout mounting eye",(side*.086,rear[1]+.007,.494),
            (.020,.037,.048),carrier,.005,root)
        bolt = cylinder("Carrier dropout fastener",(side*.100,rear[1]+.007,.494),
                        .010,.010,METAL,root,12,bevel_width=.001)
        bolt.rotation_euler.y = math.pi/2
        tube_between(root,"Carrier lower pannier rail",(x,.745,.890),
                     (x,.957,.939),.008,carrier)
        tube_between(root,"Carrier rear pannier brace",(x,.949,.937),
                     (x,.982,1.045),.008,carrier)
    for y in (.491,.635,.815,.993):
        tube_between(root,"Carrier deck crossbar",(-.104,y,1.049),
                     (.104,y,1.049),.009,carrier)
    tube_between(root,"Carrier seat-post clamp",(-.042,.253,1.048),
                 (.042,.253,1.048),.016,carrier)


def build_cycle_lamps(root):
    neutral_glass = mat("Cycle front optic", (.71, .76, .74), .09, .25)
    red_glass = mat("Cycle rear optic", (.53, .032, .021), .08, .27)
    tube_between(root, "Headlamp stem bracket", (0, -.585, 1.051),
                 (0, -.661, 1.036), .014, METAL)
    for name, y, radius, depth, finish, bevel in (
        ("Cycle headlamp housing", -.665, .043, .081, DARK, .008),
        ("Cycle headlamp bezel", -.706, .046, .020, METAL, .003),
        ("Cycle front lens", -.719, .038, .014, neutral_glass, .003),
    ):
        optic = cylinder(name, (0, y, 1.067), radius, depth, finish, root, 24,
                         bevel_width=bevel)
        optic.rotation_euler.x = math.pi / 2

    box("Tail lamp saddle bracket", (0, .426, 1.102), (.043, .078, .025), METAL, .005, root)
    box("Cycle tail lamp housing", (0, .463, 1.090), (.117, .046, .057), DARK, .011, root)
    box("Cycle rear lens", (0, .488, 1.089), (.101, .018, .043), red_glass, .007, root)


def cyclist_garment(root, name, side, sections, finish, reflective=None):
    """Sweep a tailored garment through the bent riding pose."""
    sides = 16
    centers = [Vector((side*x,y,z)) for x,y,z,_,_,_ in sections]
    vertices, faces = [], []
    for row, (_,_,_,width,depth,crease) in enumerate(sections):
        tangent = (centers[min(row+1,len(centers)-1)] - centers[max(0,row-1)]).normalized()
        across = Vector((1,0,0))
        across = (across - across.dot(tangent)*tangent).normalized()
        around = tangent.cross(across)
        for step in range(sides):
            angle = step*math.tau/sides
            radius = 1 + crease * (.42 + .58*math.cos(3*angle + .24*row))
            vertices.append(centers[row] + radius*(width*math.cos(angle)*across
                                                  + depth*math.sin(angle)*around))
    for row in range(len(centers)-1):
        for step in range(sides):
            start = row*sides
            adjacent = (step+1) % sides
            faces.append((start+step,start+adjacent,start+sides+adjacent,start+sides+step))
    faces.extend((tuple(reversed(range(sides))), tuple(range(len(vertices)-sides,len(vertices)))))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(finish)
    if reflective:
        mesh.materials.append(reflective)
    uv = mesh.uv_layers.new(name="Garment UV")
    for face in mesh.polygons[:-2]:
        row, step = divmod(face.index,sides)
        face.use_smooth = True
        if reflective and row == 2:
            face.material_index = 1
        for loop, (ring,column) in zip(face.loop_indices,(
                (row,step),(row,step+1),(row+1,step+1),(row+1,step))):
            uv.data[loop].uv = (.04+.68*column/sides, .04+.92*ring/(len(centers)-1))
    for index, face in enumerate(mesh.polygons[-2:]):
        for loop, vertex in zip(face.loop_indices,face.vertices):
            angle = vertex % sides * math.tau/sides
            uv.data[loop].uv = (.86+.10*math.cos(angle), .25+.48*index+.18*math.sin(angle))
    garment = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(garment)
    return parent(garment,root)


def cyclist_trouser_segment(root, name, start, end, profile):
    # Keep the exported local axis and names used by the pedal animation.
    start, end = Vector(start), Vector(end)
    axis = end - start
    segment = cyclist_garment(root, name, 1, [
        (0,0,(fraction-.5)*axis.length,width,depth,crease)
        for fraction,width,depth,crease in profile
    ], RIDER_PANTS)
    segment.location = (start+end)*.5
    segment.rotation_mode = "QUATERNION"
    segment.rotation_quaternion = axis.to_track_quat('Z','Y')


def build_cycle_stays(root):
    # Both sides of the rear triangle curve around the tyre and meet at the axle.
    with tempfile.TemporaryDirectory() as work:
        path = os.path.join(work, "stays.obj")
        subprocess.run(["bob", "eval", "--scene", "--out", path,
                        os.path.join(ROOT, "tools", "cycle_stays.bob")], check=True)
        bpy.ops.wm.obj_import(filepath=path, forward_axis="Y", up_axis="Z")
    stays = list(bpy.context.selected_objects)
    for part in stays:
        part.name = {"Upper": "Seat stay", "Lower": "Lower bicycle frame"}[part.name]
        part.data.materials.append(BIKE_FRAME)
        parent(part, root)
    bpy.context.view_layer.objects.active = stays[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.018)
    bpy.ops.object.mode_set(mode="OBJECT")


def build_cyclist():
    root = bpy.data.objects.new("Cyclist | city commuter", None)
    bpy.context.collection.objects.link(root)
    rear = (0, 0.71, 0.48)
    front = (0, -0.77, 0.48)
    crank = (0, 0.02, 0.46)
    seat = (0, 0.25, 0.98)
    stem = (0, -0.49, 1.06)
    for y in (rear[1], front[1]):
        bpy.ops.mesh.primitive_torus_add(major_segments=32, minor_segments=8, major_radius=0.45, minor_radius=0.045, location=(0, y, 0.48))
        wheel = bpy.context.object
        wheel.name = "Bicycle wheel"
        # Keep the rolling radius while fitting a commuter tyre between the stays.
        for vertex in wheel.data.vertices:
            vertex.co.z *= .68
        wheel.rotation_euler[1] = math.pi * 0.5
        wheel.data.materials.append(BIKE_TIRE)
        parent(wheel, root)
        bpy.ops.mesh.primitive_torus_add(
            major_segments=32, minor_segments=8, major_radius=.401,
            minor_radius=.017, location=(0, y, .48))
        rim = bpy.context.object
        rim.name = "Bicycle rim"
        rim.rotation_euler[1] = math.pi*.5
        rim.data.materials.append(METAL)
        for face in rim.data.polygons:
            face.use_smooth = True
        parent(rim, root)
        hub = cylinder("Wheel hub", (0, y, 0.48), .058, .162, METAL, root, 16, bevel_width=.008)
        hub.rotation_euler.y = math.pi*.5
        for angle in range(12):
            a = angle * math.tau / 12
            y_dir, z_dir = math.cos(a), math.sin(a)
            start = ((-.023 if angle % 2 else .023), y + y_dir * .055, .48 + z_dir * .055)
            end = (0, y + y_dir * .398, .48 + z_dir * .398)
            tube_between(root, "Bicycle spoke", start, end, .008, METAL)
    build_cycle_stays(root)
    tube_between(root, "Seat tube", seat, crank, 0.035, BIKE_FRAME)
    tube_between(root, "Top tube", seat, stem, 0.035, BIKE_FRAME)
    tube_between(root, "Down tube", crank, stem, 0.038, BIKE_FRAME)
    # The fork straddles the tire and carries the front axle between its dropouts.
    box("Fork crown",(0,-.631,.992),(.196,.079,.047),BIKE_FRAME,.016,root)
    tube_between(root, "Fork steerer", (0,-.629,1.005), stem, .029, METAL)
    for side in (-1, 1):
        rings = (
            (.49,.077,.004,.013,.024), (.55,.079,.013,.014,.028),
            (.68,.082,.052,.015,.029), (.82,.083,.095,.017,.030),
            (.93,.081,.123,.019,.032), (.994,.079,.139,.019,.030),
        )
        segments = 16
        points = [
            (side*x + rx*math.cos(step*math.tau/segments),
             front[1] + offset + ry*math.sin(step*math.tau/segments), z)
            for z,x,offset,rx,ry in rings for step in range(segments)
        ]
        faces = [tuple(reversed(range(segments)))]
        for row in range(len(rings)-1):
            for step in range(segments):
                next_step = (step+1)%segments
                low = row*segments
                high = low+segments
                faces.append((low+step,low+next_step,high+next_step,high+step))
        faces.append(tuple(range(len(points)-segments,len(points))))
        mesh = bpy.data.meshes.new("Tapered city fork blade")
        mesh.from_pydata(points,[],faces)
        mesh.update()
        blade = bpy.data.objects.new("Curved front fork blade",mesh)
        bpy.context.collection.objects.link(blade)
        parent(blade,root)
        mesh.materials.append(BIKE_FRAME)
        for face in mesh.polygons[1:-1]:
            face.use_smooth = True
        bpy.ops.object.select_all(action="DESELECT")
        blade.select_set(True)
        bpy.context.view_layer.objects.active = blade
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.018)
        bpy.ops.object.mode_set(mode="OBJECT")
        box("Fork axle dropout",(side*.074,front[1],front[2]),(.027,.047,.061),
            BIKE_FRAME,.009,root)
        nut = cylinder("Front axle retaining nut",(side*.092,front[1],front[2]),
                       .020,.013,METAL,root,6,bevel_width=.002)
        nut.rotation_euler.y = math.pi*.5
    build_cycle_front_mudguard(root, front)
    tube_between(root, "Handlebar stem", (0,-.38,1.08),(0,-.600,1.065),.028,DARK)
    tube_between(root, "Handlebar", (-.164,-.600,1.065),(.164,-.600,1.065),.018,METAL)
    for y, z in ((front[1]+.145, .852), (rear[1]-.271, .776)):
        # The brake straddles the rim while its brace stays on the frame.
        pivot_y = y + (-.054 if y < 0 else .041)
        cable_y, cable_z = (-.539, .995) if y < 0 else (.420, .948)
        braces = []
        for side in (-1, 1):
            tube_between(root, "Rim brake arm", (side*.078,pivot_y,z-.045),
                         (side*.067,y,z), .017, METAL)
            box("Brake pad", (side*.037,y,z), (.032,.030,.015), DARK, .004, root)
            tube_between(root, "Brake pad mount", (side*.028,y,z),
                         (side*.061,y,z), .010, METAL)
            braces.append(tube_between(root, "Brake frame brace", (side*.067,y,z),
                                       (side*.072,cable_y,cable_z), .014, METAL))
        bpy.ops.object.select_all(action="DESELECT")
        for brace in braces:
            brace.select_set(True)
        bpy.context.view_layer.objects.active = braces[0]
        bpy.ops.object.join()
        tube_between(root, "Brake crossover cable", (-.072,cable_y,cable_z),
                     (.072,cable_y,cable_z), .008, DARK)

    for name, points in (
        ("Front brake housing", [(0,-.565,1.083), (.046,-.562,1.070),
                                  (.064,-.579,1.048), (.072,-.539,.995)]),
        ("Rear brake housing", [(0,-.390,1.060), (-.049,-.274,1.065),
                                 (-.049,.083,1.024), (-.046,.282,.976), (-.072,.420,.948)]),
    ):
        for start, end in zip(points, points[1:]):
            tube_between(root, name, start, end, .009, DARK)

    tube_between(root, "Seat post", seat, (0, 0.25, 1.12), 0.04, METAL)
    tube_between(root, "Saddle", (0, 0.13, 1.13), (0, 0.42, 1.13), 0.07, DARK)
    tube_between(root, "Pedal crank", (0, -0.08, 0.46), (0, 0.12, 0.46), 0.026, METAL)
    # Build the chain on the two external tangents and wrap it around both sprockets.
    drive_x = .081
    front_radius, rear_radius = .105, .055
    for name, center, radius in (("Crank chainring",crank,front_radius),("Rear sprocket",rear,rear_radius)):
        _, y, z = center
        tube_between(root,name,(drive_x-.012,y,z),(drive_x+.012,y,z),radius-.006,METAL)
    start, end = Vector(crank[1:]), Vector(rear[1:])
    axis = end-start
    tangent = math.atan2(axis.y,axis.x)
    contact = math.acos((front_radius-rear_radius)/axis.length)
    path = []
    for center, radius, angle_a, angle_b in (
            (end,rear_radius,tangent-contact,tangent+contact),
            (start,front_radius,tangent+contact,tangent+math.tau-contact)):
        for step in range(13):
            angle = angle_a + (angle_b-angle_a)*step/12
            path.append(center + Vector((math.cos(angle),math.sin(angle)))*radius)
    vertices, faces = [], []
    for i, point in enumerate(path):
        following = path[(i+1)%len(path)]
        segments = max(1,round((following-point).length/.027))
        for index in range(segments):
            a = point.lerp(following,(index+.065)/segments)
            b = point.lerp(following,(index+.935)/segments)
            normal = Vector((a.y-b.y,b.x-a.x)).normalized()*.008
            n = len(vertices)
            for x in (drive_x-.014,drive_x+.014):
                vertices.extend((x,p.x,p.y) for p in (a-normal,b-normal,b+normal,a+normal))
            faces.extend(tuple(n+j for j in face) for face in
                         ((0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)))
    chain_mesh = bpy.data.meshes.new("Bicycle chain links")
    chain_mesh.from_pydata(vertices,[],faces)
    chain_uv = chain_mesh.uv_layers.new(name="Link faces")
    for face in chain_mesh.polygons:
        row, column = divmod(face.index, 32)
        corners = ((0.1, 0.1), (0.9, 0.1), (0.9, 0.9), (0.1, 0.9))
        for loop, (u, v) in zip(face.loop_indices, corners):
            chain_uv.data[loop].uv = ((column + u) / 32, (row + v) / math.ceil(len(chain_mesh.polygons) / 32))
    chain_mesh.materials.append(DARK)
    chain = bpy.data.objects.new("Bicycle drive chain",chain_mesh)
    bpy.context.collection.objects.link(chain)
    parent(chain,root)
    tube_between(root, "Pedal", (0, -0.17, 0.46), (0, -0.01, 0.46), 0.045, DARK)
    sphere("Cyclist torso", (0, 0.0, 1.37), (0.25, 0.34, 0.43), RIDER_JACKET, root)
    seam = mat("Cyclist jacket seam", (.28,.093,.027), rough=.78)
    for start, end in zip(
        [(0,-.300,1.568), (0,-.331,1.471), (0,-.338,1.365), (0,-.328,1.265)],
        [(0,-.331,1.471), (0,-.338,1.365), (0,-.328,1.265), (0,-.288,1.143)],
    ):
        tube_between(root, "Jacket closure seam", start, end, .009, seam)
    box("Zipper pull", (0,-.311,1.548), (.025,.025,.048), METAL, .005, root)
    skin = mat("Cyclist warm skin", (.48, .25, .14), rough=.68)
    head = sphere("Cyclist head", (0, -.31, 1.77), (.165, .177, .215), skin, root)
    # Shape the nose and jaw in the head mesh so they cannot separate at distance.
    for vertex in head.data.vertices:
        x, y, z = vertex.co
        if y < 0:
            nose = math.exp(-((x / .039) ** 2 + ((z + .017) / .046) ** 2))
            vertex.co.y -= .040 * nose
        if z < -.06:
            vertex.co.x *= 1.0 - .22 * min(1.0, (-z - .06) / .145)
    mouth = mat("Cyclist lip tone", (.235,.085,.055), rough=.78)
    sphere("Cyclist mouth", (0,-.462,1.670), (.038,.012,.008), mouth, root)
    helmet = sphere("Cyclist helmet", (0, -.30, 1.925), (.200, .242, .120), HELMET, root)
    for vertex in helmet.data.vertices:
        x, y, z = vertex.co
        vertex.co.z += y * .14
        vertex.co.x *= 1.0 - .10 * max(0.0, -y / .242)
    sphere("Helmet rim", (0, -.321, 1.897), (.197, .233, .048), DARK, root)
    for x in (-.082, 0.0, .082):
        z = 2.035 if x else 2.044
        sphere(f"Helmet vent {x:+.2f}", (x, -.326, z), (.018, .073, .009), DARK, root)
    for side in (-1, 1):
        sphere(f"Ear {side:+d}", (side * .154, -.292, 1.755), (.030, .041, .053), skin, root)
        tube_between(root, f"Helmet strap {side:+d}", (side * .174, -.282, 1.890),
                     (side * .098, -.419, 1.645), .010, DARK)
        sphere(f"Eye {side:+d}", (side * .059, -.474, 1.804), (.021, .010, .013), DARK, root)
    build_cycle_mudguard(root,rear)
    build_cycle_carrier(root,rear)
    build_cycle_lamps(root)
    reflective = mat("Cyclist sleeve reflective tape", (.57,.62,.62), .19,.43)
    for side in (-1, 1):
        cyclist_garment(root, "Shaped cycling sleeve", side, [
            (.132,-.099,1.545,.092,.097,0), (.185,-.151,1.489,.098,.093,.025),
            (.193,-.183,1.428,.094,.088,0), (.192,-.196,1.399,.093,.087,0),
            (.182,-.233,1.328,.088,.083,.037), (.173,-.270,1.254,.081,.077,0),
            (.169,-.297,1.201,.082,.080,.065), (.163,-.317,1.168,.078,.073,-.04),
            (.155,-.342,1.139,.079,.077,.075), (.145,-.371,1.115,.074,.069,-.033),
            (.133,-.416,1.098,.070,.066,.056), (.115,-.496,1.087,.064,.061,0),
            (.103,-.572,1.080,.058,.056,0),
        ], RIDER_JACKET, reflective)
        tube_between(root, "Jacket cuff", (side*.105,-.548,1.083),
                     (side*.100,-.591,1.077), .065, seam)
        tube_between(root, "Textured handlebar grip", (side*.074,-.600,1.065),
                     (side*.171,-.600,1.065), .025, DARK)
        sphere("Fingerless glove palm", (side*.121,-.578,1.089),
               (.052,.039,.037), RIDER_PANTS, root)
        for finger in range(4):
            x = side*(.086+finger*.021)
            sphere("Glove finger cuff", (x,-.613,1.087),
                   (.012,.026,.016), RIDER_PANTS, root)
            finger_tip = sphere("Curled fingertip", (x,-.626,1.065),
                                (.010,.013,.022), skin, root)
            finger_tip.rotation_euler.x = -.35
        sphere("Thumb below grip", (side*.080,-.573,1.059),
               (.016,.023,.013), skin, root)
        hip = (side*.12,.13,1.13)
        knee = (side*.12,-.10,.67)
        ankle = (side*.12,.05,.46)
        cyclist_trouser_segment(root, "Cyclist thigh", hip, knee, [
            (0,.107,.099,0), (.17,.114,.112,.02), (.45,.107,.100,0),
            (.72,.092,.096,.035), (.84,.090,.088,-.03), (.92,.085,.089,.057),
            (1,.080,.082,0),
        ])
        cyclist_trouser_segment(root, "Cyclist lower leg", knee, ankle, [
            (0,.079,.081,0), (.11,.082,.084,.057), (.23,.075,.075,-.028),
            (.38,.077,.080,.037), (.65,.066,.070,0), (.84,.056,.063,.034),
            (1,.056,.060,0),
        ])
    return root

def export(root, path):
    bpy.ops.object.select_all(action="DESELECT")
    root.location = (0, 0, 0)
    root.select_set(True)
    for child in root.children_recursive: child.select_set(True)
    bpy.context.view_layer.objects.active = root
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_apply=True, export_yup=True, export_materials="EXPORT")

def main():
    clear()
    assets = [
        (build_bakery(), "bageri.glb"),
        (build_clinic(), "vardcentral.glb"),
        (build_fire_station(), "brandstation.glb"),
        (build_library(), "bibliotek.glb"),
        (build_deciduous_tree(), "lovtrad.glb"),
        (build_deciduous_tree(158, 1.32), "bredkronigt_lovtrad.glb"),
        (build_pine(), "gran.glb"),
        (build_cyclist(), "cyklist.glb"),
    ]
    for root, filename in assets:
        export(root, os.path.join(OUT, filename))
    # Separate, clean overview layout for the editable source file.
    for i, (root, _filename) in enumerate(assets):
        root.location = ((i % 3) * 20, (i // 3) * 23, 0)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE, "Axels_Miljo.blend"))
    print("Created four detailed town buildings, two tree models and a cyclist.")

if __name__ == "__main__":
    main()
