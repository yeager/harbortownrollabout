"""Build the parked police minibus and motorcycle from editable meshes."""
from math import cos, pi, sin, sqrt, tau
from pathlib import Path
import json
import subprocess
import sys
import tempfile

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import SOURCE_DIR, clear_scene, cube, cylinder, export_vehicle, material, profile_loft
from build_track_coupe import oval, tube
from police_suv_body import panel_word


def palette():
    return [material(name, rgb, metal, roughness) for name, rgb, metal, roughness in [
        ("Fleet white", (.91, .94, .94), .25, .26),
        ("Patrol blue", (.018, .105, .57), .12, .32),
        ("Lime reflective film", (.80, .93, .02), .04, .31),
        ("Smoked glazing", (.023, .054, .083), .23, .19),
        ("Rubber and trim", (.021, .025, .030), .04, .64),
        ("Brushed steel", (.53, .58, .62), .73, .24),
        ("Blue light lens", (.02, .30, .76), .22, .21),
        ("Tail lamp red", (.65, .025, .035), .12, .24),
    ]]


def minibus():
    def box(name, location, dimensions, finish, bevel):
        return cube(name, location, dimensions, finish, min(bevel, .43 * min(dimensions)))

    white, blue, lime, glass, black, steel, beacon, red = palette()
    plate_blue = material("Registration country blue", (.018, .095, .48), .03, .38)

    def registration_plate(name, x, y, z, depth, facing):
        box(name, (x, y, z), (.436, depth, .087), white, .007)
        face_y = y + facing * depth * .5
        band_x = x + facing * .191
        box(name + " country band", (band_x, face_y, z),
            (.036, .005, .068), plate_blue, .002)
        for screw_x in (x-.165,x+.162):
            screw = cylinder(name+" mounting screw",(screw_x,face_y+facing*.003,z+.031),
                             .0055,.007,steel,axis_x=False,vertices=8)
            screw.rotation_euler.x = pi/2
        rotation = pi if facing > 0 else 0
        labels = [
            panel_word(name + " country mark", "S",
                       (band_x, face_y + facing * .004, z - .012), .021, rotation, white),
            panel_word(name + " number", "AXL 148",
                       (x - facing * .017, face_y + facing * .0015, z), .055, rotation, black),
        ]
        bpy.ops.object.select_all(action="DESELECT")
        for label in labels:
            label.select_set(True)
        bpy.context.view_layer.objects.active = labels[0]
        bpy.ops.object.convert(target="MESH")
        for label in bpy.context.selected_objects:
            for layer in list(label.data.uv_layers):
                label.data.uv_layers.remove(layer)

    intake_trim = material("Satin intake trim", (.075,.083,.09), .20,.48)

    def window_seal(name, width, height, radius, thickness, back_depth, point):
        # A closed rubber profile with a rounded face and an inner lip.
        section = ((0,back_depth),(.004,.012),(.011,.022),(thickness-.004,.022),
                   (thickness,.017),(thickness,back_depth),(0,back_depth))
        rings = []
        for inset, depth in section:
            fillet = radius-inset
            ring = []
            for corner, (side_x, side_z) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
                for step in range(5):
                    angle = (corner+step/4)*pi/2
                    u = side_x*(width*.5-radius)+fillet*cos(angle)
                    v = side_z*(height*.5-radius)+fillet*sin(angle)
                    ring.append(point(u,v,depth))
            rings.append(ring)
        seal = profile_loft(name,rings,black,None,close_ends=False,unwrap=True)
        welded = bmesh.new()
        welded.from_mesh(seal.data)
        bmesh.ops.remove_doubles(welded,verts=list(welded.verts),dist=.00001)
        bmesh.ops.recalc_face_normals(welded,faces=list(welded.faces))
        welded.to_mesh(seal.data)
        welded.free()

    # Longitudinal cross sections leave the cabin tall and the front bumper rounded.
    sections = [
        (-2.62, .83, .77, 1.24, 1.32),
        (-2.59, .894, .83, 1.285, 1.366),
        (-2.54, .945, .907, 1.326, 1.417),
        (-2.48, .98, .97, 1.36, 1.45),
        (-2.34, .994, 1.025, 1.394, 1.49),
        (-1.84, 1.01, 1.17, 1.50, 1.60),
        (-1.28, 1.02, 1.64, 2.15, 2.25),
        (-.94, 1.02, 1.72, 2.27, 2.32),
        (1.84, 1.02, 1.72, 2.27, 2.32),
        (2.43, .995, 1.70, 2.21, 2.26),
        (2.57, .92, 1.69, 2.13, 2.15),
    ]
    rings = []
    for y, w, belt, roof, crown in sections:
        profile = [Vector((x, y, z)) for x, z in [
            (-.88*w,.39),(-w,.62),(-w,belt),(-.91*w,roof),(-.74*w,crown),
            (.74*w,crown),(.91*w,roof),(w,belt),(w,.62),(.88*w,.39)]]
        roundness = min(1.0, max(0.0, (-y-1.84)/.49))
        ring = []
        for index, corner in enumerate(profile):
            entry = corner.lerp(profile[index-1], .23)
            exit = corner.lerp(profile[(index+1) % len(profile)], .23)
            ring.extend((entry, corner.lerp((entry + exit)*.5, .5*roundness), exit))
        rings.append(ring)
    body = profile_loft("Pressed van body", rings, white, None)
    for axle in [-1.65, 1.67]:
        for side in [-1, 1]:
            bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=.442, depth=.55,
                                                location=(side*1.04, axle, .377))
            cutter = bpy.context.object
            cutter.rotation_euler.y = pi/2
            cut = body.modifiers.new("Wheel opening", "BOOLEAN")
            cut.object = cutter
            bpy.context.view_layer.objects.active = body
            bpy.ops.object.modifier_apply(modifier=cut.name)
            bpy.data.objects.remove(cutter, do_unlink=True)
            cylinder("Van tyre", (side*.932, axle, .377), .374, .264, black)
            cylinder("Machined rim", (side*1.066, axle, .377), .246, .026, steel)
            cylinder("Wheel dish", (side*1.084, axle, .377), .178, .015, black)
            for i in range(7):
                angle = tau*i/7
                spoke = box("Alloy spoke", (side*1.098, axle+.126*cos(angle), .377+.126*sin(angle)),
                             (.024,.18,.036), steel, .01)
                spoke.rotation_euler.x = angle
            cylinder("Hub cap", (side*1.11, axle, .377), .064, .027, steel)
    def cut_cab(tool, name):
        cut = body.modifiers.new(name, "BOOLEAN")
        cut.object = tool
        cut.operation = "DIFFERENCE"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(tool, do_unlink=True)

    # Read the windshield from the actual outer shell before removing the cabin.
    screen_rows = [(1.665,.797),(1.682,.836),(1.753,.839),(1.840,.834),
                   (1.927,.829),(2.014,.820),(2.101,.806),(2.165,.789),(2.182,.763)]
    screen_columns = 13
    pane = []
    for z, half_width in screen_rows:
        row = []
        for column in range(screen_columns):
            x = half_width*(2*column/(screen_columns-1)-1)
            hit, point, normal, _ = body.ray_cast((x,-3,z),(0,1,0))
            if not hit:
                raise ValueError(f"Windshield point misses the hull at {x:.3f}, {z:.3f}")
            row.append(point)
        pane.append(row)
    screen_edge = (pane[0]+[row[-1] for row in pane[1:-1]]+
                   pane[-1][::-1]+[row[0] for row in pane[-2:0:-1]])
    cab_profile = ((-1.68,.64),(.328,.64),(.328,2.218),(-.98,2.218),
                   (-1.14,2.110),(-1.67,1.56))
    cut_cab(profile_loft("Front cab void",[
        [(x,y,z) for y,z in cab_profile] for x in (-.845,.845)
    ],black,None), "Cab interior")
    cut_cab(profile_loft("Windshield opening tool",[
        [(v.x*.988,v.y+depth,1.925+(v.z-1.925)*.98) for v in screen_edge]
        for depth in (-.060,.39)
    ],black,None), "Windshield aperture")
    for side in (-1,1):
        window_tool = box("Cab side window aperture", (side*.994,-.72,1.885),
                          (.446,.887,.370), black,.039)
        cut_cab(window_tool,"Front side glazing aperture")
    # Remove sub-millimetre fragments where the glazing cut meets the cabin cut.
    cleaned = bmesh.new()
    cleaned.from_mesh(body.data)
    bmesh.ops.triangulate(cleaned,faces=list(cleaned.faces),
                          quad_method="BEAUTY",ngon_method="BEAUTY")
    bmesh.ops.remove_doubles(cleaned,verts=list(cleaned.verts),dist=.0003)
    bmesh.ops.dissolve_degenerate(cleaned,edges=list(cleaned.edges),dist=.0003)
    bmesh.ops.recalc_face_normals(cleaned,faces=list(cleaned.faces))
    for face in cleaned.faces:
        face.smooth = max(vertex.co.y for vertex in face.verts) <= -1.839
    for edge in cleaned.edges:
        if edge.is_manifold:
            front_transition = all(face.smooth for face in edge.link_faces)
            edge.smooth = edge.calc_face_angle() <= (1.45 if front_transition else .70)
    cleaned.to_mesh(body.data)
    cleaned.free()

    cab_glass = material("Cab light smoked safety glass",(.20,.33,.41),.04,.19)
    next(node for node in cab_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .24
    cab_glass.surface_render_method = "BLENDED"
    mesh = bpy.data.meshes.new("Raked windshield glazing")
    faces = []
    for row in range(len(pane)-1):
        for column in range(screen_columns-1):
            index = row*screen_columns+column
            faces.append((index,index+1,index+1+screen_columns,index+screen_columns))
    mesh.from_pydata([point+Vector((0,-.013,0)) for row in pane for point in row],[],faces)
    mesh.materials.append(cab_glass)
    windshield = bpy.data.objects.new("Raked windshield",mesh)
    bpy.context.collection.objects.link(windshield)
    tube("Windshield perimeter seal",[point+Vector((0,-.018,0)) for point in
                                      screen_edge+screen_edge[:1]],.013,black)
    for column in (2,7):
        pivot = pane[1][column].lerp(pane[2][column],.38)+Vector((0,-.025,0))
        elbow = pane[3][column+2]+Vector((0,-.040,0))
        tube("Front wiper arm",[pivot,elbow],.009,black)
        blade = [pane[row][column+shift]+Vector((0,-.024,0))
                 for row,shift in ((2,1),(3,2),(4,3))]
        tube("Front wiper blade",blade,.013,black)
        boot = box("Front wiper spindle boot",pivot,(.058,.032,.040),black,.013)
        boot.rotation_euler.x = -.62

    cab_trim = material("Minibus charcoal dashboard trim",(.048,.053,.058),.02,.58)
    fabric = material("Minibus graphite seat cloth",(.086,.099,.111),0,.87)
    insert = material("Minibus grey seat insert",(.153,.166,.178),0,.91)
    box("Cab carpeted floor",(0,-.676,.676),(1.674,1.946,.042),black,.012)
    box("Cab moulded dashboard",(0,-1.546,1.483),(1.677,.393,.176),cab_trim,.056)
    box("Cab footwell liner",(0,-1.548,1.126),(1.54,.064,.502),cab_trim,.024)
    for x in (-.682,-.224,.224,.682):
        box("Cab ventilation bezel",(x,-1.343,1.492),(.174,.033,.080),black,.013)
        for z in (1.472,1.490,1.508):
            box("Cab ventilation slat",(x,-1.321,z),(.143,.012,.007),cab_trim,.002)
    for x, z, width in ((.400,.836,.074),(.557,.853,.054)):
        tube("Cab pedal arm",[(x,-1.524,.963),(x,-1.432,z)],.013,black)
        pad = box("Cab pedal pad",(x,-1.423,z),(width,.028,.079),black,.011)
        pad.rotation_euler.x = -.35
    box("Cab centre console",(0,-1.361,1.364),(.346,.161,.245),cab_trim,.038)
    box("Cab radio display",(0,-1.270,1.414),(.211,.024,.072),black,.013)
    box("Cab radio display glass",(0,-1.254,1.420),(.172,.015,.039),cab_glass,.005)
    for x in (-.090,0,.090):
        dial = cylinder("Cab climate dial",(x,-1.269,1.329),.024,.020,black,
                        axis_x=False,vertices=18)
        dial.rotation_euler.x = pi/2
    box("Cab instrument cowl",(.466,-1.453,1.592),(.401,.229,.122),black,.033)
    for x in (.384,.548):
        dial = cylinder("Cab instrument dial",(x,-1.328,1.585),.044,.023,steel,
                        axis_x=False,vertices=24)
        dial.rotation_euler.x = pi/2
        face = cylinder("Cab instrument dial face",(x,-1.312,1.585),.038,.014,black,
                        axis_x=False,vertices=24)
        face.rotation_euler.x = pi/2
        hand = box("Cab instrument needle",(x,-1.302,1.585),(.004,.006,.056),red,.001)
        hand.rotation_euler.y = -.54
    steering = Vector((.466,-1.235,1.501))
    tilt = -pi*.36
    bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
        location=steering,rotation=(tilt,0,0),major_radius=.167,minor_radius=.017)
    rim = bpy.context.object
    rim.name = "Cab steering wheel rim"
    rim.data.materials.append(black)
    for face in rim.data.polygons:
        face.use_smooth = True
    tube("Cab steering column",[(.466,-1.475,1.43),steering],.037,cab_trim)
    hub = box("Cab steering wheel hub",steering,(.181,.056,.104),black,.019)
    hub.rotation_euler.x = tilt+pi/2
    for direction in (-1,1):
        tube("Cab steering spoke",[steering,steering+Vector((direction*.158,.009,0))],.020,cab_trim)
    for x, width in ((.451,.431),(-.285,.811)):
        box("Cab seat pedestal",(x,-.655,.791),(width*.83,.402,.206),black,.025)
        box("Cab seat cushion",(x,-.681,.938),(width,.497,.151),fabric,.053)
        back = box("Cab seat backrest",(x,-.400,1.202),(width,.174,.465),fabric,.045)
        back.rotation_euler.x = -.10
        panels = (x,) if width < .5 else (x-.194,x+.194)
        for panel in panels:
            pad = box("Cab seat backrest textile panel",(panel,-.492,1.217),
                      (.287,.034,.316),insert,.013)
            pad.rotation_euler.x = back.rotation_euler.x
            for post in (-.057,.057):
                cylinder("Cab headrest post",(panel+post,-.382,1.467),.008,.124,steel,
                         axis_x=False,vertices=14)
            box("Cab seat headrest",(panel,-.381,1.535),(.223,.135,.141),fabric,.035)

    for side in [-1, 1]:
        for y, length in [(-.72,.92),(.34,1.11),(1.60,1.24)]:
            window_seal("Passenger window rubber seal",length+.038,.451,.052,.026,-.036,
                        lambda u,v,d: (side*(1.025+d),y+u,1.885+v))
            glazing = cab_glass if y < 0 else glass
            box("Cab side glazing" if y < 0 else "Blue-black passenger glazing",
                (side*1.024,y,1.885),(.032,length,.415),glazing,.047)
        for index in range(7):
            y = -1.54+index*.570
            # The body tapers slightly at the front and at the rear corner.
            outer = 1.015 if index in (0,6) else 1.024
            box("Reflective upper side block", (side*outer,y,.968),
                 (.017,.551,.234), blue if index % 2 == 0 else lime, .005)
        for index in range(4):
            y = -.8625+index*.575
            box("Reflective lower side block", (side*1.024,y,.748),
                 (.015,.555,.150), lime if index % 2 == 0 else blue, .005)
        lettering = panel_word("Sliding door police lettering", "POLIS",
                               (side*1.024,.46,1.30), .27, side*pi/2, blue)
        lettering.data.extrude = .006
        bpy.ops.object.select_all(action="DESELECT")
        lettering.select_set(True)
        bpy.context.view_layer.objects.active = lettering
        bpy.ops.object.convert(target="MESH")
        for uv_layer in list(lettering.data.uv_layers):
            lettering.data.uv_layers.remove(uv_layer)
        for door, y in (("Cab door", -.54), ("Sliding door", -.10)):
            box(f"{door} handle pocket", (side*1.023,y,1.40),
                (.018,.195,.072), black, .007)
            for end in (-1, 1):
                box(f"{door} handle pivot", (side*1.039,y+end*.070,1.402),
                    (.027,.033,.036), black, .009)
            box(f"{door} pull grip", (side*1.055,y,1.402),
                (.023,.169,.028), intake_trim, .009)
        lock = cylinder("Cab door lock cylinder", (side*1.036,-.635,1.40),
                        .013,.013,steel,vertices=16)
        box("Cab door lock keyway", (side*1.043,lock.location.y,lock.location.z),
            (.005,.003,.012), black, .001)
        tube("Sliding door perimeter seam", [
            (side*1.021,-.245,1.685),(side*1.034,-.245,.824),
            (side*1.032,-.214,.771),(side*1.032,.881,.771),
            (side*1.034,.925,.824),(side*1.021,.925,1.685),
        ], .006, black)
        tube("Sliding door lower runner", [(side*1.027,-.51,1.12),(side*1.026,1.95,1.12)], .012, steel)
        mirror_base = box("Side mirror door base", (side*.993,-1.313,1.553),
                           (.067,.178,.121), black, .025)
        mirror_base.rotation_euler.x = -.20
        tube("Side mirror arm", [(side*1.012,-1.31,1.55),
             (side*1.10,-1.336,1.55),(side*1.173,-1.38,1.578)], .032, black)
        box("Side mirror housing", (side*1.20,-1.417,1.638), (.218,.155,.199), black, .042)
        box("Painted side mirror cover", (side*1.20,-1.467,1.653),
             (.209,.081,.166), white, .035)
        box("Side mirror glass", (side*1.20,-1.338,1.635),
             (.176,.010,.152), steel, .023)
        box("Headlight surround", (side*.621,-2.625,1.112), (.392,.063,.17), black, .025)
        box("Headlight lens", (side*.621,-2.659,1.119), (.346,.038,.115), steel, .019)
        box("Headlight inner trim", (side*.501,-2.682,1.047),
             (.112,.015,.022), steel, .004)
        for x in (.562,.681):
            bezel = cylinder("Headlight projector bezel", (side*x,-2.680,1.132),
                             .040,.015,black,axis_x=False,vertices=24)
            bezel.rotation_euler.x = pi/2
            optic = cylinder("Headlight projector optic", (side*x,-2.690,1.132),
                             .030,.012,white,axis_x=False,vertices=24)
            optic.rotation_euler.x = pi/2
        box("Daytime running lens", (side*.618,-2.680,1.087), (.307,.012,.021), white, .005)
        box("Fluorescent bumper band", (side*.592,-2.634,.749), (.365,.033,.104), lime, .012)
        box("Lower intake pocket", (side*.577,-2.632,.560), (.421,.052,.171), black, .028)
        for z, width in ((.522,.327),(.559,.359),(.596,.327)):
            box("Lower intake louvre", (side*.577,-2.660,z),
                 (width,.018,.012), intake_trim, .003)
        box("Tail lamp", (side*.879,2.526,1.14), (.137,.116,.372), red, .039)
        for z in (1.084,1.127):
            box("Tail lamp clear band", (side*.879,2.586,z),
                 (.102,.010,.026), white, .004)
        window_seal("Rear door window rubber seal",.858,.512,.076,.025,-.012,
                    lambda u,v,d: (side*.457+u,2.567+d,1.85+v))
        box("Split tailgate window", (side*.457,2.566,1.85), (.829,.033,.480), glass, .071)
        box("Rear bumper reflector", (side*.784,2.632,.53), (.22,.035,.035), red, .010)
    # Passenger-side access step beneath the sliding door.
    step_finish = material("Brushed sliding step alloy", (.33,.36,.38),.62,.46)
    for y in (-.105,.710):
        box("Sliding door step mounting bracket", (.963,y,.416),
            (.235,.124,.082),black,.014)
    box("Sliding door step tray", (1.086,.303,.404),
        (.284,1.072,.061),step_finish,.018)
    box("Sliding door step rubber insert", (1.105,.303,.443),
        (.201,1.003,.024),black,.009)
    for index in range(13):
        box("Sliding door step traction rib",(1.105,-.143+index*.074,.456),
            (.161,.014,.010),black,.003)
    box("Sliding door step outer lip",(1.224,.303,.426),
        (.024,1.006,.047),step_finish,.007)
    box("Satin grille surround", (0,-2.620,.945), (1.02,.056,.335), black, .046)
    for z in [.838,.907,.977,1.046]:
        box("Horizontal grille slat", (0,-2.659,z), (.94,.029,.022), steel, .008)
    for name, y, radius, depth, finish in (
        ("Grille badge seat",-2.681,.081,.027,black),
        ("Grille badge rim",-2.698,.069,.014,steel),
        ("Grille badge insert",-2.708,.053,.012,black),
    ):
        badge = cylinder(name,(0,y,.972),radius,depth,finish,axis_x=False,vertices=32)
        badge.rotation_euler.x = pi/2
    box("Front plate mount", (0,-2.649,.572), (.48,.038,.109), black, .013)
    registration_plate("Front fleet plate", 0, -2.677, .572, .018, -1)
    bonnet_word = panel_word("Bonnet police lettering", "POLIS", (0,-2.1218,1.5435), .23, 0, blue)
    bonnet_word.rotation_euler.x = .27
    box("Rear door centre seam", (0,2.565,1.336), (.020,.034,1.431), black, .006)
    for side in (-1,1):
        for z in (.811,1.519):
            for x,width in ((.857,.086),(.932,.045)):
                box("Rear door hinge leaf",(side*x,2.569,z), (width,.042,.074),white,.009)
                for offset in (-.021,.021):
                    bolt = cylinder("Rear door hinge fastener",(side*x,2.592,z+offset),
                                     .007,.009,steel,axis_x=False,vertices=10)
                    bolt.rotation_euler.x = pi/2
            for offset,depth in ((-.026,.023),(0,.024),(.026,.023)):
                cylinder("Rear door hinge knuckle",(side*.902,2.594,z+offset),
                         .020,depth,steel,axis_x=False,vertices=16)
            cylinder("Rear door hinge pin",(side*.902,2.594,z),.010,.084,black,
                     axis_x=False,vertices=12)
        pivot = (side*.61,2.601,1.657)
        tube("Rear wiper arm", [pivot,(side*.448,2.609,1.745),(side*.379,2.610,1.789)],
             .012,black)
        tube("Rear wiper blade", [(side*.506,2.609,1.754),(side*.255,2.609,1.828)],
             .016,black)
        axle = cylinder("Rear wiper spindle", pivot, .025,.026,black,
                        axis_x=False,vertices=16)
        axle.rotation_euler.x = pi/2
        box("Rear washer nozzle", (side*.53,2.589,2.127),
             (.043,.046,.033), black, .008)
        box("Rear washer jet", (side*.53,2.611,2.120),
             (.015,.009,.009), steel, .002)
    box("Rear door latch recess", (.119,2.587,1.188), (.159,.031,.067), black, .013)
    for x in (.073,.165):
        box("Rear door pull mount", (x,2.611,1.195), (.021,.025,.025), black, .005)
    box("Rear door latch pull", (.119,2.627,1.195), (.109,.017,.024), steel, .006)
    panel_word("Rear door police lettering", "POLIS", (.462,2.5716,1.36), .177, pi, blue)
    for x, finish in ((-.541,blue),(-.193,lime),(.193,blue),(.541,lime)):
        box("Rear door reflective panel", (x,2.582,.926),
             (.337,.017,.155),finish,.004)
    box("Rear fleet plate mount", (-.458,2.578,1.195), (.460,.046,.103), black, .009)
    registration_plate("Rear fleet plate", -.458, 2.605, 1.195, .015, 1)
    for x in (-.60,-.316):
        box("Minibus rear plate lamp housing", (x,2.613,1.26), (.066,.052,.028), black, .005)
        box("Rear plate lamp diffuser", (x,2.623,1.244), (.047,.029,.006), white, .002)
    box("Rear bumper", (0,2.526,.50), (1.84,.22,.151), black, .063)
    box("Rear loading step inset", (0,2.600,.575),
         (1.19,.079,.024), intake_trim, .007)
    for rib in range(-10,11):
        box("Loading step tread", (rib*.054,2.601,.589),
             (.019,.060,.008), black, .002)
    for x in (-.67,-.26,.26,.67):
        socket = cylinder("Rear parking sensor bezel", (x,2.633,.51), .023,.014,black,axis_x=False,vertices=18)
        socket.rotation_euler.x = pi/2
        sensor = cylinder("Rear parking sensor face", (x,2.641,.51), .014,.008,steel,axis_x=False,vertices=18)
        sensor.rotation_euler.x = pi/2
    for y in [-.91,1.83]:
        box("Lightbar mounting rail", (0,y,2.352), (1.51,.22,.088), black, .024)
        for x in [-.54,-.27,0,.27,.54]:
            box("Blue lightbar module", (x,y,2.41), (.267,.213,.076), beacon, .026)


