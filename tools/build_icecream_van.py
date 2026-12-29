"""Generate the Sjöstaden freezer van, with service hatches and roof loudspeakers."""
import math
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v

v.clear_scene()
bpy.context.preferences.filepaths.save_version = 0
root = bpy.data.objects.new("Sjöstadsglass", None)
bpy.context.collection.objects.link(root)
blue = v.material("Glacier blue enamel", (.09, .57, .81), .25, .28)
ink = v.material("Marine blue signwriting", (.012, .058, .21))
pink = v.material("Strawberry ice", (.96, .2, .43))
mint = v.material("Pistachio ice", (.24, .79, .48))
cream = v.material("Vanilla ice", (.98, .83, .55))


def box(name, pos, size, mat, radius=.025):
    return v.cube(name, pos, size, mat, min(radius,.40*min(size)), root)


def disc(name, pos, radius, depth, mat):
    return v.cylinder(name, pos, radius, depth, mat, root=root)


def van_tire(side, y):
    # Axial profile from the inner bead to the outer bead.
    profile = [
        (-.130,.251),(-.130,.345),(-.123,.374),(-.105,.393),
        (-.083,.405),(-.069,.405),(-.064,.392),(-.053,.392),(-.048,.405),
        (-.013,.405),(-.006,.392),(.006,.392),(.013,.405),
        (.048,.405),(.053,.392),(.064,.392),(.069,.405),(.083,.405),
        (.105,.393),(.123,.374),(.130,.345),(.130,.251),
    ]
    # Tread sipes sweep back toward the shoulders. The return under the rim
    # closes the rubber carcass without caps crossing the wheel centre.
    rings = []
    blocks = 32
    for offset, radius in profile + profile[:1]:
        shoulder = abs(offset)
        cut_depth = .007 if radius > .400 else (.004 if radius > .382 else 0)
        sweep = .33*shoulder/.105 + (.14 if shoulder < .015 else 0)
        ring = []
        for block in range(blocks):
            for phase, cut in ((0,0),(.09,1),(.26,1),(.36,0),(.70,0)):
                angle = math.tau*(block + phase + sweep)/blocks
                distance = radius-cut*cut_depth
                ring.append((side*.91+offset, y+distance*math.sin(angle),
                             .405+distance*math.cos(angle)))
        rings.append(ring)
    tire = v.profile_loft("Däck",rings,v.RUBBER,root,close_ends=False,unwrap=True)
    weld = tire.modifiers.new("Closed inner bead seam", "WELD")
    weld.merge_threshold = .00001


cab_glass = v.material("Transparent cab glass", (.18,.28,.33), .0,.26)
cab_glass.surface_render_method = "BLENDED"
next(node for node in cab_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .33


def rounded_hatch_outline(x, y, z, half_width, half_height, radius):
    points = []
    for corner, (side_y, side_z) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
        for segment in range(9):
            angle = (corner + segment / 8) * math.pi / 2
            points.append((x, y + side_y * (half_width - radius) + radius * math.cos(angle),
                           z + side_z * (half_height - radius) + radius * math.sin(angle)))
    return points



def window(name, vertices):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], [(0, 1, 2, 3)])
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    mesh.materials.append(cab_glass)
    obj.parent = root


def window_gasket(name, vertices):
    gasket = bpy.data.curves.new(name, "CURVE")
    gasket.dimensions = "3D"
    gasket.bevel_depth = .012
    gasket.bevel_resolution = 3
    outline = gasket.splines.new("POLY")
    outline.points.add(len(vertices)-1)
    for point, vertex in zip(outline.points, vertices):
        point.co = (*vertex,1)
    outline.use_cyclic_u = True
    rubber_trim = bpy.data.objects.new(gasket.name,gasket)
    bpy.context.collection.objects.link(rubber_trim)
    gasket.materials.append(v.RUBBER)
    rubber_trim.parent = root


