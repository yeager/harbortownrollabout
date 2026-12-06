"""Build the Fait Multum family car."""
import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v

v.clear_scene()
root = bpy.data.objects.new("Fait Multum", None)
bpy.context.collection.objects.link(root)
paint = v.material("Lagoon teal enamel", (.035, .37, .41), .20, .39)
glazing = v.material("Smoked blue glass", (.045, .102, .126), 0.0, .34)
amber = v.material("Amber signal glass", (.91, .29, .015))
reverse = v.material("Reverse lamp clear glass", (.72, .84, .89))
cream = v.material("Warm ivory plate", (.91, .90, .82))
reflector = v.material("Passive ruby reflector", (.43, .013, .021), .12, .32)

def box(name, point, dimensions, finish, radius=.024):
    return v.cube(name, point, dimensions, finish, min(radius,.40*min(dimensions)), root)

def rod(name, a, b, radius, finish):
    a, b = Vector(a), Vector(b)
    obj = v.cylinder(name, (a+b)/2, radius, (b-a).length, finish, False, 20, root)
    obj.rotation_euler = (b-a).to_track_quat("Z", "Y").to_euler()

def lamp(name, x, y, z, radius, finish):
    obj = v.cylinder(name, (x,y,z), radius, .034, finish, False, 32, root)
    obj.rotation_euler.x = math.pi/2

def headlight(label, x, y, z, radius):
    lamp(label+" gasket",x,y+.014,z,radius*1.20,v.RUBBER)
    lamp(label+" reflector rim",x,y-.002,z,radius*1.08,v.METAL)
    angles = [step*math.tau/40 for step in range(40)]
    section = [(.010,1),(.018,1),(.023,.91),(.027,.66),(.029,.24)]
    v.profile_loft(label+" lens",[
        [(x+radius*scale*math.cos(angle),y-depth,z+radius*scale*math.sin(angle))
         for angle in angles]
        for depth,scale in section
    ],v.HEADLAMP,root)
    if label == "Lower headlight":
        for offset in (-.60,-.30,0,.30,.60):
            reach = math.sqrt(.79**2-offset**2)
            flute = []
            for step in range(9):
                vertical = reach*(step/4-1)
                radial = math.hypot(offset,vertical)
                depth = .030-.004*radial**2
                flute.append((x+radius*offset,y-depth,z+radius*vertical))
            v.pipe("Lower headlamp optical flute",flute,.0012,v.GLASS_HI,root)

def tire(side, y):
    profile = [
        (-.098,.211),(-.098,.270),(-.092,.292),(-.080,.309),
        (-.062,.318),(-.046,.318),(-.043,.309),(-.033,.309),(-.030,.318),
        (-.007,.318),(-.004,.309),(.004,.309),(.007,.318),
        (.030,.318),(.033,.309),(.043,.309),(.046,.318),(.062,.318),
        (.080,.309),(.092,.292),(.098,.270),(.098,.211),
    ]
    angles = [step*math.tau/64 for step in range(64)]
    v.profile_loft("Däck", [
        [(side*.797+offset,y+radius*math.sin(angle),.318+radius*math.cos(angle))
         for angle in angles]
        for offset,radius in profile
    ],v.RUBBER,root)

def alloy_face(side, y):
    rim_profile = [
        (.879, .210), (.896, .214), (.912, .213), (.919, .207),
        (.919, .199), (.914, .194), (.899, .192), (.879, .195),
    ]
    angles = [step * math.tau / 64 for step in range(64)]
    v.profile_loft("Alloy wheel rim lip", [
        [(side * depth, y + radius * math.cos(angle), .318 + radius * math.sin(angle))
         for angle in angles]
        for depth, radius in rim_profile
    ], v.METAL, root, close_ends=False)
    for spoke in range(7):
        angle = spoke * math.tau / 7
        v.profile_loft("Alloy wheel swept spoke", [
            [(side * (depth + .011 * math.cos(section)),
              y + radius * math.cos(angle + sweep) - width * math.sin(section) * math.sin(angle + sweep),
              .318 + radius * math.sin(angle + sweep) + width * math.sin(section) * math.cos(angle + sweep))
             for section in angles[::4]]
            for radius, depth, width, sweep in [
                (.063, .907, .028, 0), (.085, .912, .028, .02),
                (.145, .906, .018, .08), (.183, .904, .016, .13),
                (.202, .902, .022, .15),
            ]
        ], v.METAL, root)

def body_section(y, width, bottom, shoulder, crown):
    half_section = [
        (width * .88, bottom), (width, bottom + .12),
        (width, shoulder - .16), (width * .981, shoulder - .065),
        (width * .93, shoulder), (width * .855, shoulder + .61 * (crown - shoulder)),
        (width * .72, crown), (width * .46, crown + .022),
        (width * .23, crown + .032),
    ]
    return ([(-x, y, z) for x, z in half_section]
            + [(0, y, crown + .035)]
            + [(x, y, z) for x, z in reversed(half_section)])


body = v.mesh_from_rings("Rounded body and short bonnet", [
    (-2.04,.75,.25,.54,.72),(-2.00,.81,.24,.575,.755),
    (-1.92,.88,.23,.62,.81),(-1.79,.906,.224,.658,.848),
    (-1.61,.92,.22,.69,.89),(-1.39,.924,.22,.725,.939),
    (-1.15,.925,.22,.77,.99),
    (-.67,.92,.22,.94,1.04),(.24,.92,.22,.94,1.04),
    (1.25,.91,.23,.95,1.05),(1.82,.88,.27,.94,1.04),
    (1.99,.79,.32,.91,1.00),
], paint, root, bevel=0, section=body_section)
for side in (-1,1):
    for y in (-1.28,1.30):
        cutter = v.cylinder("Wheel opening tool", (side*.94,y,.33), .383, .68, v.RUBBER, vertices=96)
        bpy.context.view_layer.objects.active = body
        cut = body.modifiers.new("Wheel arch", "BOOLEAN")
        cut.object = cutter
        cut.operation = "DIFFERENCE"
        cut.material_mode = "TRANSFER"
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter, do_unlink=True)
intake_center = (0, -2.045, .627)
intake_cutter = v.cube("Bonnet intake tool", intake_center, (.790, .160, .087),
                       None, .023, bevel_segments=5)
