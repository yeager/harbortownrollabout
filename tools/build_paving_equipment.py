"""Build the paver and the two rollers used by the paving crew."""
import math
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v

AMBER = v.material("Construction ochre", (.94, .43, .028), .34, .21)
TEAL = v.material("Petrol blue enamel", (.018, .34, .32), .33, .24)
STEEL = v.material("Satin steel", (.32, .37, .38), .30, .64)


def root_node(name):
    v.clear_scene()
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    return root


def box(parent, name, xyz, size, finish, radius=.028):
    return v.cube(name, xyz, size, finish, radius, parent, bevel_segments=2)


def beam(parent, name, a, b, width, finish):
    delta = Vector(b) - Vector(a)
    part = box(parent, name, (Vector(a)+Vector(b))*.5, (width,width,delta.length), finish, .012)
    part.rotation_euler = delta.to_track_quat('Z', 'Y').to_euler()


def beacon(root, xyz):
    x,y,z = xyz
    v.cylinder("Beacon pedestal",(x,y,z),.097,.06,v.DARK,False,20,root)
    v.cylinder("Amber beacon",(x,y,z+.072),.075,.092,v.PAINT_YELLOW,False,24,root)


def seat(root, x, y, z, *, suspension=True):
    if suspension:
        box(root,"Seat suspension",(x,y,z),(.37,.40,.22),v.DARK)
    box(root,"Seat cushion",(x,y-.04,z+.16),(.49,.47,.14),v.BLACK,.05)
    box(root,"Seat back",(x,y+.19,z+.43),(.45,.13,.54),v.BLACK,.06)
    box(root,"Control console",(x,y-.51,z+.26),(.38,.23,.21),v.DARK,.035)
    box(root,"Control display",(x,y-.53,z+.375),(.24,.14,.018),v.GLASS_HI,.007)


