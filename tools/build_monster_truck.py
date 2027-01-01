"""Build the high-clearance monster pickup and its editable Blender source."""
from math import cos, sin, sqrt, tau
from pathlib import Path
import sys
import bpy
from mathutils import Matrix, Vector
from mathutils.geometry import interpolate_bezier

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_track_coupe import tube as path_tube

v.clear_scene()
root = bpy.data.objects.new("Monster truck", None)
bpy.context.collection.objects.link(root)
red = v.material("Candy apple red", (.46,.019,.012), .34,.32)
orange = v.material("Flame orange", (1,.28,.008), .12,.3)
gold = v.material("Flame gold", (1,.61,.025), .08,.32)
steel = v.material("Graphite tube frame", (.09,.105,.12), .7,.32)
glass = v.material("Smoked blue glass", (.045,.12,.19), .48,.14)
rubber = v.material("Soft mud tire", (.024,.026,.034), 0,.85)
lug = v.material("Chevron tread", (.047,.049,.058), 0,.8)
pigment = lug.node_tree.nodes.new("ShaderNodeVertexColor")
pigment.layer_name = "Tread wear"
# Keep the rubber base colour separate from its small per-vertex variation.
mix = lug.node_tree.nodes.new("ShaderNodeMix")
mix.data_type = "RGBA"
mix.blend_type = "MULTIPLY"
mix.inputs[0].default_value = 1.0
mix.inputs[6].default_value = (.085, .076, .071, 1)
lug.node_tree.links.new(pigment.outputs["Color"], mix.inputs[7])
lug.node_tree.links.new(mix.outputs[2], lug.node_tree.nodes["Principled BSDF"].inputs["Base Color"])


def colour_lug(mesh, index):
    # The central running band picks up grit. The recessed roots stay dark.
    wear = mesh.color_attributes.new(name="Tread wear", type="BYTE_COLOR", domain="POINT")
    dust = .92 + .08 * sin(index * 2.4)
    for vertex in mesh.vertices:
        station, edge = divmod(vertex.index, 6)
        exposure = (1, 1, .9, .52, .22)[station] * (0, .45, 1, 1, .45, 0)[edge] * dust
        wear.data[vertex.index].color = (.52 + .48 * exposure, .58 + .42 * exposure,
                                         .66 + .34 * exposure, 1)


def tube(name, a, b, r, mat):
    a,b = Vector(a),Vector(b)
    o=v.cylinder(name,(a+b)/2,r,(b-a).length,mat,False,16,root)
    o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return o


def join_rigid(parts):
    """Keep the first part's pivot and name for the runtime suspension rig."""
    bpy.ops.object.select_all(action='DESELECT')
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()


def shell(name, rings, mat):
    return v.mesh_from_rings(name,rings,mat,root)

EXHAUST = v.material("Brushed monster exhaust", (.39,.40,.41), .77,.31)

def open_header(name, points, radius):
    # The return ring leaves the end of the pipe visibly hollow.
    rings = []
    for index, point in enumerate(points):
        tangent = (points[min(index+1,len(points)-1)]-points[max(0,index-1)]).normalized()
        across = tangent.cross(Vector((0,1,0))).normalized()
        around = tangent.cross(across)
        rings.append([point+radius*(across*cos(tau*i/20)+around*sin(tau*i/20))
                      for i in range(20)])
    mouth = points[-1]
    direction = (mouth-points[-2]).normalized()
    outlet = rings[-1]
    for depth in (0,.032):
        rings.append([mouth+(vertex-mouth)*.73-depth*direction for vertex in outlet])
    return v.profile_loft(name,rings,EXHAUST,root,close_ends=False)

