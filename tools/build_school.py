"""Build the waterfront school in metres, with its entrance facing Blender +Y."""
from math import ceil, sqrt
from pathlib import Path
import bmesh
import bpy
from mathutils import Matrix

root = Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
materials = {}
vertices, faces, finishes = [], [], []


def finish(name, rgb, metal=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*rgb, 1)
    mat.use_nodes = True
    shader = next(node for node in mat.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = (*rgb, 1)
    shader.inputs["Metallic"].default_value = metal
    materials[name] = mat


def loft(x, y, rings, material):
    start = len(vertices)
    for width, depth, z, *offset in rings:
        dx, dy = offset or (0, 0)
        vertices.extend((x+dx+a*width/2, y+dy+b*depth/2, z)
                        for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)])
    polygons = [(3,2,1,0)]
    for layer in range(len(rings)-1):
        for side in range(4):
            a = 4*layer + side
            b = 4*layer + (side+1)%4
            polygons.append((a,b,b+4,a+4))
    polygons.append(tuple(range(4*len(rings)-4,4*len(rings))))
    for polygon in polygons:
        faces.append(tuple(start+i for i in polygon))
        finishes.append(list(materials).index(material))


def box(x,y,z,w,d,h,material):
    loft(x,y,[(w,d,z),(w,d,z+h)],material)


def window(x, y, z, side):
    # The frames and glass sit behind the wall plane, above a sloped sill.
    box(x, y - side*.256, z+.035, 1.015, .034, 1.45, "Shadow reveal")
    box(x, y - side*.212, z+.088, .838, .031, 1.305, "Blue window glass")
    for jamb in [-1, 1]:
        box(x+jamb*.460, y-side*.181, z+.064, .074, .089, 1.374, "Oxblood joinery")
    box(x, y-side*.180, z+.103, .048, .090, 1.312, "Oxblood joinery")
    for height in (.069, .979, 1.397):
        box(x, y-side*.181, z+height, .842, .086, .048, "Oxblood joinery")
    loft(x, y-side*.056, [
        (1.13,.37,z-.050), (1.13,.37,z+.018),
        (1.045,.279,z+.061,0,-side*.044),
    ], "Limestone")
    box(x, y+side*.014, z+1.508, 1.12, .087, .083, "Brick header")


def recessed_wall(x, w, d, h, facade_windows, gable_side):
    """Cut blind window openings before merging the masonry into the asset."""
    plaster = "Apricot plaster"
    reveal = "Window reveal plaster"

    def solid(name, cubes):
        bm = bmesh.new()
        for center, size in cubes:
            transform = Matrix.Translation(center) @ Matrix.Diagonal((*size, 1))
            bmesh.ops.create_cube(bm, size=1, matrix=transform)
        mesh = bpy.data.meshes.new(name)
        bm.to_mesh(mesh)
        bm.free()
        part = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(part)
        return part

    wall = solid("Wall bay", [((x,0,(h+.68)/2), (w,d,h-.68))])
    cutters = [((wx, side*(d/2-.084), z+.75), (1.04,.42,1.50))
               for wx,z,side in facade_windows]
    if gable_side:
        cutters.extend(((gable_side*(11-.084),offset,z+.75), (.42,1.04,1.50))
                       for offset in (-1.25,1.25) for z in (1.18,3.28))
    tool = solid("Window opening cutters", cutters)
    for part in (wall,tool):
        part.data.materials.append(materials[plaster])
        part.data.materials.append(materials[reveal])
    for face in tool.data.polygons:
        face.material_index = 1
    bpy.context.view_layer.objects.active = wall
    cut = wall.modifiers.new("Recessed masonry openings", 'BOOLEAN')
    cut.operation = 'DIFFERENCE'
    cut.object = tool
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(tool, do_unlink=True)
    wall.data.calc_loop_triangles()
    start = len(vertices)
    vertices.extend(tuple(vertex.co) for vertex in wall.data.vertices)
    face_materials = [list(materials).index(name) for name in (plaster,reveal)]
    for triangle in wall.data.loop_triangles:
        faces.append(tuple(start+index for index in triangle.vertices))
        finishes.append(face_materials[triangle.material_index])
    bpy.data.objects.remove(wall, do_unlink=True)


