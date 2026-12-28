"""Build the four-seat Mino Kuper S in metres; Blender -Y is the nose."""
from math import cos, exp, pi, sin, sqrt, tau
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.geometry import interpolate_bezier

TOOLS = Path(__file__).resolve().parent
sys.path.insert(0, str(TOOLS))
from build_track_coupe import grid, oval, profile, tube
from build_vehicles import cube, cylinder, material, profile_loft, text_obj

PROJECT = TOOLS.parent
bpy.ops.wm.read_factory_settings(use_empty=True)
paint = material("Melting silver metallic", (.47,.49,.49), .65, .25)
trim = material("Grained graphite arch cladding", (.033,.038,.041), .04,.66)
rubber = material("Tyre rubber", (.017,.019,.021),.02,.82)
chrome = material("Polished brightwork", (.69,.72,.74),.82,.17)
mirror_glass = material("Silver blue mirror glass", (.42,.54,.61),.88,.09)
alloy = material("Anthracite alloy", (.135,.145,.153),.72,.24)
shadow = material("Intake and panel shadow", (.012,.015,.018),.1,.55)
seat = material("Cream grey woven upholstery", (.61,.58,.51),.01,.78)
cloth = material("Woven hood textile", (.039,.043,.045),.0,.91)
stitch = material("Upholstery seams", (.36,.35,.32),.01,.79)
lamp = material("Headlamp light guide", (.82,.91,.95),.22,.17,.45)
reflector = material("Satin headlamp reflector", (.44,.49,.53), .74,.23)
projector_glass = material("Blue grey projector glass", (.12,.24,.32), .25,.12)
red = material("Tail lamp ruby lens", (.62,.013,.016),.17,.20,.25)
indicator_glass = material("Amber indicator glass", (.36,.14,.035), .10,.28)
reverse_glass = material("Reverse lamp frosted glass", (.66,.73,.76), .15,.26)
pane = material("Tinted laminated windshield", (.40,.57,.61),.06,.14)
pane.diffuse_color=(.40,.57,.61,.24)
pane.node_tree.nodes.get("Principled BSDF").inputs["Alpha"].default_value=.24
pane.surface_render_method="DITHERED"
# Longitudinal stations govern bumper wrap, the rising bonnet and rear haunches.
stations = [(-1.89,.54,.68),(-1.83,.69,.75),(-1.66,.80,.84),
            (-1.38,.845,.91),(-1.03,.855,.96),(-.75,.846,1.00),
            (-.52,.84,.985),(.05,.835,.955),(.56,.85,.965),
            (1.08,.853,1.005),(1.48,.835,1.005),(1.70,.795,.96),
            (1.82,.71,.92),(1.85,.63,.89)]
axles=(-1.235,1.23)


def shell_floor(y):
    for axle in axles:
        distance=abs(y-axle)
        if distance<.36:
            return .314+sqrt(max(0,.36**2-distance**2))
        if distance<.39:
            return .195+(.39-distance)/.03*(.314-.195)
    return .195


def width(y):
    return profile(stations,y,1)


def belt(y):
    return profile(stations,y,2)


def side_point(y, fraction, side):
    bottom=shell_floor(y)
    # Rolled outer sill and shoulder leave a highlight along the doors.
    inset=.038*(1-fraction)**5+.040*fraction**6
    return (side*(width(y)-inset+.016*sin(pi*fraction)),y,bottom+(belt(y)-bottom)*fraction)


def deck(start,end,name,rise):
    rows=[]
    for i in range(31):
        y=start+(end-start)*i/30
        rows.append([(u*(width(y)-.040),y,belt(y)+rise*(1-u**4))
                     for u in [j/14 for j in range(-14,15)]])
    grid(name,rows,paint)


