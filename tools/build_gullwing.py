"""Build the silver gullwing coupe and its transparent gallery thumbnail."""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body

ROOT = Path(__file__).resolve().parents[1]
v.clear_scene()
root = bpy.data.objects.new("Merseda SLS", None)
bpy.context.collection.objects.link(root)
silver = v.material("Liquid silver enamel", (.36, .385, .42), .61, .235)
chrome = v.material("Polished aluminum", (.74, .78, .81), .65, .22)
glass = v.material("Smoked coupe glazing", (.048, .092, .115), .19, .15)
next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .42
leather = v.material("Cognac leather", (.37, .16, .067), 0, .47)
reverse_finish = v.material("Reverse lamp clear", (.68, .73, .77), .14, .25)


def box(name, pos, size, mat, bevel=.012, parent=root):
    obj = v.cube(name, pos, size, mat, min(bevel, .45 * min(size)), parent)
    obj.matrix_parent_inverse = Matrix.Identity(4)
    return obj


def panel(name, outline, thickness, finish, parent=root):
    offset = Vector(thickness)
    outer = [Vector(point) for point in outline]
    return v.profile_loft(name, [outer, [p + offset for p in outer]], finish, parent, unwrap=True)


body = v.mesh_from_rings("Sculpted aluminum body", [
    (-2.30,.62,.275,.59,.67),(-2.26,.77,.22,.634,.715),
    (-2.18,.856,.188,.675,.762),(-1.99,.909,.172,.755,.815),
    (-1.67,.959,.164,.858,.858),(-1.43,.976,.158,.898,.875),
    (-1.15,.956,.160,.861,.889),(-.83,.910,.169,.823,.905),
    (-.51,.902,.169,.816,.908),(-.32,.902,.169,.806,.879),
    (.46,.920,.163,.824,.882),(.91,.953,.167,.868,.892),
    (1.25,.981,.176,.904,.905),(1.48,.976,.194,.908,.916),
    (1.79,.944,.205,.864,.888),(2.032,.883,.224,.800,.843),
    (2.185,.805,.262,.728,.778),(2.245,.711,.307,.690,.749),
], silver, root, .020)


def body_shut_line(name, half_outline):
    outline = half_outline + [(-x, y) for x, y in reversed(half_outline[1:-1])]
    seam = []
    for (x0, y0), (x1, y1) in zip(outline, outline[1:] + outline[:1]):
        steps = max(1, math.ceil(math.hypot(x1 - x0, y1 - y0) / .018))
        for step in range(steps):
            t = step / steps
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            hit, point, _, _ = body.ray_cast((x, y, 2), (0, 0, -1))
            if not hit:
                raise ValueError(f"{name} misses body at {x:.3f}, {y:.3f}")
            seam.append((x, y, point.z + .0012))
    v.pipe(name, seam + seam[:1], .0027, v.DARK, root)


# Project the panel gaps onto the curved body before cutting other openings.
body_shut_line("Gullwing hood shut line", [
    (0, -2.015), (.35, -2.008), (.55, -1.978), (.651, -1.909),
    (.693, -1.752), (.728, -1.411), (.721, -.885), (.687, -.524),
    (.620, -.418), (.43, -.383), (0, -.371),
])
body_shut_line("Gullwing trunk shut line", [
    (0, 1.49), (.33, 1.485), (.53, 1.47), (.601, 1.492),
    (.637, 1.553), (.658, 1.661), (.643, 1.846), (.604, 2.047),
    (.56, 2.118), (.495, 2.154), (.31, 2.169), (0, 2.174),
])


def cut(cutter):
    bpy.context.view_layer.objects.active = body
    modifier = body.modifiers.new("Body opening", "BOOLEAN")
    modifier.object = cutter
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


# The passenger cell is open down to the high structural sills.
cut(box("Cabin cutter", (0,.400,.870), (2.2,1.30,.980), v.DARK, .06))
for axle in (-1.42, 1.26):
    cut(v.cylinder("Wheel opening cutter", (0,axle,.345), .391, 2.4, v.DARK, True, 64, root))
box("Cabin floor", (0,.37,.291), (1.48,1.38,.11), v.DARK, .045)
for side in (-1,1):
    box("Brushed door sill", (side*.756,.39,.389), (.24,1.18,.06), silver, .030)
    box("Seat cushion", (side*.372,.48,.475), (.47,.44,.125), leather, .061)
    seat = box("Bolstered seat back", (side*.372,.70,.713), (.47,.16,.52), leather, .064)
    seat.rotation_euler.x = -.14
    box("Head restraint", (side*.372,.743,1.006), (.237,.144,.178), leather, .050)
