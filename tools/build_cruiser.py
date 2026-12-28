"""Build the low, sea-green 1960s hardtop used by cruising traffic."""
import math
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).resolve().parent))
from build_vehicles import (clear_scene, cube, cylinder, material, mesh_from_rings,
    export_vehicle, profile_loft, SOURCE_DIR, GLASS, DARK, RUBBER,
    METAL as SATIN_ALLOY, HEADLAMP, RED_LAMP)

clear_scene()
root=bpy.data.objects.new("Sjöstad hardtop",None)
bpy.context.collection.objects.link(root)
paint=material("Seafoam enamel",(.258,.435,.412),0,.24)
PAINT_WHITE=material("Ivory enamel",(.87,.86,.78),0,.26)
METAL=material("Polished brightwork",(.71,.74,.75),.96,.18)
whitewall=material("Warm white sidewall",(.74,.72,.64),0,.68)
wheel_sets=[]
def box(name,xyz,size,finish,bevel=.022):
    return cube(name,xyz,size,finish,min(bevel,.36*min(size)),root)
def axle_part(name,x,y,r,d,finish):
    return cylinder(name,(x,y,.35),r,d,finish,True,48,root)
def round_lamp(name,x,y,z,r,finish):
    lamp=cylinder(name,(x,y,z),r,.05,finish,False,32,root)
    lamp.rotation_euler.x=math.pi/2

body=mesh_from_rings("Long-waisted body",[
    (-2.77,.92,.29,.78,.85),(-2.65,1.00,.24,.82,.89),
    (-1.83,1.025,.22,.87,.93),(-.81,1.015,.21,.87,.91),
    (.45,1.005,.21,.85,.90),(1.67,1.025,.22,.87,.96),
    (2.72,.99,.27,.89,.96),(2.79,.95,.30,.87,.92)],paint,root,.032)
for y in [-1.65,1.64]:
    bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=.385,depth=2.4,
        location=(0,y,.35),rotation=(0,math.pi/2,0))
    cutter=bpy.context.object
    mod=body.modifiers.new("Wheel arch","BOOLEAN")
    mod.object=cutter
    mod.operation="DIFFERENCE"
    bpy.context.view_layer.objects.active=body
    bpy.ops.object.modifier_apply(modifier=mod.name)
    bpy.data.objects.remove(cutter,do_unlink=True)
    for side in [-1,1]:
        tyre = axle_part("Däck",side*.9,y,.35,.21,RUBBER)
        # Inset the outward cap so the white rubber shares the tyre surface.
        tyre.data.materials.append(whitewall)
        mesh = bmesh.new()
        mesh.from_mesh(tyre.data)
        cap = max(mesh.faces, key=lambda face: side * face.calc_center_median().z)
        assert len(cap.verts) == 48
        for width in (.012, .060):
            inset = bmesh.ops.inset_individual(mesh, faces=[cap], thickness=width, depth=0)
        for face in inset["faces"]:
            face.material_index = 1
        mesh.to_mesh(tyre.data)
        mesh.free()
        rim = axle_part("Alloy wheel",side*1.007,y,.244,.025,SATIN_ALLOY)
        axle_part("Wheel hub",side*1.021,y,.197,.029,DARK)
        wheel_sets.append([rim])
        for i in range(5):
            a=i*math.tau/5
            spoke=box("Alloy wheel spoke",(side*1.043,y+.11*math.sin(a),.35+.11*math.cos(a)),(.025,.065,.197),SATIN_ALLOY)
            spoke.rotation_euler.x=-a
            wheel_sets[-1].append(spoke)
# Keep the footwell below the window line so the seats sit inside the body.
cavity = box("Cabin cavity", (0,.09,.875), (1.67,1.96,.78), DARK,.045)
cut = body.modifiers.new("Passenger compartment", 'BOOLEAN')
cut.object = cavity
cut.operation = 'DIFFERENCE'
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(cavity, do_unlink=True)

