"""Generate the Merseda Maybar S 680 in black and burgundy."""
import math
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_reference_vehicles import Vehicle
import build_vehicles as v

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / '.agents/skills/blender-asset-qa/scripts'))
import qa_check

car = Vehicle('Merseda Maybar S 680', (.112, .012, .023))
root = car.root
burgundy = car.paint
burgundy.name = 'Maybar burgundy metallic'
black = v.material('Maybar obsidian black metallic', (.013, .016, .021), .48, .23)
bright = v.material('Maybar polished satin chrome', (.51, .54, .56), .79, .29)
dark = v.material('Maybar satin black trim', (.019, .025, .030), .23, .42)
glass = v.material('Maybar tinted laminated glazing', (.079, .123, .134), .10, .18)
lens = v.material('Maybar clear headlamp reflector', (.68, .75, .79), .35, .22, .10)
running = v.material('Maybar cool running light', (.81, .90, .95), .05, .24, .45)
red = v.material('Maybar burgundy red lamp lens', (.45, .012, .022), .13, .27, .14)
tail_signature = v.material('Maybar ruby light guide', (.77, .022, .041), .14, .25, .48)
indicator_finish = v.material('Maybar smoked amber indicator optic', (.215,.078,.018), .19, .29)
for paint in (burgundy, black):
    shader = next(node for node in paint.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
    shader.inputs['Coat Weight'].default_value = .35
    shader.inputs['Coat Roughness'].default_value = .22
glass_shader = next(node for node in glass.node_tree.nodes if node.type == 'BSDF_PRINCIPLED')
glass_shader.inputs['Alpha'].default_value = .60
glass.surface_render_method = 'DITHERED'
glass.use_backface_culling = True

# Long-wheelbase proportions: 5.47 m body, 1.92 m width, 3.396 m wheelbase.
body_stations = [
    (-2.735,.735,.858,.748,.285), (-2.68,.846,.918,.815,.228),
    (-2.51,.910,.978,.862,.194), (-2.20,.949,1.016,.904,.190),
    (-1.68,.961,1.040,.955,.188), (-1.23,.940,1.051,.961,.187),
    (-.70,.922,1.038,.947,.188), (.10,.920,1.028,.938,.188),
    (.86,.933,1.025,.948,.190), (1.69,.955,1.049,.973,.190),
    (2.18,.939,1.036,.947,.200), (2.54,.887,.989,.897,.229),
    (2.67,.809,.931,.842,.267), (2.735,.737,.874,.784,.328),
]

def section_at(y, stations):
    for left, right in zip(stations, stations[1:]):
        if left[0] <= y <= right[0]:
            f = (y-left[0])/(right[0]-left[0])
            f = f*f*(3-2*f)
            return tuple(a+(b-a)*f for a,b in zip(left[1:],right[1:]))
    raise ValueError(f'No section at {y}')

body_y = sorted(set([row[0] for row in body_stations] + [
    a[0]+(b[0]-a[0])*step/7 for a,b in zip(body_stations,body_stations[1:])
    for step in range(1,7)
]))
rings = []
for y in body_y:
    width, hood, belt, sill = section_at(y, body_stations)
    half = [
        (0,y,hood), (.58*width,y,hood-.012), (.81*width,y,hood-.025),
        (.935*width,y,belt+.008), (.982*width,y,belt-.023),
        (width,y,belt-.108), (.986*width,y,sill+.16),
        (.936*width,y,sill+.035), (.84*width,y,sill),
    ]
    # Round off the corners of the nose while leaving the grille mounting zone flat.
    nose_weight = max(0.0, min(1.0, (-2.32-y)/.415))
    half = [
        (x, y+.026*nose_weight*max(0.0,(x-.44)/.31)**2, z)
        for x,y,z in half
    ]
    rings.append(half + [(-x,y,z) for x,y,z in reversed(half[1:])])
body = v.profile_loft('Maybar continuous two-tone body', rings, burgundy, root, unwrap=True)
body.data.materials.append(black)
body.data.materials.append(dark)
stride = len(rings[0])
for face in body.data.polygons[:-2]:
    column = face.index % stride
    if column < 4 or column >= stride-4:
        face.material_index = 1

for axle in (-1.698,1.698):
    for side in (-1,1):
        cutter = v.cylinder('Temporary arch tool', (side*.877,axle,.365),
                            .408, .66, dark, axis_x=True, vertices=72)
        cut = body.modifiers.new('Round wheel opening', 'BOOLEAN')
        cut.operation = 'DIFFERENCE'
        cut.solver = 'EXACT'
        cut.material_mode = 'TRANSFER'
        cut.object = cutter
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cutter,do_unlink=True)

