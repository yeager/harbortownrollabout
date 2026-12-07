"""Model the high-roof Merseda Sprintera 315 panel van."""
import math
import bmesh
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_reference_vehicles import interpolated_sections
from build_camping_models import unwrap_body
from mathutils import Vector

ROOT=Path(__file__).resolve().parents[1]
bpy=v.bpy


def section(y,width,bottom,shoulder,roof):
    side=[(0,roof),(.54,roof-.004),(.75,roof-.027),(.87,shoulder),
          (.94,shoulder-.053),(.984,shoulder-.117),(1,bottom+.32),
          (.972,bottom+.087),(.87,bottom)]
    outline = [Vector((x*width, z)) for x,z in side] + [
        Vector((-x*width, z)) for x,z in reversed(side[1:])
    ]
    # Round each pressed-sheet transition in cross section before the longitudinal
    # loft. Limit the trim to neighbouring edges so shallow bonnet sections do
    # not fold over; retain the same point count at every station.
    rounded = []
    for index, corner in enumerate(outline):
        previous = outline[index-1]
        following = outline[(index+1) % len(outline)]
        trim = min(.035, (previous-corner).length*.30,
                   (following-corner).length*.30)
        entry = corner + (previous-corner).normalized()*trim
        exit = corner + (following-corner).normalized()*trim
        for step in range(5):
            t = step/4
            point = entry.lerp(corner,t).lerp(corner.lerp(exit,t),t)
            rounded.append((point.x,y,point.y))
    return rounded


def seat_textile():
    finish = v.material("Woven seat panel with graphite checks",(.21,.23,.24),0,.87)
    size = 192
    image = bpy.data.images.new("Repeating graphite seat weave",size,size,alpha=False)
    pixels = []
    for row in range(size):
        for column in range(size):
            cross = row % 8 == 3 or column % 8 == 3
            diagonal = (column-row) % 4 < 2
            shade = .35 + .045*diagonal + .055*cross
            pixels.extend((shade*.94,shade*.98,shade,1))
    image.pixels.foreach_set(pixels)
    image.pack()
    nodes = finish.node_tree.nodes
    shader = next(node for node in nodes if node.type=="BSDF_PRINCIPLED")
    pattern = nodes.new("ShaderNodeTexImage")
    pattern.image = image
    finish.node_tree.links.new(pattern.outputs["Color"],shader.inputs["Base Color"])
    return finish


