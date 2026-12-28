"""Build the track-focused V12 supercar with a fixed carbon wing."""
import math
import subprocess
from tempfile import TemporaryDirectory
import bmesh
from pathlib import Path
import sys
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body
from build_reference_vehicles import interpolated_sections

ROOT = Path(__file__).resolve().parents[1]
bpy = v.bpy


def build():
    v.clear_scene()
    root = bpy.data.objects.new("Lamborgini Aventaro", None)
    bpy.context.collection.objects.link(root)
    paint = v.material("Copper orange clear-coated paint", (.82,.117,.018), .08,.31)
    paint_shader = next(node for node in paint.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    paint_shader.inputs["Coat Weight"].default_value = .58
    paint_shader.inputs["Coat Roughness"].default_value = .17
    glass = v.material("Graphite tinted canopy", (.027,.054,.072), .21,.19)
    carbon = v.material("Satin carbon trim", (.022,.025,.029), .0,.47)
    tail = v.material("Red light pipes", (.66,.012,.023), .12,.29)
    silver = v.material("Dark forged alloy", (.17,.19,.20), .64,.32)

    def box(name, pos, dimensions, finish, bevel=.018):
        return v.cube(name,pos,dimensions,finish,min(bevel,min(dimensions)*.35),root,
                      bevel_segments=1 if name.startswith(("Front grille", "Rear Y", "Engine cooling", "Side intake")) else 3)

    def profile(y, width, bottom, shoulder, centre):
        outline = [(0,centre),(.31,centre+.003),(.60,.54*centre+.46*shoulder),
                   (.85,shoulder+.008),(.93,shoulder-.015),(.982,shoulder-.049),
                   (1,shoulder-.089),(.992,bottom+.085),(.942,bottom+.025),
                   (.82,bottom)]
        return [(x*width,y,z) for x,z in outline] + [
            (-x*width,y,z) for x,z in reversed(outline[1:])
        ]

    sections = [
        profile(*station) for station in [
            (-2.39,.833,.15,.395,.439),(-2.36,.898,.14,.417,.451),
            (-2.23,.973,.14,.486,.487),(-1.99,1.005,.148,.564,.520),
            (-1.72,1.019,.155,.643,.554),(-1.56,1.034,.158,.744,.579),
            (-1.35,1.042,.16,.770,.592),(-1.14,1.025,.165,.732,.615),
            (-.85,.985,.17,.644,.649),(-.32,.977,.17,.650,.673),
            (.30,.982,.17,.709,.704),(.82,1.047,.175,.815,.751),
            (1.35,1.055,.18,.823,.744),(1.80,1.039,.185,.757,.742),
            (2.16,1.007,.205,.735,.731),(2.32,.952,.235,.698,.709),
            (2.38,.872,.251,.657,.693),
        ]
    ]
    shell = v.profile_loft("Formed wedge and flared haunches",
                          list(interpolated_sections(sections,4)),paint,root)

    def radiator_intake(side):
        corners=[(.185,.326),(.432,.657),(.874,.732),(.795,.504),(.645,.322)]
        aperture=[]
        for index,(y,z) in enumerate(corners):
            rear=corners[index-1]
            front=corners[(index+1)%len(corners)]
            a=(.86*y+.14*rear[0],.86*z+.14*rear[1])
            b=(.86*y+.14*front[0],.86*z+.14*front[1])
            for step in range(5):
                t=step/4
                aperture.append(((1-t)**2*a[0]+2*t*(1-t)*y+t*t*b[0],
                                 (1-t)**2*a[1]+2*t*(1-t)*z+t*t*b[1]))
        rim=[]
        for scale,depth in ((1.09,-.010),(1.075,.008),(1.01,.012),(.963,-.004),(.984,-.026)):
            ring=[]
            for y,z in aperture:
                y=.65+(y-.65)*scale
                z=.477+(z-.477)*scale
                hit,point,_,_=shell.ray_cast((side*2,y,z),(-side,0,0))
                if not hit:
                    raise ValueError(f"Side intake misses body at {y:.3f}, {z:.3f}")
                ring.append((point.x+side*depth,y,z))
            rim.append(ring)
        edge_count=len(aperture)
        faces=[]
        for ring_index in range(len(rim)):
            row=ring_index*edge_count
            next_row=((ring_index+1)%len(rim))*edge_count
            for index in range(edge_count):
                following=(index+1)%edge_count
                faces.append((row+index,row+following,next_row+following,next_row+index))
        mesh=bpy.data.meshes.new("Side radiator intake surround")
        mesh.from_pydata([point for ring in rim for point in ring],[],faces)
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(carbon)
        trim=bpy.data.objects.new(mesh.name,mesh)
        bpy.context.collection.objects.link(trim)
        trim.parent=root
        for face in mesh.polygons:
            face.use_smooth=True
        unwrap_body(trim)
        cutter=v.profile_loft("Side radiator intake cutter",
            [[(side*x,y,z) for y,z in aperture] for x in (.865,1.20)],carbon,root)
        opening=shell.modifiers.new("Recessed side radiator duct","BOOLEAN")
        opening.object=cutter
        opening.material_mode="TRANSFER"
        bpy.context.view_layer.objects.active=shell
        bpy.ops.object.modifier_apply(modifier=opening.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

        for y in (.478,.570,.662):
            edges=[]
            for (ay,az),(by,bz) in zip(aperture,aperture[1:]+aperture[:1]):
                if min(ay,by)<=y<max(ay,by):
                    edges.append(az+(bz-az)*(y-ay)/(by-ay))
            lower,upper=sorted(edges)
            box("Side intake duct vane",(side*.914,y,(lower+upper)*.5),
                (.104,.021,upper-lower-.015),carbon,.005)

    # The centre opening tapers towards the splitter, leaving two painted webs.
    throat = [(-.335,.322),(.335,.322),(.259,.194),(-.259,.194)]
    cutter = v.profile_loft("Lower cooling duct cutter", [
        [(x,y,z) for x,z in throat] for y in (-2.52,-2.253)
    ], carbon, root)
    opening = shell.modifiers.new("Centre cooling duct", "BOOLEAN")
    opening.object = cutter
    opening.material_mode = "TRANSFER"
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.modifier_apply(modifier=opening.name)
    bpy.data.objects.remove(cutter, do_unlink=True)

    grille = v.material("Painted radiator grille",(.070,.075,.079),.33,.44)
    for z, width in ((.224,.558),(.260,.606),(.296,.645)):
        box("Front grille crossbar", (0,-2.291,z), (width,.021,.010), grille,.003)
    for side in (-1,1):
        for y, radius in ((-1.355,.335),(1.345,.353)):
            front = y < 0
            bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=radius+.032,
                                               depth=.42 if front else .57,
                                               location=(side*(.936 if front else .93),y,radius),
                                               rotation=(0,math.pi/2,0))
            cutter = bpy.context.object
            arch = shell.modifiers.new("Wheel clearance","BOOLEAN")
            arch.object = cutter
            bpy.context.view_layer.objects.active = shell
            bpy.ops.object.modifier_apply(modifier=arch.name)
            bpy.data.objects.remove(cutter,do_unlink=True)
            pivot = bpy.data.objects.new("Wheel pivot",None)
            bpy.context.collection.objects.link(pivot)
            pivot.parent=root
            v.cylinder("Low profile tire",(0,0,0),radius,.245,v.RUBBER,vertices=48,root=pivot)
            v.cylinder("Forged rim",(side*.122,0,0),radius*.78,.035,silver,vertices=40,root=pivot)
            v.cylinder("Inset rim barrel",(side*.143,0,0),radius*.64,.018,carbon,vertices=40,root=pivot)
            for index in range(10):
                a=index*math.tau/10
                spoke=v.cube("Tapered spoke",(side*.159,.139*math.sin(a),.139*math.cos(a)),
                             (.026,.025,.201),silver,.006,pivot,bevel_segments=1)
                spoke.rotation_euler.x=-a
            v.cylinder("Wheel centre cap",(side*.166,0,0),.059,.028,silver,vertices=24,root=pivot)
            pivot.location=(side*.88,y,radius)
        sill=box("Carbon side sill",(side*.976,-.015,.222),(.096,1.89,.075),carbon)
        sill.rotation_euler.z=-side*.018
        radiator_intake(side)
        # Sweep the sill up into the rear shoulder along the trailing duct edge.
        blade = []
        for y, x, low, high in [
            (-.88,.97,.252,.291),(-.36,.975,.248,.303),(.18,.989,.245,.312),
            (.585,1.03,.256,.32),(.686,1.045,.276,.346),
            (.81,1.058,.387,.576),(.892,1.051,.574,.729),(.962,1.034,.712,.759)
        ]:
            blade.append([(side*(x+dx),y,z) for dx,z in [
                (-.06,low),(.012,low),(.037,low+.014),(.021,high),(-.06,high)]])
        v.profile_loft("Rising intake buttress", blade, paint, root, unwrap=True)
        box("Mirror stalk",(side*.857,-.62,.804),(.384,.072,.076),carbon)
        mirror=box("Angular side mirror",(side*1.038,-.62,.832),(.265,.14,.09),paint)
        mirror.rotation_euler.z=side*.31
        # A blind duct leaves a dark back wall behind the grille.
        mouth = [(.323,.205),(.421,.377),(.75,.380),(.855,.295),(.785,.205)]
        cutter = v.profile_loft("Front duct cutter", [
            [(side*x,y,z) for x,z in mouth] for y in (-2.52,-2.208)
        ], carbon, root)
        duct = shell.modifiers.new("Front radiator duct","BOOLEAN")
        duct.object = cutter
        duct.material_mode = "TRANSFER"
        bpy.context.view_layer.objects.active = shell
        bpy.ops.object.modifier_apply(modifier=duct.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

        for z, left, right in ((.253,.350,.797),(.296,.377,.824),(.339,.406,.788)):
            box("Front grille crossbar",(side*(left+right)*.5,-2.246,z),
                (right-left+.028,.023,.013),grille,.003)
        for x in (.46,.52,.58,.64,.70,.76):
            box("Front grille upright",(side*x,-2.253,.296),(.011,.022,.111),grille,.003)
        # Sample the original fender so the lamp follows the compound slope.
        def lamp_surface(x,y,offset):
            hit,point,_,_=shell.ray_cast((side*x,y,1.3),(0,0,-1))
            if not hit:
                raise ValueError(f"Headlamp sample misses fender at {x}, {y}")
            return (side*x,y,point.z+offset)

        lamp_rows = [
            (-2.315,.574,.811),(-2.282,.540,.843),(-2.18,.570,.877),
            (-2.02,.629,.900),(-1.87,.708,.913),(-1.81,.778,.897),
        ]
        housing = []
        for y,left,right in lamp_rows:
            across = [left+(right-left)*i/6 for i in range(7)]
            housing.append([lamp_surface(x,y,.012) for x in across] +
                           [lamp_surface(x,y,-.022) for x in reversed(across)])
        lamp = v.profile_loft("Fender-following headlamp housing",housing,carbon,root,close_ends=False)
        caps = bmesh.new()
        caps.from_mesh(lamp.data)
        caps.verts.ensure_lookup_table()
        # Bridge matching top and bottom samples instead of triangulating a thin n-gon.
        for start in (0,(len(housing)-1)*len(housing[0])):
            for i in range(6):
                caps.faces.new([caps.verts[start+j] for j in (i,i+1,12-i,13-i)])
        bmesh.ops.recalc_face_normals(caps,faces=caps.faces)
        caps.to_mesh(lamp.data)
        caps.free()
        unwrap_body(lamp)

        # One connected guide gives the three branches a clean central junction.
        guide = [(.617,-2.253),(.632,-2.264),(.704,-2.177),
                 (.772,-2.245),(.788,-2.230),(.718,-2.158),
                 (.814,-1.906),(.797,-1.899),(.702,-2.147)]
        v.profile_loft("Continuous headlamp Y light guide",[
            [lamp_surface(x,y,lift) for x,y in guide] for lift in (.005,.026)
        ],v.HEADLAMP,root,unwrap=True)
        box("Rear lamp housing",(side*.665,2.351,.615),(.484,.124,.135),carbon)
        for offset in (-.136,0,.136):
            x = side*(.665+offset)
            for sign in (-1,1):
                pipe=box("Rear Y light pipe",(x-side*.016,2.420,.615+sign*.019),
                         (.016,.021,.058),tail)
                pipe.rotation_euler.y=-side*sign*.76
            box("Rear Y light stem",(x+side*.043,2.419,.615),(.094,.024,.015),tail)
        for index in range(3):
            y = 1.29 + index*.21
            # Rake the outer ends back over the shoulders, leaving the spine clear.
            v.profile_loft("Engine cooling louvre", [
                [(side*x,y+dy,h-.052),(side*x,y+dy+.095,h-.052),
                 (side*x,y+dy+.09,h),(side*x,y+dy,h+.01)]
                for x,dy,h in [(.092+index*.034,0,.777),(.34,-.025,.80),
                               (.60,.096,.817),(.677,.155,.827)]
            ],carbon,root,unwrap=True)

    # Open the body between the bulkheads while keeping the exterior sill skins.
    cutter = box("Passenger compartment cutter",(0,-.083,.733),(1.389,1.457,.896),carbon,.060)
    footwell = shell.modifiers.new("Passenger cell and footwells","BOOLEAN")
    footwell.object = cutter
    footwell.solver = "EXACT"
    footwell.material_mode = "TRANSFER"
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.modifier_apply(modifier=footwell.name)
    bpy.data.objects.remove(cutter,do_unlink=True)

    bm=bmesh.new()
    bm.from_mesh(shell.data)
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    for face in bm.faces:
        if shell.data.materials[face.material_index]==carbon:
            face.smooth=False
    bm.to_mesh(shell.data)
    bm.free()
    unwrap_body(shell)

    def canopy_section(y,width,bottom,top):
        height = top-bottom
        shape = [(0,top),(.27,top-.008*height),(.57,top-.023*height),
                 (.74,top-.059*height),(.84,top-.144*height),
                 (.97,bottom+.081*height),(1,bottom)]
        return [(x*width,y,z) for x,z in shape] + [
            (-x*width,y,z) for x,z in reversed(shape[1:])
        ]

    cabin_sections = [canopy_section(*station) for station in (
        (-.99,.73,.647,.665),(-.90,.711,.653,.752),(-.61,.683,.676,1.004),
        (-.37,.646,.690,1.112),(-.12,.644,.697,1.137),(.18,.647,.708,1.135),
        (.40,.660,.716,1.106),(.67,.675,.728,.972),(.98,.677,.738,.832),
        (1.20,.666,.743,.779),
    )]
    canopy_rows = list(interpolated_sections(cabin_sections,4))
    cabin = v.profile_loft("Curved glasshouse and roof", canopy_rows,glass,root,unwrap=True)
    # Continue the roof rails down the windscreen into the front wings.
    for side in (-1, 1):
        rail = []
        for row in canopy_rows:
            x,y,z = row[4]
            if y > .93:
                break
            rail.append([(side*(x+dx),y,z+dz) for dx,dz in [
                (-.034,-.025),(-.038,.016),(-.010,.026),(.024,.012),(.030,-.035)]])
        v.profile_loft("Swept canopy rail", rail, carbon, root, unwrap=True)
    cabin.data.materials.append(paint)
    for face in cabin.data.polygons:
        if all(abs(cabin.data.vertices[index].co.x)<.49 and
               -.45<cabin.data.vertices[index].co.y<.46 for index in face.vertices):
            face.material_index=1
    next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .46
    glass.surface_render_method = 'DITHERED'
    glass.use_backface_culling = True
    canopy = bmesh.new()
    canopy.from_mesh(cabin.data)
    canopy.faces.ensure_lookup_table()
    stride = len(cabin_sections[0])
    underside = (stride-1)//2
    bmesh.ops.delete(canopy,geom=[face for face in canopy.faces
        if face.index % stride == underside or face.index >= len(canopy.faces)-2],
        context='FACES_ONLY')
    canopy.to_mesh(cabin.data)
    canopy.free()

    leather = v.material("Aventaro soft black upholstery",(.040,.035,.038),.0,.62)
    insert = v.material("Aventaro grained light seat panels",(.52,.38,.26),.0,.61)
    stitching = v.material("Aventaro warm orange stitching",(.58,.14,.045),.0,.72)
    console_glass = v.material("Aventaro charcoal screen glass",(.024,.043,.051),.17,.23)
    switch_metal = v.material("Aventaro satin switch metal",(.34,.36,.38),.74,.33)

    box("Aventaro carpet floor",(0,-.115,.298),(1.21,1.32,.031),leather)
    for x in (-.341,.341):
        box("Aventaro seat rail base",(x,.076,.343),(.277,.338,.073),carbon)
        box("Aventaro seat cushion",(x,.055,.403),(.367,.426,.081),leather,.045)
        box("Aventaro seat cushion insert",(x,.041,.44),(.240,.355,.020),insert,.008)
        for side in (-1,1):
            box("Aventaro seat side bolster",(x+side*.151,.055,.449),
                (.069,.402,.074),leather,.031)
        back = box("Aventaro reclining seat back",(x,.300,.602),(.366,.112,.370),leather,.042)
        back.rotation_euler.x = -.27
        pad = box("Aventaro seat back insert",(x,.248,.592),(.221,.032,.279),insert,.012)
        pad.rotation_euler.x = -.27
        box("Aventaro integral head restraint",(x,.347,.821),(.211,.090,.139),leather,.034)
        v.pipe("Aventaro inset piping",[
            (x-.101,.203,.491),(x-.101,.230,.584),(x-.101,.254,.673)
        ],.002,stitching,root)
    for side in (-1,1):
        rail = box("Aventaro angular interior door pull",(side*.642,.006,.568),
                   (.088,.365,.059),carbon,.017)
        rail.rotation_euler.z = side*.11

    dash = [
        [(x,y,z) for y,z in ((-.747,.617),(-.733,.730),(-.661,.780),
                            (-.538,.775),(-.463,.727),(-.485,.657))]
        for x in (-.627,-.57,-.41,-.24,0,.24,.41,.57,.627)
    ]
    v.profile_loft("Aventaro faceted instrument dashboard",dash,carbon,root,unwrap=True)
    box("Aventaro driver instrument binnacle",(.341,-.451,.786),(.253,.087,.107),leather,.018)
    box("Aventaro driver display glass",(.341,-.404,.783),(.215,.018,.070),
        console_glass,.006)
    bridge = box("Aventaro raised centre tunnel",(0,-.133,.459),(.235,.970,.293),
                 leather,.046)
    bridge.rotation_euler.x = -.12
    panel = box("Aventaro angled console surround",(0,-.341,.619),(.211,.385,.042),
                carbon,.012)
    panel.rotation_euler.x = -.35
    screen = box("Aventaro centre display glass",(0,-.427,.667),(.145,.147,.020),
                 console_glass,.007)
    screen.rotation_euler.x = -.35
    for x in (-.066,-.033,0,.033,.066):
        box("Aventaro console toggle",(x,-.274,.621),(.016,.039,.020),switch_metal,.004)
    ignition = v.material("Aventaro vermilion start guard",(.63,.017,.012),.08,.39)
    box("Aventaro guarded start switch",(0,-.198,.596),(.039,.052,.022),ignition,.004)

    steering = Vector((.341,-.263,.746))
    path = []
    for step in range(48):
        angle = math.tau*step/48
        rise = max(-.115,.140*math.sin(angle))
        path.append(steering+Vector((.145*math.cos(angle),-.35*rise,rise)))
    v.pipe("Steering wheel rim",path,.014,leather,root,closed=True)
    box("Steering wheel airbag pad",steering,(.116,.049,.077),carbon,.014)
    for side in (-1,1):
        box("Aventaro steering spoke",steering+Vector((side*.083,0,.007)),
            (.115,.030,.037),switch_metal,.006)
    box("Steering wheel lower spoke",steering+Vector((0,.027,-.068)),
        (.047,.027,.090),carbon,.006)
    box("Aventaro fixed steering column",(.341,-.363,.723),(.075,.187,.062),carbon,.016)
    for part in root.children:
        if part.type != 'CURVE':
            continue
        bpy.ops.object.select_all(action='DESELECT')
        part.select_set(True)
        bpy.context.view_layer.objects.active = part
        bpy.ops.object.convert(target='MESH')
        unwrap_body(bpy.context.object)

    # The foil is a Bob loft. All hardpoints below use the original wheelbase.
    with TemporaryDirectory() as work:
        source = Path(work) / "foil.obj"
        subprocess.run(["bob", "eval", "--out", str(source),
                        str(ROOT / "tools/supercar_wing.pipe")], check=True)
        bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
        wing = bpy.context.object
        wing.name = "Swept carbon airfoil"
        wing.parent = root
        wing.data.materials.clear()
        wing.data.materials.append(carbon)
        unwrap_body(wing)

    def across(name, xs, outline, finish=carbon):
        return v.profile_loft(name, [[(x,y,z) for y,z in outline] for x in xs],
                              finish, root, unwrap=True)

    def panel(name, outline, depth, finish=carbon):
        return v.profile_loft(name, [[(x,y,z) for x,z in outline] for y in depth],
                              finish, root, unwrap=True)

    across("Aero central spine", [-.034,.034],
           [(1.26,.714),(1.83,.824),(2.09,.99),(2.25,.99),(2.14,.696)])
    for side in (-1,1):
        across("Aero wing pedestal", [side*.543,side*.576],
               [(1.935,.68),(2.081,.945),(2.22,.993),(2.283,.99),(2.21,.69)])
        across("Aero end fence", [side*.927,side*.95],
               [(2.036,.955),(2.132,1.048),(2.28,1.052),(2.306,.937),(2.238,.912)])
        v.profile_loft("Aero lower cascade", [
            [(side*x,y,z),(side*x,y+.144,z+.021),(side*x,y+.146,z+.006),
             (side*x,y,z-.016)] for x,y,z in [(.555,2.1,.813),(.73,2.104,.861),(.94,2.12,.933)]
        ],carbon,root,unwrap=True)
        panel("Aero quarter outlet", [(side*x,z) for x,z in
              [(.42,.531),(.888,.552),(.847,.388),(.646,.349)]], [2.302,2.405])
        panel("Painted diffuser bridge", [(side*x,z) for x,z in
              [(0,.561),(.395,.561),(.647,.362),(.858,.394),(.865,.355),
               (.628,.311),(.382,.529),(0,.529)]], [2.37,2.422],paint)
        # Rising side blades wrap the outer corners of the split front lip.
        across("Aero splitter fin", [side*.853,side*.883],
               [(-2.405,.14),(-2.325,.219),(-2.128,.256),(-2.14,.15)])
        v.profile_loft("Aero splitter lip", [
            [(side*x,y,z),(side*x,y+.24,z),(side*x,y+.24,z+.038),(side*x,y,z+.03)]
            for x,y,z in [(0,-2.404,.135),(.37,-2.451,.129),(.79,-2.448,.135),
                          (.94,-2.27,.147),(.966,-2.12,.16)]
        ],carbon,root,unwrap=True)
    panel("Aero tail light bridge", [(-.45,.654),(.45,.654),(.405,.57),(-.405,.57)],
          [2.364,2.403])
    for side in (-1,1):
        for i in range(6):
            x = side*(.615+.039*i)
            across("Aero radiator vane", [x,x+side*.011],
                   [(2.368,.403),(2.414,.424),(2.414,.539),(2.368,.535)])
        panel("Aero nose slot", [(side*x,z) for x,z in
              [(.028,.413),(.323,.41),(.287,.375),(.043,.389)]],[-2.394,-2.36])
    for i in range(13):
        x = i*.034-.204
        across("Aero tail mesh", [x-.005,x+.005],
               [(2.399,.366),(2.413,.366),(2.413,.521),(2.399,.521)])
    panel("Aero exhaust grille", [(-.59,.334),(-.388,.544),(.388,.544),(.59,.334)],
          [2.345,2.403])
    panel("Rear diffuser", [(-.92,.351),(-.61,.3),(.61,.3),(.92,.351),
          (.829,.217),(.51,.185),(-.51,.185),(-.829,.217)], [2.18,2.436])
    for x in (-.711,-.54,-.397,-.249,.249,.397,.54,.711):
        across("Diffuser fin", [x-.011,x+.011],
               [(2.04,.215),(2.438,.29),(2.481,.151),(2.274,.132)])
    exhaust_metal = v.material("Satin stainless exhaust",(.37,.40,.42),.72,.29)
    exhaust_inner = v.material("Heat darkened exhaust liner",(.038,.041,.045),.28,.65)

    def exhaust_rim(name, x, z, outline, profile):
        # Connect both sides of the rolled lip while leaving the bore open.
        rings = [[(x+u*scale,y,z+w*scale) for u,w in outline] for y,scale in profile]
        count = len(outline)
        faces = []
        for row in range(len(rings)):
            following = (row+1)%len(rings)
            for col in range(count):
                edge = (col+1)%count
                faces.append((row*count+col,row*count+edge,
                              following*count+edge,following*count+col))
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata([point for ring in rings for point in ring],[],faces)
        mesh.materials.append(exhaust_metal)
        mesh.materials.append(exhaust_inner)
        for face in mesh.polygons:
            face.material_index = int(face.index//count >= 3)
        bm = bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        part = bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(part)
        part.parent = root
        unwrap_body(part)

    outlet = [(.064*math.cos(i*math.tau/24), .064*math.sin(i*math.tau/24))
              for i in range(24)]
    for x in (-.307,.307):
        exhaust_rim("High titanium outlet",x,.445,outlet,
                    ((2.375,1),(2.462,1),(2.477,.96),(2.475,.86),(2.398,.81)))
        v.profile_loft("Exhaust recess back wall", [
            [(x+u*.88,y,.445+w*.88) for u,w in outlet] for y in (2.395,2.408)
        ],exhaust_inner,root,unwrap=True)

    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/aventaro.blend"))
    # Preserve the individual lamp meshes and tyre bounds used by the game.
    def batch(parent, prefixes):
        parts = [obj for obj in parent.children if obj.name.startswith(prefixes)]
        assert len(parts) > 1
        assert all(not obj.modifiers and obj.data.materials[0] == parts[0].data.materials[0]
                   for obj in parts)
        bpy.ops.object.select_all(action="DESELECT")
        for obj in parts:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()

    for wheel in root.children:
        if wheel.name.startswith("Wheel pivot"):
            batch(wheel, ("Forged rim", "Tapered spoke", "Wheel centre cap"))
    batch(root, ("Front grille crossbar", "Front grille upright"))
    batch(root, ("Engine cooling louvre", "Aero "))
    batch(root, ("Rear Y light pipe", "Rear Y light stem"))
    batch(root, ("Diffuser fin", "Rear diffuser"))
    v.export_vehicle(root,"aventaro.glb")


if __name__ == "__main__":
    build()
