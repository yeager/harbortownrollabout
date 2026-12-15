"""Build a three-axle tipper with a rear-hinged steel body."""
import math
import sys
from array import array
from mathutils import Matrix
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (
    BLACK, DARK, HEADLAMP, METAL, RUBBER, SOURCE_DIR, TAIL_LAMP,
    bpy, clear_scene, cube, cylinder, export_vehicle, material, pipe, profile_loft,
)


def tailgate_wear_finish():
    width,height=512,160
    pixels=array("f")
    for row in range(height):
        z=row/(height-1)
        for column in range(width):
            x=column/(width-1)
            wear_top=.46+.11*math.sin(15*x)+.052*math.sin(52*x)
            abrasion=max(0.0,min(1.0,(wear_top-z)*4))
            mark=(column+int(4*z+2*math.sin(z*8))) % width
            scratch=((mark*131+mark*mark*17)%173)/172
            scratch=(scratch**10)*.19*(.50+.50*math.sin(z*14+mark))
            mottling=.023*math.sin(44*x+z*13)*math.sin(z*25-18*x)
            grit=((column*31+row*53+column*row*7)%29-14)*.0009
            shade=.294+abrasion*.135+scratch+mottling+grit
            pixels.extend((shade*.94,shade,shade*1.044,1.0))
    image=bpy.data.images.new("Tailgate aggregate abrasion",width,height,alpha=False)
    image.pixels.foreach_set(pixels)
    image.pack()
    finish=material("Tailgate abrasion steel",(.16,.18,.20),.52,.62)
    nodes=finish.node_tree.nodes
    texture=nodes.new("ShaderNodeTexImage")
    texture.image=image
    coordinates=nodes.new("ShaderNodeUVMap")
    coordinates.uv_map="TailgateWearUV"
    shader=next(node for node in nodes if node.type=="BSDF_PRINCIPLED")
    finish.node_tree.links.new(coordinates.outputs["UV"],texture.inputs["Vector"])
    finish.node_tree.links.new(texture.outputs["Color"],shader.inputs["Base Color"])
    return finish