box("Transmission tunnel", (0,.37,.446), (.234,1.28,.205), v.DARK, .073)
box("Instrument dashboard", (0,-.205,.817), (1.40,.28,.19), v.DARK, .063)
wheel_center = (.37,-.028,.889)
wheel_circle = [(wheel_center[0]+.154*math.cos(a),wheel_center[1],wheel_center[2]+.154*math.sin(a))
                for a in (math.tau*n/36 for n in range(37))]
v.pipe("Steering wheel rim", wheel_circle, .016, v.DARK, root)
box("Steering hub", wheel_center, (.126,.053,.092), v.DARK, .021)
for direction in (-1, 1):
    v.pipe("Horizontal steering spoke",[(.37+direction*.039,-.032,.889),
           (.37+direction*.108,-.031,.889),(.37+direction*.149,-.029,.906)],
           .018, v.DARK, root)
v.pipe("Lower steering spoke", [(.37,-.032,.863),(.37,-.030,.744)], .015, chrome, root)
for center_x in (.298,.442):
    for name, radius, y, finish in (("Instrument bezel",.059,-.065,chrome),
                                     ("Instrument dial",.051,-.054,v.BLACK)):
        gauge = v.cylinder(name,(center_x,y,.930),radius,.014,finish,False,32,root)
        gauge.rotation_euler.x = math.pi/2
    for tick in range(9):
        angle = math.radians(-40+tick*32)
        v.pipe("Instrument graduation", [(center_x+r*math.cos(angle),-.045,.930+r*math.sin(angle))
               for r in (.039,.046)],.0019,v.PAINT_WHITE,root)
    pointer = bpy.data.objects.new("SpeedometerNeedle" if center_x > .37 else "TachometerNeedle", None)
    bpy.context.collection.objects.link(pointer)
    pointer.parent = root
    pointer.location = (center_x,-.044,.930)
    v.pipe("Instrument pointer",[(0,0,0),(.025,0,-.020)],.002,v.PAINT_RED,pointer)


for name, points in [
    ("Raked windscreen", [(-.748,-.382,.892),(.748,-.382,.892),(.552,.168,1.213),(-.552,.168,1.213)]),
    ("Curved backlight", [(.649,1.436,.929),(-.649,1.436,.929),(-.506,.922,1.231),(.506,.922,1.231)]),
]:
    panel(name, points, (0,0,-.009), glass)
    v.pipe(name+" frame", points+points[:1], .028, silver, root)

# Shared longitudinal stations keep the closed wings flush with the crown.
# Each row gives the fore-aft position, hinge height, gutter width and height.
roof = [
    (.168, 1.218, .553, 1.214), (.225, 1.239, .574, 1.222),
    (.300, 1.254, .590, 1.231), (.402, 1.266, .601, 1.238),
    (.528, 1.271, .605, 1.241), (.654, 1.268, .604, 1.240),
    (.765, 1.259, .599, 1.236), (.842, 1.249, .584, 1.233),
    (.896, 1.238, .556, 1.231), (.927, 1.232, .527, 1.229),
]
v.profile_loft("Fixed central roof spine", [
    [(-.287,y,z-.030),(-.287,y,z),(-.15,y,z+.006),(0,y,z+.008),
     (.15,y,z+.006),(.287,y,z),(.287,y,z-.030),(0,y,z-.022)]
    for y,z,_,_ in roof
], silver, root, unwrap=True)
for side, label in ((-1,"Left"),(1,"Right")):
    # All door fittings and the glazing share the roof hinge and move as one assembly.
    pivot = bpy.data.objects.new(label+"GullwingHinge", None)
    bpy.context.collection.objects.link(pivot)
    pivot.parent = root
    pivot.location = (side*.287,.55,1.25)

    def local(points):
        return [Vector((side*x,y,z))-pivot.location for x,y,z in points]

    def door_panel(name, points, thickness, finish):
        return panel(label+" "+name, local(points), thickness, finish, pivot)

    def shoulder(y, z, width, gutter):
        # Roll the outer edge down to the glazing and return under the skin.
        span = width - .290
        drop = z - gutter
        return local([(.290,y,z-.026), (.290,y,z), (.290+.45*span,y,z-.22*drop),
                      (.290+.78*span,y,z-.49*drop), (width-.012,y,gutter+.005),
                      (width,y,gutter), (width-.004,y,gutter-.019),
                      (width-.032,y,gutter-.023)])

    v.profile_loft(label+" roof skin", [shoulder(*row) for row in roof], silver, pivot, unwrap=True)
    window = [(.866,-.220,.816), (.865,.988,.834)]
    window.extend((width,y,gutter) for y,_,width,gutter in reversed(roof))
    door_panel("door window", window, (-side*.012,0,0), glass)
    edges = local(window + window[:1])
    v.pipe(label+" window gasket", edges, .018, v.DARK, pivot)
    v.profile_loft(label+" sculpted door skin", [
        local([(x-.052,y,.389),(x-.015,y,.382),(x,y,.429),(x+.014,y,.580),
               (x+.008,y,.741),(x-.050,y,top),(x-.088,y,top-.015),(x-.082,y,.418)])
        for y,x,top in ((-.242,.865,.807),(-.182,.897,.820),(.220,.904,.821),
                        (.649,.924,.831),(.980,.947,.837),(1.030,.915,.827))
    ], silver, pivot, unwrap=True)
    box(label+" flush door handle", local([(.926,.720,.665)])[0], (.019,.157,.030), chrome, .010, pivot)
    box(label+" mirror stem", local([(.862,-.112,.847)])[0], (.18,.066,.049), v.DARK, .014, pivot)
    box(label+" mirror", local([(.991,-.131,.882)])[0], (.199,.173,.081), silver, .037, pivot)
    box(label+" mirror glass", local([(.992,-.047,.882)])[0], (.146,.008,.054), v.GLASS_HI, .014, pivot)
    panel("Rear roof pillar", [(side*.527,.927,1.229),(side*.663,1.438,.929),
                              (side*.879,1.279,.866),(side*.864,1.013,.833)],
          (-side*.016,0,0), silver)