def motorcycle_mirror(side, housing, steel):
    glass = bpy.data.materials.get("Mirror silver glass")
    if glass is None:
        glass = material("Mirror silver glass", (.34, .41, .47), .89, .125)

    # Round each corner while retaining the folded lower edge and swept tip.
    outline = [Vector(point) for point in (
        (-.083, -.018), (-.069, .037), (.031, .051), (.090, .034),
        (.082, -.019), (.030, -.045), (-.049, -.041),
    )]
    rounded = []
    for index, corner in enumerate(outline):
        entry = corner.lerp(outline[index - 1], .23)
        exit_point = corner.lerp(outline[(index + 1) % len(outline)], .23)
        for step in range(5):
            factor = step / 4
            rounded.append(entry.lerp(corner, factor).lerp(corner.lerp(exit_point, factor), factor))

    def shell_rings(sections):
        return [
            [(side * (.441 + point.x * size), depth - .16 * point.x,
              1.351 + point.y * size) for point in rounded]
            for depth, size in sections
        ]

    profile_loft("Mirror pod", shell_rings((
        (-.425, .63), (-.416, .85), (-.401, .96), (-.378, 1),
        (-.358, 1), (-.353, .98), (-.352, .90), (-.358, .88),
    )), housing, None, unwrap=True)
    profile_loft("Rear-facing mirror glass", shell_rings((
        (-.360, .894), (-.356, .896), (-.355, .882),
    )), glass, None, unwrap=True)

    def collar_ring(x, y, z, radius):
        return [(side * (x + radius * cos(tau * index / 16)),
                 y + radius * sin(tau * index / 16), z) for index in range(16)]

    profile_loft("Mirror stalk rubber boot", [
        collar_ring(.238 + offset, -.447, height, radius)
        for height, radius, offset in (
            (1.147, .019, 0), (1.152, .024, 0), (1.163, .024, .001),
            (1.166, .020, .002), (1.177, .020, .003), (1.180, .0165, .005),
            (1.194, .014, .009), (1.198, .012, .012),
        )
    ], housing, None, unwrap=True)

    base = Vector((side * .246, -.447, 1.181))
    end = Vector((side * .397, -.407, 1.335))
    axis = (end - base).normalized()
    across = axis.cross(Vector((0, 1, 0))).normalized()
    up = axis.cross(across)
    profile_loft("Mirror stalk", [
        [point + (across * cos(tau * index / 16) + up * sin(tau * index / 16)) * radius
         for index in range(16)]
        for point, radius in (
            (base, .011), (base.lerp(end, .15), .012),
            (base.lerp(end, .83), .009), (end, .013),
        )
    ], steel, None, unwrap=True)