def build():
    clear_scene()
    root = bpy.data.objects.new("Harbor Town tipper", None)
    bpy.context.collection.objects.link(root)
    paint = material("Petrol blue cab enamel", (.027, .22, .28), .08, .34)
    steel = material("Dark blue formed steel", (.044, .14, .17), .48, .39)
    glazing = material("Grey blue laminated cab glazing", (.18, .32, .36), .02, .17)
    next(node for node in glazing.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .46
    amber = material("Amber warning lens", (.94, .37, .035), .12, .24)
    reflector_red = material("Red reflector acrylic", (.49, .017, .026), .12, .27)

    def part(name, pos, size, finish, bevel=.035, parent=root):
        mesh = cube(name, pos, size, finish, bevel, parent, bevel_segments=2)
        mesh.matrix_parent_inverse = Matrix.Identity(4)
        return mesh

    def round_part(name, pos, radius, depth, finish, parent, *, axis_x=True, vertices=28):
        mesh = cylinder(name, pos, radius, depth, finish, axis_x=axis_x, root=parent, vertices=vertices)
        mesh.matrix_parent_inverse = Matrix.Identity(4)
        return mesh

    def cab_mural(side):
        # Flat painted silhouettes in local door coordinates, clear of the chrome trim.
        palette = [(.015, .095, .14), (.05, .41, .39), (.94, .54, .12),
                   (.93, .24, .052), (.98, .86, .61), (.025, .03, .036)]
        shapes = [
            (0, [(0,.08),(.13,.37),(.38,.66),(.58,.38),(.74,.70),(1,.14),(1,.02),(0,.02)]),
            (1, [(0,.04),(.16,.22),(.31,.33),(.51,.16),(.68,.26),(.85,.21),(1,.09),(1,.01),(0,.01)]),
            (2, [(.76 + .105*math.cos(i*math.tau/24), .76 + .18*math.sin(i*math.tau/24)) for i in range(24)]),
            (3, [(.20,.48),(.17,.94),(.34,.74),(.52,.74),(.69,.94),(.66,.48),(.58,.28),(.43,.16),(.28,.28)]),
            (4, [(.21,.48),(.31,.49),(.43,.34),(.55,.49),(.65,.48),(.58,.28),(.43,.16),(.28,.28)]),
            (5, [(.29,.56),(.33,.57),(.34,.51),(.29,.51)]),
            (5, [(.52,.57),(.57,.56),(.57,.51),(.52,.51)]),
            (5, [(.39,.33),(.47,.33),(.43,.265)]),
        ]
        vertices, faces = [], []
        for layer, (_, points) in enumerate(shapes):
            face = list(range(len(vertices), len(vertices) + len(points)))
            area = sum(u * next_v - next_u * v
                       for (u, v), (next_u, next_v) in zip(points, points[1:] + points[:1]))
            faces.append(face if area > 0 else face[::-1])
            vertices.extend((side * (1.182 + layer * .001), -2.88 + side * (u - .5) * 1.78, 1.23 + v * .55)
                            for u, v in points)
        mesh = bpy.data.meshes.new("Fox and hills paint")
        mesh.from_pydata(vertices, [], faces)
        for label, color in zip(("Dusk", "Hills", "Sun", "Fox", "Cream", "Features"), palette):
            name = f"Mural {label}"
            mesh.materials.append(bpy.data.materials.get(name) or material(name, color, .10, .29))
        for polygon, (color, _) in zip(mesh.polygons, shapes):
            polygon.material_index = color
        mesh.update()
        # Project the thin painted layers onto the actual pressed side panel.
        from mathutils import Vector
        for layer, polygon in enumerate(mesh.polygons):
            for index in polygon.vertices:
                vertex = mesh.vertices[index]
                hit, point, _, _ = cab_shell.ray_cast(Vector((side*3,vertex.co.y,vertex.co.z)),Vector((-side,0,0)))
                if not hit:raise ValueError('Cab mural misses the formed side panel')
                vertex.co.x = point.x + side*(.002+layer*.001)
        mesh.update()
        mural = bpy.data.objects.new("Fox and hills cab mural", mesh)
        bpy.context.collection.objects.link(mural)
        mural.parent = root

    def wheel_profile(name, side, profile, finish, hub, *, close_ends=True, work_tread=False):
        samples = 144 if work_tread else 48
        rings = []
        for offset, radius in profile:
            ring = []
            for index in range(samples):
                angle = math.tau * index / samples
                depth = 0.0
                if work_tread and abs(offset) >= .061 and radius >= .469:
                    # Stagger the channels outwards across each shoulder.
                    phase = (index + (1 if offset > 0 else 0)) % 4
                    target = 0 if abs(offset) <= .092 else 1
                    depth = .012 if phase == target else 0.0
                tread_radius = radius - depth
                ring.append((side * offset, tread_radius * math.cos(angle), tread_radius * math.sin(angle)))
            rings.append(ring)
        return profile_loft(name, rings, finish, hub, close_ends=close_ends)

    tire_profile = [
        (-.167, .310), (-.174, .406), (-.156, .469), (-.128, .499),
        (-.092, .510), (-.061, .510), (-.057, .502), (-.044, .502),
        (-.040, .510), (.040, .510), (.044, .502), (.057, .502),
        (.061, .510), (.092, .510), (.128, .499), (.156, .469),
        (.174, .406), (.167, .310), (.153, .295), (-.153, .295), (-.167, .310),
    ]

    for side in (-1, 1):
        part("Chassis longitudinal rail", (side * .55, .16, .80), (.20, 7.50, .32), DARK)
    from truck_pressed_panels import lower_cab, roof
    cab_shell = lower_cab(paint, root)
    part("Rear cab floor flange", (0, -1.95, 1.055), (1.86, .35, .095), paint, .042)
    part("Rear cab suspension crossmember", (0, -1.98, .927),
         (1.56, .26, .12), steel, .023)
    for side in (-1, 1):
        x = side * .65
        part("Rear cab suspension saddle", (x, -1.98, .92),
             (.25, .31, .12), DARK, .024)
        round_part("Rear cab rubber isolator", (x, -1.98, 1.012),
                   .094, .085, RUBBER, root, axis_x=False, vertices=24)
        round_part("Rear cab mount top plate", (x, -1.98, 1.052),
                   .104, .022, steel, root, axis_x=False, vertices=24)
        for offset in (-.122, .122):
            round_part("Rear cab saddle fastener", (x, -1.98 + offset, .986),
                       .019, .018, METAL, root, axis_x=False, vertices=6)
    roof(paint, root)
    part("Roof spotlight bar", (0, -3.45, 3.36), (1.94, .09, .09), METAL, .035)
    for side in (-1, 1):
        part("Roof bar foot", (side * .82, -3.45, 3.29), (.15, .18, .15), DARK)
        x = side * .82
        round_part("Roof cable gland gasket", (x,-3.308,3.304),
                   .047,.014,RUBBER,root,axis_x=False)
        round_part("Roof cable gland hex body", (x,-3.308,3.325),
                   .032,.041,DARK,root,axis_x=False,vertices=6)
        round_part("Roof cable gland compression cap", (x,-3.308,3.353),
                   .026,.022,RUBBER,root,axis_x=False)
        pipe("Roof spotlight cable", [
            (x,-3.308,3.352), (x,-3.308,3.384), (x,-3.319,3.406),
            (x,-3.343,3.416), (x,-3.371,3.409), (x,-3.393,3.389),
            (x,-3.421,3.369),
        ], .010, RUBBER, root)
    for x in (-.75, -.45, -.15, .15, .45, .75):
        part("Roof spotlight mount", (x, -3.45, 3.41), (.065, .065, .11), DARK)
        for name, y, radius, depth, finish in (
            ("Roof spotlight housing", -3.45, .132, .14, DARK),
            ("Roof spotlight rim", -3.532, .122, .029, METAL),
            ("Roof spotlight lens", -3.550, .103, .019, HEADLAMP),
        ):
            lamp = round_part(name, (x, y, 3.54), radius, depth, finish, root, axis_x=False)
            lamp.rotation_euler.x = math.pi / 2
    part("Dashboard upper pad", (0, -3.56, 2.10), (2.13, .55, .12), DARK)
    for side in (-1, 1):
        part("Cab seat back", (side * .56, -2.47, 2.35), (.48, .17, .65), DARK, .07)
    part("Cab rear steel panel", (0, -1.83, 2.51), (2.31, .20, 1.33), paint)
    from truck_cab_glazing import build as build_cab_glazing
    build_cab_glazing(root, paint, glazing, RUBBER)
    part("Cab sun visor", (0, -3.86, 3.04), (2.23, .33, .10), DARK)
    from truck_bumper_panels import wrapped_panel
    bumper = wrapped_panel("Front bumper", 2.38, -4.10, .71, .99, .28, .125, paint, root)
    apron = wrapped_panel("Lower bumper apron", 2.26, -4.095, .53, .77, .33, .105, paint, root)
    part("Lower air intake", (0, -4.095, .69), (1.64, .044, .17), BLACK, .048)
    for height in (.665, .715):
        part("Lower intake louvre", (0, -4.121, height), (1.49, .022, .018), DARK, .008)
    wrapped_panel("Lower bumper valance", 1.98, -4.10, .47, .57, .34, .095, DARK, root)
    part("Front chassis crossmember", (0, -3.61, .67), (1.40, .24, .23), DARK, .04)
    part("Radiator lower shield", (0, -3.40, .54), (1.03, .70, .07), steel, .027)
    round_part("Front axle beam", (0, -2.77, .51), .075, 1.72, DARK, root)
    part("Front axle centre reinforcement", (0, -2.77, .51), (.53, .22, .18), steel)
    part("Steering tie rod", (0, -2.61, .47), (1.53, .04, .043), METAL, .018)
    for side in (-1, 1):
        x = side * .55
        part("Front bumper support", (x, -3.77, .68), (.18, .50, .16), steel)
        round_part("Cab isolator", (x, -3.47, .97), .124, .14, DARK, root, axis_x=False)
        part("Front leaf spring", (x, -2.77, .63), (.16, 1.12, .08), DARK)
        part("Leaf spring axle clamp", (x, -2.77, .65), (.21, .18, .085), METAL)
        hit, point, _, _ = apron.ray_cast((side*.91,-5,.665),(0,1,0))
        if not hit:
            raise ValueError('Tow cover is outside the formed bumper apron')
        part("Recessed tow cover", (side * .91, point.y-.010, .665), (.18, .031, .10), DARK, .025)
    part("Recessed grille", (0, -3.97, 1.50), (1.53, .11, .78), BLACK, .084)
    for height in (1.22, 1.35, 1.48, 1.61, 1.74):
        part("Grille bar", (0, -4.03, height), (1.35, .04, .043), METAL)
    from truck_headlamp_modules import build as build_headlamp_modules
    build_headlamp_modules(root)
    part("Rear crossmember", (0, 3.93, .70), (2.34, .24, .25), DARK)
    for side in (-1, 1):
        cab_mural(side)
        x = side * 1.15
        part("Silver door stripe", (x, -2.78, 1.87), (.082, 1.92, .091), METAL)
        part("Door handle", (side * 1.19, -2.10, 1.97), (.073, .25, .055), DARK)
        part("Mirror bracket", (side * 1.30, -3.68, 2.38), (.36, .09, .09), DARK)
        part("Mirror housing", (side * 1.46, -3.68, 2.43), (.18, .22, .46), DARK)
        # Follow the molded corner rather than leaving a straight lamp floating
        # over a curved bumper. Keep one named lens per side for the light rig.
        lens_sections = []
        for column in range(17):
            lens_x = side*.97 + (column/16-.5)*.25
            section = []
            for lens_z, offset in ((.896,.002),(.896,-.006),(.902,-.012),
                                   (.958,-.012),(.964,-.006),(.964,.002)):
                hit, point, _, _ = bumper.ray_cast((lens_x,-5,lens_z),(0,1,0))
                if not hit:
                    raise ValueError('Indicator lens is outside the formed bumper')
                section.append((lens_x,point.y+offset,lens_z))
            lens_sections.append(section)
        profile_loft("Front amber indicator",lens_sections,amber,root,unwrap=True)
        part("Amber roof beacon", (side * .87, -3.14, 3.33), (.24, .19, .15), amber)
        part("Rear side reflector housing", (side*1.171,3.925,.734),
             (.032,.201,.081), DARK, .011)
        part("Rear side red reflector", (side*1.190,3.925,.734),
             (.017,.171,.056), reflector_red, .008)
        for y in (3.844, 4.006):
            round_part("Rear side reflector screw", (side*1.201,y,.734),
                       .006,.009,METAL,root,vertices=8)
        part("Rear combination housing", (side * .94, 4.058, .72), (.46, .09, .21), DARK)
        part("Rear brake lens", (side * .98, 4.116, .72), (.21, .04, .14), TAIL_LAMP)
        part("Reversing lens", (side * .80, 4.116, .72), (.11, .04, .14), METAL)
        part("Rear indicator lens", (side * 1.13, 4.116, .72), (.082, .04, .14), amber, .013)
        part("Cab step carrier", (side * .83, -1.93, .78), (.14, .50, .48), DARK)
        for height, offset in ((.63, 1.01), (.84, .98)):
            part("Cab access step", (side * offset, -1.91, height), (.41, .55, .071), METAL)
            for y in (-2.08, -1.97, -1.86, -1.75):
                part("Step grip", (side * offset, y, height + .04), (.30, .031, .018), DARK, .006)
        part("Side underrun guard", (side * 1.11, -.58, .70), (.14, 1.85, .35), METAL)
        for axle in (-2.77, 1.74, 2.96):
            hub = bpy.data.objects.new("Wheel", None)
            bpy.context.collection.objects.link(hub)
            hub.parent = root
            hub.location = (side * 1.02, axle, .51)
            is_front = axle < 0
            outer_tire = wheel_profile("Däck", side, tire_profile, RUBBER, hub,
                                       close_ends=False, work_tread=not is_front)
            if not is_front:
                inner_tire = outer_tire.copy()
                inner_tire.name = "Inner twin tire"
                bpy.context.collection.objects.link(inner_tire)
                inner_tire.location.x = -side * .366
                wheel_profile("Pressed inner twin rim", side, [
                    (-.521, .303), (-.534, .315), (-.547, .304),
                    (-.543, .286), (-.483, .247), (-.483, .104),
                ], METAL, hub)
            dish = .137 if is_front else .103
            wheel_profile("Pressed steel wheel", side, [
                (.078, .305), (.158, .316), (.165, .309), (.162, .287),
                (dish, .249), (dish, .111),
            ], METAL, hub)
            round_part("Raised hub cap", (side * (dish + .016), 0, 0),
                       .115 if is_front else .123, .037 if is_front else .070, DARK, hub)
            for index in range(10):
                angle = math.tau * index / 10
                dy, dz = math.cos(angle), math.sin(angle)
                round_part("Fälghål skuggficka", (side * (dish + .002), .224 * dy, .224 * dz),
                           .025, .010, DARK, hub, vertices=12)
                round_part("Wheel lug nut", (side * (dish + .009), .157 * dy, .157 * dz),
                           .016, .022, METAL, hub, vertices=6)

    exhaust_x, exhaust_y = .94, -1.60
    exhaust_finish = material("Brushed exhaust stainless", (.30,.32,.34), .65,.38)
    profile_loft("Cab exhaust stack", [
        [(exhaust_x + radius*math.cos(i*math.tau/32),
          exhaust_y + radius*math.sin(i*math.tau/32), height)
         for i in range(32)]
        for radius, height in ((.063,1.02),(.063,3.38),(.067,3.42),
                               (.060,3.45),(.048,3.45),(.048,3.29))
    ], exhaust_finish, root, close_ends=False)
    round_part("Exhaust outlet shadow", (exhaust_x,exhaust_y,3.295),
               .048,.012,BLACK,root,axis_x=False)
    # Omit alternating panels to create open slots in the curved shield.
    columns, rows = 15, 24
    vertices = []
    for row in range(rows + 1):
        for column in range(columns + 1):
            angle = math.radians(-115 + 230 * column / columns)
            vertices.append((exhaust_x + .098*math.cos(angle),
                             exhaust_y + .098*math.sin(angle), 1.38 + 1.72*row/rows))
    faces = []
    for row in range(rows):
        for column in range(columns):
            if 1 < row < rows - 2 and row % 2 and 0 < column < columns - 1 and column % 2:
                continue
            index = row*(columns + 1) + column
            faces.append((index,index + 1,index + columns + 2,index + columns + 1))
    mesh = bpy.data.meshes.new("Perforated exhaust heat shield")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(exhaust_finish)
    shield = bpy.data.objects.new("Perforated exhaust heat shield", mesh)
    bpy.context.collection.objects.link(shield)
    shield.parent = root
    shield.modifiers.new("Folded sheet thickness", "SOLIDIFY").thickness = .005
    for height in (1.46, 2.98):
        part("Exhaust shield stay", (exhaust_x,-1.692,height),
             (.101,.166,.067), DARK, .011)
        round_part("Exhaust shield retaining band", (exhaust_x,exhaust_y,height),
                   .101,.037,DARK,root,axis_x=False)

    def tank_ring(y, scale):
        return [(-.825 + .218*scale*math.cos(i*math.tau/32),
                 y, .844 + .273*scale*math.sin(i*math.tau/32))
                for i in range(32)]

    tank_finish = material("Satin aluminum fuel tank", (.34,.37,.39), .65,.37)
    profile_loft("Fuel tank shell", [
        tank_ring(y, scale) for y, scale in
        ((-1.39,.84),(-1.36,.97),(-1.31,1),(.12,1),(.17,.97),(.20,.84))
    ], tank_finish, root)
    for y in (-1.10, -.08):
        part("Fuel tank chassis saddle", (-.660,y,.691),
             (.123,.135,.23), steel, .017)
        for name, width, scale, finish in (
            ("Fuel tank strap rubber liner", .104, 1.018, RUBBER),
            ("Fuel tank retaining strap", .075, 1.033, DARK),
        ):
            profile_loft(name, [tank_ring(y + offset, scale)
                                for offset in (-width*.5,width*.5)],
                         finish, root, close_ends=False)
        part("Fuel tank strap tension block", (-.705,y,1.083),
             (.072,.109,.065), steel, .011)
        round_part("Fuel tank strap fastener", (-.704,y,1.122),
                   .016,.021,METAL,root,axis_x=False,vertices=6)
    round_part("Fuel filler neck", (-.877,-.83,1.122),
               .048,.070,steel,root,axis_x=False)
    round_part("Fuel filler cap", (-.877,-.83,1.166),
               .057,.025,DARK,root,axis_x=False,vertices=16)

    for side in (-1, 1):
        for axle in (1.74, 2.96):
            arch_sections = []
            for step in range(25):
                angle = math.radians(-74 + 148 * step / 24)
                arch_sections.append([
                    (side * x, axle + radius * math.sin(angle), .51 + radius * math.cos(angle))
                    for x, radius in ((.49,.552),(1.22,.552),(1.24,.572),(.49,.579))
                ])
            profile_loft("Rear tandem mudguard", arch_sections, DARK, root)
            for offset in (-.49, .49):
                y = axle + offset
                part("Mudguard stay backing plate", (side*.648,y,.805),
                     (.044,.15,.19), steel, .013)
                round_part("Mudguard tubular stay", (side*.914,y,.806),
                           .027,.55,METAL,root)
                part("Mudguard end clamp", (side*1.170,y,.797),
                     (.094,.10,.055), DARK, .009)
            flap_y = axle + .54
            # Mold the spray channels into the flap so the rubber has one surface.
            flap_stations = [(-.345,0,.027),(-.326,0,.008),(-.306,0,0)]
            for rib in range(-5, 6):
                offset = rib * .052
                flap_stations.extend([(offset-.012,0,0),(offset-.006,.008,0),
                                      (offset+.006,.008,0),(offset+.012,0,0)])
            flap_stations.extend([(.306,0,0),(.326,0,.008),(.345,0,.027)])
            profile_loft("Rear wheel rubber mudflap", [
                [(side*(.86+x),flap_y+y,z) for y,z in (
                    (-.017,.14+rise),(.011,.125+rise),(.018,.135+rise),
                    (.018+rib_height,.171+rise),(.018+rib_height,.660),
                    (.018,.691),(.018,.745),(-.017,.745),
                )]
                for x,rib_height,rise in flap_stations
            ], RUBBER, root, unwrap=True)
            part("Mudflap clamp strip", (side*.86,flap_y+.022,.706),
                 (.63,.025,.047), METAL, .006)
            for x in (.61, .86, 1.11):
                bolt = round_part("Mudflap clamp fastener", (side*x,flap_y+.040,.706),
                                  .011,.012,DARK,root,axis_x=False,vertices=6)
                bolt.rotation_euler.x = math.pi / 2

    bed = bpy.data.objects.new("TipBed", None)
    bpy.context.collection.objects.link(bed)
    bed.parent = root
    bed.location = (0, 3.80, 1.17)
    part("Abrasion resistant floor", (0, -2.60, .16), (2.31, 5.35, .19), DARK, parent=bed)
    part("Sloped cab guard bulkhead", (0, -5.25, .87), (2.39, .18, 1.46), steel, parent=bed)
    gate = bpy.data.objects.new("TipGate", None)
    bpy.context.collection.objects.link(gate)
    gate.parent = bed
    gate.location = (0, .06, 1.13)
    part("Tailgate", (0, 0, -.47), (2.36, .15, .96), steel, parent=gate)
    liner=part("Tailgate internal wear liner",(0,-.078,-.566),
               (2.18,.026,.635),steel,.008,gate)
    liner.data.materials.append(tailgate_wear_finish())
    wear_uv=liner.data.uv_layers.new(name="TailgateWearUV",do_init=False)
    liner.data.uv_layers.active_index=0
    for face in liner.data.polygons:
        if face.normal.y>-.6:
            continue
        face.material_index=1
        for index in face.loop_indices:
            vertex=liner.data.vertices[liner.data.loops[index].vertex_index].co
            wear_uv.uv[index].vector=(.5+vertex.x/2.18,.5+vertex.z/.635)
    for x in (-1.015,-.51,0,.51,1.015):
        for z in (-.844,-.285):
            fastener=round_part("Tailgate wear liner fastener",(x,-.092,z),
                                .019,.009,METAL,gate,axis_x=False,vertices=8)
            fastener.rotation_euler.x=math.pi/2
    # The lower bulb meets the floor edge, while the two side bulbs seat
    # against the rear faces of the side walls. All travel with the gate.
    seal_finish = material("Tailgate compression rubber",(.023,.026,.027),.02,.58)
    profile_loft("Tailgate lower compression seal",[
        [(x,y,z) for y,z in (
            (-.079,-.891),(-.111,-.891),(-.126,-.883),(-.130,-.865),
            (-.115,-.851),(-.082,-.852),(-.077,-.865)
        )] for x in (-1.133,1.133)
    ],seal_finish,gate,unwrap=True)
    part("Tailgate seal lower retaining strip",(0,-.091,-.837),
         (2.20,.029,.028),DARK,.005,gate)
    for side in (-1,1):
        profile_loft("Tailgate side compression seal",[
            [(side*x,y,z) for x,y in (
                (1.097,-.083),(1.101,-.112),(1.118,-.127),(1.142,-.124),
                (1.155,-.110),(1.155,-.076),(1.122,-.074)
            )] for z in (-.887,-.157)
        ],seal_finish,gate,unwrap=True)
        part("Tailgate seal side retaining strip",(side*1.164,-.083,-.526),
             (.025,.025,.707),steel,.005,gate)
        for z in (-.79,-.56,-.33):
            bolt = round_part("Tailgate seal retaining fastener",(side*1.164,-.098,z),
                              .008,.008,METAL,gate,axis_x=False,vertices=6)
            bolt.rotation_euler.x = math.pi/2
    for height in (-.086, -.863):
        part("Tailgate cross rail", (0, .096, height), (2.22, .064, .074),
             steel, .014, gate)
    for x in (-.78, -.26, .26, .78):
        sections = []
        for height, reach in ((-.818, .018), (-.751, .079), (-.209, .079), (-.142, .018)):
            sections.append([
                (x - .059, .066, height), (x + .059, .066, height),
                (x + .038, .075 + reach, height), (x - .038, .075 + reach, height),
            ])
        profile_loft("Tailgate pressed reinforcement", sections, steel, gate)
    for side in (-1, 1):
        part("Tailgate bottom reflector", (side * .824, .135, -.862),
             (.212, .016, .045), amber, .005, gate)
    wear_finishes = [
        material("Exposed abrasion steel", (.083,.135,.147), .47,.52),
        material("Scuffed blue lining", (.063,.139,.155), .46,.46),
        material("Faded blue lining", (.050,.140,.161), .48,.42),
    ]
    for side in (-1, 1):
        x = side * 1.14
        part("Formed steel side", (x, -2.59, .68), (.12, 5.32, .94), steel, parent=bed)
        # Gravel rubs the bottom of the walls and reaches higher near the gate.
        wear_vertices = []
        for station in range(31):
            fraction = station / 30
            y = -5.10 + 5.10 * fraction
            height = .335 + .275 * fraction**1.45
            height += .023 * math.sin(27*fraction + side) + .012 * math.sin(68*fraction)
            wear_vertices.extend((side*1.079, y, .254 + (height-.254)*band)
                                 for band in (0,.55,.84,1))
        wear_faces = []
        for station in range(30):
            for band in range(3):
                start = 4*station + band
                face = (start, start+1, start+5, start+4)
                wear_faces.append(face if side > 0 else tuple(reversed(face)))
        wear_mesh = bpy.data.meshes.new("Tipping body side wear")
        wear_mesh.from_pydata(wear_vertices, [], wear_faces)
        for finish in wear_finishes:
            wear_mesh.materials.append(finish)
        for face in wear_mesh.polygons:
            face.material_index = face.index % 3
        wear_panel = bpy.data.objects.new("Tipping body side wear", wear_mesh)
        bpy.context.collection.objects.link(wear_panel)
        wear_panel.parent = bed
        part("Upper side rail", (x, -2.59, 1.16), (.20, 5.40, .15), paint, parent=bed)
        part("Lower girder", (x, -2.59, .35), (.20, 5.35, .19), steel, parent=bed)
        part("Chassis tipping hinge bracket", (side * .682, 3.80, 1.01),
             (.20, .40, .34), DARK, .028)
        part("Bed tipping hinge lug", (side * .848, -.045, .095),
             (.092, .255, .285), steel, .026, bed)
        round_part("Bed tipping hinge sleeve", (side * .848, 0, 0), .119, .101, steel, bed)
        round_part("Chassis tipping hinge pin", (side * .771, 3.80, 1.17), .062, .303, METAL, root)
        round_part("Tipping hinge pin retainer", (side * .933, 3.80, 1.17),
                   .088, .032, paint, root, vertices=16)
        part("Tailgate hinge stop", (side * 1.137, -.068, 1.126),
             (.116, .260, .137), steel, .017, bed)
        round_part("Tailgate hinge sleeve", (side * 1.080, 0, 0), .070, .124, DARK, gate)
        round_part("Tailgate hinge pin", (side * 1.133, .06, 1.13), .040, .231, METAL, bed)
        for x in (1.021, 1.139):
            ear_profile = [(-.055,-.164),(.057,-.164),(.058,.025),
                           (.032,.065),(-.031,.065),(-.058,.027)]
            profile_loft("Tailgate hinge ear", [
                [(side*(x + offset),y,z) for y,z in ear_profile]
                for offset in (-.018,.018)
            ], steel, gate)
        round_part("Tailgate hinge pin washer", (side*1.256,.06,1.13),
                   .052,.014,DARK,bed)
        part("Tailgate striker bracket", (side*1.184,-.069,.240),
             (.095,.139,.104), steel, .016, bed)
        round_part("Tailgate striker pin", (side*1.213,-.026,.254),
                   .032,.111,METAL,bed)
        # The outboard washer and pin head sit beyond the hook's moving jaw.
        round_part("Tailgate striker thrust washer", (side*1.268,-.026,.254),
                   .041,.013,DARK,bed,vertices=32)
        round_part("Tailgate striker hex retainer", (side*1.278,-.026,.254),
                   .032,.018,METAL,bed,vertices=6)
        round_part("Tailgate striker grease fitting", (side*1.290,-.026,.254),
                   .009,.009,METAL,bed,vertices=12)
        for y in (-.123,-.079):
            round_part("Tailgate striker bracket bolt", (side*1.230,y,.269),
                       .013,.013,METAL,bed,vertices=6)
        hook_profile = [(.040,-.948),(.059,-.880),(-.028,-.847),
                        (-.105,-.835),(-.137,-.872),(-.122,-.927),
                        (-.091,-.932),(-.088,-.888),(-.054,-.891),(-.022,-.948)]
        profile_loft("Tailgate locking hook", [
            [(side*x,y,z) for y,z in hook_profile]
            for x in (1.202, 1.245)
        ], METAL, gate)
        part("Tailgate hook reinforcement shoe", (side*1.176,.036,-.910),
             (.080,.102,.109), steel, .012, gate)
        part("Side reflective strip", (side * 1.245, -2.57, .42), (.023, 5.04, .044), METAL, .009, bed)
        for y in (-4.80, -3.36, -1.91, -.44):
            part("Side panel reinforcing rib", (side * 1.205, y, .71), (.086, .128, .72), steel, parent=bed)
    ram = bpy.data.objects.new("TipRam", None)
    bpy.context.collection.objects.link(ram)
    ram.parent = root
    ram.location = (0, -.65, .81)
    part("Ram chassis crossmember", (0, -.65, .67), (1.26, .30, .13), DARK, .021)
    for side in (-1, 1):
        part("Ram lower clevis plate", (side * .173, -.65, .751),
             (.075, .196, .208), steel, .018)
        part("Ram upper clevis plate", (side * .103, -4.40, .126),
             (.062, .164, .142), steel, .013, bed)
    round_part("Ram lower pivot pin", (0, -.65, .81), .045, .438, METAL, root)
    round_part("Ram upper pivot pin", (0, -4.40, .09), .034, .292, METAL, bed)
    round_part("Hydraulic barrel", (0, 0, .35), .158, .70, DARK, ram, axis_x=False)
    round_part("Barrel gland collar", (0, 0, .687), .169, .046, steel, ram, axis_x=False)
    part("Tipper hydraulic valve block", (.622,-.92,.981),
         (.145,.205,.103), steel, .014)
    for offset in (-.072,.072):
        round_part("Tipper hydraulic valve mounting bolt", (.701,-.92+offset,1.008),
                   .013,.015,METAL,root,vertices=8)
    round_part("Tipper pressure valve hex", (.724,-.92,1.002),
               .039,.052,METAL,root,vertices=6)
    round_part("Tipper hydraulic hose crimp", (.763,-.92,1.002),
               .027,.032,steel,root,vertices=20)
    round_part("Tipper pressure cylinder boss", (.164,0,.172),
               .043,.052,steel,ram,vertices=20)
    round_part("Tipper pressure cylinder hex", (.202,0,.172),
               .033,.040,METAL,ram,vertices=6)
    round_part("Tipper hydraulic ram crimp", (.233,0,.172),
               .027,.032,steel,ram,vertices=20)
    for name, position, parent in (
        ("TipperHoseSupply", (.772,-.92,1.002), root),
        ("TipperHoseCylinder", (.244,0,.172), ram),
    ):
        marker = bpy.data.objects.new(name, None)
        bpy.context.collection.objects.link(marker)
        marker.parent = parent
        marker.location = position
    for i in range(6):
        stage = bpy.data.objects.new(f"TipRamStage{i + 1}", None)
        bpy.context.collection.objects.link(stage)
        stage.parent = ram
        stage.location.z = .72
        radius = .131 - .015 * i
        round_part("Chromed piston stage", (0, 0, -.35), radius, .70,
                   METAL, stage, axis_x=False)
        round_part("Piston stage dust wiper", (0, 0, -.013), radius+.005, .020,
                   RUBBER, stage, axis_x=False)
    round_part("Ram dust seal", (0, 0, .711), .151, .018, RUBBER, ram, axis_x=False)

    export_vehicle(root, "tipper.glb")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / "tipper.blend"))


if __name__ == "__main__":
    build()