bpy.context.view_layer.objects.active = body
intake_cut = body.modifiers.new("Recessed bonnet intake", "BOOLEAN")
intake_cut.operation = "DIFFERENCE"
intake_cut.object = intake_cutter
bpy.ops.object.modifier_apply(modifier=intake_cut.name)
bpy.data.objects.remove(intake_cutter, do_unlink=True)

# Open the cabin above the floor while retaining the body rails and bonnet.
cabin_cutter = v.cube("Cabin volume tool", (0, .38, 1.37), (1.29, 2.45, 1.26),
                     None, .095, bevel_segments=4)
bpy.context.view_layer.objects.active = body
cabin_cut = body.modifiers.new("Passenger compartment", "BOOLEAN")
cabin_cut.operation = "DIFFERENCE"
cabin_cut.object = cabin_cutter
bpy.ops.object.modifier_apply(modifier=cabin_cut.name)
bpy.data.objects.remove(cabin_cutter, do_unlink=True)
# Recess the inner sill locally for the outboard handbrake and retain the door skin.
brake_clearance = v.cube("Parking brake clearance tool",(.674,-.276,.865),
                         (.201,.388,.246),None,.021,bevel_segments=4)
brake_pocket = body.modifiers.new("Outboard parking brake recess","BOOLEAN")
brake_pocket.operation = "DIFFERENCE"
brake_pocket.object = brake_clearance
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=brake_pocket.name)
bpy.data.objects.remove(brake_clearance, do_unlink=True)
edge = body.modifiers.new("Soft body highlights","BEVEL")
edge.width = .013
edge.segments = 3
normal_finish = body.modifiers.new("Body normals","WEIGHTED_NORMAL")

# Trace the shut lines on the evaluated shell, including its rounded shoulder.
bpy.context.view_layer.update()
body_surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
door_seams = [
    [(-.71, 1.023), (-.752, .939), (-.773, .822), (-.773, .431),
     (-.747, .382), (-.696, .366), (.205, .366), (.230, .366),
     (.230, 1.034)],
    [(.230, .366), (.905, .366)],
    [(1.343, .716), (1.350, .869), (1.346, 1.041)],
]
for side in (-1, 1):
    for seam in door_seams:
        samples = []
        for start, end in zip(seam, seam[1:]):
            steps = max(1, math.ceil(math.dist(start, end) / .022))
            samples.extend(Vector(start).lerp(Vector(end), step / steps) for step in range(steps))
        samples.append(seam[-1])
        surface_points = []
        for y, z in samples:
            hit, point, _, _ = body_surface.ray_cast(Vector((side * 1.5, y, z)), Vector((-side, 0, 0)))
            if not hit:
                raise ValueError(f"Door seam misses body at {y:.3f}, {z:.3f}")
            surface_points.append((point.x + side * .001, y, z))
        v.pipe("Door shut line", surface_points, .003, v.RUBBER, root)

# Project the narrow bonnet gap onto the top of the same shell.
bonnet_right = [
    (0, -2.026), (.30, -2.023), (.51, -2.010), (.607, -1.982),
    (.650, -1.925), (.688, -1.812), (.715, -1.662), (.715, -1.403), (.711, -1.276),
]
bonnet_outline = [(-x, y) for x, y in reversed(bonnet_right[1:])] + bonnet_right
bonnet_samples = []
for start, end in zip(bonnet_outline, bonnet_outline[1:]):
    steps = max(1, math.ceil(math.dist(start, end) / .018))
    bonnet_samples.extend(Vector(start).lerp(Vector(end), step / steps) for step in range(steps))
bonnet_samples.append(bonnet_outline[-1])
bonnet_points = []
for x, y in bonnet_samples:
    hit, point, _, _ = body_surface.ray_cast(Vector((x, y, 1.5)), Vector((0, 0, -1)))
    if not hit:
        raise ValueError(f"Bonnet seam misses body at {x:.3f}, {y:.3f}")
    bonnet_points.append((x, y, point.z + .0008))
v.pipe("Bonnet shut line", bonnet_points, .0024, v.RUBBER, root)

def cabin_section(y,w,base,shoulder,crown):
    return [(-w,y,base),(-w*.975,y,shoulder),(-w*.91,y,crown-.027),
            (0,y,crown),(w*.91,y,crown-.027),(w*.975,y,shoulder),(w,y,base)]