box("Chassis", (0, 0, .54), (1.45, 5.65, .26), v.DARK)
cab = v.mesh_from_rings("Pressed steel bonnet and cab", [
    (-2.98,.85,.53,1.03,1.10), (-2.79,.98,.52,1.21,1.33),
    (-2.04,1.0,.57,1.37,1.49), (-1.25,1.0,.63,2.30,2.46),
    (-.46,1.0,.64,2.32,2.48)], blue, root)
def open_cab_panel(outline, depth):
    count = len(outline)
    vertices = outline + [tuple(Vector(vertex) + Vector(depth)) for vertex in outline]
    faces = [tuple(reversed(range(count))), tuple(range(count, 2*count))]
    for i in range(count):
        following = (i+1) % count
        faces.append((i, following, following+count, i+count))
    mesh = bpy.data.meshes.new("Cab opening cutter")
    mesh.from_pydata(vertices, [], faces)
    geometry = bmesh.new()
    geometry.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(geometry, faces=geometry.faces)
    geometry.to_mesh(mesh)
    geometry.free()
    cutter = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(cutter)
    modifier = cab.modifiers.new("Glazed opening", "BOOLEAN")
    modifier.object = cutter
    bpy.context.view_layer.objects.active = cab
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(cutter, do_unlink=True)


# Form the footwell and cabin void while retaining the outer bonnet, pillars and roof.
open_cab_panel([
    (-.88, -1.84, .811), (-.88, -.54, .811),
    (-.88, -.54, 2.26), (-.88, -1.27, 2.26),
], (1.76, 0, 0))

# The windscreen follows both halves of the crowned steel cab surface.
windscreen = [
    (0,-2.017,1.568),(.708,-2.017,1.534),(.688,-1.286,2.431),
    (0,-1.286,2.464),(-.688,-1.286,2.431),(-.708,-2.017,1.534),
]
# Cut from just outside the glass to just behind the seats.
front_opening = [(x*.975, y-.11, 1.99+(z-1.99)*.96) for x,y,z in windscreen]
open_cab_panel(front_opening[:4], (0,1.43,0))
open_cab_panel(front_opening[3:]+front_opening[:1], (0,1.43,0))
box("Cab dashboard",(0,-1.86,1.52),(1.36,.30,.12),v.DARK,.035)
box("Driver seat back",(.47,-.92,1.77),(.38,.11,.54),v.DARK,.042)
window("Swept windscreen", windscreen[:4])
window("Swept windscreen", windscreen[3:]+windscreen[:1])
window_gasket("Windscreen gasket", windscreen)
for pivot_x in (-.52,.10):
    pivot = Vector((pivot_x,-2.079,1.501))
    blade_start = Vector((pivot_x+.102,-1.958,1.658))
    blade_end = Vector((pivot_x+.412,-1.903,1.738))
    blade_midpoint = (blade_start+blade_end)/2
    v.cylinder("Wiper spindle cap",pivot,.024,.028,v.DARK,False,20,root)
    arm = box("Wiper arm",(pivot+blade_midpoint)/2,
              ((blade_midpoint-pivot).length,.017,.016),v.DARK,.004)
    arm.rotation_euler = (blade_midpoint-pivot).to_track_quat("X","Z").to_euler()
    blade = box("Wiper blade",blade_midpoint,
                ((blade_end-blade_start).length,.021,.018),v.RUBBER,.004)
    blade.rotation_euler = (blade_end-blade_start).to_track_quat("X","Z").to_euler()