# Form the passenger compartment in the body without cutting the outer door skins.
cabin_well = v.cube('Temporary cabin well tool',(0,.217,1.10),(1.390,2.104,1.100),
                    dark,.067)
cabin_cut = body.modifiers.new('Passenger footwells and floor','BOOLEAN')
cabin_cut.operation = 'DIFFERENCE'
cabin_cut.solver = 'EXACT'
cabin_cut.material_mode = 'TRANSFER'
cabin_cut.object = cabin_well
bpy.context.view_layer.objects.active = body
bpy.ops.object.modifier_apply(modifier=cabin_cut.name)
bpy.data.objects.remove(cabin_well,do_unlink=True)

# The rear door extends to a fixed quarter light at the end of the roof.
cab_sections = [
    (-1.25,.753,.719,1.046,1.057), (-1.12,.776,.716,1.044,1.126),
    (-.87,.801,.700,1.043,1.302), (-.60,.801,.686,1.040,1.466),
    (-.47,.802,.674,1.039,1.502), (-.06,.806,.675,1.035,1.510),
    (.015,.807,.677,1.034,1.510), (.082,.808,.678,1.033,1.510),
    (.94,.811,.689,1.033,1.499), (1.012,.806,.688,1.033,1.489),
    (1.096,.797,.681,1.034,1.467), (1.25,.780,.664,1.035,1.402), (1.382,.760,.649,1.041,1.323),
    (1.47,.745,.639,1.046,1.257), (1.71,.688,.622,1.052,1.076),
]


def cabin_section(y):
    # Monotone cubic interpolation avoids flattening the slope at every station.
    for index, (left,right) in enumerate(zip(cab_sections,cab_sections[1:])):
        if left[0] <= y <= right[0]:
            h = right[0]-left[0]
            t = (y-left[0])/h
            start = cab_sections[max(0,index-1)]
            end = cab_sections[min(len(cab_sections)-1,index+2)]
            values = []
            for axis in range(1,len(left)):
                a,b = left[axis],right[axis]
                current = (b-a)/h
                before = (a-start[axis])/(left[0]-start[0]) if index else current
                after = (end[axis]-b)/(end[0]-right[0]) if end != right else current
                m0 = 2*before*current/(before+current) if before*current > 0 else 0
                m1 = 2*after*current/(after+current) if after*current > 0 else 0
                values.append((2*t**3-3*t*t+1)*a + (t**3-2*t*t+t)*h*m0
                              + (-2*t**3+3*t*t)*b + (t**3-t*t)*h*m1)
            return tuple(values)
    raise ValueError(f'No cabin section at {y}')


cab_y = sorted(set([row[0] for row in cab_sections] + [
    left[0]+(right[0]-left[0])*step/5 for left,right in zip(cab_sections,cab_sections[1:])
    for step in range(1,5)
]))
cabin = []
for y in cab_y:
    base, crown, belt, top = cabin_section(y)
    span = top-belt
    lower_edge = belt+min(.018,.19*span)
    top_shoulder = top-min(.041,.35*span)
    top_edge = top-min(.016,.14*span)
    cabin.append([
        (-base,y,belt),(-base*.992,y,lower_edge),
        (-crown,y,top_shoulder),(-crown*.935,y,top_edge),(-crown*.67,y,top-.004),
        (0,y,top),(crown*.67,y,top-.004),(crown*.935,y,top_edge),
        (crown,y,top_shoulder),(base*.992,y,lower_edge),(base,y,belt),
    ])