def paver():
    root = root_node("Harbor tracked asphalt paver")
    box(root,"Main frame",(0,.62,.61),(2.52,2.74,.34),v.DARK,.085)
    for side in (-1,1):
        box(root,"Feed tunnel frame",(side*.94,-1.27,.61),(.64,1.3,.34),v.DARK,.060)
    box(root,"Conveyor bed",(0,-1.27,.569),(1.24,1.31,.142),v.DARK,.024)
    for side in (-1,1):
        x = side*1.07
        box(root,"Track bogie",(x,.05,.39),(.43,2.51,.59),v.DARK,.18)
        for y in (-1.04,-.55,-.1,.35,.81,1.14):
            pivot = bpy.data.objects.new("PaverTrackRoller",None)
            bpy.context.collection.objects.link(pivot)
            pivot.parent = root
            v.cylinder("Track roller",(0,0,0),.255,.46,STEEL,True,24,pivot)
            v.cylinder("Roller flange",(side*.224,0,0),.211,.035,v.DARK,True,32,pivot)
            v.cylinder("Roller hub",(side*.248,0,0),.112,.045,STEEL,True,24,pivot)
            v.cylinder("Roller bearing cover",(side*.269,0,0),.058,.026,v.DARK,True,20,pivot)
            for bolt in range(4):
                angle = bolt*math.tau/4 + math.pi/4
                v.cylinder("Roller hub bolt",(side*.282,.083*math.cos(angle),
                           .083*math.sin(angle)),.014,.016,STEEL,True,6,pivot)
            box(pivot,"Rotating roller inspection stripe",(side*.259,.144,.012),
                (.027,.083,.024),AMBER,.006)
            pivot.location = (x,y,.34)
        for row in range(16):
            y = -1.04 + row*.145
            for z in (.095,.66):
                shoe = box(root,"Track shoe",(x,y,z),(.50,.139,.09),v.RUBBER,.012)
                grip = box(root,"Track shoe grouser",(x,y,z-.048 if z<.2 else z+.048),
                           (.46,.032,.021),STEEL,.004)
                if side == -1 and row == 0 and z < .2:
                    bpy.ops.object.select_all(action="DESELECT")
                    grip.select_set(True)
                    shoe.select_set(True)
                    bpy.context.view_layer.objects.active = shoe
                    bpy.ops.object.join()
                    shoe.name = "Track shoe detailed template"
        for end in (-1,1):
            for angle in (-.9,-.45,0,.45,.9):
                link = box(root,"End track shoe",(x,.05+end*(1.12+.30*math.cos(angle)),.375+.30*math.sin(angle)),
                           (.50,.09,.145),v.RUBBER,.015)
                link.rotation_euler.x = end*angle
    box(root,"Push roller crossmember",(0,-2.72,.41),(2.72,.20,.28),v.DARK,.038)
    box(root,"Hopper feed floor",(0,-1.83,.58),(2.85,1.95,.12),v.DARK,.05)
    wear_steel = v.material("Hopper wear steel",(.18,.19,.19),.64,.52)
    for side in (-1,1):
        for y in (-2.32,-1.38):
            box(root,"Hopper floor wear liner",(side*.978,y,.646),
                (.75,.92,.020),wear_steel,.008)
            for x in (.65,1.30):
                for end in (-.39,.39):
                    v.cylinder("Hopper liner rivet",(side*x,y+end,.657),
                               .012,.006,STEEL,False,12,root)
        # Folded steel wings flare from the feed floor.
        wing = box(root,"Hopper wing",(side*1.46,-1.81,.96),(.118,1.98,.81),TEAL,.06)
        wing.rotation_euler.y = side*.31
        beam(root,"Hopper rim",(side*1.57,-2.74,1.34),(side*1.57,-.86,1.34),.061,TEAL)
        box(root,"Hopper corner marker bracket",(side*1.56,-2.765,1.31),
            (.090,.10,.045),TEAL,.009)
        box(root,"Hopper corner marker mount",(side*1.56,-2.816,1.275),
            (.165,.034,.105),v.DARK,.013)
        box(root,"Hopper amber corner marker",(side*1.56,-2.837,1.275),
            (.136,.015,.077),AMBER,.008)
        for rib in (-1,0,1):
            box(root,"Hopper corner marker prism",(side*1.56+rib*.034,-2.846,1.275),
                (.004,.004,.058),AMBER,.001)
        for y in (-2.46,-1.81,-1.16):
            box(root,"Hopper hinge plate",(side*1.35,y,.627),(.17,.18,.046),TEAL,.011)
            pin = v.cylinder("Hopper hinge barrel",(side*1.397,y,.638),.045,.22,
                             v.DARK,False,16,root)
            pin.rotation_euler.x = math.pi*.5
        base = Vector((side*1.09,-2.35,.66))
        tip = Vector((side*1.454,-1.31,.96))
        gland = base.lerp(tip,.66)
        for name, start, end, radius, finish in (
            ("Hopper lift cylinder",base,gland,.049,v.DARK),
            ("Hopper lift piston rod",gland,tip,.024,STEEL),
        ):
            part = v.cylinder(name,(start+end)*.5,radius,(end-start).length,finish,False,20,root)
            part.rotation_euler = (end-start).to_track_quat('Z','Y').to_euler()
        for anchor in (base,tip):
            box(root,"Hopper lift clevis",anchor,(.115,.11,.09),TEAL,.014)
            v.cylinder("Hopper lift clevis pin",anchor,.025,.135,STEEL,True,12,root)
        v.cylinder("Truck push roller",(side*.91,-2.89,.38),.108,.71,STEEL,True,32,root)
        for bearing, outward in ((.525,-side),(1.295,side)):
            x = side*bearing
            box(root,"Push roller bearing lug",(x,-2.805,.38),(.088,.25,.18),v.DARK,.02)
            v.cylinder("Push roller bearing flange",(x+outward*.045,-2.89,.38),
                       .077,.024,STEEL,True,24,root)
            v.cylinder("Push roller axle cap",(x+outward*.061,-2.89,.38),
                       .048,.024,v.DARK,True,20,root)
            v.cylinder("Push roller axle retaining bolt",(x+outward*.077,-2.89,.38),
                       .022,.010,STEEL,True,6,root)
    box(root,"Feed bulkhead header",(0,-.82,1.265),(2.62,.14,.51),TEAL,.032)
    for side in (-1,1):
        box(root,"Feed bulkhead side",(side*.973,-.82,.81),(.674,.14,.40),TEAL,.026)
        box(root,"Intake wear plate",(side*.626,-.904,.821),(.086,.048,.367),STEEL,.012)
        for z in (.708,.82,.932):
            v.cylinder("Intake side liner bolt",(side*.626,-.932,z),
                       .013,.009,v.DARK,False,6,root).rotation_euler.x = math.pi*.5
    box(root,"Intake upper wear plate",(0,-.906,1.016),(1.31,.049,.075),STEEL,.010)
    for x in (-.48,-.24,0,.24,.48):
        v.cylinder("Intake header liner bolt",(x,-.934,1.016),
                   .013,.009,v.DARK,False,6,root).rotation_euler.x = math.pi*.5
    for row in range(14):
        flight = bpy.data.objects.new(f"PaverConveyor{row:02d}",None)
        bpy.context.collection.objects.link(flight)
        flight.parent = root
        box(flight,"Feeder conveyor flight",(0,0,0),(.92,.045,.055),STEEL,.006)
        for side in (-1,1):
            box(flight,"Conveyor chain link",(side*.457,.048,-.001),
                (.079,.12,.038),v.DARK,.009)
        flight.location = (0,-2.69+row*.145,.66)
    for side in (-1,1):
        box(root,"Conveyor wear rail",(side*.457,-1.735,.638),(.12,1.98,.028),v.DARK,.008)
        box(root,"Conveyor edge guard",(side*.56,-1.815,.662),(.085,1.78,.061),TEAL,.014)
    box(root,"Engine cover",(0,.02,1.18),(2.37,1.43,.90),TEAL,.16)
    for side in (-1,1):
        box(root,"Engine service door seal",(side*1.181,.012,1.20),
            (.026,1.16,.644),v.DARK,.038)
        box(root,"Engine service door",(side*1.199,.012,1.20),
            (.028,1.11,.601),TEAL,.032)
        box(root,"Cooling grille bezel",(side*1.220,-.087,1.245),
            (.037,.781,.389),v.DARK,.034)
        for slot in range(7):
            box(root,"Cooling grille fin",(side*1.244,-.387+slot*.10,1.245),
                (.030,.042,.298),STEEL,.008)
        box(root,"Engine service latch recess",(side*1.222,.457,1.22),
            (.030,.126,.103),v.DARK,.015)
        box(root,"Engine service latch pull",(side*1.241,.457,1.222),
            (.017,.076,.031),STEEL,.004)
        for y in (-.41,.42):
            box(root,"Engine service door hinge",(side*1.224,y,1.475),
                (.041,.096,.073),STEEL,.011)
    # The right-hand steering column comes out of the console towards the seat.
    wheel_center = (-.85,.985,2.185)
    beam(root,"Steering column",(-.85,.830,2.016),wheel_center,.068,v.DARK)
    steering = bpy.data.objects.new("PaverSteeringPivot",None)
    bpy.context.collection.objects.link(steering)
    steering.parent = root
    steering.location = wheel_center
    steering.rotation_euler.x = -.52
    bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=10,
                                    major_radius=.143,minor_radius=.017)
    rim = bpy.context.object
    rim.name = "Paver steering wheel rim"
    rim.parent = steering
    rim.location = (0,0,0)
    rim.data.materials.append(v.BLACK)
    for polygon in rim.data.polygons:
        polygon.use_smooth = True
    v.cylinder("Paver steering hub",(0,0,0),.050,.042,v.DARK,axis_x=False,vertices=24,root=steering)
    for spoke in range(3):
        angle = spoke * math.tau / 3
        beam(steering,"Paver wheel spoke",(.036*math.cos(angle),.036*math.sin(angle),0),
             (.137*math.cos(angle),.137*math.sin(angle),0),.026,v.DARK)
    box(root,"Operator platform",(0,1.10,1.50),(2.48,1.54,.16),v.DARK)
    for x in (-.85,.85):
        seat(root,x,1.31,1.69)
        for y in (.49,1.79):
            beam(root,"Canopy support",(x*1.24,y,1.54),(x*1.15,y+.10,3.08),.075,v.DARK)
        for end, y in ((-1,.38),(1,1.94)):
            box(root,"Canopy lamp bracket",(x,y,3.038),(.108,.077,.091),STEEL,.012)
            lamp = bpy.data.objects.new("Canopy work lamp",None)
            bpy.context.collection.objects.link(lamp)
            lamp.parent = root
            box(lamp,"Work lamp housing",(0,0,0),(.225,.135,.113),v.DARK,.018)
            for cell in range(3):
                box(lamp,"Work lamp LED lens",((cell-1)*.059,end*.067,0),
                    (.049,.019,.069),v.HEADLAMP,.007)
            lamp.location = (x,y,2.964)
            lamp.rotation_euler.x = -end*.23
        step_x = x*1.4
        for y in (1.57,1.83):
            box(root,"Access ladder stringer",(x*1.26,y,1.085),
                (.085,.060,.73),v.DARK,.013)
        for z in (.83,1.10,1.36):
            box(root,"Access step",(step_x,1.70,z),(.32,.32,.071),STEEL,.01)
            for rib in (-.089,0,.089):
                box(root,"Access step tread",(step_x,1.70+rib,z+.039),
                    (.247,.025,.013),v.DARK,.004)
        v.pipe("Access grab rail",[(x*1.24,1.53,1.58),(x*1.43,1.53,1.68),
               (x*1.43,1.53,2.18),(x*1.18,1.837,2.26)],.026,AMBER,root)
    box(root,"Sun canopy",(0,1.14,3.14),(2.61,1.82,.17),AMBER,.074)
    beacon(root,(.94,1.68,3.24))
    stack_points = [(-.82,.21,1.62),(-.82,.21,2.77),(-.82,.197,2.86),
                    (-.82,.156,2.93),(-.82,.095,2.99)]
    v.pipe("Exhaust stack",stack_points,.056,STEEL,root)
    bpy.data.objects["Exhaust stack"].data.use_fill_caps = False
    v.pipe("Recessed exhaust liner",stack_points[:-1]+[(-.82,.115,2.97)],.051,v.DARK,root)
    v.cylinder("Exhaust heat shield",(-.82,.21,2.00),.091,.63,v.DARK,False,28,root)
    for z in (1.735,2.265):
        v.cylinder("Exhaust shield collar",(-.82,.21,z),.095,.035,STEEL,False,28,root)
        box(root,"Exhaust clamp fastener",(-.725,.21,z),(.047,.051,.035),v.DARK,.006)
    box(root,"Exhaust mounting flange",(-.82,.21,1.632),(.25,.23,.041),v.DARK,.018)
    for side in (-1,1):
        x = side*1.05
        box(root,"Screed tow point bracket",(side*1.13,-.07,.91),
            (.31,.24,.31),v.DARK,.03)
        v.cylinder("Screed tow pivot pin",(side*1.29,-.07,.94),
                   .069,.065,STEEL,True,24,root)
        beam(root,"Screed tow arm",(x,-.07,.94),(x,2.74,.41),.17,v.DARK)
        upper = Vector((x,1.2,1.38))
        lower = Vector((x,2.46,.53))
        for offset in (-.066,.066):
            box(root,"Upper cylinder clevis",(x+offset,1.2,1.416),
                (.036,.17,.13),v.DARK,.013)
            box(root,"Lower cylinder clevis",(x+offset,2.46,.502),
                (.036,.154,.14),v.DARK,.013)
        middle = upper.lerp(lower,.60)
        axis = (lower-upper).to_track_quat('Z','Y').to_euler()
        for name, start, end, radius, finish in (
            ("Screed hydraulic barrel",upper,middle,.066,v.DARK),
            ("Screed piston rod",middle,lower,.031,STEEL),
        ):
            cylinder = v.cylinder(name,(start+end)*.5,radius,(end-start).length,
                                  finish,False,24,root)
            cylinder.rotation_euler = axis
        v.cylinder("Screed upper pivot pin",upper,.041,.198,STEEL,True,20,root)
        v.cylinder("Screed lower pivot pin",lower,.041,.198,STEEL,True,20,root)
        box(root,"Screed hydraulic bulkhead",(side*.925,1.851,1.465),
            (.23,.070,.125),STEEL,.013)
        for offset, port_y in ((0.0,1.64),(.11,1.92)):
            hose_x = side*(.872+offset)
            port_z = 1.38-(port_y-1.20)*.85/1.26
            v.pipe("Screed lift hydraulic hose",[
                (hose_x,1.901,1.47),(hose_x,2.025,1.441),(hose_x,2.111,1.364),
                (hose_x,2.135,1.249),(hose_x,2.097,1.135),(hose_x,2.015,1.075),
                (hose_x,port_y+.09,port_z+.12),(x,port_y,port_z+.09),
            ],.018,v.DARK,root)
            box(root,"Hydraulic bulkhead union",(hose_x,1.885,1.47),
                (.052,.060,.050),STEEL,.008)
            v.cylinder("Cylinder hose fitting",(x,port_y,port_z+.066),
                       .029,.070,STEEL,False,12,root)
    box(root,"Auger drive housing",(0,2.01,.50),(.28,.29,.48),v.DARK,.03)
    for side in (-1,1):
        auger = bpy.data.objects.new("PaverAuger",None)
        bpy.context.collection.objects.link(auger)
        auger.parent = root
        v.cylinder("Auger shaft",(side*.83,0,0),.053,1.39,STEEL,True,24,auger)
        vertices = []
        for segment in range(97):
            fraction = segment/96
            angle = fraction*3.5*math.tau
            x = side*(.15+1.36*fraction)
            for radius in (.045,.186):
                vertices.append((x,radius*math.cos(angle),radius*math.sin(angle)))
        faces = [(2*i,2*i+1,2*i+3,2*i+2) for i in range(96)]
        mesh = bpy.data.meshes.new("Auger helical flight")
        mesh.from_pydata(vertices,[],faces)
        mesh.update()
        flight = bpy.data.objects.new("Auger helical flight",mesh)
        bpy.context.collection.objects.link(flight)
        flight.parent = auger
        mesh.materials.append(STEEL)
        auger.location = (0,2.01,.355)
        flight.modifiers.new("Flight thickness",'SOLIDIFY').thickness = .024
        box(root,"Auger cover mounting rail",(side*.825,2.14,.656),
            (1.34,.097,.045),v.DARK,.009)
        box(root,"Auger rubber curtain",(side*.825,2.18,.613),
            (1.31,.027,.093),v.RUBBER,.008)
        box(root,"Auger curtain clamp strip",(side*.825,2.196,.648),
            (1.29,.016,.028),STEEL,.004)
        for offset in (-.48,-.16,.16,.48):
            v.cylinder("Auger curtain fastener",(side*.825+offset,2.207,.648),
                       .009,.009,v.DARK,False,6,root).rotation_euler.x = math.pi*.5
    box(root,"Floating screed",(0,2.71,.24),(3.45,.83,.33),v.DARK,.051)
    box(root,"Screed sole plate",(0,2.77,.088),(3.48,.93,.069),STEEL,.016)
    for x in (-1.66,1.66):
        box(root,"Screed end gate",(x,2.58,.37),(.11,.72,.48),AMBER)
        side = 1 if x > 0 else -1
        box(root,"Screed end gate rear marker mount",(x,2.945,.431),
            (.087,.022,.118),v.DARK,.006)
        box(root,"Screed end gate rear reflector",(x,2.958,.431),
            (.065,.010,.091),v.TAIL_LAMP,.004)
        box(root,"Screed end gate side marker mount",(x+side*.057,2.826,.431),
            (.020,.122,.069),v.DARK,.006)
        box(root,"Screed end gate side reflector",(x+side*.069,2.826,.431),
            (.010,.094,.046),AMBER,.004)
        box(root,"End gate replaceable wear strip",(x,2.58,.152),(.129,.73,.079),STEEL,.013)
        for y in (2.329,2.58,2.831):
            v.cylinder("End gate wear strip bolt",(x+side*.067,y,.152),
                       .019,.021,v.DARK,True,12,root)
        y = 2.64
        box(root,"End gate height adjusting bracket",(x,y,.608),(.15,.16,.070),v.DARK,.012)
        v.cylinder("End gate spindle guide",(x,y,.66),.038,.105,STEEL,False,16,root)
        v.cylinder("End gate height spindle",(x,y,.733),.018,.179,STEEL,False,16,root)
        beam(root,"End gate crank arm",(x,y,.824),(x-side*.119,y,.824),.018,STEEL)
        v.cylinder("End gate crank grip",(x-side*.119,y,.852),.023,.074,v.DARK,False,16,root)
    for side in (-1,1):
        for y, z, radius in ((2.54,.48,.071),(2.77,.55,.050)):
            box(root,"Screed slide inboard bracket",(side*.67,y,z-.047),
                (.15,.19,.175),v.DARK,.015)
            v.cylinder("Screed slide outer sleeve",(side*.94,y,z),radius,.51,STEEL,True,20,root)
            v.cylinder("Screed slide collar",(side*1.194,y,z),radius+.015,.054,v.DARK,True,20,root)
            v.cylinder("Screed slide inner tube",(side*1.383,y,z),radius*.68,.40,STEEL,True,20,root)
            box(root,"Screed slide end bracket",(side*1.571,y,z-.045),
                (.13,.142,.16),v.DARK,.012)
    box(root,"Rear service footboard",(0,3.09,.45),(2.78,.37,.10),STEEL)
    for x in (-1.19,1.19):
        box(root,"Rear rail mounting foot",(x,3.06,.512),(.153,.139,.026),v.DARK,.009)
        for offset in (-.049,.049):
            v.cylinder("Rear rail mounting bolt",(x+offset,3.06,.530),
                       .013,.013,STEEL,False,6,root)
        beam(root,"Rear safety rail",(x,3.06,.46),(x,3.06,1.15),.05,AMBER)
    beam(root,"Rear safety rail",(-1.19,3.06,1.15),(1.19,3.06,1.15),.05,AMBER)
    beam(root,"Rear safety midrail",(-1.19,3.06,.79),(1.19,3.06,.79),.036,AMBER)
    for side in (-1,1):
        x = side*1.50
        beam(root,"Screed console mount",(x,2.77,.39),(x,2.96,1.08),.068,STEEL)
        console = bpy.data.objects.new("Screed operator console",None)
        bpy.context.collection.objects.link(console)
        console.parent = root
        box(console,"Console housing",(0,0,0),(.30,.23,.087),v.DARK,.024)
        box(console,"Console display",(-.058,-.025,.049),(.135,.108,.012),v.GLASS_HI,.008)
        for column in range(2):
            for row in range(3):
                button_x = .033 + column*.062
                button_y = -.058 + row*.061
                v.cylinder("Console button bezel",(button_x,button_y,.047),
                           .023,.014,v.BLACK,False,16,console)
                v.cylinder("Console push button",(button_x,button_y,.056),
                           .017,.026,AMBER if row == 0 else STEEL,False,12,console)
        console.location = (x,2.96,1.11)
        console.rotation_euler.x = .27
        socket_x = x - side*.085
        v.cylinder("Screed console cable gland",(socket_x,2.95,1.061),
                   .024,.036,STEEL,False,12,root)
        v.pipe("Screed console cable",[
            (socket_x,2.95,1.047),(socket_x,2.95,1.00),
            (x-side*.125,2.90,.92),(x-side*.11,2.86,.80),
            (x-side*.057,2.84,.70),(x-side*.047,2.79,.52),
        ], .013, v.RUBBER, root)
        box(root,"Screed console cable clip",(x-side*.031,2.836,.689),
            (.068,.038,.024),v.DARK,.006)
    vertices, faces = [], []
    for row in range(3):
        for column in range(21):
            x = (column-10)*.123 + (row%2)*.045
            y = 2.98 + row*.113
            start = len(vertices)
            vertices.extend([(x-.043,y,.501),(x,y-.024,.501),(x+.043,y,.501),
                             (x,y+.024,.501),(x,y,.511)])
            faces.extend((start+i,start+(i+1)%4,start+4) for i in range(4))
    tread_mesh = bpy.data.meshes.new("Footboard diamond tread")
    tread_mesh.from_pydata(vertices,[],faces)
    tread_mesh.update()
    tread = bpy.data.objects.new("Footboard diamond tread",tread_mesh)
    bpy.context.collection.objects.link(tread)
    tread.parent = root
    tread_mesh.materials.append(v.DARK)
    v.export_vehicle(root,"asphalt_paver.glb")
    portrait = os.environ.get("PAVER_PORTRAIT")
    if portrait:
        scene = bpy.context.scene
        scene.render.engine = 'BLENDER_WORKBENCH'
        scene.display.shading.color_type = 'MATERIAL'
        scene.display.shading.show_shadows = True
        scene.display.shading.show_cavity = True
        scene.render.film_transparent = True
        bpy.ops.object.camera_add(location=(7,-9,5.6))
        camera = bpy.context.object
        camera.rotation_euler = (Vector((0,0,1.44))-camera.location).to_track_quat('-Z','Y').to_euler()
        camera.data.type = 'ORTHO'
        camera.data.ortho_scale = 8.6
        scene.camera = camera
        scene.render.resolution_x = 512
        scene.render.resolution_y = 256
        scene.render.resolution_percentage = 100
        scene.render.filepath = portrait
        bpy.ops.render.render(write_still=True)