def pickup_section(y, width, bottom, shoulder, crown):
    # The front wings rise outboard of the hood, tapering into the door shoulders.
    wing = max(0, 1 - abs(y+1.9)/1.05) * .14
    distance = min(abs(y+1.69),abs(y-1.68))
    # Keep the inner chassis tunnel low while opening the outer wings over both axles.
    rise = .44 * sqrt(max(0,1-(distance/.91)**2))
    # Keep a continuous outer lip below the shoulder on both arches.
    rise = min(rise, shoulder - bottom - .27)
    contour = [(0,bottom),(.88,bottom+rise*.91),(.98,bottom+rise+.055),(1,bottom+rise+.13),
               (1,shoulder-.12),(.985,shoulder-.025),(.94,shoulder+.035+wing),
               (.85,crown+wing),(.76,crown+.015+wing*.55),(.65,crown-.025),
               (.38,crown+.018),(0,crown+.038)]
    cabin_cut = min(1.0, max(0.0, (y + 1.08) / .16), max(0.0, (.93 - y) / .16))
    if cabin_cut > 0:
        inner_floor = [(.85, crown), (.76, crown), (.74, 2.46), (.67, 2.44), (0, 2.44)]
        contour = contour[:7] + [(x + (target_x - x) * cabin_cut, z + (target_z - z) * cabin_cut)
                                 for (x, z), (target_x, target_z) in zip(contour[7:], inner_floor)]
    if y >= 1.0:
        contour = contour[:7] + [(.89,crown),(.83,crown),(.80,2.47),(.76,2.44),(0,2.44)]
    return [(width*x,y,z) for x,z in contour] + [(-width*x,y,z) for x,z in reversed(contour[1:-1])]

BODY_STATIONS = [
    (-2.72,.86,2.17,2.50,2.55),(-2.66,.95,2.14,2.57,2.63),
    (-2.48,1.035,2.12,2.66,2.72),(-2.20,1.075,2.11,2.71,2.76),
    (-1.90,1.09,2.10,2.74,2.79),(-1.55,1.09,2.09,2.75,2.81),
    (-1.05,1.09,2.09,2.75,2.83),(.85,1.09,2.08,2.76,2.82),
    (1.01,1.085,2.09,2.75,2.82),(2.38,1.035,2.14,2.68,2.73),(2.56,1.0,2.17,2.64,2.69)
]
body_rings = []
for low, high in zip(BODY_STATIONS, BODY_STATIONS[1:]):
    steps = max(1, round((high[0]-low[0])/.061))
    for step in range(steps):
        fraction = step/steps
        body_rings.append(tuple(a+(b-a)*fraction for a,b in zip(low,high)))
body_rings.append(BODY_STATIONS[-1])
v.mesh_from_rings("Pickup body",body_rings,red,root,bevel=0,section=pickup_section)
arch_liner = v.material("Textured wheelhouse liner", (.052,.048,.045), 0,.87)
for side in (-1,1):
    for axle in (-1.69,1.68):
        points = []
        liner_vertices = []
        for row in body_rings:
            if abs(row[0]-axle) <= .91:
                section = pickup_section(*row)
                edge = section[3]
                liner_vertices.extend((side*x,y,z-.014) for x,y,z in section[1:4])
                # Return the liner around the outer edge into the rolled arch lip.
                liner_vertices.append((side*(edge[0]+.012), edge[1], edge[2]-.005))
                points.append((side*(edge[0]+.006),edge[1],edge[2]+.012))
        border = path_tube("Rolled wheel arch lip",points,.028,red)
        border.parent = root
        bpy.ops.object.select_all(action="DESELECT")
        border.select_set(True)
        bpy.context.view_layer.objects.active = border
        bpy.ops.object.convert(target="MESH")
        faces = []
        for start in range(0,len(liner_vertices)-4,4):
            for band in range(3):
                corner = start + band
                face = (corner,corner+4,corner+5,corner+1)
                faces.append(face if side > 0 else face[::-1])
        liner_mesh = bpy.data.meshes.new("Wheelhouse liner surface")
        liner_mesh.from_pydata(liner_vertices,[],faces)
        liner_mesh.materials.append(arch_liner)
        liner = bpy.data.objects.new("Wheelhouse liner",liner_mesh)
        bpy.context.collection.objects.link(liner)
        liner.parent = root
    for cylinder in range(4):
        y = -.51+cylinder*.22
        points = interpolate_bezier(
            Vector((side*.62,y,2.073)),Vector((side*.82,y,1.84)),
            Vector((side*1.10,y+.12,1.64)),Vector((side*1.29,y+.26,1.73)),12)
        open_header("Hollow V8 exhaust header",points,.040)

# Nest the glass inside the roof at its upper edge and inside the body at the sill.
lower_front = [(-.98,-1.04,2.77),(.98,-1.04,2.77)]
upper_front = [(-.82,-.48,3.48),(.82,-.48,3.48)]
lower_rear = [(-.98,.94,2.77),(.98,.94,2.77)]
upper_rear = [(-.82,.52,3.48),(.82,.52,3.48)]
panes = bpy.data.meshes.new("Four flat cab panes")
panes.from_pydata(lower_front+upper_front+lower_rear+upper_rear,[],
                  [(0,1,3,2),(5,4,6,7),(4,0,2,6),(1,5,7,3)])