# The windscreen starts before the glass roof and the rear screen descends
# independently of the longer chrome-edged rear door.
shell = v.profile_loft('Maybar curved glazing and roof', cabin, black, root, unwrap=True)
shell.data.materials.append(glass)
for face in shell.data.polygons[:-2]:
    row, col = divmod(face.index,len(cabin[0]))
    y = (cab_y[row]+cab_y[row+1])*.5
    side_glass = col in (1,8) and (-.87 < y < .015 or .082 < y < 1.012 or 1.096 < y < 1.382)
    windscreen = 2 <= col <= 7 and (-1.12 < y < -.60 or 1.25 < y < 1.665)
    if side_glass or windscreen:
        face.material_index = 1
# The roof is a shell above the open cabin. The loft's underside and end
# caps would otherwise form an opaque panel across the seats and displays.
cab_open = bmesh.new()
cab_open.from_mesh(shell.data)
cab_open.faces.ensure_lookup_table()
lower_panels = [face for face in cab_open.faces
                if face.index % len(cabin[0]) == len(cabin[0])-1
                or face.index >= (len(cabin)-1)*len(cabin[0])]
bmesh.ops.delete(cab_open,geom=lower_panels,context='FACES_ONLY')
cab_open.to_mesh(shell.data)
cab_open.free()


def side_trim_point(side, y, z, offset):
    hit, surface, normal, _ = body.ray_cast(Vector((side*1.1,y,z)), Vector((-side,0,0)))
    if not hit:
        raise RuntimeError(f'Door profile misses body at {y}, {z}')
    return surface + normal*offset


for side in (-1,1):
    sill_trim = [(side*(base*.999+.003),y,belt+.009) for y in cab_y[4:-3]
                 for base,_,belt,_ in [cabin_section(y)]]
    v.pipe('Chrome side window lower frame',sill_trim,.005,bright,root)
    crown_trim = [(side*(crown+.004),y,top-min(.041,.35*(top-belt)))
                  for y in cab_y if -.87 <= y <= 1.382
                  for _,crown,belt,top in [cabin_section(y)]]
    v.pipe('Chrome side window upper frame',crown_trim,.004,bright,root)

    # Finish the fixed pane with a swept C-pillar trim return.
    base, crown, belt, top = cabin_section(1.382)
    pane_return = [
        (side*(crown+(base*.992-crown)*t+.003), 1.382, z)
        for t, z in ((0,top-.041),(.25,.75*(top-.041)+.25*(belt+.018)),
                     (.70,.30*(top-.041)+.70*(belt+.018)),(1,belt+.018))
    ]
    v.pipe('Chrome fixed quarter light return',pane_return,.0035,bright,root)

    line = []
    for index in range(97):
        y = -2.52+5.02*index/96
        width, _, belt, _ = section_at(y,body_stations)
        line.append((side*(width*.982+.004),y,belt-.023))
    v.pipe('Fine chrome two-tone dividing line',line,.003,bright,root)
    for start, end in ((-1.228,.041),(.051,1.184)):
        outline = [(start,.920),(start-.006,.624),(start+.055,.340),
                   (start+.112,.305),(end-.117,.305),(end-.046,.342),
                   (end,.610),(end,.930)]
        path = []
        for (y0,z0),(y1,z1) in zip(outline,outline[1:]):
            for index in range(12):
                t = index/12
                path.append(side_trim_point(side,y0+(y1-y0)*t,z0+(z1-z0)*t,.0037))
        path.append(side_trim_point(side,*outline[-1],.0037))
        v.pipe('Maybar door shut line',path,.0023,dark,root)
    for axle in (-1.698,1.698):
        pivot = car.wheel(side,.824,axle,.362,.252)
        for obj in list(pivot.children):
            if obj.name.startswith('Radial spoke'):
                bpy.data.objects.remove(obj,do_unlink=True)
        for index in range(15):
            angle = index*math.tau/15
            spoke = car.box('Maybar satin multispoke alloy',
                            (side*.146,.141*math.sin(angle),.141*math.cos(angle)),
                            (.041,.015,.151),bright,.005,pivot)
            spoke.matrix_parent_inverse = Matrix.Identity(4)
            spoke.rotation_euler.x = -angle
    for y in (-.43,.585):
        width, _, belt, _ = section_at(y,body_stations)
        car.box('Recessed chrome door handle',(side*(width-.012),y,belt-.073),
                (.027,.151,.021),bright,.005)
    width, _, belt, _ = section_at(-.76,body_stations)
    car.box('Exterior mirror stalk',(side*(width+.035),-.80,belt+.114),
            (.146,.083,.045),dark,.015)
    car.box('Rounded exterior mirror cap',(side*(width+.091),-.80,belt+.161),
            (.175,.237,.105),black,.041)
    car.box('Exterior mirror glass',(side*(width+.095),-.682,belt+.160),
            (.128,.009,.071),bright,.008)