# Recessed-looking fascia contours follow the rounded nose and broad rear.
# Separate the return faces from the painted surfaces at tight folds.
for part in root.children_recursive:
    if part.name.endswith(("roof spine", "roof skin", "sculpted door skin")):
        part.data.set_sharp_from_angle(angle=math.radians(42))


def fascia(name, stations, direction, finish, depth=.022, fit=None):
    def face_y(x, y, z):
        return fit(x, y, z) if fit else y
    return v.profile_loft(name, [
        [(x,face_y(x,y,low)-direction*depth,low),(x,face_y(x,y,low),low),
         (x,face_y(x,y,high),high),(x,face_y(x,y,high)-direction*depth,high)]
        for x,y,low,high in stations
    ], finish, root, unwrap=True)


bpy.context.view_layer.update()
body_surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())


def nose_y(x, y, z):
    hit, point, _, _ = body_surface.ray_cast((x,-4,z),(0,1,0))
    return min(y,point.y-.009) if hit else y


def rear_y(x, y, z):
    hit, point, _, _ = body_surface.ray_cast((x,4,z),(0,-1,0))
    return point.y+.014 if hit else y


grille = [(-.575,-2.252,.470,.561),(-.504,-2.284,.420,.602),
          (-.330,-2.310,.398,.625),(0,-2.319,.394,.632),
          (.330,-2.310,.398,.625),(.504,-2.284,.420,.602),(.575,-2.252,.470,.561)]
fascia("Wide black radiator grille", grille, -1, v.BLACK)
for row in (.23,.43,.63,.83):
    v.pipe("Radiator grille louver", [(x,y-.007,lo+(hi-lo)*row) for x,y,lo,hi in grille],
           .0045, v.DARK, root)
v.pipe("Polished horizontal grille bar", [(x,y-.011,lo+(hi-lo)*.50) for x,y,lo,hi in grille],
       .014, chrome, root)
emblem = [(math.cos(a)*.082,-2.345,.515+math.sin(a)*.082)
          for a in (n*math.tau/36 for n in range(37))]