freezer_body = box("Freezer body", (0,1.25,1.72), (2.14,3.43,1.76), blue,.075)
cavity = box("Serving hatch opening cutter", (.98,1.25,1.56), (.69,.99,1.06), v.DARK,.045)
cut = freezer_body.modifiers.new("Freezer service opening","BOOLEAN")
cut.object = cavity
cut.operation = "DIFFERENCE"
bpy.context.view_layer.objects.active = freezer_body
bpy.ops.object.modifier_apply(modifier=cut.name)
bpy.data.objects.remove(cavity,do_unlink=True)
box("Freezer liner back",(.646,1.25,1.56),(.035,.96,1.03),v.PAINT_WHITE,.009)
# A recessed diffuser sits between the folded edges of the service light.
light_diffuser = v.material("Opal freezer light diffuser",(.81,.87,.91),0,.36,.65)
light_profile = (
    (1.012,2.088),(1.054,2.088),(1.060,2.082),(1.060,2.052),
    (1.053,2.052),(1.053,2.072),(1.013,2.072),(1.013,2.052),
    (1.006,2.052),(1.006,2.082),
)
v.profile_loft("Serving light folded housing", [
    [(x,y,z) for x,z in light_profile] for y in (.831,1.669)
],v.METAL,root,unwrap=True)
box("Serving light opal diffuser",(1.033,1.25,2.063),(.042,.800,.017),light_diffuser,.004)
for y in (.829,1.671):
    box("Serving light end cap",(1.033,y,2.071),(.053,.010,.038),v.DARK,.004)
for height in (1.18,1.52):
    box("Insulated freezer drawer",(.793,1.25,height),(.385,.91,.267),v.METAL,.026)
    box("Freezer drawer gasket",(.986,1.25,height),(.014,.889,.239),v.RUBBER,.004)
    box("Freezer drawer face",(.994,1.25,height),(.023,.875,.225),v.PAINT_WHITE,.008)
    for offset in (-.110,.110):
        box("Drawer pull mounting plate",(1.006,1.25+offset,height),(.010,.042,.034),v.DARK,.003)
    pull_path = [
        Vector((1.009, -.110)), Vector((1.034, -.110)),
        Vector((1.047, -.106)), Vector((1.056, -.096)),
        Vector((1.059, -.081)), Vector((1.059, .081)),
        Vector((1.056, .096)), Vector((1.047, .106)),
        Vector((1.034, .110)), Vector((1.009, .110)),
    ]
    pull_rings = []
    for index, point in enumerate(pull_path):
        tangent = (pull_path[min(index+1,len(pull_path)-1)] -
                   pull_path[max(index-1,0)]).normalized()
        cross = Vector((-tangent.y,tangent.x))
        pull_rings.append([
            (point.x + cross.x*.010*math.cos(angle),
             1.25 + point.y + cross.y*.010*math.cos(angle),
             height + .012*math.sin(angle))
            for angle in (math.tau*i/12 for i in range(12))
        ])
    v.profile_loft("Freezer drawer pull",pull_rings,v.METAL,root,unwrap=True)
box("Display cooler insulated base",(.839,1.25,1.735),(.377,.912,.167),v.PAINT_WHITE,.016)
box("Display cooler steel lip",(.840,1.25,1.812),(.386,.898,.027),v.METAL,.007)
for offset, flavour, finish in ((-.287,"Vanilla",cream),(0,"Strawberry",pink),(.287,"Pistachio",mint)):
    tray_y = 1.25 + offset
    tray_outline = ((-1,-.82),(-.86,-1),(.86,-1),(1,-.82),
                    (1,.82),(.86,1),(-.86,1),(-1,.82))
    v.profile_loft(f"{flavour} stainless display tray", [
        [(.839 + width*x,tray_y + depth*y,z) for x,y in tray_outline]
        for z,width,depth in ((1.821,.142,.118),(1.878,.170,.128),(1.889,.174,.132),
                              (1.892,.163,.121),(1.882,.152,.113),(1.833,.132,.107))
    ],v.METAL,root,unwrap=True)
    ice_rings = []
    for z,scale in ((1.851,.79),(1.895,1.0),(1.937,.77),(1.958,.38),(1.962,.09)):
        ice_rings.append([
            (.839 + scale*.144*math.cos(angle), tray_y + scale*.106*math.sin(angle),
             z + .009*scale*math.sin(3*angle + offset*3))
            for angle in (math.tau*i/24 for i in range(24))
        ])
    v.profile_loft(f"{flavour} ice in tray",ice_rings,finish,root,unwrap=True)