# Tall grille with plated vertical blades, lower mesh and individually layered optics.
car.box('Polished grille surround',(0,-2.712,.692),(.880,.082,.449),bright,.038)
car.box('Grille dark recessed face',(0,-2.757,.694),(.819,.021,.395),dark,.034)
for index in range(-10,11):
    x = index*.0375
    height = .346-.048*(abs(index)/10)**4
    blade = car.box('Radiator chrome blade',(x,-2.772,.695),(.010,.020,height),bright,.003)
    blade.rotation_euler.x = -.105
car.box('Lower black intake',(0,-2.703,.359),(1.15,.090,.145),dark,.035)
for z in (.326,.362,.400):
    car.box('Lower intake horizontal grille rib',(0,-2.752,z),(.953,.014,.009),bright,.003)
def rear_surface(x, z):
    hit, point, _, _ = body.ray_cast(Vector((x, 3.2, z)), Vector((0, -1, 0)))
    if not hit:
        raise ValueError(f'Rear trim lies outside body at {x}, {z}')
    return point.y


def front_surface(x, z, surfaces):
    origin = Vector((x,-3.2,z))
    direction = Vector((0,1,0))
    hits = []
    for surface in surfaces:
        inverse = surface.matrix_world.inverted()
        hit, point, _, _ = surface.ray_cast(inverse @ origin, inverse.to_3x3() @ direction)
        if hit:
            hits.append((surface.matrix_world @ point).y)
    return min(hits)


# The lower corner intakes retain the painted section above the bumper.
for side in (-1,1):
    intake_profile = [(.568,.310,.389),(.600,.304,.414),(.664,.313,.429),
                      (.728,.345,.441),(.777,.382,.445),(.794,.411,.435)]
    intake_rows = []
    for x, low, high in intake_profile:
        x *= side
        intake_rows.append([
            (x,front_surface(x,z,(body,))+depth,z)
            for z, depth in ((low,.022),(high,.022),(high,-.004),
                             (high-.008,-.011),(low+.008,-.015),(low,-.004))
        ])
    v.profile_loft('Maybar front corner intake insert', intake_rows, dark, root, unwrap=True)
    grille_path = [
        (side*x,front_surface(side*x,low+.011,(body,))-.015,low+.011)
        for x, low, _ in intake_profile
    ]
    v.pipe('Maybar bright lower intake lip', grille_path, .0045, bright, root)

    # Two horizontal air vanes follow the body and terminate inside the insert.
    for fraction in (.32,.65):
        path = []
        for x, low, high in intake_profile[1:-1]:
            z = low+(high-low)*fraction
            path.append((side*x,front_surface(side*x,z,(body,))-.015,z))
        v.pipe('Maybar front corner intake vane', path, .0032, dark, root)