v.pipe("Grille emblem ring", emblem, .007, chrome, root)
v.pipe("Grille emblem chevron", [(-.050,-2.354,.492),(0,-2.354,.552),(.050,-2.354,.492)], .006, chrome, root)
fascia("Central splitter vent", [(-.56,-2.236,.258,.303),(0,-2.290,.229,.318),(.56,-2.236,.258,.303)], -1, v.BLACK)
for side in (-1,1):
    housing = [(side*x,y,lo,hi) for x,y,lo,hi in
               ((.595,-2.279,.586,.624),(.695,-2.256,.581,.677),(.798,-2.167,.625,.753),
                (.853,-2.071,.693,.782),(.861,-2.002,.751,.785))]
    v.profile_loft("Swept headlight housing", [
        [(x,nose_y(x,y,z)+depth,z) for z,depth in
         ((lo,.018),(lo,0),(hi,0),(hi,.018))]
        for x,y,lo,hi in housing
    ],v.BLACK,root)
    v.pipe("Headlight lens",[(x,nose_y(x,y,lo+.018)-.011,lo+.018) for x,y,lo,_ in housing],.009,v.HEADLAMP,root)
    v.pipe("Front amber indicator",[(x,nose_y(x,y,hi-.010)-.010,hi-.010)
           for x,y,_,hi in housing[2:]],.006,v.PAINT_YELLOW,root)
    projector = v.cylinder("Headlight projector",(side*.746,-2.223,.665),.031,.018,chrome,False,24,root)
    projector.rotation_euler.x = math.pi/2.5
    fascia("Outer brake cooling intake", [(side*x,y,lo,hi) for x,y,lo,hi in
           ((.639,-2.261,.371,.455),(.726,-2.233,.356,.469),(.805,-2.178,.389,.455))], -1,v.BLACK,.04)
    panel("Fender gill",[(side*.939,-.805,.683),(side*.934,-.548,.699),(side*.930,-.530,.464),
                        (side*.935,-.674,.475)],(-side*.075,0,0),v.BLACK)
    for z in (.527,.607):
        v.pipe("Fender gill bright blade", [(side*.947,-.756,z),(side*.947,-.506,z+.008)],.009,chrome,root)
    bonnet_vent = [(side*.39,-.778,.952),(side*.55,-.774,.929),(side*.523,-.536,.935),(side*.375,-.556,.951)]
    panel("Bonnet heat extractor",bonnet_vent,(0,0,-.031),v.DARK)
    for y in (-.728,-.670,-.612):
        v.pipe("Bonnet extractor slat",[(side*.397,y,.953),(side*.532,y,.935)],.007,chrome,root)
    tail = [(side*x,y,lo,hi) for x,y,lo,hi in
            ((.366,2.247,.664,.711),(.522,2.248,.648,.736),(.735,2.183,.660,.752),(.826,2.099,.689,.756))]
    fascia("Slim tail lamp housing",tail,1,v.BLACK,.026,rear_y)
    for name, height in (("Tail lamp position lens", .69), ("Tail lamp brake lens", .43)):
        v.pipe(name, [(x,rear_y(x,y,lo+(hi-lo)*height)+.007,lo+(hi-lo)*height) for x,y,lo,hi in tail],
               .007, v.TAIL_LAMP, root)
    v.pipe("Reversing lens", [(x,rear_y(x,y,lo+.014)+.007,lo+.014) for x,y,lo,_ in tail[:2]],
           .006, reverse_finish, root)
    v.pipe("Rear indicator lens",[(x,rear_y(x,y,lo+.011)+.007,lo+.011) for x,y,lo,_ in tail[1:]],.006,v.PAINT_YELLOW,root)
    fascia("Bright exhaust surround",[(side*x,y,lo,hi) for x,y,lo,hi in
            ((.47,2.22,.310,.364),(.55,2.21,.290,.379),(.70,2.179,.291,.371),(.757,2.140,.318,.358))],1,chrome,.033,lambda x,y,z: rear_y(x,y,.355)+.011)
    fascia("Exhaust outlet",[(side*x,y,lo,hi) for x,y,lo,hi in
            ((.515,2.228,.319,.356),(.564,2.216,.313,.366),(.680,2.192,.312,.358),(.72,2.165,.326,.349))],1,v.BLACK,.020,lambda x,y,z: rear_y(x,y,.355)+.026)
fascia("High brake lamp surround", [
    (-.183, .980, 1.204, 1.216), (-.153, .985, 1.202, 1.224),
    (0, .992, 1.208, 1.230), (.153, .985, 1.202, 1.224), (.183, .980, 1.204, 1.216),
], 1, v.BLACK, .014)
fascia("Centre brake lamp", [
    (-.166, .983, 1.208, 1.215), (-.137, .989, 1.206, 1.221),
    (0, .996, 1.212, 1.227), (.137, .989, 1.206, 1.221), (.166, .983, 1.208, 1.215),
], 1, v.TAIL_LAMP, .007).location.y += .002
# Wrap the lower valance around both outlets, below the sensor row.
graphite = v.material("Satin graphite", (.034, .039, .046), .22, .39)
valance = [(0, .262, .392), (.30, .270, .392), (.43, .273, .416),
           (.55, .270, .424), (.70, .275, .409), (.76, .296, .397), (.79, .331, .376)]
