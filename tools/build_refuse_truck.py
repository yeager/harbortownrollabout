"""Build the procedural truck study and apply its intake and enamel to the assembled GLB.

Other procedural parts lack later cab revisions. Keep the tracked truck as input.
TRUCK_PORTRAIT renders the study, so use Godot for assembled model checks.
"""
from array import array
import math
import random
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

project = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(project / "tools"))
import build_vehicles as v

v.clear_scene()
root = bpy.data.objects.new("Harbor sanitation", None)
bpy.context.collection.objects.link(root)
green = v.material("Leaf green enamel", (.026, .321, .087), .24, .38)
reverse_glass = v.material("Reverse lamp clear lens", (.70,.74,.72), .23, .17)
amber = v.material("Amber lens", (1, .35, .015), .12, .25, .3)

def box(name, pos, dims, finish, radius=.035):
    return v.cube(name, pos, dims, finish, min(radius,.40*min(dims)), root)

def ram(name, start, end, radius, finish):
    axis = Vector(end) - Vector(start)
    rod = v.cylinder(name, (Vector(end) + Vector(start))/2, radius, axis.length, finish, False, 16, root)
    rod.rotation_euler = axis.to_track_quat('Z', 'Y').to_euler()

def hydraulic_hose(name, points):
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.resolution_u = 8
    curve.bevel_depth = .017
    curve.bevel_resolution = 2
    curve.use_fill_caps = True
    curve.materials.append(v.RUBBER)
    path = curve.splines.new("BEZIER")
    path.bezier_points.add(len(points)-1)
    for point, position in zip(path.bezier_points, points):
        point.co = position
        point.handle_left_type = "AUTO"
        point.handle_right_type = "AUTO"
    hose = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(hose)
    hose.parent = root
    bpy.ops.object.select_all(action="DESELECT")
    hose.select_set(True)
    bpy.context.view_layer.objects.active = hose
    bpy.ops.object.convert(target="MESH")
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.018)
    bpy.ops.object.mode_set(mode="OBJECT")


def wheel_surface(name, side, y, profile, finish):
    segments = 64
    vertices = []
    for offset, radius in profile:
        for step in range(segments):
            angle = math.tau * step / segments
            vertices.append((side * offset, radius * math.cos(angle), radius * math.sin(angle)))
    faces = []
    for ring in range(len(profile)):
        following = (ring + 1) % len(profile)
        for step in range(segments):
            neighbor = (step + 1) % segments
            face = (ring * segments + step, ring * segments + neighbor,
                    following * segments + neighbor, following * segments + step)
            faces.append(face if side > 0 else face[::-1])
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    mesh.materials.append(finish)
    for polygon in mesh.polygons:
        polygon.use_smooth = True
    wheel = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(wheel)
    wheel.parent = root
    wheel.location = (side, y, .55)


def wheel_arch(name, side, axle_y, profile, finish):
    sections = 24
    vertices = []
    for step in range(sections + 1):
        angle = math.radians(-78 + 156 * step / sections)
        for x, radius in profile:
            vertices.append((side*x, axle_y + radius*math.sin(angle),
                             .55 + radius*math.cos(angle)))
    width = len(profile)
    faces = [tuple(reversed(range(width)))]
    for section in range(sections):
        for corner in range(width):
            neighbor = (corner + 1) % width
            first = section * width
            faces.append((first + corner, first + neighbor,
                          first + width + neighbor, first + width + corner))
    faces.append(tuple(range(sections * width, len(vertices))))
    if side < 0:
        faces = [face[::-1] for face in faces]
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    mesh.materials.append(finish)
    for face in mesh.polygons[1:-1]:
        face.use_smooth = True
    guard = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(guard)
    guard.parent = root


def rear_mudguard(side, axle_y):
    profile = [(.77,.608),(.79,.632),(1.219,.632),(1.249,.611),
               (1.249,.586),(1.221,.603),(.79,.603),(.77,.588)]
    wheel_arch("Rear mudguard", side, axle_y, profile, v.DARK)
    for end in (-1, 1):
        ram("Mudguard support",(side*.77,axle_y+end*.39,.98),
            (side*1.18,axle_y+end*.39,1.018),.022,v.DARK)
    box("Mud flap carrier",(side*1.004,axle_y+.621,.654),(.471,.082,.076),v.DARK,.012)
    box("Rear rubber mud flap",(side*1.004,axle_y+.632,.483),(.446,.039,.339),v.RUBBER,.014)
    box("Mud flap retaining strip",(side*1.004,axle_y+.656,.625),(.436,.017,.045),v.METAL,.007)
    for x in (.83,1.004,1.178):
        rivet = v.cylinder("Mud flap fastener",(side*x,axle_y+.669,.625),
                           .009,.010,v.DARK,False,12,root)
        rivet.rotation_euler.x = math.pi/2