for side in (-1,1):
    # The lens face narrows at the grille and sweeps into the front wing.
    outline = [(.464,.818,.858),(.500,.793,.879),(.555,.785,.883),
               (.625,.784,.884),(.700,.790,.891),(.766,.801,.901),
               (.824,.817,.911),(.871,.848,.911),(.888,.874,.900)]
    shell_rows = []
    for x, low, high in outline:
        x *= side
        shell_rows.append([
            (x,front_surface(x,z,(body,))+depth,z)
            for z, depth in ((low,.022),(high,.022),(high,-.006),
                             (high-.008,-.014),(low+.008,-.014),(low,-.006))
        ])
    housing = v.profile_loft('Maybar swept headlamp housing', shell_rows, dark, root, unwrap=True)
    bpy.context.view_layer.update()

    # Each projector has its own bezel, curved glass and polished shoulder.
    for name, center, width, height in (
        ('Maybar projector lens', .552, .039, .027),
        ('Maybar dipped beam lens', .663, .044, .024),
    ):
        optic_rows = []
        for scale, depth in ((1.14,.005),(1.14,-.003),(1.0,-.008),(.89,-.010),(.55,-.015)):
            ring = []
            for step in range(24):
                angle = math.tau*step/24
                x = side*(center+width*scale*math.cos(angle))
                z = .835+height*scale*math.sin(angle)
                ring.append((x,front_surface(x,z,(housing,))+depth,z))
            optic_rows.append(ring)
        projector = v.profile_loft(name, optic_rows, lens, root, unwrap=True)
        projector.data.materials.append(bright)
        for face in projector.data.polygons[:-2]:
            if face.index < 24*3:
                face.material_index = 1

    guide_rows = []
    for x, _, high in outline[1:-1]:
        x *= side
        z = high-.015
        y = front_surface(x,z,(housing,))
        guide_rows.append([(x,y+depth,z+vertical) for depth, vertical in
                           ((.006,-.005),(.006,.005),(-.003,.004),(-.004,-.004))])
    v.profile_loft('Maybar swept daytime light guide', guide_rows, running, root, unwrap=True)
    bpy.context.view_layer.update()
    front_indicator = []
    for step in range(13):
        x = side*(.519+.023*step)
        height = .800+.026*(step/12)**2
        front_y = front_surface(x,height,(body,housing))
        half_height = .004 if step in (0,12) else .006
        front_indicator.append([
            (x,front_y+depth,height+half_height*vertical)
            for depth, vertical in ((.018,-1),(.018,1),(-.007,.82),(-.007,-.82))
        ])
    v.profile_loft('Maybar front indicator lens', front_indicator, indicator_finish,
                   root, unwrap=True)
    # The outer lamp wraps around the quarter panel. The inner lamp tapers
    # towards the registration plate and sits on the boot lid.
    def rear_optic(name, stations):
        rings = []
        # The lens, two illuminated strips and its seal share a closed mesh.
        for x, bottom, top in stations:
            rear_y = rear_surface(side*x, (bottom+top)*.5)
            seal = min(.005, (top-bottom)*.16)
            rings.append([
                (side*x, rear_y-.062, bottom), (side*x, rear_y-.062, top),
                (side*x, rear_y+.006, top),
            ] + [
                (side*x, rear_y+.015-.008*(height-.5)**2,
                 bottom+seal+(top-bottom-2*seal)*height)
                for height in (1.0, .86, .70, .62, .43, .35, .14, 0.0)
            ] + [(side*x, rear_y+.006, bottom)])
        optic = v.profile_loft(name, rings, dark, root, unwrap=True)
        optic.data.materials.append(red)
        optic.data.materials.append(tail_signature)
        for face in optic.data.polygons[:-2]:
            column = face.index % len(rings[0])
            if 3 <= column <= 9:
                face.use_smooth = True
                face.material_index = 2 if column in (5, 7) else 1

    outer = [(.679,.758,.869), (.721,.749,.887), (.781,.746,.898),
             (.830,.751,.895), (.873,.773,.878), (.897,.815,.851)]
    inner = [(.329,.810,.824), (.377,.791,.838), (.466,.773,.850),
             (.563,.761,.856), (.663,.758,.866)]
    for label, stations in (('quarter panel', outer), ('boot lid', inner)):
        rear_optic('Maybar sculpted tail lamp '+label, stations)
    indicator_rings = []
    for x, bottom, top in outer[1:-1]:
        rear_y = rear_surface(side*x, (bottom+top)*.5)
        height = bottom+(top-bottom)*.455
        indicator_rings.append([
            (side*x, rear_y+depth, height+z)
            for depth, z in ((.009,-.005),(.009,.005),(.019,.004),(.019,-.004))
        ])
    v.profile_loft('Maybar rear indicator lens', indicator_rings, indicator_finish,
                   root, unwrap=True)