cabin = [
    (-1.285,.79,1.015,1.115,1.15),(-1.12,.85,1.035,1.26,1.30),
    (-.72,.871,1.055,1.59,1.65),(-.31,.87,1.065,1.707,1.77),
    (.40,.856,1.067,1.735,1.795),(1.17,.846,1.068,1.725,1.784),
    (1.65,.819,1.066,1.68,1.748),(1.83,.765,1.063,1.575,1.654),
    (1.87,.747,1.055,1.40,1.52),
]
glasshouse = v.mesh_from_rings("Panoramic glasshouse", cabin, glazing, root, .014, cabin_section)
# The roof edge overlaps the top of the glazing and rounds over the pillars.
roof_sections = [
    (-.425, .768, 1.733, .003),
    (-.37, .798, 1.752, .012),
    (-.31, .813, 1.770, .020),
    (.40, .798, 1.795, .024),
    (1.17, .789, 1.784, .024),
    (1.65, .764, 1.748, .020),
    (1.77, .738, 1.685, .013),
    (1.823, .703, 1.657, .004),
]
v.profile_loft("Rounded roof skin", [
    [(width * fraction, y, crown + rise - drop)
     for fraction, drop in [
         (-.985, .044), (-1, .026), (-.965, .012), (-.78, .005),
         (-.40, .001), (0, 0), (.40, .001), (.78, .005),
         (.965, .012), (1, .026), (.985, .044),
     ]]
    for y, width, crown, rise in roof_sections
], paint, root)
# The rear glass bends forward where it meets the roof.
rear_window_outline = [
    (0, 1.063), (.53, 1.070), (.667, 1.079), (.711, 1.105),
    (.735, 1.156), (.737, 1.316), (.729, 1.450), (.703, 1.540),
    (.668, 1.588), (.596, 1.615), (.41, 1.630), (0, 1.635),
]
rear_window_outline += [(-x, z) for x, z in reversed(rear_window_outline[1:-1])]
v.profile_loft("Painted rear window surround", [
    [(x * scale, 1.87 - max(z - 1.51, 0) * .30 + depth, z)
     for original_x, original_z in rear_window_outline
     for x, z in [(original_x, 1.35 + (original_z - 1.35) * scale)]]
    for scale, depth in [(1.014, -.014), (1, .011), (.985, .017), (.937, .017), (.922, -.009)]
], paint, root, close_ends=False)
v.profile_loft("Rear window rubber gasket", [
    [(x * scale, 1.87 - max(z - 1.51, 0) * .30 + depth, z)
     for x, height in rear_window_outline
     for z in [1.35 + (height - 1.35) * scale]]
    for scale, depth in [(.942, .010), (.932, .016), (.916, .014), (.902, .006), (.902, -.008)]
], v.RUBBER, root, close_ends=False)
# Shape the raised lip across the car so both ends roll into the wings.
cowl_sections = [
    (0, -1.251, 1.033, .168, .115),
    (.38, -1.247, 1.029, .165, .115),
    (.61, -1.233, 1.022, .160, .113),
    (.70, -1.219, 1.016, .154, .109),
    (.76, -1.195, 1.010, .132, .098),
    (.80, -1.168, 1.003, .091, .072),
    (.823, -1.145, .995, .045, .038),
    (.831, -1.132, .991, .009, .008),
]
cowl_angles = [step * math.tau / 48 for step in range(48)]
v.profile_loft("Raised cowl under the windscreen", [
    [(x, y + depth * math.cos(angle), z + height * math.sin(angle))
     for angle in cowl_angles]
    for x, y, z, depth, height in [
        *((-x, y, z, depth, height) for x, y, z, depth, height in reversed(cowl_sections[1:])),
        *cowl_sections,
    ]
], paint, root)