def roof_beacon(side):
    x, y = side*.82, -2.74
    box("Beacon mounting pad",(x,y,3.151),(.22,.235,.035),v.RUBBER,.015)
    v.cylinder("Beacon socket",(x,y,3.179),.100,.052,v.DARK,False,32,root)
    segments = 64
    profile = [(3.199,.086),(3.214,.089),(3.306,.081),
               (3.322,.071),(3.329,.053),(3.332,.020)]
    vertices = []
    for z, radius in profile:
        for step in range(segments):
            angle = step * math.tau / segments
            rib_radius = radius - (.002 if step % 2 else 0)
            vertices.append((x + rib_radius*math.cos(angle),
                             y + rib_radius*math.sin(angle), z))
    faces = [tuple(reversed(range(segments)))]
    for ring in range(len(profile) - 1):
        for step in range(segments):
            neighbor = (step + 1) % segments
            faces.append((ring*segments + step, ring*segments + neighbor,
                          (ring+1)*segments + neighbor, (ring+1)*segments + step))
    faces.append(tuple(range(len(vertices) - segments, len(vertices))))
    mesh = bpy.data.meshes.new("Fluted beacon lens")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    mesh.materials.append(amber)
    lens = bpy.data.objects.new("Roof beacon lens", mesh)
    bpy.context.collection.objects.link(lens)
    lens.parent = root


tire_profile = [
    (-.195,.350),(-.195,.454),(-.182,.503),(-.162,.537),(-.132,.550),
    (-.087,.550),(-.084,.537),(-.069,.537),(-.066,.550),
    (-.012,.550),(-.009,.537),(.009,.537),(.012,.550),
    (.066,.550),(.069,.537),(.084,.537),(.087,.550),
    (.132,.550),(.162,.537),(.182,.503),(.195,.454),(.195,.350),
]
rim_profile = [
    (.161,.348),(.175,.361),(.200,.361),(.212,.349),(.210,.331),
    (.175,.300),(.170,.249),(.204,.196),(.212,.138),(.161,.138),
]

box("Ladder chassis", (0,0,.82), (1.60,7.4,.32), v.DARK)
cab = box("Cab shell", (0,-2.90,2.04), (2.34,1.98,2.20), green,.17)
for side in (-1,1):
    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.657, depth=.85,
        location=(side*.995,-2.94,.55), rotation=(0,math.pi/2,0))
    cutter = bpy.context.object
    cut = cab.modifiers.new("Steering clearance", "BOOLEAN")
    cut.object = cutter
    cut.operation = "DIFFERENCE"
    bpy.context.view_layer.objects.active = cab
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(cutter, do_unlink=True)
    wheel_arch("Front wheel arch trim", side, -2.94,
        [(1.08,.695),(1.182,.695),(1.245,.679),(1.245,.646),
         (1.182,.634),(1.08,.634)], v.DARK)
def open_cab_panel(panel, location, dimensions, tilt=0):
    opening = box("Cab opening cutter", location, dimensions, v.DARK, .035)
    opening.rotation_euler.x = tilt
    modifier = panel.modifiers.new("Glazed opening", "BOOLEAN")
    modifier.object = opening
    bpy.context.view_layer.objects.active = panel
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(opening, do_unlink=True)


# Join the lower passenger compartment to the glazed openings while retaining the outer skin.
open_cab_panel(cab, (0,-3.022,2.127), (1.90,1.455,1.238))
open_cab_panel(cab, (0,-3.15,2.57), (2.00,1.75,.83), -.09)
# Side openings meet the cabin cavity while leaving the corner pillars solid.
for side in (-1,1):
    open_cab_panel(cab, (side*1.07,-2.94,2.58), (.40,1.48,.78))