# Formed satin insert and chrome blade follow the bumper around its corners.
valance = []
for step in range(41):
    x = -.81+.0405*step
    corner = (abs(x)/.81)**4
    low, high = .343+.031*corner, .468-.022*corner
    valance.append([
        (x, rear_surface(x, z)+offset, z)
        for z, offset in (
            (low, -.026), (high, -.026), (high, .002),
            (high-.012, .012), (low+.010, .013), (low, .004),
        )
    ])
v.profile_loft('Maybar sculpted rear valance', valance, dark, root, unwrap=True)
v.pipe('Maybar lower bumper chrome trim', [
    (x, rear_surface(x,.357)+.013, .357) for x in (-.384,-.30,-.20,0,.20,.30,.384)
], .004, bright, root)

for side in (-1,1):
    x = side*.535
    y = rear_surface(x, .405)
    # Continuous rounded rim rolls inward to a dark recessed outlet.
    outlet_rings = []
    for width, height, depth in ((.126,.034,-.012),(.136,.039,.008),
                                 (.130,.035,.032),(.111,.025,.030),(.106,.022,.015)):
        ring = []
        for corner in range(4):
            angle = corner*math.pi/2
            center_x = (width-.012)*math.copysign(1,math.cos(angle+math.pi/4))
            center_z = (height-.012)*math.copysign(1,math.sin(angle+math.pi/4))
            for step in range(5):
                theta = angle+step*math.pi/8
                ring.append((x+center_x+.012*math.cos(theta),y+depth,
                             .405+center_z+.012*math.sin(theta)))
        outlet_rings.append(ring)
    outlet = v.profile_loft('Maybar rolled exhaust bezel', outlet_rings, bright, root, unwrap=True)
    outlet.data.materials.append(dark)
    outlet.data.polygons[-1].material_index = 1

    for x in (side*.255, side*.691):
        z = .503
        sensor = v.cylinder('Maybar bumper parking sensor',(x,rear_surface(x,z)+.001,z),
                            .009,.006,burgundy,axis_x=False,vertices=24,root=root)
        sensor.rotation_euler.x = math.pi/2

    x = side*.655
    z = .474
    reflector = car.box('Maybar rear bumper reflector',(x,rear_surface(x,z)+.002,z),
                        (.104,.031,.015),red,.005)
    reflector.rotation_euler.z = -side*.27

# The boot lid seam runs in the split between the outer and inner lamps.
outline = [(-.670,.883),(-.670,.748),(-.630,.665),(-.575,.612),
           (.575,.612),(.630,.665),(.670,.748),(.670,.883)]
seam = []
for (x0,z0),(x1,z1) in zip(outline,outline[1:]):
    for step in range(12):
        t = step/12
        x, z = x0+(x1-x0)*t, z0+(z1-z0)*t
        seam.append((x,rear_surface(x,z)+.001,z))
x, z = outline[-1]
seam.append((x,rear_surface(x,z)+.001,z))
v.pipe('Maybar boot lid shut line', seam, .0023, dark, root)
v.pipe('Maybar boot lid chrome handle strip', [
    (x,rear_surface(x,.802)+.005,.802)
    for x in (-.310,-.255,-.16,0,.16,.255,.310)
], .006, bright, root)
plate_y = rear_surface(0,.700)
car.box('Rear registration plinth',(0,plate_y,.700),(.342,.025,.092),dark,.011)
car.box('Rear neutral registration plate',(0,plate_y+.016,.700),(.304,.008,.065),bright,.007)
car.box('Front neutral registration plate',(0,-2.774,.472),(.305,.017,.066),bright,.007)

# The beige upholstery and dark crash pad read through the tinted windows.
cream = v.material('Maybar warm porcelain upholstery',(.55,.41,.275),0,.57)
for x in (-.385,.385):
    for y in (-.44,.63):
        car.box('Maybar seat mounting pedestal',(x,y+.032,.637),(.291,.328,.175),dark,.018)
        car.box('Maybar lounge seat cushion',(x,y,.726),(.426,.398,.101),cream,.040)
        back = car.box('Sculpted lounge seat back',(x,y+.130,.974),(.438,.186,.383),cream,.066)
        back.rotation_euler.x = -.12
        car.box('Padded head restraint',(x,y+.113,1.222),(.222,.119,.110),cream,.037)
