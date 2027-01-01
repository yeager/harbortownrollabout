"""Build the parked conventional school bus. Blender +Y is the nose, +Z is up."""
import json
import math
from pathlib import Path
import subprocess
import tempfile

import bmesh
import bpy
from mathutils import Matrix, Vector

TOOLS = Path(__file__).resolve().parent
PI = math.pi
bpy.ops.wm.read_factory_settings(use_empty=True)
groups = {}


def material(name, color, roughness, metal=0):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metal
    groups[mat] = bmesh.new()
    return mat


yellow = material("School yellow enamel", (1, .47, .006), .36)
black = material("Black paint", (.014, .019, .025), .42)
glass = material("Smoked blue glazing", (.032, .077, .105), .14, .48)
tire = material("Tire rubber", (.024, .026, .028), .86)
steel = material("Brushed steel", (.43, .48, .51), .32, .76)
red = material("Ruby lens", (.68, .008, .007), .24)
amber = material("Amber lens", (1, .185, .002), .21)
white = material("White reflector", (.84, .89, .91), .22)


def box(mat, pos, size, bevel=0, tilt=0, segments=2):
    bm = groups[mat]
    verts = bmesh.ops.create_cube(bm, size=1)["verts"]
    transform = Matrix.Translation(pos) @ Matrix.Rotation(tilt, 4, 'Y')
    for v in verts:
        v.co = transform @ Vector([a*b for a, b in zip(v.co, size)])
    if bevel:
        edges = {e for v in verts for e in v.link_edges}
        bmesh.ops.bevel(bm, geom=list(edges), offset=bevel, segments=segments, affect='EDGES')


def disc(mat, pos, radius, depth, axis='Y', segments=16):
    rot = Matrix.Rotation(PI/2, 4, 'Y' if axis == 'X' else 'X')
    if segments == 8:
        rot = rot @ Matrix.Rotation(PI/8, 4, "Z")
    bmesh.ops.create_cone(groups[mat], cap_ends=True, segments=segments,
                          radius1=radius, radius2=radius, depth=depth,
                          matrix=Matrix.Translation(pos) @ rot)


def arch(mat, y, z, outer, inner, width, x=0, start=0, end=PI, count=20):
    bm = groups[mat]
    rings = []
    for i in range(count+1):
        a = start + (end-start)*i/count
        rings.append([bm.verts.new((x+r*math.cos(a), y+d, z+r*math.sin(a)))
                      for r, d in [(outer, -width/2), (inner, -width/2),
                                   (inner, width/2), (outer, width/2)]])
    for left, right in zip(rings, rings[1:]):
        for i in range(4):
            bm.faces.new([left[i-1], left[i], right[i], right[i-1]])
    bm.faces.new(rings[0])
    bm.faces.new(rings[-1][::-1])


def revolved(mat, side, y, profile, segments, vented=False):
    """Turn (axial offset, radius) samples about the axle, outwards on either side."""
    bm = groups[mat]
    rings = []
    for offset, radius in profile:
        rings.append([bm.verts.new((side*(1.034+offset), y+radius*math.cos(angle),
                                    .49+radius*math.sin(angle)))
                      for angle in (i*2*PI/segments for i in range(segments))])
    # The first and last strips of the rim span the same radii, back to front.
    for strip, (a, b) in enumerate(zip(rings, rings[1:] if vented else rings[1:] + rings[:1])):
        for i in range(segments):
            if vented and strip in (0, len(rings)-2) and i % 3 == 2:
                continue
            face = bm.faces.new([a[i-1], a[i], b[i], b[i-1]])
            face.smooth = True
    if vented:
        # Connect the two lips of each opening with flat walls between the lugs.
        for i in range(2, segments, 3):
            back = [rings[0][i-1], rings[0][i], rings[1][i], rings[1][i-1]]
            front = [rings[-1][i-1], rings[-1][i], rings[-2][i], rings[-2][i-1]]
            for j in range(4):
                bm.faces.new([back[j-1], back[j], front[j], front[j-1]])
        bm.faces.new(rings[0])
        bm.faces.new(rings[-1][::-1])