for side in (-1,1):
    rows=[]
    ys=sorted({-1.89+i*3.74/180 for i in range(181)} |
              {axle+sign*r for axle in axles for sign in [-1,1] for r in [.36,.39]})
    for y in ys:
        rows.append([side_point(y,i/12,side) for i in range(13)])
    side_skin = grid("Pressed side with open wheel arches",rows,paint)
    if side > 0:
        side_skin.data.flip_normals()
    # Cabin rim folds inwards around the passenger compartment.
    rows=[]
    for i in range(43):
        y=-.72+2.12*i/42
        w=width(y)
        z=belt(y)
        rows.append([(side*(w-.04),y,z),(side*(w-.087),y,z+.009),
                     (side*(w-.118),y,z-.012),(side*(w-.13),y,z-.10)])
    grid("Door cap",rows,paint)
    tube("Waist chrome",[(side*(width(y)-.051),y,belt(y)+.012)
                         for y in [-.76+i*2.22/40 for i in range(41)]],.011,chrome)
    tube("Door weather seal",[(side*(width(y)-.112),y,belt(y))
                              for y in [-.71+i*2.10/40 for i in range(41)]],.012,trim)
    for axle in axles:
        rows=[]
        for i in range(57):
            a=-.23+(pi+.46)*i/56
            row=[]
            for radius,offset in [(.327,-.018),(.339,.011),(.348,.022),(.383,.012),(.392,-.013)]:
                y=axle+radius*cos(a)
                row.append((side*(width(y)+offset),y,.314+radius*sin(a)))
            rows.append(row)
        grid("Black wheel arch eyebrow",rows,trim)
        # The fixed liner hides the open cabin behind the rotating tyre.
        liner_rows = []
        for step in range(49):
            angle = pi * step / 48
            liner_rows.append([
                (side * (width(axle + radius * cos(angle)) - inset),
                 axle + radius * cos(angle), .314 + radius * sin(angle))
                for inset, radius in [(.255, .165), (.255, .365), (.08, .365), (.018, .354)]
            ])
        liner = grid("Fixed inner wheel arch", liner_rows, shadow)
        if side < 0:
            liner.data.flip_normals()
    # Sample the curved outline densely so it follows the pressed door skin.
    door_outline = [Vector(point) for point in [
        (-.69,belt(-.69)),(-.73,.81),(-.738,.61),(-.706,.43),(-.636,.341),
        (-.536,.316),(.455,.316),(.551,.337),(.607,.417),
        (.627,.60),(.630,.789),(.618,belt(.618)),
    ]]
    door_seam = []
    for index, (start, end) in enumerate(zip(door_outline, door_outline[1:])):
        before = door_outline[max(0, index - 1)]
        after = door_outline[min(len(door_outline) - 1, index + 2)]
        span = (end - start).length
        steps = max(4, int(span / .013))
        # The long lower edge stays straight between the rounded corners.
        tangent_start = (end - before).normalized() * span
        tangent_end = (after - start).normalized() * span
        if abs(start.y - end.y) > .5:
            tangent_start = tangent_end = end - start
        for step in range(0 if index == 0 else 1, steps + 1):
            t = step / steps
            y, z = (
                start * (2*t**3 - 3*t**2 + 1) + end * (-2*t**3 + 3*t**2)
                + tangent_start * (t**3 - 2*t**2 + t) + tangent_end * (t**3 - t**2)
            )
            fraction = (z - shell_floor(y)) / (belt(y) - shell_floor(y))
            x = side_point(y, fraction, side)[0]
            door_seam.append((x + side*.0011, y, z))
    tube("Door shut line",door_seam,.0027,shadow)
    cube("Sill cladding",(side*.815,0,.23),(.08,1.66,.12),trim,.035)
    # Leave a dark finger recess behind the raised pull and its two feet.
    oval("Door handle perimeter seal",(side*.840,.466,.850),(.013,.087,.029),rubber)
    oval("Recessed door handle pocket",(side*.847,.466,.850),(.008,.075,.023),shadow)
    for y in (.411,.521):
        oval("Door pull mount",(side*.854,y,.853),(.014,.012,.011),chrome)
    tube("Curved chrome door pull", [
        (side*.858,.409,.854), (side*.872,.428,.856),
        (side*.877,.461,.856), (side*.873,.500,.854), (side*.858,.523,.853)
    ],.0085,chrome)
    if side < 0:
        lock = cylinder("Driver door lock cylinder",(side*.858,.540,.851),
                        .007,.007,alloy,axis_x=True,vertices=20)
        cube("Driver door key slot",(lock.location.x + side*.004,.540,.851),
             (.002,.008,.002),shadow,.0006)
    # The painted shell rolls around its rubber seal into the inset glass.
    oval("Mirror mounting gasket",(side*.785,-.647,.985),(.028,.060,.032),rubber)
    oval("Mirror base",(side*.805,-.647,.992),(.028,.049,.023),trim)
    tube("Mirror stalk",[(side*.807,-.647,.996),(side*.849,-.637,1.014),
                        (side*.890,-.630,1.053)],.017,trim)

    def mirror_ring(width, height, depth):
        return [
            (side*.930 + width*cos(-tau*i/48),
             depth - side*.16*width*cos(-tau*i/48),
             1.074 + height*sin(-tau*i/48))
            for i in range(49)
        ]

    grid("Painted mirror housing", [
        mirror_ring(.001,.001,-.739), mirror_ring(.049,.036,-.719),
        mirror_ring(.075,.051,-.680), mirror_ring(.085,.057,-.606),
        mirror_ring(.084,.056,-.574), mirror_ring(.079,.052,-.557),
    ],paint)
    grid("Mirror gasket and recess", [
        mirror_ring(.079,.052,-.557), mirror_ring(.073,.047,-.558),
        mirror_ring(.070,.044,-.569),
    ],rubber)
    grid("Inset mirror glass", [
        mirror_ring(.070,.044,-.569), mirror_ring(.034,.022,-.568),
        mirror_ring(0,0,-.567),
    ],mirror_glass)