dash_pad = v.material('Maybar matte dashboard leather',(.025,.020,.023),0,.61)
wood = v.material('Maybar satin brown fascia',(.126,.055,.033),0,.36)
ambient = v.material('Maybar soft rose cabin lighting',(.38,.067,.102),.05,.34,.28)
dash_sections = []
for x in (-.731,-.696,-.61,-.44,-.22,0,.22,.44,.61,.696,.731):
    edge = (abs(x)/.731)**4
    top = 1.144-.052*edge
    y = -.854-.092*edge
    dash_sections.append([
        (x,-1.108+.050*edge,.988),
        (x,-1.108+.050*edge,top-.034),
        (x,-1.058+.061*edge,top),
        (x,y-.025,top-.012),
        (x,y,top-.047),
        (x,y-.003,1.017),
        (x,y-.063,.976),
    ])
v.profile_loft('Maybar padded dashboard',dash_sections,dash_pad,root,unwrap=True)

fascia = []
for x in (-.705,-.65,-.54,-.41,-.26,-.12,0,.12,.26,.41,.54,.65,.705):
    y = -.854-.092*(abs(x)/.731)**4
    fascia.append([(x,y+depth,z) for depth,z in
                   ((-.021,1.020),(-.021,1.065),(.005,1.062),(.006,1.024))])
v.profile_loft('Maybar satin fascia inlay',fascia,wood,root,unwrap=True)
v.pipe('Maybar instrument panel ambient strip',
       [(row[3][0],row[3][1]-.001,1.024) for row in fascia],.0024,ambient,root)

for x in (-.122,-.041,.041,.122):
    car.box('Maybar centre vent satin surround',(x,-.857,1.097),(.073,.037,.036),bright,.008)
    car.box('Maybar centre vent throat',(x,-.837,1.097),(.059,.013,.024),dark,.005)
    for z in (1.092,1.101):
        car.box('Maybar centre vent slat',(x,-.828,z),(.050,.009,.0025),bright,.0008)

for side in (-1,1):
    x = side*.653
    y = -.854-.092*(abs(x)/.731)**4
    car.box('Maybar side vent surround',(x,y+.002,1.056),(.072,.033,.066),bright,.009)
    car.box('Maybar side vent throat',(x,y+.018,1.056),(.057,.013,.051),dark,.005)


def cockpit_display(name, center, size, cluster):
    # Draw the original screen graphics into an embedded texture.
    import numpy as np
    res_x, res_z = (384,160) if cluster else (224,288)
    v_grid,u_grid = np.mgrid[0:1:complex(0,res_z),0:1:complex(0,res_x)]
    pixels = np.empty((res_z,res_x,4),dtype=np.float32)
    pixels[:,:,:] = (.016,.031,.052,1)

    def paint(mask,color):
        pixels[mask] = (*color,1)

    if cluster:
        for center_x in (.25,.75):
            dx = (u_grid-center_x)*2.4
            dz = v_grid-.51
            radius = np.hypot(dx,dz)
            angle = np.arctan2(dz,dx)
            arc = (angle > -.65) | (angle < -2.49)
            paint((radius>.322)&(radius<.347)&arc,(.55,.29,.26))
            ticks = np.abs(np.sin(angle*15)) < .23
            paint((radius>.265)&(radius<.306)&arc&ticks,(.63,.69,.76))
        paint((np.abs(u_grid-.5)<.055)&(np.abs(v_grid-.42)<.016),(.28,.62,.86))
        paint((np.abs(u_grid-.5)<.035)&(np.abs(v_grid-.48)<.013),(.62,.72,.84))
    else:
        paint((v_grid>.28)&(v_grid<.89),(.032,.066,.094))
        route = .47+.16*np.sin(7*v_grid)
        paint((np.abs(u_grid-route)<.021)&(v_grid>.31)&(v_grid<.83),(.07,.41,.62))
        for x in (.22,.50,.78):
            paint((np.abs(u_grid-x)<.082)&(np.abs(v_grid-.175)<.046),(.17,.24,.33))
            paint((np.abs(u_grid-x)<.039)&(np.abs(v_grid-.175)<.011),(.43,.64,.78))
        paint((v_grid>.925)&(v_grid<.950)&(u_grid>.07)&(u_grid<.49),(.35,.52,.67))

    image = bpy.data.images.new(name+' graphics',width=res_x,height=res_z,alpha=False)
    image.pixels.foreach_set(pixels.reshape(-1))
    image.pack()
    finish = v.material(name+' display glass',(.016,.031,.052),.1,.38)
    nodes = finish.node_tree.nodes
    shader = next(node for node in nodes if node.type == 'BSDF_PRINCIPLED')
    texture = nodes.new('ShaderNodeTexImage')
    texture.image = image
    finish.node_tree.links.new(texture.outputs['Color'],shader.inputs['Base Color'])
    finish.node_tree.links.new(texture.outputs['Color'],shader.inputs['Emission Color'])
    shader.inputs['Emission Strength'].default_value = .65

    width, thickness, height = size
    panel = car.box(name,center,size,dark,.009)
    panel.data.materials.append(finish)
    uv = panel.data.uv_layers.active
    for polygon in panel.data.polygons:
        if polygon.normal.y > .99:
            polygon.material_index = 1
            for index in polygon.loop_indices:
                co = panel.data.vertices[panel.data.loops[index].vertex_index].co
                uv.uv[index].vector = (.5-co.x/width,.5+co.z/height)
    return panel