leather = material("Ivory leather", (.72,.65,.49), 0,.51)
leather_insert = material("Pleated biscuit leather", (.56,.45,.30), 0,.61)
box("Cabin carpet", (0,.09,.498), (1.64,1.92,.025), DARK,.009)
for y in (-.20,.78):
    box("Bench seat base", (0,y,.573), (1.51,.49,.147), leather,.085)
    backrest = box("Bench seat backrest", (0,y+.225,.803), (1.52,.159,.402), leather,.055)
    backrest.rotation_euler.x = -.105
    for side in (-1,1):
        for index in range(6):
            x = side*(.084 + .103*index)
            pleat = box("Upholstery pleat", (x,y+.143,.815),
                        (.096,.045,.268), leather_insert,.016)
            pleat.rotation_euler.x = -.105

# The upholstered hardtop door cards carry a bright divider and manual hardware.
door_vinyl = material("Saddle door vinyl",(.298,.185,.106),0,.56)
for side in (-1,1):
    stations = ((-.711,.40),(-.694,.82),(-.655,1),(-.39,1),
                (.22,1),(.520,1),(.557,.89),(.578,.49))
    profile_loft("Cruiser door card",[
        [(side*x,y,.684+height*taper) for x,height in (
            (.850,-.164),(.816,-.164),(.796,-.146),(.790,-.094),
            (.799,.067),(.785,.144),(.802,.175),(.838,.176),(.850,.153))]
        for y,taper in stations
    ],leather,root,unwrap=True)

    pleat_stations = [(-.638,.14,0),(-.625,.86,0)]
    for seam in range(19):
        at = -.603+seam*.060
        pleat_stations.extend(((at-.012,1,.002),(at,1,.008),(at+.015,1,.009),
                               (at+.039,1,.002)))
    pleat_stations.append((.530,.28,0))
    profile_loft("Cruiser door pleated insert",[
        [(side*x,y,.631+height*taper) for x,height in (
            (.803,-.082),(.793-inset,-.082),(.785-inset,-.064),
            (.783-inset,.063),(.791-inset,.089),(.810,.089))]
        for y,taper,inset in pleat_stations
    ],door_vinyl,root,unwrap=True)
    for z, x in ((.733,.798),(.846,.802)):
        profile_loft("Cruiser door stainless strip",[
            [(side*(x+dx*taper),y,z+dz*taper) for dx,dz in (
                (.009,-.008),(-.002,-.008),(-.010,-.003),
                (-.010,.003),(-.002,.008),(.009,.008))]
            for y,taper in ((-.664,.42),(-.626,1),(.465,1),(.518,.40))
        ],METAL,root,unwrap=True)

    box("Cruiser door armrest bright base",(side*.779,-.287,.752),
        (.083,.332,.045),METAL,.013)
    profile_loft("Cruiser door padded armrest",[
        [(side*(.781+dx*taper),y,.783+dz*taper) for dx,dz in (
            (.037,-.023),(-.036,-.021),(-.066,-.006),(-.061,.014),
            (-.042,.029),(.020,.030),(.037,.013))]
        for y,taper in ((-.507,.47),(-.485,.82),(-.425,1),(-.174,1),(-.124,.76),(-.107,.44))
    ],leather,root,unwrap=True)
    cylinder("Cruiser door crank rosette",(side*.787,-.528,.802),.025,.016,METAL,
             vertices=24,root=root)
    profile_loft("Cruiser door window crank",[
        [(side*(depth+dx),y+dy,z) for dx,dy in ((-.006,-.007),(.006,-.007),
                                               (.006,.007),(-.006,.007))]
        for depth,y,z in ((.781,-.528,.802),(.766,-.544,.789),(.756,-.556,.774))
    ],METAL,root,unwrap=True)
    cylinder("Cruiser door crank knob",(side*.745,-.556,.774),.010,.020,door_vinyl,
             vertices=20,root=root)
    box("Cruiser door release escutcheon",(side*.786,-.381,.832),(.016,.099,.037),DARK,.012)
    box("Cruiser door release lever",(side*.772,-.376,.832),(.026,.079,.011),METAL,.005)

