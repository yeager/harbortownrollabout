"""Build the low, angular Lamborgini Aventaro sports coupe."""
import math
import bmesh
from pathlib import Path
import sys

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
    paint_shader = paint.node_tree.nodes.get("Principled BSDF")
    paint_shader.inputs["Coat Weight"].default_value = .58
    paint_shader.inputs["Coat Roughness"].default_value = .17
    glass = v.material("Graphite tinted canopy", (.027,.054,.072), .21,.19)
    carbon = v.material("Satin carbon trim", (.022,.025,.029), .0,.47)
    tail = v.material("Red light pipes", (.66,.012,.023), .12,.29)
    silver = v.material("Dark forged alloy", (.17,.19,.20), .64,.32)

    def box(name, pos, dimensions, finish, bevel=.018):
        return v.cube(name,pos,dimensions,finish,min(bevel,min(dimensions)*.35),root)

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
            (.30,.991,.17,.685,.704),(.82,1.024,.175,.734,.729),
            (1.35,1.044,.18,.762,.744),(1.80,1.039,.185,.757,.742),
            (2.16,1.007,.205,.735,.731),(2.32,.952,.235,.698,.709),
            (2.38,.872,.251,.657,.693),
        ]
    ]
    shell = v.profile_loft("Formed wedge and flared haunches",
                          list(interpolated_sections(sections,4)),paint,root)

    def radiator_intake(side):
        corners=[(.305,.362),(.475,.582),(.870,.628),(.935,.496),(.824,.329)]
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

        for y in (.525,.648,.771):
            edges=[]
            for (ay,az),(by,bz) in zip(aperture,aperture[1:]+aperture[:1]):
                if min(ay,by)<=y<max(ay,by):
                    edges.append(az+(bz-az)*(y-ay)/(by-ay))
            lower,upper=sorted(edges)
            box("Side intake duct vane",(side*.914,y,(lower+upper)*.5),
                (.104,.021,upper-lower-.015),carbon,.005)

    grille = v.material("Painted radiator grille",(.070,.075,.079),.33,.44)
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
                             (.026,.025,.201),silver,.007,pivot)
                spoke.rotation_euler.x=-a
            v.cylinder("Wheel centre cap",(side*.166,0,0),.059,.028,silver,vertices=24,root=pivot)
            pivot.location=(side*.88,y,radius)
        sill=box("Carbon side sill",(side*.973,-.015,.255),(.09,1.89,.09),carbon)
        sill.rotation_euler.z=-side*.018
        radiator_intake(side)
        box("Mirror stalk",(side*.857,-.62,.804),(.384,.072,.076),carbon)
        mirror=box("Angular side mirror",(side*1.038,-.62,.832),(.265,.14,.09),paint)
        mirror.rotation_euler.z=side*.31
        # A blind duct leaves a dark back wall behind the grille.
        mouth = [(.329,.225),(.425,.366),(.750,.370),(.833,.308),(.780,.225)]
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
            [lamp_surface(x,y,lift) for x,y in guide] for lift in (.017,.026)
        ],v.HEADLAMP,root,unwrap=True)
        box("Rear lamp housing",(side*.665,2.351,.615),(.484,.124,.135),carbon)
        for offset in (-.136,0,.136):
            for sign in (-1,1):
                pipe=box("Rear Y light pipe",(side*.665+offset+sign*.015,2.420,.635),(.022,.022,.065),tail)
                pipe.rotation_euler.y=sign*.54
            box("Rear Y light stem",(side*.665+offset,2.419,.597),(.019,.024,.044),tail)
        for index in range(4):
            box("Engine cooling louvre",(side*.49,1.25+index*.17,.766),(.34,.067,.028),carbon)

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
    cabin = v.profile_loft("Curved glasshouse and roof",
                          list(interpolated_sections(cabin_sections,4)),glass,root,unwrap=True)
    cabin.data.materials.append(paint)
    for face in cabin.data.polygons:
        if all(abs(cabin.data.vertices[index].co.x)<.49 and
               -.45<cabin.data.vertices[index].co.y<.46 for index in face.vertices):
            face.material_index=1
    box("Front splitter",(0,-2.305,.164),(1.76,.21,.057),carbon)
    box("Rear diffuser",(0,2.315,.338),(1.74,.22,.209),carbon)
    for x in (-.57,-.29,.29,.57):
        box("Diffuser fin",(x,2.405,.246),(.044,.30,.15),carbon)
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

    shroud = ((-.157,0),(-.088,-.092),(.088,-.092),(.157,0),(.088,.092),(-.088,.092))
    exhaust_rim("Hexagonal exhaust surround",0,.459,shroud,
                ((2.411,.98),(2.488,1),(2.507,.96),(2.505,.82),(2.417,.79)))
    v.profile_loft("Exhaust recess back wall", [
        [(u*.87,y,.459+w*.87) for u,w in shroud]
        for y in (2.408,2.429)
    ],exhaust_inner,root,unwrap=True)
    outlet = ((-.025,-.018),(-.019,-.025),(.019,-.025),(.025,-.018),
              (.025,.018),(.019,.025),(-.019,.025),(-.025,.018))
    for x in (-.081,-.027,.027,.081):
        exhaust_rim("Recessed exhaust tailpipe",x,.459,outlet,
                    ((2.421,1),(2.475,1),(2.487,.98),(2.486,.76),(2.422,.73)))

    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/aventaro.blend"))
    v.export_vehicle(root,"aventaro.glb")


if __name__ == "__main__":
    build()
