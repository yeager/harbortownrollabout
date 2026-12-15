"""Build the white Voksmark Passaro family estate."""
import math
import sys
from pathlib import Path

import bmesh
import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body

v.clear_scene()
root = bpy.data.objects.new("Voksmark Passaro", None)
bpy.context.collection.objects.link(root)
white = v.material("Glacier white enamel", (.88, .89, .87), .12, .27)
privacy_glass = v.material("Tinted rear glazing", (.038,.065,.082), .33,.16)
next(node for node in privacy_glass.node_tree.nodes
     if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .79
front_glass = v.material("Light blue-gray front glazing", (.071,.103,.118), .22,.24)
windscreen_glass = v.material("Tinted laminated windscreen",(.071,.103,.118),0,.37)
windscreen_bsdf = next(node for node in windscreen_glass.node_tree.nodes
                      if node.type == "BSDF_PRINCIPLED")
windscreen_bsdf.inputs["Alpha"].default_value = .48
windscreen_bsdf.inputs["Specular IOR Level"].default_value = .22
next(node for node in front_glass.node_tree.nodes
     if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .66
headlamp_dark = v.material("Satin graphite headlamp insert", (.029,.036,.042), .15,.52)
lamp_cover = v.material("Clear headlamp polycarbonate",(.59,.68,.73),.16,.14)
next(node for node in lamp_cover.node_tree.nodes
     if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .13
alloy = v.material("Machined alloy", (.49, .54, .58), .72, .26)
wheel_finish = v.material("Passaro satin silver wheel face", (.51,.55,.59), .46,.42)
rim_shadow = v.material("Graphite wheel pockets", (.052,.064,.076), .54, .36)
blue = v.material("Satin blue trim", (.015, .088, .23), .50, .29)
body_seam = v.material("Painted panel seam shadow",(.13,.15,.16),0,.63)
reverse = v.material("Reverse lamp clear", (.78,.83,.84), .10,.26)

def box(name, pos, size, finish, bevel=.012):
    return v.cube(name, pos, size, finish, bevel, root)

def estate_body_section(y, width, sill, shoulder, crown):
    # The pressed character line fades into both corners of the body.
    crease = .010 * max(0.0,min(1.0,(2.37-abs(y))/.53))
    rear_roll = .032 * max(0.0,min(1.0,(y-1.78)/.54))
    front_roll = max(0.0,min(1.0,(-y-1.80)/.52))
    rear_flank = max(0.0, min(1.0, (y-1.10)/.60, (2.37-y)/.42))
    lower_flank = width-rear_roll-.006*front_roll
    # Sculpt two broad ridges into the bonnet itself so highlights follow the sheet metal.
    bonnet_ridge = .023 * max(0.0, min(1.0, (y+2.33)/.36, (-.89-y)/.34))
    half = [
        (width*.88,y,sill),
        (width*(.911+.019*front_roll)-rear_roll*.24,y,sill+.026),
        (width*(.94+.024*front_roll)-rear_roll*.5,y,sill+.055),
        (width*(.977+.015*front_roll)-rear_roll*.74,y,sill+.087),
        (lower_flank,y,sill+.12),
        (.65*lower_flank+.35*width+.010*rear_flank,y,.65*(sill+.12)+.35*(shoulder-.16)),
        (.30*lower_flank+.70*width+.014*rear_flank,y,.30*(sill+.12)+.70*(shoulder-.16)),
        (width,y,shoulder-.16),
        (width*.990+crease,y,shoulder-.120),
        (width*.967,y,shoulder-.076),
        (width*.93,y,shoulder),(width*.72,y,crown),
        (width*.60,y,crown+.015+bonnet_ridge),
        (width*.48,y,crown+.022+bonnet_ridge*.36),
        (width*.34,y,crown+.026),
    ]
    return [(-x,y,z) for x,y,z in half] + [(0,y,crown+.035)] + half[::-1]

body = v.mesh_from_rings("White estate body", [
    (-2.39,.76,.28,.75,.79),(-2.369,.814,.259,.771,.814),
    (-2.32,.87,.23,.79,.84),(-2.255,.890,.221,.796,.855),
    (-2.05,.92,.21,.805,.895), (-1.44,.94,.20,.852,.974),
    (-.91,.915,.20,.897,1.026), (0,.906,.20,.91,.97),
    (1.45,.94,.21,.944,.98),(1.72,.941,.218,.944,.982),
    (1.94,.936,.226,.942,.981),(2.12,.926,.24,.937,.978),
    (2.195,.917,.249,.931,.972),(2.24,.908,.258,.925,.966),
    (2.286,.897,.269,.917,.959),(2.32,.884,.28,.909,.951),
    (2.341,.866,.289,.901,.943),(2.355,.837,.30,.894,.935),
    (2.365,.803,.310,.884,.925),(2.37,.77,.32,.878,.919)
], white, root, .024, estate_body_section)

# Trace the bonnet shut line over the actual crown and down towards the lamps.
bonnet_outline = [
    (0,-2.330),(.30,-2.327),(.545,-2.312),(.648,-2.260),
    (.730,-2.032),(.772,-1.620),(.785,-1.226),(.755,-1.091),
    (.610,-1.058),(0,-1.052),
]
bonnet_outline += [(-x,y) for x,y in reversed(bonnet_outline[1:-1])]
bonnet_outline.append(bonnet_outline[0])
bonnet_seam = []
for (x0,y0),(x1,y1) in zip(bonnet_outline,bonnet_outline[1:]):
    steps = max(1,math.ceil(math.hypot(x1-x0,y1-y0)/.021))
    for index in range(steps):
        t = index / steps
        x,y = x0+(x1-x0)*t,y0+(y1-y0)*t
        hit,point,_,_ = body.ray_cast((x,y,3),(0,0,-1))
        if not hit:
            raise ValueError(f"Bonnet seam misses shell at {x:.3f}, {y:.3f}")
        bonnet_seam.append((x,y,point.z+.0018))
v.pipe("Bonnet shut line",bonnet_seam+bonnet_seam[:1],.0025,v.DARK,root)

# Small washer jets sit in the rear edge of the bonnet and point at the windscreen.
for x in (-.347,.347):
    y = -1.129
    hit,point,normal,_ = body.ray_cast((x,y,3),(0,0,-1))
    if not hit:
        raise ValueError(f"Washer jet misses bonnet at {x:.3f}")
    for name,size,offset,finish in (
        ("Windscreen washer gasket",(.039,.028,.006),.001,v.RUBBER),
        ("Windscreen washer jet",(.029,.020,.010),.007,v.DARK),
    ):
        part = box(name,point+normal*offset,size,finish,.003)
        part.rotation_euler = normal.to_track_quat("Z","Y").to_euler()
    box("Windscreen washer outlet",(x,y+.010,point.z+.008),(.012,.005,.003),
        v.BLACK,.001)


def section(y, width, sill, gutter, crown):
    return [(-width,y,sill), (-width*.889,y,gutter), (-width*.76,y,crown),
            (0,y,crown+.017), (width*.76,y,crown), (width*.889,y,gutter), (width,y,sill)]

cabin = v.mesh_from_rings("Long estate roof and pillars", [
    (-1.035,.858,.911,.952,1.015), (-.92,.851,.919,1.007,1.087),
    (-.45,.801,.93,1.322,1.42), (-.27,.799,.935,1.397,1.468),
    (.34,.788,.944,1.423,1.489), (1.38,.777,.956,1.415,1.474),
    (1.79,.762,.968,1.377,1.437), (1.98,.750,.960,1.236,1.299),
    (2.22,.795,.930,.999,1.035)
], white, root, .020, section)

def side_panel(name, side, corners, finish, relief, gasket=False):
    points, faces = [], []
    for row in range(13):
        t = row / 12
        for column in range(17):
            u = column / 16
            low = [(1-u)*a+u*b for a,b in zip(corners[0],corners[1])]
            high = [(1-u)*a+u*b for a,b in zip(corners[3],corners[2])]
            x,y,z = [(1-t)*a+t*b for a,b in zip(low,high)]
            hit, point, _, _ = cabin.ray_cast((side*2,y,z),(-side,0,0))
            points.append((side*(max(x,abs(point.x))+relief) if hit else side*x,y,z))
            if row and column:
                i=len(points)-1
                face=(i-18,i-17,i,i-1)
                faces.append(face if side > 0 else face[::-1])
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(points,[],faces)
    mesh.materials.append(finish)
    surface=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(surface)
    surface.parent=root
    if not gasket:
        return
    edge=points[:17]+[points[row*17+16] for row in range(1,13)]
    edge+=points[-2:-18:-1]+[points[row*17] for row in range(11,-1,-1)]
    v.pipe(name+" gasket",edge,.008,v.RUBBER,root)

def end_glass(name, side, bottom, top, heater_finish=None):
    points, faces = [], []
    rows, columns = 49, 97
    shell = cabin.evaluated_get(bpy.context.evaluated_depsgraph_get())
    for row in range(rows):
        height = row / (rows - 1)
        width = bottom[0] + (top[0] - bottom[0])*height
        # Ease the corners back onto the frame at the header and scuttle.
        corner = max(0.0, 1 - min(height, 1 - height) / .095)
        width -= .028 * corner**2
        for column in range(columns):
            across = 2 * column / (columns - 1) - 1
            x = width*across
            z = bottom[1] + (top[1]-bottom[1])*height - .018*across**4
            hit, point, _, _ = shell.ray_cast((x, side*4, z), (0,-side,0))
            if not hit:
                raise ValueError(f"{name} misses cabin at {x:.3f}, {z:.3f}")
            points.append((x,point.y+side*.018,z))
            if row and column:
                i = len(points) - 1
                face = (i-columns-1,i-columns,i,i-1)
                faces.append(face if side < 0 else face[::-1])
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(points,[],faces)
    mesh.materials.append(windscreen_glass if side < 0 else privacy_glass)
    if side < 0:
        mesh.materials.append(v.RUBBER)
        for face in mesh.polygons:
            row,column = divmod(face.index,columns-1)
            corner = abs(2*(column+.5)/(columns-1)-1)
            if row < 4 + 4*corner**6:
                face.material_index = 1
    surface=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(surface)
    surface.parent=root
    edge = points[:columns] + [points[row*columns+columns-1] for row in range(1,rows)]
    edge += points[-2:-columns-1:-1]
    edge += [points[row*columns] for row in range(rows-2,-1,-1)]
    seal = bpy.data.meshes.new(name + " bonded edge")
    seal.from_pydata(edge + [(x,y-side*.024,z) for x,y,z in edge], [], [
        (i,i+1,i+len(edge)+1,i+len(edge)) for i in range(len(edge)-1)
    ])
    seal.materials.append(v.RUBBER)
    seal_object = bpy.data.objects.new(name + " bonded edge", seal)
    bpy.context.collection.objects.link(seal_object)
    seal_object.parent = root
    v.pipe(name+" gasket",edge,.009,v.RUBBER,root)
    if heater_finish:
        for row in range(8,45,5):
            line = points[row*columns+7:(row+1)*columns-7]
            v.pipe("Rear window heater trace",
                   [(x,y+side*.0022,z) for x,y,z in line],.00085,heater_finish,root)
    return edge[:-1]

windscreen_edge = end_glass("Raked windscreen",-1,(.765,.988),(.627,1.440))
heater = v.material("Muted copper window heater", (.145,.091,.065), .24, .58)
tailgate_edge = end_glass("Tailgate glass",1,(.692,1.037),(.610,1.396),heater)

# A compact roof antenna sits on the centreline ahead of the spoiler.
antenna = [
    (1.313,.009,.005),(1.338,.025,.016),(1.382,.034,.041),
    (1.433,.036,.070),(1.479,.034,.081),(1.512,.028,.056),
    (1.543,.019,.021),(1.557,.007,.005),
]
antenna_housing, antenna_gasket = [], []
for y,width,height in antenna:
    hit,point,_,_ = cabin.ray_cast((0,y,3),(0,0,-1))
    if not hit:
        raise ValueError(f"Roof antenna misses roof at {y:.3f}")
    base = point.z
    antenna_housing.append([
        (width*lateral,y,base+.002+height*rise)
        for lateral,rise in ((-.94,0),(-1,.13),(-.55,.66),(-.21,.94),
                             (0,1),(.21,.94),(.55,.66),(1,.13),(.94,0))
    ])
    antenna_gasket.append([
        (width*lateral,y,base+offset)
        for lateral,offset in ((-.95,-.005),(-1.09,.001),(-.97,.005),
                               (.97,.005),(1.09,.001),(.95,-.005))
    ])
v.profile_loft("Roof antenna housing",antenna_housing,white,root)
v.profile_loft("Roof antenna gasket",antenna_gasket,v.RUBBER,root)

# Follow the windscreen across its curved lower edge so the parked blades sit on the glass.
for side, pivot_x, tip_x, blade_z in (("left",-.56,.030,1.079),("right",.077,.671,1.074)):
    pivot_z = 1.034
    arm_outline = [(pivot_x,pivot_z),(pivot_x+.102,blade_z-.009),
                   (pivot_x+.263,blade_z+.009)]
    blade_outline = [(pivot_x+.094,blade_z+.002),(tip_x,blade_z+.019)]
    for name, outline, radius, offset in (
        ("Windscreen wiper arm",arm_outline,.008,.035),
        ("Windscreen wiper blade",blade_outline,.007,.028),
    ):
        samples = [(x0+(x1-x0)*index/12,z0+(z1-z0)*index/12)
                   for (x0,z0),(x1,z1) in zip(outline,outline[1:])
                   for index in range(12)]
        path = []
        for x,z in samples + outline[-1:]:
            hit,point,_,_ = cabin.ray_cast((x,-4,z),(0,1,0))
            if not hit:
                raise ValueError(f"{name} misses windscreen at {x:.3f}, {z:.3f}")
            path.append((x,point.y-offset,z))
        v.pipe(f"{name} {side}",path,radius,v.RUBBER,root)
    pivot = cabin.ray_cast((pivot_x,-4,pivot_z),(0,1,0))[1]
    box(f"Windscreen wiper spindle {side}",(pivot_x,pivot.y-.027,pivot_z),
        (.037,.030,.029),v.DARK,.010)

window_trim = v.material("Brushed side window trim", (.46, .50, .53), .67, .38)


def fit_window_trim(side, outline):
    samples = []
    for start, end in zip(outline, outline[1:]):
        steps = max(1, math.ceil(math.dist(start, end) / .018))
        for index in range(steps):
            t = index / steps
            samples.append(tuple(a + (b - a) * t for a, b in zip(start, end)))
    samples.append(outline[-1])
    path = []
    for x, y, z in samples:
        visible_edge = x
        for shell in (body, cabin):
            hit, point, _, _ = shell.ray_cast((side * 2, y, z), (-side, 0, 0))
            if hit:
                visible_edge = max(visible_edge, abs(point.x) + .003)
        path.append((side * visible_edge, y, z))
    return path


door_pocket_tools = []
for side in (-1, 1):
    for name, outline in (
        ("Front side glass", [(.870,-.961,.962),(.816,.14,.974),(.724,.15,1.411),(.729,-.286,1.404)]),
        ("Rear door glass", [(.808,.208,.975),(.793,1.171,.989),(.699,1.122,1.415),(.716,.215,1.426)]),
        ("Cargo quarter glass", [(.787,1.229,.990),(.760,1.976,1.001),(.709,1.771,1.365),(.698,1.194,1.407)]),
    ):
        finish = front_glass if name == "Front side glass" else privacy_glass
        side_panel(name, side, outline, finish, .009, gasket=True)
    for name, outline in (
        ("Satin B-pillar cover",[(.815,.133,.972),(.808,.216,.973),
                                (.720,.224,1.423),(.723,.142,1.414)]),
        ("Satin C-pillar cover",[(.793,1.162,.988),(.787,1.238,.989),
                                (.699,1.201,1.410),(.700,1.115,1.417)]),
    ):
        side_panel(name, side, outline, v.DARK, .005)
    v.pipe("Chrome window sill", fit_window_trim(side, (
        (.867,-.945,.949),(.817,.20,.963),(.801,1.22,.977),(.758,1.968,.990),
    )), .006,window_trim,root)
    v.pipe("Upper window bright trim", fit_window_trim(side, (
        (.867,-.945,.949),(.869,-.950,.968),(.811,-.674,1.167),
        (.742,-.302,1.410),(.738,-.272,1.415),(.732,.151,1.423),
        (.724,.215,1.437),(.707,1.122,1.426),(.706,1.194,1.418),
        (.715,1.754,1.378),(.719,1.784,1.360),(.768,1.974,1.013),
        (.764,1.981,1.000),(.758,1.968,.990),
    )), .004,window_trim,root)
    roof_rail = [
        (-.255,.578,1.458,.008,.005),(-.194,.577,1.484,.018,.013),
        (-.085,.576,1.512,.022,.015),(.120,.575,1.524,.023,.014),
        (.610,.573,1.524,.023,.014),(1.235,.571,1.512,.022,.014),
        (1.461,.568,1.490,.019,.013),(1.581,.566,1.462,.015,.009),
        (1.641,.564,1.444,.007,.005),
    ]
    v.profile_loft("Brushed roof rail",[
        [(side*(x+width*math.cos(angle)),y,z+height*math.sin(angle))
         for angle in (i*math.tau/16 for i in range(16))]
        for y,x,z,width,height in roof_rail
    ],alloy,root)
    rail_base = []
    for y,x,z,width,height in roof_rail:
        section = []
        for lateral,upper in ((-.78,False),(-.83,True),(.83,True),(.78,False)):
            rail_x = side*(x+width*lateral)
            hit,point,_,_ = cabin.ray_cast((rail_x,y,3),(0,0,-1))
            if not hit:
                raise ValueError(f"Roof rail base misses roof at {rail_x:.3f}, {y:.3f}")
            section.append((rail_x,y,max(point.z+.003,z-height+.003) if upper else point.z-.003))
        rail_base.append(section)
    v.profile_loft("Integrated roof rail gasket",rail_base,v.RUBBER,root)
    for y in (-1.43, 1.40):
        bpy.ops.mesh.primitive_cylinder_add(vertices=64, radius=.381, depth=2.7,
            location=(0,y,.325), rotation=(0,math.pi/2,0))
        cutter=bpy.context.object
        if side == -1:
            bpy.context.view_layer.objects.active=body
            cut=body.modifiers.new("Wheel opening","BOOLEAN")
            cut.object=cutter
            bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
        liner_points, liner_faces = [], []
        for step in range(-6,49):
            angle = math.pi * step / 48
            dy,dz = math.cos(angle),math.sin(angle)
            # Probe just outside the cut to locate the lip against the curved fender.
            probe_angle = max(0,min(math.pi,angle))
            hit,point,_,_ = body.ray_cast(
                (side*2,y+.386*math.cos(probe_angle),.325+.386*math.sin(probe_angle)),
                (-side,0,0))
            if not hit:
                raise ValueError(f"Missing fender beside wheel at {y:.3f}, angle {angle:.3f}")
            # The front inner wall sits beyond the tyre's envelope at full lock.
            inner_x = .52 if y < 0 else .683
            for x,radius in ((abs(point.x)-.008,.379),(.821,.371),(inner_x,.365),(inner_x-.011,.224)):
                liner_points.append((side*x,y+radius*dy,.325+radius*dz))
            if step > -6:
                for index in range(3):
                    i = (step+5)*4+index
                    face = (i,i+1,i+5,i+4)
                    liner_faces.append(face if side < 0 else face[::-1])
        liner_mesh = bpy.data.meshes.new("Wheelhouse liner")
        liner_mesh.from_pydata(liner_points,[],liner_faces)
        liner_mesh.materials.append(v.RUBBER)
        for face in liner_mesh.polygons:
            face.use_smooth = True
        liner = bpy.data.objects.new("Fixed wheelhouse liner",liner_mesh)
        bpy.context.collection.objects.link(liner)
        liner.parent = root
        arch_sections = []
        for step in range(49):
            angle = .12+(math.pi-.24)*step/48
            taper = min(1,step/6,(48-step)/6)
            section = []
            for radius,offset in ((.412,-.004),(.405,.001),(.392,.007),
                                  (.385,.005),(.383,-.004)):
                arch_y = y+radius*math.cos(angle)
                arch_z = .325+radius*math.sin(angle)
                hit,point,_,_ = body.ray_cast((side*2,arch_y,arch_z),(-side,0,0))
                if not hit:
                    raise ValueError("Fender lip misses the body")
                section.append((point.x+side*(-.004+(offset+.004)*taper),arch_y,arch_z))
            arch_sections.append(section)
        v.profile_loft("Wheel arch rolled lip",arch_sections,white,root)
        v.profile_loft("Fixed mud flap",[
            [(side*(x+offset),y+back+depth,z)
             for offset,depth in ((-width,-.006),(width,-.006),(width,.005),(-width,.005))]
            for x,back,z,width in ((.810,.365,.313,.085),(.815,.366,.252,.083),
                                   (.821,.373,.168,.081),(.822,.379,.145,.069))
        ],v.RUBBER,root)
        for x in (.768,.850):
            retainer = v.cylinder("Mud flap retaining clip",
                                  (side*x,y+.373,.277),.008,.007,
                                  v.DARK,False,16,root)
            retainer.rotation_euler.x = math.pi/2
        # Keep the .325 m rolling radius while cutting three circumferential grooves.
        tire_section = [
            (.728,.190),(.711,.267),(.716,.289),(.724,.305),(.735,.318),(.750,.325),
            (.768,.325),(.771,.318),(.777,.318),(.780,.325),
            (.796,.325),(.799,.317),(.806,.317),(.809,.325),
            (.828,.325),(.831,.318),(.837,.318),(.840,.325),
            (.857,.325),(.870,.320),(.885,.308),(.894,.291),(.899,.274),
            (.899,.210),(.728,.190),
        ]
        def wheel_rings(profile):
            return [[(side*x,y+r*math.cos(a),.325+r*math.sin(a))
                    for a in (n*math.tau/64 for n in range(64))] for x,r in profile]
        tread_rings = []
        for x,radius in tire_section:
            # Fade the transverse grooves out at the sidewall and centre ribs.
            depth = .005 * max(0,1-abs(x-.859)/.035)
            ring = []
            for step in range(192):
                angle = step*math.tau/192
                phase = (step/8 + (x-.859)*17) % 1
                tread_radius = radius - depth*max(0,1-abs(phase-.5)/.24)
                ring.append((side*x,y+tread_radius*math.cos(angle),
                             .325+tread_radius*math.sin(angle)))
            tread_rings.append(ring)
        v.profile_loft("Däck",tread_rings,v.RUBBER,root,close_ends=False)
        v.profile_loft("Alloy wheel barrel",wheel_rings([(.799,.22),(.885,.229),(.902,.224),
                      (.904,.211),(.883,.204),(.799,.20)]),rim_shadow,root,close_ends=False)
        v.profile_loft("Alloy wheel machined lip",wheel_rings([(.895,.227),(.902,.224),
                      (.905,.217),(.904,.211),(.898,.212),(.895,.227)]),
                      wheel_finish,root,close_ends=False)
        # The rotor friction ring sits behind the raised hub mounting face.
        v.profile_loft("Brake disc",wheel_rings([
            (.809,.082),(.809,.174),(.812,.178),(.826,.178),(.829,.174),
            (.829,.089),(.833,.085),(.855,.078),(.855,.050),(.809,.050),
            (.809,.082),
        ]),v.METAL,root,close_ends=False)
        caliper = box("Estate brake caliper",(side*.833,y+.154,.377),
                      (.038,.053,.077),blue,.010)
        caliper.rotation_euler.x = -.30
        valve_angle = -.51
        for name,x,radius,depth,finish in (
            ("Tire valve seal",.893,.008,.007,v.RUBBER),
            ("Tire valve stem",.904,.0045,.021,wheel_finish),
            ("Tire valve cap",.915,.006,.008,v.DARK),
        ):
            v.cylinder(name,(side*x,y+.214*math.cos(valve_angle),
                       .325+.214*math.sin(valve_angle)),radius,depth,finish,True,16,root)
        v.cylinder("Wheel hub",(side*.899,y,.325),.053,.027,wheel_finish,True,32,root)
        v.cylinder("Wheel hub centre cap",(side*.915,y,.325),.028,.008,
                   rim_shadow,True,32,root)
        hub_badge = v.text_obj("Wheel hub monogram","P",(side*.920,y,.325),
                               .037,wheel_finish,side=-side,root=root,flat=True)
        glyph_x = [vertex.co.x for vertex in hub_badge.data.vertices]
        glyph_y = [vertex.co.y for vertex in hub_badge.data.vertices]
        hub_badge.location.y -= side*(min(glyph_x)+max(glyph_x))*.5
        hub_badge.location.z -= (min(glyph_y)+max(glyph_y))*.5
        for n in range(5):
            a=n*math.tau/5
            for branch in (-1,1):
                spoke = []
                for radius,spread,width,face_x in (
                    (.047,.02,.012,.909),(.091,.095,.011,.914),
                    (.153,.173,.012,.911),(.188,.198,.016,.906),
                    (.218,.208,.017,.898),
                ):
                    angle = a + branch*spread
                    spoke.append([
                        (side*x,y+radius*math.cos(angle)-tangent*math.sin(angle),
                         .325+radius*math.sin(angle)+tangent*math.cos(angle))
                        for x,tangent in ((face_x-.022,-width),(face_x-.005,-width),
                                          (face_x,-width*.66),(face_x,width*.66),
                                          (face_x-.006,width),(face_x-.022,width))
                    ])
                v.profile_loft("Alloy wheel forked spoke",spoke,wheel_finish,root)
            v.cylinder("Wheel bolt",(side*.917,y+.043*math.cos(a),.325+.043*math.sin(a)),
                       .009,.013,v.DARK,True,12,root)
    # The rear door narrows at its lower corner to clear the rear wheel arch.
    for name, outline, radius, finish in (
        ("Door shut line", [(-.901,.902),(-.951,.835),(-.970,.694),
                            (-.966,.442),(-.948,.317),(-.920,.289),
                            (.824,.289),(.884,.305),(.941,.381),
                            (1.040,.518),(1.150,.680),(1.173,.812),(1.170,.936)],
         .0022,body_seam),
        ("Door centre shut line",[(.213,.913),(.176,.836),(.166,.685),
                                   (.165,.466),(.181,.289)],.0022,body_seam),
        ("Lower sill bright strip",[(-.967,.264),(.02,.260),(.969,.264)],.005,alloy),
    ):
        path = []
        for (y0,z0),(y1,z1) in zip(outline,outline[1:]):
            steps = max(1,math.ceil(math.hypot(y1-y0,z1-z0)/.009))
            for index in range(steps+1):
                if path and index == 0:
                    continue
                t = index / steps
                y,z = y0+(y1-y0)*t,z0+(z1-z0)*t
                hit,point,_,_ = body.ray_cast((side*2,y,z),(-side,0,0))
                if not hit:
                    raise ValueError(f"{name} misses body at {y:.3f}, {z:.3f}")
                relief = .0016 if finish == body_seam else .002
                path.append((point.x+side*relief,y,z))
        v.pipe(name,path,radius,finish,root)
    for y in (.032,1.003):
        pocket_sections = []
        for offset,half_height in ((-.089,.005),(-.072,.016),(0,.023),
                                    (.072,.016),(.089,.005)):
            hit,point,_,_ = body.ray_cast((side*2,y+offset,.852),(-side,0,0))
            if not hit:
                raise ValueError("Door pull recess misses the door skin")
            pocket_sections.append([
                (point.x+side*depth,y+offset,.852+half_height*height)
                for depth,height in ((-.018,-.75),(.035,-1),(.035,1),(-.018,.75))
            ])
        door_pocket_tools.append(v.profile_loft("Door pull recess tool",pocket_sections,body_seam,root))
        for name,finish,z,profile in (
            ("Door handle pocket",v.DARK,.853,[
                (-.079,.004,-.005),(-.066,.012,-.008),(0,.018,-.008),
                (.066,.012,-.008),(.079,.004,-.005)]),
            ("White door pull",white,.863,[
                (-.089,.005,.008),(-.063,.014,.027),(0,.013,.033),
                (.061,.013,.026),(.089,.005,.008)]),
        ):
            sections = []
            for offset,height,reach in profile:
                hit,point,_,_ = body.ray_cast((side*2,y+offset,z),(-side,0,0))
                if not hit:
                    raise ValueError(f"{name} misses door skin at {y+offset:.3f}")
                sections.append([
                    (point.x+side*depth,y+offset,z+h*height)
                    for depth,h in ((min(-.004,reach-.004),-.6),(reach*.70,-1),(reach,-.38),
                                    (reach,.40),(reach*.65,1),(min(-.004,reach-.004),.60))
                ])
            v.profile_loft(name,sections,finish,root)
    box("Mirror stem",(side*.896,-.826,1.017),(.169,.095,.087),v.DARK,.028)
    mirror_sections = [
        (.918,-.853,-.748,.021),(.943,-.890,-.720,.045),
        (1.003,-.909,-.707,.053),(1.066,-.896,-.713,.048),
        (1.110,-.866,-.731,.032),(1.124,-.830,-.754,.013),
    ]
    for name, finish, profile in (
        ("Mirror lower housing",v.DARK,((0,0),(.16,-.66),(.78,-.51),(1,0))),
        ("White mirror cap",white,((0,0),(.13,.68),(.43,1),(.82,.77),(1,0))),
    ):
        v.profile_loft(name,[
            [(side*x,front+(back-front)*t,1.079+height*h) for t,h in profile]
            for x,front,back,height in mirror_sections
        ],finish,root)
    # The backing wraps into the tapering housing and leaves a narrow gasket visible.
    mirror_glass_sections = [
        (.941,-.731,.010,.013),(.953,-.719,.022,.023),
        (.990,-.710,.027,.027),(1.045,-.711,.026,.026),
        (1.082,-.720,.021,.021),(1.102,-.731,.013,.015),
        (1.109,-.740,.006,.008),
    ]
    for name, finish, reveal, trim in (
        ("Mirror glass gasket",v.RUBBER,.004,0),
        ("Mirror glass insert",alloy,.007,.003),
    ):
        v.profile_loft(name,[
            [(side*x,y+depth,1.079+z) for depth,z in (
                (-.019,-lower*.65),(reveal-.002,trim-lower),
                (reveal,trim-lower+.002),(reveal,upper-trim-.002),
                (reveal-.002,upper-trim),(-.019,upper*.65))]
            for x,y,lower,upper in mirror_glass_sections
            if not trim or .941 < x < 1.109
        ],finish,root)
    v.profile_loft("Side indicator lens",[
        [(side*x,y+depth,z) for depth,z in
         ((.004,1.074),(-.004,1.075),(-.004,1.083),(.004,1.084))]
        for x,y in ((.972,-.903),(1.003,-.910),(1.066,-.898),(1.110,-.869),(1.120,-.842))
    ],v.GLASS_HI,root)
    lamp_sections = [
        (.386,-2.425,.711,.793),(.438,-2.425,.689,.798),
        (.650,-2.418,.695,.805),(.722,-2.393,.705,.811),
        (.764,-2.352,.704,.820),(.803,-2.299,.718,.830),
        (.833,-2.220,.736,.839),(.854,-2.149,.757,.838),
        (.867,-2.095,.789,.824),(.873,-2.061,.800,.818),
    ]
    outer_sections = [
        tuple(a+(b-a)*step/16 for a,b in zip(start,end))
        for start,end in zip(lamp_sections[3:],lamp_sections[4:])
        for step in range(16)
    ]
    housing_sections = []
    for x,y,bottom,top in lamp_sections[:3]+outer_sections+lamp_sections[-1:]:
        section = []
        for depth,height in ((.068,0),(-.009,.07),(-.017,.23),(-.017,.38),
                             (-.017,.53),(-.017,.67),(-.017,.81),
                             (-.007,1),(.067,1)):
            z = bottom+(top-bottom)*height
            face_y = y+depth*min(1.0,(.876-x)/.045)
            if depth < 0 and x >= .722:
                hit,point,_,_ = body.ray_cast((side*x,-4,z),(0,1,0))
                if hit:
                    clearance = .014 + .010*max(0,min(1,(x-.730)/.020,(.845-x)/.025))
                    face_y = min(face_y,point.y-clearance)
            section.append((side*x,face_y,z))
        housing_sections.append(section)
    housing = v.profile_loft("Swept headlamp housing", housing_sections, headlamp_dark, root)
    for name,x,y in (("Inner projector lens",.535,-2.444),("Headlight lens",.692,-2.423)):
        angle = side*.29 if x > .6 else 0
        bezel = box("Projector satin reflector frame",(side*x,y+.008,.751),
                    (.105,.020,.060),alloy,.017)
        shroud = box("Projector dark aperture",(side*x,y+.003,.751),
                     (.089,.020,.048),headlamp_dark,.015)
        lens = box(name,(side*x,y,.751),(.072,.018,.035),v.HEADLAMP,.014)
        for layer in (bezel,shroud,lens):
            layer.rotation_euler.z = angle
    indicator = box("Front amber indicator",(side*.780,-2.370,.780),
                    (.062,.016,.014),v.PAINT_YELLOW,.005)
    indicator.rotation_euler.z = side*1.09
    # End the bright trim inside the lens outline at both corners.
    brow_sections = [(.402,-2.425,.793),(.438,-2.425,.798),
                     (.650,-2.418,.805),(.722,-2.393,.811),
                     (.764,-2.352,.820),(.803,-2.299,.830),
                     (.833,-2.220,.839),(.854,-2.149,.838)]
    v.profile_loft("Swept headlamp chrome brow", [
        [(side*x,y+depth,top-.011+height)
         for depth,height in ((.003,-.002),(-.020,-.003),(-.023,0),(-.018,.003),(.003,.002))]
        for x,y,top in brow_sections
    ],alloy,root)
    guide_sections = []
    guide_stations = ((.425,-2.442,.716),(.463,-2.447,.705),
                  (.620,-2.439,.710),(.722,-2.415,.722),
                  (.763,-2.374,.733),(.803,-2.320,.752),
                  (.833,-2.241,.775))
    guide_samples = [
        tuple(a+(b-a)*step/12 for a,b in zip(start,end))
        for start,end in zip(guide_stations,guide_stations[1:])
        for step in range(12)
    ]
    for x,y,z in guide_samples+[guide_stations[-1]]:
        for surface in (housing,body):
            hit,point,_,_ = surface.ray_cast((side*x,-4,z),(0,1,0))
            if hit:
                y = min(y,point.y-.007)
        guide_sections.append([
            (side*x,y+depth,z+height) for depth,height in
            ((.004,-.003),(-.003,-.003),(-.004,.002),(.004,.003))
        ])
    v.profile_loft("Daytime light guide",guide_sections,v.HEADLAMP,root)

    # A thin molded cover follows the housing with clearance over the optics.
    cover_vertices, cover_faces = [], []
    for column,section in enumerate(housing_sections):
        for row,(x,y,z) in enumerate(section[1:-1]):
            inner_bulge = .024 if abs(x) < .725 else .012
            relief = inner_bulge + .004*math.sin(math.pi*row/6)
            cover_vertices.append((x,y-relief,z))
            if column and row:
                index = len(cover_vertices)-1
                face = (index-8,index-7,index,index-1)
                cover_faces.append(face if side < 0 else face[::-1])
    cover_mesh = bpy.data.meshes.new("Clear headlamp cover")
    cover_mesh.from_pydata(cover_vertices,[],cover_faces)
    cover_mesh.materials.append(lamp_cover)
    for face in cover_mesh.polygons:
        face.use_smooth = True
    cover = bpy.data.objects.new("Clear headlamp cover",cover_mesh)
    bpy.context.collection.objects.link(cover)
    cover.parent = root

    def tail_lamp(name, stations, relief, finish):
        rings = []
        for start,end in zip(stations,stations[1:]):
            count = max(1,math.ceil((end[0]-start[0])/.0025))
            for step in range(count):
                rings.append(tuple(a+(b-a)*step/count for a,b in zip(start,end)))
        rings.append(stations[-1])
        sections = []
        for x,bottom,top in rings:
            section = []
            corner_relief = .012*max(0,min(1,(x-.775)/.065))
            for depth,height in ((-.016,0),(.005,0),(.009,.08),(.009,.18),
                                 (.009,.32),(.009,.50),(.009,.68),(.009,.82),
                                 (.009,.92),(.005,1),(-.016,1)):
                z = bottom+(top-bottom)*height
                hits = [point.y for shell in (body,cabin)
                        for hit,point,_,_ in (shell.ray_cast((side*x,4,z),(0,-1,0)),)
                        if hit]
                if not hits:
                    raise ValueError(f"{name} misses rear panel at {x:.3f}, {z:.3f}")
                section.append((side*x,max(hits)+relief+corner_relief+depth,z))
            sections.append(section)
        v.profile_loft(name,sections,finish,root)

    def split_tail_lamp(name, stations, relief, finish):
        # Leave the liftgate shut line visible between the inner and outer lamps.
        gap_start,gap_end = .755,.767
        if stations[-1][0] <= gap_start or stations[0][0] >= gap_end:
            tail_lamp(name,stations,relief,finish)
            return
        def section_at(x):
            for start,end in zip(stations,stations[1:]):
                if start[0] <= x <= end[0]:
                    t = (x-start[0])/(end[0]-start[0])
                    return tuple(a+(b-a)*t for a,b in zip(start,end))
            raise ValueError(f"{name} cannot be split at {x:.3f}")
        inner = [station for station in stations if station[0] < gap_start]
        outer = [station for station in stations if station[0] > gap_end]
        if inner:
            tail_lamp(name+" inner",inner+[section_at(gap_start)],relief,finish)
        if outer:
            tail_lamp(name+" outer",[section_at(gap_end)]+outer,relief,finish)

    split_tail_lamp("Wrapped tail lamp housing",[
        (.393,.821,.893),(.427,.798,.912),(.65,.791,.921),
        (.79,.804,.925),(.838,.824,.913),(.859,.848,.888)
    ],0,v.DARK)
    for name, stops, half_height, relief, finish in (
        ("Tail lamp position lens",[(.423,.890),(.47,.898),(.67,.902),
                                    (.785,.909),(.807,.911),(.826,.902),(.846,.883)],.013,.008,v.TAIL_LAMP),
        ("Tail lamp brake lens",[(.444,.849),(.50,.858),(.68,.862),
                                 (.780,.862),(.807,.867),(.826,.871),(.843,.877)],.011,.010,v.TAIL_LAMP),
        ("Rear indicator lens",[(.769,.825),(.782,.828),
                                (.824,.841),(.837,.852)],.007,.010,v.PAINT_YELLOW),
        ("Reversing lens",[(.455,.820),(.490,.816),(.573,.816),
                           (.614,.818)],.007,.010,reverse),
    ):
        split_tail_lamp(name,[(x,z-half_height,z+half_height) for x,z in stops],relief,finish)
    box("Rear plate lamp housing",(side*.141,2.383,.671),
        (.082,.034,.016),headlamp_dark,.004)
    box("Rear plate lamp diffuser",(side*.141,2.389,.662),
        (.067,.024,.006),v.GLASS_HI,.002)

# Both closed flaps follow the painted fenders, with the fuel filler behind the rear door.
fender = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
for name,side,center_y,center_z,half_width,half_height,corner in (
    ("Charge flap",-1,-1.194,.7945,.078,.0505,.022),
    ("Fuel filler flap",1,1.665,.827,.084,.065,.029),
):
    corners = []
    for dy,dz,start in ((1,1,0),(-1,1,90),(-1,-1,180),(1,-1,270)):
        for step in range(9):
            angle = math.radians(start+90*step/8)
            corners.append((center_y+dy*(half_width-corner)+corner*math.cos(angle),
                            center_z+dz*(half_height-corner)+corner*math.sin(angle)))
    outline = []
    for (y0,z0),(y1,z1) in zip(corners,corners[1:]+corners[:1]):
        steps = max(1,math.ceil(math.hypot(y1-y0,z1-z0)/.005))
        for step in range(steps):
            t = step / steps
            y,z = y0+(y1-y0)*t,z0+(z1-z0)*t
            hit,point,_,_ = fender.ray_cast((side*2,y,z),(-side,0,0))
            if not hit:
                raise ValueError(f"{name} misses fender at {y:.3f}, {z:.3f}")
            outline.append((point.x+side*.0024,y,z))
    v.pipe(f"{name} shut line",outline+outline[:1],.0015,body_seam,root)
    panel_sections = []
    for fraction in (.04,.32,.65,.97):
        section = []
        for _,edge_y,edge_z in outline:
            y = center_y+(edge_y-center_y)*fraction
            z = center_z+(edge_z-center_z)*fraction
            hit,point,_,_ = fender.ray_cast((side*2,y,z),(-side,0,0))
            if not hit:
                raise ValueError(f"{name} panel misses fender at {y:.3f}, {z:.3f}")
            section.append((point.x+side*.0015,y,z))
        panel_sections.append(section)
    v.profile_loft(f"{name} painted lid",panel_sections,white,root,close_ends=False)

grille_stations = [(-.442,-2.428,.700,.798),(-.402,-2.437,.687,.805),
                   (-.23,-2.451,.679,.812),(0,-2.456,.677,.814),
                   (.23,-2.451,.679,.812),(.402,-2.437,.687,.805),
                   (.442,-2.428,.700,.798)]
v.profile_loft("Wide dark grille", [
    [(x,y+depth,bottom+(top-bottom)*height)
     for depth,height in ((.070,0),(.006,0),(.025,.12),(.025,.92),(.006,1),(.070,1))]
    for x,y,bottom,top in grille_stations
],v.BLACK,root)
# The molded ribs sit behind the bright crossbars and bridge the open rows.
for start,end in zip(grille_stations,grille_stations[1:]):
    for fraction in (.25,.75):
        x,y,bottom,top = (a+(b-a)*fraction for a,b in zip(start,end))
        v.profile_loft("Upper grille molded support", [
            [(x+dx,y+depth,z) for dx,depth in (
                (-.007,.031),(-.006,.012),(-.003,.008),
                (.003,.008),(.006,.012),(.007,.031))]
            for z in (bottom+.010,top-.010)
        ],v.DARK,root)
for height in (.20,.49,.77):
    v.profile_loft("Graphite grille vane", [
        [(x,y+depth,bottom+(top-bottom)*height+offset)
         for depth,offset in ((.026,-.007),(.001,-.006),(-.003,-.003),
                              (-.003,.003),(.001,.006),(.026,.007))]
        for x,y,bottom,top in grille_stations
    ],v.DARK,root)
    v.pipe("Satin grille crossbar", [
        (x,y-.004,bottom+(top-bottom)*height) for x,y,bottom,top in grille_stations
    ], .005,alloy,root)
v.pipe("Satin grille brow",[(x,y-.004,top-.006) for x,y,_,top in grille_stations],
       .006,alloy,root)
v.pipe("Blue grille accent",[(x,y-.004,top-.019) for x,y,_,top in grille_stations],
       .0025,blue,root)
# A single molded panel sweeps from the central cooling opening into the side vents.
bumper_surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())

def front_bumper_point(x, z, reveal):
    hit,point,_,_ = bumper_surface.ray_cast((x,-4,z),(0,1,0))
    if not hit:
        raise ValueError(f"Lower intake misses bumper at {x:.3f}, {z:.3f}")
    return (x,point.y-reveal,z)

intake_outline = [
    (-.852,.363,.466),(-.810,.325,.495),(-.67,.302,.509),
    (-.48,.292,.448),(-.25,.291,.434),(0,.290,.430),
    (.25,.291,.434),(.48,.292,.448),(.67,.302,.509),
    (.810,.325,.495),(.852,.363,.466),
]
intake_stations = []
for start,end in zip(intake_outline,intake_outline[1:]):
    for index in range(12):
        # Blend the adjacent tangents instead of leaving straight segments
        # between the bumper intake's rounded corner and central opening.
        t = index / 12
        i = intake_outline.index(start)
        previous = intake_outline[max(0, i-1)]
        following = intake_outline[min(len(intake_outline)-1, i+2)]
        values = [start[0] + (end[0]-start[0])*t]
        for component in (1, 2):
            secant = (end[component]-start[component])/(end[0]-start[0])
            def tangent(a, b, fallback):
                if a[0] == b[0]:
                    return fallback
                return (b[component]-a[component])/(b[0]-a[0])
            left = tangent(previous, end, secant)
            right = tangent(start, following, secant)
            # Extrema stay at the reference stations; never overshoot a lip.
            if secant == 0:
                left = right = 0
            else:
                left = max(0, min(3, left/secant))*secant
                right = max(0, min(3, right/secant))*secant
            h = end[0]-start[0]
            values.append((2*t**3-3*t**2+1)*start[component]
                          +(t**3-2*t**2+t)*h*left
                          +(-2*t**3+3*t**2)*end[component]
                          +(t**3-t**2)*h*right)
        intake_stations.append(tuple(values))
intake_stations.append(intake_outline[-1])
lower_intake = v.profile_loft("Sculpted lower intake", [
    [front_bumper_point(x,bottom+(top-bottom)*height,reveal)
     for height,reveal in ((0,-.008),(0,.007),(.12,-.026),(.87,-.026),(1,.007),(1,-.008))]
    for x,bottom,top in intake_stations
],v.BLACK,root)
# The wrap direction of this cross-section differs from the longitudinal body.
# Give the closed molded insert outward normals before GLB back-face culling.
intake_mesh = bmesh.new()
intake_mesh.from_mesh(lower_intake.data)
bmesh.ops.recalc_face_normals(intake_mesh, faces=list(intake_mesh.faces))
if intake_mesh.calc_volume(signed=True) < 0:
    bmesh.ops.reverse_faces(intake_mesh, faces=list(intake_mesh.faces))
intake_mesh.to_mesh(lower_intake.data)
intake_mesh.free()
lower_intake.data.update()
intake_rim = [
    front_bumper_point(x,bottom+(top-bottom)*height,.010)
    for height,stations in ((.035,intake_stations),(.965,reversed(intake_stations)))
    for x,bottom,top in stations
]
v.pipe("Lower intake molded perimeter",intake_rim+intake_rim[:1],.008,
       headlamp_dark,root)
for x,bottom,top in intake_outline[3:-3]:
    v.pipe("Lower intake support", [
        front_bumper_point(x,bottom+(top-bottom)*height,-.010)
        for height in (.13,.26,.50,.73,.86)
    ], .0035,v.DARK,root)
for height in (.26,.50,.73):
    v.pipe("Lower intake louver", [
        front_bumper_point(x,bottom+(top-bottom)*height,-.003)
        for x,bottom,top in intake_stations[3:-3]
    ], .004,v.DARK,root)
v.pipe("Lower intake bright edge", [
    front_bumper_point(x,bottom+.010,.013) for x,bottom,_ in intake_stations
], .004,alloy,root)
for side in (-1,1):
    v.pipe("Side intake chrome return", [
        front_bumper_point(side*x,z,.016) for x,z in (
            (.594,.476),(.680,.490),(.740,.482),(.792,.469),
            (.817,.450),(.812,.391),(.780,.358),(.730,.340),
            (.675,.324),(.569,.318))
    ], .003,alloy,root)
# The removable towing-eye cover is stamped into the painted bumper band.
tow_cover_outline = [
    (.567,.560),(.579,.574),(.650,.574),(.660,.567),
    (.654,.548),(.645,.543),(.576,.543),(.568,.549),(.567,.560),
]
v.pipe("Front towing eye cover seam", [
    front_bumper_point(x,z,.0007) for x,z in tow_cover_outline
], .0013,rim_shadow,root)

# Body-coloured sensor discs sit flush inside their narrow seals.
for end, direction, z, centers in (
    ("Front",-1,.589,(-.765,-.286,.286,.765)),
    ("Rear",1,.490,(-.805,-.294,.294,.805)),
):
    for x in centers:
        hit,point,normal,_ = bumper_surface.ray_cast((x,direction*4,z),(0,-direction,0))
        if not hit:
            raise ValueError(f"Parking sensor misses {end.lower()} bumper at {x:.3f}")
        for layer,radius,depth,reveal,finish in (
            ("seal",.013,.003,.001,v.DARK),
            ("disc",.0105,.003,.003,white),
        ):
            sensor = v.cylinder(f"{end} parking sensor {layer}",point+normal*reveal,
                                radius,depth,finish,False,24,root)
            sensor.rotation_euler = normal.to_track_quat("Z","Y").to_euler()

# Sit the trim against the bumper face as it rolls into the rear quarter panels.
def rear_bumper_y(x, z):
    hit, point, _, _ = body.ray_cast((x,4,z),(0,-1,0))
    if not hit:
        raise ValueError(f"Rear bumper trim misses shell at {x:.3f}, {z:.3f}")
    return point.y

bumper_edge = []
for step in range(65):
    x = (step-32)*.026
    z = .423+.034*(abs(x)/.832)**6
    bumper_edge.append((x,rear_bumper_y(x,z)+.006,z))
v.pipe("Wraparound rear bumper bright strip",bumper_edge,.008,alloy,root)

for side in (-1,1):
    reflector = [(.745,.556,.566),(.761,.548,.570),(.797,.549,.578),
                 (.842,.555,.582),(.865,.566,.582)]
    for name, margin, reveal, finish in (
        ("Rear reflector gasket",.004,.006,v.DARK),
        ("Rear bumper reflector",0,.010,v.PAINT_RED),
    ):
        v.profile_loft(name,[
            [(side*x,rear_bumper_y(side*x,z)+depth,z) for z,depth in
             ((bottom-margin,-.008),(bottom-margin,reveal),
              (top+margin,reveal),(top+margin,-.008))]
            for x,bottom,top in reflector
        ],finish,root)
    stations = [(side*x,bottom,top) for x,bottom,top in (
        (.450,.368,.377),(.477,.348,.385),(.530,.340,.388),
        (.689,.340,.393),(.760,.352,.403),(.800,.374,.399),
    )]
    v.profile_loft("Dark rear valance insert",[
        [(x,rear_bumper_y(x,z)+depth,z) for z,depth in
         ((bottom,-.013),(bottom,.012),(bottom+.004,.017),
          (top-.004,.017),(top,.012),(top,-.013))]
        for x,bottom,top in stations
    ],v.BLACK,root)
    rim = [(x,rear_bumper_y(x,z)+.018,z)
           for x,z in ([(x,top) for x,_,top in stations]
                       +[(x,bottom) for x,bottom,_ in reversed(stations)])]
    v.pipe("Rear valance bright surround",rim+rim[:1],.004,alloy,root)
# A recessed oval exhaust tip sits beneath the left side of the valance.
exhaust_profile = [
    (2.207,.039,.024),(2.308,.049,.021),(2.351,.047,.019),
    (2.354,.042,.016),(2.348,.037,.013),(2.267,.037,.013),
]
v.profile_loft("Oval exhaust tip",[
    [(-.630+width*math.cos(a),y,.218+height*math.sin(a))
     for a in (n*math.tau/32 for n in range(32))]
    for y,width,height in exhaust_profile
],alloy,root,close_ends=False)
box("Recessed exhaust interior",(-.630,2.265,.218),(.075,.016,.029),v.BLACK,.010)
v.pipe("Exhaust inlet bend",[(-.630,1.980,.283),(-.630,2.105,.243),
                             (-.630,2.220,.218)],.026,v.METAL,root)
spoiler_span = [
    (-.677,1.748,1.929,1.384,.025),(-.620,1.735,1.987,1.403,.036),
    (-.450,1.742,2.029,1.424,.038),(0,1.746,2.047,1.432,.039),
    (.450,1.742,2.029,1.424,.038),(.620,1.735,1.987,1.403,.036),
    (.677,1.748,1.929,1.384,.025),
]
v.profile_loft("Tailgate spoiler",[
    [(x,front+(back-front)*t,z+height*h) for t,h in
     ((0,-.35),(.13,.72),(.41,1),(.77,.76),(1,.15),(.99,-.24),(.70,-.52),(.25,-.60))]
    for x,front,back,z,height in spoiler_span
],white,root)
v.profile_loft("Centre brake lamp graphite bezel",[
    [(x,y+depth,z+height) for depth,height in
     ((-.024,-.013),(-.006,-.012),(.003,-.008),(.003,.009),
      (-.006,.013),(-.024,.012))]
    for x,y,z in ((-.258,2.036,1.431),(-.237,2.042,1.432),
                  (0,2.049,1.433),(.237,2.042,1.432),(.258,2.036,1.431))
],headlamp_dark,root)
v.profile_loft("Centre brake lamp",[
    [(x,y+offset,z+height) for offset,height in
     ((-.012,-.006),(.001,-.007),(.005,-.003),(.005,.005),(.001,.008),(-.012,.007))]
    for x,y,z in ((-.247,2.039,1.431),(-.218,2.043,1.432),
                  (0,2.049,1.433),(.218,2.043,1.432),(.247,2.039,1.431))
],v.TAIL_LAMP,root)
# The rear washer is tucked beneath the spoiler above the swept area.
box("Rear washer seal",(.090,1.998,1.412),(.038,.032,.012),v.RUBBER,.005)
jet = box("Rear washer jet",(.090,2.006,1.401),(.026,.021,.014),v.DARK,.005)
jet.rotation_euler.x = -.35
box("Rear washer outlet",(.090,2.016,1.396),(.010,.004,.004),v.BLACK,.001)

rear_wiper_axis = (.138,1.078)
for name, outline, reveal, radius, finish in (
    ("Rear wiper arm",[rear_wiper_axis,(.057,1.121),(-.092,1.134)],.036,.008,v.DARK),
    ("Rear wiper blade rail",[(.019,1.124),(-.384,1.143)],.032,.007,v.DARK),
    ("Rear wiper rubber edge",[(.016,1.124),(-.381,1.143)],.022,.0045,v.RUBBER),
):
    path = []
    for (x0,z0),(x1,z1) in zip(outline,outline[1:]):
        for step in range(13):
            if path and step == 0:
                continue
            t = step / 12
            x,z = x0+(x1-x0)*t,z0+(z1-z0)*t
            hit,point,_,_ = cabin.ray_cast((x,4,z),(0,-1,0))
            if not hit:
                raise ValueError(f"{name} misses tailgate at {x:.3f}, {z:.3f}")
            path.append((x,point.y+reveal,z))
    v.pipe(name,path,radius,finish,root)
x,z = rear_wiper_axis
pivot = cabin.ray_cast((x,4,z),(0,-1,0))[1]
seal = box("Tailgate wiper seal",(x,pivot.y+.014,z),(.046,.015,.040),v.RUBBER,.007)
seal.rotation_euler.x = -.64
box("Rear wiper spindle",(x,pivot.y+.027,z),(.036,.026,.030),v.DARK,.009)

# Sample both shells where the liftgate wraps around the glass and rear lamps.
hatch_outline = [
    (-.53,1.429),(.53,1.429),(.639,1.392),(.698,1.207),(.750,1.014),
    (.761,.865),(.738,.603),(.654,.515),(-.654,.515),(-.738,.603),
    (-.761,.865),(-.750,1.014),(-.698,1.207),(-.639,1.392),
]
hatch_seam = []
for (x0,z0),(x1,z1) in zip(hatch_outline,hatch_outline[1:]+hatch_outline[:1]):
    steps = max(1,math.ceil(math.hypot(x1-x0,z1-z0)/.025))
    for index in range(steps):
        t = index / steps
        x,z = x0+(x1-x0)*t,z0+(z1-z0)*t
        hits = [point.y for shell in (body,cabin)
                for hit,point,_,_ in (shell.ray_cast((x,4,z),(0,-1,0)),) if hit]
        if not hits:
            raise ValueError(f"Liftgate seam misses the body at {x:.3f}, {z:.3f}")
        hatch_seam.append((x,max(hits)+.0016,z))
v.pipe("Liftgate shut line",hatch_seam+hatch_seam[:1],.0037,v.DARK,root)
liftgate_handle_z = .695
hit,handle_surface,_,_ = body.ray_cast((0,4,liftgate_handle_z),(0,-1,0))
if not hit:
    raise ValueError("Liftgate handle misses rear panel")
handle_y = handle_surface.y
box("Liftgate handle pocket liner",(0,handle_y-.008,liftgate_handle_z),
    (.170,.014,.035),headlamp_dark,.009)
box("Liftgate release paddle",(0,handle_y-.001,liftgate_handle_z+.007),
    (.128,.013,.016),v.DARK,.005)

for rear,y,z in ((False,-2.424,.544),(True,2.383,.597)):
    direction=1 if rear else -1
    box("Plate surround",(0,y,z),(.472,.035,.111),v.DARK,.010)
    box("Rear registration plate" if rear else "Front registration plate",
        (0,y+direction*.020,z),(.445,.012,.091),v.PAINT_WHITE,.005)
    band_x = .199 * direction
    band_y = y + direction * .028
    box("Blue plate band",(band_x,band_y,z),(.033,.004,.084),blue,.002)
    country = v.text_obj("Swedish country code","S",(band_x,band_y+direction*.003,z-.028),
                         .026,v.PAINT_WHITE,root=root,flat=True)
    country.rotation_euler = (math.pi/2,0,math.pi if rear else 0)
    glyph_x = [vertex.co.x for vertex in country.data.vertices]
    country.location.x += direction * (min(glyph_x)+max(glyph_x))*.5
    label=v.text_obj("ARASH lettering","ARASH",(0,y+direction*.031,z-.025),.067,v.BLACK,root=root,flat=True)
    label.rotation_euler=(math.pi/2,0,math.pi if rear else 0)
    extents=[vertex.co.x for vertex in label.data.vertices]
    label.location.x=direction*((min(extents)+max(extents))*.5-.013)

# Give the rear its own model lettering while keeping the small grille monogram.
front_badge = v.text_obj("Passaro grille monogram","P",(-.025,-2.465,.754),
                         .082,alloy,root=root,flat=True)
front_badge.rotation_euler = (math.pi/2,0,0)
rear_badge = v.text_obj("Passaro tailgate lettering","PASSARO",(0,2.381,.757),
                        .054,v.DARK,root=root,flat=True)
rear_badge.rotation_euler = (math.pi/2,0,math.pi)
badge_extents = [vertex.co.x for vertex in rear_badge.data.vertices]
rear_badge.location.x = (min(badge_extents)+max(badge_extents))*.5

# Cut the aperture after all fittings have sampled the original roof shell.
windscreen_cut = v.profile_loft("Windscreen aperture cutter", [
    [(x*.984,y,1.21+(z-1.21)*.96) for x,_,z in windscreen_edge[::4]]
    for y in (-1.3,1.6)
],v.DARK,root)
for modifier in list(cabin.modifiers):
    cabin.modifiers.remove(modifier)
cabin.data.materials.append(v.DARK)
bpy.context.view_layer.objects.active = cabin

def cut_glass_aperture(cutter):
    aperture = cabin.modifiers.new("Glazing aperture","BOOLEAN")
    aperture.object = cutter
    aperture.material_mode = "TRANSFER"
    bpy.ops.object.modifier_apply(modifier=aperture.name)
    bpy.data.objects.remove(cutter,do_unlink=True)

cut_glass_aperture(windscreen_cut)
tailgate_cut = v.profile_loft("Tailgate aperture cutter", [
    [(x*.975,y,1.215+(z-1.215)*.94) for x,_,z in tailgate_edge[::4]]
    for y in (1.20,2.48)
],v.DARK,root)
cut_glass_aperture(tailgate_cut)
for side in (-1,1):
    for outline in (
        ((-.911,.978),(.119,.990),(.130,1.389),(-.280,1.382)),
        ((.233,.992),(1.145,1.006),(1.102,1.393),(.239,1.403)),
        ((1.255,1.009),(1.937,1.020),(1.752,1.347),(1.220,1.385)),
    ):
        side_cut = v.profile_loft("Side glass aperture cutter", [
            [(side*x,y,z) for y,z in outline] for x in (.37,1.15)
        ],v.DARK,root)
        cut_glass_aperture(side_cut)

# Open the inner cabin while preserving the outer door skins and sills.
cabin_opening = box("Cabin interior cutter", (0, .62, 1.06), (1.39, 1.88, 1.04), v.DARK, .06)
bpy.context.view_layer.objects.active = cabin_opening
for modifier in list(cabin_opening.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = body
cabin_cut = body.modifiers.new("Recess the passenger floor", "BOOLEAN")
cabin_cut.operation = "DIFFERENCE"
cabin_cut.material_mode = "TRANSFER"
cabin_cut.object = cabin_opening
bpy.ops.object.modifier_apply(modifier=cabin_cut.name)
bpy.data.objects.remove(cabin_opening, do_unlink=True)

headroom = box("Cabin headroom cutter", (0, .605, 1.00), (1.414, 1.93, .74), v.DARK, .06)
bpy.context.view_layer.objects.active = headroom
for modifier in list(headroom.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = cabin
cut_glass_aperture(headroom)

# The load bay narrows toward the tailgate while keeping the exterior shell.
load_opening = v.profile_loft("Luggage compartment cutter", [
    [(-width, y, .61), (width, y, .61), (width, y, top), (-width, y, top)]
    for y, width, top in ((1.46, .624, 1.36), (1.81, .614, 1.34),
                          (2.02, .588, 1.18), (2.17, .548, 1.038))
], v.DARK, root)
bpy.context.view_layer.objects.active = body
load_cut = body.modifiers.new("Recess the load floor", "BOOLEAN")
load_cut.operation = "DIFFERENCE"
load_cut.material_mode = "TRANSFER"
load_cut.object = load_opening
bpy.ops.object.modifier_apply(modifier=load_cut.name)
bpy.context.view_layer.objects.active = cabin
cut_glass_aperture(load_opening)

dash_top = v.material("Low-glare dashboard top",(.017,.021,.025),0,.83)
dash_sections = []
for y,width in ((-.955,.733),(-.830,.756),(-.560,.766),(-.400,.768),(-.32,.770)):
    section = []
    for step in range(17):
        x = width*(step/8-1)
        hit,point,_,_ = body.ray_cast((x,y,3),(0,0,-1))
        if not hit:
            raise ValueError(f"Dash cover misses body at {x:.3f}, {y:.3f}")
        section.append((x,y,point.z+.009))
    dash_sections.append([
        (section[0][0],y,section[0][2]-.022),*section,
        (section[-1][0],y,section[-1][2]-.022),
    ])
v.profile_loft("Windscreen lower dash cover",dash_sections,dash_top,root)

# Recess the footwells after sampling the original dashboard mounting surface.
footwell = box("Passenger footwell cutter", (0, .43, .605),
              (1.386, 2.26, .610), v.DARK, .034)
bpy.context.view_layer.objects.active = footwell
for modifier in list(footwell.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = body
footwell_cut = body.modifiers.new("Passenger footwell recess", "BOOLEAN")
footwell_cut.material_mode = "TRANSFER"
footwell_cut.object = footwell
bpy.ops.object.modifier_apply(modifier=footwell_cut.name)
bpy.data.objects.remove(footwell, do_unlink=True)

# The opening cuts into the painted shell behind the surrounding trim.
intake_cutter = v.profile_loft("Lower intake opening tool", [
    [front_bumper_point(x,bottom+(top-bottom)*height,reveal)
     for height,reveal in ((.045,.090),(.045,-.051),(.955,-.051),(.955,.090))]
    for x,bottom,top in intake_stations[3:-3]
],v.BLACK,root)
bpy.context.view_layer.objects.active = body
intake_cut = body.modifiers.new("Recessed lower intake opening","BOOLEAN")
intake_cut.operation = "DIFFERENCE"
intake_cut.material_mode = "TRANSFER"
intake_cut.object = intake_cutter
bpy.ops.object.modifier_apply(modifier=intake_cut.name)
bpy.data.objects.remove(intake_cutter,do_unlink=True)
handle_tool = box("Liftgate handle pocket tool",(0,handle_y+.016,liftgate_handle_z),
                  (.187,.068,.045),headlamp_dark,.011)
bpy.context.view_layer.objects.active = handle_tool
for modifier in list(handle_tool.modifiers):
    bpy.ops.object.modifier_apply(modifier=modifier.name)
bpy.context.view_layer.objects.active = body
handle_cut = body.modifiers.new("Recessed liftgate release","BOOLEAN")
handle_cut.operation = "DIFFERENCE"
handle_cut.material_mode = "TRANSFER"
handle_cut.object = handle_tool
bpy.ops.object.modifier_apply(modifier=handle_cut.name)
bpy.data.objects.remove(handle_tool,do_unlink=True)
for tool in door_pocket_tools:
    pocket_cut = body.modifiers.new("Exterior door pull recess","BOOLEAN")
    pocket_cut.operation = "DIFFERENCE"
    pocket_cut.material_mode = "TRANSFER"
    pocket_cut.object = tool
    bpy.ops.object.modifier_apply(modifier=pocket_cut.name)
    bpy.data.objects.remove(tool,do_unlink=True)
# The left-hand wheel sits between the driver's eye and the instrument hood.
wheel_x, wheel_y, wheel_z = .43, -.21, 1.045
rim_radius = .152
wheel_circle = [
    (wheel_x + rim_radius * math.cos(angle),
     wheel_y - .24 * rim_radius * math.sin(angle),
     wheel_z + rim_radius * math.sin(angle))
    for angle in (math.tau * step / 48 for step in range(49))
]
v.pipe("Steering wheel rim", wheel_circle, .015, v.DARK, root)
box("Steering wheel hub", (wheel_x, wheel_y + .005, wheel_z), (.134, .049, .093), v.DARK, .022)
for side in (-1, 1):
    v.pipe("Horizontal steering spoke", [
        (wheel_x + side * .047, wheel_y, wheel_z),
        (wheel_x + side * .111, wheel_y, wheel_z + .004),
        (wheel_x + side * .143, wheel_y, wheel_z + .013),
    ], .015, v.DARK, root)
v.pipe("Lower steering spoke", [
    (wheel_x, wheel_y + .007, wheel_z - .028),
    (wheel_x, wheel_y + .034, wheel_z - .141),
], .014, wheel_finish, root)
box("Instrument binnacle", (.43, -.39, 1.067), (.34, .18, .154), dash_top, .039)
for dial_x in (.357, .503):
    bezel = v.cylinder("Instrument ring", (dial_x, -.296, 1.071), .056, .010, wheel_finish, False, 32, root)
    bezel.rotation_euler.x = math.pi / 2
    dial = v.cylinder("Instrument face", (dial_x, -.287, 1.071), .049, .011, v.BLACK, False, 32, root)
    dial.rotation_euler.x = math.pi / 2
    is_speedometer = dial_x < wheel_x
    intervals = 13 if is_speedometer else 8
    for step in range(intervals + 1):
        angle = math.radians(-30 + step * 240 / intervals)
        v.pipe("Dial graduation", [
            (dial_x + radius * math.cos(angle), -.279, 1.071 + radius * math.sin(angle))
            for radius in (.036, .044)
        ], .0018, wheel_finish, root)

for speed in (0, 60, 120, 180, 260):
    angle = math.radians(-30 + speed * 240 / 260)
    label = v.text_obj(f"Speedometer marking {speed}", str(speed),
                       (.357 + .027 * math.cos(angle), -.278, 1.071 + .027 * math.sin(angle)),
                       .011, v.PAINT_WHITE, root=root, flat=True)
    label.rotation_euler = (math.pi / 2, 0, math.pi)
    glyphs = label.data.vertices
    label.location.x += (min(vertex.co.x for vertex in glyphs) + max(vertex.co.x for vertex in glyphs)) * .5
    label.location.z -= (min(vertex.co.y for vertex in glyphs) + max(vertex.co.y for vertex in glyphs)) * .5

speed_needle = bpy.data.objects.new("SpeedometerNeedle", None)
bpy.context.collection.objects.link(speed_needle)
speed_needle.parent = root
speed_needle.location = (.357, -.274, 1.071)
zero_angle = math.radians(-30)
v.pipe("Speedometer pointer", [
    (0, 0, 0), (.042 * math.cos(zero_angle), 0, .042 * math.sin(zero_angle)),
], .0022, v.PAINT_RED, speed_needle)

box("Centre tunnel housing", (0, .37, .64), (.295, 1.31, .18), dash_top, .052)
box("Lower dashboard fascia", (0, -.304, .786), (1.33, .026, .476), dash_top, .012)
box("Centre stack", (0, -.37, .861), (.305, .161, .31), v.DARK, .036)
box("Centre console satin trim", (0, .055, .743), (.264, .48, .035), wheel_finish, .014)
box("Selector surround", (0, -.055, .765), (.165, .222, .023), v.BLACK, .011)
v.profile_loft("Selector leather gaiter", [
    [(-.062, -.139, .775), (.062, -.139, .775), (.062, .025, .775), (-.062, .025, .775)],
    [(-.023, -.091, .814), (.023, -.091, .814), (.023, -.036, .814), (-.023, -.036, .814)],
], v.DARK, root)
v.pipe("Selector stem", [(0, -.062, .805), (0, -.048, .885)], .012, wheel_finish, root)
box("Selector grip", (0, -.047, .913), (.071, .091, .060), v.DARK, .024)
box("Selector grip inlay", (0, -.066, .940), (.046, .042, .008), wheel_finish, .004)
box("Parking brake switch", (-.081, .105, .772), (.049, .074, .028), v.BLACK, .008)
box("Centre armrest", (0, .575, .803), (.242, .282, .126), v.DARK, .035)

# The rear outlets face the passengers below the back edge of the armrest.
vent_trim = v.material("Rear ventilation piano black", (.028, .031, .035), .08, .42)
box("Rear ventilation console housing", (0, .693, .753),
    (.231, .244, .211), dash_top, .034)
box("Rear ventilation fascia", (0, .812, .771),
    (.204, .023, .149), vent_trim, .011)
box("Rear ventilation recess", (0, .825, .806),
    (.184, .007, .063), v.BLACK, .003)
box("Rear ventilation centre divider", (0, .835, .807),
    (.010, .025, .060), vent_trim, .003)
for side in (-1, 1):
    for height in (.787, .801, .815, .829):
        slat = box("Rear ventilation louvre", (side*.048, .834, height),
                   (.079, .020, .006), v.DARK, .0015)
        slat.rotation_euler.x = -.20
    box("Rear ventilation adjustment tab", (side*.047, .848, .804),
        (.024, .012, .012), wheel_finish, .003)
    box("Rear ventilation temperature key", (side*.061, .831, .727),
        (.023, .012, .018), vent_trim, .004)
box("Rear ventilation control display", (0, .831, .735),
    (.066, .008, .027), v.BLACK, .002)
for part in root.children:
    if part.name.startswith("Rear ventilation "):
        part.location.y -= .035

door_trim = v.material("Door trim charcoal", (.037, .046, .053), .02, .68)
door_insert = v.material("Soft door bolster", (.057, .065, .073), .02, .82)
for side in (-1, 1):
    for door_y, length in ((-.006, .550), (.69, .793)):
        box("Interior door card", (side * .677, door_y, .798),
            (.104, length, .405), door_trim, .044)
        box("Door upper bolster", (side * .628, door_y, .955),
            (.057, length - .046, .082), door_insert, .022)
        box("Door armrest", (side * .611, door_y + .035, .840),
            (.095, length * .62, .070), door_insert, .023)
        handle_y = door_y - length * .26
        box("Interior handle satin frame", (side * .599, handle_y, .923),
            (.025, .153, .073), wheel_finish, .013)
        box("Interior handle pocket", (side * .583, handle_y, .923),
            (.009, .130, .052), v.BLACK, .009)
        v.pipe("Interior door release lever", [
            (side * .573, handle_y - .049, .912),
            (side * .572, handle_y - .026, .927),
            (side * .570, handle_y + .044, .927),
        ], .006, wheel_finish, root)
        speaker_y = door_y - length * .24
        box("Door speaker recess", (side * .620, speaker_y, .693),
            (.025, .174, .132), v.BLACK, .015)
        for rib in range(9):
            height = .648 + rib * .011
            box("Door speaker grille rib", (side * .605, speaker_y, height),
                (.006, .136 - .016 * abs(rib - 4) / 4, .0035), door_trim, .001)

rear_cloth = v.material("Rear seat woven fabric", (.072, .086, .100), 0, .91)
rear_bolster = v.material("Rear seat side trim", (.032, .041, .049), 0, .75)
# The dark cloth inserts are framed by separate padded bolsters.
box("Passenger compartment carpet", (0, .433, .311), (1.36, 2.20, .026), rear_bolster)
front_seat_slide = -.085
for x in (-.43, .43):
    for rail_x in (x-.145, x+.145):
        box("Front seat rail", (rail_x, .262 + front_seat_slide, .349), (.042, .49, .054), v.DARK)
    box("Front seat pedestal", (x, .272 + front_seat_slide, .428), (.342, .375, .138), v.DARK, .036)
    box("Front seat cushion shell", (x, .247 + front_seat_slide, .535), (.461, .470, .120), rear_bolster, .056)
    box("Front seat cushion insert", (x, .239 + front_seat_slide, .593), (.314, .404, .040), rear_cloth, .019)
    for side in (-1, 1):
        bolster = box("Front seat thigh bolster", (x+side*.176, .257 + front_seat_slide, .592),
                      (.094, .421 + front_seat_slide, .086), rear_bolster, .038)
        bolster.rotation_euler.z = side*.07
    back = box("Front seat reclining shell", (x, .485 + front_seat_slide, .825),
               (.440, .122, .514), rear_bolster, .052)
    back.rotation_euler.x = -.20
    insert = box("Front seat back cloth insert", (x, .421 + front_seat_slide, .827),
                 (.305, .041, .409), rear_cloth, .017)
    insert.rotation_euler.x = -.20
    for side in (-1, 1):
        flank = box("Front seat back side support", (x+side*.172, .426 + front_seat_slide, .833),
                    (.082, .075, .376), rear_bolster, .029)
        flank.rotation_euler.x = -.20
        post_x = x+side*.058
        post = v.cylinder("Front head restraint post", (post_x, .541 + front_seat_slide, 1.096),
                          .008, .097, wheel_finish, False, 16, root)
        post.rotation_euler.x = -.126
    box("Front head restraint", (x, .545 + front_seat_slide, 1.197), (.232, .113, .145), rear_bolster, .040)

for x, width in ((.365, .078), (.490, .061)):
    pedal = box("Rubber pedal face", (x, -.536, .407), (width, .031, .105), v.RUBBER, .009)
    pedal.rotation_euler.x = -.37
    arm = v.cylinder("Pedal arm", (x, -.5655, .516), .010, .193, v.DARK, False, 16, root)
    arm.rotation_euler.x = .215

box("Rear bench foam base", (0, 1.083, .588), (1.300, .491, .114), rear_bolster, .048)
for seat_x, width in ((-.433, .384), (0, .408), (.433, .384)):
    box("Rear bench cushion insert", (seat_x, 1.088, .643), (width, .401, .062), rear_cloth, .024)
for back_x, width in ((-.263, .755), (.385, .491)):
    backrest = box("Split rear backrest", (back_x, 1.371, .847),
                   (width, .141, .439), rear_bolster, .036)
    backrest.rotation_euler.x = -.16
for seat_x in (-.431, 0, .431):
    back_insert = box("Rear backrest cloth insert", (seat_x, 1.297, .861),
                      (.283, .039, .333), rear_cloth, .018)
    back_insert.rotation_euler.x = -.16
    for post_side in (-1, 1):
        post_x = seat_x + post_side * .047
        v.pipe("Rear headrest post", [(post_x, 1.399, 1.031), (post_x, 1.411, 1.145)],
               .007, wheel_finish, root)
    restraint_width = .184 if seat_x else .158
    box("Rear head restraint", (seat_x, 1.409, 1.176),
        (restraint_width, .104, .144), rear_bolster, .034)
for buckle_x in (-.214, .214):
    box("Rear seatbelt buckle", (buckle_x, 1.22, .686), (.037, .049, .058), v.DARK, .006)
    box("Rear seatbelt release", (buckle_x, 1.214, .715), (.026, .029, .006), v.PAINT_RED, .003)

load_carpet = v.material("Luggage floor anthracite carpet", (.047, .054, .061), 0, .96)
v.profile_loft("Luggage compartment carpeted floor", [
    [(-width, y, .622), (width, y, .622), (width, y, .648), (-width, y, .648)]
    for y, width in ((1.48, .600), (1.74, .599), (2.01, .570), (2.14, .540))
], load_carpet, root)
box("Load floor pull recess", (0, 2.058, .649), (.130, .068, .005), v.BLACK, .009)
box("Load floor pull handle", (0, 2.067, .653), (.090, .017, .008), wheel_finish, .004)
box("Luggage threshold scuff plate", (0, 2.147, .670), (1.052, .052, .054), v.DARK, .012)
box("Inner tailgate lower trim", (0, 2.138, .875), (1.074, .032, .339), load_carpet, .012)
for groove_x in (-.40, -.20, 0, .20, .40):
    box("Load threshold rib", (groove_x, 2.145, .700), (.142, .012, .005), wheel_finish, .002)
for side in (-1, 1):
    box("Luggage compartment side trim", (side * .569, 1.814, .796),
        (.063, .625, .280), load_carpet, .036)
    box("Luggage cover mounting end", (side * .558, 1.529, .999),
        (.091, .123, .086), v.DARK, .017)
    box("Cargo lashing recess", (side * .475, 2.039, .652),
        (.091, .080, .009), v.BLACK, .008)
    v.pipe("Cargo lashing loop", [(side * .513, 2.018, .655), (side * .496, 2.048, .666),
                                 (side * .457, 2.048, .666), (side * .443, 2.018, .655)],
           .0058, wheel_finish, root)
box("Retractable luggage cover cassette", (0, 1.529, .997), (1.118, .084, .065), v.DARK, .020)
box("Partly extended luggage cover", (0, 1.676, .994), (1.081, .245, .012), load_carpet, .006)
box("Luggage cover pull bar", (0, 1.801, .996), (1.111, .033, .023), v.DARK, .008)
box("Luggage cover grip", (0, 1.811, 1.006), (.134, .057, .014), wheel_finish, .007)

# Boolean cuts can leave short edges and collapsed UV loops on the painted shell.
body_mesh = bmesh.new()
body_mesh.from_mesh(body.data)
bmesh.ops.dissolve_degenerate(body_mesh, dist=.0001, edges=list(body_mesh.edges))
body_mesh.to_mesh(body.data)
body_mesh.free()
unwrap_body(body)

v.export_vehicle(root,"family_estate.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(v.SOURCE_DIR)/"FamilyEstate.blend"))