def panniers(black, white, blue, lime):
    with tempfile.TemporaryDirectory() as work:
        path = Path(work) / "cases.obj"
        result = subprocess.check_output([
            "bob", "eval", "--full", "--scene", "--out", path,
            Path(__file__).with_name("patrol_pannier.bob")
        ], text=True)
        parts = json.loads(result)["parts"]
        assert set(parts) == {"Tub", "Cover"}
        for part in parts.values():
            assert part["watertight"] and part["components"] == 1 and part["volume"] > 0
        bpy.ops.wm.obj_import(filepath=str(path), forward_axis="Y", up_axis="Z")

    for key, name, finish in [("Tub", "Side pannier", black), ("Cover", "Pannier lid", white)]:
        right = bpy.data.objects[key]
        right.name = right.data.name = name
        right.data.materials.append(finish)
        for face in right.data.polygons:
            face.use_smooth = len(face.vertices) == 4
        left = right.copy()
        left.data = right.data.copy()
        for vertex in left.data.vertices:
            vertex.co.x *= -1
        left.data.flip_normals()
        bpy.context.collection.objects.link(left)

    # Thin film on the flat sides. Leave room for both latch bases above it.
    for side in (-1, 1):
        for y, finish in [(.548, blue), (.722, lime)]:
            points = [(side*.4005, y+dy, .842+dz) for dy, dz in [
                (-.072,-.054),(.072,-.054),(.080,-.046),(.080,.046),
                (.072,.054),(-.072,.054),(-.080,.046),(-.080,-.046),
            ]]
            faces = [tuple(range(8))[::side]]
            if finish == blue:
                # Continue the blue band across the rear face.
                points.extend([(side*x, .8695, z) for x, z in
                               [(.232,.806),(.232,.878),(.353,.878),(.353,.806)]])
                faces.append(tuple(range(8, 12))[::side])
            mesh = bpy.data.meshes.new("Pannier reflective panel")
            mesh.from_pydata(points, [], faces)
            mesh.materials.append(finish)
            bpy.context.collection.objects.link(bpy.data.objects.new(mesh.name, mesh))