deck(-1.89,-.72,"Clamshell bonnet",.047)
# The bonnet shut line follows the crown while clearing the lamp surrounds.
bonnet_outline = []
for start, control_a, control_b, end in [
    ((0,-1.872),(.15,-1.872),(.33,-1.865),(.404,-1.844)),
    ((.404,-1.844),(.425,-1.827),(.392,-1.705),(.477,-1.533)),
    ((.477,-1.533),(.536,-1.419),(.662,-1.108),(.681,-.817)),
    ((.681,-.817),(.685,-.753),(.617,-.742),(.555,-.742)),
    ((.555,-.742),(.40,-.742),(.19,-.742),(0,-.742)),
]:
    points = interpolate_bezier(
        Vector(start), Vector(control_a), Vector(control_b), Vector(end), 24
    )
    bonnet_outline.extend(points[1:] if bonnet_outline else points)
bonnet_outline.extend(Vector((-x,y)) for x,y in reversed(bonnet_outline[1:-1]))
bonnet_outline.append(bonnet_outline[0])
bonnet_seam = []
for x,y in bonnet_outline:
    u = x / (width(y) - .040)
    bonnet_seam.append((x,y,belt(y) + .047*(1-u**4) + .0006))
tube("Bonnet panel shut line", bonnet_seam, .0027, shadow)
for x in (-.280,.280):
    u = x / (width(-.786) - .040)
    z = belt(-.786) + .047*(1-u**4)
    oval("Bonnet washer gasket",(x,-.786,z),(.015,.017,.0035),rubber)
    oval("Bonnet washer nozzle",(x,-.786,z+.007),(.010,.012,.008),trim)
deck(1.40,1.85,"Boot lid",.027)
for y,deck_rise in [(-1.89,.047),(1.85,.027)]:
    rows=[]
    for i in range(29):
        u=(i-14)/14
        section=[]
        for j in range(13):
            fraction=j/12
            side_x,_,z=side_point(y,fraction,1)
            section.append((u*side_x,y,z+fraction**5*deck_rise*(1-u**4)))
        rows.append(section)
    fascia = grid("Bumper fascia",rows,paint)
    if y < 0:
        fascia.data.flip_normals()
cube("Cabin carpet",(0,.26,.34),(1.48,2.30,.14),shadow,.055)
for side in [-1,1]:
    cube("Inner door card",(side*.734,.27,.668),(.089,1.96,.53),seat,.042)
    cube("Padded door armrest",(side*.675,.03,.724),(.090,.63,.076),trim,.032)
cube("Dashboard",(0,-.645,.899),(1.46,.31,.175),trim,.076)
cube("Rear bulkhead",(0,1.28,.69),(1.48,.24,.57),seat,.07)