car.box('Maybar instrument cluster pedestal',(.358,-.922,1.139),(.238,.096,.062),dark,.011)
cockpit_display('Maybar digital instrument cluster',(.358,-.902,1.203),(.271,.026,.094),True)
car.box('Maybar front console display support',(0,-.799,.978),(.224,.148,.156),dark,.025)
screen = cockpit_display('Maybar portrait centre display',(0,-.723,1.000),(.202,.022,.223),False)
screen.rotation_euler.x = .33
car.box('Maybar rear console support',(0,.608,.777),(.154,.358,.511),dark,.025)
car.box('Rear lounge centre console',(0,.608,1.065),(.182,.382,.121),dark,.028)
steering_center = Vector((.358,-.763,1.164))
v.pipe('Steering wheel rim',[
    steering_center+Vector((.164*math.cos(t),-.053*math.sin(t),.155*math.sin(t)))
    for t in (math.tau*i/48 for i in range(48))
],.015,dark,root,closed=True)
car.box('Steering wheel central hub',steering_center,(.111,.044,.094),dark,.022)
for side in (-1,1):
    car.box('Steering wheel lower spoke',(steering_center.x+side*.087,steering_center.y,steering_center.z),
            (.132,.032,.035),bright,.010)

bpy.ops.object.select_all(action='DESELECT')
for obj in root.children_recursive:
    if obj.type=='CURVE':
        bpy.context.view_layer.objects.active=obj
        obj.select_set(True)
        bpy.ops.object.convert(target='MESH')
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(64),island_margin=.01)
        bpy.ops.object.mode_set(mode='OBJECT')
        obj.select_set(False)
for obj in root.children_recursive:
    if obj.type!='MESH':
        continue
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00002)
    bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=.00001)
    bmesh.ops.triangulate(bm,faces=[face for face in bm.faces if len(face.verts)>4 or obj == body])
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(obj.data)
    bm.free()
# The boolean wheel arches introduce faces after the loft's initial UV unwrap.
for uv_layer in list(body.data.uv_layers):
    body.data.uv_layers.remove(uv_layer)
bpy.ops.object.select_all(action='DESELECT')
bpy.context.view_layer.objects.active = body
body.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(64), island_margin=.01)
bpy.ops.object.mode_set(mode='OBJECT')
body.select_set(False)
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'source_blender/merseda_maybar.blend'))
report = qa_check.run(objects=[obj.name for obj in root.children_recursive if obj.type=='MESH'], profile='game')
print('MAYBAR_QA', len(report['errors']), len(report['warnings']), report['errors'], flush=True)
if not report['errors']:
    v.export_vehicle(root,'merseda_maybar.glb')