seal_angles = [step * math.tau / 24 for step in range(24)]
for side in (-1, 1):
    for base_y, top_y, half_width in [(-.71, -.36, .037), (.23, .24, .034), (1.346, 1.37, .039)]:
        pillar_edges = []
        for offset in (-half_width, half_width):
            edge_points = []
            for row in range(17):
                height = row / 16
                y = base_y + (top_y - base_y) * height + offset
                a, b = next((a, b) for a, b in zip(cabin, cabin[1:]) if a[0] <= y <= b[0])
                t = (y - a[0]) / (b[0] - a[0])
                width, base, shoulder, crown = [a[i] + (b[i] - a[i]) * t for i in range(1, 5)]
                z = base + (crown - .031 - base) * height
                if z <= shoulder:
                    fraction = 1 - .025 * (z - base) / (shoulder - base)
                else:
                    fraction = .975 - .065 * (z - shoulder) / (crown - .027 - shoulder)
                edge_points.append((side * (width * fraction + .008), y, z))
            pillar_edges.append(edge_points)
        vertices = pillar_edges[0] + pillar_edges[1]
        faces = [(i, i + 1, i + 18, i + 17) for i in range(16)]
        if side > 0:
            faces = [face[::-1] for face in faces]
        mesh = bpy.data.meshes.new("Window pillar")
        mesh.from_pydata(vertices, [], faces)
        mesh.materials.append(v.RUBBER)
        pillar = bpy.data.objects.new("Matte window pillar", mesh)
        bpy.context.collection.objects.link(pillar)
        pillar.parent = root
    v.profile_loft("Continuous lower window seal", [
        [(side * (width + .013 * scale * math.cos(angle)), y,
          base + .019 * scale * math.sin(angle))
         for angle in seal_angles]
        for y, width, base, scale in [
            (-1.285, .79, 1.015, .18),
            (-1.25, .803, 1.019, .87),
            *((y, width, base, 1) for y, width, base, _, _ in cabin[1:-1]),
            (1.851, .755, 1.059, .79),
            (1.87, .747, 1.055, .18),
        ]
    ], v.RUBBER, root)
    for start, end, end_depth in [(-.704, .198, .918), (.259, 1.037, .910)]:
        sections = [
            (start, .918, .18), (start + .026, .918, .72),
            (start + .067, .918, 1), (end - .067, end_depth, 1),
            (end - .026, end_depth, .70), (end, end_depth, .18),
        ]
        v.profile_loft("Tapered door rubbing strip", [
            [(side * (depth + .020 * scale * math.cos(angle)), y,
              .645 + .029 * scale * math.sin(angle))
             for angle in (step * math.tau / 24 for step in range(24))]
            for y, depth, scale in sections
        ], v.DARK, root)
    for y in (-.17,.91):
        handle_y = y+.30
        box("Door handle gasket",(side*.919,handle_y,.918),(.026,.163,.068),v.RUBBER,.021)
        box("Recessed door handle pocket",(side*.933,handle_y,.918),
            (.018,.143,.053),v.DARK,.015)
        for offset in (-.042,.042):
            box("Door pull support",(side*.949,handle_y+offset,.918),
                (.032,.025,.031),v.DARK,.008)
        box("Oval door pull",(side*.966,handle_y,.918),(.026,.117,.026),v.DARK,.010)
        if y < 0:
            v.cylinder("Front door lock",(side*.931,handle_y,.852),
                       .012,.013,v.METAL,True,20,root)
            box("Door lock keyway",(side*.938,handle_y,.852),
                (.003,.004,.012),v.RUBBER,.001)
    box("Mirror mounting pad",(side*.873,-.78,1.141),(.047,.130,.108),v.RUBBER,.016)
    rod("Mirror support arm",(side*.885,-.78,1.125),(side*.952,-.77,1.154),
        .032,v.DARK)
    v.cylinder("Mirror folding joint",(side*.950,-.77,1.159),
               .039,.055,v.DARK,False,24,root)
    box("Rounded mirror housing",(side*.970,-.755,1.193),(.167,.146,.155),v.DARK,.042)
    box("Mirror glass gasket",(side*.970,-.679,1.193),(.140,.024,.127),v.RUBBER,.011)
    box("Mirror glass",(side*.970,-.665,1.193),(.117,.012,.104),v.METAL,.007)
    # The upper lamp sits on a tapered, painted shoulder molded into the cowl.
    v.profile_loft("Upper lamp cowl seat", [
        [(side*(.694+radius*math.cos(angle)),y+.020*math.cos(angle),
          z+height*math.sin(angle)) for angle in seal_angles]
        for y,z,radius,height in (
            (-1.281,1.067,.069,.062),(-1.327,1.074,.076,.068),
            (-1.365,1.083,.073,.065),(-1.375,1.087,.067,.060))
    ],paint,root)
    headlight("Upper headlight",side*.694,-1.385,1.087,.062)
    headlight("Lower headlight",side*.655,-2.043,.672,.079)
    indicator_angles = [step * math.tau / 40 for step in range(40)]
    for name, finish, width, height, profile in [
        ("Front signal gasket", v.RUBBER, .061, .040, [(-.020, .91), (.004, 1), (.010, .96)]),
        ("Front amber indicator", amber, .054, .034, [(.006, 1), (.012, 1), (.019, .81), (.022, .46)]),
    ]:
        v.profile_loft(name, [
            [(side * (.774 + .76 * width * scale * math.cos(angle) + .65 * depth),
              -1.968 + .65 * width * scale * math.cos(angle) - .76 * depth,
              .656 + height * scale * math.sin(angle))
             for angle in indicator_angles]
            for depth, scale in profile
        ], finish, root)
    def carrier_depth(x,z):
        # Keep the lower edge clear of the body just beside the reversing lens.
        lower = min(1,max(0,(.849-z)/.093))
        return -(.72-.38*lower)*max(0,x-.747) + .021*lower

    cluster = [(.706,.716),(.747,.722),(.786,.727),(.840,.768),(.842,.828),
               (.802,.894),(.784,.983),(.743,1.006),(.699,.975),
               (.680,.910),(.675,.782)]
    housing = v.profile_loft("Rounded rear lamp housing", [
        [(side*x,y+carrier_depth(x,z),.86+(z-.86)*scale)
         for base_x,z in cluster for x in (.752+(base_x-.752)*scale,)]
        for y,scale in [(1.867,.91),(1.975,1.06),(1.998,1.0)]
    ],v.RUBBER,root,close_ends=False)
    # Triangulate the carrier face around the body crease to retain its crown.
    points = [(side*x,1.998+carrier_depth(x,z),z) for x,z in cluster]
    hub = len(points)
    points.append((side*.747,2.010,.849))
    faces = [(hub,(index+1)%hub,index) for index in range(hub)]
    if side < 0:
        faces = [face[::-1] for face in faces]
    face_mesh = bpy.data.meshes.new("Rear lamp carrier face")
    face_mesh.from_pydata(points,[],faces)
    face_mesh.materials.append(v.RUBBER)
    face = bpy.data.objects.new("Rear lamp carrier face",face_mesh)
    bpy.context.collection.objects.link(face)
    face.parent = housing
    for name, x, z, width, height, finish in [
        ("Tail lamp", .742, .928, .052, .063, v.TAIL_LAMP),
        ("Rear indicator lens", .768, .825, .054, .036, amber),
        ("Reversing lens", .744, .754, .044, .025, reverse),
    ]:
        if name == "Rear indicator lens":
            rows = [(-.99,0)]
            for rib in range(7):
                rows.extend((((rib+phase)/7*1.88-.94,relief)
                             for phase,relief in ((.05,0),(.50,.0025),(.95,0))))
            rows.append((.99,0))
            sections = []
            for level,relief in rows:
                span = width*math.sqrt(1-level**2)
                bend = min(x+span*.75,max(x-span*.75,.747))
                sections.append([
                    (side*across,depth-.72*max(0,across-.747),z+level*height)
                    for across,depth in (
                        (x-span,1.990),(x-span,2.015),
                        (x-span*.76,2.035+relief),(bend,2.035+relief),
                        (x+span*.76,2.035+relief),
                        (x+span,2.015),(x+span,1.990))
                ])
            v.profile_loft(name,sections,finish,root)
            continue
        lens_offset = .015 if name == "Reversing lens" else 0
        angles = [step * math.tau / 40 for step in range(40)]
        v.profile_loft(name, [
            [(side*across,depth+lens_offset-.72*max(0,across-.747),
              z+height*scale*math.sin(angle))
             for angle in angles for across in (x+width*scale*math.cos(angle),)]
            for depth, scale in [(1.990, 1), (2.003, 1), (2.012, .88), (2.015, .66)]
        ], finish, root)
    for y in (-1.28,1.30):
        tire(side,y)
        v.cylinder("Wheel hub barrel",(side*.884,y,.318),.209,.045,v.DARK,True,40,root)
        v.cylinder("Wheel hub cap",(side*.913,y,.318),.077,.028,v.METAL,True,32,root)
        alloy_face(side, y)
        for i in range(4):
            angle = (i+.5)*math.tau/4
            bolt_y = y+.049*math.cos(angle)
            bolt_z = .318+.049*math.sin(angle)
            v.cylinder("Wheel bolt recess",(side*.927,bolt_y,bolt_z),
                       .016,.008,v.DARK,True,16,root)
            v.cylinder("Wheel lug nut",(side*.933,bolt_y,bolt_z),
                       .010,.010,v.METAL,True,6,root)
        valve_base = (side*.903,y+.190,.378)
        valve_end = (side*.930,y+.211,.383)
        rod("Tire valve stem",valve_base,valve_end,.008,v.DARK)
        rod("Tire valve cap",valve_end,(side*.938,y+.217,.385),.009,v.METAL)

# Follow the taper of the rear quarter panel above and behind the wheel.
fuel_door_angles = [step * math.tau / 48 for step in range(48)]
for name, finish, profile in [
    ("Fuel door perimeter", v.DARK, [(.896, .071), (.903, .071), (.905, .068)]),
    ("Painted fuel door", paint, [(.903, .065), (.908, .065), (.911, .060)]),
]:
    v.profile_loft(name, [
        [(depth - .053 * radius * math.cos(angle) - .22 * radius * math.sin(angle),
          1.53 + radius * math.cos(angle), .855 + radius * math.sin(angle))
         for angle in fuel_door_angles]
        for depth, radius in profile
    ], finish, root)