windows = bpy.data.objects.new("Cab glazing",panes)
bpy.context.collection.objects.link(windows)
windows.parent = root
next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .42
panes.materials.append(glass)
windscreen_seal = path_tube("Windscreen lower seal", [
    (-.963,-1.039,2.790),(-.78,-1.031,2.799),
    (0,-1.023,2.810),(.78,-1.031,2.799),(.963,-1.039,2.790),
], .021, rubber)
windscreen_seal.parent = root
v.cube("Cab dashboard",(0,-.60,2.91),(1.46,.28,.16),steel,.045,root)
v.cube("Seat cushion",(0,.07,2.74),(.55,.49,.12),rubber,.05,root)
v.cube("Seat back",(0,.30,2.93),(.53,.13,.46),rubber,.06,root)
v.cube("Head restraint",(0,.31,3.19),(.29,.12,.15),rubber,.04,root)
v.cube("Monster footboard",(0,-.38,2.468),(.56,.64,.064),steel,.012,root)
for side in [-1,1]:
    tube("Harness shoulder strap",(.13*side,.22,3.11),(.18*side,.21,2.78),.022,orange)
    tube("Rear cage brace",(side*.68,.64,2.84),(-side*.67,.39,3.45),.032,steel)
tube("Steering column",(0,-.56,2.91),(0,-.30,3.05),.038,steel)
bpy.ops.mesh.primitive_torus_add(major_segments=32,minor_segments=8,location=(0,-.30,3.05),
                                rotation=(1.12,0,0),major_radius=.15,minor_radius=.018)
wheel = bpy.context.object
wheel.name = "Steering wheel"
wheel.parent = root
wheel.data.materials.append(rubber)
for spoke in range(3):
    angle = tau*spoke/3
    tube("Wheel spoke",wheel.location,wheel.location+Vector((.14*cos(angle),.061*sin(angle),.126*sin(angle))),.011,steel)
roof_rings = []
for y,width,edge in [(-.56,.81,3.41),(-.46,.86,3.48),(-.21,.88,3.52),
                     (.18,.88,3.53),(.49,.86,3.49),(.60,.81,3.40)]:
    roof_rings.append([(-width,y,edge),(-width,y,edge+.039),(-width*.83,y,edge+.083),
                       (0,y,edge+.12),(width*.83,y,edge+.083),(width,y,edge+.039),
                       (width,y,edge),(0,y,edge-.012)])
v.profile_loft("Cab roof",roof_rings,red,root)
liner = v.material("Textured bed liner",(.047,.051,.055),.05,.82)
v.cube("Recessed bed floor",(0,1.73,2.45),(1.55,1.46,.034),liner,.012,root)
for rib in range(-4,5):
    v.cube("Pressed bed rib",(rib*.16,1.72,2.476),(.069,1.32,.025),liner,.011,root)
# Four floor-mounted tie-down eyes sit outside the raised load ribs.
for side in (-1,1):
    for y in (1.155,2.253):
        x = side*.716
        v.cube("Bed tie-down mounting plate",(x,y,2.473),
               (.093,.145,.019),steel,.008,root)
        for offset in (-.050,.050):
            v.cylinder("Bed tie-down plate bolt",(x,y+offset,2.486),
                       .009,.010,v.METAL,False,6,root)
        bpy.ops.mesh.primitive_torus_add(
            major_segments=32,minor_segments=12,location=(x,y,2.522),
            rotation=(0,tau/4,0),major_radius=.037,minor_radius=.008,
        )
        ring = bpy.context.object
        ring.name = "Bed cargo tie-down eye"
        ring.data.transform(Matrix.Diagonal((.94, 1.28, 1, 1)))
        ring.data.materials.append(v.METAL)
        for polygon in ring.data.polygons:
            polygon.use_smooth = True
        ring.parent = root
v.cube("Tailgate",(0,2.516,2.556),(1.83,.105,.30),red,.032,root)
v.cube("Tailgate handle gasket",(0,2.565,2.596),
       (.366,.020,.086),v.RUBBER,.008,root)
v.cube("Recessed tailgate handle pocket",(0,2.576,2.597),
       (.332,.012,.065),steel,.005,root)
for x in (-.118,.118):
    v.cube("Tailgate pull foot",(x,2.585,2.597),
           (.040,.023,.037),v.METAL,.008,root)