box("Front bumper", (0,-2.97,.69), (1.91,.17,.30), v.DARK,.08)
box("Recessed radiator core",(0,-2.983,.997),(1.11,.035,.281),v.BLACK,.018)
for x in (-.566,.566):
    box("Grille side frame",(x,-3.036,.997),(.053,.116,.308),v.DARK,.016)
for z in (.857,1.137):
    box("Grille horizontal frame",(0,-3.036,z),(1.10,.116,.041),v.DARK,.011)
for index in range(23):
    x = (index-11)*.046
    box("Radiator cooling fin",(x,-3.006,.997),(.015,.018,.235),v.DARK,.003)
for z in (.921,.997,1.073):
    box("Grille louvre",(0,-3.054,z),(1.083,.062,.025),v.METAL,.006)
reverse_glass = v.material("Reverse lamp ice van lens", (.79,.87,.93), .12,.23)
signal_glass = v.material("Amber indicator glass", (.96,.34,.018), .12,.26)
mirror_glass = v.material("Door mirror glass", (.45,.55,.62), .88,.13)
for side in (-1,1):
    s = side
    # Keep the glass inside the flat portion of the cab side below its shoulder.
    door_window = [
        (s*1.012,-1.738,1.535),(s*1.012,-.56,1.535),
        (s*1.012,-.56,2.095),(s*1.012,-1.257,2.095),
    ]
    opening = [(x, -1.12+(y+1.12)*.94, 1.82+(z-1.82)*.94) for x,y,z in door_window]
    if side < 0:
        opening.reverse()
    open_cab_panel(opening, (-side*.48,0,0))
    window("Cab door window", door_window)
    window_gasket("Cab window gasket", door_window)
    box("Mirror mounting plate",(s*1.008,-1.77,1.566),(.047,.157,.145),v.DARK,.017)
    box("Mirror arm",(s*1.113,-1.77,1.581),(.224,.071,.070),v.DARK,.016)
    v.cylinder("Mirror folding pivot",(s*1.205,-1.77,1.619),.051,.102,
               v.DARK,False,24,root)
    box("Door mirror housing",(s*1.221,-1.766,1.754),(.190,.164,.300),v.DARK,.038)
    box("Mirror glass gasket",(s*1.221,-1.683,1.754),(.164,.020,.267),v.RUBBER,.009)
    box("Door mirror glass",(s*1.221,-1.670,1.754),(.146,.010,.247),mirror_glass,.004)
    box("Cab handle gasket",(s*1.006,-.67,1.34),(.018,.255,.083),v.RUBBER,.008)
    box("Cab handle pocket",(s*1.017,-.67,1.34),(.020,.231,.068),v.DARK,.013)
    for y in (-.752,-.647):
        box("Cab handle support",(s*1.031,y,1.34),(.028,.024,.031),v.DARK,.006)
    box("Cab door pull",(s*1.047,-.700,1.34),(.023,.134,.027),v.METAL,.007)
    disc("Cab door lock",(s*1.032,-.580,1.34),.017,.016,v.METAL)
    box("Cab lock keyway",(s*1.041,-.580,1.34),(.003,.004,.015),v.BLACK,.001)
    box("Headlight housing",(s*.776,-2.969,1.092),(.365,.18,.177),v.DARK,.027)
    box("Headlight reflector rim",(s*.776,-3.062,1.092),(.331,.022,.149),v.METAL,.015)
    box("Headlight lens",(s*.776,-3.076,1.092),(.301,.024,.122),v.HEADLAMP,.015)
    box("Front indicator bezel",(s*.80,-3.038,.928),(.29,.075,.103),v.DARK,.017)
    box("Front amber indicator",(s*.80,-3.079,.928),(.248,.022,.073),signal_glass,.011)
    for y in (-1.96,1.85):
        van_tire(s,y)
        disc("Wheel hub steel", (s*1.05,y,.405), .255,.065,v.METAL)
        disc("Wheel centre dish",(s*1.085,y,.405),.128,.026,v.METAL)
        disc("Center cap",(s*1.104,y,.405),.049,.028,v.DARK)
        for index in range(5):
            angle = (index+.5)*math.tau/5
            nut_y = y+.086*math.sin(angle)
            nut_z = .405+.086*math.cos(angle)
            disc("Wheel bolt seat",(s*1.100,nut_y,nut_z),.023,.012,v.DARK)
            v.cylinder("Wheel lug nut",(s*1.114,nut_y,nut_z),.015,.025,
                       v.METAL,True,6,root)
        for n in range(8):
            a = n*math.tau/8
            disc("Fälghål", (s*1.087,y+.184*math.sin(a),.405+.184*math.cos(a)), .026,.01,v.DARK)
    box("Continuous side step",(s*1.158,1.13,.76),(.225,3.41,.065),v.METAL)
    for centre_y in (.12,1.25,2.38):
        box("Step grip insert",(s*1.169,centre_y,.794),(.183,.93,.015),v.RUBBER,.007)
        for rib_index in range(9):
            box("Step grip rib",(s*1.169,centre_y+(rib_index-4)*.102,.803),
                (.147,.022,.012),v.DARK,.004)
    for mount_y in (.68,1.25,2.75):
        box("Step support web",(s*1.094,mount_y,.716),(.207,.061,.045),v.DARK,.009)
        box("Step bracket riser",(s*1.030,mount_y,.780),(.079,.061,.156),v.DARK,.009)
    for y in (.12,1.25,2.38):
        seal = rounded_hatch_outline(s*1.082, y, 1.56, .527, .567, .103)
        v.pipe("Rounded hatch gasket", seal + seal[:1], .016, ink, root)
        fixed_parts = set(root.children)
        trim = rounded_hatch_outline(s*1.101, y, 1.56, .510, .550, .090)
        v.pipe("Rounded aluminium hatch frame", trim + trim[:1], .011, v.METAL, root)
        hatch = v.profile_loft("Freezer hatch", [
            rounded_hatch_outline(s*x, y, 1.56, .514, .553, .091)
            for x in (1.076, 1.102)
        ], blue, root, unwrap=True)
        # Keep the sheet faces flat while smoothing around the rounded rim.
        for face in hatch.data.polygons:
            face.use_smooth = len(face.vertices) == 4
        latch_y = y+.37
        box("Freezer latch surround",(s*1.107,latch_y,1.56),(.019,.123,.181),v.METAL,.010)
        box("Freezer latch recess",(s*1.118,latch_y,1.577),(.010,.083,.112),v.DARK,.008)
        box("Freezer latch handle",(s*1.127,latch_y,1.59),(.016,.067,.027),v.METAL,.006)
        disc("Freezer latch lock",(s*1.120,latch_y,1.500),.016,.012,v.METAL)
        box("Freezer latch keyway",(s*1.127,latch_y,1.500),(.002,.004,.014),v.BLACK,.001)
        if s == 1 and y == 1.25:
            hatch_parts = set(root.children) - fixed_parts
            pivot = bpy.data.objects.new("IceServingHatch",None)
            bpy.context.collection.objects.link(pivot)
            pivot.parent = root
            pivot.location = (1.106,1.25,2.134)
            bpy.context.view_layer.update()
            for part in hatch_parts:
                v.attach(part,pivot)
            for index,edge_y in enumerate((.773,1.727)):
                lower = Vector((1.045,edge_y,1.37))
                upper = Vector((1.055,edge_y,1.85))
                direction = (upper-lower).normalized()
                box(f"Hatch support body bracket {index}",lower,(.045,.066,.081),v.DARK,.009)
                moving = box(f"Hatch support lid bracket {index}",upper,(.050,.066,.061),v.METAL,.009)
                v.attach(moving,pivot)
                for name,center,radius,length,finish in [
                    ("barrel",lower+direction*.215,.022,.43,v.DARK),
                    ("rod",upper-direction*.225,.010,.45,v.METAL),
                ]:
                    strut = v.cylinder(f"Hatch support {name} {index}",center,radius,length,
                                       finish,axis_x=False,vertices=20,root=root)
                    strut.rotation_euler = direction.to_track_quat("Z","Y").to_euler()

        for offset in (-.34,.34):
            hinge_y = y+offset
            box("Freezer hinge body leaf",(s*1.077,hinge_y,2.158),
                (.019,.127,.050),v.METAL,.005)
            leaf = box("Freezer hinge hatch leaf",(s*1.108,hinge_y,2.108),
                (.017,.127,.052),v.METAL,.005)
            if s == 1 and y == 1.25:
                v.attach(leaf,pivot)
            for name, shift, radius, length in (
                ("Pin",0,.007,.133),("Centre knuckle",0,.017,.044),
                ("End knuckle",-.044,.017,.034),("End knuckle",.044,.017,.034),
            ):
                hinge = v.cylinder("Freezer hinge "+name,(s*1.106,hinge_y+shift,2.134),
                                   radius,length,v.METAL,False,16,root)
                hinge.rotation_euler.x = math.pi/2
    speaker_x = s*.665
    box("Speaker roof mounting plate",(speaker_x,-.91,2.465),(.204,.226,.029),v.DARK,.009)
    for offset in (-.08,.08):
        box("Speaker bracket upright",(speaker_x+offset,-.91,2.547),
            (.025,.080,.158),v.METAL,.006)
        v.cylinder("Speaker bracket bolt",(speaker_x+offset*1.17,-.91,2.608),
                   .018,.021,v.METAL,True,8,root)
    # Follow the outside of the horn and return along the inside of the flare.
    horn_rings = [
        (-.802,.065),(-.824,.083),(-.905,.088),(-.988,.117),
        (-1.071,.149),(-1.086,.149),(-1.092,.135),
        (-1.076,.129),(-.996,.097),(-.929,.062),(-.910,.036),
    ]
    v.profile_loft("Flared roof loudspeaker",[
        [(speaker_x+radius*math.cos(angle),y,2.65+radius*math.sin(angle))
         for angle in (step*math.tau/32 for step in range(32))]
        for y,radius in horn_rings
    ],v.DARK,root)
    driver = v.cylinder("Speaker throat driver",(speaker_x,-.951,2.65),.037,.080,
                        v.BLACK,False,20,root)
    driver.rotation_euler.x = math.pi/2
    box("Rear combination lamp housing",(s*.75,2.973,.96),(.50,.074,.167),v.DARK,.018)
    box("Rear indicator bezel",(s*.865,2.973,1.090),(.24,.074,.098),v.DARK,.014)
    box("Rear indicator lens",(s*.865,3.012,1.090),(.203,.032,.071),signal_glass,.009)
    box("Tail lamp",(s*.806,3.012,.96),(.343,.032,.124),v.TAIL_LAMP,.012)
    box("Reversing lens",(s*.562,3.012,.96),(.118,.032,.124),reverse_glass,.010)
    for offset in (-.034,0,.034):
        box("Backlight lens rib",(s*.562+offset,3.029,.96),(.009,.006,.092),
            reverse_glass,.002)