def stone_course(x, y, width, side, *, gable_side=0):
    """Build staggered, chamfered stones over the mortar core."""
    count = max(1, round(width / .93))
    pitch = width / count
    for course in range(2):
        z = .076 + course * .284
        for index in range(-course, count):
            left = max(-width/2 + .028, (index + course*.5)*pitch - width/2 + .012)
            right = min(width/2 - .028, (index+1 + course*.5)*pitch - width/2 - .012)
            span = right - left
            tone = ("Plinth limestone", "Plinth warm limestone", "Plinth pale limestone")[(index + course * 2) % 3]
            start = len(vertices)
            loft(x + (left+right)/2, y + side*.016, [
                (span-.030, .060, z), (span, .098, z+.018),
                (span, .098, z+.243), (span-.030, .060, z+.261),
            ], tone)
            if gable_side:
                for vertex in range(start, len(vertices)):
                    px, py, pz = vertices[vertex]
                    vertices[vertex] = (gable_side * (11 + py), -gable_side * px, pz)


finish("Apricot plaster", (.72,.46,.30))
finish("Window reveal plaster", (.55,.32,.20))
finish("Limestone", (.57,.51,.42))
finish("Plinth mortar", (.28,.244,.193))
finish("Plinth limestone", (.48,.428,.348))
finish("Plinth warm limestone", (.53,.46,.36))
finish("Plinth pale limestone", (.51,.465,.39))
finish("Oxblood joinery", (.22,.055,.037))
finish("Blue window glass", (.10,.20,.25), .37)
finish("Verdigris copper", (.18,.47,.39), .45)
finish("Shadow reveal", (.092,.064,.043))
finish("Brick header", (.51,.249,.145))
finish("Iron hardware", (.11,.13,.14), .55)
finish("Satin entrance bronze", (.41,.27,.15), .71)
finish("Raised oxblood panels", (.35,.108,.073))
finish("Copper seam", (.25,.51,.42), .53)
finish("Opal lamp glass", (.77,.70,.48))
finish("Weathered zinc rainwater goods", (.27,.30,.30), .45)

# Each bay has its own wall and roof. The thicker stair towers interrupt the roofline.
bays = [
    (-9, 4, 6, 5), (-6.7, .60, 7, 6.6), (-5, 2.8, 7.6, 7),
    (0, 7.2, 7, 6.6),
    (5, 2.8, 7.6, 7), (6.7, .60, 7, 6.6), (9, 4, 6, 5),
]
for x, w, d, h in bays:
    box(x, 0, 0, w, d, .68, "Plinth mortar")
    for side in (-1, 1):
        stone_course(x, side * d/2, w, side)
    facade_windows = []
    if w >= 1:
        count = round(w/1.65)
        for side in (-1, 1):
            for i in range(count):
                wx = x+w*((i+.5)/count-.5)
                for z in (1.18,3.57):
                    if abs(wx) > 1.35 or z > 3:
                        facade_windows.append((wx, z-.29 if h == 5 and z > 3 else z, side))
        recessed_wall(x, w, d, h, facade_windows, int(x/9) if abs(x) == 9 else 0)
    else:
        box(x, 0, .68, w, d, h-.68, "Apricot plaster")
    box(x, 0, h-.17, w+.05, d+.18, .16, "Limestone")
    if w < 1:
        loft(x, 0, [(w+.025,d+.39,h), (w+.017,d+.21,h+.24),
                    (w*.82,d*.76,h+.55)], "Verdigris copper")
        continue
    roof = [(w+.025,d+.39,h), (w+.017,d+.21,h+.24),
            (w*.82,d*.76,h+.8), (max(.16,w-3),.32,h+1.8)]
    loft(x, 0, roof, "Verdigris copper")
    seam_count = round(w/.60)
    for side in (-1, 1):
        for seam in range(seam_count):
            fraction = (seam+.5)/seam_count-.5
            loft(x, 0, [
                (.036, .081, z+trim, fraction*width, side*(depth/2-.022))
                for (width, depth, z), trim in zip(roof, (.035, 0, 0, -.040))
            ], "Copper seam")
    for side in [-1, 1]:
        wy = side*d/2
        box(x, wy+side*.147, h-.14, w-.12,.121,.092,
            "Weathered zinc rainwater goods")
        box(x, wy+side*.025, 3.08, w-.04, .11, .13, "Limestone")
        for direction in [-1, 1]:
            pipe_x = x+direction*(w/2-.15)
            loft(pipe_x, wy, [
                (.080,.067,.25,0,side*.206),(.080,.067,.32,0,side*.206),
                (.075,.066,.43,0,side*.090),(.075,.066,h-.51,0,side*.090),
                (.075,.066,h-.36,0,side*.156),(.076,.070,h-.11,0,side*.156),
            ], "Weathered zinc rainwater goods")
            for height in (.81,2.38,h-.85):
                box(pipe_x, wy+side*.062, height, .112,.134,.034,"Iron hardware")

    for wx,z,side in facade_windows:
        window(wx, side*d/2, z, side)