def wheel(side, y):
    # Rounded shoulders, loaded sidewall and a bead tucked under the steel lip.
    revolved(tire, side, y, [(-.139,.299), (-.158,.421),
                             (-.096,.49), (.102,.49), (.145,.471),
                             (.163,.403), (.138,.299)], 28)
    # A dished rim replaces three overlapping cylinders. Recess the rear hub.
    depth = .161 if y > 0 else .132
    revolved(steel, side, y, [(-.151,.183), (-.151,.249), (-.138,.312),
                              (.166,.312), (.171,.289), (.106,.249),
                              (depth,.183)], 24, vented=True)
    disc(black, (side*(1.034+depth+.017), y, .49), .102, .042, 'X', 16)
    for i in range(8):
        a = i*PI/4
        disc(steel, (side*(1.034+depth+.014), y+.149*math.cos(a), .49+.149*math.sin(a)), .021, .04, 'X', 6)
    # Rotate the fender's longitudinal extrusion onto the wheel axle.
    bm = groups[yellow]
    old = set(bm.verts)
    arch(yellow, -side*1.01, .49, .64, .548, .48)
    bmesh.ops.transform(bm, verts=[v for v in bm.verts if v not in old],
                        matrix=Matrix.Translation((0,y,0)) @ Matrix.Rotation(PI/2,4,'Z'))


def lettering(text, pos, width, height, face, mat):
    font = bpy.data.curves.new("Lettering", 'FONT')
    font.body = text
    font.align_x = font.align_y = 'CENTER'
    font.resolution_u = 3
    obj = bpy.data.objects.new("Legend", font)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.update()
    mesh = bpy.data.meshes.new_from_object(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()))
    scale = Matrix.Diagonal((width/obj.dimensions.x, height/obj.dimensions.y, 1, 1))
    mesh.transform(Matrix.Translation(pos) @ Matrix.Rotation(face,4,'Z') @ Matrix.Rotation(PI/2,4,'X') @ scale)
    groups[mat].from_mesh(mesh)
    bpy.data.objects.remove(obj, do_unlink=True)


with tempfile.TemporaryDirectory() as work:
    raw = Path(work)/"hood.glb"
    report = json.loads(subprocess.check_output(["bob","eval","--full","--out",raw,TOOLS/"school_bus.pipe"]))
    assert report["parts"]["Hood"]["watertight"]
    bpy.ops.import_scene.gltf(filepath=str(raw))
    hood = bpy.data.objects["Hood"]
    assert abs(hood.dimensions.y - 1.94) < .001
    hood.data.transform(Matrix.Translation((0,3.876,1.304)) @ Matrix.Rotation(-.112,4,'X') @ hood.matrix_world)
    groups[yellow].from_mesh(hood.data)
    bpy.data.objects.remove(hood, do_unlink=True)

# Frame, skirt panels either side of the wheel openings and crown with rolled shoulders.
box(black, (0,-.02,.64), (1.66,9.52,.38), .065)
box(yellow, (0,-.94,1.421), (2.43,7.88,.647), .065)
for lo, hi in [(-4.84,-3.22),(-1.98,2.96)]:
    box(yellow, (0,(lo+hi)/2,.81), (2.4,hi-lo,.598), .042)
box(glass, (0,-.94,2.188), (2.362,7.828,.931), .063)
box(yellow, (0,-.94,2.754), (2.436,7.88,.293), .075)
arch(yellow,-.94,1.03,2.202,2.14,7.828,start=.986,end=PI-.986)
box(yellow,(0,-.94,2.936),(2.085,7.82,.169),.068)
for side in [-1, 1]:
    wheel(side,-2.60)
    wheel(side,3.66)
    for y in [-2.6,3.66]:
        box(tire,(side*1.026,y-.63,.364),(.361,.041,.44))
    # Double-hung passenger windows and overlapping black rub rails.
    for i in range(10):
        y = -4.82 + .77*i
        box(yellow,(side*1.181,y,2.19),(.063,.082,.898))
        if i < 9:
            box(black,(side*1.185,y+.385,2.245),(.039,.702,.037))
            box(steel,(side*1.205,y+.385,2.25),(.006,.675,.009))
    for h in [1.168,1.622,1.753,2.619]:
        box(black,(side*1.212,-.947,h),(.039,7.797,.061),.009)
    for y in [-4.62,-1.69,1.58]:
        box(amber,(side*1.207,y,.7),(.03,.143,.055),.011)
    box(yellow,(side*1.151,2.897,2.181),(.137,.205,.937),.031)
    box(black,(side*1.283,2.936,2.527),(.36,.036,.039))
    box(black,(side*1.42,2.936,2.251),(.099,.156,.581),.046)
    box(steel,(side*1.42,2.854,2.258),(.073,.013,.489))
    box(yellow,(side*.918,4.479,.94),(.485,.635,.467),.106)
    box(black,(side*.91,4.79,.991),(.459,.089,.256),.042)
    box(white,(side*.879,4.841,1.01),(.294,.038,.153),.016)
    box(amber,(side*1.078,4.837,1.01),(.081,.042,.151),.014)