v.cube("Tailgate raised pull",(0,2.602,2.604),
       (.263,.018,.021),v.METAL,.008,root)
for side in (-1,1):
    x = side*.566
    v.cube("Tailgate lower hinge plate",(x,2.564,2.426),
           (.145,.028,.065),steel,.012,root)
    v.cylinder("Tailgate exposed hinge pin",(x,2.586,2.416),
               .014,.119,v.METAL,vertices=16,root=root)
    for offset in (-.048,.048):
        fastener = v.cylinder("Tailgate hinge fastener",(x+offset,2.581,2.445),
                             .008,.008,v.METAL,False,6,root)
        fastener.rotation_euler.x = tau/4
v.cube("Grille steel frame",(0,-2.726,2.4),(1.27,.106,.248),steel,.049,root)
v.cube("Recessed grille backing",(0,-2.779,2.4),(1.165,.021,.176),v.RUBBER,.009,root)
for i in range(13):
    v.cube("Recessed grille upright",((i-6)*.086,-2.793,2.391),
           (.013,.018,.145),steel,.004,root)
for i in range(9):
    x = (i-4)*.126
    tip = 2.306 if i in (0,8) else 2.360 + .007*(4-abs(i-4))
    v.profile_loft("Solid grille fang", [
        [(x-half_width,y,2.489),(x+half_width,y,2.489),
         (x+.004,y-.010,tip),(x-.004,y-.010,tip)]
        for y,half_width in [(-2.793,.046),(-2.823,.052),(-2.840,.044)]
    ],v.PAINT_WHITE,root)