def upholstery(x,y,rear):
    w=.55 if rear else .59
    cushion_name = "Rear seat cushion" if rear else "Front seat cushion"
    cushion = cube(cushion_name,(x,y,.515),(w,.43,.16),seat,.075)
    cushion["export_batch"] = cushion_name + (" left" if x > 0 else " right")
    back=cube("Seat back",(x,y+.18,.764),(w,.14,.44),seat,.063)
    back.rotation_euler.x=-.12
    if not rear:
        back["export_batch"] = "Front seat back" + (" left" if x > 0 else " right")
    for offset in [-.23,.23]:
        oval("Raised side bolster",(x+offset,y+.126,.76),(.063,.075,.206),seat,-.12)
    for z in [.64,.70,.76,.82,.88]:
        seam = y + .107 + (z - .764)*.12
        tube("Stitched seat rib",[(x-.16,seam,z),(x,seam-.004,z-.012),
                                 (x+.16,seam,z)],.003,stitch)
    for offset in [-.06,.06]:
        tube("Headrest post",[(x+offset,y+.19,.965),(x+offset,y+.20,1.032)],.010,chrome)
    cube("Padded headrest",(x,y+.204,1.087),(.264,.128,.168),seat,.058)


for x in [-.38,.38]:
    upholstery(x,-.19,False)
    upholstery(x,.705,True)
cube("Centre console",(0,-.12,.56),(.19,.72,.19),trim,.052)
oval("Gear lever",(0,-.36,.68),(.03,.032,.046),chrome)
tube("Raked steering column",[(.38,-.59,.855),(.38,-.475,.916)],.028,shadow)
center=Vector((.38,-.469,.927))
steer_ring=[center+Vector((.162*cos(a),-.058*sin(a),.15*sin(a))) for a in [tau*i/48 for i in range(49)]]
tube("Three spoke steering wheel",steer_ring,.016,trim)["export_batch"] = "Three spoke steering wheel"
hub = oval("Airbag pad",center,(.06,.032,.05),trim)
hub.data.transform(Matrix.Diagonal((*hub.scale, 1.0)))
hub.scale = (1, 1, 1)
hub["export_batch"] = "Mino steering hub"
for k in [0,16,32]:
    tube("Steering spoke",[center,steer_ring[k]],.013,chrome)["export_batch"] = "Steering spokes"
# The driver-facing gauge pod sits behind the steering wheel.
oval("Driver instrument pod",(.38,-.584,1.010),(.101,.060,.094),trim)
oval("Driver instrument bezel",(.38,-.531,1.010),(.084,.014,.078),chrome)
oval("Driver dial face",(.38,-.520,1.010),(.076,.010,.070),shadow)
for step in range(9):
    angle = pi*(-.67 + step*.1675)
    tick = cube("Driver dial graduation",(.38+.055*sin(angle),-.511,1.010+.050*cos(angle)),
                (.003,.002,.006),chrome,.0005)
    tick.rotation_euler.y = angle
pointer = cube("Driver dial pointer",(.397,-.508,.996),(.003,.002,.049),red,.0006)
pointer.rotation_euler.y = -.95
oval("Round centre instrument surround",(0,-.488,.942),(.135,.020,.132),chrome)
oval("Centre instrument face",(0,-.464,.945),(.120,.012,.116),shadow)
cube("Instrument screen",(0,-.449,.946),(.148,.009,.072),pane,.004)
# Slightly bowed windshield; the door glasses are lowered.
def screen(u,t):
    return (u*(.773-.074*t),-.708+.29*t+.080*u*u,1.012+.415*t-.021*u*u)

grid("Laminated curved windscreen",[[screen(i/12,j/8) for i in range(-12,13)] for j in range(9)],pane)
for side in [-1,1]:
    tube("Windscreen pillar",[screen(side,j/8) for j in range(9)],.032,trim)
for t in [0,1]:
    tube("Windscreen surround",[screen(i/20,t) for i in range(-20,21)],.030,trim)
for side_name, u in [("left", -.29), ("right", .65)]:
    mount = Vector(screen(u, .012)) + Vector((0, -.024, -.006))
    spindle = cylinder("Windscreen wiper spindle", mount, .018,.016, trim,
                       axis_x=False,vertices=20)
    blade = [
        Vector(screen(u - .60 + .52*i/12, .105 - .037*i/12))
        + Vector((0, -.018, 0))
        for i in range(13)
    ]
    edge = tube("Windscreen wiper rubber edge", blade, .0045, rubber)
    rail = tube("Windscreen wiper blade rail", [
        point + Vector((0, -.006, .003)) for point in blade
    ], .005, trim)
    arm = tube("Windscreen wiper arm",
               [mount, mount + Vector((-.051, -.014, .019)),
                blade[6] + Vector((0, -.008, .006))], .0065, trim)
    for part in (spindle, edge, rail, arm):
        part["export_batch"] = f"{part.name.split('.')[0]} {side_name}"