def bumper_section(y, width, bottom, shoulder, crown):
    half_section = [
        (width * .89, bottom), (width * .97, bottom + .025),
        (width, bottom + .062), (width, shoulder),
        (width * .975, crown - .018), (width * .93, crown),
    ]
    return [(-x, y, z) for x, z in half_section] + [
        (x, y, z) for x, z in reversed(half_section)
    ]


front_bumper = v.mesh_from_rings("Wraparound front bumper", [
    (-2.100, .770, .290, .493, .542),
    (-2.087, .807, .274, .504, .559),
    (-2.056, .839, .266, .510, .567),
    (-1.987, .882, .260, .517, .570),
    (-1.896, .916, .258, .531, .579),
    (-1.781, .932, .255, .542, .583),
    (-1.694, .925, .269, .523, .568),
], v.DARK, root, bevel=.010, section=bumper_section)
grille_cutter = v.cube("Lower grille opening tool", (0, -2.094, .386),
                      (.946, .122, .180), None, .034, bevel_segments=5)
bpy.context.view_layer.objects.active = front_bumper
grille_cut = front_bumper.modifiers.new("Lower grille opening", "BOOLEAN")
grille_cut.operation = "DIFFERENCE"
grille_cut.object = grille_cutter
bpy.ops.object.modifier_apply(modifier=grille_cut.name)
bpy.data.objects.remove(grille_cutter, do_unlink=True)
rear_bumper = v.mesh_from_rings("Wraparound rear bumper", [
    (1.665, .894, .315, .458, .475),
    (1.729, .907, .294, .501, .533),
    (1.836, .899, .275, .523, .552),
    (1.940, .873, .270, .527, .566),
    (2.004, .840, .277, .520, .563),
    (2.032, .798, .295, .505, .548),
    (2.040, .763, .314, .481, .528),
], v.DARK, root, bevel=.010, section=bumper_section)
for side in (-1, 1):
    fog_x = side * .656
    fog_opening = v.cylinder("Fog lamp opening tool", (fog_x, -2.078, .366),
                             .078, .116, None, False, 48)
    fog_opening.rotation_euler.x = math.pi / 2
    bpy.context.view_layer.objects.active = front_bumper
    fog_cut = front_bumper.modifiers.new("Recessed fog lamp", "BOOLEAN")
    fog_cut.operation = "DIFFERENCE"
    fog_cut.object = fog_opening
    bpy.ops.object.modifier_apply(modifier=fog_cut.name)
    bpy.data.objects.remove(fog_opening, do_unlink=True)
    backing = v.cylinder("Fog lamp recess backing", (fog_x, -2.043, .366),
                         .077, .014, v.RUBBER, False, 48, root)
    backing.rotation_euler.x = math.pi / 2
    headlight("Bumper fog lamp", fog_x, -2.051, .366, .041)
    box("Front bumper corner rub strip", (side * .656, -2.093, .478),
        (.249, .027, .035), v.RUBBER, .014)
    box("Rear bumper corner rub strip", (side * .658, 2.035, .487),
        (.245, .027, .040), v.RUBBER, .016)
    reflector_angles = [step * math.tau / 32 for step in range(32)]
    v.profile_loft("Rear bumper reflector gasket", [
        [(side * .729 + radius * math.cos(angle), depth, .394 + radius * math.sin(angle))
         for angle in reflector_angles]
        for depth, radius in [(2.013, .048), (2.036, .048), (2.042, .044),
                              (2.042, .037), (2.032, .037)]
    ], v.RUBBER, root, close_ends=False)
    v.profile_loft("Rear bumper reflector", [
        [(side * .729 + radius * math.cos(angle), depth, .394 + radius * math.sin(angle))
         for angle in reflector_angles]
        for depth, radius in [(2.029, .040), (2.038, .040), (2.043, .035)]
    ], reflector, root)
box("Rear bumper central rub strip", (0, 2.034, .408),
    (.965, .022, .035), v.RUBBER, .013)

# Seat each sensor against the local curvature of the molded bumper.
bumper_surface = rear_bumper.evaluated_get(bpy.context.evaluated_depsgraph_get())
to_bumper = bumper_surface.matrix_world.inverted()
sensor_face = v.material("Satin parking sensor diaphragm", (.074, .083, .085), .08, .47)
for x in (-.815, -.528, .528, .815):
    hit, point, normal, _ = bumper_surface.ray_cast(
        to_bumper @ Vector((x, 2.2, .448)),
        to_bumper.to_3x3() @ Vector((0, -1, 0)),
    )
    if not hit:
        raise ValueError(f"Parking sensor misses rear bumper at {x:.3f}")
    point = bumper_surface.matrix_world @ point
    axis = (bumper_surface.matrix_world.to_3x3().inverted().transposed() @ normal).normalized()
    for name, radius, depth, offset, finish in (
        ("Rear parking sensor bezel", .020, .014, -.002, v.RUBBER),
        ("Rear parking sensor diaphragm", .015, .005, .0055, sensor_face),
    ):
        part = v.cylinder(name, point + axis * offset, radius, depth, finish, False, 32, root)
        part.rotation_euler = axis.to_track_quat("Z", "Y").to_euler()

exhaust_angles = [step * math.tau / 40 for step in range(40)]
v.profile_loft("Rolled exhaust outlet", [
    [(-.532 + width * math.cos(angle), depth, .238 + height * math.sin(angle))
     for angle in exhaust_angles]
    for depth, width, height in [
        (1.756, .038, .028), (1.950, .047, .029), (2.036, .048, .030),
        (2.049, .045, .028), (2.051, .038, .021), (2.041, .035, .020),
        (1.958, .035, .020),
    ]
], v.METAL, root, close_ends=False)
box("Dark exhaust interior", (-.532, 1.968, .238), (.074, .018, .043), v.RUBBER, .012)

box("Lower grille backing", (0, -2.041, .386), (.940, .013, .176), v.RUBBER, .030)
for x in (-.33, -.22, -.11, 0, .11, .22, .33):
    box("Lower grille upright", (x, -2.056, .386), (.015, .028, .165), v.DARK, .004)
for z in (.326, .366, .406, .446):
    box("Lower grille rail", (0, -2.075, z), (.903, .031, .017), v.DARK, .006)
