"""Model the Airstrim Globetour and Adrio Matrex for the game."""
import math
import bmesh
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
bpy = v.bpy


def rounded_shell(name, stations, finish, root, power):
    sections = []
    for y, width, bottom, roof in stations:
        section = []
        for index in range(32):
            angle = index * math.tau / 32
            c, s = math.cos(angle), math.sin(angle)
            section.append((width * math.copysign(abs(c)**power, c), y,
                            (bottom + roof + (roof - bottom) * math.copysign(abs(s)**power, s)) / 2))
        sections.append(section)
    return v.profile_loft(name, sections, finish, root, unwrap=True)


def unwrap_body(panel):
    for layer in list(panel.data.uv_layers):
        panel.data.uv_layers.remove(layer)
    bpy.ops.object.select_all(action="DESELECT")
    panel.select_set(True)
    bpy.context.view_layer.objects.active = panel
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")


def panoramic_glass(front, power, root, seal, glass):
    def shell_y(x, z):
        previous_y = front[0][0]
        previous_width = 0
        for y, width, floor, roof in front:
            height = abs((2*z-floor-roof)/(roof-floor))
            cross_width = width * max(0, 1-height**(2/power))**(power/2)
            if abs(x) <= cross_width:
                blend = (abs(x)-previous_width) / (cross_width-previous_width)
                return previous_y + (y-previous_y)*blend
            previous_y, previous_width = y, cross_width
        return previous_y

    for start, end in ((-1.144,-.502),(-.492,.492),(.502,1.144)):
        for depth, inset, finish, name in (
            (.011,0,seal,"Panoramic rubber surround"),
            (.025,.025,glass,"Curved panoramic pane"),
        ):
            left, right = start+inset, end-inset
            sections = []
            for index in range(19):
                t = index/18
                x = left+(right-left)*t
                falloff = .093 * (abs(x)/1.15)**2
                corner = .042 * max(0,1-min(t,1-t)*9)**2
                bottom = 1.571+inset+falloff+corner
                top = 2.191-inset+falloff-corner
                heights = [bottom,(bottom+top)*.5,top]
                sections.append([
                    (x,shell_y(x,z)-depth+back,z)
                    for back,levels in ((0,heights),(.017,reversed(heights)))
                    for z in levels
                ])
            v.profile_loft(name,sections,finish,root,unwrap=True)


def aluminium_seams(shell, root):
    seam_finish = v.material("Satin aluminium panel lap",(.36,.405,.42),.72,.38)
    rivet_finish = v.material("Light aluminium rivet heads",(.68,.70,.70),.75,.28)

    def shell_point(y, angle):
        center = Vector((0,y,1.67))
        direction = Vector((math.cos(angle),0,math.sin(angle)))
        hit, point, normal, _ = shell.ray_cast(center + direction*2.5,-direction)
        if not hit:
            raise ValueError(f"Aluminium seam misses the shell at y={y:.3f}, angle={angle:.3f}")
        return point,normal.normalized()

    def add_seam(label, path, spacing):
        sections=[]
        rivet_vertices=[]
        rivet_faces=[]
        last_rivet=None
        for index,(point,normal) in enumerate(path):
            previous=path[max(0,index-1)][0]
            following=path[min(len(path)-1,index+1)][0]
            across=(following-previous).cross(normal).normalized()
            tangent=normal.cross(across)
            sections.append([
                point+across*width+normal*depth
                for width,depth in ((-.012,-.004),(.012,-.004),(.012,.006),(-.012,.006))
            ])
            if last_rivet is not None and (point-last_rivet).length < spacing:
                continue
            last_rivet=point
            start=len(rivet_vertices)
            for radius,depth in ((.013,.003),(.013,.009),(.008,.015)):
                for segment in range(10):
                    angle=segment*math.tau/10
                    radial=across*math.cos(angle)+tangent*math.sin(angle)
                    rivet_vertices.append(point+radial*radius+normal*depth)
            for ring_index in (0,1):
                for segment in range(10):
                    a=start+ring_index*10+segment
                    b=start+ring_index*10+(segment+1)%10
                    rivet_faces.append((a,b,b+10,a+10))
            rivet_faces.extend([
                tuple(start+index for index in reversed(range(10))),
                tuple(start+20+index for index in range(10)),
            ])
        v.profile_loft(label+" seam",sections,seam_finish,root,unwrap=True)
        mesh=bpy.data.meshes.new(label+" rivet heads")
        mesh.from_pydata(rivet_vertices,[],rivet_faces)
        mesh.materials.append(rivet_finish)
        for polygon in mesh.polygons:
            polygon.use_smooth=len(polygon.vertices)==4
        rivets=bpy.data.objects.new(mesh.name,mesh)
        bpy.context.collection.objects.link(rivets)
        rivets.parent=root
        unwrap_body(rivets)

    for name,y in (("Front cap", -3.43),("Rear cap",3.32)):
        path=[shell_point(y,-.50+(math.pi+1.0)*step/136) for step in range(137)]
        add_seam(name,path,.148)
    for side in (-1,1):
        angle=.55 if side>0 else math.pi-.55
        path=[shell_point(-3.397+6.684*step/78,angle) for step in range(79)]
        add_seam("Upper side panel",path,.185)