box("Padded dashboard", (0,-.743,.977), (1.66,.35,.155), paint,.055)
box("Dashboard stainless fascia", (0,-.564,.966), (1.46,.023,.088), METAL,.008)
box("Horizontal speedometer", (.420,-.549,.982), (.405,.021,.060), DARK,.007)
for index in range(13):
    height = .027 if index % 3 == 0 else .015
    box("Speedometer tick", (.248+.028*index,-.536,.969+height/2),
        (.003,.003,height), PAINT_WHITE,.001)
for x in (-.188,-.123,.110):
    knob = cylinder("Dashboard control knob", (x,-.545,.946), .013,.019,
                    DARK,False,16,root)
    knob.rotation_euler.x = math.pi/2

bpy.ops.mesh.primitive_torus_add(major_segments=48, minor_segments=10,
                                 major_radius=.173, minor_radius=.014,
                                 location=(.43,-.469,1.067),
                                 rotation=(math.radians(69),0,0))
rim = bpy.context.object
rim.name = "Cruiser steering rim"
rim.parent = root
rim.data.materials.append(leather)
for face in rim.data.polygons:
    face.use_smooth = True
box("Steering horn bar", (.43,-.469,1.067), (.328,.026,.022), METAL,.006)
box("Steering hub", (.43,-.482,1.067), (.088,.061,.055), DARK,.017)
column_start = Vector((.43,-.572,.896))
column_end = Vector((.43,-.483,1.065))
column_axis = column_end - column_start
column = cylinder("Steering column", (column_start + column_end)*.5,
                  .018,column_axis.length,DARK,False,16,root)
column.rotation_euler = column_axis.to_track_quat('Z','Y').to_euler()

for label, x, width, height in (
    ("Cruiser brake", .480, .119, .073),
    ("Cruiser accelerator", .345, .046, .128),
):
    pedal = box(label + " pedal", (x,-.612,.593), (width,.031,height), RUBBER,.011)
    pedal.rotation_euler.x = -.30
    support = cylinder(label + " support", (x,-.6445,.6765),.010,.180,DARK,False,16,root)
    support.rotation_euler.x = math.radians(10.6)

# Form the windshield and backlight as shallow compound curves. The side
# panes share their corner positions and the pillars cover the seams.
def curved_pane(upper, lower, wrap):
    rows = []
    for fraction in (0, .25, .50, .75, 1):
        width,y,z = [lo+(hi-lo)*fraction for lo,hi in zip(lower,upper)]
        rows.append([
            (u*width, y + wrap*(.82-.68*fraction)*u**2, z - .023*fraction*u**2)
            for u in (-1 + 2*i/20 for i in range(21))
        ])
    return rows


front = curved_pane((.756,-.52,1.48),(.889,-1.126,.925),.228)
rear = curved_pane((.758,.52,1.48),(.908,1.31,.929),-.255)
side_panes = [[[front[row][edge], rear[row][edge]] for row in range(len(front))]
              for edge in (0,-1)]
vertices, faces, coordinates = [], [], []
for panel_index, rows in enumerate([front,rear,*side_panes]):
    row_size = len(rows[0])
    offset = len(vertices)
    vertices.extend(point for row in rows for point in row)
    for row in range(len(rows)-1):
        for column in range(row_size-1):
            corners = ((row,column),(row,column+1),(row+1,column+1),(row+1,column))
            if panel_index in (1,2):
                corners = corners[::-1]
            faces.append(tuple(offset+r*row_size+c for r,c in corners))
            coordinates.append([
                ((panel_index + .035 + .93*c/(row_size-1))/4,
                 .035+.93*r/(len(rows)-1)) for r,c in corners
            ])
mesh = bpy.data.meshes.new("Four curved cabin panes")
mesh.from_pydata(vertices,[],faces)
mesh.materials.append(GLASS)
uv = mesh.uv_layers.new(name="Pane UV")
for polygon, mapping in zip(mesh.polygons,coordinates):
    polygon.use_smooth = True
    for loop, point in zip(polygon.loop_indices,mapping):
        uv.data[loop].uv = point
glazing = bpy.data.objects.new("Wraparound glazing",mesh)
bpy.context.collection.objects.link(glazing)
glazing.parent = root