box("Bonnet intake backing", (0, -1.976, intake_center[2]),
    (.779, .017, .080), v.RUBBER, .015)
v.profile_loft("Bonnet intake lower lip", [
    [(x,y+depth,z+height) for depth,height in (
        (.019,-.007),(-.002,-.004),(-.004,.003),(.007,.010),(.019,.008))]
    for x,y,z in ((-.380,-2.000,.595),(-.350,-2.018,.592),
                  (-.225,-2.033,.590),(0,-2.036,.590),
                  (.225,-2.033,.590),(.350,-2.018,.592),(.380,-2.000,.595))
],v.RUBBER,root)
for x in (-.31, -.207, -.103, 0, .103, .207, .31):
    box("Bonnet intake vane", (x, -2.003, .635),
        (.011, .032, .058), v.DARK, .003)
for y, sign in [(-2.116, -1), (2.049, 1)]:
    rotation = (math.pi / 2, 0, 0 if sign < 0 else math.pi)
    box("Registration plate holder", (0, y - sign * .007, .525),
        (.508, .023, .122), v.RUBBER, .009)
    box("Rear registration plate" if sign > 0 else "Registration plate", (0, y, .525), (.488, .024, .108), cream, .007)
    box("Registration country band", (sign * .219, y + sign * .012, .525),
        (.043, .005, .101), v.POLICE_BLUE, .003)
    for label, lettering, x, z, size, finish in [
        ("Registration", "FA 608", .147, .497, .077, v.DARK),
        ("Country code", "S", .229, .492, .028, cream),
    ]:
        text = v.text_obj(label, lettering, (sign * x, y + sign * .016, z),
                          size, finish, root=root, flat=True)
        text.rotation_euler = rotation
    for x in (-.178, .198):
        fastener = v.cylinder("Registration plate fastener",
                              (-sign * x, y + sign * .013, .563),
                              .004, .003, v.METAL, False, 12, root)
        fastener.rotation_euler.x = math.pi / 2
for x in (-.154, .154):
    box("Rear plate lamp housing", (x, 2.047, .597),
        (.084, .036, .025), v.DARK, .005)
    box("Rear plate lamp diffuser", (x, 2.060, .589),
        (.069, .019, .010), cream, .002)
badge = v.text_obj("Multum hatch badge","MULTUM",(.208,2.008,.842),.086,
                   v.METAL,root=root,flat=True)
badge.rotation_euler = (math.pi/2,0,math.pi)
badge_outline = [(-1, -.60), (-.77, -1), (.77, -1), (1, -.60),
                 (1, .60), (.77, 1), (-.77, 1), (-1, .60)]
v.profile_loft("Fait badge bezel", [
    [(x * width, y, 1.044 + z * height) for x, z in badge_outline]
    for y, width, height in [(-1.407, .063, .043), (-1.429, .063, .043), (-1.435, .057, .037)]
], v.METAL, root)
badge_enamel = v.material("Fait midnight blue enamel", (.022, .047, .085), .17, .29)
v.profile_loft("Fait enamel badge", [
    [(x * .052, y, 1.044 + z * .032) for x, z in badge_outline]
    for y in (-1.433, -1.439)
], badge_enamel, root)
logo = v.text_obj("Fait badge lettering", "FAIT", (-.040, -1.442, 1.030), .034,
                  cream, root=root, compact=True)
logo.rotation_euler = (math.pi / 2, 0, 0)
v.profile_loft("Radio antenna rubber foot", [
    [(width*math.cos(angle), -.235+depth*math.sin(angle), z)
     for angle in (step*math.tau/24 for step in range(24))]
    for z, width, depth in ((1.780,.047,.079),(1.802,.047,.077),
                            (1.824,.036,.061),(1.837,.022,.042))
], v.RUBBER, root)
rod("Antenna mast collar",(0,-.224,1.826),(0,-.200,1.874),.014,v.METAL)
rod("Antenna lower mast",(0,-.203,1.868),(0,-.066,2.052),.0085,v.DARK)
rod("Antenna upper mast",(0,-.068,2.049),(0,.115,2.268),.0055,v.DARK)
rod("Antenna capped tip",(0,.110,2.262),(0,.119,2.273),.007,v.RUBBER)
for x, length in [(-.625, .535), (.055, .540)]:
    spindle = v.cylinder("Windscreen wiper spindle", (x, -1.270, 1.156),
                         .022, .024, v.RUBBER, False, 24, root)
    spindle.rotation_euler.x = .62
    blade_start = (x + .045, -1.216, 1.193)
    blade_end = (x + length, -1.185, 1.227)
    blade_center = Vector(blade_start).lerp(Vector(blade_end), .47)
    rod("Windscreen wiper arm", (x, -1.283, 1.164), blade_center,
        .009, v.DARK)
    rod("Windscreen wiper blade rail", blade_start, blade_end, .010, v.DARK)
    rod("Windscreen wiper rubber edge",
        Vector(blade_start) + Vector((0, .010, -.007)),
        Vector(blade_end) + Vector((0, .010, -.007)), .007, v.RUBBER)
# Carry both sides of the hatch gap across the shoulder below the rear glass.
hatch_right = [
    (0, .620), (.540, .620), (.567, .623), (.593, .640),
    (.608, .666), (.624, .835), (.632, .943), (.636, 1.001), (.630, 1.043),
]
hatch_outline = [(-x, z) for x, z in reversed(hatch_right[1:])] + hatch_right
hatch_samples = []
for start, end in zip(hatch_outline, hatch_outline[1:]):
    steps = max(1, math.ceil(math.dist(start, end) / .014))
    hatch_samples.extend(Vector(start).lerp(Vector(end), step / steps) for step in range(steps))
hatch_samples.append(hatch_outline[-1])
hatch_points = []
for x, z in hatch_samples:
    hit, point, _, _ = body_surface.ray_cast(Vector((x, 2.2, z)), Vector((0, -1, 0)))
    if not hit:
        raise ValueError(f"Hatch seam misses body at {x:.3f}, {z:.3f}")
    hatch_points.append((x, point.y + .001, z))
v.pipe("Hatch shut line", hatch_points, .003, v.RUBBER, root)
box("Hatch release recess", (0, 2.003, .722), (.237, .029, .054), v.RUBBER, .013)
box("Hatch release grip", (0, 2.020, .731), (.190, .015, .025), paint, .007)