box("Cab dashboard", (0,-3.59,2.12), (1.94,.37,.12), v.DARK,.035)
box("Driver seat back", (.55,-2.70,2.34), (.39,.13,.65), v.DARK,.045)
gasket = box("Windshield gasket",(0,-3.862,2.57),(2.116,.123,.946),v.RUBBER,.088)
gasket.rotation_euler.x = -.09
open_cab_panel(gasket, (0,-3.862,2.57), (2.00,.30,.83), -.09)
cab_glass = v.material("Transparent cab glass", (.18,.28,.33), .0,.26)
cab_glass.surface_render_method = "BLENDED"
next(node for node in cab_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .33
glass = box("Panoramic windshield",(0,-3.87,2.57),(2.05,.035,.88),cab_glass,.016)
glass.rotation_euler.x = -.09
for pivot_x in (-.82,.14):
    pivot = v.cylinder("Windshield wiper spindle",(pivot_x,-3.961,2.141),
                       .036,.055,v.DARK,False,20,root)
    pivot.rotation_euler.x = math.pi/2
    elbow = (pivot_x+.30,-4.005,2.205)
    blade_center = (pivot_x+.415,-4.004,2.257)
    ram("Windshield wiper arm",(pivot_x,-3.995,2.141),elbow,.015,v.DARK)
    ram("Windshield wiper arm tip",elbow,blade_center,.009,v.DARK)
    ram("Windshield wiper blade",(pivot_x+.072,-3.986,2.225),
        (pivot_x+.758,-3.981,2.289),.014,v.RUBBER)
    ram("Windshield blade spine",(pivot_x+.108,-4.002,2.228),
        (pivot_x+.722,-3.997,2.286),.007,v.DARK)
box("Sun visor",(0,-3.92,3.06),(2.29,.24,.12),v.DARK)
box("Front bumper",(0,-3.90,.82),(2.34,.28,.37),v.DARK,.08)
# The lower corners clear the signal pods. The upper edge follows the windscreen.
outline = [(-.892,1.888),(.892,1.888),(.929,1.865),(.937,1.816),
           (.728,1.252),(.668,1.161),(.582,1.126),(-.582,1.126),
           (-.668,1.161),(-.728,1.252),(-.937,1.816),(-.929,1.865)]
def intake_ring(depth, scale):
    return [(x*scale, depth, 1.50+(z-1.50)*scale) for x,z in outline]

v.profile_loft("Grille recess", [intake_ring(-3.875,1.0),intake_ring(-3.921,1.0)],
               v.BLACK,root,unwrap=True)
# Sweep a rolled stainless channel around the opening with a recessed inner edge.
channel = [(-3.905,1.021),(-3.965,1.021),(-3.987,1.009),
           (-3.996,.985),(-3.985,.962),(-3.914,.948)]
v.profile_loft("Grille horizontal surround",
               [intake_ring(depth,scale) for depth,scale in channel],
               v.METAL,root,close_ends=False,unwrap=True)
for side in (-1,1):
    box("Grille louvre support",(side*.39,-3.934,1.50),(.034,.048,.722),v.DARK,.006)
# A shallow crease on the leading edge catches light above the dark air gap.
for row in range(5):
    height = 1.235 + row*.132
    width = .619 + row*.052
    blade = v.profile_loft("Radiator louvre", [
        [(u*width,depth+.019*u*u,height+dz) for depth,dz in
         [(-3.946,-.032),(-3.983,-.046),(-3.996,-.037),
          (-3.998,.006),(-3.985,.025),(-3.946,.042)]]
        for u in (-1,-.70,-.34,0,.34,.70,1)
    ], v.DARK,root,unwrap=True)
    for face in blade.data.polygons:
        face.use_smooth = False
v.mesh_from_rings("Compactor body", [
    (-1.78,1.20,1.22,3.25,3.5),(-1.59,1.24,1.18,3.37,3.58),
    (2.37,1.24,1.18,3.37,3.58),(2.65,1.18,1.23,3.26,3.46)],green,root)
box("Rear hopper floor",(0,2.97,1.12),(2.26,.96,.16),v.DARK)
wear_steel = v.material("Hopper wear steel", (.12,.15,.15), .68, .47)
box("Rear access panel seam",(0,2.666,2.38),(1.94,.047,1.94),v.DARK,.060)
box("Rear access panel",(0,2.688,2.38),(1.895,.052,1.888),green,.052)

# The sheet bends up into the hopper wall and rolls over the loading edge.
liner_profile = [
    (3.478,1.195), (3.478,1.220), (3.454,1.232), (3.411,1.235),
    (3.356,1.222), (2.947,1.221), (2.852,1.239), (2.795,1.277),
    (2.753,1.348), (2.744,1.441), (2.744,1.586), (2.729,1.607),
    (2.710,1.587), (2.712,1.433), (2.720,1.326), (2.779,1.232),
    (2.875,1.199),
]
v.profile_loft("Pressed hopper wear liner", [
    [(x,y,z + edge_rise) for y,z in liner_profile]
    for x,edge_rise in ((-.953,.008),(-.932,.009),(-.852,.004),(-.73,0),
                        (.73,0),(.852,.004),(.932,.009),(.953,.008))
], wear_steel, root, unwrap=True)

# The graphics travel with the sheet. Use an embedded texture for long
# scratches so they don't add raised geometry to the loading path.
size = 256
rng = random.Random(273)
pixels = array('f')
scratch = [(rng.uniform(.08,.70),rng.uniform(.08,.68),rng.uniform(.07,.38),
            rng.uniform(-.041,.042),rng.uniform(.7,1.9)) for _ in range(40)]
for row in range(size):
    y = (row+.5)/size
    streaks = [(u+slope*(y-start),width) for u,start,length,slope,width in scratch
               if start <= y <= start+length]
    for col in range(size):
        x = (col+.5)/size
        polish = math.exp(-((x-.37)/.24)**4)
        wear = max((max(0,1-abs(x-center)*size/width) for center,width in streaks),default=0)
        steel_value = .225 + .078*polish + .018*math.sin(72*x+2*y) + .086*wear
        steel_value += rng.uniform(-.013,.013)
        pixels.extend((steel_value*.92,steel_value,steel_value*1.03,1))
image = bpy.data.images.new("Hopper directional wear",width=size,height=size,alpha=False)
image.pixels.foreach_set(pixels)
image.pack()
shader = next(node for node in wear_steel.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
grain = wear_steel.node_tree.nodes.new("ShaderNodeTexImage")
grain.image = image
wear_steel.node_tree.links.new(grain.outputs["Color"],shader.inputs["Base Color"])

for side in (-1,1):
    latch_x = side * .768
    box("Hopper service latch base", (latch_x,2.733,2.54), (.128,.048,.244), v.DARK,.013)
    for z in (2.461, 2.619):
        ram("Hopper service latch fastener", (latch_x,2.750,z),
            (latch_x,2.764,z), .014, v.METAL)
    ram("Hopper service latch pivot", (latch_x-.043,2.777,2.58),
        (latch_x+.043,2.777,2.58), .028, v.METAL)
    lever = box("Hopper service latch lever", (latch_x,2.806,2.528),
                (.049,.060,.173), v.METAL,.012)
    lever.rotation_euler.x = .18
    for y in (2.954,3.37):
        v.cylinder("Hopper floor rivet",(side*.868,y,1.230),
                   .013,.009,v.METAL,False,12,root)
    for y,z in ((2.790,1.292),(2.749,1.543)):
        rivet = v.cylinder("Hopper panel rivet",(side*.818,y,z),
                           .013,.009,v.METAL,False,12,root)
        rivet.rotation_euler.x = math.pi/2
lift_pivot = bpy.data.objects.new("LoadingCombPivot", None)
bpy.context.collection.objects.link(lift_pivot)
lift_pivot.parent = root
lift_pivot.location = (0,3.04,2.10)
bpy.context.view_layer.update()
for side in (-1,1):
    box("Lift hinge housing",(side*.92,3.04,2.10),(.145,.20,.225),green,.023)
    v.cylinder("Lift pivot thrust washer", (side*.836,3.04,2.10),
               .076,.031,v.DARK,True,24,root)
    v.cylinder("Lift pivot pin head", (side*.813,3.04,2.10),
               .055,.028,v.METAL,True,12,root)
    arm = box("Loading comb lift arm",(side*.92,3.30,1.63),(.085,.10,1.08),v.DARK,.022)
    arm.rotation_euler.x = math.radians(29)
    v.attach(arm,lift_pivot)
    # A shallow stamped rib reinforces the working face without widening the arm.
    bpy.context.view_layer.update()
    reinforcement_rings = [
        [arm.matrix_world @ Vector((x,y,z)) for x,y in (
            (-half_width,.046),(half_width,.046),(half_width*.82,.053+rise),
            (-half_width*.82,.053+rise),
        )]
        for z,half_width,rise in (
            (-.423,.014,.002),(-.389,.030,.009),(-.32,.031,.013),
            (.30,.029,.013),(.372,.026,.008),(.410,.014,.002),
        )
    ]
    reinforcement = v.profile_loft("Loading comb arm pressed rib",reinforcement_rings,
                                   v.METAL,root,unwrap=True)
    bpy.context.view_layer.update()
    v.attach(reinforcement,lift_pivot)


carrier = box("Loading comb carrier",(0,3.54,1.177),(1.84,.16,.125),v.DARK,.017)
rail = box("Loading comb mounting rail",(0,3.623,1.144),(1.74,.053,.129),v.METAL,.012)
v.attach(carrier,lift_pivot)
v.attach(rail,lift_pivot)
# The bolt row fastens the lower flange clear of the bin's engagement teeth.
for x in (-.77, -.51, -.25, .25, .51, .77):
    for label, y, radius, depth, sides, finish in (
            ("Comb mounting washer",3.654,.027,.012,20,v.DARK),
            ("Comb mounting bolt",3.666,.018,.016,6,v.METAL)):
        fastener = v.cylinder(label,(x,y,1.112),radius,depth,finish,False,sides,root)
        fastener.rotation_euler.x = math.pi / 2
        v.attach(fastener,lift_pivot)
for tooth in range(16):
    x = (tooth - 7.5) * .105
    tine = box("Loading comb tooth",(x,3.657,1.226),(.065,.115,.091),v.METAL,.012)
    tine.rotation_euler.x = math.radians(17)
    v.attach(tine,lift_pivot)
for side in (-1,1):
    bracket = box("Loading comb end bracket",(side*.913,3.548,1.168),(.092,.206,.172),green,.017)
    pin = v.cylinder("Loading comb bracket pin",(side*.968,3.561,1.16),
                     .041,.025,v.METAL,True,20,root)
    v.attach(bracket,lift_pivot)
    v.attach(pin,lift_pivot)
side_reflector = v.material("Passive amber side reflector", (.95,.28,.012), .36, .16)
side_reflector_prism = v.material("Amber reflector prism highlights", (1,.42,.028), .45, .18)
for side in (-1,1):
    door_gasket = box("Door window gasket",(side*1.173,-2.94,2.58),(.030,1.588,.880),v.RUBBER,.040)
    open_cab_panel(door_gasket, (side*1.173,-2.94,2.58), (.25,1.48,.78))
    box("Door window",(side*1.155,-2.94,2.58),(.025,1.55,.84),cab_glass,.012)
    door_outline = [(-3.71,2.77),(-3.64,3.047),(-2.22,3.047),
                    (-2.10,2.94),(-2.10,1.322),(-2.19,1.271),
                    (-3.58,1.271),(-3.71,1.333),(-3.71,2.77)]
    for start, end in zip(door_outline,door_outline[1:]):
        ram("Cab door shut line",(side*1.171,*start),(side*1.171,*end),.006,v.DARK)
    box("Mirror mounting foot",(side*1.17,-3.49,2.66),(.075,.145,.116),v.RUBBER,.016)
    ram("Mirror arm",(side*1.18,-3.49,2.66),(side*1.43,-3.53,2.62),.034,v.DARK)
    ram("Mirror carrier",(side*1.43,-3.53,2.66),(side*1.43,-3.53,2.31),.022,v.DARK)
    for label, height, depth, size in (
            ("Main",2.60,-3.50,.258),("Wide angle",2.382,-3.483,.136)):
        box(label+" mirror shell",(side*1.43,depth,height),(.175,.114,size),v.BLACK,.025)
        box(label+" mirror glass",(side*1.43,depth+.057,height),
            (.144,.014,size-.032),v.METAL,.014)
    for height, step_x, width in ((.64,1.04,.38),(.91,1.10,.29)):
        box("Cab step",(side*step_x,-2.17,height),(width,.40,.087),v.METAL,.016)
        for stripe in (-.135,-.045,.045,.135):
            box("Step grip rib",(side*step_x,-2.17+stripe,height+.048),
                (width-.06,.029,.015),v.DARK,.005)
    for y in (-2.33,-2.01):
        box("Step support",(side*.96,y,.775),(.20,.052,.25),v.DARK,.008)
    for z in (1.26,1.78):
        ram("Cab grab rail mount",(side*1.16,-2.51,z),(side*1.208,-2.51,z),.018,v.DARK)
    ram("Cab grab rail",(side*1.208,-2.51,1.26),(side*1.208,-2.51,1.78),.019,v.METAL)
    box("Door handle recess",(side*1.176,-2.25,1.88),(.018,.203,.082),v.DARK,.012)
    box("Door pull",(side*1.196,-2.25,1.888),(.036,.153,.030),v.METAL,.009)
    box("Front lamp carrier",(side*.89,-3.958,1.052),(.468,.156,.202),green,.030)
    box("Front lamp bezel",(side*.89,-4.034,1.052),(.444,.038,.175),v.BLACK,.016)
    box("Headlight lens",(side*.815,-4.055,1.052),(.255,.024,.126),v.HEADLAMP,.012)
    box("Front amber indicator",(side*1.023,-4.055,1.052),(.110,.024,.126),amber,.009)
    roof_beacon(side)
    box("Reflective tape",(side*1.244,.33,1.43),(.018,4.22,.075),v.PAINT_YELLOW)
    for y in (1.91, 2.19):
        box("Side reflector mount", (side*1.245,y,1.62), (.026,.192,.069), v.DARK,.010)
        box("Side reflector lens", (side*1.261,y,1.62), (.015,.168,.051), side_reflector,.007)
        for flute in range(9):
            box("Side reflector prism", (side*1.269,y+(flute-4)*.016,1.62),
                (.004,.006,.035), side_reflector_prism,.0015)
    # The pressed side wall sweeps back into the loading lip at the bottom.
    v.profile_loft("Hopper cheek", [
        [(side * x,y,z) for x,y in (
            (.956,front+.035),(.976,front),(1.143,front),
            (1.175,front+.038),(1.175,rear-.048),(1.138,rear),
            (.981,rear),(.956,rear-.032))]
        for z,front,rear in (
            (1.090,2.74,3.46),(1.155,2.65,3.53),(1.32,2.58,3.56),
            (1.78,2.53,3.48),(2.24,2.49,3.31),(2.72,2.42,3.13),
            (3.15,2.37,2.98),(3.31,2.40,2.87))
    ],green,root)
    ram("Lift cylinder",(side*1.20,2.47,3.13),(side*1.20,3.01,2.03),.074,v.DARK)
    ram("Chrome piston",(side*1.20,3.01,2.03),(side*1.20,3.36,1.31),.042,v.METAL)
    box("Hydraulic distribution block", (side*1.193, 2.466, 3.209),
        (.107, .117, .143), v.DARK, .011)
    for offset in (-.031, .031):
        upper = (side*1.273, 2.466, 3.209+offset)
        lower = (side*1.302, 2.578+offset, 2.907+offset)
        ram("Hydraulic upper coupling", (side*1.238, upper[1], upper[2]),
            upper, .029, v.METAL)
        ram("Hydraulic cylinder coupling", (side*1.244, lower[1], lower[2]),
            lower, .027, v.METAL)
        hydraulic_hose("Tailgate hydraulic hose", [
            upper, (side*1.329, 2.470+offset, 3.207+offset),
            (side*1.372, 2.523+offset, 3.087+offset),
            (side*1.349, 2.586+offset, 2.943+offset), lower,
        ])
    footboard_x = side * .87
    for edge in (-1, 1):
        box("Footboard perimeter rail", (footboard_x+edge*.247,3.59,.67),
            (.036,.44,.105), v.METAL, .007)
        box("Footboard end rail", (footboard_x,3.59+edge*.202,.67),
            (.465,.035,.105), v.METAL, .007)
    # The serrated steel bar seats on the longitudinal webs without blocking drainage.
    tread_top = [(-.2325,.718)]
    for tooth in range(14):
        start = -.225 + tooth*.032
        tread_top.extend(((start,.713),(start+.011,.725),(start+.019,.725)))
    tread_top.append((.2325,.718))
    for offset in (-.145,-.052,.052,.145):
        y = 3.59+offset
        v.profile_loft("Footboard open-grid crossbar", [
            [(footboard_x+x,y-.0155,.6715),(footboard_x+x,y+.0155,.6715),
             (footboard_x+x,y+.0155,height),(footboard_x+x,y-.0155,height)]
            for x,height in tread_top
        ],v.METAL,root,unwrap=True)
    for offset in (-.116,0,.116):
        box("Footboard open-grid web", (footboard_x+offset,3.59,.692),
            (.020,.375,.058), v.METAL, .004)
    for x in (.69,1.05):
        ram("Footboard brace",(side*x,3.25,.78),(side*x,3.71,.625),.027,v.DARK)
    for z in (1.79,2.29):
        box("Rear grab handle mounting shoe",(side*1.168,3.32,z),
            (.038,.104,.145),green,.014)
        ram("Rear grab handle mount",(side*1.177,3.32,z),(side*1.30,3.38,z),.026,v.DARK)
        for offset in (-.051,.051):
            v.cylinder("Rear grab handle shoe bolt",(side*1.190,3.32,z+offset),
                       .013,.013,v.METAL,True,12,root)
    ram("Rear grab handle",(side*1.30,3.38,1.79),(side*1.30,3.38,2.29),.024,v.METAL)
    v.cylinder("Rear grab handle grip",(side*1.30,3.38,2.04),
               .030,.274,v.RUBBER,False,24,root)
    for z in (1.897,2.183):
        v.cylinder("Rear grab handle grip collar",(side*1.30,3.38,z),
                   .028,.019,v.DARK,False,24,root)
    light_x = side*1.12
    box("Rear lamp mounting plate",(light_x,3.531,1.423),(.183,.213,.441),green,.018)
    box("Rear lamp gasket",(light_x,3.650,1.423),(.168,.052,.411),v.RUBBER,.015)
    box("Rear indicator lens",(light_x,3.680,1.545),(.120,.026,.104),amber,.009)
    box("Tail lamp",(light_x,3.680,1.418),(.120,.026,.135),v.TAIL_LAMP,.009)
    box("Reversing lens",(light_x,3.680,1.304),(.120,.026,.064),reverse_glass,.007)
    for z in (1.234,1.612):
        screw = v.cylinder("Rear lamp retaining screw",(light_x,3.679,z),
                           .008,.012,v.METAL,False,12,root)
        screw.rotation_euler.x = math.pi/2
    for y in (-1.56,-.14):
        box("Sideguard chassis bracket",(side*.925,y,.822),(.29,.094,.073),v.DARK,.012)
        box("Sideguard upright",(side*1.056,y,.674),(.074,.073,.383),v.DARK,.011)
        for z in (.54,.78):
            v.cylinder("Sideguard mounting bolt",(side*1.152,y,z),
                       .012,.012,v.METAL,True,12,root)
    for z in (.54,.78):
        box("Sideguard rail",(side*1.097,-.83,z),(.098,1.98,.106),v.METAL,.017)
        for y in (-1.815,.155):
            box("Sideguard end cap",(side*1.096,y,z),(.102,.044,.109),v.DARK,.014)
    for y in (-1.46,-.24):
        box("Side marker housing",(side*1.151,y,.78),(.028,.113,.054),v.DARK,.007)
        box("Side marker lens",(side*1.169,y,.78),(.011,.087,.038),amber,.005)
    for axle_y in (.90,2.28):
        rear_mudguard(side, axle_y)
    for y in (-2.94,.90,2.28):
        wheel_surface("Performance tire",side,y,tire_profile,v.RUBBER)
        wheel_surface("Alloy wheel dish",side,y,rim_profile,v.METAL)
        v.cylinder("Wheel hub",(side*1.206,y,.55),.151,.081,v.DARK,True,32,root)
        v.cylinder("Wheel hub cover",(side*1.249,y,.55),.103,.020,v.METAL,True,32,root)
        for j in range(8):
            a = j * math.tau / 8
            bolt_y, bolt_z = y + .222*math.cos(a), .55 + .222*math.sin(a)
            v.cylinder("Wheel bolt washer",(side*1.193,bolt_y,bolt_z),.040,.026,v.DARK,True,16,root)
            v.cylinder("Wheel bolt",(side*1.214,bolt_y,bolt_z),.027,.033,v.METAL,True,6,root)
plate_white = v.material("Reflective plate enamel", (.86,.87,.80), .66, .10)
plate_blue = v.material("Swedish plate band", (.026,.11,.43), .65, .05)
plate_lens = v.material("Refuse plate lamp glass", (.64,.68,.65), .42, .12)
for outward, y, z in ((-1,-4.057,.825),(1,3.823,.825)):
    box("Registration plate bracket",(0,y-outward*.058,z),(.51,.128,.123),v.DARK,.019)
    box("Rear registration plate face" if outward > 0 else "Front registration plate face",(0,y+outward*.009,z),(.475,.016,.105),plate_white,.008)
    box("Registration plate country band",(outward*.209,y+outward*.019,z),
        (.047,.005,.091),plate_blue,.004)
    registration = v.text_obj("Registration characters","HBR 024",
        (outward*.156,y+outward*.022,z-.027),.079,v.BLACK,root=root,flat=True)
    registration.rotation_euler.z = math.pi if outward > 0 else 0
    country = v.text_obj("Registration country letter","S",
        (outward*.217,y+outward*.022,z-.031),.023,plate_white,root=root,flat=True)
    country.rotation_euler.z = registration.rotation_euler.z
for x in (-.154,.154):
    box("Rear plate lamp housing",(x,3.824,.895),(.084,.075,.038),v.DARK,.008)
    box("Rear plate lamp lens",(x,3.856,.882),(.064,.024,.012),plate_lens,.004)

# The rear-view camera sits above the hopper with the lens pitched toward the comb.
camera_finish = v.material("Rear camera satin polymer", (.035,.045,.047), .12,.50)
camera_glass = v.material("Rear camera coated optic", (.036,.085,.105), .35,.12)
box("Rear camera mounting plate",(0,2.721,3.221),(.231,.033,.143),v.DARK,.012)
for x in (-.078,.078):
    screw = v.cylinder("Rear camera mount screw",(x,2.741,3.243),.011,.010,v.METAL,
                       False,12,root)
    screw.rotation_euler.x = math.pi / 2
camera_angle = -.34
hood = box("Rear camera weather housing",(0,2.800,3.202),(.140,.143,.098),camera_finish,.018)
hood.rotation_euler.x = camera_angle
for name,y,z,radius,depth,finish in [
    ("Rear camera lens surround",2.871,3.177,.034,.016,v.DARK),
    ("Rear camera lens",2.881,3.173,.022,.011,camera_glass),
]:
    lens = v.cylinder(name,(0,y,z),radius,depth,finish,False,24,root)
    lens.rotation_euler.x = math.pi / 2 + camera_angle
visor = box("Rear camera visor",(0,2.856,3.234),(.124,.109,.016),camera_finish,.005)
visor.rotation_euler.x = camera_angle
box("Rear camera cable gland",(0,2.739,3.275),(.046,.032,.025),v.RUBBER,.007)

# Close to the rear grab handle, facing the worker on the curb side.
control_y = 3.25
box("Lift control housing", (1.188,control_y,2.16), (.15,.20,.37), v.DARK, .022)
box("Lift control face", (1.27,control_y,2.16), (.024,.176,.335), v.METAL, .009)
v.cylinder("Lift emergency-stop collar", (1.289,control_y,2.269),
           .049,.018,v.PAINT_YELLOW,True,24,root)
v.cylinder("Lift emergency-stop mushroom", (1.309,control_y,2.269),
           .037,.033,v.TAIL_LAMP,True,24,root)
for position, name in ((2.169,"Raise"), (2.089,"Lower")):
    v.cylinder("Lift " + name + " button", (1.291,control_y,position),
               .026,.019,v.BLACK,True,20,root)
    for angle in (-1,1):
        glyph = box("Lift direction symbol", (1.303,control_y+angle*.008,position),
                    (.004,.023,.005),v.PAINT_WHITE,.001)
        glyph.rotation_euler.x = angle * (-.68 if name == "Raise" else .68)
v.cylinder("Lift status lamp", (1.289,control_y,2.022), .012,.012,amber,True,16,root)
for offset in (-.105,.105):
    box("Lift control guard cheek", (1.271,control_y+offset,2.191),
        (.126,.024,.313), v.DARK, .008)
box("Lift control rain visor", (1.270,control_y,2.347),
    (.135,.235,.026), v.DARK, .009)
v.pipe("Lift control cable", [
    (1.176,3.257,1.987),(1.173,3.255,1.936),(1.167,3.204,1.903),
    (1.162,3.130,1.927),(1.158,3.085,1.963),
], .012, v.RUBBER, root)
# Both ends terminate inside the housing and loader panel.
bpy.data.objects["Lift control cable"].data.use_fill_caps = False

reflector_red = v.material("Passive red reflector", (.63,.022,.014), .34, .17)
reflector_prism = v.material("Reflector prism highlights", (.79,.053,.034), .45, .19)
for side in (-1,1):
    x = side*.651
    box("Rear reflector mounting base",(x,3.819,.849),(.196,.047,.072),v.DARK,.010)
    box("Rear reflector red lens",(x,3.845,.849),(.172,.022,.051),reflector_red,.007)
    for flute in range(11):
        box("Rear reflector lens prism",(x+(flute-5)*.014,3.857,.849),
            (.006,.004,.035),reflector_prism,.0015)
    for offset in (-.087,.087):
        screw = v.cylinder("Reflector retaining screw",(x+offset,3.844,.849),
                           .005,.006,v.METAL,False,12,root)
        screw.rotation_euler.x = math.pi/2

# Give the remaining custom meshes UVs for reuse with textured finishes.
unmapped = [part for part in root.children_recursive
            if part.type == "MESH" and not part.data.uv_layers]
if unmapped:
    bpy.ops.object.select_all(action="DESELECT")
    for part in unmapped:
        part.select_set(True)
    bpy.context.view_layer.objects.active = unmapped[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")

# Weld tiny Boolean seams and unwrap the newly exposed inner sheet metal.
import bmesh
cab_mesh = bmesh.new()
cab_mesh.from_mesh(cab.data)
bmesh.ops.remove_doubles(cab_mesh, verts=list(cab_mesh.verts), dist=.00005)
bmesh.ops.dissolve_degenerate(cab_mesh, edges=list(cab_mesh.edges), dist=.00005)
cab_mesh.to_mesh(cab.data)
cab_mesh.free()
v.unwrap_ambulance_cab_shell(cab)
# The assembled asset includes later cab work absent from the procedural base.
from refuse_front import apply_front
from tempfile import TemporaryDirectory
target = project / "vehicles/refuse_truck.glb"
with TemporaryDirectory() as directory:
    donor = Path(directory) / "intake.glb"
    v.export_vehicle(root, str(donor))
    target.write_bytes(apply_front(target.read_bytes(), donor.read_bytes()))
if os.getenv("TRUCK_PORTRAIT"):
    scene=bpy.context.scene
    scene.render.engine='BLENDER_WORKBENCH'
    scene.display.shading.color_type='MATERIAL'
    scene.display.shading.show_shadows=True
    scene.display.shading.show_cavity=True
    scene.render.film_transparent=True
    bpy.ops.object.camera_add(location=(8,-10,5.8))
    camera=bpy.context.object
    camera.rotation_euler=(Vector((0,0,1.65))-camera.location).to_track_quat('-Z','Y').to_euler()
    camera.data.type='ORTHO'
    camera.data.ortho_scale=11
    scene.camera=camera
    scene.render.resolution_x=768
    scene.render.resolution_y=384
    scene.render.resolution_percentage=100
    scene.render.filepath=os.environ['TRUCK_PORTRAIT']
    bpy.ops.render.render(write_still=True)