reverse_glass = v.material("Reverse lamp monster frosted glass",(.67,.74,.77),.14,.25)
headlamp_glass = v.material("Monster truck headlamp glass",(.67,.74,.77),.15,.22)
for side in [-1,1]:
    x=side*.87
    for y in [-1.69,1.68]:
        tube("Suspension link",(x,y,1.03),(x,.22*y,1.75),.07,steel)
        lower = Vector((x,y,1.02))
        upper = Vector((x*.83,y*.69,2.18))
        piston = [tube("Shock absorber piston rod",lower,lower.lerp(upper,.43),.045,v.METAL)]
        tube("Shock absorber cylinder",lower.lerp(upper,.35),upper,.089,steel)
        for travel in (.28,.87):
            perch = lower.lerp(upper,travel)
            collar = (upper-lower).normalized() * .025
            piston.append(tube("Shock absorber spring perch",perch-collar,perch+collar,.152,v.METAL))
        join_rigid(piston)
        axis = (upper-lower).normalized()
        radial = axis.cross(Vector((0,1,0))).normalized()
        tangent = axis.cross(radial)
        coil = bpy.data.curves.new("Coil spring", "CURVE")
        coil.dimensions = "3D"
        coil.bevel_depth = .024
        coil.bevel_resolution = 2
        coil.use_fill_caps = True
        spline = coil.splines.new("POLY")
        spline.points.add(84)
        for i, point in enumerate(spline.points):
            t = i / 84
            phase = tau * 7 * t
            center = lower.lerp(upper, .30 + .55*t)
            point.co = (center + .13*(radial*cos(phase) + tangent*sin(phase))).to_4d()
        spring = bpy.data.objects.new("Suspension spring", coil)
        bpy.context.collection.objects.link(spring)
        spring.parent = root
        coil.materials.append(red)
        bpy.ops.object.select_all(action="DESELECT")
        spring.select_set(True)
        bpy.context.view_layer.objects.active = spring
        bpy.ops.object.convert(target="MESH")
    tube("Frame rail",(x,-2.23,1.98),(x,2.30,1.98),.10,steel)
    tube("Cab pillar",(side*1.0,-1,2.75),(side*.82,-.46,3.5),.056,red)
    tube("Cab pillar",(side*.98,.9,2.8),(side*.83,.55,3.49),.065,red)
    horn_rings = []
    for t in range(13):
        u = t/12
        center = Vector((side*(.63+.10*u),.34+.57*u*u,3.56+.52*u))
        axis = Vector((side*.10,1.14*u,.52)).normalized()
        across = axis.cross(Vector((0,1,0))).normalized()
        around = axis.cross(across)
        radius = .115*(1-u)**.8 + .004
        horn_rings.append([center + radius*(across*cos(tau*i/16)+around*sin(tau*i/16)) for i in range(16)])
    v.profile_loft("Swept roof horn",horn_rings,red,root)
    v.cube("Headlamp mounting gasket",(side*.758,-2.684,2.49),
           (.337,.091,.170),v.RUBBER,.031,root)
    v.cube("Headlamp steel surround",(side*.758,-2.725,2.49),
           (.302,.041,.143),steel,.018,root)
    v.cube("Headlight lens",(side*.758,-2.752,2.49),
           (.265,.040,.109),headlamp_glass,.017,root)
    v.cube("Front indicator housing",(side*.758,-2.695,2.335),
           (.230,.064,.071),steel,.018,root)
    v.cube("Front amber indicator",(side*.758,-2.733,2.335),
           (.202,.025,.048),orange,.012,root)
    lamp_x = side*.78
    v.cube("Tail lamp surround",(lamp_x,2.566,2.49),(.335,.068,.207),steel,.027,root)
    v.cube("Stop lamp lens",(lamp_x,2.606,2.526),(.29,.024,.078),v.TAIL_LAMP,.010,root)
    v.cube("Rear indicator lens",(lamp_x+side*.067,2.606,2.446),(.153,.024,.051),orange,.011,root)
    v.cube("Reversing lens",(lamp_x-side*.087,2.606,2.446),(.107,.024,.051),reverse_glass,.011,root)
    # Cubic segments share endpoints but retain sharp tips between tongues.
    start = Vector((-1.97,2.31))
    segments = [
        ((-1.82,2.35),(-1.72,2.58),(-1.38,2.65)),
        ((-1.65,2.40),(-1.25,2.48),(-.84,2.73)),
        ((-1.04,2.57),(-1.20,2.43),(-.94,2.48)),
        ((-.73,2.53),(-.48,2.67),(-.17,2.66)),
        ((-.56,2.58),(-.69,2.32),(-1.04,2.33)),
        ((-1.19,2.34),(-1.22,2.40),(-1.39,2.37)),
        ((-1.58,2.34),(-1.78,2.22),tuple(start)),
    ]
    outline = []
    cursor = start
    for handle1, handle2, tip in segments:
        end = Vector(tip)
        outline.extend(interpolate_bezier(cursor,Vector(handle1),Vector(handle2),end,10)[:-1])
        cursor = end
    for label, scale, depth, finish in [("Flame silhouette",1.0,1.0915,orange),("Flame core",.71,1.093,gold)]:
        mesh = bpy.data.meshes.new(label)
        points = [start + (point-start)*scale for point in outline]
        mesh.from_pydata([(side*depth, -.535 + (y + 1.97)*.60, 2.255 + (z - 2.31)*.29) for y,z in points],[],[tuple(range(len(points)))])
        decal = bpy.data.objects.new(label,mesh)
        bpy.context.collection.objects.link(decal)
        mesh.materials.append(finish)
        decal.parent = root
    door_gap = path_tube("Door shut line", [
        (side*1.092,-.923,2.733),
        (side*1.093,-.873,2.49),
        (side*1.094,-.753,2.235),
        (side*1.094,-.690,2.218),
        (side*1.094,.698,2.218),
        (side*1.094,.755,2.246),
        (side*1.094,.813,2.492),
        (side*1.092,.859,2.731),
    ], .008, steel)
    door_gap.parent = root
    v.cube("Door handle recess", (side*1.091,.64,2.658),
           (.022,.27,.078), rubber, .01, root)
    for mount in (.545,.735):
        v.cube("Door handle mount", (side*1.110,mount,2.658),
               (.037,.035,.038), steel, .008, root)
    v.cube("Door pull handle", (side*1.133,.64,2.658),
           (.03,.23,.033), v.METAL, .011, root)
    letters = v.text_obj("Door lettering","MONSTER",(side*1.0915,0,2.395),.30,gold,side=-side,root=root,flat=True)
    # Keep the decal above the flames on the flat door skin.
    letters.location.y = -.02 - side*max(vertex.co.x for vertex in letters.data.vertices)/2