box("Centre stop light housing", (0, 1.851, 1.571),
    (.395, .038, .043), v.DARK, .010)
stop_lens_sections = [(-.174, 0.0, .67)]
for rib in range(18):
    for phase, relief in [(.12, 0.0), (.52, .0012), (.89, 0.0)]:
        stop_lens_sections.append((.348 * ((rib + phase) / 18 - .5), relief, 1.0))
stop_lens_sections.append((.174, 0.0, .67))
v.profile_loft("Centre brake lamp", [
    [(x, y - .004 * (x / .174) ** 2 + relief, 1.571 + z * height)
     for y, z in [(1.865, -.010), (1.874, -.012), (1.880, -.008),
                  (1.880, .008), (1.874, .012), (1.865, .010)]]
    for x, relief, height in stop_lens_sections
], v.TAIL_LAMP, root)

heater_trace = v.material("Muted copper rear window traces", (.147, .093, .070), .25, .53)
rear_glazing = glasshouse.evaluated_get(bpy.context.evaluated_depsgraph_get())
heater_terminals = [[], []]
for row, half_width in enumerate((.604, .626, .642, .651, .652, .649, .640, .623, .592)):
    z = 1.137 + row * .045
    trace = []
    for step in range(25):
        x = half_width * (step / 12 - 1)
        hit, point, _, _ = rear_glazing.ray_cast(Vector((x, 2.1, z)), Vector((0, -1, 0)))
        if not hit:
            raise ValueError(f"Rear defroster trace misses glass at {x:.3f}, {z:.3f}")
        trace.append(point + Vector((0, .0016, 0)))
    v.pipe("Rear window heater trace", trace, .00125, heater_trace, root)
    heater_terminals[0].append(trace[0])
    heater_terminals[1].append(trace[-1])
for terminals in heater_terminals:
    v.pipe("Rear window heater bus bar", terminals, .0027, heater_trace, root)
    box("Rear defroster terminal", terminals[2], (.015, .005, .014), heater_trace, .002)

pivot = v.cylinder("Rear wiper spindle", (.253, 1.881, 1.140),
                   .031, .029, v.RUBBER, False, 24, root)
pivot.rotation_euler.x = math.pi / 2
rod("Rear wiper arm", (.253, 1.903, 1.140), (-.041, 1.905, 1.235), .013, v.DARK)
rod("Rear wiper blade rail", (-.322, 1.899, 1.255), (.176, 1.899, 1.220), .012, v.DARK)
rod("Rear wiper rubber edge", (-.322, 1.885, 1.249), (.176, 1.885, 1.214), .009, v.RUBBER)

# The panoramic cabin exposes the central instrument pod and individual seats.
dash_finish = v.material("Multum blue-grey dashboard plastic", (.067, .099, .115), .04, .63)
cloth = v.material("Multum slate seat cloth", (.074, .116, .153), 0, .88)
# Pack a repeating woven insert so the fabric is visible in the exported GLB.
weave_size = 128
weave = bpy.data.images.new("Multum woven seat insert", width=weave_size,
                            height=weave_size, alpha=False)
