"""Model the white, pickup-converted Swedish A-traktor in the reference."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (clear_scene, cube, cylinder, material, mesh_from_rings,
                            export_vehicle, profile_loft, SOURCE_DIR, PAINT_WHITE, GLASS, DARK,
                            RUBBER, METAL, RED_LAMP, pipe)

clear_scene()
# Smooth sheet metal needs no triplanar grain from the surface importer.
bodywork = material("White satin bodywork",(.57,.59,.56),0,.36)
wheel_finish = material("Satin silver wheel finish",(.51,.54,.56),.67,.31)
root=bpy.data.objects.new("White A-traktor",None)
bpy.context.collection.objects.link(root)
def box(name,loc,size,finish,bevel=.025):
    return cube(name,loc,size,finish,min(bevel,.36*min(size)),root)
def wheel_part(name,x,y,r,d,finish,*,z=.322,vertices=32):
    return cylinder(name,(x,y,z),r,d,finish,True,vertices,root)

def road_tire(side, axle_y):
    # Axial offset and radius, starting at the inner bead.
    profile = [
        (-.090,.219),(-.090,.263),(-.085,.291),(-.074,.310),(-.059,.322),
        (-.047,.322),(-.044,.313),(-.034,.313),(-.031,.322),
        (-.008,.322),(-.005,.313),(.005,.313),(.008,.322),
        (.031,.322),(.034,.313),(.044,.313),(.047,.322),
        (.059,.322),(.074,.310),(.085,.291),(.090,.263),(.090,.219),
    ]
    angles = [math.tau*step/64 for step in range(64)]
    rings = [[(side*(.80+offset), axle_y+radius*math.cos(angle),
               .322+radius*math.sin(angle)) for angle in angles]
             for offset,radius in profile]
    return profile_loft("Däck",rings,RUBBER,root,close_ends=False)

shell=mesh_from_rings("Pressed steel body",[
    (-2.32,.78,.33,.80,.85),(-2.19,.86,.31,.84,.91),(-1.67,.89,.29,.89,.95),
    (-.85,.89,.29,.91,.98),(.65,.89,.29,.92,.97),(2.18,.86,.34,.91,.95)],
    bodywork,root,.025)
for y in [-1.45,1.39]:
    bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.354,depth=2.4,
        location=(0,y,.322),rotation=(0,math.pi/2,0))
    cutter=bpy.context.object
    cut=shell.modifiers.new("Wheel well","BOOLEAN")
    cut.object=cutter
    cut.operation="DIFFERENCE"
    bpy.context.view_layer.objects.active=shell
    bpy.ops.object.modifier_apply(modifier=cut.name)
    bpy.data.objects.remove(cutter,do_unlink=True)
    for side in [-1,1]:
        liner_sections = []
        for step in range(33):
            angle = math.pi*step/32
            dy,dz = math.cos(angle),math.sin(angle)
            probe = min(math.pi-.20,max(.20,angle))
            hit,point,_,_ = shell.ray_cast((side*2,y+.361*math.cos(probe),
                                           .322+.361*math.sin(probe)),(-side,0,0))
            if not hit:
                raise ValueError(f"Wheelhouse liner misses fender at {y:.3f}, {angle:.3f}")
            outer_x = abs(point.x)-.008
            liner_sections.append([
                (side*x,y+radius*dy,.322+radius*dz)
                for x,radius in ((outer_x,.352),(.526,.348),
                                 (.510,.238),(.504,.238),(.520,.359),(outer_x,.359))
            ])
        profile_loft("Fixed wheelhouse liner",liner_sections,RUBBER,root)
        arch_sections = []
        for step in range(39):
            angle = .25 + (math.pi-.50)*step/38
            dy,dz = math.cos(angle),math.sin(angle)
            section = []
            for radius,offset in ((.379,-.004),(.377,.001),(.368,.007),
                                  (.359,.005),(.356,-.004)):
                arch_y,arch_z = y+radius*dy,.322+radius*dz
                hit,point,_,_ = shell.ray_cast((side*2,arch_y,arch_z),(-side,0,0))
                if not hit:
                    raise ValueError("Pressed wheel arch misses the fender")
                taper = max(.56, min(1, step/3, (38-step)/3))
                section.append((point.x+side*(offset*taper-.004*(1-taper)),arch_y,arch_z))
            arch_sections.append(section)
        profile_loft("Pressed wheel arch lip",arch_sections,bodywork,root)
        road_tire(side,y)
        def wheel_profile(section):
            return [[(side*x,y+radius*math.cos(a),.322+radius*math.sin(a))
                     for a in (step*math.tau/48 for step in range(48))]
                    for x,radius in section]
        profile_loft("Alloy wheel open barrel",wheel_profile([
            (.747,.218),(.747,.231),(.880,.236),(.906,.237),(.917,.231),
            (.917,.219),(.905,.211),(.781,.203),(.747,.218),
        ]),wheel_finish,root,close_ends=False)
        profile_loft("Brake disc",wheel_profile([
            (.803,.061),(.803,.164),(.807,.170),(.821,.170),(.826,.165),
            (.826,.089),(.855,.082),(.855,.061),(.803,.061),
        ]),METAL,root,close_ends=False)
        wheel_part("Wheel hub axle stub",side*.847,y,.070,.149,DARK)
        # The caliper straddles the disc rim with clearance on both faces.
        caliper_section = [
            (.784, .147), (.796, .144), (.796, .176), (.832, .176),
            (.832, .144), (.850, .147), (.860, .160), (.859, .178),
            (.848, .190), (.795, .190), (.783, .178),
        ]
        caliper_rings = []
        for angle, inset in ((.03, .22), (.09, .07), (.19, 0),
                             (.56, 0), (.67, .07), (.73, .22)):
            ring = []
            for axial, radius in caliper_section:
                depth = axial + (.822 - axial) * inset
                reach = radius + (.170 - radius) * inset
                ring.append((side * depth, y + reach * math.cos(angle),
                             .322 + reach * math.sin(angle)))
            caliper_rings.append(ring)
        profile_loft("A-tractor brake caliper", caliper_rings, DARK, root)
        # The cast spoke widens at both seats and dips toward the barrel.
        spoke_profile = [
            (.078, .929, .022, .014),
            (.098, .928, .021, .013),
            (.128, .923, .016, .012),
            (.173, .918, .015, .010),
            (.199, .914, .018, .011),
            (.220, .908, .022, .012),
        ]
        for spoke in range(10):
            angle = spoke * math.tau / 10
            radial_y, radial_z = math.sin(angle), math.cos(angle)
            rings = []
            for radius, face, half_width, depth in spoke_profile:
                section = [
                    (0, -.72), (0, .72), (-.28, 1), (-.76, 1),
                    (-1, .72), (-1, -.72), (-.76, -1), (-.28, -1),
                ]
                rings.append([
                    (side * (face + axial * depth),
                     y + radius * radial_y + tangential * half_width * radial_z,
                     .322 + radius * radial_z - tangential * half_width * radial_y)
                    for axial, tangential in section
                ])
            profile_loft("Alloy wheel spoke", rings, wheel_finish, root)
        wheel_part("Wheel hub flange",side*.929,y,.092,.013,wheel_finish)
        wheel_part("Center cap",side*.941,y,.044,.016,wheel_finish)
        for bolt in range(5):
            angle=(bolt+.5)*math.tau/5
            bolt_y=y+.068*math.sin(angle)
            bolt_z=.322+.068*math.cos(angle)
            wheel_part("Wheel bolt recess",side*.936,bolt_y,.017,.005,DARK,z=bolt_z)
            wheel_part("Wheel lug nut",side*.943,bolt_y,.011,.012,METAL,z=bolt_z,vertices=6)
        # Seat the valve in the outer rim between two spokes.
        valve_angle = math.tau / 20
        valve_y = y + .224 * math.sin(valve_angle)
        valve_z = .322 + .224 * math.cos(valve_angle)
        wheel_part("Tire valve grommet",side*.916,valve_y,.009,.009,RUBBER,z=valve_z,vertices=16)
        wheel_part("Tire valve stem",side*.929,valve_y,.0045,.021,METAL,z=valve_z,vertices=16)
        wheel_part("Tire valve cap",side*.941,valve_y,.006,.010,DARK,z=valve_z,vertices=16)


def panel(name, vertices, finish):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], [tuple(range(len(vertices)))])
    mesh.materials.append(finish)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    return obj

def rod(name, a, b, radius, finish):
    a, b = Vector(a), Vector(b)
    obj = cylinder(name, (a+b)/2, radius, (b-a).length, finish, False, 12, root)
    obj.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()
    return obj

# Glazing sits inside a continuous painted roof perimeter and pressed pillars.
glass = material("Neutral smoked laminated glass", (.062,.11,.135), .46, .17)
principled = next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
principled.inputs["Alpha"].default_value = .68
cab=mesh_from_rings("Painted cab", [(-1.01,.82,.92,.97,1.0),
    (-.44,.715,.92,1.56,1.62),(.04,.715,.92,1.57,1.634),
    (.49,.715,.92,1.56,1.61),(.86,.78,.92,1.39,1.47)],
    bodywork,root,.026,
    section=lambda y,w,b,h,t: [
        (-w-.042,y,b),(-w,y,h),(-w*.85,y,t),(-w*.42,y,t+.025*(t-b)),
        (0,y,t+.038*(t-b)),(w*.42,y,t+.025*(t-b)),(w*.85,y,t),
        (w,y,h),(w+.042,y,b),
    ])
window_cutters = []
def glazed_panel(name, outline, seal_radius, axis, limits):
    panel(name,outline,glass)
    if seal_radius is not None:
        pipe(name+" rubber seal",outline,seal_radius,RUBBER,root,closed=True)
    center = sum((Vector(point) for point in outline),Vector())/len(outline)
    sections = []
    for limit in limits:
        section = []
        for point in outline:
            inset = center.lerp(Vector(point),.945)
            inset[axis] = limit
            section.append(inset)
        sections.append(section)
    window_cutters.append(profile_loft(name+" cutter",sections,DARK,root))

glazed_panel("Raked wraparound windscreen", [
    (-.795,-1.025,1.038),(.795,-1.025,1.038),
    (.674,-.548,1.565),(-.674,-.548,1.565),
],.010,1,(-1.30,.48))
rear_window = []
corner_radius = .026
for x,z,start_angle in ((-.624,1.088,180),(.624,1.088,270),
                        (.624,1.348,0),(-.624,1.348,90)):
    for step in range(7):
        angle = math.radians(start_angle + 15*step)
        rear_window.append((x+corner_radius*math.cos(angle),.866,
                            z+corner_radius*math.sin(angle)))
glazed_panel("Cab backlight",rear_window,None,1,(.39,1.10))
# The wider inner lip bridges the cut edge. The raised outer bead follows
# the rounded corners without a joint or doubled faces on the sill.
seal_profile = ((-.021,-.010),(-.020,.002),(-.016,.009),(-.008,.015),
                (.002,.018),(.010,.014),(.015,.006),(.015,-.010))
seal_vertices = []
seal_faces = []
for index, point in enumerate(rear_window):
    previous = Vector(rear_window[index - 1])
    following = Vector(rear_window[(index + 1) % len(rear_window)])
    tangent = (following - previous).normalized()
    outward = Vector((tangent.z, 0, -tangent.x))
    for width, depth in seal_profile:
        seal_vertices.append(Vector(point) + outward * width + Vector((0, depth, 0)))
for station in range(len(rear_window)):
    next_station = (station + 1) % len(rear_window)
    for edge in range(len(seal_profile)):
        next_edge = (edge + 1) % len(seal_profile)
        seal_faces.append(tuple(row * len(seal_profile) + column for row, column in (
            (station, edge), (next_station, edge),
            (next_station, next_edge), (station, next_edge),
        )))
seal_mesh = bpy.data.meshes.new("Cab backlight profiled rubber")
seal_mesh.from_pydata(seal_vertices, [], seal_faces)
seal_mesh.materials.append(RUBBER)
for face in seal_mesh.polygons:
    face.use_smooth = True
seal = bpy.data.objects.new("Cab backlight rubber seal", seal_mesh)
bpy.context.collection.objects.link(seal)
seal.parent = root
defroster = material("Rear window printed copper",(.41,.20,.089),.28,.53)
for row in range(7):
    z = 1.104 + row*.038
    rod("Rear window defroster trace",(-.594,.864,z),(.594,.864,z),.0012,defroster)
for side in (-1,1):
    box("Rear window defroster busbar",(side*.595,.864,1.218),
        (.006,.0012,.237),defroster,.0004)
for side in (-1,1):
    glazed_panel("Driver side glass",[(side*x,y,z) for x,y,z in
        ((.839,-.889,1.015),(.725,-.400,1.536),(.725,.312,1.536),(.757,.315,1.015))],
        .009,0,(side*.32,side*1.10))
    glazed_panel("Rear quarter glass",[(side*x,y,z) for x,y,z in
        ((.758,.376,1.015),(.725,.375,1.526),(.745,.529,1.515),(.794,.766,1.392),(.819,.766,1.015))],
        .009,0,(side*.32,side*1.10))
    # Both wipers park pointing toward the passenger side.
    spindle_x = side*.37
    wiper_side = "left" if side < 0 else "right"
    rod("Windscreen wiper spindle "+wiper_side,(spindle_x,-1.022,1.018),
        (spindle_x,-1.033,1.046),.023,DARK)
    rod("Windscreen wiper arm "+wiper_side,(spindle_x,-1.033,1.046),
        (spindle_x+.169,-.976,1.115),.010,DARK)
    glass_rise = Vector((0,.477,.527)).normalized()
    glass_normal = Vector((0,-.527,.477)).normalized()
    blade_ends = [
        Vector((spindle_x+offset,-1.025+(z-1.038)*.477/.527,z))
        for offset,z in ((-.067,1.106),(.389,1.124))
    ]
    rail_ends = [end+glass_normal*.0156 for end in blade_ends]
    rod("Windscreen wiper blade rail "+wiper_side,*rail_ends,.009,DARK)
    profile_loft("Windscreen wiper rubber edge "+wiper_side, [
        [end+glass_rise*width+glass_normal*height for width,height in (
            (-.001,.0015),(.001,.0015),(.004,.008),(-.004,.008),
        )] for end in blade_ends
    ],RUBBER,root)
    rod("Door sill brightwork",(side*.884,-.88,.407),(side*.884,.51,.407),.015,METAL)
amber = material("A-tractor amber optic",(.92,.33,.032),.08,.28)
corner_clear = material("A-tractor corner lamp clear optic",(.63,.68,.69),.23,.25)
corner_amber = material("A-tractor corner lamp amber optic",(.93,.39,.052),.15,.27)
corner_rib = material("A-tractor corner lamp prism highlights",(.93,.69,.32),.15,.30)
headlamp_glass = material("A-tractor headlamp cover glass",(.68,.75,.77),.08,.22)
headlamp_flutes = material("A-tractor pressed optical flutes",(.72,.79,.80),.08,.29)
for finish, alpha in ((headlamp_glass,.26),(headlamp_flutes,.36)):
    finish.surface_render_method = "BLENDED"
    next(node for node in finish.node_tree.nodes
         if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = alpha
reflector_finish = material("A-tractor aluminized reflector",(.65,.68,.69),.76,.24)
bulb_finish = material("A-tractor halogen capsule",(.88,.86,.75),.18,.27)

def headlamp(side):
    x = side*.568
    # The rectangular reflector narrows towards the bulb socket.
    def perimeter(y, width, height):
        return [(x+width*math.copysign(abs(math.cos(angle))**.35,math.cos(angle)),
                 y,.73+height*math.copysign(abs(math.sin(angle))**.35,math.sin(angle)))
                for angle in (i*math.tau/40 for i in range(40))]

    sections = ((-2.324,.062,.032),(-2.328,.176,.088),(-2.350,.195,.100),
                (-2.364,.184,.091),(-2.365,.170,.080),(-2.355,.145,.065),
                (-2.343,.101,.047),(-2.332,.042,.026),(-2.329,.020,.019))
    bowl = profile_loft("Headlamp recessed reflector", [perimeter(*section) for section in sections],
                        reflector_finish,root,unwrap=True)
    bowl.data.materials.append(RUBBER)
    bowl.data.materials.append(METAL)
    for face in bowl.data.polygons:
        course = face.index//40
        face.material_index = 1 if course < 3 or face.index == 320 else 2 if course == 3 else 0
    bulb = cylinder("Headlamp halogen capsule",(x,-2.337,.73),.010,.016,
                     bulb_finish,False,24,root)
    bulb.rotation_euler.x = math.pi/2
    box("Headlight lens",(x,-2.3695,.73),(.345,.013,.161),headlamp_glass,.004)

    # The central pattern is broken into three zones in the molded glass.
    ribs = []
    for index in range(-9,10):
        for z,height in ((.687,.046),(.734,.036),(.775,.028)):
            # Use uninterrupted tall flutes around the outer optical zones.
            if abs(index) >= 7 and z != .734:
                continue
            if abs(index) >= 7:
                height = .125
            ribs.append(cube("Headlamp glass rib",(x+index*.0165,-2.377,z),
                             (.0025,.0018,height),headlamp_flutes,.0005,root,bevel_segments=1))
    bpy.ops.object.select_all(action="DESELECT")
    for rib in ribs:
        rib.select_set(True)
    bpy.context.view_layer.objects.active = ribs[0]
    bpy.ops.object.join()
    ribs[0].name = "Headlamp optical flutes"
    ribs[0].data.uv_layers.remove(ribs[0].data.uv_layers[0])

mirror_glass = material("A-tractor mirror glass",(.42,.51,.56),.93,.11)
panel_gap = material("A-tractor panel gap",(.17,.18,.18),0,.7)
for side in [-1,1]:
    for edge_y, sill_y in ((-.94,-.81),(.393,.365)):
        # Follow the rolled shoulder instead of burying the top of the gap.
        points = []
        for z in (.915,.906,.896,.881,.825,.779,.762,.752,.744,.732):
            hit, point, _, _ = shell.ray_cast((side*2,edge_y,z),(-side,0,0))
            if not hit:
                raise ValueError("Door reveal misses the pressed shoulder")
            points.append((point.x+side*.0015,edge_y,z))
        pipe("Door upper seam",points,.004,panel_gap,root)
        rod("Door lower seam",points[-1],(side*.891,sill_y,.437),.004,panel_gap)
    rod("Door sill seam",(side*.891,-.81,.437),(side*.891,.365,.437),.004,panel_gap)
    box("Door handle gasket",(side*.856,.236,.858),(.020,.188,.050),RUBBER,.011)
    box("Door handle grip",(side*.872,.236,.862),(.024,.151,.027),DARK,.007)
    rod("Door lock cylinder",(side*.847,.302,.825),(side*.884,.302,.825),.011,METAL)
    for start_y, end_y in ((-1.025,-.901),(-.883,.364),(.382,.825)):
        box("Bodyside moulding",(side*.889,(start_y+end_y)/2,.55),
            (.032,end_y-start_y,.055),RUBBER,.012)
    box("Side repeater gasket",(side*.888,-1.053,.699),
        (.022,.089,.047),RUBBER,.009)
    box("Side indicator lens",(side*.903,-1.053,.699),
        (.020,.073,.034),amber,.007)
    box("Mirror mounting gasket",(side*.857,-.813,1.014),(.041,.134,.106),RUBBER,.015)
    rod("Mirror support arm",(side*.864,-.812,1.014),(side*.979,-.783,1.054),.035,DARK)
    box("Mirror housing",(side*1.024,-.777,1.064),(.215,.144,.145),DARK,.035)
    box("Mirror glass seal",(side*1.024,-.704,1.064),(.190,.016,.118),RUBBER,.018)
    box("Mirror glass",(side*1.024,-.694,1.064),(.170,.010,.099),mirror_glass,.014)
    for label,z,height,finish,inset,depth in (
        ("Tail light gasket",.70,.354,RUBBER,.002,.010),
        ("Tail light housing",.70,.338,DARK,.005,.021),
        ("Rear lamp brake lens",.802,.114,RED_LAMP,.013,.036),
        ("Reversing lens",.706,.058,PAINT_WHITE,.013,.036),
        ("Rear indicator lens",.638,.068,amber,.013,.036),
        ("Rear lamp lower lens",.566,.056,RED_LAMP,.013,.036),
    ):
        # Keep the lamp's local center for the runtime light attachments.
        half_height = height/2
        lamp = profile_loft(label, [
            [(side*(x-.78),y-2.18+depth+dy,dz)
             for dy,dz in ((-.034,-half_height),(-.006,-half_height),
                           (0,-half_height+.006),(0,half_height-.006),
                           (-.006,half_height),(-.034,half_height))]
            for x,y in ((.692+inset,2.197),(.713,2.199),(.798,2.199),
                        (.842,2.187),(.860-inset,2.159))
        ],finish,root)
        lamp.location = (side*.78,2.18,z)
    headlamp(side)
# Cut an actual recessed bed within the rear quarters.
bpy.ops.mesh.primitive_cube_add(size=1, location=(0,1.515,1.127))
cutter=bpy.context.object
cutter.dimensions=(1.43,1.12,.83)
bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
cut=shell.modifiers.new("Recessed pickup bed","BOOLEAN")
cut.object=cutter
cut.operation="DIFFERENCE"
bpy.context.view_layer.objects.active=shell
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(cutter,do_unlink=True)
box("Load bed liner",(0,1.515,.724),(1.43,1.12,.030),DARK)
box("Bed front bulkhead liner",(0,.962,.842),(1.42,.022,.217),DARK,.009)
box("Tailgate inner liner",(0,2.076,.837),(1.42,.022,.208),DARK,.009)
bed_rail_finish = material("Matte textured bed rail polymer",(.044,.047,.049),0,.82)
box("Tailgate protective top cap",(0,2.095,.949),
    (1.408,.063,.029),bed_rail_finish,.007)
for rib in range(-5,6):
    box("Tailgate inner reinforcement rib",(rib*.117,2.062,.843),
        (.038,.016,.155),bed_rail_finish,.005)
for x in (-.661,.661):
    box("Tailgate striker plate",(x,2.061,.907),(.055,.016,.039),METAL,.004)
    for z in (.896,.918):
        rod("Tailgate striker bolt",(x,2.055,z),(x,2.049,z),.004,DARK)
bed_rail_stations = ((.937,-.022),(.964,-.004),(1.025,0),
                     (1.980,0),(2.102,-.004),(2.153,-.022))
# Rounded header joins the cab sill to the top of the load-bed bulkhead.
profile_loft("Pressed cab to bed header", [
    [(x,y,z+crown) for y,z in (
        (.834,.925),(.840,.977),(.858,1.002),(.890,1.011),
        (.932,1.008),(.957,.994),(.968,.965),(.961,.937),
    )]
    for x,crown in ((-.786,-.015),(-.753,-.005),(-.649,0),
                    (0,.004),(.649,0),(.753,-.005),(.786,-.015))
],bodywork,root)
for side in (-1,1):
    box("Inner bed liner",(side*.712,1.515,.845),(.022,1.12,.214),DARK,.009)
    profile_loft("Pressed bed side panel", [
        [(side*x,y,z+top_offset*rise) for x,z,top_offset in (
            (.711,.839,0),(.867,.853,0),(.869,.915,.12),
            (.854,1.012,.80),(.837,1.057,1),(.751,1.057,1),
            (.727,1.022,.88),(.714,.959,.30))]
        for y,rise in bed_rail_stations
    ],bodywork,root)
    # The cap covers the inner edge and returns down the bed wall.
    profile_loft("Bed rail protective cap", [
        [(side*x,y+.002,z+rise+.001) for x,z in (
            (.734,.992),(.730,.997),(.735,1.025),(.746,1.053),
            (.753,1.061),(.779,1.061),(.784,1.057),(.782,1.050),
            (.751,1.049),(.741,1.021),(.738,.996),
        )]
        for y,rise in bed_rail_stations
    ],bed_rail_finish,root)
    box("Wheel housing in bed",(side*.686,1.39,.770),(.14,.55,.093),RUBBER,.040)
    # The 1989 corner unit has a clear upper chamber and an amber lower chamber.
    # Both follow the same curve into the fender with a narrow joint between them.
    stations = (
        (.768,-2.373,.076),(.782,-2.374,.080),(.799,-2.374,.083),
        (.815,-2.358,.083),(.831,-2.339,.081),(.848,-2.290,.069),
        (.854,-2.258,.051),
    )
    for label,finish,lower,upper,offset in (
        ("Front indicator gasket",RUBBER,-1.16,1.16,.009),
        ("Front amber indicator",corner_amber,-.94,.28,0),
        ("Front parking light lens",corner_clear,.33,.94,0),
    ):
        sections = []
        for index,(x,y,height) in enumerate(stations):
            if label == "Front indicator gasket":
                x += .003 if index == len(stations)-1 else -.006 if index == 0 else 0
            z0,z1 = lower*height,upper*height
            sections.append([(side*(x-.80),y+2.36+offset+depth,z)
                             for depth,z in ((.015,z0),(.003,z0),(-.003,z0+.005),
                                             (-.003,z1-.005),(.003,z1),(.015,z1))])
        lamp = profile_loft(label,sections,finish,root,unwrap=True)
        lamp.location = (side*.80,-2.36,.73)
    for index,(x,y,height) in enumerate(stations[1:-1],1):
        for label,finish,low,high in (
            ("Corner turn optic flute",corner_rib,-.79,.16),
            ("Corner parking optic flute",PAINT_WHITE,.42,.80),
        ):
            rib = box(label,(side*x,y-.006,.73+(low+high)*height/2),
                      (.0017,.0025,(high-low)*height),finish,.0005)
            previous,next_station = stations[index-1],stations[index+1]
            rib.rotation_euler.z = math.atan2(next_station[1]-previous[1],
                                             next_station[0]-previous[0])*side
    box("Tailgate hinge",(side*.47,2.197,.631),(.112,.027,.040),METAL,.006)
    for bed_y in (1.081,1.960):
        box("Cargo anchor mounting plate",(side*.694,bed_y,.839),(.018,.082,.061),DARK,.005)
        anchor = ((side*.684,bed_y-.024,.853),(side*.651,bed_y-.019,.825),
                  (side*.651,bed_y+.019,.825),(side*.684,bed_y+.024,.853))
        for start,end in zip(anchor,anchor[1:]):
            rod("Cargo anchor loop",start,end,.007,METAL)
# Trace the fuel door on the curved quarter panel so its seam stays flush.
fuel_door_outline = []
fuel_door_corners = ((1.652,.726),(1.666,.711),(1.788,.711),(1.802,.725),
                     (1.802,.814),(1.788,.829),(1.666,.829),(1.652,.814))
for start,end in zip(fuel_door_corners,fuel_door_corners[1:]+fuel_door_corners[:1]):
    for step in range(4):
        fraction = step/4
        y,z = Vector(start).lerp(Vector(end),fraction)
        hit,point,_,_ = shell.ray_cast((2,y,z),(-1,0,0))
        if not hit:
            raise ValueError("Fuel filler door misses the rear quarter")
        fuel_door_outline.append((point.x+.003,y,z))
pipe("Fuel filler door seam",fuel_door_outline,
     .0024,panel_gap,root,closed=True)
rod("Antenna rubber foot",(-.795,1.977,1.059),(-.795,1.981,1.083),.017,RUBBER)
rod("Antenna mast lower",(-.795,1.981,1.083),(-.800,2.014,1.325),.005,DARK)
rod("Antenna mast upper",(-.800,2.014,1.325),(-.806,2.049,1.587),.0033,METAL)
box("Recessed tailgate perimeter seal",(0,2.183,.751),
    (1.372,.027,.318),RUBBER,.024)
tailgate = box("Pressed tailgate outer panel",(0,2.177,.751),
               (1.352,.061,.299),bodywork,.021)
handle_cutter = box("Tailgate handle pocket tool",(0,2.220,.861),
                    (.221,.067,.058),RUBBER,.012)
bpy.context.view_layer.objects.active = handle_cutter
for modifier in list(handle_cutter.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = tailgate
pocket = tailgate.modifiers.new("Recessed handle pocket","BOOLEAN")
pocket.operation = "DIFFERENCE"
pocket.object = handle_cutter
bpy.ops.object.modifier_apply(modifier=pocket.name)
bpy.data.objects.remove(handle_cutter,do_unlink=True)
box("Tailgate handle pocket liner",(0,2.190,.861),(.204,.017,.048),RUBBER,.009)
box("Tailgate handle grip",(0,2.202,.869),(.155,.016,.021),DARK,.005)
box("Rear registration holder",(0,2.197,.73),(.456,.025,.124),DARK,.008)
plate_print = material("Printed registration AXL 30A",(.89,.91,.87),.12,.42)
plate_nodes = plate_print.node_tree.nodes
artwork = plate_nodes.new("ShaderNodeTexImage")
artwork.image = bpy.data.images.load(str(Path(SOURCE_DIR) / "a_traktor_plate.png"))
artwork.image.pack()
plate_shader = next(node for node in plate_nodes if node.type == "BSDF_PRINCIPLED")
plate_print.node_tree.links.new(artwork.outputs["Color"], plate_shader.inputs["Base Color"])


def printed_plate(end, direction, y, z):
    thickness = .017
    plate = box(end+" registration",(0,y,z),(.43,thickness,.10),PAINT_WHITE,.006)
    mesh = plate.data
    mesh.materials.append(plate_print)
    uv = mesh.uv_layers.active
    for polygon in mesh.polygons:
        if polygon.normal.y * direction < .999:
            continue
        polygon.material_index = 1
        face_points = [mesh.vertices[index].co for index in polygon.vertices]
        half_width = max(abs(point.x) for point in face_points)
        half_height = max(abs(point.z) for point in face_points)
        for loop, point in zip(polygon.loop_indices, face_points):
            uv.data[loop].uv = (.5 - direction*point.x/(2*half_width),
                                .5 + point.z/(2*half_height))
    face_y = y + direction * thickness/2
    for x in (-.148,.148):
        screw = cylinder(end+" plate screw",(x,face_y+direction*.0015,z+.036),
                         .0045,.004,METAL,False,12,root)
        screw.rotation_euler.x = math.pi/2


printed_plate("Rear",1,2.215,.73)
plate_diffuser = material("Registration lamp diffuser",(.87,.82,.69),0,.35,.45)
for x in (-.145,.145):
    box("Registration lamp housing",(x,2.22,.811),(.077,.045,.033),DARK,.005)
    box("Registration lamp diffuser",(x,2.233,.792),(.059,.027,.008),plate_diffuser,.002)
for side in (-1,1):
    profile_loft("Rear mud flap", [
        [(side*x,y+depth,z) for x,depth in (
            (inner,.005),(inner+.009,0),(outer-.006,0),
            (outer,.006),(outer-.006,.015),(inner+.009,.015))]
        for z,y,inner,outer in (
            (.148,1.782,.703,.864),(.154,1.778,.690,.879),
            (.219,1.758,.682,.893),(.349,1.750,.687,.900),
            (.409,1.749,.735,.884))
    ],RUBBER,root)
    for x in (.756,.850):
        box("Rear mud flap fastener",(side*x,1.766,.387),(.012,.005,.012),
            METAL,.002)
tow_finish = material("Tow bar powder-coated steel",(.037,.042,.045),.35,.49)
box("Tow bar crossmember",(0,2.065,.304),(1.27,.095,.074),tow_finish,.012)
for side in (-1,1):
    box("Tow bar chassis bracket",(side*.57,2.023,.338),(.126,.216,.072),
        tow_finish,.009)
pipe("Swan neck tow hitch", [
    (0,2.082,.299),(0,2.166,.277),(0,2.260,.267),
    (0,2.315,.284),(0,2.345,.325),(0,2.350,.366),
],.019,tow_finish,root)
bpy.ops.mesh.primitive_uv_sphere_add(segments=24,ring_count=12,radius=.025,
                                    location=(0,2.350,.379))
tow_ball = bpy.context.object
tow_ball.name = "Tow ball"
tow_ball.parent = root
tow_ball.data.materials.append(METAL)
for face in tow_ball.data.polygons:
    face.use_smooth = True
box("Trailer socket bracket",(.152,2.177,.322),(.078,.030,.095),tow_finish,.005)
rod("Trailer socket housing",(.152,2.172,.315),(.152,2.218,.315),.034,tow_finish)
rod("Trailer socket cover",(.152,2.217,.315),(.152,2.224,.315),.030,RUBBER)
exhaust_steel = material("Satin stainless exhaust", (.30,.32,.32), .72,.36)
exhaust_soot = material("Soot inside exhaust outlet", (.032,.028,.024), .05,.82)
exhaust_profile = (
    (1.91,.331,.042),(2.07,.315,.044),(2.20,.294,.046),
    (2.281,.285,.047),(2.298,.285,.045),(2.303,.285,.041),
    (2.301,.285,.037),(2.293,.285,.035),(2.235,.290,.035),
    (2.160,.303,.033),
)
exhaust_angles = [math.tau*i/32 for i in range(32)]
exhaust = profile_loft("Rolled hollow exhaust outlet", [
    [(-.65+radius*math.cos(angle), y, z+radius*math.sin(angle))
     for angle in exhaust_angles]
    for y,z,radius in exhaust_profile
], exhaust_steel, root, unwrap=True)
exhaust.data.materials.append(exhaust_soot)
for face in exhaust.data.polygons:
    if 7*32 <= face.index < 9*32 or face.index == len(exhaust.data.polygons)-1:
        face.material_index = 1
for i in range(-5,6): box("Bed rib",(i*.117,1.515,.747),(.034,1.085,.019),RUBBER,.008)
for y,direction in ((-2.30,-1),(2.20,1)):
    corner = (
        (.700,0,1,1),(.795,.005,1,1),(.850,.035,1,1),
        (.876,.072,.92,.93),(.887,.120,.77,.82),
        (.888,.179,.52,.68),(.880,.224,.32,.49),(.865,.248,.18,.30),
    )
    stations = [(-x,return_depth,thickness,height)
                for x,return_depth,thickness,height in reversed(corner)] + list(corner)
    profile_loft("Wraparound black bumper", [
        [(x,y+direction*(depth*thickness-return_depth),.431+(z-.431)*height)
         for depth,z in ((-.080,.360),(.036,.350),(.071,.360),
                         (.080,.384),(.080,.478),(.064,.502),(-.080,.508))]
        for x,return_depth,thickness,height in stations
    ],RUBBER,root)
for side in (-1,1):
    profile_loft("Bumper bright strip",[
        [(side*x,-2.380+return_depth+depth,.465+height)
         for depth,height in ((.003,-.011),(-.004,-.011),(-.006,-.007),
                              (-.006,.007),(-.004,.011),(.003,.011))]
        for x,return_depth in ((.225,0),(.700,0),(.795,.005),(.847,.033))
    ],METAL,root)
front_valance = box("Front lower valance",(0,-2.297,.324),
                    (1.48,.185,.117),DARK,.020)
intake_tool = box("Lower intake cutout tool",(0,-2.376,.321),
                  (.978,.20,.063),DARK,.017)
bpy.context.view_layer.objects.active = intake_tool
for modifier in list(intake_tool.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = front_valance
intake = front_valance.modifiers.new("Open lower air inlet","BOOLEAN")
intake.operation = "DIFFERENCE"
intake.object = intake_tool
bpy.ops.object.modifier_apply(modifier=intake.name)
bpy.data.objects.remove(intake_tool,do_unlink=True)
box("Lower inlet dark backing",(0,-2.282,.321),(.965,.020,.062),RUBBER,.008)
for z in (.309,.332):
    box("Lower inlet horizontal slat",(0,-2.366,z),(.934,.029,.008),DARK,.003)
for x in (-.306,0,.306):
    box("Lower inlet vertical support",(x,-2.350,.321),(.011,.014,.060),DARK,.003)
box("Front registration holder",(0,-2.380,.457),(.456,.030,.124),DARK,.008)
printed_plate("Front",-1,-2.401,.457)
# The grille sits in a recess cut into the pressed nose.
grille_outline = ((-.344,.626),(.344,.626),(.362,.644),(.362,.816),
                  (.344,.834),(-.344,.834),(-.362,.816),(-.362,.644))

def grille_section(y, scale):
    return [(x*scale,y,.73+(z-.73)*scale) for x,z in grille_outline]

grille_tool = profile_loft("Grille pocket tool", [
    grille_section(-2.44,.975),grille_section(-2.225,.945),
],DARK,root)
cut = shell.modifiers.new("Recessed radiator grille aperture","BOOLEAN")
cut.object = grille_tool
cut.operation = "DIFFERENCE"
cut.material_mode = "TRANSFER"
bpy.context.view_layer.objects.active = shell
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(grille_tool,do_unlink=True)

grille_finish = material("A-tractor satin grille trim",(.25,.28,.29),.58,.36)
grille_vane = material("A-tractor graphite grille vanes",(.047,.054,.057),.16,.5)
radiator_fin = material("A-tractor dark radiator fins",(.065,.073,.075),.31,.57)
# Roll the edge into the opening and return the inside wall into the nose.
mouth = (
    (-2.337,1.015),(-2.365,1.013),(-2.378,.991),(-2.379,.961),
    (-2.370,.927),(-2.340,.918),(-2.337,.949),(-2.337,1.015),
)
def grille_ring(name, profile, finish):
    import bmesh
    ring = profile_loft(name,[grille_section(*section) for section in profile],
                        finish,root,close_ends=False,unwrap=True)
    mesh = bmesh.new()
    mesh.from_mesh(ring.data)
    bmesh.ops.remove_doubles(mesh,verts=list(mesh.verts),dist=.00001)
    bmesh.ops.recalc_face_normals(mesh,faces=list(mesh.faces))
    mesh.to_mesh(ring.data)
    mesh.free()
    return ring

grille_ring("Radiator grille surround",mouth,grille_finish)
# The molded carrier returns behind the bright trim and masks the painted recess.
carrier = (
    (-2.353,.934),(-2.356,.912),(-2.348,.894),(-2.320,.887),
    (-2.252,.875),(-2.243,.886),(-2.253,.930),(-2.353,.934),
)
grille_ring("Radiator grille inner carrier",carrier,grille_vane)

box("Radiator core dark tank",(0,-2.241,.73),(.628,.018,.157),RUBBER,.004)
fins = []
for index in range(13):
    fins.append(cube("Radiator cooling fin",(0,-2.253,.657+index*.012),
                    (.610,.006,.0035),radiator_fin,.0007,root,bevel_segments=1))
bpy.ops.object.select_all(action="DESELECT")
for fin in fins:
    fin.select_set(True)
bpy.context.view_layer.objects.active = fins[0]
bpy.ops.object.join()
fins[0].name = "Radiator cooling fins"
fins[0].data.uv_layers.remove(fins[0].data.uv_layers[0])
for z in (.668,.790):
    box("Grille cross support",(0,-2.323,z),(.655,.025,.012),DARK,.003)
for index in range(-7,8):
    x = index*.044
    y = -2.354+abs(index)*.0008
    box("Recessed grille vane",(x,y,.73),(.014,.048,.172),grille_vane,.004)
# Stand the sign off the cab glass on two rubber-backed brackets.
for x in (-.34,-.12):
    box("LGF rubber mounting pad",(x,.882,1.13),(.043,.042,.066),RUBBER,.007)
    box("LGF mounting bracket",(x,.910,1.13),(.026,.054,.043),METAL,.004)

triangle_outline = [(0,.22),(.22,-.15),(-.22,-.15)]
def triangle_sections(sections):
    return [[(-.23+x*scale,y,1.23+z*scale) for x,z in triangle_outline]
            for y,scale in sections]

profile_loft("LGF sign backing",triangle_sections([(.930,.975),(.938,1.012),(.947,1.012)]),DARK,root)
reflector = material("LGF red reflector",(.64,.012,.008),.12,.29)
profile_loft("LGF reflector border",triangle_sections([(.947,1),(.953,.987),(.955,.963)]),reflector,root)
fluorescent = material("LGF orange", (1,.15,.012),0,.42)
profile_loft("Fluorescent centre",triangle_sections([(.955,.74),(.958,.735)]),fluorescent,root)

bonnet_corners = [Vector(point) for point in (
    (-.674,-2.238),(.674,-2.238),(.735,-2.177),(.754,-1.129),
    (.723,-1.077),(-.723,-1.077),(-.754,-1.129),(-.735,-2.177),
)]
bonnet_outline = []
for index,corner in enumerate(bonnet_corners):
    previous = bonnet_corners[index-1]
    following = bonnet_corners[(index+1)%len(bonnet_corners)]
    entry = corner + (previous-corner).normalized()*.020
    exit = corner + (following-corner).normalized()*.020
    for step in range(5):
        t = step/4
        bonnet_outline.append(entry.lerp(corner,t).lerp(corner.lerp(exit,t),t))
bonnet_seam = []
body_surface = shell.evaluated_get(bpy.context.evaluated_depsgraph_get())
for start,end in zip(bonnet_outline,bonnet_outline[1:]+bonnet_outline[:1]):
    segment = []
    samples = max(1,math.ceil((end-start).length/.010))
    for step in range(samples+1):
        x,y = start.lerp(end,step/samples)
        hit,point,_,_ = body_surface.ray_cast((x,y,3),(0,0,-1))
        if not hit:
            raise ValueError(f"Bonnet seam misses body at {x:.3f}, {y:.3f}")
        segment.append(Vector((x,y,point.z+.0014)))
    # Keep the original corners and follow the bonnet within 0.15 mm.
    first = 0
    while first < samples:
        last = samples
        while last > first+1 and any(
            (segment[i] - segment[first].lerp(segment[last], (i-first)/(last-first))).length > .00015
            for i in range(first+1, last)
        ):
            last -= 1
        bonnet_seam.append(segment[first])
        first = last
pipe("Bonnet shut line",bonnet_seam,.0018,panel_gap,root,closed=True)
# The short drainage slots sit between the bonnet and the windscreen seal.
for slot in range(-9,10):
    x = slot*.029
    ends = []
    for y in (-1.068,-1.034):
        hit,point,_,_ = body_surface.ray_cast((x,y,2),(0,0,-1))
        if not hit:
            raise ValueError("Scuttle vent misses the body")
        ends.append((x,y,point.z+.0018))
    rod("Scuttle ventilation slot",*ends,.0038,panel_gap)
for x in (-.37,.37):
    hit,point,_,_ = body_surface.ray_cast((x,-1.025,2),(0,0,-1))
    if not hit:
        raise ValueError("Wiper spindle seal misses the body")
    rod("Scuttle spindle mounting grommet",(x,-1.023,point.z-.003),
        (x,-1.027,1.026),.027,RUBBER)
for modifier in list(cab.modifiers):
    cab.modifiers.remove(modifier)
bpy.context.view_layer.objects.active = cab
for cutter in window_cutters:
    aperture = cab.modifiers.new("Glazing aperture","BOOLEAN")
    aperture.object = cutter
    aperture.material_mode = "TRANSFER"
    bpy.ops.object.modifier_apply(modifier=aperture.name)
    bpy.data.objects.remove(cutter,do_unlink=True)
# Cut through the solid shoulder of the body while retaining the outer sills,
# firewall, roof liner and back wall. The upper cut follows the windscreen rake.
footwell = profile_loft("Cab cavity cutter", [
    [(-width, y, .548), (width, y, .548), (width, y, upper),
     (-width, y, upper)]
    for y, width, upper in ((-.802,.615,1.19),(-.441,.653,1.542),
                            (.465,.653,1.542),(.635,.630,1.510))
], DARK, root)
for panel_part in (cab, shell):
    if panel_part == shell:
        # Keep the white upper shell and the lower footwell from sharing cut faces.
        footwell.scale.x = .980
        footwell.scale.y = .985
    cut = panel_part.modifiers.new("Passenger cell and footwell", "BOOLEAN")
    cut.solver = "EXACT"
    cut.object = footwell
    cut.material_mode = "TRANSFER"
    with bpy.context.temp_override(object=panel_part, active_object=panel_part):
        bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(footwell, do_unlink=True)
carpet = material("Cab charcoal footwell carpet", (.025,.031,.034), 0,.91)
box("Cab carpeted floor", (0,-.078,.564), (1.20,1.386,.030), carpet,.013)
box("Cab rear bulkhead liner", (0,.618,.840), (1.22,.025,.51), carpet,.015)
for side in (-1, 1):
    x = side*.386
    box("Cab rubber foot mat", (x,-.393,.588), (.407,.55,.013), RUBBER,.011)
    for y in (-.58,-.52,-.46,-.40,-.34):
        box("Cab foot mat rib", (x,y,.596), (.350,.010,.005), DARK,.001)
    for rail_x in (x-.126,x+.126):
        box("Cab seat rail", (rail_x,.213,.605), (.048,.374,.054), METAL,.006)
    box("Cab seat riser", (x,.226,.686), (.266,.310,.132), DARK,.015)

# Hang the three pedals from a cross-shaft housed against the firewall.
box("Pedal carrier mounting plate", (.384,-.783,.903), (.402,.026,.153), DARK,.012)
rod("Pedal cross-shaft", (.206,-.748,.922), (.562,-.748,.922), .011, METAL)
for name, x, width, height, lower_y, lower_z in (
    ("Clutch", .516, .073, .065, -.482, .706),
    ("Brake", .390, .081, .071, -.478, .704),
    ("Accelerator", .258, .047, .104, -.510, .680),
):
    pivot = Vector((x,-.748,.922))
    knee = Vector((x,-.678,.771))
    pad = Vector((x,lower_y,lower_z))
    rod(f"{name} pedal pivot sleeve", pivot - Vector((.013,0,0)),
        pivot + Vector((.013,0,0)), .016, METAL)
    rod(f"{name} pedal upper arm", pivot, knee, .010, DARK)
    rod(f"{name} pedal lower arm", knee, pad - Vector((0,.009,0)), .010, DARK)
    pitch = math.radians(22)
    face_normal = Vector((0,math.cos(pitch),math.sin(pitch)))
    face_up = Vector((0,-math.sin(pitch),math.cos(pitch)))
    backing = box(f"{name} pedal pressed backing", pad - face_normal*.008,
                  (width+.006,.009,height+.006), METAL,.006)
    rubber_pad = box(f"{name} pedal rubber pad", pad,
                     (width,.014,height), RUBBER,.007)
    backing.rotation_euler.x = rubber_pad.rotation_euler.x = pitch
    for rib in range(-2,3):
        tread = box(f"{name} pedal tread rib",
                    pad + face_normal*.008 + face_up*(rib*height*.144),
                    (width*.80,.004,.0045), DARK,.001)
        tread.rotation_euler.x = pitch
for x in (.224,.544):
    fastener = cylinder("Pedal carrier fixing", (x,-.765,.966), .009,.012,
                        METAL,axis_x=False,vertices=8,root=root)
    fastener.rotation_euler.x = math.pi*.5

# Shape a padded dash below the raked windscreen, with a hood over the dials.
dash_trim = material("Dash charcoal vinyl",(.052,.060,.063),.04,.63)
profile_loft("Padded dashboard", [
    [(x,y+abs(x)*.065,z-abs(x)*.042) for y,z in (
        (-.975,1.012),(-.954,1.072),(-.875,1.114),(-.668,1.124),
        (-.585,1.083),(-.598,1.025),(-.679,.999),(-.927,.993),
    )] for x in (-.726,-.691,-.54,-.22,.21,.54,.691,.726)
],dash_trim,root,unwrap=True)
box("Instrument cluster shade",(.390,-.680,1.131),(.315,.142,.116),dash_trim,.031)
box("Recessed dial panel",(.390,-.606,1.128),(.277,.020,.084),DARK,.012)
dial_marking = material("Warm gauge markings",(.64,.69,.65),.15,.42)
for x,radius in ((.326,.033),(.448,.030)):
    bezel = cylinder("Analog instrument bezel",(x,-.592,1.129),radius,.015,METAL,
                     axis_x=False,vertices=24,root=root)
    bezel.rotation_euler.x = math.pi/2
    dial = cylinder("Analog instrument face",(x,-.581,1.129),radius-.004,.012,DARK,
                    axis_x=False,vertices=24,root=root)
    dial.rotation_euler.x = math.pi/2
    for tick in range(7):
        angle = math.radians(-135+tick*45)
        mark = box("Gauge graduations",(x+radius*.67*math.sin(angle),-.573,
                   1.129+radius*.67*math.cos(angle)),(.0028,.003,.0063),dial_marking,.001)
        mark.rotation_euler.y = angle
    needle = box("Gauge needle",(x+.007,-.571,1.132),(.003,.004,.028),RED_LAMP,.001)
    needle.rotation_euler.y = .79
box("Centre ventilation surround",(0,-.585,1.069),(.227,.035,.060),DARK,.008)
for z in (1.052,1.069,1.086):
    box("Centre ventilation louver",(0,-.565,z),(.197,.012,.007),dash_trim,.002)

# The lowered center trim meets the dash and tapers between the front seats.
console_plastic = material("Console grained vinyl", (.036,.045,.052), 0,.72)
console_rubber = material("Console matte rubber", (.023,.028,.031), 0,.88)
profile_loft("Cab console tunnel", [
    [(-width,y,.969), (width,y,.969), (width,y,top-.026),
     (width-.022,y,top), (-width+.022,y,top), (-width,y,top-.026)]
    for y,width,top in ((-.569,.139,1.049),(-.520,.145,1.066),
                        (-.277,.129,1.074),(.169,.100,1.064),
                        (.379,.101,1.065),(.407,.089,1.048))
], console_plastic, root, unwrap=True)
box("Cab console gear surround", (0,-.224,1.057), (.154,.144,.024), DARK, .011)
def gear_boot_outline(z, x_radius, y_radius):
    return [(x_radius*math.cos(step*math.tau/16),
             -.221+y_radius*math.sin(step*math.tau/16),z)
            for step in range(16)]

profile_loft("Cab console gear gaiter", [
    gear_boot_outline(z, x_radius, y_radius)
    for z,x_radius,y_radius in ((1.058,.061,.055),(1.068,.060,.054),
                               (1.073,.052,.045),(1.083,.049,.043),
                               (1.089,.041,.035),(1.102,.035,.030),
                               (1.111,.020,.020))
], console_rubber, root, unwrap=True)
rod("Cab console gear stem", (0,-.221,1.106), (0,-.191,1.154), .010, METAL)
box("Cab console gear knob", (0,-.188,1.159), (.055,.055,.048), console_plastic,.016)
box("Cab console parking brake slot", (-.014,.228,1.045), (.054,.236,.024), DARK,.006)
rod("Cab console parking brake arm", (-.014,.321,1.045),(-.014,.158,1.080),.014,console_plastic)
rod("Cab console parking brake grip", (-.014,.190,1.075),(-.014,.087,1.096),.018,console_rubber)
rod("Cab console parking brake button", (-.014,.090,1.095),(-.014,.079,1.098),.008,METAL)
for side in (-1, 1):
    rod("Cab console seat belt buckle stalk", (side*.132,.317,.993),
        (side*.141,.294,1.104), .010, DARK)
    box("Cab console seat belt buckle body", (side*.141,.294,1.109),
        (.031,.043,.048), DARK,.006)
    box("Cab console seat belt release", (side*.141,.291,1.135),
        (.020,.024,.010), RED_LAMP,.001)
# Seat the controls above the trim while maintaining overlap at their collars.
for part in root.children:
    if part.name.startswith(("Cab console gear", "Cab console parking")):
        part.location.z += .021

wheel_center = Vector((.386,-.135,1.158))
wheel_axis = Vector((0,.93,.367)).normalized()
wheel_up = Vector((0,-wheel_axis.z,wheel_axis.y))
pivot = bpy.data.objects.new("SteeringPivot",None)
bpy.context.collection.objects.link(pivot)
pivot.parent = root
bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
    major_radius=.132,minor_radius=.014,location=(0,0,0),rotation=(math.atan2(-wheel_axis.y,wheel_axis.z),0,0))
rim = bpy.context.object
rim.name = "Cab steering rim"
rim.parent = pivot
rim.data.materials.append(dash_trim)
for face in rim.data.polygons:
    face.use_smooth = True
for direction in (-1,1):
    spoke = cube("Steering wheel spoke",(direction*.069,0,0),(.116,.018,.030),
                 dash_trim,.005,pivot,bevel_segments=1)
    spoke.rotation_euler.x = math.atan2(wheel_up.y,wheel_up.z)
hub = cylinder("Steering wheel horn pad",(0,0,0),.049,.030,dash_trim,axis_x=False,
               vertices=24,root=pivot)
hub.rotation_euler = wheel_axis.to_track_quat("Z","Y").to_euler()
pivot.location = wheel_center
rod("Steering column",(.386,-.626,1.107),wheel_center-wheel_axis*.011,.024,DARK)

seat_cloth = material("Cab woven charcoal cloth", (.105,.122,.129), 0,.91)
seat_inset = material("Cab seat ribbed insert", (.162,.176,.175), 0,.87)
corduroy = bpy.data.images.load(str(Path(__file__).resolve().parents[1] / "art/surfaces/tractor_seat_corduroy.png"))
corduroy.pack()
nodes = seat_inset.node_tree.nodes
fabric_image = nodes.new("ShaderNodeTexImage")
fabric_image.image = corduroy
seat_inset.node_tree.links.new(fabric_image.outputs["Color"],
                              next(node for node in nodes if node.type == "BSDF_PRINCIPLED").inputs["Base Color"])
stitching = material("Dark blue upholstery piping", (.046,.065,.078), 0,.88)


def seat_insert(name, at, size, face_axis):
    insert = box(name, at, size, seat_inset, .009)
    uv = insert.data.uv_layers.active
    for polygon in insert.data.polygons:
        # Keep the cord ribs aligned with the visible insert, reserving a separate
        # part of the image for the factory cube unwrap on the hidden faces.
        is_front = polygon.normal.z > .99 if face_axis == 1 else polygon.normal.y < -.99
        for index in polygon.loop_indices:
            corner = uv.data[index]
            if is_front:
                point = insert.data.vertices[insert.data.loops[index].vertex_index].co
                corner.uv = (.025 + .95 * (point.x / size[0] + .5),
                             .025 + .44 * (point[face_axis] / size[face_axis] + .5))
            else:
                corner.uv.y = .52 + .46 * corner.uv.y
    return insert


existing_cabin_parts = set(root.children)
for side in (-1, 1):
    x = side*.386
    box("Seat cushion", (x,.226,1.043), (.441,.378,.090), seat_cloth,.028)
    seat_insert("Seat cushion cloth insert", (x,.226,1.086),
                (.276,.288,.030), 1)
    back = box("Seat upholstered backrest", (x,.442,1.145),
               (.420,.113,.297), seat_cloth,.031)
    back.rotation_euler.x = -.105
    insert = seat_insert("Seat centre cloth insert", (x,.380,1.152),
                         (.270,.026,.228), 2)
    insert.rotation_euler.x = back.rotation_euler.x
    for edge in (-1, 1):
        piping = cylinder("Seat insert edge piping", (edge*.125,-.0125,0),
                          .0026,.198,stitching,axis_x=False,vertices=8,bevel_segments=1)
        piping.parent = insert

    for offset in (-.166,.166):
        bolster = box("Seat side bolster", (x+offset,.377,1.147),
                      (.082,.061,.245), seat_cloth,.021)
        bolster.rotation_euler.x = back.rotation_euler.x
    for offset in (-.070,.070):
        rod("Headrest guide", (x+offset,.453,1.258),
            (x+offset,.459,1.330), .010,METAL)
    headrest = box("Seat padded headrest", (x,.459,1.363),
                  (.232,.099,.100), seat_cloth,.028)
    headrest.rotation_euler.x = back.rotation_euler.x
for part in set(root.children) - existing_cabin_parts:
    part.location.z -= .250

# Keep closed seals seamless and unwrap the capped tow hitch after beveling.
bpy.ops.object.select_all(action="DESELECT")
for part in root.children_recursive:
    if part.type == "CURVE":
        if part.name in {"Bonnet shut line", "Fuel filler door seam"}:
            part.data.bevel_resolution = 1
        part.select_set(True)
        bpy.context.view_layer.objects.active = part
bpy.ops.object.convert(target="MESH")
for part in root.children_recursive:
    if part.name.startswith(("Swan neck tow hitch", "Door upper seam")):
        for layer in list(part.data.uv_layers):
            part.data.uv_layers.remove(layer)

uv_parts = [part for part in root.children_recursive
            if part.type == "MESH" and (part == shell or not part.data.uv_layers)]
if uv_parts:
    bpy.ops.object.select_all(action="DESELECT")
    for part in uv_parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = uv_parts[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
export_vehicle(root,"a_traktor.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"A-traktor.blend"))