def motorcycle():
    def box(name, location, dimensions, finish, bevel):
        # Keep a flat strip between bevels even on thin lenses.
        return cube(name, location, dimensions, finish, min(bevel, .40*min(dimensions)),
                    bevel_segments=2 if min(dimensions) < .032 else 3)

    white, blue, lime, glass, black, steel, beacon, red = palette()
    panniers(black, white, blue, lime)
    rotor_steel = material("Satin machined brake steel", (.39,.41,.42), .78,.32)
    groove_finish = material("Tyre tread groove", (.008,.010,.012), .0,.83)
    for y, radius, width in [(-.79,.357,.128),(.77,.325,.159)]:
        tyre_profile = [(-.42,.73),(-.50,.84),(-.46,.92),(-.30,.98),
                        (0,1),(.30,.98),(.46,.92),(.50,.84),(.42,.73)]
        segments = 48
        vertices = [
            (width*lateral,y+radius*radial*cos(tau*i/segments),
             radius+radius*radial*sin(tau*i/segments))
            for lateral,radial in tyre_profile for i in range(segments)
        ]
        faces = [(row*segments+i,row*segments+(i+1)%segments,
                  ((row+1)%len(tyre_profile))*segments+(i+1)%segments,
                  ((row+1)%len(tyre_profile))*segments+i)
                 for row in range(len(tyre_profile)) for i in range(segments)]
        mesh = bpy.data.meshes.new("Rounded motorcycle tyre")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(black)
        for polygon in mesh.polygons:
            polygon.use_smooth = True
        tyre = bpy.data.objects.new("Rounded motorcycle tyre",mesh)
        bpy.context.collection.objects.link(tyre)
        vertices, faces = [], []
        for side in (-1,1):
            for block in range(24):
                start = len(vertices)
                base_angle = tau*(block + .25*side)/24
                for lateral, radial, sweep in ((.05,.9967,0),(.30,.98,.054),(.46,.92,.116)):
                    for edge in (-.013,.013):
                        angle = base_angle + sweep + edge
                        distance = radius*radial+.00188
                        vertices.append((side*width*lateral,y+distance*cos(angle),
                                         radius+distance*sin(angle)))
                for row in (start,start+2):
                    face = (row,row+1,row+3,row+2)
                    faces.append(face if side > 0 else tuple(reversed(face)))
        mesh = bpy.data.meshes.new("Motorcycle tread markings")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(groove_finish)
        tread = bpy.data.objects.new("Motorcycle tread markings",mesh)
        bpy.context.collection.objects.link(tread)
        cylinder("Wheel rim", (0,y,radius), radius*.74, width+.013, steel)
        for side in [-1,1]:
            cylinder("Recessed wheel centre", (side*(width*.52+.01),y,radius), radius*.64, .014, black)
            disc_x = side*(width*.52+.032)
            if y < 0 or side < 0:
                front = y < 0
                disc_radius = radius*.48 if front else .138
                disc = cylinder("Front drilled brake rotor" if front else "Rear drilled brake disc",
                                (disc_x,y,radius),disc_radius,
                                .012 if front else .009,rotor_steel, vertices=64)
                cutters = []
                if front:
                    bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.101, depth=.052,
                                                       location=(disc_x,y,radius))
                    opening = bpy.context.object
                    opening.rotation_euler.y = pi/2
                    cutters.append(opening)
                hole_count = 40 if front else 30
                for hole in range(hole_count):
                    angle = tau*hole/hole_count + (.019 if front else 0)
                    track = ((.138 if hole % 2 else .155) if front else
                             disc_radius*(.84 if hole % 2 else .91))
                    bpy.ops.mesh.primitive_cylinder_add(vertices=10,
                        radius=.0048 if front else .004,depth=.044,
                        location=(disc_x,y+track*cos(angle),radius+track*sin(angle)))
                    cutter = bpy.context.object
                    cutter.rotation_euler.y = pi/2
                    cutters.append(cutter)
                bpy.ops.object.select_all(action="DESELECT")
                for cutter in cutters:
                    cutter.select_set(True)
                cutter = cutters[0]
                bpy.context.view_layer.objects.active = cutter
                bpy.ops.object.join()
                perforations = disc.modifiers.new("Rotor perforations", "BOOLEAN")
                perforations.object = cutter
                perforations.operation = "DIFFERENCE"
                bpy.context.view_layer.objects.active = disc
                bpy.ops.object.modifier_apply(modifier=perforations.name)
                bpy.data.objects.remove(cutter, do_unlink=True)
                # Remove sub-millimeter edges left by the drilled booleans.
                topology = bmesh.new()
                topology.from_mesh(disc.data)
                bmesh.ops.dissolve_degenerate(topology, dist=.00003, edges=list(topology.edges))
                bmesh.ops.triangulate(topology, faces=list(topology.faces), ngon_method="BEAUTY")
                topology.to_mesh(disc.data)
                topology.free()
                # Replace inherited bevel normals on the newly cut friction surfaces.
                mesh = disc.data
                normals = [corner.vector.copy() for corner in mesh.corner_normals]
                for face in mesh.polygons:
                    if abs(face.normal.z) > .95:
                        for corner in face.loop_indices:
                            normals[corner] = (0,0,1 if face.normal.z > 0 else -1)
                mesh.normals_split_custom_set(normals)
                bpy.ops.object.select_all(action="DESELECT")
                disc.select_set(True)
                bpy.ops.object.mode_set(mode="EDIT")
                bpy.ops.mesh.select_all(action="SELECT")
                bpy.ops.uv.smart_project(island_margin=.004)
                bpy.ops.object.mode_set(mode="OBJECT")
                if not front:
                    for bolt in range(5):
                        angle = tau*(bolt+.5)/5
                        bolt_y,bolt_z = y+.080*cos(angle),radius+.080*sin(angle)
                        cylinder("Rear disc mounting shoulder",(disc_x-.005,bolt_y,bolt_z),
                                 .013,.003,black,vertices=20)
                        cylinder("Rear disc retaining bolt",(disc_x-.009,bolt_y,bolt_z),
                                 .008,.008,steel,vertices=6)
            if y < 0:
                # The carrier supports the brake ring at eight floating buttons.
                def carrier_ring(depth, inner=False):
                    return [(disc_x+side*depth, y+r*cos(angle), radius+r*sin(angle))
                            for angle in (tau*i/64 for i in range(64))
                            for r in [.031 if inner else .082+.026*(.5+.5*cos(8*angle-pi))]]

                carrier = profile_loft("Front rotor scalloped carrier",[
                    carrier_ring(.006, True), carrier_ring(.006), carrier_ring(.013),
                    carrier_ring(.013, True), carrier_ring(.006, True)
                ],black,None,close_ends=False,unwrap=True)
                for face in carrier.data.polygons:
                    if abs(face.normal.x) > .99:
                        face.use_smooth = False
                cylinder("Front rotor carrier hub", (disc_x-side*.005,y,radius),
                         .038,.027,black,vertices=32)
                for button in range(8):
                    angle = tau*(button+.5)/8
                    track = radius*.304
                    at_y = y + track*cos(angle)
                    at_z = radius + track*sin(angle)
                    cylinder("Front rotor floating button", (disc_x+side*.014,at_y,at_z),
                             .011,.010,steel,vertices=16)
                    cylinder("Front rotor button recess", (disc_x+side*.019,at_y,at_z),
                             .004,.003,black,vertices=12)
            for i in range(10):
                a = tau*i/10
                x = side*(width*.52+.023)
                tube("Laced spoke", [(x,y+.091*cos(a+.23),radius+.091*sin(a+.23)),
                                    (x,y+radius*.67*cos(a),radius+radius*.67*sin(a))], .009, steel)
    oval("Boxer crankcase", (0,.05,.569), (.247,.264,.198), black, segments=28, rings=14)
    oval("Sculpted fuel tank", (0,-.17,.958), (.278,.394,.211), white)
    for side in (-1,1):
        vertices = []
        for y, low, high in ((-.17,.934,1.017),(-.10,.912,1.033),
                             (-.02,.907,1.042),(.06,.918,1.039),(.12,.941,1.017)):
            for step in range(5):
                z = low + (high-low)*step/4
                x = .278*sqrt(1-((y+.17)/.394)**2-((z-.958)/.211)**2)
                vertices.append((side*(x+.004),y,z))
        faces = [(i,i+5,i+6,i+1) for i in range(19) if i % 5 != 4]
        if side < 0:
            faces = [tuple(reversed(face)) for face in faces]
        mesh = bpy.data.meshes.new("Tank knee grip")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(black)
        grip = bpy.data.objects.new("Tank knee grip",mesh)
        bpy.context.collection.objects.link(grip)
        grip.modifiers.new("Rubber pad thickness",'SOLIDIFY').thickness = .004
    cylinder("Fuel cap gasket", (0,-.17,1.165), .076,.020,black,
             axis_x=False,vertices=32)
    cylinder("Fuel cap ring", (0,-.17,1.177), .070,.012,steel,
             axis_x=False,vertices=32)
    cylinder("Fuel cap lid", (0,-.17,1.184), .054,.012,black,
             axis_x=False,vertices=32)
    box("Fuel cap latch", (0,-.17,1.192), (.047,.021,.011), steel, .004)
    oval("Rider saddle", (0,.34,.961), (.20,.356,.086), black)
    oval("Raised passenger saddle", (0,.63,1.015), (.182,.232,.078), black)
    fork_cast = material("Satin cast fork aluminium",(.39,.42,.44),.57,.37)
    fork_slide = material("Polished fork slider",(.62,.67,.69),.76,.21)
    cylinder("Front wheel axle", (0,-.79,.357), .019,.324,steel,vertices=24)
    for side in (-1,1):
        fork_foot = Vector((side*.150,-.79,.357))
        fork_top = Vector((side*.153,-.53,1.20))
        fork_axis = (fork_top-fork_foot).normalized()
        fork_length = (fork_top-fork_foot).length
        for label, start, end, radius, finish in (
            ("Front fork lower casting", 0.0, .47, .036, fork_cast),
            ("Front fork dust collar", .45, .49, .038, black),
            ("Front fork polished slider", .47, .76, .024, fork_slide),
            ("Front fork upper tube", .73, 1.0, .033, fork_cast),
            ("Front fork clamp ring", .78, .81, .039, steel),
        ):
            center = fork_foot + fork_axis*fork_length*((start+end)*.5)
            piece = cylinder(label,center,radius,fork_length*(end-start),finish,
                             axis_x=False,vertices=24)
            piece.rotation_euler = fork_axis.to_track_quat("Z","Y").to_euler()
        cylinder("Fork axle collar", (side*.156,-.79,.357), .034,.032,black,vertices=24)
        cylinder("Front axle end cap", (side*.177,-.79,.357), .025,.014,steel,vertices=24)
        cylinder("Front axle hex socket", (side*.185,-.79,.357), .010,.005,black,vertices=6)
        tube("Front brake caliper mount", [
            (side*.150,-.766,.425),(side*.142,-.719,.428),(side*.126,-.67,.439),
        ], .018,steel)
        caliper = box("Front brake caliper", (side*.12,-.647,.438),
                       (.060,.080,.105),black,.018)
        caliper.rotation_euler.x = -.35
        for z in (.411,.462):
            cylinder("Caliper anchor bolt", (side*.149,-.653,z), .010,.016,
                     steel,vertices=12)
        tube("Front brake hose", [
            (side*.138,-.624,.470),(side*.145,-.614,.540),
            (side*.15,-.655,.690),(side*.159,-.605,.846),
            (side*.170,-.544,1.012),(side*.203,-.472,1.116),
        ], .007,black)
        box("Brake hose fork clip", (side*.165,-.656,.759),
             (.030,.028,.021),black,.005)
        tube("Rear swingarm", [(side*.12,.75,.32),(side*.19,.28,.52),(side*.18,.08,.54)], .038, steel)
        oval("Cylinder head", (side*.263,.007,.625), (.122,.169,.103), steel, segments=28, rings=14)
        tube("Crash protection bar", [(side*.11,-.23,.46),(side*.33,-.18,.48),
                                     (side*.37,.12,.58),(side*.29,.20,.71)], .020, steel)
        motorcycle_mirror(side, black, steel)
        box("Pannier lid seal", (side*.397,.64,.930), (.012,.358,.010), black, .004)
        for y in (.492,.788):
            box("Pannier latch base", (side*.401,y,.934), (.023,.049,.054), black, .008)
            box("Pannier latch lever", (side*.415,y,.935), (.011,.034,.036), steel, .005)
        tube("Pannier lower cradle", [
            (side*.19,.40,.73),(side*.24,.438,.671),(side*.288,.483,.654),
            (side*.288,.785,.654),(side*.24,.851,.675),(side*.17,.861,.756),
        ], .016, steel)
        tube("Pannier rack brace", [
            (side*.17,.31,.567),(side*.225,.369,.603),(side*.288,.483,.654),
        ], .015, steel)
        for y in (.49,.77):
            box("Pannier cradle pad", (side*.288,y,.673),
                 (.071,.051,.035), black, .007)
            # A formed saddle wraps under the support tube and bolts into the pad carrier.
            saddle = []
            for station in (y-.022,y+.022):
                saddle.append([(side*(.288+x),station,.654+z) for x,z in (
                    (-.027,.023),(-.027,-.008),(-.017,-.022),(.017,-.022),
                    (.027,-.008),(.027,.023),(.014,.023),(.014,-.006),
                    (.006,-.013),(-.006,-.013),(-.014,-.006),(-.014,.023),
                )])
            profile_loft("Pannier cradle saddle",saddle,steel,None,unwrap=True)
            cylinder("Pannier saddle screw",(side*.318,y,.668),
                     .009,.008,steel,True,6)
        box("Warning light fairing bracket", (side*.214,-.623,1.047),
             (.074,.063,.050), black, .009)
        box("Side warning light housing", (side*.225,-.654,1.072),
             (.116,.048,.055), black, .012)
        for cell in (-1,0,1):
            box("Blue warning light optic", (side*.225+cell*.030,-.681,1.072),
                 (.026,.015,.037), beacon, .005)
        oval("Fairing shoulder", (side*.157,-.45,.939), (.155,.293,.154), blue)
        stripe = box("Fairing reflective flash", (side*.316,-.45,.975), (.021,.31,.05), lime, .009)
        stripe.rotation_euler.x = -.14
    box("Rear final drive housing extension", (-.127,.695,.359),
         (.095,.196,.137), steel, .031)
    cylinder("Rear final drive housing", (-.156,.77,.325),
             .094,.050,steel,vertices=32)
    cylinder("Rear final drive service cover", (-.184,.77,.325),
             .065,.014,black,vertices=24)
    rear_caliper = box("Rear brake caliper", (-.135,.680,.419),
                        (.058,.078,.059), black, .014)
    rear_caliper.rotation_euler.x = -.52
    for y, z in ((.656,.410),(.693,.437)):
        cylinder("Rear caliper anchor bolt", (-.166,y,z), .009,.010,steel,vertices=12)
    tube("Rear brake hose", [
        (-.137,.681,.451),(-.143,.644,.468),(-.163,.550,.462),
        (-.185,.43,.490),(-.192,.32,.534),(-.169,.238,.574),
    ], .007, black)
    for angle in (0,tau/3,2*tau/3):
        cylinder("Rear drive cover fastener", (-.194,.77+.045*cos(angle),.325+.045*sin(angle)),
                 .008,.012,steel,vertices=6)
    exhaust = material("Heat-stained header steel", (.32,.26,.18), .68,.43)
    for side in (-1,1):
        tube("Boxer exhaust header", [
            (side*.264,-.122,.561),(side*.262,-.201,.490),(side*.246,-.209,.405),
            (side*.208,-.139,.356),(side*.128,.015,.350),(.132,.222,.356),
        ], .029, exhaust)
    tube("Exhaust link pipe", [
        (.132,.222,.356),(.192,.323,.383),(.256,.384,.427),(.294,.472,.482),
    ], .035, exhaust)
    profile_loft("Right silencer shell", [
        [(.297+width*cos(tau*i/28),y,z+height*sin(tau*i/28)) for i in range(28)]
        for y,z,width,height in ((.42,.471,.049,.051),(.48,.493,.068,.084),
                                 (.884,.571,.069,.089),(.995,.590,.062,.078))
    ], steel, None)
    tube("Silencer hanger", [(.295,.786,.648),(.277,.761,.718),(.242,.718,.746)], .019, black)
    outlet = cylinder("Silencer dark outlet", (.297,1.001,.590), .043,.032,black,
                      axis_x=False,vertices=24)
    outlet.rotation_euler.x = pi/2
    tube("Handlebar", [(-.355,-.50,1.173),(-.17,-.41,1.125),(.17,-.41,1.125),(.355,-.50,1.173)], .022, steel)
    for side in (-1,1):
        tube("Handlebar rubber grip", [(side*.263,-.457,1.149),(side*.358,-.501,1.174)],
             .029, black)
        box("Hand lever pivot housing", (side*.238,-.463,1.157),
             (.043,.048,.045), black, .008)
        lever = "Front brake" if side < 0 else "Clutch"
        tube(lever + " hand lever", [
            (side*.236,-.479,1.158),(side*.271,-.511,1.158),
            (side*.313,-.529,1.166),(side*.35,-.530,1.174),
        ], .009, steel)
        oval(lever + " lever ball end", (side*.35,-.530,1.174),
             (.012,.011,.011), steel, segments=12, rings=6)
        tube("Handguard frame", [
            (side*.238,-.446,1.157),(side*.241,-.522,1.154),
            (side*.302,-.571,1.164),(side*.363,-.565,1.178),
            (side*.385,-.522,1.180),(side*.358,-.501,1.174),
        ], .013, black)
        shield = box("Handguard wind deflector", (side*.307,-.566,1.176),
                      (.139,.029,.064), black, .014)
        shield.rotation_euler.z = -side*.13
    mudguard_rings = []
    for step in range(13):
        angle = (-56 + step*9)*pi/180
        width = .072 + .022*sin(step*pi/12)
        mudguard_rings.append([
            (x,-.79+radius*sin(angle),.357+radius*cos(angle))
            for x,radius in ((-width,.368),(-width,.382),(0,.393),
                             (width,.382),(width,.368),(0,.377))
        ])
    profile_loft("Arched front mudguard", mudguard_rings, white, None)
    for side in (-1,1):
        tube("Front mudguard fork stay", [
            (side*.121,-.685,.680),(side*.109,-.714,.710),(side*.084,-.736,.728),
        ], .012, black)
        cylinder("Front mudguard stay bolt", (side*.123,-.685,.680),
                 .012,.012,steel,vertices=12)
    oval("Headlight nacelle", (0,-.704,1.031), (.188,.16,.12), black)
    beak_sections = [(-1.020,.042,.867,.894),(-.947,.088,.881,.932),
                     (-.829,.139,.891,.964),(-.675,.168,.896,.979)]
    profile_loft("Front fairing beak", [
        [(-width,y,bottom),(-width,y,top-.014),(0,y,top),
         (width,y,top-.014),(width,y,bottom),(0,y,bottom-.014)]
        for y,width,bottom,top in beak_sections
    ], white, None)
    for side in (-1,1):
        vertices = []
        for y,width,_,top in beak_sections:
            for fraction in (.23,.66,.85):
                vertices.append((side*width*fraction,y,top-.014*fraction+.0025))
        faces = [(row*3+band,row*3+band+1,(row+1)*3+band+1,(row+1)*3+band)
                 for row in range(len(beak_sections)-1) for band in range(2)]
        if side < 0:
            faces = [tuple(reversed(face)) for face in faces]
        mesh = bpy.data.meshes.new("Beak reflective film")
        mesh.from_pydata(vertices,[],faces)
        mesh.materials.append(blue)
        mesh.materials.append(lime)
        for polygon in mesh.polygons:
            polygon.material_index = polygon.index % 2
        film = bpy.data.objects.new("Beak reflective film",mesh)
        bpy.context.collection.objects.link(film)
    box("Asymmetric headlamp housing", (0,-.843,1.037), (.251,.073,.112), black, .026)
    for x, width in ((-.049,.125),(.068,.073)):
        box("Headlamp reflector", (x,-.877,1.039), (width,.024,.077), steel, .012)
        box("Headlamp optic", (x,-.891,1.041), (width*.72,.012,.042), white, .008)
    # Keep one optical surface so the tint is applied once from either side.
    clear = material("Touring polycarbonate", (.34,.56,.64), 0,.15)
    clear.node_tree.nodes["Principled BSDF"].inputs["Alpha"].default_value = .24
    clear.surface_render_method = 'BLENDED'
    # Height, half width and crown. The middle stays flat under the lettering.
    courses = [(-.195,.132,.022),(-.165,.167,.035),(-.112,.193,.041),
               (-.018,.212,.048),(.086,.202,.045),(.17,.18,.039),
               (.198,.165,.035),(.208,.148,.029)]
    columns = [-1,-.89,-.77,-.65,-.52,0,.52,.65,.77,.89,1]
    vertices, faces = [], []
    stride = len(columns)
    for row,(height,width,crown) in enumerate(courses):
        for col,u in enumerate(columns):
            bend = max(0, (abs(u)-.65)/.35)**2
            vertices.append((width*u, -.02+crown*bend, height))
            if row and col:
                i = row*stride + col
                faces.append((i-stride-1,i-stride,i,i-1))
    mesh = bpy.data.meshes.new("Touring shield")
    mesh.from_pydata(vertices,[],faces)
    mesh.materials.append(blue)
    mesh.materials.append(clear)
    uv = mesh.uv_layers.new()
    for face in mesh.polygons:
        face.material_index = int(face.index >= 3*(stride-1))
        face.use_smooth = True
        for loop in face.loop_indices:
            x,_,z = vertices[mesh.loops[loop].vertex_index]
            uv.data[loop].uv = (.5+2*x,.5+2*z)
    screen = bpy.data.objects.new("Raked windscreen",mesh)
    bpy.context.collection.objects.link(screen)
    screen.location = (0,-.613,1.285)
    screen.rotation_euler.x = -.37
    screen_rotation = screen.rotation_euler.to_matrix()
    def mount(x, depth, height):
        return screen.location + screen_rotation @ Vector((x,depth,height))
    for side in (-1,1):
        lower = mount(side*.125,-.006,-.137)
        upper = mount(side*.125,-.006,-.054)
        tube("Windscreen support bracket", [(side*.128,-.645,1.103),lower,upper],
             .014,black)
        for height in (-.137,-.054):
            point = mount(side*.125,-.022,height)
            screw = cylinder("Windscreen mounting screw", point,.009,.009,steel,
                             axis_x=False,vertices=16)
            screw.rotation_euler.x = pi/2 + screen.rotation_euler.x
    marking = panel_word("Windscreen POLIS marking", "POLIS", mount(0,-.022,-.078), .078, 0, white)
    marking.rotation_euler.x += screen.rotation_euler.x

    box("Instrument mounting pedestal", (0,-.501,1.158), (.101,.062,.083), black, .013)
    instrument = box("Instrument housing", (0,-.507,1.220), (.222,.054,.121), black, .015)
    instrument.rotation_euler.x = -.35
    screen_rotation = instrument.rotation_euler.to_matrix()
    display = box("Instrument display glass",
                   instrument.location + screen_rotation @ Vector((0,.027,0)),
                   (.194,.009,.094), glass, .011)
    display.rotation_euler.x = instrument.rotation_euler.x
    box("Top case carrier plate", (0,.810,1.009), (.345,.317,.029), steel, .014)
    for side in (-1,1):
        tube("Top case carrier brace", [
            (side*.132,.55,.909),(side*.154,.67,.992),
            (side*.154,.895,.992),(side*.119,.925,.915),
        ], .016, black)
        box("Top case mounting pad", (side*.114,.827,1.028),
             (.074,.182,.026), black, .008)
    box("Rear top case", (0,.806,1.130), (.413,.376,.239), black, .062)
    box("Top case silver lid", (0,.803,1.229), (.376,.338,.064), steel, .029)
    box("Tail light housing", (0,.999,1.095), (.234,.037,.071), black, .014)
    box("Tail light lens", (0,1.021,1.095), (.211,.017,.056), red, .012)
    for cell in range(7):
        box("Tail light lens prism", ((cell-3)*.026,1.031,1.095),
             (.005,.004,.033), red, .0015)
    indicator_core = material("Motorcycle indicator amber", (.68,.23,.038), .16,.33)
    for side in (-1, 1):
        tube("Rear indicator stalk", [(side*.158,.961,1.063),(side*.285,.988,1.049)], .015, black)
        box("Rear indicator housing", (side*.302,.997,1.049), (.090,.046,.039), black, .014)
        box("Rear indicator lens", (side*.306,1.022,1.049), (.073,.012,.027), indicator_core, .009)
        for offset in (-.023,0,.023):
            box("Rear indicator optic", (side*.306+offset,1.029,1.049),
                 (.018,.004,.014), indicator_core, .002)
    box("Motorcycle plate carrier", (0,.992,.925), (.184,.065,.253), black, .014)
    box("Motorcycle registration plate", (0,1.031,.862), (.172,.016,.105), white, .006)
    box("Motorcycle registration country strip", (.073,1.041,.862), (.020,.005,.089), blue, .003)
    panel_word("Motorcycle registration row one", "HTM", (-.010,1.0408,.884), .030, pi, black)
    panel_word("Motorcycle registration row two", "062", (-.010,1.0408,.846), .030, pi, black)
    box("Motorcycle plate lamp housing", (0,1.041,.928), (.091,.060,.036), black, .007)
    box("Motorcycle plate lamp lens", (0,1.047,.909), (.071,.032,.006), white, .002)
    box("Motorcycle rear reflector", (0,1.033,.788), (.107,.017,.024), red, .005)
    flap = box("Rear flexible splash flap", (0,1.043,.717),
                (.169,.021,.156), black, .014)
    flap.rotation_euler.x = .27
    box("Splash flap clamping strip", (0,1.039,.773),
         (.151,.023,.022), black, .004)
    for x in (-.053,.053):
        fastener = cylinder("Splash flap fastener", (x,1.054,.773),
                            .008,.009,steel,axis_x=False,vertices=12)
        fastener.rotation_euler.x = pi/2
    mast_x, mast_y = .227,.949
    tube("Beacon carrier bracket", [(.147,.933,1.009),(.211,.944,1.009),
         (mast_x,mast_y,1.043)], .014, steel)
    cylinder("Rear beacon mast", (mast_x,mast_y,1.265), .017,.431, black, axis_x=False)
    for z in (1.061,1.185):
        box("Beacon mast clamp bracket", (.204,mast_y,z), (.064,.052,.019), black, .006)
        cylinder("Beacon mast clamp collar", (mast_x,mast_y,z), .024,.027,steel,axis_x=False,vertices=20)
    cylinder("Rear beacon base", (mast_x,mast_y,1.478), .047,.025,black,axis_x=False,vertices=24)
    cylinder("Rear blue beacon", (mast_x,mast_y,1.520), .055,.074, beacon, axis_x=False)
    for side in (-1,1):
        tube("Rider footrest frame bracket", [
            (side*.177,.236,.541),(side*.207,.238,.49),(side*.232,.238,.478),
        ], .020, steel)
        box("Rider footrest rail", (side*.280,.238,.478), (.135,.067,.028), steel, .008)
        for offset in (-.039,0,.039):
            box("Rider footrest grip", (side*.280+offset,.238,.496),
                 (.021,.054,.014), black, .003)
    tube("Gear shift lever", [(-.238,.230,.480),(-.248,.124,.458),(-.271,.040,.492)], .013, steel)
    cylinder("Gear shift rubber toe peg", (-.294,.040,.492), .014,.061,black,vertices=18)
    tube("Rear brake pedal arm", [(.238,.227,.480),(.250,.127,.447),(.279,.021,.473)], .015, steel)
    box("Rear brake pedal tread", (.287,.018,.480), (.066,.050,.016), black, .006)
    for y in (.006,.018,.030):
        box("Rear brake pedal grip", (.287,y,.490), (.050,.005,.006), steel, .001)
    tube("Stowed side stand", [(.126,.24,.47),(.20,.36,.404),(.23,.61,.387)], .022, black)
    cylinder("Central stand pivot", (0,.25,.446), .044,.32,steel,vertices=24)
    for side in (-1,1):
        tube("Central stand leg", [
            (side*.121,.25,.446),(side*.172,.32,.334),
            (side*.193,.448,.102),(side*.197,.473,.039),
        ], .026,black)
        box("Central stand foot", (side*.197,.470,.016),
             (.088,.096,.032),black,.009)
        cylinder("Central stand pivot cap", (side*.159,.25,.446), .036,.021,black,vertices=16)
    tube("Central stand cross brace", [(-.189,.433,.138),(.189,.433,.138)], .022,black)
    tube("Central stand pedal arm", [(.174,.35,.30),(.247,.389,.24),(.321,.462,.187)], .020,black)
    box("Central stand pedal tread", (.323,.468,.185),(.099,.060,.025),black,.007)