# Folding glazed entry at the curb and folded stop paddle at the driver's side.
for y in [2.293,2.683]:
    box(black,(1.227,y,1.546),(.074,.388,2.165),.018)
    for z in [1.054,2.075]:
        box(glass,(1.266,y,z),(.014,.307,.912))
box(steel,(1.214,2.488,.453),(.157,.829,.056))
box(black,(-1.236,1.901,1.618),(.078,.103,.515))
disc(white,(-1.279,1.6,1.623),.307,.043,'X',8)
disc(red,(-1.305,1.6,1.623),.282,.022,'X',8)
lettering("STOP",(-1.3175,1.6,1.623),.433,.135,-PI/2,white)

# Split windscreen, cooling grille, bumpers and rear emergency exit.
box(black,(0,2.981,2.181),(.046,.039,.885))
for side in [-1,1]:
    # Separate blade, arm and spindle on each half of the windscreen.
    disc(black, (side*.874,2.994,1.8), .046, .069, segments=8)
    box(black, (side*.676,3.027,1.92), (.498,.021,.029), tilt=side*.54)
    box(black, (side*.559,3.041,2.032), (.851,.022,.035), tilt=side*.091)
    for i in range(5):
        box(black, (side*.739,3.218+i*.061,1.427), (.022,.028,.185))
box(steel,(0,4.839,1.018),(1.19,.084,.813),.039)
box(black,(0,4.882,1.016),(1.081,.027,.701),.012)
for i in range(9):
    box(steel,(0,4.9,.716+i*.075),(1.042,.016,.018))
box(black,(0,-4.891,1.737),(1.052,.049,1.868),.024)
box(yellow,(0,-4.921,1.739),(.974,.024,1.771))
for z, h in [(1.31,.562),(2.162,.795)]:
    box(glass,(0,-4.94,z),(.862,.024,h))
box(black,(.345,-4.945,1.671),(.159,.033,.039))
for side in [-1,1]:
    for z, mat in [(1.534,amber),(1.292,red),(1.05,white),(.828,red)]:
        disc(black,(side*.924,-4.891,z),.095,.055)
        disc(mat,(side*.924,-4.925,z),.078,.031)
for end, y in [(-1,-4.865),(1,2.985)]:
    box(black,(0,end*4.876,.546),(2.445,.238,.309),.069)
    box(yellow,(0,y,2.86),(2.324,.102,.434),.049)
    lettering("SCHOOL BUS",(0,y+end*.0525,2.866),1.268,.189,PI if end==1 else 0,black)
    for side in [-1,1]:
        box(black,(side*.91,y+end*.052,2.861),(.472,.075,.279),.036)
        for x, mat in [(.804,amber),(1.016,red)]:
            disc(mat,(side*x,y+end*.104,2.861),.091,.045)
    for x in [-.29,0,.29]:
        box(amber if end==1 else red,(x,y,3.198),(.109,.077,.055),.016,segments=1)

for mat, bm in groups.items():
    mesh = bpy.data.meshes.new(mat.name)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    obj = bpy.data.objects.new(mat.name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(island_margin=.001)
bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.export_scene.gltf(filepath=str(TOOLS.parent/"vehicles/school_bus.glb"),
                          export_format='GLB', export_normals=True, export_texcoords=True)