def drum(root, name, y, radius, width, color, scraper_side=None):
    pivot = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(pivot)
    pivot.parent = root
    v.cylinder("Drum shell",(0,0,0),radius,width,STEEL,True,56,pivot)
    for side in (-1,1):
        x = side*width*.5
        v.cylinder("Drum end plate",(x,0,0),radius*.855,.029,color,True,40,pivot)
        v.cylinder("Drum hub cap",(x+side*.028,0,0),radius*.31,.07,v.DARK,True,24,pivot)
        for i in range(8):
            angle = math.tau*i/8
            v.cylinder("Drum flange bolt",(x+side*.045,radius*.49*math.cos(angle),radius*.49*math.sin(angle)),
                       .023,.024,STEEL,True,8,pivot)
        box(root,"Drum yoke side",(x+side*.12,y+.10,radius+.16),(.165,radius*2+.17,.30),color,.05)
    pivot.location = (0,y,radius)
    if scraper_side is None:
        box(root,"Drum scraper rail",(0,y-radius*.9,radius+.27),
            (width+.16,.12,.135),v.DARK,.02)
    else:
        rail_y = y+scraper_side*(radius+.050)
        blade_y = y+scraper_side*(radius-.012)
        box(root,"Drum scraper rail",(0,rail_y,radius+.291),
            (width+.16,.105,.114),v.DARK,.020)
        box(root,"Tandem scraper blade",(0,blade_y,radius+.238),
            (width-.058,.037,.086),STEEL,.008)
        for x in (-.46,0,.46):
            box(root,"Tandem scraper clamp",(x,blade_y+scraper_side*.015,radius+.267),
                (.112,.054,.072),v.DARK,.008)
            bolt = v.cylinder("Tandem scraper bolt",
                (x,blade_y+scraper_side*.045,radius+.267),.021,.025,STEEL,False,8,root)
            bolt.rotation_euler.x = math.pi*.5