# Windows on the exposed gables have the same trim as the long facades.
for side in [-1, 1]:
    stone_course(0, 0, 5.86, 1, gable_side=side)
    for offset in [-1.25, 1.25]:
        for z in [1.18, 3.28]:
            start = len(vertices)
            window(0, 0, z, 1)
            for i in range(start, len(vertices)):
                x, y, height = vertices[i]
                vertices[i] = (side*(11+y), offset-side*x, height)

# Deep main doorway, glazed transom, handles and independent step treads.
box(0, 3.52, .22, 2.08, .11, 2.64, "Limestone")
box(0, 3.592, .24, 1.75, .075, 2.52, "Oxblood joinery")
box(0, 3.64, 2.30, 1.52, .035, .34, "Blue window glass")
box(0, 3.631, .336, .014, .012, 1.793, "Shadow reveal")
box(.074, 3.647, .947, .046, .038, .046, "Satin entrance bronze")
box(.074, 3.669, .960, .013, .010, .020, "Iron hardware")
for side in [-1, 1]:
    box(side*.414, 3.64, 1.23, .62, .035, .98, "Blue window glass")
    # Shadowed moulding and a narrower lacquered field frame the lower panel.
    box(side*.424, 3.646, .430, .644, .041, .580, "Shadow reveal")
    box(side*.424, 3.665, .450, .603, .030, .540, "Oxblood joinery")
    box(side*.424, 3.680, .478, .548, .022, .484, "Raised oxblood panels")
    for height in (1.025, 1.308):
        box(side*.074, 3.647, height-.025, .049, .039, .050, "Iron hardware")
    loft(side*.074, 3.654, [
        (.029,.030,1.016), (.033,.034,1.041,0,.026),
        (.033,.032,1.066,0,.055), (.032,.031,1.270,0,.055),
        (.033,.034,1.297,0,.027), (.029,.030,1.318),
    ], "Satin entrance bronze")
    box(side*1.04, 3.72, 2.58, .085, .46, .26, "Iron hardware")
    box(side*1.22, 3.52, 2.20, .17, .095, .31, "Iron hardware")
    box(side*1.22, 3.585, 2.234, .111, .069, .215, "Opal lamp glass")
    box(side*1.22, 3.576, 2.442, .20, .133, .054, "Iron hardware")
    box(side*1.40, 4.02, .20, .065, .065, .89, "Iron hardware")
    box(side*1.40, 4.34, .10, .065, .065, .99, "Iron hardware")
    box(side*1.40, 4.18, 1.06, .08, .43, .065, "Iron hardware")
# Folded copper edge and raised seams above the entrance.
loft(0, 3.81, [(2.78,.57,2.83),(2.82,.60,2.85),
               (2.82,.60,2.925),(2.79,.58,2.95)], "Verdigris copper")
box(0, 4.113, 2.838, 2.81, .019, .040, "Verdigris copper")
for x in (-1.12,-.56,0,.56,1.12):
    loft(x, 3.812, [(.025,.560,2.944),(.025,.560,2.960),
                    (.014,.553,2.970)], "Verdigris copper")
for i in range(3):
    box(0, 3.65+i*.28, 0, 2.91, .28, .34-i*.11, "Limestone")

mesh = bpy.data.meshes.new("School masonry and metalwork")
mesh.from_pydata(vertices, [], faces)
mesh.update()
obj = bpy.data.objects.new("Sjöstadsskolan", mesh)
bpy.context.collection.objects.link(obj)
for mat in materials.values():
    mesh.materials.append(mat)
uv = mesh.uv_layers.new(name="Facade UV")
columns = ceil(sqrt(len(faces)))
for poly, index in zip(mesh.polygons, finishes):
    poly.material_index = index
    column, row = poly.index % columns, poly.index // columns
    for loop, (u, v) in zip(poly.loop_indices, ((.05,.07),(.95,.07),(.95,.97),(.05,.97))):
        uv.data[loop].uv = ((column+u)/columns, (row+v)/columns)
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(root/"source_blender/Sjostadsskolan.blend"))
bpy.ops.export_scene.gltf(filepath=str(root/"environment/school.glb"),export_format="GLB")