def build(stem, name, model):
    clear_scene()
    model()
    if model is motorcycle:
        from vehicle_export_faces import map_solid_parts
        # Include tube fittings and lettering in the editable mesh audit.
        bpy.ops.object.select_all(action="SELECT")
        bpy.context.view_layer.objects.active = bpy.context.scene.objects[0]
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
        map_solid_parts([part for part in bpy.context.scene.objects
                         if not part.data.uv_layers or part.name.startswith(("Motorcycle registration row", "Windscreen POLIS"))])
    parts = list(bpy.context.scene.objects)
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    for part in parts:
        part.parent = root
    if model is minibus:
        uv_parts = [part for part in parts if part.type == "MESH" and
                    (not part.data.uv_layers or part.name == "Pressed van body")]
        if uv_parts:
            bpy.ops.object.select_all(action="DESELECT")
            for part in uv_parts:
                part.select_set(True)
            bpy.context.view_layer.objects.active = uv_parts[0]
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(island_margin=.015)
            bpy.ops.object.mode_set(mode="OBJECT")
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / (stem + ".blend")), compress=True)
    export_vehicle(root, stem + ".glb")


if __name__ == "__main__":
    bpy.context.preferences.filepaths.save_version = 0
    build("police_minibus", "Police minibus", minibus)
    build("police_motorcycle", "Police motorcycle", motorcycle)