def tandem_control_marks(root, panel_x, lever_x):
    drop = [(0,-.010),(.007,-.001),(.008,.003),(.005,.007),(0,.009),
            (-.005,.007),(-.008,.003),(-.007,-.001)]
    wave = [(-.011,.002),(-.006,-.005),(-.001,.001),(.004,-.005),(.010,.002),
            (.008,.005),(.004,0),(-.001,.006),(-.006,0),(-.009,.005)]
    lamp = [(-.007,-.007),(.006,-.007),(.009,-.003),(.009,.003),
            (.006,.007),(-.007,.007)]
    arrow = [(0,-.013),(.010,-.002),(.003,-.002),(.003,.010),
             (-.003,.010),(-.003,-.002),(-.010,-.002)]
    marks = [
        (panel_x-.027,-.148,1.3807,drop),
        (panel_x+.027,-.148,1.3807,wave),
        (panel_x-.027,-.105,1.3807,lamp),
        (panel_x+.027,-.105,1.3807,[(x*.82,y*.82) for x,y in arrow]),
        (lever_x+.039,.134,1.316,arrow),
        (lever_x+.039,.245,1.316,[(-x,-y) for x,y in arrow]),
    ]
    vertices, faces, uvs = [], [], []
    for index, (x, y, z, outline) in enumerate(marks):
        area = sum(a[0]*b[1]-a[1]*b[0] for a,b in zip(outline,outline[1:]+outline[:1]))
        if area < 0:
            outline = outline[::-1]
        start = len(vertices)
        vertices.extend((x+u,y+w,z) for u,w in outline)
        faces.append(tuple(range(start,len(vertices))))
        uvs.extend(((index%3+.5+u*24)/3,(index//3+.5+w*24)/2) for u,w in outline)
    mesh = bpy.data.meshes.new("Tandem control pictograms")
    mesh.from_pydata(vertices,[],faces)
    uv = mesh.uv_layers.new()
    for loop in mesh.loops:
        uv.data[loop.index].uv = uvs[loop.vertex_index]
    mesh.materials.append(v.material("Control marking ivory",(.81,.87,.82),roughness=.60))
    marks_object = bpy.data.objects.new(mesh.name,mesh)
    bpy.context.collection.objects.link(marks_object)
    marks_object.parent = root


def roller(large):
    root = root_node("Single drum road roller" if large else "Compact tandem roller")
    color = AMBER if large else TEAL
    if large:
        drum(root,"FrontDrum",-1.40,.72,2.34,color)
        # Mount the scraper blade on the fixed yoke, just clear of the rotating shell.
        blade = box(root,"Front scraper blade",(0,-2.155,.94),(2.20,.045,.095),STEEL,.008)
        blade.rotation_euler.x = -.20
        box(root,"Scraper blade backing rail",(0,-2.151,.980),(2.12,.052,.044),v.DARK,.008)
        wear_steel = v.material("Polished scraper wear edge", (.47,.50,.49), .65,.30)
        v.profile_loft("Replaceable scraper wear edge", [
            [(x,y,z) for y,z in (
                (-2.161,.873),(-2.145,.875),(-2.129,.902),
                (-2.150,.909),(-2.169,.903),(-2.172,.885),
            )]
            for x in (-1.087,1.087)
        ],wear_steel,root,unwrap=True)
        for x in (-.72,-.36,0,.36,.72):
            slot = box(root,"Scraper adjustment slot",(x,-2.182,.952),
                       (.031,.008,.047),v.DARK,.004)
            slot.rotation_euler.x = blade.rotation_euler.x
            fastener = v.cylinder("Scraper blade bolt",(x,-2.191,.956),
                                  .010,.010,STEEL,False,6,root)
            fastener.rotation_euler.x = math.pi*.5 + blade.rotation_euler.x
        for side in (-1,1):
            v.profile_loft("Folded scraper yoke bracket", [
                [(side*x,y,z) for y,z in (
                    (-2.212,.954),(-2.212,1.027),(-2.127,1.142),
                    (-2.006,1.142),(-2.006,1.089),(-2.151,.954),
                )]
                for x in (1.019,1.312)
            ],v.DARK,root,unwrap=True)
            for x in (1.061,1.244):
                bolt = v.cylinder("Scraper bracket bolt",(side*x,-2.216,.989),
                    .016,.017,STEEL,False,8,root)
                bolt.rotation_euler.x = math.pi*.5
        for side in (-1,1):
            x = side*1.0
            wheel = bpy.data.objects.new("RearWheel",None)
            bpy.context.collection.objects.link(wheel)
            wheel.parent = root
            v.cylinder("Rear tyre",(0,0,0),.66,.46,v.RUBBER,True,48,wheel)
            v.cylinder("Rear wheel rim",(side*.235,0,0),.34,.058,color,True,32,wheel)
            v.cylinder("Rear hub flange",(side*.272,0,0),.237,.044,color,True,40,wheel)
            v.cylinder("Rear hub cap",(side*.303,0,0),.119,.061,v.DARK,True,32,wheel)
            for nut in range(10):
                angle = nut*math.tau/10
                y, z = .176*math.cos(angle), .176*math.sin(angle)
                v.cylinder("Rear hub washer",(side*.298,y,z),.029,.013,STEEL,True,16,wheel)
                v.cylinder("Rear wheel nut",(side*.315,y,z),.021,.030,v.DARK,True,6,wheel)
            cleats = []
            for i in range(28):
                for shoulder in (-1, 1):
                    angle = (i + shoulder*.13)*math.tau/28
                    cleat = box(wheel,"Tyre lug",
                                (shoulder*.115,.658*math.cos(angle),.658*math.sin(angle)),
                                (.22,.08,.078),v.RUBBER,.013)
                    cleat.rotation_euler.x = angle
                    cleat.rotation_euler.rotate_axis('Y', shoulder*.33)
                    cleats.append(cleat)
            bpy.ops.object.select_all(action="DESELECT")
            for cleat in cleats:
                cleat.select_set(True)
            bpy.context.view_layer.objects.active = cleats[0]
            bpy.ops.object.join()
            cleats[0].name = "Rear tyre tread"
            wheel.location = (x,1.25,.68)
            vertices = []
            for index in range(13):
                angle = math.radians(-60 + index*10)
                for lateral, radius in ((-.222,.735),(.222,.735),(.222,.784),(-.222,.784)):
                    vertices.append((x+lateral,1.25+radius*math.sin(angle),.68+radius*math.cos(angle)))
            faces = [(3,2,1,0),(48,49,50,51)]
            for index in range(12):
                for edge in range(4):
                    first = index*4+edge
                    second = index*4+(edge+1)%4
                    faces.append((first,second,second+4,first+4))
            mesh = bpy.data.meshes.new("Rear wheel fender mesh")
            mesh.from_pydata(vertices,[],[tuple(reversed(face)) for face in faces])
            mesh.update()
            fender = bpy.data.objects.new("Rear wheel fender",mesh)
            bpy.context.collection.objects.link(fender)
            fender.parent = root
            mesh.materials.append(color)
            bevel = fender.modifiers.new("Rounded fender edges",'BEVEL')
            bevel.width = .012
            bevel.segments = 2

        box(root,"Rear chassis",(0,.795,.92),(1.87,2.37,.31),v.DARK,.08)
        box(root,"Front drum crossmember",(0,-1.03,1.015),(2.43,.30,.29),color,.058)
        box(root,"Front chassis tongue",(0,-.896,.92),(.72,.58,.29),v.DARK,.043)
        for z in (.797,1.035):
            box(root,"Frame articulation clevis",(0,-.52,z),(.59,.53,.071),color,.018)
        v.cylinder("Frame articulation pivot",(0,-.52,.916),.107,.306,STEEL,False,24,root)
        v.cylinder("Frame articulation cap",(0,-.52,1.091),.139,.041,v.DARK,False,24,root)
        for side in (-1,1):
            front = Vector((side*.84,-.99,.943))
            gland = Vector((side*.692,-.638,.908))
            rear = Vector((side*.615,-.299,.879))
            for name, start, end, radius, finish in (
                ("Frame steering barrel",front,gland,.065,v.DARK),
                ("Frame steering rod",gland,rear,.031,STEEL),
            ):
                part = v.cylinder(name,(start+end)*.5,radius,(end-start).length,finish,False,20,root)
                part.rotation_euler = (end-start).to_track_quat('Z','Y').to_euler()
            for at in (front,rear):
                box(root,"Frame cylinder anchor",at,(.17,.16,.17),color,.022)
                v.cylinder("Frame cylinder anchor pin",at,.040,.205,STEEL,False,16,root)
        for side in (-1,1):
            box(root,"Rear combination lamp housing",(side*.733,2.001,.943),
                (.307,.107,.166),v.DARK,.023)
            for name, x, width, finish in (
                ("Tail",.738,.126,v.TAIL_LAMP),
                ("Indicator",.839,.063,AMBER),
                ("Reverse",.635,.056,STEEL),
            ):
                box(root,"Rear "+name.lower()+" lens",(side*x,2.060,.943),
                    (width,.024,.104),finish,.010)
                for rib in (-1,0,1):
                    box(root,"Rear "+name.lower()+" lens prism",
                        (side*x+rib*width*.23,2.073,.943),(.004,.004,.079),finish,.001)
            for height in (.876,1.010):
                screw = v.cylinder("Rear lamp housing fastener",(side*.733,2.056,height),
                                   .006,.005,STEEL,False,12,root)
                screw.rotation_euler.x = math.pi*.5
            box(root,"Rear reflector backing",(side*.445,2.001,.834),
                (.185,.056,.059),v.DARK,.010)
            box(root,"Rear red reflector",(side*.445,2.033,.834),(.153,.015,.039),
                v.TAIL_LAMP,.007)
        box(root,"Rear warning panel backing",(0,2.001,.94),(.66,.068,.168),v.DARK,.012)
        box(root,"Rear warning panel yellow field",(0,2.038,.94),(.62,.010,.132),color,.004)
        for side in (-1,1):
            for offset in (.016,.137,.258):
                stripe = box(root,"Rear warning panel red stripe",
                             (side*offset,2.045,.94),(.055,.005,.112),v.TAIL_LAMP,.002)
                stripe.rotation_euler.y = side*.34
        hood = bpy.data.objects.new("Engine hood assembly",None)
        bpy.context.collection.objects.link(hood)
        hood.parent = root
        box(hood,"Engine hood",(0,0,0),(1.80,1.63,.73),color,.18)
        box(hood,"Rear cooling grille surround",(0,.808,.01),(1.34,.039,.32),v.DARK,.012)
        louvre_finish = v.material("Painted cooling louvres", (.12,.15,.16), .56, .28)
        for slat in range(7):
            louvre = box(hood,"Rear cooling grille louvre",(0,.834,-.102+slat*.036),
                         (1.19,.031,.019),louvre_finish,.004)
            louvre.rotation_euler.x = -.35
        for side in (-1,1):
            for height in (-.097,.117):
                screw = v.cylinder("Cooling grille fastener",(side*.633,.831,height),
                                   .011,.006,STEEL,False,12,hood)
                screw.rotation_euler.x = math.pi*.5
        for side in (-1,1):
            box(hood,"Hood service seam",(side*.897,-.10,.087),(.018,.83,.245),v.DARK,.008)
            service_panel = box(hood,"Hood service panel",(side*.907,-.10,.087),
                                (.02,.796,.213),color,.008)
            for height, length in ((.021,.312),(.064,.373),(.107,.373),(.150,.312)):
                cutter = box(hood,"Cooling slot cutter",(side*.907,-.218,height),
                             (.058,length,.024),v.DARK,.008)
                slot = service_panel.modifiers.new("Engine cooling slot","BOOLEAN")
                slot.operation = "DIFFERENCE"
                slot.object = cutter
                bpy.context.view_layer.objects.active = service_panel
                bpy.ops.object.modifier_apply(modifier=slot.name)
                bpy.data.objects.remove(cutter,do_unlink=True)
            bpy.ops.object.select_all(action="DESELECT")
            service_panel.select_set(True)
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(island_margin=.02)
            bpy.ops.object.mode_set(mode="OBJECT")
            box(hood,"Recessed hood latch bezel",(side*.920,.209,.081),(.018,.126,.075),v.DARK,.005)
            for mount in (-1,1):
                box(hood,"Hood pull mount",(side*.931,.209+mount*.042,.081),
                    (.027,.018,.036),v.DARK,.005)
            box(hood,"Hood pull grip",(side*.946,.209,.081),(.019,.098,.021),STEEL,.006)
        hood.location = (0,1.37,1.44)
        hood.rotation_euler.x = .15
        box(root,"Cab floor",(0,.04,1.28),(1.55,1.4,.20),v.DARK,.07)
        floor_mat = v.material("Roller floor moulded rubber",(.039,.042,.044),roughness=.91)
        raised_tread = v.material("Roller floor worn rubber",(.064,.066,.067),roughness=.74)
        box(root,"Road roller floor mat",(0,-.265,1.387),(.99,.597,.022),floor_mat,.009)
        grips = []
        for row in range(10):
            for side in (-1,1):
                y = -.508 + row*.051
                rib = box(root,"Road roller floor mat grip",(side*.223,y,1.401),
                          (.408,.018,.011),raised_tread,.004)
                rib.rotation_euler.z = side*.06
                grips.append(rib)
        bpy.ops.object.select_all(action="DESELECT")
        for rib in grips:
            rib.select_set(True)
        bpy.context.view_layer.objects.active = grips[0]
        bpy.ops.object.convert(target="MESH")
        bpy.ops.object.join()
        for side in (-1,1):
            box(root,"Road roller floor mat edge",(side*.470,-.268,1.398),
                (.027,.544,.011),floor_mat,.004)
        seat(root,0,.35,1.48)
        wheel_center = Vector((0,-.055,1.99))
        wheel_depth = Vector((0,.81,-.586)).normalized()
        wheel_normal = Vector((0,-wheel_depth.z,wheel_depth.y))
        grip = v.material("Roller steering moulded rubber", (.026,.031,.034), 0,.76)
        spoke_finish = v.material("Roller steering satin polymer", (.064,.073,.076), .08,.51)
        bpy.ops.mesh.primitive_torus_add(major_segments=48, minor_segments=12,
            major_radius=.174, minor_radius=.017, location=wheel_center,
            rotation=wheel_normal.to_track_quat("Z", "Y").to_euler())
        rim = bpy.context.object
        rim.name = "Road roller steering rim"
        rim.parent = root
        rim.data.materials.append(grip)
        for face in rim.data.polygons:
            face.use_smooth = True
        beam(root,"Road roller steering column",(0,-.174,1.79),wheel_center,.046,v.DARK)
        for angle in (30,150,270):
            radians = math.radians(angle)
            vector = .166*(Vector((math.cos(radians),0,0))+wheel_depth*math.sin(radians))
            spoke = box(root,"Road roller steering spoke",wheel_center+vector*.59,
                        (.047,.023,vector.length*.84),spoke_finish,.005)
            spoke.rotation_euler = vector.to_track_quat("Z","Y").to_euler()
        hub = box(root,"Road roller steering hub",wheel_center,
                   (.109,.086,.041),spoke_finish,.013)
        inset = box(root,"Road roller horn pad",wheel_center+wheel_normal*.025,
                    (.078,.062,.015),grip,.006)
        hub.rotation_euler.x = inset.rotation_euler.x = math.atan2(wheel_depth.z,wheel_depth.y)
        box(root,"Road roller console pedestal",(.408,.340,1.552),(.181,.267,.368),v.DARK,.029)
        box(root,"Road roller control armrest",(.405,.293,1.757),(.195,.414,.068),v.BLACK,.026)
        box(root,"Road roller keypad inset",(.405,.158,1.792),(.144,.144,.012),STEEL,.004)
        for column in (-1,1):
            for row in (0,1):
                box(root,"Road roller keypad key",(.405+column*.033,.109+row*.046,1.801),
                    (.043,.029,.012),v.DARK,.004)
        lever_base = Vector((.409,.275,1.778))
        lever_top = Vector((.400,.245,1.953))
        beam(root,"Road roller travel joystick",lever_base,lever_top,.037,v.DARK)
        gaiter_rubber = v.material("Joystick weather seal EPDM",(.021,.024,.026),roughness=.88)
        gaiter_rings = []
        for z, radius in (
            (1.789,.049),(1.796,.052),(1.802,.050),(1.807,.041),
            (1.813,.047),(1.819,.044),(1.825,.035),
            (1.831,.041),(1.837,.037),(1.843,.030),
            (1.849,.034),(1.856,.029),(1.860,.028),
        ):
            centre = lever_base.lerp(lever_top,(z-lever_base.z)/(lever_top.z-lever_base.z))
            gaiter_rings.append([
                centre + Vector((radius*math.cos(angle),radius*math.sin(angle),0))
                for angle in (math.tau*i/24 for i in range(24))
            ])
        gaiter = v.profile_loft("Road roller joystick bellows",gaiter_rings,gaiter_rubber,root,unwrap=True)
        for face in gaiter.data.polygons[:-2]:
            face.use_smooth = True
        box(root,"Road roller joystick grip",(.400,.242,1.961),(.071,.058,.086),v.BLACK,.021)
        box(root,"Road roller joystick thumb button",(.376,.235,1.984),(.029,.020,.013),v.PAINT_YELLOW,.004)
        box(root,"Road roller display stand",(.282,-.378,1.607),(.128,.105,.477),v.DARK,.015)
        box(root,"Road roller display housing",(.282,-.378,1.876),(.230,.131,.085),v.DARK,.018)
        box(root,"Road roller display bezel",(.282,-.375,1.922),(.193,.099,.013),v.BLACK,.005)
        screen = v.material("Roller display background",(.012,.035,.045),roughness=.36)
        cyan = v.material("Roller display cyan",(.06,.68,.83),roughness=.47,emission=.24)
        pale = v.material("Roller display pale",(.56,.78,.85),roughness=.47,emission=.16)
        box(root,"Road roller display active area",(.282,-.382,1.930),(.168,.065,.006),screen,.0015)
        # A standby diagram of the drum and rear axle faces the operator.
        box(root,"Display drum",(.272,-.396,1.934),(.034,.009,.003),cyan,.001)
        box(root,"Display chassis",(.272,-.382,1.934),(.018,.014,.003),pale,.001)
        for side in (-1,1):
            box(root,"Display rear tire",(.272+side*.012,-.370,1.934),
                (.007,.010,.003),cyan,.001)
        box(root,"Display divider",(.308,-.382,1.934),(.002,.047,.003),pale,.0005)
        for index in range(3):
            box(root,"Display standby indicator",(.329,-.398+index*.014,1.934),
                (.021-index*.004,.004,.003),cyan if index == 0 else pale,.0005)
        for x in (.238,.282,.326):
            box(root,"Display soft key",(x,-.334,1.929),(.026,.010,.005),STEEL,.001)
        for x in (-.74,.74):
            for y in (-.63,.69):
                beam(root,"Cab structural pillar",(x,y,1.32),(x*.91,y+.11,3.03),.075,v.DARK)
            box(root,"Side glazing",(x*.95,.11,2.10),(.035,1.22,1.58),v.GLASS_HI,.012)
            # Keep the glazed door outline legible through the cab reflections.
            door_x = math.copysign(.721, x)
            for y in (-.484,.704):
                box(root,"Cab door upright seal",(door_x,y,2.1),(.029,.032,1.56),v.BLACK,.006)
            for z in (1.334,2.866):
                box(root,"Cab door horizontal seal",(door_x,.11,z),(.028,1.15,.036),v.BLACK,.006)
            side = math.copysign(1, x)
            box(root,"Cab door latch recess",(side*.728,.415,1.595),(.038,.24,.093),v.DARK,.013)
            for y in (.341,.489):
                box(root,"Cab door handle post",(side*.758,y,1.595),(.039,.039,.043),STEEL,.007)
            box(root,"Cab door pull",(side*.783,.415,1.595),(.027,.174,.034),STEEL,.008)
            for z in (1.52,2.55):
                box(root,"Cab door hinge",(side*.752,-.504,z),(.063,.066,.081),v.DARK,.011)
            step_x = x*1.26
            box(root,"Step support",(step_x,.47,.99),(.10,.10,.55),v.DARK,.014)
            for z in (.76,.99,1.22):
                box(root,"Cab access step",(step_x,.32,z),(.37,.45,.07),STEEL,.015)
                for rib in (-.13,-.04,.05,.14):
                    box(root,"Access step grip",(step_x,.32+rib,z+.038),
                        (.29,.026,.014),v.DARK,.004)
            v.pipe("Cab access grab handle",[(x,-.54,1.52),(x*1.23,-.54,1.59),
                   (x*1.23,-.52,2.24),(x,-.52,2.31)],.024,v.DARK,root)
        for y in (-.60,.72):
            box(root,"Cab end glazing",(0,y,2.13),(1.38,.038,1.53),v.GLASS_HI,.012)
        box(root,"Windscreen wiper mounting pad",(-.42,-.624,1.43),
            (.111,.031,.087),v.DARK,.013)
        beam(root,"Windscreen wiper spindle",(-.42,-.619,1.43),(-.42,-.668,1.43),
             .026,STEEL)
        v.pipe("Windscreen wiper arm",[(-.42,-.664,1.43),(-.27,-.67,1.54),
               (.12,-.665,1.64)],.013,v.DARK,root)
        beam(root,"Windscreen wiper blade frame",(-.138,-.648,1.591),(.46,-.648,1.711),
             .016,v.DARK)
        beam(root,"Windscreen wiper rubber edge",(-.138,-.632,1.591),(.46,-.632,1.711),
             .009,v.BLACK)
        box(root,"Cab roof",(0,.10,3.06),(1.64,1.60,.15),color,.053)
        for side in (-1,1):
            box(root,"Roof work lamp bracket",(side*.56,-.633,2.947),
                (.094,.088,.116),STEEL,.013)
            lamp = bpy.data.objects.new("Front work lamp",None)
            bpy.context.collection.objects.link(lamp)
            lamp.parent = root
            box(lamp,"Lamp housing",(0,0,0),(.204,.113,.132),v.DARK,.018)
            box(lamp,"Lamp lens",(0,-.067,0),(.166,.015,.087),v.HEADLAMP,.005)
            lamp.location = (side*.56,-.693,2.886)
            lamp.rotation_euler.x = .62
        mirror_glass = v.material("Roller mirror glass", (.39, .50, .54), .14, .78)
        for side in (-1, 1):
            box(root, "Mirror pillar mount", (side*.684,-.544,2.77),
                (.085,.12,.17), v.DARK, .012)
            v.pipe("Folded mirror arm", [(side*.70,-.558,2.78),
                   (side*.84,-.64,2.78), (side*1.04,-.64,2.71),
                   (side*1.04,-.64,2.60)], .023, v.DARK, root)
            box(root, "Mirror swivel", (side*1.04,-.622,2.60),
                (.078,.073,.082), STEEL, .015)
            box(root, "Mirror housing", (side*1.04,-.603,2.55),
                (.235,.096,.324), v.DARK, .036)
            box(root, "Mirror glass", (side*1.04,-.552,2.55),
                (.196,.012,.282), mirror_glass, .004)
        beacon(root,(.56,.59,3.16))
        filename = "road_roller.glb"
    else:
        drum(root,"FrontDrum",-.97,.415,1.20,color,-1)
        drum(root,"RearDrum",.93,.415,1.20,color,1)
        for side in (-1,1):
            box(root,"Tandem rear reflector mount",(side*.525,1.450,.706),
                (.143,.019,.060),v.DARK,.009)
            box(root,"Tandem rear reflector lens",(side*.525,1.463,.706),
                (.118,.012,.040),v.TAIL_LAMP,.005)
        box(root,"Tandem front frame",(0,-.589,.78),(1.22,.942,.31),v.DARK,.060)
        box(root,"Tandem rear frame",(0,.594,.78),(1.22,.932,.31),v.DARK,.060)
        filler_x, filler_y = .34, .87
        v.cylinder("Water tank filler neck",(filler_x,filler_y,.953),
                   .072,.045,STEEL,False,24,root)
        cap_blue = v.material("Water cap blue",(.045,.23,.49),.22,.34)
        v.cylinder("Blue water filler cap",(filler_x,filler_y,.981),
                   .075,.035,cap_blue,False,24,root)
        for rib in range(12):
            angle = rib*math.tau/12
            grip = box(root,"Water cap grip rib",
                       (filler_x+.073*math.cos(angle),filler_y+.073*math.sin(angle),.981),
                       (.012,.016,.029),cap_blue,.003)
            grip.rotation_euler.z = angle
        box(root,"Water cap grip",(filler_x,filler_y,1.005),
            (.105,.019,.016),v.DARK,.004)
        for z in (.682,.871):
            box(root,"Articulation clevis plate",(0,.004,z),(.46,.48,.068),color,.021)
        v.cylinder("Articulation pivot pin",(0,.004,.773),.084,.247,STEEL,False,24,root)
        v.cylinder("Articulation bearing cap",(0,.004,.923),.117,.041,v.DARK,False,24,root)
        seal_rubber = v.material("Articulation seal rubber",(.024,.027,.028),roughness=.86)
        v.cylinder("Articulation thrust collar",(0,.004,.822),.115,.030,STEEL,False,32,root)
        v.cylinder("Articulation dust seal",(0,.004,.801),.103,.020,seal_rubber,False,32,root)
        v.cylinder("Articulation upper cap plug",(0,.004,.947),.026,.018,STEEL,False,6,root)
        for side in (-1,1):
            barrel_start = Vector((side*.442,-.26,.742))
            gland = Vector((side*.392,.049,.742))
            rod_end = Vector((side*.335,.25,.742))
            for name, start, end, radius, finish in (
                ("Steering cylinder barrel",barrel_start,gland,.047,v.DARK),
                ("Steering cylinder rod",gland,rod_end,.024,STEEL),
            ):
                part = v.cylinder(name,(start+end)*.5,radius,(end-start).length,finish,False,16,root)
                part.rotation_euler = (end-start).to_track_quat('Z','Y').to_euler()
            rod_axis = (rod_end-gland).normalized()
            for name, shift, radius, depth, finish, segments in (
                ("Steering gland retaining collar",-.009,.053,.041,STEEL,24),
                ("Steering rod wiper",.019,.034,.018,seal_rubber,24),
            ):
                part = v.cylinder(name,gland+rod_axis*shift,radius,depth,finish,False,segments,root)
                part.rotation_euler = rod_axis.to_track_quat('Z','Y').to_euler()
            for at in (barrel_start,rod_end):
                box(root,"Steering cylinder clevis",at,(.125,.126,.112),color,.017)
                v.cylinder("Steering clevis pin",at,.027,.134,STEEL,False,12,root)
        box(root,"Tandem engine hood",(0,-.65,.97),(1.17,1.03,.47),color,.10)
        for side in (-1,1):
            box(root,"Engine service panel seal",(side*.584,-.666,.978),(.018,.73,.265),v.DARK,.008)
            box(root,"Engine service panel",(side*.594,-.666,.978),(.016,.70,.237),color,.007)
            box(root,"Cooling grille recess",(side*.603,-.735,.985),(.014,.47,.151),v.DARK,.006)
            for slat in range(6):
                box(root,"Cooling grille slat",(side*.614,-.735,.925+slat*.024),
                    (.013,.428,.009),STEEL,.003)
            box(root,"Service panel catch",(side*.607,-.380,.985),(.015,.068,.045),v.DARK,.007)
        for x in (-.62,.62):
            for y in (-.86,.66):
                box(root,"Drum spray guard",(x,y,.83),(.12,.41,.14),color)
        for end, y in (("Front", -1.28), ("Rear", 1.24)):
            inward = 1 if y < 0 else -1
            v.cylinder(end + " spray bar",(0,y,.79),.022,1.35,STEEL,True,16,root)
            for x in (-.68,.68):
                box(root,end + " spray bar bracket",(x,y,.705),(.080,.090,.19),v.DARK,.012)
                v.cylinder(end + " spray bar cap",(x,y,.79),.032,.046,v.DARK,True,12,root)
            for x in (-.45,-.15,.15,.45):
                v.cylinder(end + " spray nozzle union",(x,y,.771),.031,.029,STEEL,False,6,root)
                v.cylinder(end + " spray nozzle",(x,y,.748),.024,.029,AMBER,False,12,root)
                v.cylinder(end + " spray nozzle tip",(x,y,.732),.011,.010,v.DARK,False,12,root)
            v.cylinder(end + " spray hose coupling",(.53,y,.82),.029,.035,STEEL,False,12,root)
            v.pipe(end + " spray feed hose",[
                (.53,y,.833),(.53,y+inward*.05,.87),(.53,y+inward*.15,.88),
                (.52,y+inward*.25,.85),(.51,y+inward*.33,.81),
            ], .014, v.RUBBER, root)
            clamp_y = y + inward*.25
            box(root,end + " spray hose mounting tab",(.52,clamp_y,.865),
                (.13,.062,.025),v.DARK,.006)
            v.cylinder(end + " spray hose clamp",(.52,clamp_y,.85),
                       .018,.020,STEEL,False,16,root).rotation_euler.x = math.pi*.5
            v.cylinder(end + " spray hose tab bolt",(.566,clamp_y,.881),
                       .009,.009,STEEL,False,6,root)
        for side in (-1,1):
            box(root,"Tandem access step hanger",(side*.586,.290,.688),
                (.094,.27,.25),v.DARK,.018)
            for y in (.181,.399):
                beam(root,"Access step diagonal brace",
                     (side*.572,y,.711),(side*.742,y,.557),.036,v.DARK)
                v.cylinder("Access step hanger bolt",(side*.638,y,.728),
                                  .014,.016,STEEL,True,6,root)
            box(root,"Tandem access step tread",(side*.677,.290,.566),
                (.246,.312,.058),STEEL,.013)
            for y in (.188,.256,.324,.392):
                box(root,"Tandem step grip",(side*.677,y,.598),
                    (.199,.023,.012),v.DARK,.004)
            v.pipe("Tandem access grab rail",[
                (side*.59,.72,1.14),(side*.603,.61,1.18),(side*.603,.43,1.18),
                (side*.603,.37,1.14),(side*.59,.37,.937),
            ],.023,STEEL,root)
        seat(root,0,.45,.99,suspension=False)
        for side in (-1, 1):
            rail_x = side*.154
            box(root,"Seat slide lower rail",(rail_x,.45,.951),(.078,.48,.034),STEEL,.007)
            box(root,"Seat slide upper rail",(rail_x,.432,.975),(.053,.43,.021),v.DARK,.006)
            for y in (.224,.676):
                v.cylinder("Seat rail floor bolt",(rail_x,y,.974),.014,.016,
                           STEEL,axis_x=False,vertices=6,root=root)
        suspension_rubber = v.material("Tandem seat suspension rubber",(.028,.031,.033),roughness=.87)
        bellows_rings = []
        section = [
            (math.copysign(math.sqrt(abs(math.cos(angle))),math.cos(angle)),
             math.copysign(math.sqrt(abs(math.sin(angle))),math.sin(angle)))
            for angle in (math.tau*i/32 for i in range(32))
        ]
        for z, half_width in (
            (.980,.185),(.986,.191),(.991,.190),(.997,.176),
            (1.005,.191),(1.011,.190),(1.019,.175),
            (1.027,.190),(1.033,.189),(1.041,.174),
            (1.049,.189),(1.055,.188),(1.063,.173),
            (1.071,.187),(1.079,.185),(1.092,.179),
        ):
            bellows_rings.append([(half_width*x,.436+(half_width+.021)*y,z)
                                  for x,y in section])
        bellows = v.profile_loft("Tandem seat suspension bellows",bellows_rings,
                                 suspension_rubber,root,unwrap=True)
        for face in bellows.data.polygons[:-2]:
            face.use_smooth = True
        v.pipe("Seat slide release handle",[(.15,.237,.988),(.15,.168,.987),(.092,.149,.998)],
               .011,STEEL,root)
        panel_x = .235
        box(root,"Tandem switch pod",(panel_x,-.10,1.289),(.154,.236,.127),v.DARK,.018)
        box(root,"Tandem switch face",(panel_x,-.10,1.355),(.126,.207,.012),STEEL,.004)
        for row in (-.148,-.105):
            for x in (panel_x-.027,panel_x+.027):
                box(root,"Tandem rocker switch",(x,row,1.369),(.037,.028,.021),v.BLACK,.004)
        v.cylinder("Tandem stop button collar",(panel_x,-.021,1.367),
                   .030,.019,AMBER,axis_x=False,vertices=20,root=root)
        v.cylinder("Tandem red stop button",(panel_x,-.021,1.387),
                   .022,.024,v.material("Stop button red", (.70,.025,.02), .52, .03),axis_x=False,vertices=20,root=root)
        # The drive lever sits beside the seat and reaches the driver's free hand.
        lever_x = -.318
        tandem_control_marks(root,panel_x,lever_x)
        box(root,"Travel control console",(lever_x,.192,1.164),(.172,.279,.265),v.DARK,.024)
        box(root,"Travel lever gate",(lever_x,.191,1.30),(.122,.174,.028),STEEL,.009)
        box(root,"Travel lever slot",(lever_x,.191,1.317),(.034,.143,.014),v.BLACK,.006)
        stem = box(root,"Travel control stem",(lever_x,.157,1.3935),(.018,.018,.169),STEEL,.006)
        stem.rotation_euler.x = math.atan2(.062,.157)
        grip_material = v.material("Tandem overmoulded grip",(.032,.036,.038),roughness=.81)
        grip_sections = []
        for offset,width,height in (
            (-.060,.019,.018),(-.055,.025,.023),(-.042,.029,.026),
            (-.022,.028,.025),(.014,.028,.025),(.038,.029,.026),
            (.055,.025,.023),(.060,.020,.019),
        ):
            grip_sections.append([
                (lever_x+offset,.123+width*math.cos(angle),1.476+height*math.sin(angle))
                for angle in (math.tau*i/24 for i in range(24))
            ])
        grip = v.profile_loft("Travel control grip",grip_sections,grip_material,root,unwrap=True)
        grip.data.materials.append(v.DARK)
        for face in grip.data.polygons[:-2]:
            face.use_smooth = True
            if face.index < 24 or face.index >= 6*24:
                face.material_index = 1
        box(root,"Travel control thumb button",(lever_x+.060,.120,1.476),(.020,.028,.026),AMBER,.006)
        box(root,"Dashboard housing",(0,-.197,1.285),(.312,.152,.105),v.DARK,.015)
        box(root,"Dashboard display bezel",(0,-.194,1.343),(.188,.088,.024),v.BLACK,.008)
        screen = v.material("Tandem status LCD",(.012,.035,.045),roughness=.36)
        box(root,"Dashboard status display",(0,-.194,1.358),(.143,.056,.009),screen,.003)
        cyan = v.material("Tandem LCD cyan",(.06,.68,.83),roughness=.47,emission=.24)
        pale = v.material("Tandem LCD pale",(.56,.78,.85),roughness=.47,emission=.16)
        # Static twin-drum diagram and standby indicators.
        for y in (-.210,-.178):
            box(root,"Tandem LCD drum",(-.028,y,1.363),(.038,.009,.003),cyan,.0007)
        box(root,"Tandem LCD chassis",(-.028,-.194,1.363),(.015,.018,.003),pale,.0007)
        box(root,"Tandem LCD divider",(.005,-.194,1.363),(.003,.042,.003),pale,.0005)
        for index in range(3):
            box(root,"Tandem LCD indicator",(.036,-.207+index*.013,1.363),
                (.026-index*.004,.004,.003),cyan if index == 0 else pale,.0005)
        for x in (-.045,0,.045):
            box(root,"Tandem LCD soft key",(x,-.157,1.356),(.023,.011,.007),STEEL,.0015)
        for x in (-.10,.10):
            box(root,"Dashboard status indicator",(x,-.194,1.344),(.019,.028,.014),AMBER,.004)
        wheel_center = Vector((0,-.014,1.52))
        wheel_lateral = Vector((1,0,0))
        wheel_depth = Vector((0,-.889,.458))
        rim = [wheel_center + .175*(wheel_lateral*math.cos(angle*math.tau/36)
                                   + wheel_depth*math.sin(angle*math.tau/36))
               for angle in range(37)]
        normal = wheel_lateral.cross(wheel_depth)
        bpy.ops.mesh.primitive_torus_add(major_segments=36,minor_segments=12,
            major_radius=.175,minor_radius=.018,location=wheel_center,
            rotation=normal.to_track_quat("Z", "Y").to_euler())
        wheel_rim = bpy.context.object
        wheel_rim.name = "Tandem steering wheel rim"
        wheel_rim.parent = root
        wheel_rim.data.materials.append(v.BLACK)
        for face in wheel_rim.data.polygons:
            face.use_smooth = True
        beam(root,"Steering column",(0,-.08,1.34),wheel_center,.066,v.DARK)
        for index in (3,15,27):
            beam(root,"Steering wheel spoke",wheel_center,rim[index],.025,v.DARK)
        box(root,"Steering wheel hub",wheel_center,(.091,.084,.048),v.DARK,.013)
        hoop_path = [Vector((x,.72,z)) for x,z in (
            (-.59,1.81),(-.59,2.43),(-.577,2.496),(-.518,2.592),
            (-.463,2.650),(-.410,2.670),(.410,2.670),(.463,2.650),
            (.518,2.592),(.577,2.496),(.59,2.43),(.59,1.81),
        )]
        hoop_rings = []
        for index, centre in enumerate(hoop_path):
            tangent = (hoop_path[min(index+1,len(hoop_path)-1)] -
                       hoop_path[max(index-1,0)]).normalized()
            cross = Vector((-tangent.z,0,tangent.x))
            hoop_rings.append([
                centre + .051 * (cross*math.cos(angle) + Vector((0,math.sin(angle),0)))
                for angle in (math.tau*i/16 for i in range(16))
            ])
        v.profile_loft("Rollover hoop",hoop_rings,v.DARK,root,unwrap=True)
        for side in (-1,1):
            x = side*.59
            box(root,"Rollover base plate",(x,.72,.940),(.190,.208,.041),v.DARK,.009)
            for offset in (-.072,.072):
                v.cylinder("Rollover base bolt",(x-side*.066,.72+offset,.967),
                           .014,.016,STEEL,False,6,root)
            v.cylinder("Rollover lower post",(x,.72,1.364),
                       .051,.828,v.DARK,False,24,root)
            for offset in (-.059,.059):
                box(root,"Rollover hinge clevis",(x+offset,.72,1.795),
                    (.027,.151,.208),color,.012)
            v.cylinder("Rollover hinge pivot",(x,.72,1.830),
                       .024,.164,STEEL,True,20,root)
            v.cylinder("Rollover locking pin",(x,.764,1.752),
                       .018,.159,STEEL,True,16,root)
        for end, facing, x, y, z in (("Front", -1, .42, -1.169, 1.02),
                                     ("Rear", 1, .59, .785, 1.42)):
            for side in (-1,1):
                lamp = bpy.data.objects.new(end + " work lamp", None)
                bpy.context.collection.objects.link(lamp)
                lamp.parent = root
                box(lamp,"Lamp housing",(0,0,0),(.174,.115,.106),v.DARK,.018)
                box(lamp,"Lamp lens",(0,facing*.059,0),(.144,.012,.077),v.HEADLAMP,.004)
                lamp.location = (side*x,y,z)
                lamp.rotation_euler.x = -facing*.18
        beacon(root,(0,.72,2.73))
        filename = "tandem_roller.glb"
    v.export_vehicle(root,filename)


if "--road-roller-only" in sys.argv:
    roller(True)
elif "--tandem-roller-only" in sys.argv:
    roller(False)
else:
    paver()
    if "--paver-only" not in sys.argv:
        roller(True)
        roller(False)