def glazing_trim(name, points, radius):
    rings = []
    points = [Vector(point) for point in points]
    for index, point in enumerate(points):
        tangent = (points[min(index+1,len(points)-1)] - points[max(index-1,0)]).normalized()
        across = tangent.cross(Vector((0,0,1))).normalized()
        normal = tangent.cross(across)
        rings.append([point + radius*(math.cos(angle)*across + math.sin(angle)*normal)
                      for angle in (math.tau*i/10 for i in range(10))])
    profile_loft(name,rings,METAL,root,unwrap=True)


for name, pane in (("Windshield",front),("Rear window",rear)):
    glazing_trim(name+" lower stainless surround",pane[0],.014)
    glazing_trim(name+" upper stainless surround",pane[-1],.012)
for edge in (0,-1):
    glazing_trim("Windshield pillar", [row[edge] for row in front], .024)
box("Ivory hardtop",(0,0,1.49),(1.62,1.14,.092),PAINT_WHITE,.045)
for side in [-1,1]:
    edge = 0 if side < 0 else -1
    # Carry the hardtop down to the quarter panel along the wraparound glass.
    pillar_sections = []
    seal_path = []
    for index,row in enumerate(rear):
        t = index/(len(rear)-1)
        x,y,z = row[edge]
        width = .162-.094*t
        forward = .183-.071*t
        if index == 0:
            z -= .034
        elif index == len(rear)-1:
            z += .012
        pillar_sections.append([
            (x+side*dx,y+dy,z)
            for dx,dy in (
                (-.017,.010),(.004,.033),(.035,.025),
                (.059,-forward*.20),(.053,-forward*.68),
                (.022,-forward),(-.057,-forward*.83),
                (-width*.56,-forward*.30),(-width*.45,-.012),
            )
        ])
        seal_path.append(Vector(row[edge])+Vector((-side*.023,.008,0)))
    profile_loft("Shaped hardtop rear pillar",pillar_sections,paint,root,unwrap=True)
    glazing_trim("Rear window pillar stainless edge",seal_path,.009)
    box("Stainless beltline",(side*1.013,0,.776),(.029,5.22,.047),METAL)
    box("Door handle",(side*.982,.24,.827),(.088,.166,.035),METAL)
    # Stack horizontal sections to sweep the trailing edge back above the lamps.
    def blade(z, start, end, radius, inset):
        return [(side*(.896+radius*factor),start+(end-start)*t,z+inset)
                for t,factor in ((0,0),(.07,.48),(.34,.91),(.72,1),(.96,.75),
                                 (1,.48),(1,-.48),(.96,-.75),(.72,-1),(.34,-.91),(.07,-.48))]
    fin = [(.824,1.31,2.749,.116),(.927,1.46,2.778,.106),
           (.990,1.92,2.796,.086),(1.095,2.36,2.843,.059),
           (1.214,2.705,2.916,.034),(1.287,2.886,2.961,.018),
           (1.303,2.939,2.966,.010)]
    profile_loft("Swept rear fender fin", [blade(*row,0) for row in fin],paint,root)
    profile_loft("Chrome fin crown", [
        [(side*(.896+dx*r),start+dy,z+dz) for dx,dy,dz in
         ((-.25,.017,-.008),(.25,.017,-.008),(.29,.006,.003),
          (.14,-.005,.009),(-.14,-.005,.009),(-.29,.006,.003))]
        for z,start,_,r in fin[1:]
    ],METAL,root)
    # Recessed round bumper outlets with a rolled bright rim.
    def outlet(name, rings, finish):
        profile_loft(name, [
            [(side*.837+radius*math.cos(t),y,.567+radius*math.sin(t))
             for t in (math.tau*i/32 for i in range(32))]
            for y,radius in rings
        ],finish,root)
    outlet("Bumper nacelle",[(2.673,.166),(2.780,.180),(2.894,.165),
                             (2.916,.147),(2.913,.127),(2.855,.115)],METAL)
    outlet("Nacelle shadow",[(2.856,.116),(2.871,.118)],DARK)
    outlet("Recessed reflector",[(2.866,.075),(2.889,.071),(2.894,.060)],METAL)
    for x in [.66,.87]:
        round_lamp("Lamp bezel",side*x,-2.755,.707,.104,METAL)
        round_lamp("Sealed beam",side*x,-2.787,.707,.091,HEADLAMP)
    for x in (.819, .962):
        # The lens is seated in a rolled chrome lip, with its tapered end aft.
        for name, stations, finish in (
            ("Bullet tail bezel", ((2.516, .017), (2.763, .069), (2.811, .064),
                                  (2.830, .057), (2.830, .049), (2.810, .047)), METAL),
            ("Ruby tail lens", ((2.827, .051), (2.847, .051), (2.879, .046),
                                (2.910, .033), (2.929, .017), (2.935, .006)), RED_LAMP),
        ):
            profile_loft(name, [
                [(side * x + radius * math.cos(angle), y, .954 + radius * math.sin(angle))
                 for angle in (math.tau * step / 32 for step in range(32))]
                for y, radius in stations
            ], finish, root, unwrap=True)