box("Roof lightbox",(0,-.91,2.67),(1.03,.23,.28),v.PAINT_WHITE)
box("Rear menu surround",(0,2.979,1.81),(1.78,.05,1.33),v.METAL)
box("Illustrated menu",(0,3.01,1.81),(1.69,.025,1.24),v.PAINT_WHITE)
berry = v.material("Blueberry violet", (.34,.09,.80))
lemon = v.material("Lemon yellow", (1,.73,.035))
melon = v.material("Watermelon coral", (1,.13,.18))
for index, finish in enumerate((pink,mint,berry,lemon,melon,blue)):
    x = .55 - index%3*.55
    z = 1.94 - (index//3)*.47
    box("Menu card",(x,3.035,z-.04),(.52,.016,.445),cream,.015)
    def sweet(name, dx, dz, width, height, material, y=3.09):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=16, ring_count=8, location=(x+dx,y,z+dz))
        part = bpy.context.object
        part.name = name
        part.scale = (width,.025,height)
        part.parent = root
        part.data.materials.append(material)

    if index == 0:
        bpy.ops.mesh.primitive_cone_add(vertices=18,radius1=.008,radius2=.084,depth=.15,location=(x,3.07,z))
        cone = bpy.context.object
        cone.parent = root
        cone.data.materials.append(lemon)
        sweet("Berry scoop",0,.095,.105,.072,pink)
        sweet("Cherry",.043,.157,.027,.026,melon)
        continue
    box("Wooden stick",(x,3.052,z-.047),(.032,.018,.098),v.material("Beech",(.74,.47,.23)),.009)
    if index == 2:
        for dx,dz in ((-.052,.045),(.053,.045),(0,.119)):
            sweet("Hiccup bubble",dx,dz,.064,.06,berry)
    elif index == 4:
        for row in range(9):
            width = .22-.022*row
            box("Melon slice",(x,3.075,z+.017*row),(width,.05,.022),melon if row else mint,.006)
        for dx,dz in ((-.05,.04),(.034,.052),(0,.092)):
            sweet("Melon seed",dx,dz,.008,.013,ink,3.10)
    else:
        box("Fruit ice",(x,3.066,z+.068),(.16,.055,.195),finish,.035)
        if index == 1:
            for sign in (-1,1):
                sweet("Mint ear",sign*.081,.143,.036,.025,mint)
                sweet("Eye",sign*.037,.095,.009,.01,ink,3.102)
            sweet("Muzzle",0,.043,.048,.025,pink,3.104)
        elif index == 3:
            for sign in (-1,1):
                fin=box("Rocket fin",(x+sign*.077,3.067,z+.008),(.04,.045,.085),melon,.009)
                fin.rotation_euler.y=sign*.38
            sweet("Porthole",0,.098,.034,.034,blue,3.101)
        else:
            for angle in (0,math.pi/3,-math.pi/3):
                ray=box("Snow crystal",(x,3.101,z+.071),(.015,.012,.13),v.PAINT_WHITE,.004)
                ray.rotation_euler.y=angle