weave_pixels = []
for y in range(weave_size):
    for x in range(weave_size):
        stripe = (.027 if x % 32 in range(5, 12) else 0)
        stitch = .016 if (x + 2*(y//3)) % 6 < 3 else -.010
        check = .017 if y % 16 < 5 and x % 32 in range(4, 17) else 0
        weave_pixels.extend((.208+stripe+stitch+check,.279+stripe+stitch+check,
                             .343+stripe+stitch+check,1.0))
weave.pixels.foreach_set(weave_pixels)
weave.pack()
cloth_nodes = cloth.node_tree.nodes
cloth_texture = cloth_nodes.new("ShaderNodeTexImage")
cloth_texture.image = weave
cloth_shader = next(node for node in cloth_nodes if node.type == "BSDF_PRINCIPLED")
cloth.node_tree.links.new(cloth_texture.outputs["Color"],cloth_shader.inputs["Base Color"])
bolster = v.material("Multum charcoal seat bolster", (.033, .045, .059), 0, .83)
box("Cabin carpet", (0, .39, .755), (1.23, 2.33, .035), bolster, .012)
box("Rounded dashboard", (0, -.995, 1.092), (1.51, .47, .24), dash_finish, .090)
box("Central instrument hood", (0, -.917, 1.224), (.49, .274, .164), dash_finish, .063)
box("Central instrument face", (0, -.769, 1.222), (.395, .026, .111), v.DARK, .009)
for x in (-.116, 0, .116):
    dial = v.cylinder("Central instrument dial", (x, -.750, 1.222),
                      .043, .014, v.METAL, False, 24, root)
    dial.rotation_euler.x = math.pi / 2
    dial_face = v.cylinder("Central instrument dial face", (x, -.741, 1.222),
                           .035, .010, v.DARK, False, 24, root)
    dial_face.rotation_euler.x = math.pi / 2
    needle = box("Instrument needle", (x, -.733, 1.222), (.004, .005, .050), v.PAINT_WHITE, .001)
    needle.rotation_euler.y = .62
for side in (-1, 1):
    x = side*.584
    box("Dashboard air vent bezel", (x, -.752, 1.115), (.235, .048, .098), v.DARK, .017)
    for z in (1.085, 1.104, 1.123, 1.142):
        box("Dashboard air vent blade", (x, -.725, z), (.193, .018, .008), dash_finish, .002)

# The shift lever rises from a moulded pod on the fascia, beside the wheel.
box("Shift console pod",(.196,-.758,1.034),(.232,.180,.135),dash_finish,.039)
boot_rings = [
    (1.082,-.710,.082,.062), (1.097,-.704,.077,.055),
    (1.104,-.699,.062,.047), (1.112,-.694,.066,.049),
    (1.121,-.689,.048,.036), (1.129,-.684,.052,.037),
    (1.138,-.678,.034,.027), (1.146,-.674,.024,.021),
]
boot_angles = [i*math.tau/24 for i in range(24)]
v.profile_loft("Shift console pleated boot", [
    [(.196+rx*math.cos(angle),y+ry*math.sin(angle),z) for angle in boot_angles]
    for z,y,rx,ry in boot_rings
],v.RUBBER,root,unwrap=True)
rod("Shift console steel lever",(.196,-.677,1.134),(.196,-.651,1.193),.012,v.METAL)
v.profile_loft("Shift console gear knob", [
    [(.196+r*math.cos(angle),-.651+r*.87*math.sin(angle),z) for angle in boot_angles]
    for z,r in ((1.173,.019),(1.182,.035),(1.212,.037),(1.226,.025))
],v.DARK,root,unwrap=True)
for x in (.184,.196,.208):
    rod("Shift console gear gate",(x,-.659,1.227),(x,-.643,1.227),.0014,v.METAL)
rod("Shift console gear gate",(.184,-.651,1.227),(.208,-.651,1.227),.0014,v.METAL)

box("Climate control panel",(-.205,-.751,1.043),(.373,.055,.116),v.DARK,.018)
for x in (-.329,-.205,-.081):
    dial = v.cylinder("Climate control rotary dial",(x,-.713,1.043),.038,.030,
                      dash_finish,False,24,root)
    dial.rotation_euler.x = math.pi/2
    box("Climate control index",(x,-.696,1.065),(.005,.003,.013),v.PAINT_WHITE,.001)

wheel_centre = (.465, -.694, 1.154)
wheel_tilt = math.radians(67)
rod("Cabin steering column", (wheel_centre[0], -.813, 1.112), wheel_centre, .033, v.DARK)
bpy.ops.mesh.primitive_torus_add(major_segments=40, minor_segments=10,
    location=wheel_centre, rotation=(wheel_tilt, 0, 0), major_radius=.172, minor_radius=.017)
steering = bpy.context.object
steering.name = "Cabin steering rim"
steering.data.materials.append(v.RUBBER)
for face in steering.data.polygons:
    face.use_smooth = True
steering.parent = root
hub = box("Cabin steering hub",wheel_centre,(.159,.046,.110), v.DARK, .017)
hub.rotation_euler.x = wheel_tilt - math.pi / 2
for side in (-1, 1):
    x, y, z = wheel_centre
    rod("Cabin steering spoke", (x+side*.046, y, z), (x+side*.162, y, z), .018, v.DARK)
buckle_plastic = v.material("Seat belt buckle polymer", (.024,.027,.030),0,.45)
buckle_release = v.material("Seat belt release red", (.65,.024,.021),0,.51)
for row, y in enumerate((-.13, .87)):
    for x in (-.476, 0, .476):
        box("Cabin seat pedestal", (x, y-.095, .853), (.282, .266, .184), v.DARK, .027)
        box("Cabin seat cushion", (x, y-.122, .984), (.408, .386, .137), cloth, .045)
        back = box("Cabin seatback", (x, y+.038, 1.194), (.417, .137, .447), bolster, .052)
        back.rotation_euler.x = -.105
        insert = box("Cabin seatback textile panel", (x, y-.035, 1.202),
                     (.309, .034, .341), cloth, .012)
        insert.rotation_euler.x = back.rotation_euler.x
        for side in (-1, 1):
            rod("Headrest post", (x+side*.067, y+.055, 1.388),
                (x+side*.067, y+.063, 1.472), .009, v.METAL)
        box("Cabin padded headrest", (x, y+.066, 1.488+row*.012),
            (.237, .113, .146), bolster, .040)
        # Mount each receiver next to its cushion, with the stalk rooted at the seat frame.
        inward = 1 if x <= 0 else -1
        buckle_x = x + inward*.227
        buckle_y = y + (.067 if x > 0 else .009)
        rod("Seat belt buckle stalk", (x+inward*.124,y-.032,.889),
            (buckle_x,buckle_y,1.016), .014, v.DARK)
        box("Seat belt buckle housing", (buckle_x,buckle_y,1.037),
            (.041,.046,.069), buckle_plastic,.006)
        box("Seat belt buckle latch opening", (buckle_x,buckle_y-.010,1.073),
            (.028,.011,.007), v.DARK,.002)
        box("Seat belt buckle release button", (buckle_x,buckle_y+.010,1.074),
            (.030,.017,.007), buckle_release,.002)

# The parking brake sits outboard of the driver, leaving the middle seat clear.
brake_x = .720
box("Parking brake floor bracket",(.661,-.182,.801),(.168,.198,.039),v.DARK,.013)
box("Parking brake pivot cover",(brake_x,-.173,.842),(.075,.176,.088),dash_finish,.024)
v.cylinder("Parking brake pivot pin",(brake_x,-.151,.857),.013,.079,v.METAL,
           vertices=16,root=root)
v.profile_loft("Parking brake pressed lever", [
    [(brake_x+dx,y,z+dz) for dx,dz in ((-w,-h),(w,-h),(w,h),(-w,h))]
    for y,z,w,h in ((-.139,.856,.011,.016),(-.193,.923,.014,.017),
                    (-.245,1.010,.013,.012),(-.344,1.107,.011,.011))
],v.DARK,root,unwrap=True)
v.profile_loft("Parking brake textured grip", [
    [(brake_x+w*math.cos(angle),y,z+h*math.sin(angle)) for angle in boot_angles]
    for y,z,w,h in ((-.273,1.039,.014,.016),(-.282,1.050,.019,.019),
                    (-.320,1.081,.023,.021),(-.389,1.133,.024,.021),
                    (-.414,1.151,.021,.018),(-.422,1.155,.017,.014))
],v.RUBBER,root,unwrap=True)
release = v.cylinder("Parking brake release button",(brake_x,-.427,1.159),
                     .0095,.016,v.METAL,False,16,root)
release.rotation_euler.x = math.radians(51)

# Unwrap the final shell, including the faces generated by the cuts and bevel.
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=edge.name)
bpy.ops.object.modifier_apply(modifier=normal_finish.name)
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.uv.smart_project(island_margin=.008)
bpy.ops.object.mode_set(mode="OBJECT")

uv_parts = [part for part in root.children_recursive
            if part.type == "MESH" and not part.data.uv_layers]
if uv_parts:
    bpy.ops.object.select_all(action="DESELECT")
    for part in uv_parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = uv_parts[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
v.export_vehicle(root,"multum.glb")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR)/"Multum.blend"))
