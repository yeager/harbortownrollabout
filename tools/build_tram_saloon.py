"""Stockholm-inspired articulated tram saloon. Blender +Y faces the leading cab."""
import math
import random
import sys
from pathlib import Path

import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene, cube, cylinder, export_vehicle, material, SOURCE_DIR

clear_scene()
root = bpy.data.objects.new("Low-floor tram saloon", None)
bpy.context.collection.objects.link(root)
blue = material("Baltic blue enamel", (.015,.24,.49), .30,.28)
silver = material("Pearl grey enamel", (.63,.69,.72), .38,.31)
steel = material("Cast steel", (.115,.15,.16), .55,.43)
black = material("Rubber and underfloor panels", (.024,.032,.033), .12,.46)
frame = material("Window frit", (.010,.018,.022), .16,.25)
glass = material("Cool saloon glazing", (.072,.19,.23), .24,.16)
glass_bsdf = next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
glass_bsdf.inputs["Alpha"].default_value = .54
glass.diffuse_color = (.072,.19,.23,.54)
partition_glass = material("Smoked vestibule safety glass", (.10,.13,.12), .05,.21)
partition_glass.diffuse_color = (.10,.13,.12,.43)
next(node for node in partition_glass.node_tree.nodes
     if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .43
seat = material("Royal blue moquette", (.024,.055,.23), .01,.87)
cream = material("Warm ivory interior lining", (.88,.81,.65), .08,.53)
floor_mat = material("Slate nonslip lino", (.16,.18,.19), .03,.78)
shell = material("Seat shell", (.047,.065,.092), .06,.58)
seam = material("Lino seam", (.235,.265,.29), .12,.52)
light = material("Warm ceiling diffuser", (.97,.87,.68), .0,.45,1.5)
yellow = material("Grab rails", (.92,.58,.08), .25,.35)
loop_yellow = material("Moulded yellow seat grips", (.96,.63,.055), .02,.38)

def section(name, start, end, levels, mat, curved=False):
    # Each height has its own width. Aligning seams keeps the flanks flush.
    verts = []
    for y in (start,end):
        for x,z in levels:
            verts.append((x,y,z))
    count = len(levels)
    faces = [tuple(range(count)), tuple(reversed(range(count,2*count)))]
    faces.extend((i,count+i,count+(i+1)%count,(i+1)%count) for i in range(count))
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    uv = mesh.uv_layers.new()
    x_min, x_max = min(x for x, _ in levels), max(x for x, _ in levels)
    z_min, z_max = min(z for _, z in levels), max(z for _, z in levels)
    perimeter = [0.0]
    for i, point in enumerate(levels):
        perimeter.append(perimeter[-1] + math.dist(point, levels[(i+1) % count]))
    for face in mesh.polygons:
        for loop_index in face.loop_indices:
            vertex_index = mesh.loops[loop_index].vertex_index
            x, y, z = verts[vertex_index]
            if face.index < 2:
                coordinates = ((x-x_min) / (x_max-x_min), (z-z_min) / (z_max-z_min))
            else:
                edge = face.index - 2
                arc_index = edge if vertex_index % count == edge else edge + 1
                coordinates = ((y-start) / (end-start), perimeter[arc_index] / perimeter[-1])
            uv.data[loop_index].uv = coordinates
    if curved:
        # Only blend the curved extrusion. The two end frames remain square.
        for poly in list(mesh.polygons)[2:]:
            poly.use_smooth=True
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root

def band(name, start, end, bottom, top, bottom_width, top_width, mat):
    section(name,start,end,[(-bottom_width,bottom),(bottom_width,bottom),(top_width,top),(-top_width,top)],mat)

def tube(name, a, b, radius, finish, parent=root):
    delta = Vector(b)-Vector(a)
    obj = cylinder(name,(Vector(a)+Vector(b))*.5,radius,delta.length,finish,False,12,parent)
    obj.rotation_euler = delta.to_track_quat("Z","Y").to_euler()

def build_seat_fabric():
    size = 512
    v, u = np.indices((size, size), dtype=np.float32)
    pixels = np.empty((size, size, 4), dtype=np.float32)
    weave = 1.0 + .045 * np.cos(u * math.tau / 4) + .032 * np.cos(v * math.tau / 4)
    pixels[:, :, :3] = weave[:, :, None] * (.024, .055, .23)
    pixels[:, :, 3] = 1.0
    motifs = (
        ((-8,-4), (0,8), (8,-4), (-8,-4)),
        ((-8,5), (0,-3), (8,6)),
        ((-7,-6), (7,6)),
        ((-7,1), (0,7), (7,1), (0,-6), (-7,1)),
    )
    yarn_colors = ((.095,.26,.38), (.15,.19,.38), (.16,.35,.37), (.29,.15,.23), (.35,.24,.14))
    rng = random.Random(461)
    for row in range(10):
        for col in range(9):
            x = 25 + col * 57 + rng.randint(-10, 10)
            y = 24 + row * 50 + rng.randint(-10, 10)
            local_u = u[y-12:y+13, x-12:x+13] - x
            local_v = v[y-12:y+13, x-12:x+13] - y
            motif = rng.choice(motifs)
            coverage = np.zeros_like(local_u)
            for (ax, ay), (bx, by) in zip(motif, motif[1:]):
                dx, dy = bx - ax, by - ay
                t = np.clip(((local_u-ax)*dx + (local_v-ay)*dy) / (dx*dx + dy*dy), 0, 1)
                distance = np.hypot(local_u-ax-t*dx, local_v-ay-t*dy)
                np.maximum(coverage, np.clip(1.9-distance, 0, 1), out=coverage)
            region = pixels[y-12:y+13, x-12:x+13, :3]
            yarn = np.multiply(weave[y-12:y+13, x-12:x+13, None], rng.choice(yarn_colors))
            region[:] += (yarn - region) * coverage[:, :, None]
    # Generated byte images store sRGB values, while the palette is linear.
    rgb = pixels[:, :, :3]
    rgb[:] = np.where(rgb <= .0031308, 12.92 * rgb, 1.055 * rgb ** (1 / 2.4) - .055)
    image = bpy.data.images.new("Stockholm moquette", width=size, height=size, alpha=False)
    image.pixels.foreach_set(pixels.ravel())
    image.pack()
    nodes = seat.node_tree.nodes
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    shader = next(node for node in nodes if node.type == "BSDF_PRINCIPLED")
    seat.node_tree.links.new(texture.outputs["Color"], shader.inputs["Base Color"])


def map_seat_fabric(obj):
    mesh = obj.data
    uv = mesh.uv_layers.active
    for polygon in mesh.polygons:
        axis = max(range(3), key=lambda index: abs(polygon.normal[index]))
        u_axis, v_axis = ((1, 2), (0, 2), (0, 1))[axis]
        for loop_index in polygon.loop_indices:
            vertex = mesh.vertices[mesh.loops[loop_index].vertex_index].co
            uv.data[loop_index].uv = (.5 + vertex[u_axis] / .55, .5 + vertex[v_axis] / .55)


build_seat_fabric()


def add_seat_grip(x, back_y, facing):
    # Put the loop on the aisle edge, with both ends seated in the back shell.
    side = math.copysign(1, x)
    grip_y = back_y-facing*.137
    vertices = []
    faces = []
    ring_segments, tube_segments = 24, 8
    for ring_index in range(ring_segments):
        angle = math.tau * ring_index / ring_segments
        center = Vector((x-side*.195+.052*math.cos(angle), grip_y,
                         1.33+.108*math.sin(angle)))
        outward = Vector((.108*math.cos(angle), 0, .052*math.sin(angle))).normalized()
        for tube_index in range(tube_segments):
            turn = math.tau * tube_index / tube_segments
            offset = outward * (.013*math.cos(turn)) + Vector((0,.013*math.sin(turn),0))
            vertices.append(center + offset)
    for i in range(ring_segments):
        for j in range(tube_segments):
            next_i, next_j = (i+1)%ring_segments, (j+1)%tube_segments
            faces.append((i*tube_segments+j, i*tube_segments+next_j,
                          next_i*tube_segments+next_j, next_i*tube_segments+j))
    mesh = bpy.data.meshes.new("Aisle seat grab loop")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    uv = mesh.uv_layers.new()
    for face in mesh.polygons:
        face.use_smooth = True
        i,j = divmod(face.index, tube_segments)
        for corner,(u,v) in zip(face.loop_indices, ((i,j),(i,j+1),(i+1,j+1),(i+1,j))):
            uv.data[corner].uv = (u/ring_segments,v/tube_segments)
    loop = bpy.data.objects.new("Aisle seat grab loop", mesh)
    bpy.context.collection.objects.link(loop)
    mesh.materials.append(loop_yellow)
    loop.parent = root
    for height in (1.275, 1.385):
        # Both sockets enter the shell and meet the inner arc of the grip.
        mount_x = x-side*.177
        tube("Grab loop mounting boss", (mount_x, grip_y, height),
             (mount_x, back_y-facing*.04, height), .024, shell)

def seat_at(x, y, facing, aisle_seat):
    cube("Seat pedestal",(x,y,.68),(.13,.17,.38),steel,.025,root)
    cube("Moulded seat base",(x,y,.885),(.40,.46,.10),shell,.042,root)
    cushion = cube("Moquette cushion",(x,y,.945),(.37,.42,.09),seat,.040,root)
    map_seat_fabric(cushion)
    back_y = y-facing*.205
    tilt = facing*math.radians(7)
    for name, shift, width, height, finish in [
        ("Curved seat shell", -.045, .414,.60,shell),
        ("Upholstered back", .014, .37,.53,seat)
    ]:
        back = cube(name,(x,back_y+facing*shift,1.19),(width,.08,height),finish,.037,root)
        back.rotation_euler.x = tilt
        if finish == seat:
            map_seat_fabric(back)
    for edge in (-1,1):
        # Small foam bolsters follow the contour of the reclining seat back.
        bolster = cube("Side bolster",(x+edge*.157,back_y+facing*.041,1.18),
                       (.059,.061,.45),seat,.027,root)
        bolster.rotation_euler.x = tilt
        map_seat_fabric(bolster)
    if aisle_seat:
        add_seat_grip(x, back_y, facing)

# The middle gap is the real sliding doorway. The floor continues through it.
cube("Vestibule floor", (0,0,.43), (2.33,4.42,.12), black,.03,root)
cube("Continuous non-slip aisle",(0,0,.49),(2.30,4.42,.038),floor_mat,.015,root)
for y in (-1.71,-.76,.40,1.49):
    cube("Lino panel seam",(0,y,.5096),(2.23,.012,.0024),seam,.0,root)
for end in (-1,1):
    # A recessed frame separates the sections while leaving a full-height central passage.
    for side in (-1,1):
        cube("Ivory gangway cheek",(side*.985,end*2.145,1.36),(.31,.09,1.72),cream,.036,root)
        cube("Gangway side seal",(side*.828,end*2.18,1.34),(.068,.08,1.69),black,.022,root)
    cube("Gangway lintel",(0,end*2.15,2.195),(1.86,.10,.085),black,.024,root)
    cube("Gangway threshold",(0,end*2.27,.48),(.93,.31,.043),floor_mat,.014,root)
# A shallow barrel roof rolls into the upper waist. The wall is drawn as
# an extrusion so it follows the doorway cut-outs and preserves the aisle.
roof_profile=[(-1.182,2.27),(1.182,2.27),(1.177,2.36),(1.167,2.45),
             (1.151,2.52),(1.126,2.575),(1.087,2.62),(1.036,2.65),
             (.964,2.673),(.79,2.690),(.48,2.700),(0,2.705)]
roof_profile += [(-x,z) for x,z in reversed(roof_profile[2:-1])]
section("Rolled aluminium roof and cant rail",-2.20,2.20,roof_profile,silver,True)
# The blue door portal rolls over the cant rail and stays fixed when the
# leaves slide back. Its profile is a paint layer on the same curved shell.
for side in [-1,1]:
    cap=[(side*(x+.004),z+.002) for x,z in roof_profile[1:11]]
    bottom=[(side*x,z) for x,z in reversed(roof_profile[1:11])]
    skin=cap+bottom
    section("Door portal crown",-.65,.39,skin if side>0 else list(reversed(skin)),blue,True)
    for edge in [-.683,.423]:
        cube("Recessed portal reveal",(side*1.194,edge,1.40),(.038,.052,1.79),frame,.017,root)
    cube("Recessed roof drip edge",(side*1.182,0,2.286),(.025,4.36,.026),frame,.011,root)
for start,end in [(-2.20,-.65),(.39,2.20)]:
    mid = (start+end)*.5
    for side in [-1,1]:
        # Tucked-under sill grows into the broad, nearly vertical glazing band.
        for name,levels,finish in [
            ("Graphite rub rail",[(1.056,.287),(1.077,.31),(1.104,.36),(1.138,.42),(1.162,.474)],black),
            ("Blue lower valance",[(1.162,.474),(1.177,.51),(1.189,.562),(1.195,.632),(1.196,.651)],blue),
            ("Pearl side pressing",[(1.196,.651),(1.201,.76),(1.204,.91),(1.200,1.06),(1.19,1.19)],silver)
        ]:
            perimeter=[(1.12 if levels[0][0]>1.12 else 1.02,levels[0][1]),*levels,
                       (1.12 if levels[0][0]>1.12 else 1.02,levels[-1][1])]
            signed=[(x*side,z) for x,z in perimeter]
            section(name,start,end,signed if side>0 else list(reversed(signed)),finish,True)
        cube("Seat plinth and wheel cover",(side*.855,mid,.536),(.53,end-start-.04,.10),floor_mat,.028,root)
        cube("Ivory window ledge",(side*1.09,mid,1.18),(.10,end-start,.066),cream,.024,root)
        cube("Ivory lower wall",(side*1.105,mid,.85),(.037,end-start,.67),cream,.015,root)
        pillar_centers = (start+.036, mid, end-.036)
        for post in pillar_centers:
            cube("Glazing pillar",(side*1.155,post,1.73),(.07,.073,1.09),frame,.012,root)
        for a,b in [(start,mid),(mid,end)]:
            cube("Passenger window",(side*1.16,(a+b)*.5,1.73),(.031,b-a-.05,1.01),glass,.014,root)
        # Each seal terminates against its neighboring pillars.
        for a,b in zip(pillar_centers, pillar_centers[1:]):
            for z in (1.205,2.245):
                cube("Bonded window seal",(side*1.158,(a+b)*.5,z),(.07,b-a-.074,.065),frame,.013,root)
        for row in (-1,1):
            for x in ([.88,.462] if side==1 else [-.86]):
                seat_at(x, mid+row*.36, 1 if mid>0 else -1, x != .88)

cube("Interior destination board",(0,2.13,2.145),(.90,.073,.16),black,.020,root)
cube("LED matrix surround",(0,2.09,2.145),(.84,.012,.126),frame,.002,root)
cube("Headliner",(0,0,2.256),(2.26,4.41,.036),cream,.014,root)
for side in (-1,1):
    x = side*.51
    cube("Ceiling lamp surround",(side*.74,0,2.22),(.22,4.31,.062),shell,.025,root)
    cube("Ceiling strip diffuser",(side*.74,0,2.186),(.14,4.19,.027),light,.013,root)
    tube("Overhead grab rail",(x,-2.08,2.07),(x,2.08,2.07),.023,yellow)
    for y in (-1.84,-.70,.48,1.82):
        tube("Ceiling bracket",(x,y,2.07),(x,y,2.25),.016,steel)
    for y in (-1.60,-1.12,.79,1.36):
        tube("Hanger strap",(x,y,2.07),(x,y,1.98),.012,black)
        a,b,c = (x,y,1.99),(x,y-.073,1.87),(x,y+.073,1.87)
        for start,end in [(a,b),(b,c),(c,a)]:
            tube("Triangular hand grip",start,end,.013,yellow)
    for y in (-.69,.44):
        tube("Entrance stanchion",(side*.84,y,.51),(side*.84,y,2.19),.023,yellow)
        tube("Stanchion bend",(side*.84,y,2.19),(side*.70,y,2.24),.023,yellow)

# The fixed screens sit behind the doorway, outside the path of the sliding leaves.
for side in (-1, 1):
    y = -.704 if side < 0 else .49
    cube("Vestibule screen plinth",(side*.887,y,.59),(.51,.095,.15),cream,.027,root)
    tube("Vestibule screen inner post",(side*.63,y,.61),(side*.63,y,1.56),.021,yellow)
    for x in (.65,1.117):
        cube("Screen edge gasket",(side*x,y,1.003),(.019,.032,.69),frame,.008,root)
    for z in (.666,1.34):
        cube("Screen horizontal gasket",(side*.884,y,z),(.47,.032,.019),frame,.008,root)
    cube("Vestibule safety glass",(side*.884,y,1.003),(.466,.016,.67),partition_glass,.003,root)

brake_rotor = material("Bogie machined brake steel",(.44,.49,.50),.73,.32)
brake_caliper = material("Bogie brake caliper enamel",(.29,.11,.050),.34,.40)
rolling_groups = []

def attach_rolling(part, axle):
    part.parent = axle
    part.location -= axle.location


def build_axle_drive(bogie, y, axle_height):
    """Fixed inboard drive and opposite bearing. The axle rotates through both."""
    side = 1 if y < 0 else -1
    inward = -1 if y > 0 else 1
    steel_x = side * .465
    cube("Traction gearbox casting", (steel_x, y + inward * .085, axle_height - .013),
         (.23, .365, .315), frame, .05, bogie)
    cube("Gearbox sump", (steel_x, y + inward * .035, axle_height - .168),
         (.206, .22, .046), black, .014, bogie)
    tube("Machined gearbox side flange", (side * .354, y, axle_height),
         (side * .322, y, axle_height), .107, steel, bogie)
    for angle in range(0, 360, 60):
        pitch = math.radians(angle)
        bolt_y = y + .09 * math.cos(pitch)
        bolt_z = axle_height + .09 * math.sin(pitch)
        tube("Gearbox cover fastener", (side * .325, bolt_y, bolt_z),
             (side * .311, bolt_y, bolt_z), .010, silver, bogie)
    motor_near = y + inward * .225
    motor_far = y + inward * .472
    tube("Traction motor barrel", (steel_x, motor_near, axle_height),
         (steel_x, motor_far, axle_height), .109, frame, bogie)
    for distance in (.25, .31, .37, .43):
        ring_y = y + inward * distance
        tube("Traction motor cooling ring", (steel_x, ring_y - .010, axle_height),
             (steel_x, ring_y + .010, axle_height), .116, steel, bogie)
    cube("Traction motor crossmember mount", (steel_x, y + inward * .56, .433),
         (.16, .184, .17), black, .017, bogie)
    tube("Opposite inboard bearing case", (-side * .57, y, axle_height),
         (-side * .445, y, axle_height), .111, steel, bogie)
    cube("Inboard bearing torque link", (-side * .49, y + inward * .31, .421),
         (.11, .638, .088), black, .026, bogie)


def build_bogie(half_spacing, wheel_radius=.27, axle_height=.29):
    bogie = bpy.data.objects.new("TramBogie", None)
    bpy.context.collection.objects.link(bogie)
    rolling_groups.append(bogie)
    cube("Bogie crossmember", (0, 0, .38), (1.59 if wheel_radius > .27 else 1.37, .65, .24), black, .055, bogie)
    for side in (-1, 1):
        cube("Bogie side frame", (side * .84, 0, .385), (.13, 2*half_spacing+.47, .207), black, .035, bogie)
        cube("Bogie suspension bolster", (side * .84, 0, .438), (.19, .58, .12), steel, .025, bogie)
    for y in (-half_spacing, half_spacing):
        if wheel_radius > .27:
            build_axle_drive(bogie, y, axle_height)
        axle = bpy.data.objects.new("TramWheelset", None)
        bpy.context.collection.objects.link(axle)
        axle.parent = bogie
        axle.location = (0,y,axle_height)
        rolling_groups.append(axle)
        attach_rolling(cylinder("Wheelset axle",(0,y,axle_height),.063,1.63,steel,True,20,bogie),axle)
        for side in (-1, 1):
            attach_rolling(cylinder("Steel wheel tread", (side * .72, y, axle_height), wheel_radius, .13, steel, True, 24, bogie),axle)
            attach_rolling(cylinder("Inner wheel flange", (side * .658, y, axle_height), wheel_radius + .016, .028, steel, True, 28, bogie),axle)
            attach_rolling(cylinder("Recessed wheel web", (side * .793, y, axle_height), .199, .027, black, True, 24, bogie),axle)
            cylinder("Axle bearing cover", (side * .867, y, axle_height), .119, .13, steel, True, 16, bogie)
            attach_rolling(cylinder("Axle brake disc", (side*.886,y,axle_height), .178,.030,brake_rotor,True,40,bogie),axle)
            attach_rolling(cylinder("Brake disc hub", (side*.916,y,axle_height), .102,.036,steel,True,24,bogie),axle)
            for bolt in range(6):
                angle = bolt*math.tau/6
                attach_rolling(cylinder("Brake hub bolt",
                    (side*.937,y+.077*math.cos(angle),axle_height+.077*math.sin(angle)),
                    .010,.010,black,True,6,bogie),axle)
            direction = 1 if y < 0 else -1
            cube("Brake caliper mounting lug",(side*.874,y+direction*.198,axle_height-.026),
                 (.135,.115,.082),black,.015,bogie)
            cube("Brake caliper bridge",(side*.919,y+direction*.156,axle_height-.047),
                 (.113,.099,.100),brake_caliper,.019,bogie)
            cylinder("Brake actuator cap",(side*.981,y+direction*.151,axle_height-.047),
                     .030,.023,steel,True,16,bogie)
            tube("Brake hose",(side*.914,y+direction*.187,axle_height-.009),
                 (side*.867,y+direction*.254,.371),.010,black,bogie)
            cylinder("Primary suspension rubber stack", (side * .84, y, .421), .073, .159, black, False, 16, bogie)
            for z in (.365, .416, .467):
                cylinder("Primary suspension steel plate", (side * .84, y, z), .078, .014, steel, False, 16, bogie)
    return bogie


# Batch each fixed or rotating group independently.
def batch_parts(parents):
    for parent in parents:
        for mat in (blue,silver,steel,black,frame,seat,yellow,loop_yellow,cream,floor_mat,shell,seam,light,brake_rotor,brake_caliper):
            bpy.ops.object.select_all(action="DESELECT")
            objects = [obj for obj in parent.children if obj.type == "MESH" and obj.data.materials[0] == mat]
            for obj in objects:
                obj.select_set(True)
            if objects:
                bpy.context.view_layer.objects.active = objects[0]
                bpy.ops.object.join()

if "--full-length-bogie" in sys.argv:
    output = Path(__file__).resolve().parents[1] / ".cache" / "tram-length-study"
    output.mkdir(parents=True, exist_ok=True)
    for part in root.children_recursive:
        bpy.data.objects.remove(part, do_unlink=True)
    bpy.data.objects.remove(root, do_unlink=True)
    # The rail head stands 27.5 mm above the placement reference in Godot.
    full_bogie = build_bogie(.925, .315, .3425)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(output / "TramFullLengthBogie.blend"))
    batch_parts(rolling_groups)
    export_vehicle(full_bogie, str(output / "tram_full_length_bogie.glb"))
    sys.exit(0)