box("Chrome bumper",(0,-2.79,.42),(2.04,.14,.115),METAL,.05)
# Bow the centre panel around the boot, tying the two bumper pods together.
for name, finish, profile in [
    ("Rolled bumper sill", METAL, [(-.035,.371),(.061,.381),(.086,.415),(.083,.454),
                                  (.058,.476),(-.032,.476)]),
    ("Boot lip", METAL, [(-.023,.703),(.048,.706),(.057,.723),(.035,.743),(-.024,.747)])]:
    profile_loft(name, [[(x,2.802+.063*(1-abs(x)/.726)**2+dy,z)
                         for dy,z in profile] for x in (-.726,-.51,-.26,0,.26,.51,.726)],finish,root)
# A continuous folded panel keeps the vertical flutes in one mesh.
folds = []
for i in range(-19,20):
    for offset, depth in ((-.017,.018),(-.006,.020),(-.003,.034),(.003,.034),(.006,.020)):
        x = i*.036 + offset
        y = 2.802 + .063*(1-abs(x)/.726)**2
        folds.append([(x,y-.025,.459),(x,y+depth,.459),
                      (x,y+depth,.714),(x,y-.025,.714)])
grille = profile_loft("Inset tail grille", folds, DARK, root, unwrap=True)
grille.data.materials.append(METAL)
for face in grille.data.polygons:
    face.use_smooth = False
    if len(face.vertices) == 4 and face.index % 20 == 9:
        face.material_index = 1
box("Grille recess",(0,-2.77,.69),(1.06,.08,.26),DARK)
for i in range(5):
    box("Grille blade",(0,-2.82,.588+i*.046),(1.07,.025,.014),METAL,.004)
# Unwrap the final body triangles, including the narrow edges of the cutout.
bpy.context.view_layer.objects.active = body
triangles = body.modifiers.new("Body export triangles", 'TRIANGULATE')
triangles.keep_custom_normals = True
for modifier in list(body.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
uv_parts = [part for part in root.children_recursive
            if part.type == "MESH" and (not part.data.uv_layers or part == body or part.name.startswith("Däck"))]
if uv_parts:
    bpy.ops.object.select_all(action="DESELECT")
    for part in uv_parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = uv_parts[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.015)
    bpy.ops.object.mode_set(mode="OBJECT")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Raggarbil.blend"))

# Keep editable trim separate in the source. Batch only fixed metalwork for export.
# Brake lenses and bumper pods retain their individual bounds for lighting.
for wheel in wheel_sets:
    bpy.ops.object.select_all(action="DESELECT")
    for obj in wheel:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = wheel[0]
    bpy.ops.object.join()

for prefixes in [
    ("Grille blade",),
    ("Chrome fin crown", "Bullet tail bezel", "Recessed reflector", "Boot lip",
     "Rolled bumper sill", "Rear window pillar stainless edge"),
    ("Windshield pillar", "Windshield lower stainless surround",
     "Windshield upper stainless surround", "Rear window lower stainless surround",
     "Rear window upper stainless surround"),
]:
    parts = [obj for obj in root.children if obj.name.startswith(prefixes)]
    assert all(not obj.modifiers and obj.data.materials[0] == METAL for obj in parts)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
export_vehicle(root,"raggarbil.glb")