# The canvas folds back on itself twice. Keep the hems in the same shell
# so the compressed ends cannot leave separate strips hanging in space.
with TemporaryDirectory() as work:
    source = Path(work) / "canvas.obj"
    subprocess.run(["bob", "eval", "--out", str(source),
                    str(TOOLS / "convertible_roof.pipe")], check=True)
    bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
    roof = bpy.context.object
    roof.name = "Stowed canvas roof"
    roof.data.materials.clear()
    roof.data.materials.append(cloth)
    # Compress the lower pleats against the curved boot while keeping
    # the leading edge tucked behind the rear seat.
    for vertex in roof.data.vertices:
        x, y, z = vertex.co
        support = min(1.0, max(0.0, (y - 1.24) / .105))
        support = max(support, min(1.0, max(0.0, (abs(x) - .65) / .06)))
        floor = belt(min(y, 1.48)) + .027 * (1 - (x / (width(y) - .04))**4)
        vertex.co.z += support * (floor - .944) * (1 - 3.2 * (z - .945))
    roof.data.update()
    bpy.ops.object.shade_smooth_by_angle(angle=.84)


def grille_depth(x):
    return -1.938 + .032 * (x / .47)**2


def grille_span(relative_height):
    sine = (abs(relative_height) / .139)**(1 / .72)
    if relative_height < 0:
        sine = -sine
    return .47 * (1 + .12*sine) * sqrt(max(0, 1-sine*sine))**.68


def front_grille():
    # Keep the recess behind the blades and ahead of the curved fascia.
    outline = []
    for i in range(65):
        angle = tau*i/64
        x = .47 * (1 + .12*sin(angle)) * abs(cos(angle))**.68
        if cos(angle) < 0:
            x = -x
        z = .139 * abs(sin(angle))**.72
        if sin(angle) < 0:
            z = -z
        outline.append((x, grille_depth(x), .554 + z))
    grid("Rounded grille recess", [
        [(x*scale, grille_depth(x*scale) + .012, .554 + (z-.554)*scale)
         for x, _, z in outline]
        for scale in (.002, .6, 1)
    ], shadow)
    tube("Grille perimeter seal", outline, .019, trim)
    tube("Bright grille bezel", [(x, y-.013, z) for x,y,z in outline], .012, chrome)
    for offset in (-.086, -.043, 0, .043, .086):
        span = grille_span(offset) - .008
        tube("Horizontal grille blade", [
            (x, grille_depth(x) - .001, .554 + offset)
            for x in (span*j/24 for j in range(-24,25))
        ], .008, chrome)
    for x in (-.23, 0, .23):
        y = grille_depth(x) + .004
        tube("Recessed grille blade support", [(x,y,.463),(x,y,.645)], .006, trim)


# Rounded sidewalls meet three circumferential channels and swept shoulder cuts.
tire_section = [
    (-.0865,.181),(-.0865,.240),(-.083,.264),(-.076,.284),(-.064,.300),
    (-.052,.306),(-.038,.306),(-.034,.301),(-.029,.301),(-.025,.306),
    (-.006,.306),(-.004,.300),(.004,.300),(.006,.306),(.025,.306),
    (.029,.301),(.034,.301),(.038,.306),(.052,.306),(.064,.300),
    (.076,.284),(.083,.264),(.0865,.240),(.0865,.181),
]
tire_rings = []
for offset, radius in tire_section:
    ring = []
    for segment in range(144):
        angle = tau * segment / 144
        depth = 0
        if .038 <= abs(offset) <= .064:
            phase = angle - 2.5 * (abs(offset) - .038)
            depth = .0035 * max(0, cos(24 * phase)) ** 6
        ring.append((offset, (radius - depth) * cos(angle), (radius - depth) * sin(angle)))
    tire_rings.append(ring)