build_bogie(.91).parent = root
compact_bogie = build_bogie(.65)

cube("Roof ventilation gasket", (0, 1.28, 2.648), (1.30, 1.09, .052), black, .025, root)
cube("Roof ventilation housing", (0, 1.28, 2.736), (1.37, 1.14, .19), steel, .057, root)
cube("Inset outlet grille", (0, 1.28, 2.832), (1.13, .86, .018), black, .006, root)
for row in range(9):
    cube("Roof outlet grille slat", (0, .90 + .095 * row, 2.845), (1.08, .044, .018), steel, .005, root)
for side in (-1, 1):
    cube("Recessed intake", (side * .686, 1.28, 2.733), (.016, .83, .095), black, .005, root)
    for row in range(5):
        cube("Intake grille divider", (side * .696, .95 + .165 * row, 2.733),
             (.016, .025, .086), steel, .004, root)
for x in (-.57, .57):
    for y in (.82, 1.74):
        cylinder("Roof panel fastener", (x, y, 2.832), .022, .012, silver, False, 12, root)
batch_parts([root,*rolling_groups])
export_vehicle(root,"tram_saloon.glb")
export_vehicle(compact_bogie,"tram_centre_bogie.glb")
# Keep both editable variants in one Blender source, with the spare beside the car.
compact_bogie.location.x = 4.0
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"TramSaloon.blend"))