fascia("Rear diffuser", [(sign * width, 2.2, low, high) for sign in (-1, 1)
                         for width, low, high in (reversed(valance[1:]) if sign < 0 else valance)], 1, graphite, .045,
       lambda x, y, z: rear_y(x, y, max(z, .355)) - .008)
for x in (-.32, -.13, .13, .32):
    v.profile_loft("Diffuser strake", [
        [(u, 2.10, .242), (u, 2.195, .226), (u, 2.267, .278),
         (u, 2.267, .347), (u, 2.10, .340)]
        for u in (x - .007, x + .007)
    ], graphite, root, unwrap=True)
fascia("Registration recess", [
    (-.29, 2.25, .495, .562), (-.235, 2.25, .426, .581),
    (0, 2.25, .416, .586), (.235, 2.25, .426, .581), (.29, 2.25, .495, .562)
], 1, graphite, .022, rear_y)
# Set each painted sensor face against the local bumper tangent.
for x, z in ((-.76, .465), (-.35, .483), (.35, .483), (.76, .465)):
    hit, point, normal, _ = body_surface.ray_cast((x, 4, z), (0, -1, 0))
    if not hit:
        raise ValueError(f"Rear parking sensor misses bumper at {x}, {z}")
    for name, radius, depth, offset, finish in (
        ("Rear parking sensor seal", .012, .003, .0015, v.DARK),
        ("Rear parking sensor face", .0095, .002, .0037, silver),
    ):
        sensor = v.cylinder(name, point + normal * offset, radius, depth, finish,
                            axis_x=False, vertices=20, root=root, bevel_segments=0)
        sensor.rotation_euler = normal.to_track_quat("Z", "Y").to_euler()
box("Rear number plate",(0,2.258,.493),(.405,.028,.108),v.PAINT_WHITE,.010)
box("Front number plate",(0,-2.314,.348),(.405,.048,.087),v.PAINT_WHITE,.008)
for label, direction, y, z in (("Front", -1, -2.340, .328), ("Rear", 1, 2.274, .470)):
    number = v.text_obj(label+" registration number", "AXL 197", (0,y,z),
                        .054, v.BLACK, root=root, flat=True)
    number.rotation_euler = (math.pi/2,0,math.pi if direction > 0 else 0)
    relief = number.modifiers.new("Embossed lettering", "SOLIDIFY")
    relief.thickness = .0035
    bpy.ops.object.modifier_apply(modifier=relief.name)
    unwrap_body(number)
    xs = [vertex.co.x for vertex in number.data.vertices]
    number.location.x = direction * (min(xs)+max(xs))*.5

# Cutouts and capped trim need fresh UV islands after the shapes are final.
bpy.ops.object.select_all(action="DESELECT")
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.modifier_apply(modifier="Controlled body edge highlights")
unwrap_body(body)
bpy.ops.object.select_all(action="DESELECT")
trim = [part.name for part in root.children_recursive if part.type == "CURVE"]
for name in trim:
    bpy.data.objects[name].select_set(True)
bpy.context.view_layer.objects.active = bpy.data.objects[trim[0]]
bpy.ops.object.convert(target="MESH")
for part in root.children_recursive:
    if part.type == "MESH" and (part.name in trim or not part.data.uv_layers):
        unwrap_body(part)