# Project the lamp flange onto the finished bonnet, fenders and fascia.
front_panels = [
    BVHTree.FromObject(obj, bpy.context.evaluated_depsgraph_get())
    for obj in bpy.context.scene.objects
    if obj.name.startswith(("Clamshell bonnet", "Pressed side", "Bumper fascia"))
]
front_grille()
oval("Lower bumper inlet",(0,-1.883,.309),(.49,.039,.046),shadow)
for side in [-1,1]:
    # Round headlamp pods lean back into the clamshell bonnet shoulders.
    center=Vector((side*.664,-1.763,.791))
    normal=Vector((side*.33,-.72,.61)).normalized()
    center+=normal*.026
    ex=Vector((1,0,0)).project(normal)
    tangent=(Vector((1,0,0))-ex).normalized()
    up=normal.cross(tangent).normalized()
    if up.z<0:
        up=-up
    def lens_points(rx,rz,depth):
        return [center+tangent*(rx*cos(tau*i/48))+up*(rz*sin(tau*i/48))+normal*depth
                for i in range(49)]
    inner_flange = lens_points(.151,.176,.018)
    outer_flange = []
    panel_normals = []
    for point in lens_points(.205,.229,-.151):
        origin = point + normal * .45
        hits = [panel.ray_cast(origin, -normal, .65) for panel in front_panels]
        hits = [hit for hit in hits if hit[0] is not None]
        surface, surface_normal = min(hits, key=lambda hit: hit[3])[:2] if hits else (point, normal)
        outer_flange.append(surface - normal * .0005)
        panel_normals.append(surface_normal if surface_normal.dot(normal) >= 0 else -surface_normal)
    flange_rows = [
        [outer.lerp(inner, t) for outer, inner in zip(outer_flange, inner_flange)]
        for t in (0, .18, .4, .66, .86, 1)
    ]
    flange = grid("Body fitted headlight flange", flange_rows, paint)
    # Match the panel shading at the join, then transition to the bevel's normals.
    flange.data.normals_split_custom_set_from_vertices([
        panel_normals[vertex.index % len(outer_flange)].lerp(
            vertex.normal, min(1.0, (vertex.index // len(outer_flange)) / 3.0)
        ).normalized()
        for vertex in flange.data.vertices
    ])
    tube("Headlamp perimeter gasket",lens_points(.155,.178,.022),.007,shadow)
    tube("Chrome headlamp ring",lens_points(.145,.167,.026),.012,chrome)
    grid("Round graphite lamp bowl",[lens_points(.139,.161,.024),
                                     lens_points(.084,.094,.008),
                                     lens_points(.067,.076,.012)],trim)
    tube("Circular daytime running lamp",lens_points(.118,.137,.035),.008,lamp)
    grid("Projector metal reflector",[
        lens_points(.075,.084,.018), lens_points(.065,.073,.027),
        lens_points(.055,.062,.028),
    ],reflector)
    tube("Projector retaining ring",lens_points(.054,.061,.029),.0036,chrome)
    projector = grid("Convex projector lens",[
        lens_points(.052,.059,.029), lens_points(.043,.049,.039),
        lens_points(.027,.031,.048), lens_points(.010,.011,.053),
        lens_points(.0005,.0005,.054),
    ],projector_glass)
    projector["export_batch"] = "Projector lens left" if side < 0 else "Projector lens right"
    # The outboard edge turns forward around the rear quarter panel.
    def rear_lamp_ring(width, height, depth, z_center=.756):
        ring = []
        for i in range(65):
            angle = -tau*i/64
            x = width * abs(cos(angle))**.7
            z = height * abs(sin(angle))**.7
            x = x if cos(angle) >= 0 else -x
            z = z if sin(angle) >= 0 else -z
            ring.append((side*.647 + x, depth - side*x*.32, z_center + z))
        return ring

    tube("Rear combination lamp gasket", rear_lamp_ring(.112,.145,1.839), .011, shadow)
    tube("Rear lamp chrome surround", rear_lamp_ring(.104,.138,1.850), .008, chrome)
    grid("Rear ruby lens", [
        rear_lamp_ring(.101,.134,1.850), rear_lamp_ring(.092,.125,1.867),
        rear_lamp_ring(.060,.085,1.879), rear_lamp_ring(0,0,1.884),
    ],red)
    reverse_lens = grid("Reversing lens", [
        rear_lamp_ring(.071,.027,1.878,.694),
        rear_lamp_ring(.065,.022,1.889,.694),
        rear_lamp_ring(0,0,1.893,.694),
    ],reverse_glass)
    reverse_lens["export_batch"] = "Reversing lens left" if side < 0 else "Reversing lens right"
    rear_indicator = grid("Rear indicator lens", [
        rear_lamp_ring(.072,.028,1.878,.807),
        rear_lamp_ring(.065,.023,1.889,.807),
        rear_lamp_ring(0,0,1.893,.807),
    ],indicator_glass)
    side_name = "left" if side < 0 else "right"
    rear_indicator["export_batch"] = f"Rear indicator lens {side_name}"
    oval("Front indicator gasket",(side*.55,-1.891,.36),(.066,.015,.043),trim)
    front_indicator = oval("Front amber indicator",(side*.55,-1.904,.36),
                           (.057,.016,.034),indicator_glass)
    front_indicator["export_batch"] = f"Front amber indicator {side_name}"
    for y in axles:
        existing = set(bpy.context.scene.objects)
        tire = profile_loft("Rounded tyre with tread channels", tire_rings, rubber, None)
        tire.location = (side*.78, y, .306)
        cylinder("Wheel rim",(side*.854,y,.306),.208,.038,alloy,vertices=48)
        cylinder("Recessed wheel barrel",(side*.874,y,.306),.182,.010,shadow,vertices=40)
        for i in range(8):
            angle=tau*i/8
            # The two outer fingers share a single stem at the hub.
            fork = (side*.878,y+.120*cos(angle+.09),.306+.120*sin(angle+.09))
            tube("Spoke stem",[(side*.886,y+.058*cos(angle),.306+.058*sin(angle)),
                                fork],.013,alloy)
            for d in (-.10,.10):
                tube("Forked spoke",[fork,
                    (side*.883,y+.188*cos(angle+d),.306+.188*sin(angle+d))],.011,alloy)
        tube("Machined rim lip", [
            (side*.878, y+.202*cos(tau*i/64), .306+.202*sin(tau*i/64))
            for i in range(65)
        ], .0035, chrome)
        cylinder("Wheel hub",(side*.888,y,.306),.060,.019,alloy,vertices=32)
        cylinder("Raised centre cap",(side*.901,y,.306),.026,.009,chrome,vertices=32)
        for bolt in range(4):
            angle = tau*bolt/4 + pi/4
            bolt_y = y + .043*cos(angle)
            bolt_z = .306 + .043*sin(angle)
            cylinder("Recess around wheel bolt",(side*.899,bolt_y,bolt_z),
                     .009,.005,shadow,vertices=16)
            cylinder("Hex wheel bolt",(side*.904,bolt_y,bolt_z),
                     .0055,.006,chrome,vertices=6)
        valve_base = Vector((side*.881,y+.156,.239))
        valve_tip = valve_base + Vector((side*.019,.008,-.004))
        tube("Tyre valve stem",[valve_base,valve_tip],.0045,chrome)
        oval("Valve cap",valve_tip+Vector((side*.0025,0,0)),(.0055,.005,.005),rubber)
        axle_name = "front" if y < 0 else "rear"
        side_name = "left" if side < 0 else "right"
        for part in set(bpy.context.scene.objects) - existing:
            part["wheel_batch"] = f"Performance tire {axle_name} {side_name}"
plate_yellow=material("Rear registration yellow",(.94,.65,.052),.04,.30)
cube("Rear number plate holder",(0,1.856,.515),(.431,.020,.125),trim,.008)
rear_plate = cube("Rear registration plate",(0,1.864,.515),(.415,.018,.112),plate_yellow,.007)
rear_plate["export_batch"] = "Rear registration plate"
plate_lamp_glass = material("Plate lamp frosted glass", (.66,.73,.76), .15,.26)
for side in (-1,1):
    x = side*.132
    cube("Rear plate lamp housing",(x,1.862,.594),(.075,.034,.028),trim,.005)
    diffuser = cube("Rear plate lamp diffuser",(x,1.886,.587),(.061,.013,.010),
                    plate_lamp_glass,.002)
    diffuser["export_batch"] = "Rear plate lamp diffuser left" if side < 0 else "Rear plate lamp diffuser right"
number=text_obj("Registration","S174 MBA",(0,1.876,.487),.071,shadow)
number.rotation_euler=(pi/2,0,pi)
# Centre the converted text mesh without affecting its reading direction.
xs=[v.co.x for v in number.data.vertices]
number.location.x=(min(xs)+max(xs))/2
# The lower boot seam rounds the corners and runs continuously below the plate.
rear_seam_half = []
for start, handle_out, handle_in, end in [
    ((0,.408),(.12,.408),(.28,.408),(.38,.413)),
    ((.38,.413),(.447,.417),(.486,.450),(.504,.518)),
    ((.504,.518),(.518,.603),(.500,.796),(.495,.908)),
]:
    rear_seam_half.extend(interpolate_bezier(
        Vector(start), Vector(handle_out), Vector(handle_in), Vector(end), 24
    )[1 if rear_seam_half else 0:])
rear_opening = [(-x, 1.8508, z) for x,z in reversed(rear_seam_half[1:])]
rear_opening.extend((x, 1.8508, z) for x,z in rear_seam_half)
tube("Continuous boot lid shut line", rear_opening, .0035, shadow)
cube("Boot handle",(0,1.8675,.73),(.259,.034,.03),chrome,.014)
# A graphite lower valance wraps forward at the bumper corners.
valance_rows = []
for step in range(49):
    u = (step - 24) / 24
    x = .665 * u
    wrap = .115 * abs(u)**8
    rise = .039 * abs(u)**4
    valance_rows.append([
        (x, y - wrap, z + rise)
        for y,z in [(1.848,.312),(1.864,.302),(1.874,.266),
                    (1.865,.224),(1.840,.204),(1.790,.203)]
    ])
grid("Graphite rear valance", valance_rows, trim)
passive_reflector = material("Passive ruby reflector", (.40,.017,.012), .18,.29)
for side in (-1,1):
    x = side * .340
    oval("Rear reflector gasket",(x,1.871,.269),(.068,.008,.018),shadow)
    oval("Rear reflector ruby insert",(x,1.878,.269),(.061,.008,.013),passive_reflector)
    for rib in range(-4,5):
        # Follow the convex insert. Keep the centre ribs proud of the lens
        # and shorten the outer ones so their tips stay inside the rim.
        offset = rib * .011
        section = sqrt(1 - (offset / .061)**2)
        oval("Moulded reflector flute", (x + offset, 1.878 + .008*section - .002, .269),
             (.0018, .003, .009*section), passive_reflector, segments=12, rings=8)

# Rolled stainless tips open into a recessed bore under the valance.
for x in (-.495,-.395):
    profile_loft("Rolled exhaust tip", [
        [(x + radius*cos(tau*i/40), y, z + radius*sin(tau*i/40))
         for i in range(40)]
        for y,z,radius in [(1.694,.208,.031),(1.820,.187,.033),(1.886,.183,.035),
                           (1.899,.182,.033),(1.901,.182,.029),(1.893,.182,.026),
                           (1.829,.184,.025)]
    ],chrome,None,close_ends=False)
    plug = cylinder("Recessed exhaust bore", (x,1.829,.184), .026,.004,shadow,
                    axis_x=False,vertices=32)
    plug.rotation_euler.x = pi/2
for y,z,sign in [(-1.897,.743,-1),(1.858,.815,1)]:
    oval("Mino badge rim", (0,y,z), (.052,.011,.028), chrome)
    oval("Mino badge enamel", (0,y+sign*.009,z), (.046,.005,.022), trim)
bpy.ops.object.select_all(action="SELECT")
bpy.context.view_layer.objects.active=bpy.context.selected_objects[0]
bpy.ops.object.convert(target="MESH")
from passenger_trim_finish import prepare
prepare()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(PROJECT/"source_blender/compact_convertible.blend"),compress=True)
# Ship a small set of material batches while keeping the editable source parts.
groups = {}
for obj in list(bpy.context.scene.objects):
    if obj.type == "MESH":
        groups.setdefault(obj.get("export_batch", obj.get("wheel_batch", obj.data.materials[0].name)), []).append(obj)
for finish, parts in groups.items():
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    if len(parts) > 1:
        bpy.ops.object.join()
    parts[0].name = finish
bpy.ops.export_scene.gltf(filepath=str(PROJECT/"vehicles/compact_convertible.glb"),
                          export_format="GLB",export_yup=True,export_animations=False)