for y in [-1.69,1.68]:
    axle = tube("Solid axle",(-1.56,y,1.04),(1.56,y,1.04),.14,steel)
    outward = -1 if y < 0 else 1
    housing_sections = [(-.186,.173,.156),(-.103,.243,.205),
                        (.071,.268,.225),(.153,.252,.210),(.189,.216,.182)]
    housing = v.profile_loft("Cast differential housing", [
        [(width*cos(tau*i/40),y+outward*depth,1.04+height*sin(tau*i/40))
         for i in range(40)]
        for depth,width,height in housing_sections
    ],steel,root)
    join_rigid([axle, housing])
    v.profile_loft("Differential inspection cover", [
        [(width*cos(tau*i/40),y+outward*depth,1.04+height*sin(tau*i/40))
         for i in range(40)]
        for depth,width,height in [(.182,.221,.188),(.197,.218,.185),(.221,.172,.143)]
    ],v.METAL,root)
    cover_bolts = []
    for i in range(10):
        a = tau*i/10
        bolt = v.cylinder("Differential cover bolt",
                          (.196*cos(a),y+outward*.207,1.04+.165*sin(a)),
                          .012,.015,steel,False,6,root,bevel_segments=1)
        bolt.rotation_euler.x = tau/4
        cover_bolts.append(bolt)
    # The fitted pickup hides these but retains the housing.
    join_rigid(cover_bolts)
    tube("Drive shaft",(0,y-outward*.17,1.09),(0,y*.13,1.68),.064,steel)
    for side in [-1,1]:
        x=side*1.48
        profile=[(-.48,.48),(-.48,.76),(-.39,.93),(-.27,1.0),(.27,1.0),(.39,.93),(.48,.76),(.48,.48)]
        rings=[[(x+w,y+r*cos(tau*i/48),1.04+r*sin(tau*i/48)) for i in range(48)] for w,r in profile]
        tire=v.profile_loft("All terrain tire",rings,rubber,root)
        parts=[tire]
        for i in range(22):
            for half in [-1,1]:
                sections = []
                for width, radius, sweep in [(.012,1.0,0),(.19,1.0,.09),(.28,.995,.15),(.39,.93,.21),(.455,.81,.24)]:
                    ring = []
                    for offset, height in [(-.070,-.014),(-.060,.034),(-.043,.050),(.043,.050),(.060,.034),(.070,-.014)]:
                        angle = tau*i/22 + sweep + offset
                        ring.append((x+half*width,y+(radius+height)*cos(angle),1.04+(radius+height)*sin(angle)))
                    sections.append(ring)
                block = v.profile_loft("Chevron shoulder lug",sections,lug,root)
                colour_lug(block.data, i)
                parts.append(block)
        bpy.ops.object.select_all(action='DESELECT')
        for o in parts: o.select_set(True)
        bpy.context.view_layer.objects.active=tire
        bpy.ops.object.join()
        v.cylinder("Wheel hub beadlock",(x+side*.44,y,1.04),.52,.115,red,root=root)
        v.cylinder("Wheel hub alloy",(x+side*.51,y,1.04),.40,.07,v.METAL,root=root)
        cap = v.cylinder("Wheel hub cap",(x+side*.56,y,1.04),.18,.08,steel,root=root)
        fasteners = []
        for i in range(16):
            angle = tau * i / 16
            position = (x + side*.505, y + .475*cos(angle), 1.04 + .475*sin(angle))
            fasteners.append(v.cylinder("Wheel bolt beadlock",position,.018,.024,v.METAL,
                                        vertices=6,root=root,bevel_segments=1))
        join_rigid(fasteners)
        hub = [cap]
        for i in range(8):
            a=tau*i/8
            hub.append(v.cylinder("Wheel bolt",(x+side*.56,y+.3*cos(a),1.04+.3*sin(a)),
                                  .034,.04,steel,vertices=6,root=root,bevel_segments=1))
        join_rigid(hub)

# Use local metre coordinates for tileable materials, including lug shoulders.
for part in root.children:
    if part.type != 'MESH':
        continue
    mesh = part.data
    if mesh.uv_layers and not part.name.startswith(("Door lettering", "Suspension spring", "Rolled wheel arch lip", "Solid axle")):
        continue
    mesh.update()
    uv = mesh.uv_layers.active or mesh.uv_layers.new(name="UVMap")
    for face in mesh.polygons:
        axis = max(range(3), key=lambda k: abs(face.normal[k]))
        for loop in face.loop_indices:
            vertex = mesh.vertices[mesh.loops[loop].vertex_index].co
            uv.uv[loop].vector = (vertex[(axis+1)%3], vertex[(axis+2)%3])

bpy.context.preferences.filepaths.save_version=0
v.export_vehicle(root,"monster_truck.glb")
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR)/"MonsterTruck.blend"))