# Join only rigid groups with one finish. Leave the gauge pointers, lamps,
# door pivots and rotating components independent for the game.
for names in (("Instrument graduation",), ("Radiator grille louver",),
              ("Bonnet extractor slat", "Fender gill bright blade"),
              ("Rear parking sensor face",), ("Rear parking sensor seal",),
              ("Rear diffuser", "Diffuser strake", "Registration recess"),
              ("Bright exhaust surround",), ("Exhaust outlet",)):
    group = [part for part in root.children if part.name.split(".")[0] in names]
    assert len(group) > 1 and len({part.active_material for part in group}) == 1
    bpy.ops.object.select_all(action="DESELECT")
    # Keep the original islands separate when the meshes share one UV map.
    columns = math.ceil(math.sqrt(len(group)))
    for index, part in enumerate(group):
        tile = Vector((index % columns, index // columns))
        for loop in part.data.uv_layers.active.data:
            loop.uv = (loop.uv * .98 + Vector((.01, .01)) + tile) / columns
        part.select_set(True)
    bpy.context.view_layer.objects.active = bpy.data.objects[names[0]]
    bpy.ops.object.join()


def wheel_parts():
    import subprocess
    import tempfile

    with tempfile.TemporaryDirectory() as work:
        path = Path(work) / "wheel.glb"
        subprocess.run(["bob", "eval", "--strict", "--scene",
                        str(Path(__file__).with_name("gullwing_wheel.pipe")), "--out", str(path)], check=True)
        bpy.ops.import_scene.gltf(filepath=str(path))
    alloy = v.material("Machined alloy", (.69, .72, .76), .62, .25)
    steel = v.material("Brake steel", (.22, .225, .23), .72, .46)
    lacquer = v.material("Caliper lacquer", (.52, .022, .011), .16, .29)
    parts = []
    for key, name, finish in (
        ("Tyre", "Performance tire", v.RUBBER),
        ("Barrel", "Alloy wheel barrel", alloy),
        ("Disc", "Brake disc", steel),
        ("Hub", "Wheel hub", alloy),
        ("Caliper", "Red brake caliper", lacquer),
    ):
        part = bpy.data.objects[key]
        part.data.transform(part.matrix_world)
        part.data.materials.clear()
        part.data.materials.append(finish)
        unwrap_body(part)
        parts.append((name, part.data))
        bpy.data.objects.remove(part, do_unlink=True)

    # Taper the polished front land of each branch into its barrel seat.
    branches = []
    for spoke in range(5):
        for side in (-1, 1):
            rings = []
            for radius, spread, width, depth in ((.058, .17, .009, .131),
                                                  (.14, .18, .015, .118),
                                                  (.259, .235, .012, .132)):
                angle = spoke * math.tau / 5 + side * spread
                radial = Vector((math.cos(angle), math.sin(angle), 0))
                tangent = Vector((-radial.y, radial.x, 0))
                rings.append([radius * radial + x * tangent + Vector((0, 0, depth + z))
                              for x, z in ((-width, -.029), (width, -.029), (width, -.005),
                                           (width - .004, 0), (.004 - width, 0), (-width, -.005))])
            branches.append(v.profile_loft("Branch", rings, alloy, root, unwrap=True))
    bpy.ops.object.select_all(action="DESELECT")
    for branch in branches:
        branch.select_set(True)
    bpy.context.view_layer.objects.active = branches[0]
    bpy.ops.object.join()
    spokes = bpy.context.object
    spokes.data.set_sharp_from_angle(angle=math.radians(32))
    unwrap_body(spokes)
    parts.append(("Alloy wheel forked spokes", spokes.data))
    bpy.data.objects.remove(spokes, do_unlink=True)
    return parts


parts = wheel_parts()
for side in (-1, 1):
    for axle in (-1.42, 1.26):
        for name, data in parts:
            obj = bpy.data.objects.new(name, data)
            bpy.context.collection.objects.link(obj)
            obj.parent = root
            obj.location = (side * .819, axle, .345)
            obj.rotation_euler = (0, side * math.pi / 2, 0)
            if name == "Red brake caliper":
                obj.rotation_euler = (Matrix.Rotation(side * math.pi / 2, 4, 'Y') @
                                      Matrix.Rotation(math.pi / 2, 4, 'Z')).to_euler()

v.export_vehicle(root, "gullwing.glb")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/Gullwing.blend"))

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.render.resolution_x, scene.render.resolution_y = 256, 128
scene.render.resolution_percentage = 100
scene.render.film_transparent = True
scene.render.filepath = str(ROOT/"vehicles/gullwing_thumbnail.png")
scene.world.color = (.30,.30,.30)
for side, label in ((-1,"Left"),(1,"Right")):
    bpy.data.objects[label+"GullwingHinge"].rotation_euler.y = -side * math.radians(67)
bpy.ops.object.camera_add(location=(6.5,-9.5,4.25))
camera = bpy.context.object
camera.rotation_euler = (Vector((0,0,.9))-camera.location).to_track_quat("-Z","Y").to_euler()
camera.data.type, camera.data.ortho_scale = "ORTHO",6.1
scene.camera = camera
for at, power, size in (((0,-5,6),1150,6),((-4,2,5),850,4),((4,4,7),1450,5)):
    bpy.ops.object.light_add(type="AREA",location=at)
    lamp = bpy.context.object
    lamp.rotation_euler = (-lamp.location).to_track_quat("-Z","Y").to_euler()
    lamp.data.energy, lamp.data.size = power,size
bpy.ops.render.render(write_still=True)