box("Folding sales shelf",(0,3.05,1.09),(1.36,.22,.07),v.METAL)
# Formed rain gutter above the opening. The centre crown sheds water at both ends.
gutter_sections = []
for y in (.607,.628,.82,1.25,1.68,1.872,1.893):
    z = 2.246 - .024*abs(y-1.25)/.643
    gutter_sections.append([(x,y,z+height) for x,height in (
        (1.061,.026),(1.075,.026),(1.081,-.009),(1.090,-.017),
        (1.151,-.017),(1.166,-.004),(1.165,.008),(1.175,.008),
        (1.177,-.008),(1.155,-.028),(1.086,-.028),(1.072,-.020),
    )])
gutter = v.profile_loft("Serving hatch formed rain gutter",gutter_sections,v.METAL,root,unwrap=True)
gutter_bevel = gutter.modifiers.new("Folded rain gutter edges", "BEVEL")
gutter_bevel.width, gutter_bevel.segments = .0025, 2
for y in (.70,.97,1.25,1.53,1.80):
    z = 2.246 - .024*abs(y-1.25)/.643
    v.cylinder("Serving rain gutter rivet",(1.076,y,z+.016),.007,.014,
               v.METAL,True,16,root)
box("Side serving shelf", (1.145,1.25,.955), (.196,.942,.033), v.METAL,.010)
box("Serving shelf rolled edge", (1.244,1.25,.953), (.033,.918,.037), v.METAL,.011)
for y in (.91,1.59):
    box("Serving shelf wall bracket", (1.076,y,.888), (.036,.070,.117), v.DARK,.007)
    support = box("Serving shelf angled brace", (1.137,y,.906), (.145,.036,.028), v.METAL,.007)
    support.rotation_euler.y = -.54
v.unwrap_ambulance_cab_shell(cab)
v.export_vehicle(root, "ice_cream_van.glb")
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR) / "IceCreamVan.blend"))
