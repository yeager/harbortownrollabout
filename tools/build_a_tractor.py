"""Model the white, pickup-converted Swedish A-traktor in the reference."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (clear_scene, cube, cylinder, material, mesh_from_rings,
                            export_vehicle, profile_loft, SOURCE_DIR, PAINT_WHITE, GLASS, DARK,
                            RUBBER, METAL, RED_LAMP, pipe, text_obj)

clear_scene()
# Smooth sheet metal needs no triplanar grain from the surface importer.
bodywork = material("White satin bodywork",(.89,.91,.87),.12,.42)
wheel_finish = material("Satin silver wheel finish",(.51,.54,.56),.67,.31)
root=bpy.data.objects.new("White A-traktor",None)
bpy.context.collection.objects.link(root)
def box(name,loc,size,finish,bevel=.025):
    return cube(name,loc,size,finish,bevel,root)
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
                taper = min(1,step/3,(38-step)/3)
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
glass.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = .68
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
    pipe(name+" rubber seal",outline+outline[:1],seal_radius,RUBBER,root)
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
glazed_panel("Cab backlight",rear_window,.012,1,(.39,1.10))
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
headlamp_glass = material("A-tractor fluted headlight glass",(.58,.65,.69),.18,.24)
mirror_glass = material("A-tractor mirror glass",(.42,.51,.56),.93,.11)
panel_gap = material("A-tractor panel gap",(.17,.18,.18),0,.7)
for side in [-1,1]:
    for edge_y, sill_y in ((-.94,-.81),(.393,.365)):
        rod("Door upper seam",(side*.828,edge_y,.914),
            (side*.891,edge_y,.748),.004,panel_gap)
        rod("Door lower seam",(side*.891,edge_y,.748),
            (side*.891,sill_y,.437),.004,panel_gap)
    rod("Door sill seam",(side*.891,-.81,.437),(side*.891,.365,.437),.004,panel_gap)
    box("Door handle gasket",(side*.856,.236,.858),(.020,.188,.050),RUBBER,.011)
    box("Door handle grip",(side*.872,.236,.862),(.024,.151,.027),DARK,.007)
    rod("Door lock cylinder",(side*.870,.302,.825),(side*.884,.302,.825),.011,METAL)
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
        ("Tail light gasket",.70,.354,RUBBER,0,.010),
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
    lamp_x = side*.568
    box("Headlight gasket",(lamp_x,-2.331,.73),(.392,.052,.203),RUBBER,.013)
    box("Headlight bezel",(lamp_x,-2.354,.73),(.366,.027,.182),METAL,.010)
    box("Headlight lens",(lamp_x,-2.367,.73),(.346,.020,.164),headlamp_glass,.009)
    for flute in range(-7,8):
        box("Headlight glass flute",(lamp_x+flute*.021,-2.378,.73),
            (.003,.003,.138),headlamp_glass,.001)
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
        [(side*x,y,z+rise) for x,z in (
            (.734,.992),(.730,.997),(.735,1.025),(.746,1.053),
            (.753,1.061),(.779,1.061),(.784,1.057),(.782,1.050),
            (.751,1.049),(.741,1.021),(.738,.996),
        )]
        for y,rise in bed_rail_stations
    ],bed_rail_finish,root)
    box("Wheel housing in bed",(side*.686,1.39,.770),(.14,.55,.093),RUBBER,.040)
    # The inner edge meets the headlight, while the outer edge turns into the fender.
    for label,finish,sections in (
        ("Front indicator gasket",RUBBER,(
            (.758,-2.363,.095),(.799,-2.367,.099),(.831,-2.329,.095),
            (.847,-2.279,.079),(.851,-2.247,.063),
        )),
        ("Front amber indicator",amber,(
            (.768,-2.373,.076),(.799,-2.374,.083),(.831,-2.339,.081),
            (.848,-2.290,.069),(.854,-2.258,.051),
        )),
    ):
        lamp = profile_loft(label, [
            [(side*(x-.80),y+2.36+depth,z)
             for depth,z in ((.021,-height),(.003,-height),(-.002,-height+.007),
                             (-.002,height-.007),(.003,height),(.021,height))]
            for x,y,height in sections
        ],finish,root)
        lamp.location = (side*.80,-2.36,.73)
    box("Tailgate hinge",(side*.47,2.195,.631),(.112,.027,.040),METAL,.006)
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
    for step in range(12):
        fraction = step/12
        y,z = Vector(start).lerp(Vector(end),fraction)
        hit,point,_,_ = shell.ray_cast((2,y,z),(-1,0,0))
        if not hit:
            raise ValueError("Fuel filler door misses the rear quarter")
        fuel_door_outline.append((point.x+.003,y,z))
pipe("Fuel filler door seam",fuel_door_outline+fuel_door_outline[:1],
     .0024,panel_gap,root)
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
box("Tailgate handle pocket liner",(0,2.188,.861),(.204,.017,.048),RUBBER,.009)
box("Tailgate handle grip",(0,2.202,.869),(.155,.016,.021),DARK,.005)
box("Rear registration holder",(0,2.197,.73),(.456,.025,.124),DARK,.008)
box("Rear registration",(0,2.215,.73),(.43,.017,.10),PAINT_WHITE,.006)
plate_blue = material("Rear registration blue enamel",(.018,.105,.48),0,.42)
box("Rear registration blue band",(.195,2.225,.73),(.03,.003,.09),plate_blue,.001)
registration = text_obj("Rear registration characters","AXL 30A",(.139,2.226,.703),
                        .071,DARK,root=root,flat=True)
registration.rotation_euler = (math.pi/2,0,math.pi)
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
rod("Rolled exhaust pipe",(-.65,1.91,.331),(-.65,2.28,.285),.047,METAL)
rod("Exhaust bore",(-.65,2.277,.285),(-.65,2.286,.284),.035,RUBBER)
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
box("Front registration",(0,-2.401,.457),(.43,.017,.10),PAINT_WHITE,.006)
box("Front registration blue band",(-.195,-2.411,.457),(.03,.003,.09),plate_blue,.001)
registration = text_obj("Front registration characters","AXL 30A",(-.139,-2.412,.430),
                        .071,DARK,root=root,flat=True)
registration.rotation_euler = (math.pi/2,0,0)
for end,direction,y,z in (("Front",-1,-2.411,.457),("Rear",1,2.225,.73)):
    country = text_obj(end+" registration country mark","S",
                       (direction*.202,y+direction*.003,z-.024),
                       .025,bodywork,root=root,flat=True)
    country.rotation_euler = (math.pi/2,0,math.pi if direction > 0 else 0)
    for x in (-.156,.190):
        screw = cylinder(end+" plate screw",(direction*x,y+direction*.001,z+.036),
                         .0045,.004,METAL,False,12,root)
        screw.rotation_euler.x = math.pi/2
        box(end+" plate screw slot",(direction*x,y+direction*.0035,z+.036),
            (.006,.001,.0012),DARK,.0003)
box("Recessed radiator grille backing",(0,-2.337,.73),(.748,.048,.224),RUBBER,.009)
grille_outline = [
    (-.344,-2.371,.626),(.344,-2.371,.626),(.362,-2.371,.644),
    (.362,-2.371,.816),(.344,-2.371,.834),(-.344,-2.371,.834),
    (-.362,-2.371,.816),(-.362,-2.371,.644),
]
pipe("Radiator grille surround",grille_outline+grille_outline[:1],.010,DARK,root)
for z in (.675,.786):
    box("Grille cross support",(0,-2.355,z),(.70,.017,.012),DARK,.004)
for i in range(-6,7):
    box("Recessed grille rib",(i*.052,-2.365,.73),(.014,.017,.184),METAL,.004)
# Stand the sign off the cab glass on two rubber-backed brackets.
for x in (-.34,-.12):
    box("LGF rubber mounting pad",(x,.882,1.13),(.043,.038,.066),RUBBER,.007)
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
    samples = max(1,math.ceil((end-start).length/.010))
    for step in range(samples):
        x,y = start.lerp(end,step/samples)
        hit,point,_,_ = body_surface.ray_cast((x,y,3),(0,0,-1))
        if not hit:
            raise ValueError(f"Bonnet seam misses body at {x:.3f}, {y:.3f}")
        bonnet_seam.append((x,y,point.z+.0014))
pipe("Bonnet shut line",bonnet_seam+bonnet_seam[:1],.0018,panel_gap,root)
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
box("Dark cab upper trim",(0,-.028,.994),(1.42,1.68,.078),DARK,.024)
export_vehicle(root,"a_traktor.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"A-traktor.blend"))
