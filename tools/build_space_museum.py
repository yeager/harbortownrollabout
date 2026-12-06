"""Build the Rymdhamnen museum and its parked Orbiter 103 exhibit."""
import math
import bmesh
from array import array
from pathlib import Path
import sys

sys.path.insert(0,str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT=Path(__file__).resolve().parents[1]
bpy=v.bpy
v.clear_scene()
root=bpy.data.objects.new("Rymdhamnen",None)
bpy.context.collection.objects.link(root)
orbiter=bpy.data.objects.new("Orbiter 103",None)
bpy.context.collection.objects.link(orbiter)
orbiter.parent=root
white=v.material("Ceramic insulation",(.73,.73,.68),.018,.63)
tile=v.material("Charcoal heat tiles",(.026,.030,.035),.08,.72)
glass=v.material("Cockpit glazing",(.036,.090,.117),.24,.27)
steel=v.material("Galvanized structural steel",(.15,.23,.27),.37,.39)
plate_steel=v.material("Galvanized truss connection plates",(.22,.31,.34),.40,.43)
wall=v.material("Hangar walls",(.47,.52,.52),.14,.67)
floor=v.material("Polished museum floor",(.27,.29,.30),.12,.47)
yellow=v.material("Visitor boundary marking",(.82,.48,.10),.12,.39)
blue=v.material("Exhibit sign blue",(.025,.076,.135),.13,.37)


def box(name,at,size,mat,bevel=.05,parent=root):
    return v.cube(name,at,size,mat,min(bevel,min(size)*.36),parent)


def loft(name,sections,mat,parent=orbiter):
    return v.profile_loft(name,sections,mat,parent,unwrap=True)


def truss_web(label,start,end,depth):
    a,b=Vector(start),Vector(end)
    member=v.cube(label,(a+b)*.5,(.16,depth,(b-a).length),steel,.012,root,
                  bevel_segments=1)
    member.rotation_euler=(b-a).to_track_quat("Z","Y").to_euler()


def gable_end(label, y, base, half_width, outward):
    def roof_height(x):
        return 22.30-abs(x)*math.tan(.16)

    section=[(-half_width,base),(half_width,base),
             (half_width,roof_height(half_width)),(0,roof_height(0)),
             (-half_width,roof_height(half_width))]
    v.profile_loft(f"{label} closed gable",
                   [[(x,y+offset,z) for x,z in section] for offset in (-.162,.162)],
                   wall,root,unwrap=True)
    for index in range(-19,20):
        x=index*1.04
        top=roof_height(x)-.105
        height=top-base-.055
        if height > .07:
            box(f"{label} gable standing seam",(x,y+outward*.166,top-height*.5),
                (.036,.028,height),wall,.006)
    edge_y=-26.665 if outward<0 else 26.695
    for side in (-1,1):
        edge=box(f"{label} rake flashing",(side*10.54,edge_y,20.78),
                 (21.34,.116,.184),steel,.018)
        edge.rotation_euler.y=side*.16


def heat_shield_finish():
    """Pack a repeatable ceramic tile texture into both Blender and GLB."""
    resolution=512
    tile_px=64
    pixels=array("f")
    for y in range(resolution):
        row,dy=divmod(y,tile_px)
        for x in range(resolution):
            column,dx=divmod((x+(row%2)*32)%resolution,tile_px)
            shade=.245+.075*((column*11+row*17+column*row*3)%23)/22
            fleck=((x*43+y*71+x*y*3)%31-15)*.0009
            edge=min(dx,dy,tile_px-1-dx,tile_px-1-dy)
            value=(.117 if edge==0 else shade-.035 if edge==1 else shade)+fleck
            pixels.extend((value*.96,value,value*1.04,1.0))
    image=bpy.data.images.new("Orbiter ceramic tile pattern",resolution,resolution,alpha=False)
    image.pixels.foreach_set(pixels)
    image.pack()
    finish=v.material("Orbiter ceramic heat shield",(.08,.09,.10),.02,.79)
    nodes=finish.node_tree.nodes
    shader=next(node for node in nodes if node.type=="BSDF_PRINCIPLED")
    texture=nodes.new("ShaderNodeTexImage")
    texture.image=image
    coords=nodes.new("ShaderNodeUVMap")
    coords.uv_map="HeatShieldUV"
    finish.node_tree.links.new(coords.outputs["UV"],texture.inputs["Vector"])
    finish.node_tree.links.new(texture.outputs["Color"],shader.inputs["Base Color"])
    return finish


def tile_surface(obj,faces,finish,across=None):
    mesh=obj.data
    mesh.materials.append(finish)
    uv=mesh.uv_layers.new(name="HeatShieldUV",do_init=False)
    mesh.uv_layers.active_index=0
    for face in faces:
        face.material_index=len(mesh.materials)-1
        for loop_index in face.loop_indices:
            vertex=mesh.loops[loop_index].vertex_index
            point=mesh.vertices[vertex].co
            u=point.x if across is None else across[vertex]
            uv.uv[loop_index].vector=(u/2.56,point.y/2.56)


def marker(name,text,at,size,mat,parent=root):
    curve=bpy.data.curves.new(name,"FONT")
    curve.body=text
    curve.align_x="CENTER"
    curve.size=size
    curve.extrude=.009
    curve.materials.append(mat)
    obj=bpy.data.objects.new(name,curve)
    bpy.context.collection.objects.link(obj)
    obj.location=at
    obj.rotation_euler.x=math.pi/2
    obj.parent=parent
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    bpy.ops.object.convert(target="MESH")
    unwrap_body(bpy.context.object)


def entrance_wing(side, glazing):
    y=-26.35
    for inner,outer,base,top in (
        (6.30,21.40,0,.62), (6.30,21.40,8.9,16.7),
        (6.30,7.18,.62,8.9), (15.82,21.40,.62,8.9),
    ):
        box("Entrance wing cladding",(side*(inner+outer)*.5,y,(base+top)*.5),
            (outer-inner,.42,top-base),wall,.018)
    inner,outer=7.18,15.82
    centers=[inner+2.16*(index+.5) for index in range(4)]
    for x in centers:
        for bottom,top in ((.67,3.54),(3.68,6.20),(6.34,8.84)):
            box("Entrance clear glass bay",(side*x,y-.13,(bottom+top)*.5),
                (2.071,.048,top-bottom),glazing,.004)
    for index in range(5):
        x=inner+2.16*index
        box("Entrance facade mullion",(side*x,y-.154,4.76),(.133,.276,8.26),steel,.010)
    for z in (.646,3.61,6.27,8.876):
        box("Entrance facade transom",(side*11.50,y-.133,z),(8.64,.264,.118),steel,.009)
    box("Entrance portal jamb",(side*6.377,-26.646,2.541),(.174,.43,4.912),steel,.016)
    box("Entrance portal jamb shoe",(side*6.391,-26.641,.114),(.213,.51,.22),plate_steel,.011)


clerestory_glass = v.material("Clerestory lightly tinted glass",(.38,.51,.57),0,.22)
next(node for node in clerestory_glass.node_tree.nodes
     if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .25

box("Hangar floor",(0,0,-.21),(43,53,.42),floor,.03)
for side in (-1,1):
    x = side*21.35
    box("Corrugated wall lower course",(x,0,7.44),(.43,53,14.88),wall)
    box("Corrugated wall upper course",(x,0,17.81),(.43,53,2.38),wall)
    for y in range(-24,25,6):
        box("Steel stanchion",(side*20.8,y,9.45),(.58,.47,18.9),steel)
    for y in (-25.4125,25.4125):
        box("Clerestory wall end pier",(x,y,15.75),(.43,2.175,1.766),wall,.011)
    for y in (-17.5,-10.5,-3.5,3.5,10.5,17.5):
        box("Clerestory wall pier",(x,y,15.75),(.43,.35,1.766),wall,.011)
    for y in range(-21,22,7):
        for offset in (-3.2875,-1.096,1.096,3.2875):
            box("Clerestory mullion",(x,y+offset,15.75),(.24,.081,1.648),steel,.008)
        for offset in (-2.192,0,2.192):
            box("Clerestory glass pane",(x,y+offset,15.75),
                (.044,2.152,1.679),clerestory_glass,.002)
        for z in (14.901,16.599):
            box("Clerestory channel frame",(x,y,z),(.27,6.64,.074),steel,.010)
box("Back wall",(0,26.35,9.5),(42.7,.44,19),wall)
for side in (-1,1):
    roof=box("Folded roof sheet",(side*10.51,.02,20.72),(22.10,53.35,.35),wall)
    roof.rotation_euler.y=side*.16
for y in range(-24,25,6):
    box("Roof truss bottom chord",(0,y,18.3),(41.8,.26,.38),steel)
    for side in (-1,1):
        diagonal=box("Roof truss upper chord",(side*10.41,y,20.0),(21.46,.24,.31),steel)
        diagonal.rotation_euler.y=side*.16
    stations=range(-18,19,6)
    upper=[(x,y,21.68-abs(x)*.161) for x in stations]
    lower=[(x,y,18.3) for x in stations]
    for top,bottom in zip(upper,lower):
        truss_web("Roof truss vertical web",bottom,top,.16)
        for x,_,z in (top,bottom):
            for face in (-1,1):
                v.cube("Roof truss gusset plate",(x,y+face*.134,z),
                       (.65,.042,.41),plate_steel,.008,root,bevel_segments=1)
    for index in range(len(upper)-1):
        start,end=(lower[index],upper[index+1]) if index < 3 else (
            upper[index],lower[index+1])
        truss_web("Roof truss diagonal web",start,end,.12)
entrance_glass=v.material("Entrance lightly tinted glazing",(.31,.43,.48),.0,.22)
next(node for node in entrance_glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED").inputs["Alpha"].default_value=.31
for side in (-1,1):
    entrance_wing(side,entrance_glass)
box("Front fascia",(0,-26.50,16.2),(43,.52,3.8),steel)
gable_end("Entrance", -26.50,18.05,21.32,-1)
gable_end("Rear",26.35,18.90,20.56,1)
box("Entrance marquee",(0,-27.1,5.32),(13.1,2.52,.40),steel)
box("Entrance marquee sign backing",(0,-28.34,6.10),(12.48,.15,1.30),blue,.041)
marker("Museum name","RYMDHAMNEN",(0,-28.420,5.69),1.25,white)

for y in (1,20):
    box("Gallery support",(17.73,y,3.02),(.59,.59,6.04),steel)
box("Overlook deck",(17.75,10.6125,6),(5.65,20.775,.44),floor)
# The landing has a notch so the upper treads remain exposed.
box("Overlook landing west strip",(15.95,-.3875,6),(2.05,1.225,.44),floor)
box("Overlook landing east strip",(20.12,-.3875,6),(.91,1.225,.44),floor)
for y in range(0,22,2):
    box("Overlook guard post",(15.0,y,6.72),(.10,.10,1.14),steel)
for z in (6.55,7.27):
    box("Overlook guard rail",(15.0,10.03,z),(.11,22.0,.102),steel)
for index in range(30):
    box("Gallery stair tread",(18.32,-8.2+index*.287,.13+index*.199),
        (2.65,.34,.20),floor,.02)
for y in (-17.0,5.5,17.0):
    for x in (-14,13):
        # The floor strips stop short of the post's mounting plate.
        for direction in (-1, 1):
            box("Exhibit boundary",(x,y+direction*2.568,.012),
                (.17,4.864,.023),yellow,.005)
        box("Exhibit stanchion base",(x,y,.019),(.27,.25,.038),plate_steel,.012)
        box("Exhibit stanchion",(x,y,.683),(.116,.115,1.30),steel,.009)
box("Exhibit sign plinth",(-8,-20,.73),(2.14,.38,1.46),blue)
marker("Exhibit name","ORBITER 103",(-8,-20.195,1.09),.24,white)

sections=[]
for y,width,bottom,top in [
    (-17.5,.20,2.77,3.71),(-16.9,1.04,2.57,4.05),(-15.7,1.95,2.39,4.72),
    (-13.6,2.53,2.29,5.73),(-10.7,2.72,2.22,6.67),(-7.3,2.75,2.19,7.18),
    (-4.2,2.76,2.16,7.22),(6.1,2.75,2.17,7.18),(11.8,2.76,2.25,6.99),
    (15.2,2.65,2.41,6.50),(17.2,2.39,2.64,6.05)]:
    points=[]
    for i in range(24):
        a=i*math.tau/24
        c,s=math.cos(a),math.sin(a)
        points.append((width*math.copysign(abs(c)**.82,c),y,
                       (bottom+top+(top-bottom)*math.copysign(abs(s)**.72,s))/2))
    sections.append(points)
fuselage=loft("Insulated fuselage and forward cabin",sections,white)
heat_shield=heat_shield_finish()
underside_arc={}
for ring,points in enumerate(sections):
    arc=0.0
    for column in range(12,25):
        if column>12:
            arc+=math.dist(points[column-1],points[column%24])
        underside_arc[ring*24+column%24]=arc
    middle=underside_arc[ring*24+18]
    for column in range(12,25):
        underside_arc[ring*24+column%24]-=middle
tile_surface(fuselage,[face for face in fuselage.data.polygons
                       if face.index < 240 and face.index%24 >= 12],heat_shield,underside_arc)
def cockpit_panel(name, corners, surface, finish, inset, height):
    """Fit a sealed quadrilateral to the cabin skin using vertical samples."""
    divisions = 8
    stride = divisions + 1
    vertices = []
    faces = []
    for layer in (height, height - .065):
        for row in range(stride):
            t = inset + (1 - 2*inset)*row/divisions
            for column in range(stride):
                u = inset + (1 - 2*inset)*column/divisions
                forward = corners[0].lerp(corners[1], u)
                aft = corners[3].lerp(corners[2], u)
                at = forward.lerp(aft, t)
                hit, _, _, _ = surface.ray_cast((at.x, at.y, 10), (0, 0, -1))
                if hit is None:
                    raise ValueError(f"{name} extends outside the cabin at {at}")
                vertices.append((at.x, at.y, hit.z + layer))
    layer_size = stride**2
    for row in range(divisions):
        for column in range(divisions):
            i = row*stride + column
            quad = (i, i+1, i+stride+1, i+stride)
            faces.append(quad)
            faces.append(tuple(index+layer_size for index in reversed(quad)))
    perimeter = (list(range(divisions)) + [r*stride+divisions for r in range(divisions)]
                 + [divisions*stride+c for c in range(divisions,0,-1)]
                 + [r*stride for r in range(divisions,0,-1)])
    for a,b in zip(perimeter, perimeter[1:]+perimeter[:1]):
        faces.append((b,a,a+layer_size,b+layer_size))

    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    uv = mesh.uv_layers.new()
    for face in mesh.polygons:
        for loop in face.loop_indices:
            # Top and bottom follow the panel grid. The rim has a separate strip.
            index = mesh.loops[loop].vertex_index
            row, column = divmod(index % layer_size, stride)
            if face.index < 2*divisions**2:
                uv.uv[loop].vector = ((column/divisions + face.index%2)*.40, row/divisions*.89)
            else:
                edge = face.index - 2*divisions**2
                along = edge + (index % layer_size != perimeter[edge])
                uv.uv[loop].vector = (along/len(perimeter), .91 + .08*(index >= layer_size))
        face.use_smooth = face.index < 2*divisions**2
    mesh.materials.append(finish)
    panel = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(panel)
    panel.parent = orbiter


skin = fuselage.data
skin.calc_loop_triangles()
cabin_surface = BVHTree.FromPolygons([vertex.co for vertex in skin.vertices],
                                    [tri.vertices for tri in skin.loop_triangles], all_triangles=True)
frames = [
    ((.05,-14.55),(.78,-14.24),(.89,-12.66),(.06,-12.78)),
    ((.85,-14.20),(1.54,-13.68),(1.63,-12.04),(.96,-12.62)),
    ((1.63,-13.58),(2.21,-12.89),(2.25,-11.08),(1.72,-11.96)),
]
for side in (-1,1):
    for footprint in frames:
        corners = [Vector((side*x,y)) for x,y in footprint]
        cockpit_panel("Ceramic cockpit window surround", corners, cabin_surface, tile, 0, .032)
        cockpit_panel("Cockpit glazing panel", corners, cabin_surface, glass, .09, .051)

def recess_wheel_bay(shell, label, center, size, liner):
    cutter = box(label + " cutter", center, size, liner, .09, orbiter)
    recess = shell.modifiers.new(label, "BOOLEAN")
    recess.object = cutter
    recess.material_mode = "TRANSFER"
    bpy.context.view_layer.objects.active = shell
    bpy.ops.object.modifier_apply(modifier=recess.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


main_bay_liner = v.material("Main wheel bay recessed liner", (.16,.183,.185), .27,.55)
main_door_inner = v.material("Main gear door inner panel", (.47,.50,.48), .24,.49)


for side in (-1,1):
    wing=loft("Swept delta wing",[
        [(side*x,y,z) for y,z in ring]
        for x,ring in [
            (2.30,[(-7.0,3.02),(13.5,3.10),(13.5,3.58),(-7.0,3.65)]),
            (5.0,[(1.2,3.00),(13.9,3.12),(13.9,3.53),(1.2,3.48)]),
            (10.4,[(7.9,3.28),(14.5,3.33),(14.5,3.56),(7.9,3.51)]),
            (11.8,[(10.0,3.44),(14.75,3.45),(14.75,3.63),(10.0,3.60)])]],white)
    tile_surface(wing,[face for face in wing.data.polygons if face.normal.z < -.65],heat_shield)
    loft("Heat-resistant wing leading edge",[
        [(side*x,y-.07,z-.01),(side*x,y+.31,z-.01),(side*x,y+.33,z+.24),(side*x,y-.01,z+.24)]
        for x,y,z in [(2.42,-6.65,3.37),(5.0,1.19,3.24),(10.4,7.87,3.29),(11.75,9.93,3.41)]],tile)
    main_gear_y = 8.2
    axle_x = side*2.35
    # Slightly stagger the wing and fuselage lips where their skins overlap.
    recess_wheel_bay(fuselage, "Main gear fuselage recess",
                     (axle_x,8.48,2.38),(1.80,3.00,2.02),main_bay_liner)
    recess_wheel_bay(wing, "Main gear wing recess",
                     (side*2.38,8.51,2.40),(1.83,3.03,1.87),main_bay_liner)
    door_sections = []
    for y, width, rise in ((7.03,.86,.16),(7.17,1.17,.041),(7.38,1.34,0),
                           (9.63,1.34,0),(9.83,1.19,.042),(9.96,.89,.16)):
        door_sections.append([
            (side*(3.28+cross*width*.58),y,3.075-cross*width*.79+rise+depth)
            for cross,depth in ((0,-.045),(1,-.045),(1,.045),(0,.045))
        ])
    door = loft("Open main gear door",door_sections,tile)
    door.data.materials.append(main_door_inner)
    for face in door.data.polygons:
        if face.normal.z > .38:
            face.material_index = 1
    for y in (7.53,9.49):
        box("Main gear door hinge bracket",(side*3.35,y,3.15),
            (.24,.22,.21),main_door_inner,.027,orbiter)
        hinge = v.cylinder("Main gear door hinge pin",(side*3.31,y,3.061),
                           .058,.278,plate_steel,axis_x=False,vertices=20,root=orbiter)
        hinge.rotation_euler.x = math.pi/2
    for offset in (-.34,.34):
        wheel_x = axle_x + offset
        rings = [
            [(wheel_x+axial,main_gear_y+radius*math.cos(step*math.tau/40),
              .72+radius*math.sin(step*math.tau/40)) for step in range(40)]
            for axial,radius in ((-.22,.48),(-.22,.60),(-.19,.67),(-.13,.72),
                                 (.13,.72),(.19,.67),(.22,.60),(.22,.48))
        ]
        loft("Main gear rounded tire",rings,v.RUBBER)
        outward = 1 if offset > 0 else -1
        rim_x = wheel_x + outward*.229
        v.cylinder("Main gear rim flange",(rim_x,main_gear_y,.72),.446,.051,
                   plate_steel,vertices=40,root=orbiter)
        v.cylinder("Main gear hub cap",(rim_x+outward*.046,main_gear_y,.72),
                   .163,.058,v.METAL,vertices=24,root=orbiter)
        for index in range(8):
            angle = index*math.tau/8
            v.cylinder("Main gear rim fastener",(rim_x+outward*.033,
                       main_gear_y+.313*math.cos(angle),.72+.313*math.sin(angle)),
                       .031,.019,v.DARK,vertices=6,root=orbiter)
    v.cylinder("Main gear transverse axle",(axle_x,main_gear_y,.72),.152,.73,
               plate_steel,vertices=24,root=orbiter)
    v.cylinder("Main landing strut",(axle_x,main_gear_y,2.07),.19,2.61,v.METAL,
               axis_x=False,root=orbiter)
gear_paint = v.material("Nose gear satin enamel",(.51,.55,.53),.31,.45)
gear_chrome = v.material("Nose gear polished piston",(.61,.65,.66),.81,.20)
gear_hub = v.material("Nose gear cast wheel alloy",(.42,.43,.42),.63,.40)
gear_y = -12.1
for side in (-1,1):
    x = side*.38
    rings = [
        [(x+offset,gear_y+radius*math.cos(step*math.tau/40),
          .57+radius*math.sin(step*math.tau/40)) for step in range(40)]
        for offset,radius in ((-.18,.443),(-.183,.502),(-.158,.546),(-.11,.57),
                              (.11,.57),(.158,.546),(.183,.502),(.18,.443))
    ]
    loft("Nose gear rounded tire",rings,v.RUBBER)
    v.cylinder("Nose gear rim flange",(side*.551,gear_y,.57),.309,.047,
               gear_hub,vertices=36,root=orbiter)
    v.cylinder("Nose gear axle cap",(side*.579,gear_y,.57),.117,.030,
               gear_paint,vertices=24,root=orbiter)
    for index in range(8):
        angle = index*math.tau/8
        v.cylinder("Nose gear rim fastener",(side*.580,gear_y+.214*math.cos(angle),
                   .57+.214*math.sin(angle)),.021,.020,v.DARK,vertices=6,root=orbiter)
v.cylinder("Nose gear transverse axle",(0,gear_y,.57),.128,.679,
           gear_hub,vertices=24,root=orbiter)
for name,z,radius,depth,finish in (
    ("axle yoke",.666,.197,.318,gear_paint),
    ("polished piston",.994,.119,.436,gear_chrome),
    ("gland ring",1.197,.209,.118,gear_hub),
    ("shock strut barrel",1.697,.195,1.025,gear_paint),
    ("upper bearing",2.190,.242,.210,gear_paint),
):
    v.cylinder("Nose gear "+name,(0,gear_y,z),radius,depth,finish,
               axis_x=False,vertices=32,root=orbiter)
box("Nose gear upper mount",(0,gear_y,2.230),(.56,.65,.154),gear_paint,.036,orbiter)
for label,start,end,radius in (
    ("upper torque link",(0,gear_y-.174,1.476),(0,gear_y-.408,1.160),.075),
    ("lower torque link",(0,gear_y-.408,1.160),(0,gear_y-.160,.822),.075),
    ("drag brace",(0,gear_y+.106,1.485),(0,-10.98,2.274),.084),
):
    a,b = Vector(start),Vector(end)
    link = v.cylinder("Nose gear "+label,(a+b)*.5,radius,(b-a).length,
                      gear_paint,axis_x=False,vertices=20,root=orbiter)
    link.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()
for z,y in ((1.476,gear_y-.174),(1.160,gear_y-.408),(.822,gear_y-.160)):
    v.cylinder("Nose gear torque link pin",(0,y,z),.059,.234,
               gear_hub,vertices=20,root=orbiter)

# Recess the strut into the fuselage and display both doors in their open position.
bay_center = -12.06
bay_liner = v.material("Nose wheel bay liner",(.098,.119,.122),.25,.58)
recess_wheel_bay(fuselage, "Nose wheel bay recess",
                 (0,bay_center,2.14),(1.55,3.22,1.05),bay_liner)
box("Nose wheel bay strut bracket",(0,gear_y,2.47),(.61,.67,.47),
    gear_paint,.036,orbiter)
for side in (-1,1):
    door_sections = []
    for y, width, lift in ((-13.60,.39,.07),(-13.42,.59,.029),(-12.93,.65,0),
                           (-11.20,.65,0),(-10.72,.59,.020),(-10.51,.38,.068)):
        door_sections.append([
            (side*(.756+dx*width),y,2.39-1.22*dx*width+lift+dz)
            for dx,dz in ((0,-.055),(1,-.055),(1,.045),(0,.045))
        ])
    door = loft("Open nose wheel door",door_sections,tile)
    door.data.materials.append(bay_liner)
    for face in door.data.polygons:
        if face.normal.z > .4:
            face.material_index = 1
    for y in (-13.18,-10.97):
        box("Nose wheel door hinge bracket",(side*.828,y,2.41),
            (.224,.235,.159),gear_paint,.023,orbiter)
        hinge = v.cylinder("Nose wheel door hinge pin",(side*.834,y,2.326),
                           .058,.278,gear_hub,axis_x=False,vertices=20,root=orbiter)
        hinge.rotation_euler.x = math.pi/2


loft("Vertical tail and rudder",[
    [(-.45,8.35,6.05),(.45,8.35,6.05),(.45,17.13,6.05),(-.45,17.13,6.05)],
    [(-.32,12.3,9.25),(.32,12.3,9.25),(.32,17.96,9.25),(-.32,17.96,9.25)],
    [(-.13,15.0,13.4),(.13,15.0,13.4),(.13,18.18,13.4),(-.13,18.18,13.4)]
],white)
bell_metal = v.material("Dark satin nozzle shell",(.081,.087,.090),.54,.41)
bell_liner = v.material("Nozzle liner",(.038,.042,.044),.30,.53)
# The rolled lip and subtle ribs are modeled on the exhibit exterior.
bell_profile = [
    (16.88,.55),(17.16,.60),(17.19,.646),(17.27,.655),(17.31,.629),
    (17.46,.698),(17.60,.765),(17.76,.835),(17.92,.895),
    (18.10,.960),(18.25,1.023),(18.30,1.063),(18.39,1.071),
    (18.418,1.045),(18.418,.980),(18.377,.957),(18.23,.913),
    (18.06,.852),(17.88,.785),(17.70,.708),(17.52,.613),(17.42,.528),
]
for x,z in ((-1.49,3.95),(1.49,3.95),(0,5.67)):
    sections = []
    for index,(y,radius) in enumerate(bell_profile):
        section = []
        for sample in range(96):
            angle = sample*math.tau/96
            rib = .012*math.cos(24*angle) if 5 <= index <= 10 else 0
            section.append((x+(radius+rib)*math.cos(angle),y,z+(radius+rib)*math.sin(angle)))
        sections.append(section)
    bell = loft("Orbiter engine bell",sections,bell_metal)
    bell.data.materials.append(bell_liner)
    for face in bell.data.polygons:
        centre = face.center
        radial = Vector((centre.x-x,0,centre.z-z))
        if face.normal.dot(radial) < -.05 or (face.normal.y > .9 and centre.y < 17.45):
            face.material_index = 1

# Two orbital-maneuvering pods flank the tail and taper into the fuselage.
for side in (-1, 1):
    pod_sections = []
    for y, x, z, width, height in (
        (10.4,1.71,5.55,.18,.16),(11.3,1.81,5.56,.42,.33),
        (12.7,1.98,5.59,.66,.55),(14.6,2.13,5.61,.80,.71),
        (16.15,2.25,5.63,.83,.76),(16.89,2.25,5.60,.76,.69),
        (17.07,2.25,5.59,.67,.59),
    ):
        pod_sections.append([
            (side*x + width*math.cos(angle), y, z + height*math.sin(angle))
            for angle in (sample*math.tau/40 for sample in range(40))
        ])
    pod = loft("Orbiter maneuvering pod",pod_sections,white)
    pod.data.materials.append(tile)
    for face in pod.data.polygons:
        if face.normal.y > .97 and face.center.y > 17.0:
            face.material_index = 1

    # The smaller bell has a rolled rim and a recessed, darker interior.
    pod_bell = loft("Orbiter maneuvering bell",[
        [(side*2.25+r*math.cos(angle),y,5.59+r*math.sin(angle))
         for angle in (sample*math.tau/48 for sample in range(48))]
        for y,r in (
            (17.02,.245),(17.16,.268),(17.40,.381),(17.63,.488),
            (17.70,.497),(17.73,.459),(17.67,.433),(17.43,.345),(17.24,.232),
        )
    ],bell_metal)
    pod_bell.data.materials.append(bell_liner)
    for face in pod_bell.data.polygons:
        radial = Vector((face.center.x-side*2.25,0,face.center.z-5.59))
        if face.normal.dot(radial) < -.05 or (face.normal.y > .9 and face.center.y < 17.30):
            face.material_index = 1

bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/"source_blender/rymdhamnen.blend"))
bpy.ops.export_scene.gltf(filepath=str(ROOT/"environment/rymdhamnen.glb"),
                        export_format="GLB",export_apply=True)