def build(trailer):
    v.clear_scene()
    name = "Airstrim Globetour 30" if trailer else "Adrio Matrex 670 SL"
    asset = "airstrim_globetour" if trailer else "adrio_matrex"
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    body = v.material("Satin aluminium" if trailer else "Silver living module",
                      (.49, .54, .58), .72 if trailer else .27, .33)
    glass = v.material("Smoke grey glazing", (.026, .067, .092), .28, .17)
    trim = v.material("Graphite trim", (.042, .049, .053), .22, .39)
    red = v.material("Ruby rear lenses", (.51, .016, .027), .13, .22)
    amber = v.material("Amber reflectors", (.74, .26, .035), .12, .31)
    pale = v.material("Cab enamel", (.76, .79, .79), .26, .3)

    def box(label, xyz, size, finish, radius=.02):
        return v.cube(label, xyz, size, finish, min(radius, min(size)*.37), root)

    def pane(label, side, y, z, width, height, x):
        box(label + " gasket", (side*x,y,z), (.046,width,height), trim, .03)
        box(label, (side*(x+.026),y,z), (.024,width-.073,height-.071), glass)

    def side_skin(shell, side, y, z):
        hit, point, _, _ = shell.ray_cast(Vector((side*2,y,z)), Vector((-side,0,0)))
        if not hit:
            raise ValueError(f"Side fitting misses coachbuilt shell at {y:.3f}, {z:.3f}")
        return abs(point.x)

    def fitted_side_panel(shell, side, center, size, radius, depth, finish, label):
        y_center,z_center = center
        width,height = size
        recess,face = depth
        rings = []
        for step in range(25):
            dz = (step/24-.5)*height
            corner = max(0,abs(dz)-(height*.5-radius))
            half = width*.5-radius+math.sqrt(max(0,radius*radius-corner*corner))
            z = z_center+dz
            rings.append([
                (side*(side_skin(shell,side,y,z)+offset),y,z)
                for y,offset in ((y_center-half,recess),(y_center+half,recess),
                                 (y_center+half,face),(y_center-half,face))
            ])
        part = v.profile_loft(label,rings,finish,root,unwrap=True)
        for edge in part.data.edges:
            # Keep the seam sharp while smoothing the curved face.
            a,b = edge.vertices
            edge.use_edge_sharp = a%4 == b%4 or (
                a//4 == b//4 and a//4 in (0,len(rings)-1))

    def garage_hatch(shell, side):
        y_center,z_center = 2.75,1.13
        for label,width,height,radius,recess,face,finish in (
            ("Garage perimeter seal",.89,.73,.079,-.014,.013,trim),
            ("Garage painted panel",.842,.682,.064,.007,.026,body),
        ):
            fitted_side_panel(shell,side,(y_center,z_center),(width,height),radius,
                              (recess,face),finish,label)
        for y in (y_center-.247,y_center+.247):
            z = z_center-.199
            x = side_skin(shell,side,y,z)
            box("Garage paddle surround",(side*(x+.030),y,z),(.024,.107,.067),trim,.009)
            box("Garage latch paddle",(side*(x+.044),y-.009,z),(.010,.060,.038),v.METAL,.003)
            v.cylinder("Garage lock cylinder",(side*(x+.046),y+.033,z),
                       .012,.012,v.METAL,vertices=16,root=root)
        for y in (y_center-.249,y_center+.249):
            z = z_center+.344
            x = side_skin(shell,side,y,z)
            box("Garage hinge leaf",(side*(x+.018),y,z),(.032,.118,.074),trim,.009)
            pin = v.cylinder("Garage hinge barrel",(side*(x+.038),y,z+.005),
                             .016,.115,v.METAL,vertices=16,root=root)
            pin.rotation_euler = (math.pi/2,0,0)

    def wheel(side, y, x):
        pivot = bpy.data.objects.new(("WheelLeft" if side < 0 else "WheelRight") + str(y), None)
        bpy.context.collection.objects.link(pivot)
        pivot.parent = root
        for label, radius, depth, offset, finish in (
            ("Tire",.36,.218,0,v.RUBBER), ("Alloy rim",.243,.032,.107,v.METAL),
            ("Recessed wheel centre",.165,.026,.128,trim), ("Hub",.074,.039,.151,v.METAL),
        ):
            v.cylinder(label, (side*offset,0,0), radius, depth, finish, vertices=40, root=pivot)
        for index in range(6):
            angle = index * math.tau / 6
            spoke = v.cube("Alloy spoke", (side*.141,.134*math.sin(angle),.134*math.cos(angle)),
                           (.032,.034,.149), v.METAL,.009,pivot)
            spoke.rotation_euler.x = -angle
        pivot.location = (side*x,y,.36)

    def wheel_opening(shell, side, y, x):
        bpy.ops.mesh.primitive_cylinder_add(vertices=48, radius=.403, depth=.62,
                                           location=(side*x,y,.36),
                                           rotation=(0,math.pi/2,0))
        cutter = bpy.context.object
        arch = shell.modifiers.new("Wheel clearance", "BOOLEAN")
        arch.operation = "DIFFERENCE"
        arch.object = cutter
        bpy.context.view_layer.objects.active = shell
        bpy.ops.object.modifier_apply(modifier=arch.name)
        bpy.data.objects.remove(cutter, do_unlink=True)

    def tandem_wheel_opening(shell, side):
        axles=(.22,1.13)
        center_z=.36
        cut_radius=.409
        capsule=[]
        for center,start in ((axles[0],90),(axles[1],-90)):
            for step in range(25):
                angle=math.radians(start+step*7.5)
                capsule.append((center+cut_radius*math.cos(angle),
                                center_z+cut_radius*math.sin(angle)))

        def shell_x(y,z):
            hit,point,_,_=shell.ray_cast((side*2,y,z),(-side,0,0))
            if not hit:
                raise ValueError(f"Tandem arch misses shell at {y:.3f}, {z:.3f}")
            return abs(point.x)

        samples=[]
        for center,start,end in ((axles[0],153,90),(axles[1],90,27)):
            for step in range(15):
                angle=math.radians(start+(end-start)*step/14)
                samples.append((center,math.cos(angle),math.sin(angle)))
            if center==axles[0]:
                samples.extend((center+.13*step,0,1) for step in range(1,7))

        trim_rings=[]
        for center,dy,dz in samples:
            ring=[]
            for radius,depth in ((.402,.003),(.406,.020),(.426,.025),
                                 (.447,.015),(.451,-.007),(.412,-.009)):
                y,z=center+radius*dy,center_z+radius*dz
                ring.append((side*(shell_x(y,z)+depth),y,z))
            trim_rings.append(ring)
        v.profile_loft("Tandem wheel arch moulding",trim_rings,trim,root,unwrap=True)
        for index in (3,10,17,24,31):
            center,dy,dz=samples[index]
            y,z=center+.435*dy,center_z+.435*dz
            v.cylinder("Tandem wheel arch fitting",(side*(shell_x(y,z)+.024),y,z),
                       .008,.012,v.METAL,vertices=12,root=root)

        cutter=v.profile_loft("Tandem wheel well cutter",
            [[(side*x,y,z) for y,z in capsule] for x in (.88,1.52)],trim,root)
        modifier=shell.modifiers.new("Continuous tandem wheel well","BOOLEAN")
        modifier.object=cutter
        modifier.material_mode="TRANSFER"
        bpy.context.view_layer.objects.active=shell
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

    if trailer:
        door_y = -2.35
        front = [
            (-4.12,.66,.65,2.50),(-4.10,.81,.62,2.58),(-4.05,.94,.58,2.66),
            (-3.97,1.05,.55,2.73),(-3.85,1.145,.53,2.78),
            (-3.70,1.22,.511,2.817),(-3.52,1.265,.502,2.840),
            (-3.32,1.285,.50,2.849),(-3.10,1.288,.50,2.85),
        ]
        tail = [
            (3.10,1.288,.50,2.85),(3.32,1.285,.502,2.849),
            (3.51,1.264,.51,2.839),(3.69,1.221,.524,2.816),
            (3.84,1.150,.543,2.781),(3.96,1.057,.565,2.732),
            (4.04,.946,.589,2.665),(4.09,.828,.619,2.588),(4.12,.686,.650,2.508),
        ]
        shell = rounded_shell("Curved aluminium shell",front+tail,body,root,.42)
        box("Underfloor frame",(0,0,.49),(1.72,7.15,.22),trim)
        for side in (-1,1):
            v.profile_loft("Tapered A-frame drawbar", [
                [(side*(x+dx),y,.49+dz) for dx,dz in (
                    (-.058,-.068),(.058,-.068),(.069,-.051),(.069,.051),
                    (.058,.068),(-.058,.068),(-.069,.051),(-.069,-.051),
                )] for y,x in ((-5.11,.075),(-4.84,.184),(-3.52,.724))
            ],trim,root,unwrap=True)
        v.profile_loft("Formed coupling head", [
            [(x*width,y,.49+z*height) for x,z in (
                (-.72,-1),(.72,-1),(1,-.60),(1,.54),(.71,1),(-.71,1),(-1,.54),(-1,-.60),
            )] for y,width,height in ((-5.463,.051,.049),(-5.43,.074,.072),
                                     (-5.355,.087,.080),(-5.24,.090,.076),
                                     (-5.06,.104,.065),(-5.01,.102,.056))
        ],v.METAL,root,unwrap=True)
        box("Coupling release seat",(0,-5.24,.565),(.112,.125,.032),trim,.009)
        latch = box("Coupling release lever",(0,-5.243,.609),(.073,.151,.042),v.METAL,.012)
        latch.rotation_euler.x = -.19
        box("Gas bottle shroud",(0,-4.45,.84),(.74,.50,.66),body,.12)
        box("Tongue jack mounting plate",(0,-4.98,.554),(.272,.224,.036),trim,.008)
        for x in (-.09,.09):
            v.cylinder("Jack mounting bolt",(x,-4.98,.579),.014,.018,
                       v.METAL,axis_x=False,vertices=6,root=root)
        for label,z,radius,depth,finish in (
            ("Powered tongue jack sleeve",.757,.052,.408,trim),
            ("Telescoping jack post",.3035,.035,.523,v.METAL),
            ("Jack swivel foot",.048,.088,.052,trim),
            ("Jack ground plate",.021,.102,.042,v.METAL),
        ):
            v.cylinder(label,(0,-4.99,z),radius,depth,finish,axis_x=False,vertices=24,root=root)
        box("Jack switch housing",(0,-4.99,1.005),(.17,.18,.13),trim,.025)
        box("Jack control switch",(0,-5.082,1.02),(.066,.017,.041),v.RUBBER,.007)
        for side in (-1,1):
            tandem_wheel_opening(shell,side)
            for y in (.22,1.13):
                wheel(side,y,1.18)
            for y, width in ((-2.95,.59),(-1.96,.97),(.43,.91),(2.58,1.12)):
                if side < 0 or y > 0:
                    pane("Saloon window",side,y,1.87,width,.58,1.278)
            belt_sections = ((-3.31,door_y-.356),(door_y+.356,3.21)) if side > 0 else ((-3.31,3.21),)
            for start,end in belt_sections:
                box("Belt moulding",(side*1.286,(start+end)*.5,1.01),
                    (.043,end-start,.053),trim)
            for y in (-3.09,3.04):
                box("Amber side reflector",(side*1.28,y,1.09),(.037,.112,.057),amber)
        # The roadside service fittings sit above the belt behind the tandem axle.
        service_z = 1.24
        power_y, water_y, shower_y = 1.77, 2.04, 2.43
        power_x = side_skin(shell, -1, power_y, service_z)
        box("Service power gasket", (-power_x, power_y, service_z), (.025,.133,.140), v.RUBBER,.017)
        box("Service power inlet cover", (-power_x-.023, power_y, service_z),
            (.031,.110,.116), trim,.014)
        box("Service power release tab", (-power_x-.036, power_y, service_z-.044),
            (.013,.050,.016), v.RUBBER,.004)
        power_hinge = v.cylinder("Service power hinge", (-power_x-.016,power_y,service_z+.058),
                                .011,.084,trim,axis_x=False,vertices=24,root=root)
        power_hinge.rotation_euler.x = math.pi/2
        water_x = side_skin(shell, -1, water_y, service_z)
        for label, offset, radius, depth, finish in (
            ("Water gasket", .004, .064, .018, v.RUBBER),
            ("Water mounting flange", .016, .058, .017, v.METAL),
            ("Water protective cap", .029, .040, .028, trim),
        ):
            v.cylinder("Service " + label, (-water_x-offset,water_y,service_z),
                       radius,depth,finish,vertices=32,root=root)
        box("Service water cap grip", (-water_x-.046,water_y,service_z),
            (.013,.056,.014), v.RUBBER,.005)
        shower_x = side_skin(shell, -1, shower_y, service_z)
        box("Service shower seal", (-shower_x, shower_y, service_z), (.027,.346,.185), v.RUBBER,.018)
        box("Service shower frame", (-shower_x-.014, shower_y, service_z), (.020,.330,.170), v.METAL,.014)
        box("Service shower shutline", (-shower_x-.026, shower_y, service_z), (.013,.302,.145), trim,.012)
        box("Service shower door", (-shower_x-.033, shower_y, service_z), (.013,.292,.135), body,.011)
        box("Service shower pull", (-shower_x-.043, shower_y, service_z+.035),
            (.014,.046,.017), trim,.004)
        for hinge_y in (shower_y-.091, shower_y+.091):
            hinge = v.cylinder("Service shower hinge", (-shower_x-.026,hinge_y,service_z-.073),
                               .009,.058,v.METAL,axis_x=False,vertices=24,root=root)
            hinge.rotation_euler.x = math.pi/2
        unwrap_body(shell)
        aluminium_seams(shell, root)
        panoramic_glass(front,.42,root,trim,glass)
        awning_aluminum = v.material("Satin awning aluminum",(.41,.44,.47),.59,.37)
        awning_front, awning_rear = -3.075, 1.94
        v.profile_loft("Awning extruded travel case", [
            [(1.153+dx*scale,y,2.593+dz*scale) for dx,dz in (
                (-.080,-.034),(-.057,-.064),(.060,-.064),(.108,-.046),
                (.128,-.012),(.124,.032),(.098,.057),(.046,.070),(-.065,.047),
            )]
            for y,scale in ((awning_front,.71),(awning_front+.045,1),
                            (awning_rear-.045,1),(awning_rear,.71))
        ],awning_aluminum,root,unwrap=True)
        box("Awning case lid seal",(1.278,(awning_front+awning_rear)*.5,2.607),
            (.010,awning_rear-awning_front-.091,.011),v.RUBBER,.003)
        for y in (awning_front,awning_rear):
            arm_stations = [(1.287,1.174),(1.304,1.226),(1.304,1.845),
                            (1.292,2.177),(1.253,2.435),(1.231,2.555)]
            v.profile_loft("Awning folded support channel", [
                [(x+dx,y+dy,z) for dx,dy in (
                    (-.019,-.026),(.018,-.026),(.030,-.016),(.030,.016),
                    (.018,.026),(-.019,.026),
                )] for x,z in arm_stations
            ],awning_aluminum,root,unwrap=True)
            box("Awning upper swivel housing",(1.231,y,2.557),(.091,.080,.077),trim,.015)
            box("Awning lower mounting shoe",(1.278,y,1.187),(.093,.082,.100),trim,.015)
            for x,z in ((1.327,1.166),(1.327,1.205),(1.279,2.556)):
                v.cylinder("Awning pivot or mounting fastener",(x,y,z),.008,.011,
                           v.METAL,vertices=12,root=root)
        rear = 4.12
        rear_badge_y = rear + .0016
        roof = 2.85
        side_x = 1.28
    else:
        shell = rounded_shell("Coachbuilt living shell", [
            (-1.88,.81,.77,2.31),(-1.85,.89,.73,2.38),(-1.74,.96,.70,2.51),
            (-1.56,1.034,.67,2.655),(-1.34,1.083,.65,2.765),(-1.10,1.121,.64,2.850),
            (-.85,1.140,.63,2.886),(-.58,1.149,.62,2.902),(-.36,1.149,.62,2.905),
            (3.40,1.149,.62,2.905),(3.54,1.143,.63,2.90),(3.65,1.128,.637,2.886),
            (3.71,1.102,.649,2.866),(3.74,1.073,.672,2.840)],
            body,root,.28)
        cab = v.mesh_from_rings("Pressed cab and bonnet", [
            (-3.74,.84,.53,.98,1.10),(-3.71,.89,.50,1.009,1.153),
            (-3.65,.95,.49,1.057,1.211),(-3.57,.988,.49,1.116,1.262),
            (-3.46,1.009,.50,1.191,1.319),(-3.28,1.020,.50,1.253,1.357),
            (-2.96,1.022,.51,1.30,1.39),(-2.28,1.025,.56,2.10,2.24),
            (-1.91,1.025,.56,2.13,2.264),(-1.30,1.025,.56,2.13,2.25)],
            pale,root,bevel=0)
        # Match the two adjacent cab stations instead of laying a flat pane across them.
        def windscreen_height(x,y):
            blend = (y+2.96)/.68
            width = 1.022+.003*blend
            crown = 1.39+.85*blend
            shoulder = 1.30+.80*blend
            fraction = abs(x)/width
            if fraction < .72:
                return crown+.035*(1-fraction/.72)
            return crown+(shoulder-crown)*(fraction-.72)/.21

        lining = v.material("Matrex cabin charcoal moulding", (.055,.064,.071), .07,.58)
        cloth = v.material("Matrex seat textile", (.15,.169,.177), 0,.88)
        cab_glass = v.material("Matrex clear cab safety glass", (.12,.21,.23), .08,.18)
        cab_glass.surface_render_method = 'BLENDED'
        shader = next(node for node in cab_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
        shader.inputs["Alpha"].default_value = .16

        def cabin_cut(panel, cutter):
            bpy.context.view_layer.objects.active = panel
            opening = panel.modifiers.new("Matrex cab opening", "BOOLEAN")
            opening.operation = 'DIFFERENCE'
            opening.solver = 'EXACT'
            opening.material_mode = 'TRANSFER'
            opening.object = cutter
            bpy.ops.object.modifier_apply(modifier=opening.name)

        hollow = v.mesh_from_rings("Cabin volume tool", [
            (-2.91,.833,.607,1.31,1.38),(-2.60,.939,.622,1.64,1.78),
            (-2.28,.946,.650,2.025,2.165),(-1.89,.946,.650,2.06,2.183),
            (-1.43,.910,.653,2.045,2.163),
        ],lining,root,bevel=0)
        cabin_cut(cab,hollow)
        bpy.data.objects.remove(hollow,do_unlink=True)

        aperture = box("Windscreen aperture tool",(0,-2.600,1.98),
                       (1.623,.526,1.24),lining,.011)
        cabin_cut(cab,aperture)
        for label, half_width, first_y, last_y, lift, finish in (
            ("Windscreen rubber seal",.853,-2.899,-2.313,.014,trim),
            ("Wraparound cab windscreen",.828,-2.881,-2.329,.027,cab_glass),
        ):
            rings = [
                [(x,y,windscreen_height(x,y)+lift+thickness)
                 for y,thickness in ((first_y,-.007),(last_y,-.007),(last_y,0),(first_y,0))]
                for x in (-half_width,-.740,-.49,0,.49,.740,half_width)
            ]
            glazing = v.profile_loft(label,rings,finish,root,unwrap=True)
            if finish == trim:
                cabin_cut(glazing,aperture)
        bpy.data.objects.remove(aperture,do_unlink=True)

        box("Matrex cab floor",(0,-2.24,.655),(1.72,1.18,.047),lining,.012)
        box("Matrex dashboard moulding",(0,-2.807,1.384),(1.75,.170,.149),lining,.041)
        box("Matrex aluminium dashboard band",(0,-2.720,1.394),(1.62,.023,.023),v.METAL,.006)
        box("Matrex instrument binnacle",(.48,-2.794,1.482),(.401,.124,.087),lining,.028)
        box("Matrex instrument face",(.48,-2.729,1.481),(.348,.011,.062),trim,.009)
        for x in (-.48,.48):
            box("Matrex seat pedestal",(x,-2.275,.842),(.33,.352,.324),lining,.028)
            box("Matrex seat cushion",(x,-2.278,.984),(.466,.463,.103),cloth,.049)
            back = box("Matrex seat backrest",(x,-2.115,1.29),(.469,.124,.524),cloth,.054)
            back.rotation_euler.x = -.105
            box("Matrex seat head restraint",(x,-2.072,1.626),(.266,.128,.145),cloth,.035)
        box("Matrex instrument centre stack",(0,-2.720,1.343),(.262,.107,.194),lining,.023)
        box("Matrex centre display",(0,-2.660,1.382),(.202,.012,.082),trim,.010)
        wheel_center = Vector((.48,-2.570,1.386))
        wheel_tilt = math.radians(-49)
        bpy.ops.mesh.primitive_torus_add(location=wheel_center,rotation=(wheel_tilt,0,0),
                                        major_radius=.174,minor_radius=.017,
                                        major_segments=48,minor_segments=12)
        rim = bpy.context.object
        rim.name = "Matrex steering rim"
        rim.parent = root
        rim.data.materials.append(v.RUBBER)
        for face in rim.data.polygons:
            face.use_smooth = True
        hub = box("Matrex steering hub",wheel_center,(.127,.074,.112),lining,.026)
        hub.rotation_euler.x = wheel_tilt
        for sign in (-1,1):
            box("Matrex steering spoke",(wheel_center.x+sign*.104,wheel_center.y,wheel_center.z),
                (.142,.025,.039),lining,.008).rotation_euler.x = wheel_tilt
        box("Matrex lower steering spoke",(.48,-2.497,1.302),
            (.045,.142,.037),lining,.008).rotation_euler.x = wheel_tilt

        for pivot_x, start_x, end_x, start_y, end_y in (
            (-.654,-.741,-.055,-2.840,-2.777),
            (.079,.002,.720,-2.845,-2.735),
        ):
            blade_sections = []
            for t in (0,.055,.20,.50,.80,.945,1):
                x = start_x+(end_x-start_x)*t
                y = start_y+(end_y-start_y)*t
                z = windscreen_height(x,y)+.029
                lift = .016+.010*math.sin(math.pi*t)
                blade_sections.append([(x,y+dy,z+dz) for dy,dz in (
                    (-.006,.002),(.006,.002),(.009,lift*.75),(.004,lift),
                    (-.005,lift),(-.009,lift*.75),
                )])
            v.profile_loft("Cab windscreen wiper blade",blade_sections,v.RUBBER,root,unwrap=True)
            pivot_y = -2.934
            boss_z = windscreen_height(pivot_x,pivot_y)+.015
            v.cylinder("Wiper spindle collar",(pivot_x,pivot_y,boss_z),
                       .023,.024,trim,axis_x=False,vertices=24,root=root)
            v.cylinder("Wiper spindle cap",(pivot_x,pivot_y,boss_z+.016),
                       .012,.013,trim,axis_x=False,vertices=16,root=root)
            mid_x = (start_x+end_x)*.5
            mid_y = (start_y+end_y)*.5
            mid_z = windscreen_height(mid_x,mid_y)+.059
            v.profile_loft("Cab windscreen wiper arm", [
                [(x+dx,y+dy,z+dz) for dx,dy,dz in (
                    (0,-width,-.008),(0,width,-.008),(0,width,.006),(0,-width,.006),
                )]
                for x,y,z,width in ((pivot_x-.008,pivot_y,boss_z+.023,.017),
                                    (pivot_x+.043,-2.897,boss_z+.033,.014),
                                    (mid_x-.080,mid_y-.042,mid_z-.035,.008),
                                    (mid_x,mid_y,mid_z,.009))
            ],trim,root,unwrap=True)
            box("Wiper blade arm clip",(mid_x,mid_y,mid_z-.007),(.034,.024,.021),trim,.005)
        box("Radiator grille",(0,-3.742,.87),(1.28,.085,.38),trim,.025)
        for z in (.77,.84,.91,.98):
            box("Grille slat",(0,-3.79,z),(1.16,.025,.023),v.METAL)
        bumper_sections = []
        for x, y, height, depth in (
            (-1.003,-3.444,.116,.103),(-.958,-3.550,.173,.154),
            (-.842,-3.659,.206,.187),(-.640,-3.713,.220,.167),
            (0,-3.720,.220,.172),(.640,-3.713,.220,.167),
            (.842,-3.659,.206,.187),(.958,-3.550,.173,.154),(1.003,-3.444,.116,.103),
        ):
            bumper_sections.append([
                (x,y+depth*.46,.544-height*.5),(x,y-depth*.27,.544-height*.5),
                (x,y-depth*.50,.544-height*.28),(x,y-depth*.50,.544+height*.27),
                (x,y-depth*.27,.544+height*.5),(x,y+depth*.46,.544+height*.5),
            ])
        v.profile_loft("Wraparound lower bumper",bumper_sections,trim,root,unwrap=True)
        def cab_door_details(side):
            # Follow the cab pressing down to the sill behind the front wheel arch.
            stations = [(-2.328,1.523),(-2.326,1.294),(-2.299,1.087),
                        (-2.223,.922),(-2.112,.802),(-2.030,.701),
                        (-1.995,.684),(-1.800,.684),(-1.767,.705),
                        (-1.759,.739),(-1.759,1.187),(-1.759,1.523)]
            sections = []
            for index, (y,z) in enumerate(stations):
                before = Vector(stations[max(0,index-1)])
                after = Vector(stations[min(len(stations)-1,index+1)])
                tangent = (after-before).normalized()
                ring = []
                for lateral, thickness in ((-.0034,-.002),(.0034,-.002),
                                           (.0034,.003),(-.0034,.003)):
                    sy = y-tangent.y*lateral
                    sz = z+tangent.x*lateral
                    ring.append((side*(side_skin(cab,side,sy,sz)+thickness),sy,sz))
                sections.append(ring)
            v.profile_loft("Cab door lower shutline",sections,trim,root,unwrap=True)

            y,z = -1.900,1.419
            skin = side_skin(cab,side,y,z)
            box("Cab handle perimeter gasket",(side*(skin+.006),y,z),(.016,.194,.083),v.RUBBER,.014)
            box("Cab handle moulded pocket",(side*(skin+.014),y,z),(.019,.181,.071),trim,.014)
            for offset in (-.060,.047):
                box("Cab handle end pivot",(side*(skin+.027),y+offset,z),(.029,.032,.039),trim,.009)
            box("Cab handle pull",(side*(skin+.042),y-.012,z+.003),(.019,.149,.032),trim,.009)
            if side > 0:
                v.cylinder("Cab driver lock cylinder",(side*(skin+.027),y+.070,z-.012),
                           .010,.010,v.METAL,vertices=24,root=root)
                box("Cab driver key slot",(side*(skin+.033),y+.070,z-.012),
                    (.005,.011,.002),v.BLACK,.0008)

        mirror_glass = v.material("Silver mirror glass", (.50, .58, .63), .50, .20)
        for side in (-1,1):
            housing = box("Headlamp housing",(side*.772,-3.611,1.099),(.341,.183,.156),trim,.052)
            housing.rotation_euler.z = side*.34
            lens = box("Swept headlamp lens",(side*.785,-3.700,1.116),(.295,.046,.112),v.HEADLAMP,.032)
            lens.rotation_euler.z = side*.34
            side_aperture = box("Side glazing aperture tool",(side*1.009,-1.99,1.76),
                                (.36,.599,.401),lining,.018)
            cabin_cut(cab,side_aperture)
            bpy.data.objects.remove(side_aperture,do_unlink=True)
            seal = box("Cab door glass gasket",(side*1.015,-1.99,1.76),
                       (.046,.68,.48),trim,.025)
            seal_aperture = box("Side gasket aperture tool",(side*1.015,-1.99,1.76),
                                (.12,.587,.389),lining,.016)
            cabin_cut(seal,seal_aperture)
            bpy.data.objects.remove(seal_aperture,do_unlink=True)
            box("Cab door glass",(side*1.037,-1.99,1.76),(.010,.617,.419),cab_glass,.018)
            cab_door_details(side)
            box("Cab mirror door mount",(side*1.022,-2.395,1.714),
                (.085,.142,.197),trim,.026)
            for z in (1.665,1.751):
                box("Cab mirror support arm",(side*1.133,-2.395,z),
                    (.247,.073,.060),trim,.019)
            profile = ((-.088,-.169),(.063,-.168),(.107,-.125),
                       (.113,.112),(.071,.180),(-.066,.181),(-.107,.120),(-.107,-.116))
            v.profile_loft("Cab mirror aerodynamic housing", [
                [(side*(1.25+x*scale),y,1.751+z*scale)
                 for x,z in (profile if side == 1 else reversed(profile))]
                for y,scale in ((-2.502,.64),(-2.482,.86),(-2.431,1.0),(-2.306,1.0))
            ],trim,root,unwrap=True)
            for label, z, width, height in (
                ("main",1.809,.166,.180),("wide angle",1.659,.159,.079),
            ):
                box("Cab mirror "+label+" gasket",(side*1.25,-2.304,z),
                    (width+.017,.018,height+.018),trim,.012)
                box("Cab mirror "+label+" glass",(side*1.25,-2.293,z),
                    (width,.011,height),mirror_glass,.015)
            for y in (-2.47,1.565):
                wheel_opening(cab if y < 0 else shell,side,y,1.03)
                wheel(side,y,1.03)
            for y,width in ((-.62,.78),(1.12,.94),(2.78,.99)):
                pane("Living area window",side,y,2.10,width,.51,1.128)
            garage_hatch(shell,side)
        # Boolean intersections at the glazing edges can leave microscopic edges.
        clean = bmesh.new()
        clean.from_mesh(cab.data)
        bmesh.ops.dissolve_degenerate(clean,edges=list(clean.edges),dist=.0001)
        bmesh.ops.triangulate(clean,faces=list(clean.faces))
        clean.to_mesh(cab.data)
        clean.free()
        for panel in (shell,cab):
            unwrap_body(panel)
        awning_finish = v.material("Anodized awning aluminum",(.35,.38,.40),.44,.43)
        cassette_profile = ((.997,-.061),(1.112,-.065),(1.155,-.049),
                            (1.176,-.020),(1.176,.022),(1.151,.053),(1.106,.061),(.997,.061))
        cassette = v.profile_loft("Coach awning cassette", [
            [(1.072+(x-1.072)*scale,y,2.69+z*scale) for x,z in cassette_profile]
            for y,scale in ((-.827,.78),(-.794,1),(-.756,1),(2.590,1),(2.63,1),(2.667,.78))
        ],awning_finish,root,unwrap=True)
        cassette.data.materials.append(trim)
        for face in cassette.data.polygons:
            if face.index < 16 or face.index >= 24:
                face.material_index = 1
        box("Awning lid closing seam",(1.176,.917,2.676),(.011,3.34,.011),trim,.003)
        door_y = .11
        rear = 3.74
        rear_badge_y = rear + .0016
        roof = 2.905

    if trailer:
        door_aluminum = v.material("Satin entry door aluminum",(.58,.62,.65),.74,.34)
        for label,z,size,radius,depth,finish in (
            ("Entry perimeter seal",1.46,(.702,1.70),.111,(-.013,.018),trim),
            ("Curved aluminium entry door",1.46,(.658,1.653),.093,(.009,.041),door_aluminum),
            ("Entry window gasket",1.93,(.412,.482),.061,(.033,.052),trim),
            ("Entry window glass",1.93,(.371,.438),.052,(.046,.063),glass),
        ):
            fitted_side_panel(shell,1,(door_y,z),size,radius,depth,finish,label)
        for z in (.90,1.94):
            y = door_y-.326
            x = side_skin(shell,1,y,z)
            box("Entry hinge mounting leaf",(x+.023,y,z),(.040,.096,.073),door_aluminum,.013)
            v.cylinder("Entry hinge pivot",(x+.048,y-.020,z),.015,.078,
                       v.METAL,axis_x=False,vertices=20,root=root)
        y,z = door_y+.212,1.45
        x = side_skin(shell,1,y,z)
        box("Entry handle flange",(x+.041,y,z),(.023,.126,.075),trim,.013)
        box("Entry latch paddle",(x+.058,y-.015,z),(.019,.069,.043),door_aluminum,.008)
        v.cylinder("Entry lock cylinder",(x+.058,y+.039,z),.012,.015,
                   v.METAL,vertices=20,root=root)
        box("Folding entry step",(side_x+.033,door_y,.45),(.33,.64,.079),trim)
    else:
        for label,z,size,radius,depth,finish in (
            ("Entry perimeter gasket",1.51,(.696,1.65),.075,(-.016,.016),trim),
            ("Coach entry door",1.51,(.643,1.60),.064,(.007,.036),body),
            ("Entry glass surround",1.981,(.447,.495),.055,(.027,.049),trim),
            ("Entry smoke glass",1.981,(.403,.446),.045,(.041,.062),glass),
        ):
            fitted_side_panel(shell,1,(door_y,z),size,radius,depth,finish,label)
        lamp_z = 2.469
        lamp_x = side_skin(shell,1,door_y,lamp_z)
        box("Entry light mounting seal",(lamp_x+.008,door_y,lamp_z),(.026,.334,.083),trim,.015)
        box("Entry light housing",(lamp_x+.027,door_y,lamp_z),(.052,.316,.072),awning_finish,.014)
        diffuser = v.material("Entrance diffuser",(.85,.89,.86),.14,.28)
        box("Entry light opal lens",(lamp_x+.051,door_y,lamp_z-.009),(.020,.272,.043),diffuser,.008)
        y,z = door_y+.212,1.368
        x = side_skin(shell,1,y,z)
        box("Entry handle pocket",(x+.038,y,z),(.026,.135,.077),trim,.010)
        for offset in (-.039,.039):
            box("Entry handle mounting boss",(x+.060,y+offset,z),(.025,.022,.031),trim,.004)
        box("Entry handle grip",(x+.076,y,z),(.023,.101,.027),v.METAL,.006)
        v.cylinder("Entry lock cylinder",(x+.061,y+.050,z-.016),.010,.018,
                   v.METAL,vertices=16,root=root)
        for z in (.90,1.79,2.18):
            y = door_y-.324
            x = side_skin(shell,1,y,z)
            box("Entry hinge leaf",(x+.027,y,z),(.030,.068,.076),trim,.008)
            v.cylinder("Entry hinge barrel",(x+.048,y-.014,z),.014,.068,
                       v.METAL,axis_x=False,vertices=16,root=root)
        x = side_skin(shell,1,door_y,.735)
        box("Entry threshold",(x+.021,door_y,.722),(.106,.601,.039),v.METAL,.009)
        box("Entry step mounting tray",(.943,door_y,.548),(.38,.624,.086),trim,.019)
        for y in (door_y-.237,door_y+.237):
            box("Entry step slider",(.995,y,.506),(.416,.060,.048),trim,.009)
        box("Entry step tread",(1.093,door_y,.474),(.269,.552,.047),v.METAL,.012)
        for x in (1.031,1.079,1.127,1.175):
            box("Entry step grip strip",(x,door_y,.499),(.015,.495,.010),trim,.003)
    if trailer:
        for side in (-1,1):
            box("Rear lamp surround",(side*.79,rear,.98),(.36,.10,.138),trim)
            box("Red LED tail light",(side*.79,rear+.061,.98),(.315,.045,.086),red)
        box("Rear bumper",(0,rear+.013,.60),(1.83,.21,.165),trim,.036)
        box("Plate recess",(0,rear+.079,.82),(.492,.036,.148),trim)
    else:
        box("Rear bumper centre",(0,rear+.016,.645),(1.24,.222,.223),body,.042)
        for side in (-1,1):
            wing = []
            for x,y,z,height,depth in (
                (.632,3.763,.645,.224,.220),(.78,3.754,.659,.233,.226),
                (.947,3.715,.685,.225,.199),(1.066,3.648,.709,.195,.162),
                (1.139,3.542,.724,.139,.142),
            ):
                wing.append([(side*x,y+dy*depth,z+dz*height) for dy,dz in (
                    (-.50,-.40),(.18,-.50),(.46,-.32),(.50,.28),(.22,.50),(-.50,.43)
                )])
            v.profile_loft("Rear bumper corner",wing,body,root,unwrap=True)
            housing = box("Rear LED housing",(side*.815,3.742,.978),(.48,.111,.156),trim,.044)
            housing.rotation_euler.z = -side*.13
            lens = box("Rear red outer lens",(side*.839,3.801,.993),(.347,.035,.083),red,.018)
            lens.rotation_euler.z = -side*.13
            lens = box("Rear clear inboard lens",(side*.625,3.827,.984),(.072,.028,.075),v.HEADLAMP,.014)
            lens.rotation_euler.z = -side*.13
            box("Rear bumper reflector",(side*.79,3.853,.673),(.139,.031,.034),red,.010)
        box("Rear registration mount",(0,rear+.113,.647),(.538,.043,.144),trim,.016)
        box("Rear registration insert",(0,rear+.139,.645),(.456,.015,.096),pale,.008)
        box("Rear high brake lamp surround",(0,rear+.002,2.658),(.364,.055,.064),trim,.014)
        box("Rear high brake lamp",(0,rear+.035,2.658),(.302,.021,.036),red,.009)
        box("Rear camera housing",(0,rear+.006,2.552),(.096,.064,.065),trim,.014)
        camera_lens = v.cylinder("Rear camera lens",(0,rear+.04,2.551),.018,.017,
                                 glass,axis_x=False,vertices=20,root=root)
        camera_lens.rotation_euler.x = math.pi/2
    box("Roof vent fairing",(0,1.08,roof+.05),(.58,.68,.14),pale,.04)
    box("Roof air unit",(0,-.8,roof+.068),(.76,.98,.176),pale,.055)
    if trailer:
        box("Solar panel",(0,2.17,roof+.035),(.85,.96,.073),trim)
        for index in range(1,6):
            box("Solar cell division",(0,1.69+index*.16,roof+.073),(.79,.008,.006),v.METAL)
    else:
        panel_frame = v.material("Anodized solar frame",(.33,.37,.40),.61,.35)
        cell_glass = v.material("Blue black photovoltaic glazing",(.020,.044,.083),.29,.21)
        box("Solar panel backing",(0,2.17,roof+.048),(.835,.951,.038),trim,.007)
        for side in (-1,1):
            x = side*.414
            box("Solar side extrusion",(x,2.17,roof+.069),(.027,.978,.029),panel_frame,.004)
            y = 2.17+side*.474
            box("Solar end extrusion",(0,y,roof+.068),(.799,.028,.027),panel_frame,.004)
            for corner in (-1,1):
                box("Solar roof mounting shoe",(corner*.391,2.17+side*.418,roof+.021),
                    (.128,.134,.052),pale,.014)
        for row in range(6):
            for column in range(4):
                x = (column-1.5)*.198
                y = 2.17+(row-2.5)*.146
                box("Solar glazed cell",(x,y,roof+.070),(.190,.138,.011),cell_glass,.002)
    bpy.ops.object.text_add(location=(0,rear_badge_y,2.25),rotation=(math.pi/2,0,math.pi))
    badge = bpy.context.object
    badge.name = "Fictional model badge"
    badge.data.body = name
    badge.data.align_x = "CENTER"
    badge.data.size = .115
    badge.data.materials.append(trim)
    badge.parent = root

    bpy.ops.object.convert(target="MESH")
    badge = bpy.context.object
    for layer in list(badge.data.uv_layers):
        badge.data.uv_layers.remove(layer)
    uv = badge.data.uv_layers.new(name="Badge UV")
    for loop in badge.data.loops:
        point = badge.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = (.50 + point.x/1.5, .15 + point.y/.20)

    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender" / f"{asset}.blend"))
    v.export_vehicle(root, f"{asset}.glb")


if __name__ == "__main__":
    build(True)
    build(False)