def build():
    v.clear_scene()
    root=bpy.data.objects.new("Merseda Sprintera 315",None)
    bpy.context.collection.objects.link(root)
    cream=v.material("Warm ivory van enamel",(.74,.67,.54),.19,.33)
    trim=v.material("Graphite textured trim",(.033,.039,.037),.09,.61)
    glass=v.material("Light smoke cab glazing",(.18,.30,.34),.07,.20)
    glazing_shader=next(node for node in glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    glazing_shader.inputs["Alpha"].default_value=.22
    glass.surface_render_method="BLENDED"
    upholstery=v.material("Cab charcoal woven fabric",(.14,.155,.16),0,.87)
    seat_insert=seat_textile()
    display=v.material("Cab instrument display",(.14,.38,.48),.03,.47)
    red=v.material("Ruby rear lens",(.55,.015,.025),.13,.25)
    amber=v.material("Amber marker",(.70,.205,.026),.12,.32)
    wine=v.material("Deep red delivery livery",(.28,.019,.036),.10,.42)

    def box(name,at,size,mat,radius=.026,parent=root):
        return v.cube(name,at,size,mat,min(radius,min(size)*.37),parent)

    def tube(name,at,r,d,mat,parent=root,segments=40):
        return v.cylinder(name,at,r,d,mat,vertices=segments,root=parent)

    def cabin_pipe(name,points,radius,finish):
        v.pipe(name,points,radius,finish,root)
        obj=bpy.data.objects[name]
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active=obj
        bpy.ops.object.convert(target="MESH")
        unwrap_body(bpy.context.object)

    stations=[
        (-2.966,.82,.39,1.14,1.195),(-2.914,.922,.361,1.16,1.215),
        (-2.78,1.006,.352,1.20,1.25),(-2.47,1.031,.355,1.25,1.30),
        (-2.14,1.033,.367,1.29,1.34),(-1.973,1.034,.374,1.37,1.398),
        (-1.681,1.041,.407,1.79,1.886),(-1.403,1.046,.408,2.284,2.373),
        (-1.225,1.051,.408,2.481,2.573),(-.98,1.051,.408,2.560,2.668),
        (-.70,1.053,.409,2.605,2.713),(-.28,1.054,.410,2.626,2.725),
        (2.65,1.054,.415,2.622,2.725),(2.845,1.032,.432,2.592,2.694),
        (2.940,.999,.467,2.534,2.639),(2.966,.957,.489,2.502,2.604),
    ]
    hull=v.profile_loft("Pressed high-roof van body",
                        list(interpolated_sections([section(*s) for s in stations],4)),cream,root)

    def subtract(cutter, name, target=hull, *, keep_cutter=False):
        modifier=target.modifiers.new(name,"BOOLEAN")
        modifier.object=cutter
        modifier.material_mode="TRANSFER"
        bpy.context.view_layer.objects.active=target
        bpy.ops.object.modifier_apply(modifier=modifier.name)
        if not keep_cutter:
            bpy.data.objects.remove(cutter,do_unlink=True)

    def door_reveal(name, outline, project, corner=.045, overlay=None):
        corners=[Vector(uv) for uv in outline]
        traced=[]
        for i,knot in enumerate(corners):
            before=corners[i-1]
            after=corners[(i+1)%len(corners)]
            entry=knot.lerp(before,min(.30,corner/(before-knot).length))
            exit=knot.lerp(after,min(.30,corner/(after-knot).length))
            for step in range(5):
                t=step/4
                traced.append(entry.lerp(knot,t).lerp(knot.lerp(exit,t),t))
            end=after.lerp(knot,min(.30,corner/(after-knot).length))
            samples=math.ceil((end-exit).length/.058)
            traced.extend(exit.lerp(end,step/samples) for step in range(1,samples))
        path=[project(uv.x,uv.y) for uv in traced]
        outer_depth = .065 if overlay is not None else .018
        verts=[]
        for i,(point,normal) in enumerate(path):
            tangent=path[(i+1)%len(path)][0]-path[i-1][0]
            cross=tangent.cross(normal).normalized()
            verts.extend(point+cross*width+normal*depth for width,depth in (
                (-.006,-.009),(.006,-.009),(.008,outer_depth),(-.008,outer_depth),
            ))
        faces=[]
        for row in range(len(path)):
            first=row*4
            second=((row+1)%len(path))*4
            for index in range(4):
                following=(index+1)%4
                faces.append((first+index,first+following,second+following,second+index))
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces)
        bm=bmesh.new()
        bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
        bm.to_mesh(mesh)
        bm.free()
        mesh.materials.append(trim)
        tool=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(tool)
        tool.parent=root
        if overlay is not None:
            subtract(tool,name,overlay,keep_cutter=True)
        subtract(tool,name)
        bpy.data.meshes.remove(mesh)

    def clean_panel(panel,merge_distance=.0004):
        # Merge sub-millimetre fragments left where the projected cuts cross shell stations.
        clean=bmesh.new()
        clean.from_mesh(panel.data)
        bmesh.ops.remove_doubles(clean,verts=clean.verts,dist=merge_distance)
        bmesh.ops.dissolve_degenerate(clean,edges=clean.edges,dist=merge_distance)
        bmesh.ops.triangulate(clean,faces=clean.faces,quad_method="BEAUTY",ngon_method="BEAUTY")
        if merge_distance < .0001:
            # Tessellating the curved lamp recess can leave a zero-area sliver.
            # Collapse it after triangulation without welding opposite recess walls.
            bmesh.ops.dissolve_degenerate(clean,edges=clean.edges,dist=merge_distance)
            bmesh.ops.triangulate(clean,faces=clean.faces,quad_method="BEAUTY",ngon_method="BEAUTY")
        bmesh.ops.recalc_face_normals(clean,faces=clean.faces)
        clean.to_mesh(panel.data)
        clean.free()
        unwrap_body(panel)

    def skin(origin,direction):
        hit,point,normal,_=hull.ray_cast(origin,direction)
        if not hit:
            raise ValueError(f"Door reveal misses van body at {origin}")
        return point,normal.normalized()

    layers=[]
    for row in range(13):
        z=1.487+row*.065
        points=[]
        for column in range(7):
            x=(column/3-1)*.753
            hit,point,_,_=hull.ray_cast((x,-3.3,z),(0,1,0))
            if not hit:
                raise ValueError(f"Windscreen sample misses van hull at {x:.3f}, {z:.3f}")
            points.append((x,point.y-.012,z))
        layers.append(points)

    cavity=[(-1.91,.70),(-.57,.70),(-.57,2.42),(-1.13,2.42),(-1.84,1.36)]
    front_opening=[(-2.13,1.49),(-1.58,1.49),(-1.10,2.26),(-1.59,2.26)]
    for label, half_width, profile in (
        ("Cab interior pocket",.905,cavity),("Windscreen aperture",.746,front_opening),
    ):
        cutter=v.profile_loft(label,
            [[(x,y,z) for y,z in profile] for x in (-half_width,half_width)],trim,root)
        subtract(cutter,label)

    for side in (-1,1):
        for y in (-1.89,1.775):
            bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=.409,depth=.68,
                                               location=(side*.96,y,.367),rotation=(0,math.pi/2,0))
            cutter=bpy.context.object
            subtract(cutter,"Wheel arch opening")
            pivot=bpy.data.objects.new("Wheel pivot",None)
            bpy.context.collection.objects.link(pivot)
            pivot.parent=root
            tube("Commercial tire",(0,0,0),.367,.217,v.RUBBER,pivot)
            tube("Steel wheel recess",(side*.109,0,0),.232,.029,v.METAL,pivot)
            tube("Dark inset disc",(side*.127,0,0),.187,.018,trim,pivot)
            tube("Silver centre disc",(side*.141,0,0),.138,.025,v.METAL,pivot)
            pivot.location=(side*.926,y,.367)

        # The side light rises beside the windscreen; its forward edge follows
        # the A-pillar instead of the previous low rectangular opening.
        corners = [Vector(point) for point in [
            (-1.69,1.52),(-.70,1.52),(-.70,2.29),(-1.20,2.25),(-1.42,1.92),
        ]]
        outline=[]
        for index,corner in enumerate(corners):
            previous=corners[index-1]
            following=corners[(index+1)%len(corners)]
            entry=corner.lerp(previous,min(.25,.035/(previous-corner).length))
            exit=corner.lerp(following,min(.25,.035/(following-corner).length))
            for step in range(5):
                t=step/4
                outline.append(entry.lerp(corner,t).lerp(corner.lerp(exit,t),t))
            end=following.lerp(corner,min(.25,.035/(following-corner).length))
            samples=math.ceil((end-exit).length/.055)
            outline.extend(exit.lerp(end,step/samples) for step in range(1,samples))
        surface=[skin((side*1.4,point.x,point.y),(-side,0,0))[0] for point in outline]
        divider=[skin((side*1.4,-1.43,1.531+step*.046),(-side,0,0))[0]
                 +Vector((side*.009,0,0)) for step in range(9)]
        cutter=v.profile_loft("Side glass aperture",
            [[(x,point.x,point.y) for point in outline] for x in (side*.84,side*1.25)],trim,root)
        subtract(cutter,"Side glass aperture")
        # A closed thin pane and a separate continuous rubber surround.
        front=[point+Vector((side*.003,0,0)) for point in surface]
        back=[point-Vector((side*.005,0,0)) for point in surface]
        pane=v.profile_loft("Cab window",[back,front],glass,root)
        clean_panel(pane)
        rings=[]
        for index,point in enumerate(surface):
            tangent=(surface[(index+1)%len(surface)]-surface[index-1]).normalized()
            across=Vector((0,-tangent.z,tangent.y)).normalized()
            rings.append([point+across*width+Vector((side*depth,0,0))
                          for width,depth in [(-.014,-.010),(.014,-.010),(.014,.014),(-.014,.014)]])
        surround=v.profile_loft("Cab window continuous rubber surround",rings+[rings[0]],trim,root,
                                close_ends=False)
        clean_panel(surround)
        v.profile_loft("Cab fixed quarter light divider",[
            [point+Vector((.012*math.cos(index*math.tau/12),
                           .012*math.sin(index*math.tau/12),0))
             for index in range(12)] for point in divider],trim,root,unwrap=True)
        box("Mirror support",(side*1.148,-1.573,1.565),(.257,.069,.094),trim)
        box("Tall mirror shell",(side*1.255,-1.51,1.703),(.177,.196,.306),trim,.056)
        box("Cab door handle backing",(side*1.048,-.779,1.245),(.030,.200,.069),trim,.010)
        box("Cab door handle",(side*1.078,-.779,1.245),(.044,.146,.039),trim,.009)
        door_reveal("Cab door recessed reveal",[
            (-1.604,.688),(-.597,.652),(-.596,2.415),(-1.28,2.40),
            (-1.80,1.50),(-1.744,1.043),
        ],lambda y,z: skin((side*1.4,y,z),(-side,0,0)))
        box("Cab inner door panel",(side*.928,-1.152,1.112),(.055,.758,.565),upholstery,.019)
        box("Cab padded door armrest",(side*.888,-1.113,1.252),(.125,.478,.060),trim,.013)
        box("Cab inner door release",(side*.895,-.875,1.330),(.047,.112,.049),v.METAL,.008)
        box("Cab door pocket lip",(side*.883,-1.143,.935),(.076,.478,.070),trim,.011)
        box("Cargo rub strip",(side*1.045,.53,.734),(.070,2.86,.112),trim)
        box("Amber side position marker",(side*1.061,2.407,.647),(.025,.108,.055),amber)
        box("Rear vertical light gasket",(side*.906,2.951,1.152),(.141,.096,.597),trim)
        box("Rear running lens",(side*.906,3.006,1.159),(.101,.040,.521),red)
        box("Reversing lens",(side*.906,3.032,1.004),(.081,.019,.079),v.HEADLAMP)
        for z in (.79,2.016):
            box("Rear door hinge mounting leaf",(side*.868,2.973,z),(.126,.074,.090),cream,.012)
            hinge=box("Rear door hinge knuckle",(side*.918,3.012,z),(.066,.077,.055),trim,.012)
            hinge.rotation_euler.z=-side*.13
            v.cylinder("Rear door hinge pin",(side*.928,3.015,z),.015,.082,v.METAL,
                       axis_x=False,vertices=12,root=root)
        door_reveal("Rear cargo door recessed reveal",[
            (side*.013,.595),(side*.794,.595),(side*.799,2.324),(side*.736,2.405),(side*.013,2.405),
        ],lambda x,z: skin((x,3.3,z),(0,-1,0)))

    for side in (-1,1):
        field=box("Delivery livery field",(side*1.061,.955,1.747),
                  (.024,2.835,.843),wine,.008)
        if side > 0:
            door_reveal("Sliding door recessed reveal",[
                (-.504,.799),(.933,.799),(1.017,.88),(1.017,2.267),
                (.933,2.350),(-.480,2.350),(-.504,2.307),
            ],lambda y,z: skin((1.4,y,z),(-1,0,0)),corner=.066,overlay=field)
            clean_panel(field)

    box("Sliding door recessed handle surround",(1.051,-.367,1.220),
        (.031,.153,.133),trim,.025)
    box("Sliding door tall pull handle",(1.075,-.382,1.221),
        (.040,.047,.097),trim,.013)
    box("Sliding door guide housing",(1.052,1.795,1.194),
        (.028,1.560,.052),trim,.010)
    for z in (1.176,1.212):
        box("Sliding door guide turned edge",(1.067,1.795,z),
            (.020,1.532,.010),v.METAL,.003)
    box("Sliding door guide carriage",(1.082,1.045,1.194),
        (.036,.112,.038),trim,.009)
    clean_panel(hull)
    corners=[point for row in layers for point in row]
    faces=[]
    for row in range(len(layers)-1):
        for column in range(6):
            i=row*7+column
            faces.append((i,i+1,i+8,i+7))
    windshield=bpy.data.meshes.new("Curved windscreen glazing")
    windshield.from_pydata(corners,[],faces)
    windshield.materials.append(glass)
    window=bpy.data.objects.new(windshield.name,windshield)
    bpy.context.collection.objects.link(window)
    window.parent=root
    unwrap_body(window)
    outline=layers[0]+[row[-1] for row in layers[1:]]+list(reversed(layers[-1][:-1]))
    outline += [row[0] for row in reversed(layers[:-1])]
    cabin_pipe("Windscreen perimeter rubber",outline,.021,trim)

    def screen_sample(x, row, offset):
        column = (x / .753 + 1) * 3
        left = int(column)
        at = Vector(layers[row][left]).lerp(Vector(layers[row][left+1]),column-left)
        at.y -= offset
        return at

    # Park both blades across the lower glass, following the crown of the windscreen.
    for pivot_x, start_x, end_x, row in ((-.59,-.60,-.04,1),(.025,.025,.655,2)):
        side_name = "left" if pivot_x < 0 else "right"
        pivot = screen_sample(pivot_x,0,.020)
        spindle = v.cylinder("Windscreen wiper spindle",pivot,.021,.027,trim,
                             axis_x=False,vertices=20,root=root)
        spindle.rotation_euler.x = math.pi/2
        blade = [screen_sample(start_x + (end_x-start_x)*step/8,row,.004)
                 for step in range(9)]
        rail = [point + Vector((0,-.013,.003)) for point in blade]
        cabin_pipe(f"Windscreen wiper rubber blade {side_name}",blade,.006,v.RUBBER)
        cabin_pipe(f"Windscreen wiper blade frame {side_name}",rail,.009,trim)
        elbow = pivot.lerp(rail[4],.37) + Vector((0,-.034,0))
        cabin_pipe(f"Windscreen wiper arm {side_name}",[pivot+Vector((0,-.012,0)),elbow,rail[4]],
                   .010,trim)

    box("Cab rubber floor",(0,-1.26,.743),(1.72,1.20,.080),trim,.02)
    box("Cargo partition",(0,-.624,1.56),(1.86,.086,1.62),upholstery,.02)
    box("Moulded dashboard lower beam",(0,-1.72,1.233),(1.70,.404,.17),trim,.034)
    box("Moulded dashboard top",(0,-1.741,1.343),(1.67,.318,.08),upholstery,.023)
    box("Driver instrument hood",(-.466,-1.717,1.415),(.371,.182,.098),trim,.028)
    box("Driver instrument lens",(-.466,-1.624,1.417),(.267,.014,.049),display,.004)
    box("Centre console",(0,-1.526,1.245),(.286,.19,.272),trim,.023)
    box("Centre radio lens",(0,-1.420,1.303),(.191,.019,.071),display,.007)
    for x in (-.68,-.22,.25,.68):
        box("Dashboard air vent",(x,-1.563,1.33),(.108,.025,.056),trim,.009)
    for x in (-.46,.46):
        box("Cab seat pedestal",(x,-1.072,.852),(.385,.375,.150),trim,.018)
        box("Cab seat cushion",(x,-1.069,.992),(.458,.425,.148),upholstery,.040)
        box("Cab cushion insert",(x,-1.102,1.063),(.288,.323,.026),seat_insert,.008)
        for side in (-1,1):
            box("Cab cushion raised side bolster",(x+side*.169,-1.070,1.065),
                (.091,.368,.067),upholstery,.029)
        back=box("Cab seat backrest",(x,-.844,1.31),(.456,.150,.571),upholstery,.047)
        back.rotation_euler.x=-.11
        insert=box("Cab backrest insert",(x,-.914,1.318),(.27,.042,.413),seat_insert,.012)
        insert.rotation_euler.x=-.11
        for side in (-1,1):
            bolster=box("Cab backrest side bolster",(x+side*.166,-.896,1.300),
                        (.095,.105,.436),upholstery,.033)
            bolster.rotation_euler.x=-.11
        for offset in (-.126,.126):
            box("Cab seat slider rail",(x+offset,-1.067,.931),
                (.043,.388,.035),v.METAL,.008)
        side=-1 if x<0 else 1
        box("Cab seat height adjustment lever",(x+side*.216,-1.127,.931),
            (.073,.125,.032),trim,.010)
        box("Cab head restraint",(x,-.801,1.713),(.255,.134,.167),upholstery,.039)
        for leg in (-.067,.067):
            v.cylinder("Head restraint stay",(x+leg,-.802,1.594),.011,.133,v.METAL,
                       axis_x=False,vertices=12,root=root)
    wheel_center=(-.466,-1.475,1.46)
    rim=[(wheel_center[0]+.178*math.cos(angle*math.tau/36),
          wheel_center[1]-.080*math.sin(angle*math.tau/36),
          wheel_center[2]+.159*math.sin(angle*math.tau/36)) for angle in range(37)]
    cabin_pipe("Cab three spoke steering rim",rim,.022,trim)
    box("Cab steering hub",wheel_center,(.132,.072,.097),trim,.022)
    for index in (1,17,27):
        cabin_pipe(f"Cab steering spoke {index}",[wheel_center,rim[index]],.021,upholstery)
    cabin_pipe("Cab steering column",[(-.466,-1.654,1.345),wheel_center],.035,trim)
    # A closed perimeter surrounds a real blind opening in the body shell.
    # The radiator sits behind the ribs instead of being painted onto a plate.
    grille_finish=v.material("Satin graphite grille ribs",(.043,.049,.052),.08,.40)
    radiator_finish=v.material("Dark radiator core",(.009,.012,.014),.12,.81)
    # A shaped moulding follows the nose and returns around both front corners.
    seat_rings=[]
    for i in range(25):
        x=-1.10+2.20*i/24
        top=.63-.04*min(abs(x)/1.035,1)**2
        seat_rings.append([(x,y,z) for y,z in ((-3.3,.05),(-2.37,.05),(-2.37,top),(-3.3,top))])
    subtract(v.profile_loft("Lower bumper shell seat cutter",seat_rings,trim,root,unwrap=True),
             "Seat bumper around front corners")
    bumper_rings=[]
    for i in range(25):
        x=-1.035+2.07*i/24
        ratio=abs(x)/1.035
        front=-2.99+.34*ratio**6
        back=front+.28
        bottom=.27+.06*ratio**2
        top=.65-.04*ratio**2
        bumper_rings.append([(x,y,z) for y,z in (
            (front+.025,bottom),(back-.020,bottom),(back,bottom+.025),
            (back,top-.025),(back-.020,top),(front+.025,top),
            (front,top-.025),(front,bottom+.025))])
    bumper=v.profile_loft("Lower wraparound front bumper",bumper_rings,trim,root,unwrap=True)
    subtract(box("Lower bumper air aperture cutter",(0,-2.89,.367),
                 (1.12,.44,.118),trim,.018),"Lower bumper air opening",bumper)
    box("Lower intake recessed backing",(0,-2.80,.367),(1.17,.030,.14),radiator_finish,.009)
    for z in (.344,.387):
        box("Lower intake horizontal rib",(0,-2.945,z),(1.12,.035,.012),grille_finish,.004)
    for x in (-.36,0,.36):
        box("Lower intake support web",(x,-2.85,.367),(.012,.21,.118),trim,.004)
    clean_panel(bumper)
    outline=[(-.60,.986),(.60,.986),(.655,.952),(.610,.697),
             (.535,.650),(-.535,.650),(-.610,.697),(-.655,.952)]
    contour=[]
    for i,point in enumerate(outline):
        corner=Vector(point)
        entry=corner+(Vector(outline[i-1])-corner).normalized()*.018
        exit=corner+(Vector(outline[(i+1)%len(outline)])-corner).normalized()*.018
        for step in range(5):
            t=step/4
            contour.append(entry.lerp(corner,t).lerp(corner.lerp(exit,t),t))
    def grille_ring(y,sx=1,sz=1):
        return [(p.x*sx,y,.818+(p.y-.818)*sz) for p in contour]
    def grille_solid(name,front,back,sx,sz,finish):
        return v.profile_loft(name,[grille_ring(front,sx,sz),grille_ring(back,sx,sz)],
                              finish,root,unwrap=True)
    frame=grille_solid("Front grille perimeter",-3.015,-2.895,1,1,trim)
    subtract(grille_solid("Grille open centre cutter",-3.10,-2.80,.88,.77,trim),
             "Open grille perimeter",frame)
    subtract(grille_solid("Recessed grille body cutter",-3.08,-2.690,.92,.84,trim),
             "Recess front body behind grille")
    core=grille_solid("Recessed radiator backing",-2.702,-2.682,.91,.82,radiator_finish)
    # Shared mesh for all fins keeps their separate construction to one draw call.
    fins=[]
    for index in range(29):
        fins.append(box("Radiator cooling fin",((index-14)*.033,-2.714,.818),
                        (.010,.026,.228),grille_finish,.003))
    bpy.ops.object.select_all(action="DESELECT")
    for fin in fins:
        fin.select_set(True)
    bpy.context.view_layer.objects.active=fins[0]
    bpy.ops.object.join()
    bpy.context.object.name="Radiator cooling fins"
    unwrap_body(bpy.context.object)
    for z,width in ((.728,1.12),(.818,1.18),(.908,1.18)):
        rings=[]
        for ratio in (-1,-.8,0,.8,1):
            x=ratio*width/2
            y=-3.003+.024*ratio*ratio
            rings.append([(x,y+dy,z+dz) for dy,dz in
                          ((-.018,-.015),(-.013,-.024),(.013,-.024),(.018,-.015),
                           (.018,.015),(.013,.024),(-.013,.024),(-.018,.015))])
        v.profile_loft("Bowed grille rib",rings,grille_finish,root,unwrap=True)
    clean_panel(frame)

    lens_finish=v.material("Clear front lamp cover",(.70,.80,.85),0,.10)
    lens_shader=next(n for n in lens_finish.node_tree.nodes if n.type=="BSDF_PRINCIPLED")
    lens_shader.inputs["Alpha"].default_value=.18
    lens_finish.surface_render_method="BLENDED"
    reflector_finish=v.material("Front lamp aluminium reflector",(.55,.58,.60),.85,.19)
    lamp_outline=[(.66,1.145),(.96,1.175),(.997,1.135),
                  (.965,1.035),(.86,.99),(.67,1.018)]
    lamp_contour=[]
    for i,point in enumerate(lamp_outline):
        corner=Vector(point)
        entry=corner+(Vector(lamp_outline[i-1])-corner).normalized()*.012
        exit=corner+(Vector(lamp_outline[(i+1)%len(lamp_outline)])-corner).normalized()*.012
        for step in range(5):
            t=step/4
            lamp_contour.append(entry.lerp(corner,t).lerp(corner.lerp(exit,t),t))
    # Cache the uncut skin once. Every nested contour follows the actual nose,
    # including the turn around its outer corner; no rectangular floating overlay.
    lamp_paths={}
    bulb_points={}
    for side in (-1,1):
        for scale in (1,.94,.86,.852,.72,.64):
            points=[]
            for point in lamp_contour:
                x=side*(.825+(point.x-.825)*scale)
                z=1.085+(point.y-1.085)*scale
                position,_=skin((x,-3.3,z),(0,1,0))
                points.append(position.copy())
            lamp_paths[(side,scale)]=points
        bulb_points[side]=skin((side*.81,-3.3,1.08),(0,1,0))[0].copy()
    def lamp_solid(name,side,scale,front,back,finish):
        rings=[[(p.x,p.y+offset,p.z) for p in lamp_paths[(side,scale)]]
               for offset in (front,back)]
        obj=v.profile_loft(name,rings,finish,root,unwrap=True)
        clean_panel(obj)
        return obj
    for side in (-1,1):
        housing=lamp_solid("Swept front lamp housing",side,1,-.027,.110,trim)
        subtract(lamp_solid("Lamp housing aperture cutter",side,.86,-.12,.080,trim),
                 "Hollow front lamp housing",housing)
        subtract(lamp_solid("Body lamp recess cutter",side,.94,-.08,.14,trim),
                 "Inset front lamp in nose")
        lamp_solid("Clear swept front lamp cover",side,.852,-.027,-.020,lens_finish)
        reflector=lamp_solid("Front lamp reflector bowl",side,.72,.020,.082,reflector_finish)
        subtract(lamp_solid("Reflector cavity cutter",side,.64,-.01,.060,reflector_finish),
                 "Hollow reflector bowl",reflector)
        point=bulb_points[side]
        box("Front lamp light source",(point.x,point.y+.05,point.z),
            (.030,.022,.030),v.HEADLAMP,.006)
        clean_panel(housing)
        clean_panel(reflector)
    clean_panel(hull,merge_distance=.00005)
    # Boolean cutter faces carry flat shading into the skin. Restore one
    # consistent surface while keeping steep aperture walls sharply separated.
    shading=bmesh.new()
    shading.from_mesh(hull.data)
    for face in shading.faces:
        face.smooth=True
    for edge in shading.edges:
        edge.smooth=edge.is_manifold and edge.calc_face_angle(0)<math.radians(35)
    shading.to_mesh(hull.data)
    shading.free()
    box("Rear step bumper",(0,2.96,.436),(1.947,.247,.165),trim,.049)
    box("Rear cargo door latch backing",(.269,2.971,1.153),(.247,.034,.105),trim,.016)
    box("Rear cargo door handle",(.267,2.999,1.157),(.179,.037,.048),trim,.011)
    # Matching fictional registrations, with a proper carrier and enamel face.
    plate_white=v.material("Registration plate white enamel",(.88,.90,.86),.12,.34)
    plate_print=v.material("Printed fictional KEB 315 registration",(.88,.90,.86),.12,.34)
    artwork=plate_print.node_tree.nodes.new("ShaderNodeTexImage")
    artwork.image=bpy.data.images.load(str(ROOT/"source_blender/sprintera_plate.png"),check_existing=True)
    artwork.image.pack()
    shader=next(node for node in plate_print.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
    plate_print.node_tree.links.new(artwork.outputs["Color"],shader.inputs["Base Color"])
    for label,x,y,z,outward in (("Front",0,-3.0095,.50,-1),("Rear",.32,3.018,.845,1)):
        mount_y=-2.995 if outward<0 else 2.983
        mount_depth=.022 if outward<0 else .052
        box(label+" registration carrier",(x,mount_y,z),(.548,mount_depth,.138),trim,.006)
        plate=box(label+" printed registration plate",(x,y,z),(.520,.010,.110),plate_white,.003)
        plate.data.materials.append(plate_print)
        uv=plate.data.uv_layers.active
        # Reserve the upper texture half for the print; retain separate UVs
        # for the white back and bevels instead of stacking them under the face.
        for loop in uv.data:
            loop.uv.y*=.45
        for face in plate.data.polygons:
            if face.normal.y*outward>.99:
                face.material_index=1
                for loop in face.loop_indices:
                    point=plate.data.vertices[plate.data.loops[loop].vertex_index].co
                    uv.data[loop].uv=(.5-outward*point.x/.520,.5+.5*(.5+point.z/.110))
        for offset in (-.185,.185):
            v.cylinder(label+" registration fixing",(x+offset,y+outward*.007,z+.038),
                       .004,.004,v.METAL,axis_x=False,vertices=12,root=root).rotation_euler.x=math.pi/2

    box("Rear high brake lamp",(0,2.881,2.406),(.432,.066,.059),red)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/sprintera_kebab.blend"))
    v.export_vehicle(root,"sprintera_kebab.glb")


if __name__=="__main__":
    build()
