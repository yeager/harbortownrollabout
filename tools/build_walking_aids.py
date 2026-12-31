"""Editable pushchair and rollator props, oriented for the pedestrian rig."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene,cube,cylinder,material,profile_loft,RUBBER,METAL,DARK,SOURCE_DIR
from build_environment import export,OUT

def stroller_canopy(root, fabric, binding):
    # Closed, thin shell that curves from the head end to the brow of the hood.
    vertices, faces, edge_faces = [], [], []
    seams = (.60, 1.22, 1.85)
    # Sample tightly at each bow and more sparsely across the taut panels.
    angles = sorted([.16, .257, .39, .81, 1.01, 1.43, 1.64, 2., 2.10] +
                    [a+d for a in seams for d in (-.069, -.012, .012, .069)])
    half_ring = 7
    ring_size = half_ring*2
    for angle in angles:
        distance = min(abs(angle-a) for a in seams)
        bow = .005 if distance < .02 else -.002 if distance < .08 else 0
        width = .245 + .016 * math.sin(angle) + bow
        y = .830 + (.271+bow) * math.cos(angle)
        z = .701 + (.347+bow) * math.sin(angle)
        for inside in (False, True):
            across = range(half_ring-1,-1,-1) if inside else range(half_ring)
            for column in across:
                fraction = 2*column/(half_ring-1)-1
                crown = .038*(1-fraction*fraction)*math.sin(angle)
                wall = .014 if inside else 0
                vertices.append((fraction*(width-.012*inside),
                                 y-wall*math.cos(angle),z+crown-wall*math.sin(angle)))
    # The second section meets the cot rim. Below it the hood remains
    # closed at the mount. Above it the two fabric layers fan down to the
    # rim, sharing the hood's edge vertices and following its seams.
    rim_ring = 1
    folds = {}
    for side, outer, inner in ((-1, 0, ring_size-1), (1, half_ring-1, half_ring)):
        folds[outer] = len(vertices)
        folds[inner] = len(vertices)+1
        vertices.extend([(side*.251, .848, .804), (side*.239, .848, .804)])
    # Gather both layers toward the hinge. Keep the relief strongest near
    # the middle of the side panel, fading into the rigid mounting point.
    pleats = {}
    for column, pivot in folds.items():
        side = 1 if vertices[pivot][0] > 0 else -1
        for ring in range(rim_ring, len(angles)):
            vertex = ring*ring_size+column
            point = Vector(vertices[pivot]).lerp(Vector(vertices[vertex]), .57)
            distance = min(abs(angles[ring]-a) for a in seams)
            point.x += side*(.004 if distance < .02 else -.006 if distance < .08 else -.002)
            pleats[vertex] = len(vertices)
            vertices.append(tuple(point))
    for ring, angle in enumerate(angles[:-1]):
        first = ring*ring_size
        is_seam = any(abs((angle+angles[ring+1])/2-seam) < .014 for seam in seams)
        for across in range(ring_size):
            a = first+across
            b = first+(across+1)%ring_size
            if ring >= rim_ring and across in (half_ring-1, ring_size-1):
                for column in (across, (across+1)%ring_size):
                    vertex = first+column
                    nxt = vertex+ring_size
                    faces.append((vertex, nxt, pleats[nxt], pleats[vertex]))
                    faces.append((pleats[vertex], pleats[nxt], folds[column]))
                    edge_faces.extend([is_seam and column < half_ring]*2)
                continue
            faces.append((a,b,b+ring_size,a+ring_size))
            edge_faces.append(across in (half_ring-1,ring_size-1) or
                              (is_seam and across < half_ring-1))
    smooth_count = len(faces)
    for ring in (rim_ring, len(angles)-1):
        first = ring*ring_size
        for a, b in ((0, ring_size-1), (half_ring-1, half_ring)):
            faces.append((first+a, first+b, pleats[first+b], pleats[first+a]))
            faces.append((pleats[first+a], pleats[first+b], folds[b], folds[a]))
            edge_faces.extend([True, True])
    for end in (0,(len(angles)-1)*ring_size):
        for across in range(half_ring-1):
            faces.append((end+across,end+across+1,
                          end+ring_size-2-across,end+ring_size-1-across))
            edge_faces.append(True)
    mesh = bpy.data.meshes.new("Curved fabric canopy")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(fabric)
    mesh.materials.append(binding)
    hood = bpy.data.objects.new("Curved fabric canopy", mesh)
    bpy.context.collection.objects.link(hood)
    hood.parent = root
    for poly, edge in zip(mesh.polygons, edge_faces):
        poly.material_index = int(edge)
        poly.use_smooth = poly.index < smooth_count
    bpy.ops.object.select_all(action="DESELECT")
    hood.select_set(True)
    bpy.context.view_layer.objects.active = hood
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.uv.smart_project(island_margin=.025)
    bpy.ops.object.mode_set(mode="OBJECT")


def stroller_bedding(root, lining):
    cube("Carrycot mattress", (0, .738, .648), (.392, .642, .052), lining, .024, root)
    cube("Head cushion", (0, .981, .684), (.318, .111, .049), lining, .022, root)
    cotton = material("Ochre blanket cotton", (.77, .53, .29), 0, .84)
    hem = material("Ochre blanket folded cotton edge", (.60, .37, .18), 0, .86)
    end = .912
    stations = [.465, .471, .48, .489, .498, .508, .520]
    stations += [.534 + index * .014 for index in range(26)]
    stations += [.892, .905, end]
    rings = []
    for y in stations:
        width = .183 - .029 * math.exp(-((y - .465) / .025)**2)
        width -= .035 * math.exp(-((y - end) / .028)**2)
        thickness = .025 - .013 * math.exp(-((y - .465) / .013)**2)
        thickness -= .013 * math.exp(-((y - end) / .013)**2)
        ring = []
        for index in range(32):
            angle = math.tau * index / 32
            across, vertical = math.cos(angle), math.sin(angle)
            x = width * math.copysign(abs(across)**.42, across)
            crown = math.copysign(abs(vertical)**.48, vertical)
            fold = .009 * math.exp(-((y - .492) / .016)**2)
            drape = .005 * math.sin(42*x + 16*y) + .003 * math.cos(53*y - 14*x)
            ring.append((x, y, .686 + thickness*crown + max(0, crown)*(fold+drape)))
        rings.append(ring)
    blanket = profile_loft("Folded carrycot blanket", rings, cotton, root, unwrap=True)
    blanket.data.materials.append(hem)
    for face in blanket.data.polygons:
        if face.center.y < .489:
            face.material_index = 1


def stroller_quilted_lining(root, lining, stitching, side):
    start, length, bays = .383, .704, 7
    pitch = length / bays
    stations = [index * pitch + pitch * fraction for index in range(bays)
                for fraction in (0, .027, .16, .37, .63, .84, .973)]
    stations.append(length)
    rings = []
    for distance in stations:
        phase = (distance / pitch) % 1.0
        loft = math.sin(math.pi * phase) ** .68
        taper = 1 - .20 * math.exp(-min(distance,length-distance)/.022)
        ring = []
        for index in range(16):
            angle = math.tau * index / 16
            across, vertical = math.cos(angle), math.sin(angle)
            x = .207 + .011 * across + .009 * min(0,across) * loft
            z = .698 + .083 * taper * math.copysign(abs(vertical)**.59,vertical)
            ring.append((side*x,start+distance,z))
        rings.append(ring)
    quilt = profile_loft("Quilted carrycot side lining",rings,lining,root,unwrap=True)
    quilt.data.materials.append(stitching)
    for face in quilt.data.polygons:
        phase = ((face.center.y-start)/pitch) % 1.0
        if min(phase,1.0-phase) < .024:
            face.material_index = 1

def rollator_backrest(root, seat, binding):
    # The band bows away from the seat and narrows at the existing tube ends.
    rings = []
    for step in range(-10, 11):
        t = step / 10
        x = .239 * t
        y = .785 + .083 * (1 - t*t)
        z = .744 + .024 * (1 - t*t)
        half_height = .024 + .040 * (1 - t**4)
        depth = .010 + .004 * (1 - t*t)
        # Rounded binding at the top and bottom, with a lightly padded face.
        section = [
            (0, half_height), (.007, half_height-.002),
            (depth, half_height-.009), (depth+.003, 0),
            (depth, .009-half_height), (.007, .002-half_height),
            (0, -half_height), (-.007, .002-half_height),
            (-depth, .009-half_height), (-depth-.003, 0),
            (-depth, half_height-.009), (-.007, half_height-.002),
        ]
        rings.append([(x, y+dy, z+dz) for dy, dz in section])
    band = profile_loft("Padded backrest", rings, seat, root, unwrap=True)
    band.data.materials.append(binding)
    width = len(rings[0])
    for face in band.data.polygons:
        row, edge = divmod(face.index, width)
        if row >= len(rings)-1 or edge in (0, 5, 6, 11):
            face.material_index = 1


def rollator_grip(root, side):
    start = Vector((side * .26, .42, .90))
    span = Vector((0, -.15, .011))
    across = Vector((1, 0, 0))
    upward = across.cross(span).normalized() * -1
    sections = [
        (-.035, .012, .012, 0), (0, .019, .019, 0),
        (.09, .021, .020, 0), (.16, .019, .018, 0),
        (.24, .015, .015, .001), (.47, .016, .016, .002),
        (.64, .017, .017, .002), (.80, .016, .015, .002),
        (.91, .017, .016, .001), (1.01, .020, .019, 0),
        (1.06, .012, .012, 0),
    ]
    # Taper the moulded finger channels out toward the sides of each grip.
    channels = (.35,.51,.67,.83)
    positions = sorted({row[0] for row in sections} | {
        channel + offset for channel in channels for offset in (-.036,-.018,0,.018,.036)
    })
    rings = []
    section_index = 0
    for position in positions:
        while position > sections[section_index+1][0]:
            section_index += 1
        left, right = sections[section_index:section_index+2]
        t = (position-left[0])/(right[0]-left[0])
        width, height, offset = (a+(b-a)*t for a,b in zip(left[1:],right[1:]))
        center = start + position * span + side * offset * across
        channel_depth = .0024 * max(
            max(0.0,1.0-((position-channel)/.036)**2)**2 for channel in channels
        )
        ring = []
        for index in range(24):
            angle = math.tau * index / 24
            underside = max(0.0,-math.sin(angle))
            radial = 1.0 - channel_depth * underside**2 / height
            ring.append(tuple(center + radial * (
                across * (width * math.cos(angle)) + upward * (height * math.sin(angle))
            )))
        rings.append(ring)
    profile_loft(f"Contoured rollator grip {side}", rings, RUBBER, root, unwrap=True)


def stroller_canopy_mount(root, side):
    # The curved end of the canopy enters the support above the cot rim.
    pivot = Vector((side*.270,1.060,.762))
    cube("Canopy mount backing",pivot,(.044,.088,.097),DARK,.015,root)
    cylinder("Canopy mount pivot housing",pivot+Vector((side*.019,0,.006)),
             .043,.029,DARK,True,28,root)
    cylinder("Canopy mount pivot cap",pivot+Vector((side*.035,0,.006)),
             .027,.010,RUBBER,True,24,root)
    cylinder("Canopy mount pivot pin",pivot+Vector((side*.041,0,.006)),
             .012,.008,METAL,True,20,root)
    rings = []
    for z, x, y, width, depth in (
        (.779,.272,1.066,.026,.057),(.803,.268,1.073,.030,.050),
        (.836,.261,1.077,.025,.039),(.854,.249,1.073,.023,.030),
        (.867,.246,1.065,.017,.024),
    ):
        rings.append([(side*x+sx*width/2,y+sy*depth/2,z)
                      for sx,sy in ((-1,-1),(1,-1),(1,1),(-1,1))])
    support = profile_loft("Canopy mount curved arm",rings,DARK,root,unwrap=True)
    bevel = support.modifiers.new("Moulded support edges", "BEVEL")
    bevel.width, bevel.segments = .004, 2


def rollator_height_adjuster(root, side, lower, upper):
    axis = (upper - lower).normalized()
    center = lower.lerp(upper,.755)
    collar = cylinder("Height adjustment clamp",center,.029,.094,DARK,False,24,root)
    collar.rotation_euler = axis.to_track_quat("Z","Y").to_euler()
    ferrule = cylinder("Height adjustment ferrule",center+axis*.046,.026,.016,
                       METAL,False,24,root)
    ferrule.rotation_euler = collar.rotation_euler
    cylinder("Height adjustment threaded stem",center+Vector((side*.035,0,0)),
             .011,.026,METAL,True,16,root)
    grip_rings = []
    for offset, radius, scallop in ((.043,.021,.0),(.049,.030,.08),
                                    (.061,.031,.10),(.069,.025,.06)):
        ring = []
        for step in range(36):
            angle = side*math.tau*step/36
            lobe = radius*(1 + scallop*math.cos(6*angle))
            ring.append(center+Vector((side*offset,lobe*math.cos(angle),lobe*math.sin(angle))))
        grip_rings.append(ring)
    profile_loft("Six-lobe height adjustment knob",grip_rings,RUBBER,root,unwrap=True)
    cylinder("Height adjustment knob cap",center+Vector((side*.069,0,0)),
             .013,.006,DARK,True,20,root)


def rollator_bag(root, canvas, webbing, binding):
    def corners(width, depth, radius):
        for corner in range(4):
            cx = (width-radius) * (1 if corner in (0,3) else -1)
            cy = (depth-radius) * (1 if corner < 2 else -1)
            for step in range(5):
                angle = (corner+step/4)*math.pi*.5
                yield cx+radius*math.cos(angle), cy+radius*math.sin(angle)

    # The fabric pulls in above the reinforced base and under the lid.
    rings = []
    for z, width, depth in (
        (.278,.134,.048), (.283,.153,.065), (.296,.167,.076),
        (.314,.174,.083), (.327,.174,.082), (.341,.182,.090),
        (.390,.189,.096), (.456,.192,.096), (.475,.190,.091),
        (.489,.193,.094), (.507,.196,.095), (.526,.191,.090),
    ):
        rings.append([(x,.8+y,z) for x,y in corners(width,depth,.036)])
    profile_loft("Shopping bag", rings, canvas, root, unwrap=True)

    def lid(name, rows, finish):
        rings = [[(x,.8+y,z) for x,y in corners(w,d,.039)] for z,w,d in rows]
        profile_loft(name, rings, finish, root, unwrap=True)

    lid("Shopping bag flap", [
        (.513,.196,.096), (.518,.204,.102), (.530,.205,.103),
        (.539,.196,.098), (.545,.173,.086), (.548,.140,.060),
    ], binding)
    lid("Flap bound edge", [
        (.513,.197,.097), (.515,.204,.103), (.518,.206,.104), (.521,.204,.102),
    ], webbing)

    # Rounded gusset and fabric face overlap the bag at its narrowest point.
    def pocket(name, rows, finish):
        rings = [[(x,y,.403+z) for x,z in corners(w,h,.026)] for y,w,h in rows]
        profile_loft(name, rings, finish, root, unwrap=True)

    pocket("Pocket binding", [
        (.876,.143,.070), (.895,.155,.078), (.904,.154,.077), (.908,.150,.074),
    ], binding)
    pocket("Rounded pocket panel", [
        (.905,.148,.072), (.911,.147,.071), (.915,.137,.063), (.916,.114,.052),
    ], canvas)
    pull = material("Copper pull loop", (.63,.225,.065), .23,.45)
    teeth = []
    for front, count, y, z, spacing in (
        (True,31,.917,.438,.0074), (False,27,.6965,.529,.012),
    ):
        facing = 1 if front else -1
        length = (count+2)*spacing
        cube("Pocket zipper tape" if front else "Zipper tape",
             (0,y,z),(length,.004,.015),binding,.001,root,bevel_segments=1)
        for i in range(count):
            x = (i-count//2)*spacing
            teeth.append(cube("Zipper tooth",(x,y+facing*.0025,z+(-1)**i*.001),
                              (spacing*.65,.002,.005),METAL,0,root))
        x = (count//2-1)*spacing
        cube("Zipper slider",(x,y+facing*.005,z),(.014,.007,.010),METAL,.002,root,bevel_segments=1)
        tab = cube("Zip pull",(x-.004,y+facing*.009,z-.012),
                   (.008,.004,.025),pull,.001,root,bevel_segments=1)
        tab.rotation_euler.y = .32
    return teeth


def build(pram):
    clear_scene()
    name="Barnvagn" if pram else "Rullator"
    root=bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(root)
    finish=material("Forest upholstery" if pram else "Berry enamel",
                    (.045,.18,.14) if pram else (.41,.047,.083),.18,.43)
    def bar(a,b,r,mat,name="Frame tube"):
        a,b=Vector(a),Vector(b)
        tube=cylinder(name,(a+b)/2,r,(b-a).length,mat,False,12,root)
        tube.rotation_euler=(b-a).to_track_quat("Z","Y").to_euler()
    def pad(label,loc,size,mat,bevel):
        return cube(label,loc,size,mat,bevel,root)
    def wheel_ring(name, centre, outer, section, half_width, finish):
        segments = (40, 10) if name == "Tyre" else (32, 8)
        bpy.ops.mesh.primitive_torus_add(major_segments=segments[0], minor_segments=segments[1],
                                        major_radius=outer-section, minor_radius=section,
                                        location=centre)
        ring = bpy.context.object
        ring.name = name
        for vertex in ring.data.vertices:
            vertex.co.z *= half_width/section
        for face in ring.data.polygons:
            face.use_smooth = True
        ring.rotation_euler.y = math.pi/2
        ring.data.materials.append(finish)
        ring.parent = root
        return ring
    dishes = []
    for side in [-1,1]:
        x=side*.26
        for y,radius in [(.35,.14 if pram else .10),(.99,.105 if pram else .09)]:
            spokes = []
            if pram:
                center = (x,y,radius)
                wheel_ring("Tyre",center,radius,radius*.20,.026,RUBBER)
                rim = wheel_ring("Wheel dish outer rim",center,radius*.79,radius*.107,.020,DARK)
                hub = cylinder("Hub casting",center,radius*.33,.064,DARK,True,24,root)
                for spoke in range(5):
                    angle = spoke*math.tau/5
                    radial = Vector((0,math.sin(angle),math.cos(angle)))
                    across = Vector((0,math.cos(angle),-math.sin(angle)))
                    sections = []
                    for reach, width, sweep in ((.27,.101,0),(.46,.081,.034),(.68,.065,.083)):
                        point = radius*(radial*reach+across*sweep)
                        sections.append([
                            point+Vector((axle*.010,0,0))+across*(edge*radius*width)
                            for axle, edge in ((-1,-1),(1,-1),(1,1),(-1,1))
                        ])
                    rib = profile_loft("Wheel dish swept spoke",sections,DARK,root,unwrap=True)
                    rib.location = center
                    spokes.append(rib)
                cylinder("Hub badge inset",(x+side*.042,y,radius),radius*.142,.023,METAL,True,20,root)
            else:
                wheel_ring("Tyre",(x,y,radius),radius,.017,.026,RUBBER)
                rim = wheel_ring("Wheel dish outer rim",(x,y,radius),radius-.024,.008,.015,METAL)
                hub = cylinder("Hub casting",(x,y,radius),radius*.32,.073,METAL,True,24,root)
                for spoke in range(5):
                    angle = spoke*math.tau/5
                    middle = (radius-.024+radius*.24)/2
                    casting = cube("Wheel dish spoke",
                                  (x,y+middle*math.sin(angle),radius+middle*math.cos(angle)),
                                  (.021,.015,radius*.76-.024),METAL,.004,root,bevel_segments=2)
                    casting.rotation_euler.x = -angle
                    spokes.append(casting)
            dishes.append((rim, hub, spokes))
            hub_depth = .019 if pram else .023
            hub_offset = .035 if pram else .041
            cylinder("Hub",(x+side*hub_offset,y,radius),radius*.27,hub_depth,DARK,True,16,root)
        if pram:
            bar((x,.90,.235),(x,.34,.94),.019,finish)
        else:
            lower = Vector((x,.891,.241))
            upper = Vector((x,.355,.892))
            bar(lower,lower.lerp(upper,.765),.019,finish,"Height adjustment outer tube")
            bar(lower.lerp(upper,.755),upper,.015,METAL,"Height adjustment inner tube")
            rollator_height_adjuster(root,side,lower,upper)
            # The fixed bend carries the vertical swivel ahead of the wheel axle.
            pad("Front caster frame adapter",(x,.948,.247),(.067,.153,.052),finish,.018)
            cylinder("Front caster bearing housing",(x,1.020,.232),.031,.066,DARK,False,24,root)
            cylinder("Front caster thrust washer",(x,1.020,.211),.033,.013,METAL,False,24,root)
            pad("Front caster fork crown",(x,1.015,.198),(.088,.063,.029),DARK,.012)
            for cheek in (-1,1):
                rings = []
                for offset,y,z,width,depth in (
                    (.041,.990,.078,.012,.020),(.042,.991,.094,.015,.029),
                    (.044,.996,.128,.015,.036),(.039,1.006,.169,.018,.039),
                    (.031,1.012,.200,.020,.051),
                ):
                    rings.append([(x+cheek*offset+a*width*.5,y+b*depth*.5,z)
                                  for a,b in ((-1,-1),(1,-1),(1,1),(-1,1))])
                profile_loft("Front caster curved fork blade",rings,DARK,root,unwrap=True)
            cylinder("Front caster axle cap",(x+side*.057,.990,.090),.013,.009,METAL,True,16,root)
        bar((x,.35,.14),(x,.85,.66),.019,METAL)
        if pram:
            bar((x,.41,.84),(x,.31,.92),.027,RUBBER)
        else:
            rollator_grip(root, side)
    bar((-.26,.79,.55),(.26,.79,.55),.017,METAL)
    if pram:
        bar((-.222,.350,.14),(.222,.350,.14),.016,METAL)
        pad("Rear brake pedal", (0,.318,.155), (.109,.086,.026), DARK,.010)
        for side in (-1, 1):
            x = side*.26
            # The folding joint encloses the crossing of the front and rear frame tubes.
            joint = Vector((x,.693,.496))
            for offset in (-.023,.023):
                cheek = pad("Stroller folding hinge cheek",joint+Vector((offset,0,0)),
                            (.020,.115,.096),DARK,.007)
                cheek.rotation_euler.x = -.21
            cylinder("Stroller folding hinge pivot",joint,.034,.071,METAL,True,24,root)
            cylinder("Stroller folding hinge cover",joint+Vector((side*.040,0,0)),
                     .026,.017,DARK,True,24,root)
            cylinder("Stroller folding hinge axle cap",joint+Vector((side*.050,0,0)),
                     .012,.008,METAL,True,16,root)
            latch_at = joint+Vector((side*.038,-.023,.030))
            pad("Stroller folding latch surround",latch_at,(.021,.038,.033),DARK,.008)
            pad("Stroller folding latch button",latch_at+Vector((side*.011,0,0)),
                (.009,.027,.022),METAL,.003)
            pad("Front swivel housing", (x,.907,.233), (.066,.078,.073), DARK,.017)
            pad("Swivel release latch", (x,.870,.250), (.034,.031,.023), METAL,.007)
            bar((x,.924,.220),(side*.218,.961,.188),.017,DARK)
            bar((side*.218,.961,.188),(side*.218,.990,.105),.017,DARK)
            bar((side*.213,.990,.105),(x,.990,.105),.013,METAL)
        bar((-.26,.32,.93),(.26,.32,.93),.016,RUBBER,"Stroller push bar")
        pad("Carrycot base",(0,.74,.56),(.51,.77,.15),DARK,.066)
        for side in [-1,1]:
            pad("Cot side",(side*.238,.74,.68),(.055,.76,.22),finish,.024)
        for y in [.39,1.09]:
            pad("Cot end",(0,y,.68),(.46,.06,.22),finish,.024)
        binding = material("Sage canopy piping", (.17,.32,.24), 0,.80)
        lining = material("Carrycot cotton lining", (.59,.57,.46), 0,.86)
        stitching = material("Carrycot cotton stitch channels", (.47,.45,.36), 0,.91)
        basket = material("Charcoal basket weave", (.056,.069,.062), 0,.91)
        stroller_canopy(root, finish, binding)
        stroller_bedding(root, lining)
        for side in (-1, 1):
            x = side*.243
            pad("Padded cot rim", (x,.735,.799), (.060,.742,.037), binding,.015)
            stroller_quilted_lining(root, lining, stitching, side)
            stroller_canopy_mount(root,side)
            bar((side*.238,.69,.49),(side*.172,.71,.35),.014,DARK)
            bar((side*.23,.89,.54),(side*.172,.87,.35),.014,DARK)
            pad("Basket side hem", (side*.176,.791,.354), (.026,.38,.034), binding,.011)
        pad("Basket cradle", (0,.791,.267), (.342,.352,.026), basket,.011)
        for side in (-1, 1):
            wall_rings = []
            end_rings = []
            for z, half_width, half_length in ((.274,.161,.169),(.305,.168,.176),(.351,.176,.184)):
                wall_rings.append([(side*half_width+u*.008,.791+v*half_length,z)
                                   for u, v in ((-1,-1),(1,-1),(1,1),(-1,1))])
                end_rings.append([(u*half_width,.791+side*half_length+v*.008,z)
                                  for u, v in ((-1,-1),(1,-1),(1,1),(-1,1))])
            profile_loft("Basket mesh side", wall_rings, basket, root, unwrap=True)
            profile_loft("Basket mesh end", end_rings, basket, root, unwrap=True)
        for y in (.607,.975):
            pad("Basket end hem",(0,y,.354),(.34,.026,.034),binding,.011)
        for y in (.388,1.091):
            pad("Cot end piping",(0,y,.799),(.431,.042,.037),binding,.014)
    else:
        seat = material("Rollator seat vinyl", (.08,.092,.098), 0,.72)
        pouch = material("Rollator bag canvas", (.084,.105,.118), 0,.90)
        webbing = material("Rollator woven webbing", (.18,.22,.23), 0,.88)
        pad("Folding seat", (0,.65,.56), (.47,.30,.056), DARK,.024)
        edge_binding = material("Rollator seat edge binding", (.043,.056,.060), 0,.83)
        cushion_rings = []
        for half_width, half_depth, height in (
            (.207,.123,.578), (.219,.132,.583), (.223,.138,.593),
            (.226,.141,.597), (.226,.141,.601), (.222,.138,.605),
            (.216,.132,.612), (.204,.120,.617),
        ):
            radius = .034
            ring = []
            for corner, (side_x, side_y) in enumerate(((1,1),(-1,1),(-1,-1),(1,-1))):
                for step in range(7):
                    angle = (corner+step/6)*math.pi*.5
                    ring.append((side_x*(half_width-radius)+radius*math.cos(angle),
                                 .65+side_y*(half_depth-radius)+radius*math.sin(angle),height))
            cushion_rings.append(ring)
        cushion = profile_loft("Padded seat upper",cushion_rings,seat,root,unwrap=True)
        cushion.data.materials.append(edge_binding)
        ring_size = len(cushion_rings[0])
        for face in cushion.data.polygons:
            if 2 <= face.index // ring_size <= 4:
                face.material_index = 1
        for side in (-1, 1):
            pad("Seat pull strap tab", (side*.062,.650,.618), (.041,.036,.009), webbing,.003)
        handle_path = [Vector((-.063+i*.009,.650,.619+.025*math.sin(math.pi*i/14)**.72))
                       for i in range(15)]
        strap_rings = []
        for i, center in enumerate(handle_path):
            tangent = (handle_path[min(i+1,14)]-handle_path[max(i-1,0)]).normalized()
            thickness = Vector((-tangent.z,0,tangent.x))*.0028
            strap_rings.append([
                center + across*Vector((0,.012,0)) + depth*thickness
                for across, depth in ((-1,-1),(1,-1),(1,1),(-1,1))
            ])
        profile_loft("Arched folding pull strap",strap_rings,webbing,root,unwrap=True)
        teeth = rollator_bag(root, pouch, webbing, edge_binding)
        rollator_backrest(root, seat, edge_binding)
        for side in (-1, 1):
            x = side*.26
            bar((x,.35,.86),(x,.28,.84),.015,METAL)
            bar((side*.236,.785,.744),(x,.635,.582),.014,finish)
            bar((side*.203,.757,.565),(side*.184,.767,.509),.015,DARK)
            pad("Bag hanging strap", (side*.201,.800,.495), (.016,.044,.083), webbing,.005)
            pad("Bag strap keeper", (side*.211,.800,.514), (.012,.054,.029), DARK,.004)
            # The hinge straddles the actual intersection of the two frame tubes.
            pivot = Vector((x,.686,.490))
            for cheek in (-1, 1):
                pad("Folding hinge cheek plate", pivot+Vector((cheek*.027,0,0)),
                    (.016,.116,.094), DARK,.004)
            cylinder("Folding hinge pivot barrel", pivot, .032,.062,METAL,True,20,root)
            cylinder("Folding hinge outer washer", pivot+Vector((side*.038,0,0)),
                     .026,.010,DARK,True,16,root)
            cylinder("Folding hinge hex head", pivot+Vector((side*.047,0,0)),
                     .017,.013,METAL,True,6,root)
            latch = pad("Folding hinge lock lever",
                        pivot+Vector((side*.030,.019,.050)), (.039,.051,.035), finish,.010)
            latch.rotation_euler.x = -.29
            # Brake levers lie under the existing hand grips.
            pad("Brake lever mount", (x,.352,.854), (.070,.073,.040), DARK,.012)
            bar((x,.349,.854),(x,.390,.809),.010,METAL)
            bar((x,.390,.809),(x,.291,.820),.010,DARK)
            # The cable loops around the folding joint and brakes the rear wheel.
            cable_route = [
                (x,.381,.828), (x,.418,.809), (x,.502,.728),
                (x,.628,.576), (x+side*.024,.686,.516),
                (x+side*.026,.618,.443), (x+side*.026,.501,.323),
                (x+side*.018,.400,.219), (x,.382,.204),
            ]
            for start, end in zip(cable_route, cable_route[1:]):
                bar(start,end,.006,RUBBER)
            pad("Rear brake shoe", (x,.378,.202), (.045,.043,.027), DARK,.008)
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/(name+".blend")))

    # Keep spokes editable in the source. Only the exported rigid dish shares
    # one surface and rotates about the rim centre. Tyres and caps stay separate.
    for rim, hub, spokes in dishes:
        bpy.ops.object.select_all(action="DESELECT")
        for piece in [rim, hub, *spokes]:
            piece.select_set(True)
        bpy.context.view_layer.objects.active = rim
        bpy.ops.object.join()
        rim.name = "Wheel dish five spokes"
    if not pram:
        # Keep individual teeth editable, but export a single fixed zipper mesh.
        bpy.ops.object.select_all(action="DESELECT")
        for tooth in teeth:
            tooth.select_set(True)
        bpy.context.view_layer.objects.active = teeth[0]
        bpy.ops.object.join()
        teeth[0].name = "Zipper teeth"
    export(root,str(Path(OUT)/(name.lower()+".glb")))

if __name__ == "__main__":
    requested = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    if not requested or "stroller" in requested:
        build(True)
    if not requested or "rollator" in requested:
        build(False)
