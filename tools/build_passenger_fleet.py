"""Build the four passenger cars and the Sjöstad city bus from longitudinal profiles."""
import math
import sys
from pathlib import Path
import bmesh
import bpy
from mathutils import Vector
sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_track_coupe import tube
from build_vehicles import (clear_scene, cube, cylinder, material, mesh_from_rings,
    export_vehicle, profile_loft, text_obj, SOURCE_DIR, DARK, RUBBER, METAL, HEADLAMP, RED_LAMP, BLACK, PAINT_RED)

def fastback_quarters(root, body, paint):
    """Sweep a rolled return above the rear tire, fading into the existing flanks."""
    # Keep workshop paint off the cylindrical returns. Reuse the existing
    # matte charcoal interior slot so the shell still draws in two passes.
    lining = body.data.materials.find("Saav charcoal carpet")
    assert lining >= 0
    for face in body.data.polygons:
        if face.material_index != 0 or abs(face.normal.x) > .01:
            continue
        coords = [body.data.vertices[i].co for i in face.vertices]
        if all(abs(math.hypot(abs(v.y)-1.23, v.z-.32)-.365) < .001 for v in coords):
            face.material_index = lining
    bpy.context.view_layer.update()
    for side in (-1, 1):
        sections = []
        for i in range(-16, 17):
            t = i/16
            y = 1.23 + .393*t
            bottom = .58 - .085*t*t - .28*t**6
            top = .699 - .046*t*t
            # The fuel cap and side strip sit above this seam.
            hit, seam, _, _ = body.ray_cast((1.1*side, y, top), (-side, 0, 0))
            assert hit
            shoulder = abs(seam.x)
            crown = .843 - .014*t*t - .082*t**8
            profile = [(crown-.023, bottom+.006), (crown-.011, bottom),
                       (crown-.003, bottom+.003), (crown, bottom+.012)]
            for step in range(1, 6):
                f = step/5
                x = crown + (shoulder-.003-crown)*(f*f*(3-2*f))
                z = bottom+.012 + (top-bottom-.012)*f
                profile.append((x, z))
            profile.extend([(x-.009,z) for x,z in reversed(profile[4::2])])
            profile.append((crown-.023, bottom+.016))
            sections.append([(side*x,y,z) for x,z in profile])
        profile_loft("Fastback rolled rear wing", sections, paint, root, unwrap=True)


    # Close the sightline across each axle, inside the steering envelope.
    for axle in (-1.23, 1.23):
        arch = [(-.374, .208)]
        for i in range(17):
            angle = math.pi*i/16
            arch.append((-.374*math.cos(angle), .32+.374*math.sin(angle)))
        arch.append((.374, .208))
        rings = [[(x, axle+y, z) for y, z in arch] for x in (-.29, .29)]
        profile_loft("Fastback inner arch", rings, RUBBER, root, unwrap=True)


def simplify_door_edge(points):
    """Keep the projected curve within half a millimetre of the sampled edge."""
    start, end = points[0], points[-1]
    distance, split = max((((point - start).cross(end - start)).length / (end - start).length, i)
                          for i, point in enumerate(points))
    if distance <= .0005:
        return [start]
    return simplify_door_edge(points[:split+1]) + simplify_door_edge(points[split:])


def flat_lettering_uv(glyph):
    """Project flat font geometry in its own letter plane."""
    bounds = [(min(v.co[axis] for v in glyph.data.vertices),
               max(v.co[axis] for v in glyph.data.vertices)) for axis in (0, 1)]
    uv = glyph.data.uv_layers.active or glyph.data.uv_layers.new(name="Lettering UV")
    for loop in glyph.data.loops:
        point = glyph.data.vertices[loop.vertex_index].co
        uv.data[loop.index].uv = tuple(.01 + .98 * (point[axis] - low) / (high - low)
                                      for axis, (low, high) in enumerate(bounds))


def add_sport_instrument_cluster(root, belt, white):
    vinyl = material("BWM instrument binnacle vinyl", (.051, .056, .061), 0, .66)
    dial_finish = material("BWM matt dial faces", (.018, .021, .023), 0, .77)
    needle_finish = material("BWM vermilion needles", (.53, .028, .009), .04, .40)
    cube("BWM instrument binnacle", (-.397, -.510, belt+.084), (.397,.096,.169),
         vinyl, .032, root)
    cube("BWM instrument hood", (-.397, -.477, belt+.169), (.382,.127,.026),
         vinyl, .010, root)

    marks, faces = [], []
    for name, x, radius, pointer_angle in (
        ("Fuel gauge", -.553, .028, 84),
        ("Speedometer", -.467, .051, 201),
        ("Tachometer", -.335, .051, 183),
        ("Oil temperature gauge", -.247, .028, 124),
    ):
        z = belt + .084
        bezel = cylinder("BWM " + name + " bezel", (x,-.471,z),
                         radius+.005,.022,DARK,False,32,root)
        face = cylinder("BWM " + name + " face", (x,-.460,z),
                        radius,.016,dial_finish,False,32,root)
        for part in (bezel, face):
            part.rotation_euler.x = math.pi/2
        count = 17 if radius > .04 else 7
        for index in range(count):
            angle = math.radians(218 - 256 * index / (count-1))
            outer = radius * .85
            inner = radius * (.67 if index % 4 == 0 else .76)
            half_width = .00135 if index % 4 == 0 else .0007
            center = len(marks)
            for distance, width in ((inner,-half_width), (outer,-half_width),
                                    (outer,half_width), (inner,half_width)):
                marks.append((x + distance*math.cos(angle) - width*math.sin(angle), -.4505,
                              z + distance*math.sin(angle) + width*math.cos(angle)))
            faces.append(tuple(range(center+3, center-1, -1)))
        angle = math.radians(pointer_angle)
        tip = Vector((x + radius*.64*math.cos(angle), -.447,
                      z + radius*.64*math.sin(angle)))
        end = Vector((x,-.449,z))
        direction = tip-end
        needle = cube("BWM " + name + " needle", (tip+end)*.5,
                      (.003,.005,direction.length), needle_finish, .0011, root)
        needle.rotation_euler = direction.to_track_quat("Z", "Y").to_euler()
        hub = cylinder("BWM needle hub", (x,-.450,z), .0055,.006,DARK,False,16,root)
        hub.rotation_euler.x = math.pi/2
    mesh = bpy.data.meshes.new("BWM dial graduations")
    mesh.from_pydata(marks, [], faces)
    mesh.materials.append(white)
    graduations = bpy.data.objects.new("BWM dial graduations", mesh)
    bpy.context.collection.objects.link(graduations)
    graduations.parent = root


def grooved_road_tire(side, x, y, radius, root, shoulder_tread=False):
    # Section through the bead, rounded shoulders and three tread grooves.
    profile = [
        (-.105,.68),(-.105,.84),(-.099,.93),(-.085,.981),(-.069,1.0),
        (-.052,1.0),(-.049,.969),(-.035,.969),(-.032,1.0),
        (-.010,1.0),(-.007,.969),(.007,.969),(.010,1.0),
        (.032,1.0),(.035,.969),(.049,.969),(.052,1.0),
        (.069,1.0),(.085,.981),(.099,.93),(.105,.84),(.105,.68),
    ]
    segments = 96 if shoulder_tread else 64
    points = []
    for offset, scale in profile:
        shoulder_weight = max(0.0, 1.0 - abs(abs(offset) - .069) / .025)
        for step in range(segments):
            angle = math.tau * step / segments
            ring_radius = radius * scale
            if shoulder_tread:
                # Stagger the channels on opposite shoulders around the tire.
                phase = (step + (2 if offset > 0 else 0)) % 4
                if phase == 0:
                    ring_radius -= .009 * shoulder_weight
                angle += .35 * offset * shoulder_weight
            points.append((side * offset, ring_radius * math.cos(angle), ring_radius * math.sin(angle)))
    faces = []
    for ring in range(len(profile)):
        start = ring*segments
        following = ((ring+1) % len(profile))*segments
        for step in range(segments):
            neighbor = (step+1) % segments
            face = (start+step,start+neighbor,following+neighbor,following+step)
            faces.append(face if side > 0 else face[::-1])
    mesh = bpy.data.meshes.new("Grooved road tire")
    mesh.from_pydata(points,[],faces)
    mesh.materials.append(RUBBER)
    mesh.update()
    for face in mesh.polygons:
        face.use_smooth = True
    tire = bpy.data.objects.new("Däck",mesh)
    bpy.context.collection.objects.link(tire)
    tire.parent = root
    tire.location = (side*x,y,radius)


def build(key, length, width, axles, color, belt, cabin):
    clear_scene()
    root=bpy.data.objects.new(key,None)
    bpy.context.collection.objects.link(root)
    paint=material(key+" enamel",color,.42,.26)
    glass=material("Smoked blue glazing",(.035,.062,.077),.47,.15)
    cabin_materials=[paint,glass]
    if key=="sport_sedan":
        windscreens=material("Laminated blue-green safety glass",(.065,.125,.135),.08,.13)
        shade=material("Blue-green upper sun strip",(.025,.063,.078),.07,.16)
        for finish,alpha in [(windscreens,.58),(shade,.72)]:
            shader=next(node for node in finish.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
            shader.inputs["Alpha"].default_value=alpha
        cabin_materials.extend([windscreens,shade])
    if key == "electric_sedan":
        teslo_windscreens = material("Teslo blue-grey safety glass",(.061,.102,.121),.24,.15)
        cabin_materials.append(teslo_windscreens)
    white=material("Ivory",(.88,.86,.75),.13,.3)
    amber=material("Indicator",(.95,.29,.012),.15,.27)
    if key == "classic_fastback":
        reverse_glass = material("Reverse lamp Saav glass",(.73,.77,.74),.14,.24)
    def box(name,x,y,z,w,d,h,mat,bev=.018):
        if key in ("classic_estate", "classic_fastback", "electric_sedan"):
            bev = min(bev, .36*min(w,d,h))
        return cube(name,(x,y,z),(w,d,h),mat,bev,root)
    def bar(name,a,b,thick,mat):
        v=Vector(b)-Vector(a)
        part=box(name,*((Vector(a)+Vector(b))*.5),thick,thick,v.length,mat,.008)
        part.rotation_euler=v.to_track_quat('Z','Y').to_euler()
    bus=key=="city_bus"
    end=length/2
    wheel=.46 if bus else .32
    shape=[(-1,.88,.8),(-.93,.97,.92),(-.63,1,1),(-.28,.98,1.03),(.22,.99,1.02),(.65,1,1),(.94,.97,.98),(1,.91,.92)]
    if key == "classic_fastback":
        # Carry the backlight slope down to the number plate between the rear wings.
        shape = [(-1,.70,.77),(-.91,.90,.85),(-.67,1,.96),(-.29,.98,1.05),
                 (.25,.98,1.06),(.50,1,1.02),(.68,1,.99),(.756,.986,.94),
                 (.81,.972,.923),(.89,.944,.835),(.954,.904,.765),(1,.837,.707)]
    if bus: shape=[(-1,.94,.99),(-.97,1,1),(.97,1,1),(1,.96,.99)]
    body_rings = [(u*end,w*width,.20,belt*h-.04,belt*h) for u,w,h in shape]
    body_section = None
    if key == "sport_sedan":
        # Stamp the squared wheel shoulders into the skin before cutting the apertures.
        stations = sorted(y for axle in axles for y in
                          (axle-.67,axle-.51,axle-.40,axle,axle+.40,axle+.51,axle+.67))
        expanded = [body_rings[0]]
        for start, finish in zip(body_rings,body_rings[1:]):
            for y in stations:
                if start[0] < y < finish[0] and min(y-start[0],finish[0]-y) > .018:
                    t = (y-start[0])/(finish[0]-start[0])
                    expanded.append(tuple(a+(b-a)*t for a,b in zip(start,finish)))
            expanded.append(finish)
        body_rings = expanded

        def sport_body_section(y, half_width, bottom, shoulder, crown):
            distance = min(abs(y-axle) for axle in axles)
            blend = max(0.0,min(1.0,(.67-distance)/.27))
            flare = .079*blend*blend*(3-2*blend)
            side = [
                (.88*half_width+.60*flare,bottom),
                (half_width+.90*flare,bottom+.12),
                (half_width+flare,shoulder-.16),
                (.968*half_width+.86*flare,shoulder-.050),
                (.93*half_width+.09*flare,shoulder),
                (.72*half_width,crown),
            ]
            return ([(-x,y,z) for x,z in side]+[(0,y,crown+.035)] +
                    [(x,y,z) for x,z in reversed(side)])

        body_section = sport_body_section
    elif key == "classic_fastback":
        def rear_wing_section(y, half_width, bottom, shoulder, crown):
            # Blend a rolled shoulder over the wheel into a raised lamp plinth.
            t = max(0.0, min(1.0, (y-1.42)/.55))
            roll = t*t*(3-2*t)
            crest = crown + .113*roll
            flank = [(.88*half_width,bottom), (half_width,bottom+.12),
                     (half_width,crest-.20), ((.93+.025*roll)*half_width,crest-.040),
                     ((.72+.073*roll)*half_width,crest)]
            return ([(-x,y,z) for x,z in flank] + [(0,y,crown+.035)] +
                    [(x,y,z) for x,z in reversed(flank)])

        body_section = rear_wing_section
    body = mesh_from_rings("Painted bodyshell",body_rings,paint,root,.035,section=body_section)
    for y in axles:
        bpy.ops.mesh.primitive_cylinder_add(vertices=48,radius=wheel+.045,depth=width*2.5,location=(0,y,wheel),rotation=(0,math.pi/2,0))
        cutter=bpy.context.object
        mod=body.modifiers.new("Wheel opening","BOOLEAN");mod.object=cutter;mod.operation="DIFFERENCE"
        bpy.context.view_layer.objects.active=body
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.data.objects.remove(cutter,do_unlink=True)
        for side in [-1,1]:
            if key in ("classic_estate", "classic_fastback", "electric_sedan"):
                grooved_road_tire(side, width-.12, y, wheel, root, shoulder_tread=key == "classic_estate")
            else:
                cylinder("Däck",(side*(width-.12),y,wheel),wheel,.21,RUBBER,True,48,root)
            if key == "electric_sedan":
                # A fixed liner covers the cavity above the tire and returns toward the floor.
                liner = []
                for step in range(65):
                    angle = -.33 + (math.pi+.66)*step/64
                    liner.append([
                        (side*x, y+radius*math.cos(angle), wheel+radius*math.sin(angle))
                        for x,radius in [(.639,.170),(.637,.346),(.668,.355),
                                         (.840,.358),(.917,.357),(.939,.363)]
                    ])
                profile_loft("Teslo fixed wheelhouse liner",liner,RUBBER,root)
                rim_x = width - .013
                rim_radius = .232
                lip_sections = [
                    (-.035,.226),(-.011,.226),(-.002,.234),(.007,.234),
                    (.012,.228),(.009,.218),(-.011,.215),(-.035,.215),
                ]
                profile_loft("Alloy wheel rolled rim", [
                    [(side*(rim_x+offset),y+radius*math.cos(angle),
                      wheel+radius*math.sin(angle))
                     for angle in (math.tau*k/64 for k in range(64))]
                    for offset,radius in lip_sections + lip_sections[:1]
                ],METAL,root,close_ends=False)
                cylinder("Brake disc",(side*(rim_x-.048),y,wheel),
                         .171,.016,DARK,True,48,root)
                caliper_finish = material("Teslo brake caliper red",(.47,.032,.025),.17,.34)
                caliper = box("Red brake caliper",side*(rim_x-.039),y+.148,wheel+.049,
                              .030,.055,.075,caliper_finish,.012)
                caliper.rotation_euler.x = -.35
                for spoke in range(5):
                    base = math.tau*spoke/5
                    sections = []
                    for radius, sweep, half_width, offset in [
                        (.051,0,.026,.007),(.096,.09,.024,.012),
                        (.161,.21,.019,.009),(rim_radius-.009,.30,.016,-.008),
                    ]:
                        angle = base+sweep
                        sections.append([
                            (side*(rim_x+offset+depth),
                             y+radius*math.cos(angle)-tangent*math.sin(angle),
                             wheel+radius*math.sin(angle)+tangent*math.cos(angle))
                            for depth,tangent in [(-.016,-half_width),(0,-half_width),
                                                  (0,half_width),(-.016,half_width)]
                        ])
                    profile_loft("Alloy wheel swept spoke",sections,METAL,root)
                cylinder("Wheel hub",(side*(rim_x+.007),y,wheel),.059,.024,DARK,True,40,root)
                cylinder("Center cap",(side*(rim_x+.022),y,wheel),.025,.008,METAL,True,32,root)
                bolts = []
                for bolt in range(5):
                    angle = math.tau*bolt/5
                    bolts.append(cylinder("Wheel bolt",(side*(rim_x+.023),y+.043*math.cos(angle),
                                          wheel+.043*math.sin(angle)),.0055,.008,METAL,True,6,root,
                                          bevel_segments=1))
                # All five fasteners rotate about the same hub.
                with bpy.context.temp_override(active_object=bolts[0], selected_editable_objects=bolts):
                    bpy.ops.object.join()
                cylinder("Tire valve",(side*(rim_x+.012),y+.2116,wheel),
                         .005,.024,RUBBER,True,16,root)
                continue
            for name,x,r,d,mat in [("Alloy wheel",width-.012,wheel*.74,.04,DARK if key=="classic_fastback" else METAL),("Wheel hub",width+.012,wheel*.43,.036,DARK)]:
                cylinder(name,(side*x,y,wheel),r,d,mat,True,48,root)
            if key=="sport_sedan":
                cylinder("Anthracite wheel barrel",(side*(width+.019),y,wheel),.208,.029,DARK,True,48,root)
                vertices,faces=[],[]
                # Split spokes share one solid stem. Opposing branches stay inside their sector.
                spoke_outline = [
                    (.059,-.112),(.120,-.075),(.211,-.157),(.213,-.094),
                    (.153,0),(.213,.094),(.211,.157),(.120,.075),(.059,.112),
                ]
                count = len(spoke_outline)
                for index in range(16):
                    base=math.tau*index/16
                    first=len(vertices)
                    for depth in (0,.010):
                        for radius,offset in spoke_outline:
                            angle=base+offset
                            dish=.052-.10*(radius-.06)
                            vertices.append((side*(width+dish+depth),
                                             y+radius*math.sin(angle),wheel+radius*math.cos(angle)))
                    faces.extend([tuple(first+k for k in reversed(range(count))),
                                  tuple(first+count+k for k in range(count))])
                    for edge in range(count):
                        next_edge=(edge+1)%count
                        faces.append((first+edge,first+next_edge,first+count+next_edge,first+count+edge))
                mesh=bpy.data.meshes.new("Split spoke lattice")
                mesh.from_pydata(vertices,[],faces)
                mesh.materials.append(METAL)
                lattice=bpy.data.objects.new("Alloy wheel cross spokes",mesh)
                bpy.context.collection.objects.link(lattice)
                lattice.parent=root
                if side>0:
                    mesh.flip_normals()
                bpy.context.view_layer.objects.active=lattice
                bevel=lattice.modifiers.new("Spoke edge bevel","BEVEL")
                bevel.width,bevel.segments=.0014,2
                bpy.ops.object.modifier_apply(modifier=bevel.name)
                rim_x=side*(width+.035)
                bpy.ops.mesh.primitive_torus_add(major_segments=64,minor_segments=8,
                    location=(rim_x,y,wheel),rotation=(0,math.pi/2,0),
                    major_radius=.214,minor_radius=.009)
                lip=bpy.context.object
                lip.name="Alloy wheel E33 rolled rim"
                lip.data.materials.append(METAL)
                for face in lip.data.polygons:
                    face.use_smooth=True
                lip.parent=root
                cylinder("Center cap",(side*(width+.055),y,wheel),.068,.022,METAL,True,32,root)
                for i in range(5):
                    angle=math.tau*i/5
                    cylinder("Wheel bolt",(side*(width+.07),y+.046*math.sin(angle),wheel+.046*math.cos(angle)),.011,.012,DARK,True,6,root)
                continue
            if key == "classic_fastback":
                wheel_x = side*(width+.038)
                dish = cylinder("Pressed steel wheel", (wheel_x,y,wheel), .211,
                                .022,METAL,True,64,root)
                for slot in range(8):
                    angle = math.tau*slot/8
                    bpy.ops.mesh.primitive_cylinder_add(vertices=20,radius=.020,depth=.055,
                        location=(wheel_x,y+.166*math.cos(angle),wheel+.166*math.sin(angle)),
                        rotation=(0,math.pi/2,0))
                    punch = bpy.context.object
                    opening = dish.modifiers.new("Ventilation opening","BOOLEAN")
                    opening.object = punch
                    opening.operation = "DIFFERENCE"
                    bpy.context.view_layer.objects.active = dish
                    bpy.ops.object.modifier_apply(modifier=opening.name)
                    bpy.data.objects.remove(punch,do_unlink=True)
                # Resolve the pierced planar caps before export.
                cap_mesh = bmesh.new()
                cap_mesh.from_mesh(dish.data)
                bmesh.ops.triangulate(cap_mesh, faces=[f for f in cap_mesh.faces if len(f.verts)>4])
                cap_mesh.to_mesh(dish.data)
                cap_mesh.free()
                bpy.ops.mesh.primitive_torus_add(major_segments=48,minor_segments=12,
                    location=(side*(width+.021),y,wheel),rotation=(0,math.pi/2,0),
                    major_radius=.222,minor_radius=.011)
                lip = bpy.context.object
                lip.name = "Alloy wheel rolled edge"
                lip.data.materials.append(METAL)
                for face in lip.data.polygons:
                    face.use_smooth = True
                lip.parent = root
                cylinder("Wheel hub cap",(side*(width+.063),y,wheel),.079,.044,
                         METAL,True,48,root)
                continue
            count=8
            for i in range(count):
                angle=math.tau*i/count
                spoke=box("Alloy wheel spoke",side*(width+.04),y+.13*math.sin(angle),wheel+.13*math.cos(angle),.02,.033,.18,METAL,.006)
                spoke.rotation_euler.x=-angle+.21
    # Roof contours and matching individual side panes on each side.
    verts=[]; faces=[]; mats=[]
    def quad(points,mat):
        n=len(verts);verts.extend(points);faces.append(tuple(reversed(range(n,n+4))));mats.append(mat)
    sections=[]
    for y,top,wt in cabin:
        sections.append([(-width*.91,y,belt-.025),(-width*wt,y,top-.035),
                         (width*wt,y,top-.035),(width*.91,y,belt-.025)])
    def crowned_edge(section):
        left,right=Vector(section[1]),Vector(section[2])
        crown=.037*min(1.0,max(0.0,(left.z-belt)/.4))
        points=[]
        for j in range(11):
            t=j/10
            point=left.lerp(right,t)
            point.z+=4*t*(1-t)*crown
            if key == "electric_sedan" and section is sections[-1]:
                # Keep the lower edge above the boot skin across the full width.
                hit,surface,_,_ = body.ray_cast((point.x,point.y,1.2),(0,0,-1))
                if hit:
                    point.z = max(point.z,surface.z+.009)
            points.append(point)
        return points
    if key == "classic_fastback":
        cabin_materials.append(RUBBER)
        window_molding = material("Satin aluminum window molding", (.24,.26,.26), .34,.56)
        cabin_materials.append(window_molding)

    def saav_windscreen(u, t):
        lower, upper = sections[:2]
        foot = Vector(lower[1]).lerp(Vector(lower[2]),u)
        head = Vector(upper[1]).lerp(Vector(upper[2]),u)
        point = foot.lerp(head,t)
        bow = 4*u*(1-u)
        point.y -= bow*(.065-.042*t)
        point.z += bow*.015*t
        return point

    if key == "classic_fastback":
        # Two side windows separated by one slim B-pillar.
        # Align the B-pillar over the door seam and leave a painted C-pillar.
        side_stations = [
            (-.88,.18,.18),(-.83,.15,.15),(-.80,.074,.21),
            (-.76,.062,.36),(-.71,.057,.52),(-.63,.054,.70),
            (-.54,.053,.85),(-.49,.053,.909),(-.42,.053,.935),
            (-.34,.053,.943),(-.23,.053,.946),(-.09,.053,.947),(.06,.053,.948),(.17,.053,.947),
            (.28,.053,.945),(.38,.053,.943),(.48,.054,.941),(.517,.056,.934),
            (.559,.060,.925),(.60,.065,.917),(.69,.069,.910),
            (.83,.076,.892),(.96,.091,.849),(1.04,.111,.797),
            (1.09,.135,.741),(1.14,.176,.657),(1.18,.236,.552),
            (1.205,.320,.453),(1.22,.422,.422),
            (1.37,.422,.422),(1.49,.422,.422),(1.57,.422,.422),
        ]

    def fastback_header(y, side):
        # Both glass headers stay fixed. Bow the rail inwards near the apex.
        t = (y-roof_front)/(roof_rear-roof_front)
        half = width * (cabin[1][2]*(1-t) + cabin[-2][2]*t - .19*t*(1-t))
        z = crown_front*(1-t) + crown_rear*t + .78*t*(1-t) - .015*(1-t)
        return Vector((side*half,y,z))

    def saav_side(side, index, roof_index):
        rows = []
        for y, low, high in side_stations:
            interval = next(i for i in range(len(cabin)-1) if cabin[i+1][0] >= y)
            fraction = (y-cabin[interval][0])/(cabin[interval+1][0]-cabin[interval][0])
            first, last = sections[interval:interval+2]
            bottom = Vector(first[index]).lerp(Vector(last[index]),fraction)
            top = Vector(first[roof_index]).lerp(Vector(last[roof_index]),fraction)
            if roof_front <= y <= roof_rear:
                top = fastback_header(y, side)
            if high == low:
                high += .002
            border = min(.030,(high-low)*.24)
            row = []
            for t in (0,low,low+border*.33,low+border*.67,low+border,
                      high-border,high-border*.67,high-border*.33,high,1):
                point = bottom.lerp(top,t)
                # Keep the contour flush with the windshield and the hatch.
                width_factor = min(1.0, (y+.88)/.26, (1.57-y)/.32)
                point.x += side*.013*width_factor*4*t*(1-t)
                row.append(len(verts))
                verts.append(point)
            rows.append(row)
        finishes = (paint,RUBBER,window_molding,RUBBER,glass,
                    RUBBER,window_molding,RUBBER,paint)
        for i, (a,b) in enumerate(zip(rows,rows[1:])):
            y = side_stations[i][0]
            pillar = y == .517
            for band, finish in enumerate(finishes):
                if pillar or not -.83 <= y < 1.22:
                    finish = RUBBER if pillar and 0 < band < 8 else paint
                corners = (a[band],b[band],b[band+1],a[band+1])
                smooth_cabin_faces.add(len(faces))
                faces.append(corners[::-1] if side < 0 else corners)
                mats.append(finish)

    smooth_cabin_faces = set()
    if key == "classic_fastback":
        # Match the windshield crown at the front and taper into the flat tailgate seal.
        roof_columns = [0,.013,*[i/16 for i in range(1,16)],.987,1]
        roof_front, roof_rear = cabin[1][0], cabin[-2][0]
        crown_front = sections[1][1][2]+.015
        crown_rear = sections[-2][1][2]
        previous_row = []
        for y, _, _ in side_stations:
            if not roof_front <= y <= roof_rear:
                continue
            left = fastback_header(y, -1)
            right = fastback_header(y, 1)
            position = (y-roof_front)/(roof_rear-roof_front)
            crown_height = (crown_front*(1-position) + crown_rear*position
                            + .88*position*(1-position))
            crown = crown_height-left.z
            row = []
            for u in roof_columns:
                point = left.lerp(right,u)
                bow = 4*u*(1-u)
                point.z += bow*crown
                if y < cabin[2][0]:
                    t = (y-roof_front)/(cabin[2][0]-roof_front)
                    point.y -= .023*bow*(1-t)**2
                row.append(len(verts))
                verts.append(point)
            for col in range(len(previous_row)-1):
                smooth_cabin_faces.add(len(faces))
                faces.append((previous_row[col+1],row[col+1],row[col],previous_row[col]))
                mats.append(paint)
            previous_row = row
    if key == "electric_sedan":
        # Blend the side profile between the glass headers with a cubic roof spine.
        front, rear = sections[1], sections[-2]
        start, roof_end = front[1][1], rear[1][1]
        span = roof_end-start
        stations = [start, -.53, -.43, -.33, -.23, -.13, -.03, .065, .155,
                    .26, .37, .48, .59, .70, .81, .92, 1.03, 1.11, 1.14, 1.24, 1.34, 1.42, roof_end]
        def roof_station(y):
            t = (y-start)/span
            z = (1-t)**3*front[1][2] + 3*t*(1-t)**2*1.561 + 3*t*t*(1-t)*1.391 + t**3*rear[1][2]
            x = width*(.75+.03*t-.045*4*t*(1-t))
            return [(-width*.91,y,belt-.025),(-x,y,z),(x,y,z),(width*.91,y,belt-.025)]
        apex = [tuple(Vector(a).lerp(Vector(b),.21)) for a,b in zip(sections[0],front)]
        sections = [sections[0],apex,*(roof_station(y) for y in stations),sections[-1]]
        cabin_materials.extend([DARK,METAL])

        def panel_strip(rows, finishes, reverse=False):
            previous = []
            for row, points in enumerate(rows):
                current = list(range(len(verts),len(verts)+len(points)))
                verts.extend(points)
                if previous:
                    for col, finish in enumerate(finishes[row-1]):
                        corners = (previous[col],current[col],current[col+1],previous[col+1])
                        smooth_cabin_faces.add(len(faces))
                        faces.append(corners[::-1] if reverse else corners)
                        mats.append(finish)
                previous = current

        panel_strip([crowned_edge(section) for section in sections],
                    [[teslo_windscreens if i in (0,1,len(sections)-2) else paint]*10
                     for i in range(len(sections)-1)], True)
        for bottom,top in [(0,1),(3,2)]:
            rows, finishes = [], []
            for i, section in enumerate(sections):
                foot, head = Vector(section[bottom]), Vector(section[top])
                y = section[bottom][1]
                # Raise the sill into the painted rear pillar. Keep both trim bands
                # on the glazing surface, including where the aperture narrows.
                rise = max(0,y-.45)
                height = head.z-foot.z
                low = min(.38*height,.024+.052*rise**2+.026*max(0,(y-1.42)/.05))
                high = max(low+.032,height-.046-.077*rise**2)
                if i in (0,len(sections)-1):
                    levels = [height*k/5 for k in range(6)]
                else:
                    levels = [0,low,low+.014,high-.014,high,height]
                rows.append([foot.lerp(head,z/height) for z in levels])
                if i:
                    pane = DARK if .065 < y <= .155 or 1.11 < y <= 1.14 else glass
                    finishes.append([paint,METAL,pane,METAL,paint] if 1<i<len(sections)-1 else [paint]*5)
            panel_strip(rows, finishes, bottom==0)

    for i,(a,b) in enumerate(zip(sections,sections[1:])):
        for j in range(3):
            if key == "classic_fastback":
                if j != 1:
                    continue
                if i == 0:
                    columns = roof_columns
                    rows = [0,.028,.2,.4,.6,.8,.972,1]
                    for col, (u,v) in enumerate(zip(columns,columns[1:])):
                        for row, (t,q) in enumerate(zip(rows,rows[1:])):
                            edge = col in (0,len(columns)-2) or row in (0,len(rows)-2)
                            quad([saav_windscreen(u,t),saav_windscreen(u,q),
                                  saav_windscreen(v,q),saav_windscreen(v,t)],RUBBER if edge else glass)
                elif i == len(sections)-2:
                    quad([a[1],b[1],b[2],a[2]],glass)
                continue
            if key=="sport_sedan" and j==1:
                near,far=crowned_edge(a),crowned_edge(b)
                for k in range(len(near)-1):
                    if i==0:
                        edge=near[k].lerp(far[k],.91)
                        next_edge=near[k+1].lerp(far[k+1],.91)
                        quad([near[k],edge,next_edge,near[k+1]],windscreens)
                        quad([edge,far[k],far[k+1],next_edge],shade)
                    else:
                        finish=windscreens if i==len(sections)-2 else paint
                        quad([near[k],far[k],far[k+1],near[k+1]],finish)
                continue
            if key != "electric_sedan":
                quad([a[j],b[j],b[j+1],a[j+1]],glass if j!=1 or i in [0,len(sections)-2] else paint)
        if key in ("electric_sedan", "classic_fastback"):
            continue
        for side,j in [(-1,0),(1,3)]:
            k=1 if j==0 else 2
            if key != "classic_estate" or i == 0:
                bar("Roof rail",a[k],b[k],.032 if key=="sport_sedan" else .058,paint)
            if i>0 and (key != "classic_estate" or i != len(sections)-2):
                bar("Window pillar",a[j],a[k],.043 if key=="sport_sedan" else .065,paint if i==1 else DARK)
            if key=="sport_sedan":
                bar("Beltline window seal",a[j],b[j],.025,RUBBER)
    if key == "classic_fastback":
        saav_side(-1,0,1)
        saav_side(1,3,2)
    if key == "electric_sedan":
        for section in (sections[0],sections[2],sections[-2],sections[-1]):
            seal = tube("Teslo transverse glass seal",crowned_edge(section),.012,RUBBER)
            seal.parent = root
        rear_top, rear_bottom = [crowned_edge(section) for section in sections[-2:]]
        stop_light_path = [
            upper.lerp(lower,.048)+Vector((0,.006,.006))
            for upper,lower in zip(rear_top[3:8],rear_bottom[3:8])
        ]
        stop_housing = tube("Teslo high brake light housing",stop_light_path,.011,DARK)
        stop_housing.parent = root
        stop_glass = material("Tail lamp Teslo high brake glass",(.41,.015,.022),.16,.24)
        stop_lens = tube("Centre brake lamp", [
            point+Vector((0,.009,.003)) for point in stop_light_path
        ],.006,stop_glass)
        stop_lens.parent = root
        heater = material("Teslo rear glass heater",(.24,.114,.063),.18,.48)
        # Use the same sampled crown as the glazing so the heater stays on the pane.
        heater_rows = [
            [upper.lerp(lower,.12+row*.095)+Vector((0,.0018,.0021))
             for upper,lower in zip(rear_top,rear_bottom)]
            for row in range(8)
        ]
        for row in heater_rows:
            trace = tube("Teslo rear defroster trace", [
                row[0].lerp(row[1],.65), *row[1:-1], row[-1].lerp(row[-2],.65)
            ],.0009,heater)
            trace.parent = root
        for edge,neighbor in ((0,1),(-1,-2)):
            rail = tube("Teslo defroster contact rail", [
                row[edge].lerp(row[neighbor],.65) for row in heater_rows
            ],.0015,heater)
            rail.parent = root
    if key=="sport_sedan":
        lower,upper=[crowned_edge(section) for section in sections[:2]]
        def windshield(u,t):
            column=min(9,int(u*10))
            fraction=u*10-column
            foot=lower[column].lerp(lower[column+1],fraction)
            head=upper[column].lerp(upper[column+1],fraction)
            return foot.lerp(head,t)+Vector((0,-.007,.005))
        # Follow the same eleven columns as the glass. The raised centre
        # bead and tapered lips form a single rubber extrusion per edge.
        seal_profile = [(-11,-9), (11,-9), (11,-4), (7,2), (3,3),
                        (2,5), (-2,5), (-3,3), (-7,2), (-11,-4)]
        # The bonnet rises toward the middle. Lift the lower bead along
        # the pane while keeping its tapered foot buried in the glass.
        foot_heights = [.022, .054, .069, .088, .105, .121, .105, .088, .069, .054, .022]
        for heights in (foot_heights, [.98]*11):
            rings = []
            for j in range(11):
                center = windshield(j/10, heights[j])
                slope = upper[j] - lower[j]
                along = Vector((0, slope.y, slope.z)).normalized()
                normal = Vector((0, -along.z, along.y))
                rings.append([center + (along*u + normal*v)*.001 for u,v in seal_profile])
            profile_loft("Windscreen gasket", rings, RUBBER, root)
        for u in [.36,.78]:
            bar("Wiper arm",windshield(u,.101 if u < .5 else .074),windshield(u-.117,.194),.012,DARK)
            bar("Wiper blade",windshield(u-.236,.208),windshield(u+.026,.176),.015,RUBBER)
    elif key == "classic_fastback":
        def glass_point(u, t):
            return saav_windscreen(u,t)+Vector((0,-.006,.004))

        for t in (.018,.98):
            seal = tube("Saav curved windscreen seal",[glass_point(i/24,t) for i in range(25)],
                        .008,RUBBER)
            seal.parent = root
        for u in (.29,.73):
            hinge = glass_point(u,.029)
            arm_end = glass_point(u+.11,.174)
            spindle = cylinder("Saav wiper spindle",hinge,.014,.024,DARK,False,20,root)
            spindle.rotation_euler.x = -.74
            bar("Saav wiper arm",hinge,arm_end,.012,DARK)
            bar("Saav wiper blade",glass_point(u-.063,.194),
                glass_point(u+.253,.156),.015,RUBBER)
        upper, lower = sections[-2:]
        def rear_glass_point(u, t):
            top = Vector(upper[1]).lerp(Vector(upper[2]),u)
            bottom = Vector(lower[1]).lerp(Vector(lower[2]),u)
            return top.lerp(bottom,t)+Vector((0,.003,.005))

        rear_seal = bpy.data.curves.new("Saav rear window seal", "CURVE")
        rear_seal.dimensions = "3D"
        rear_seal.bevel_depth = .010
        rear_seal.bevel_resolution = 2
        perimeter = ((.018,.012),(.982,.012),(.992,.030),(.992,.959),
                     (.978,.982),(.022,.982),(.008,.959),(.008,.030))
        spline = rear_seal.splines.new("POLY")
        spline.points.add(len(perimeter) - 1)
        for point, (u, t) in zip(spline.points, perimeter):
            point.co = (*rear_glass_point(u,t),1)
        spline.use_cyclic_u = True
        rear_seal.materials.append(RUBBER)
        seal = bpy.data.objects.new(rear_seal.name,rear_seal)
        bpy.context.collection.objects.link(seal)
        seal.parent = root

        hatch_tangent = (rear_glass_point(.5,1) - rear_glass_point(.5,0)).normalized()
        hatch_normal = Vector((0,-hatch_tangent.z,hatch_tangent.y))
        for u in (.21,.79):
            hinge = rear_glass_point(u,.065)
            shoe = box("Saav hatch hinge shoe",*hinge,.078,.072,.020,DARK,.006)
            shoe.rotation_euler.x = math.atan2(hatch_tangent.z,hatch_tangent.y)
            pivot = hinge + hatch_normal * .020
            cylinder("Saav hatch hinge pin",pivot,.011,.078,METAL,True,20,root)
        latch = rear_glass_point(.5,.943)
        gasket = box("Saav hatch latch gasket",*latch,.086,.049,.015,RUBBER,.004)
        gasket.rotation_euler.x = math.atan2(hatch_tangent.z,hatch_tangent.y)
        pull = box("Saav hatch latch handle",*(latch+hatch_normal*.010),
                   .066,.033,.014,METAL,.005)
        pull.rotation_euler = gasket.rotation_euler
        heater = material("Saav rear glass heater",(.34,.16,.069),.20,.54)
        # A continuous printed grid follows the tapered glass. Share the junctions
        # so the horizontal traces do not overlap the two supply rails.
        columns = (.065,.069,.931,.935)
        levels = [.138]
        for row in range(8):
            t = .161 + row*.095
            levels.extend((t-.003,t+.003))
        levels.append(.85)
        grid = []
        quads = []
        for lift in (.0015,.0035):
            for t in levels:
                for u in columns:
                    pane = rear_glass_point(u,t) - Vector((0,.003,.005))
                    grid.append(pane + hatch_normal*lift)
        layer = len(grid)//2
        cells = {(i,j) for i in range(len(levels)-1) for j in range(3)
                 if j != 1 or i%2}
        for i,j in sorted(cells):
            k = 4*i+j
            loop = (k+4,k+5,k+1,k)
            quads.append(loop)
            quads.append(tuple(v+layer for v in reversed(loop)))
            for n, neighbour in enumerate(((i+1,j),(i,j+1),(i-1,j),(i,j-1))):
                if neighbour not in cells:
                    a,b = loop[n],loop[(n+1)%4]
                    quads.append((b,a,a+layer,b+layer))
        grid_mesh = bpy.data.meshes.new("Rear glass heater")
        grid_mesh.from_pydata(grid,[],quads)
        grid_mesh.materials.append(heater)
        grid_obj = bpy.data.objects.new("Saav rear window heater",grid_mesh)
        bpy.context.collection.objects.link(grid_obj)
        grid_obj.parent = root
    mesh=bpy.data.meshes.new("Cabin panels");mesh.from_pydata(verts,[],faces);mesh.update()
    cabin_obj=bpy.data.objects.new("Cabin",mesh);bpy.context.collection.objects.link(cabin_obj);cabin_obj.parent=root
    for mat in cabin_materials: mesh.materials.append(mat)
    for p,m in zip(mesh.polygons,mats):
        p.material_index=cabin_materials.index(m)
        p.use_smooth = p.index in smooth_cabin_faces
    if key == "classic_fastback":
        carpet = material("Saav charcoal carpet", (.034,.040,.038),0,.89)
        fabric = material("Saav charcoal upholstery", (.081,.094,.084),0,.73)
        cavity = box("Saav cabin cavity tool",0,.329,.814,1.365,1.951,1.08,carpet,.061)
        cut = body.modifiers.new("Open passenger compartment","BOOLEAN")
        cut.object = cavity
        cut.material_mode = "TRANSFER"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cavity,do_unlink=True)
        for modifier in list(body.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        box("Saav carpeted cabin floor",0,.306,.284,1.34,1.89,.040,carpet,.014)
        box("Saav padded dashboard",0,-.563,.819,1.36,.23,.123,DARK,.036)
        box("Saav tunnel",0,.180,.371,.21,1.36,.153,carpet,.040)
        for x in (-.35,.35):
            box("Saav seat runner",x,.015,.341,.384,.42,.072,DARK,.015)
            box("Saav front cushion",x,.015,.429,.452,.432,.126,fabric,.041)
            back = box("Saav front seatback",x,.228,.674,.424,.129,.474,fabric,.045)
            back.rotation_euler.x = -.105
            box("Saav head restraint",x,.258,.939,.222,.098,.125,DARK,.032)
        box("Saav rear bench",0,.865,.465,1.274,.432,.127,fabric,.042)
        box("Saav rear seatback",0,1.029,.694,1.234,.163,.410,fabric,.049)
        for side in (-1,1):
            box("Saav padded door liner",side*.690,.315,.663,.059,1.941,.328,DARK,.024)
            box("Saav door armrest",side*.648,-.018,.698,.102,.55,.073,RUBBER,.021)
        wheel_center = Vector((.35,-.338,.925))
        wheel_tilt = math.radians(-66)
        bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
            major_radius=.135,minor_radius=.014,location=wheel_center,rotation=(wheel_tilt,0,0))
        wheel = bpy.context.object
        wheel.name = "Saav steering rim"
        wheel.parent = root
        wheel.data.materials.append(RUBBER)
        for face in wheel.data.polygons:
            face.use_smooth = True
        hub = box("Saav steering hub",*wheel_center,.113,.034,.064,DARK,.015)
        hub.rotation_euler.x = -.35
        for direction in (math.radians(21), math.radians(159), math.radians(270)):
            x, rise = math.cos(direction), math.sin(direction)
            spoke_start = wheel_center + Vector((x*.032,-rise*.013,rise*.032))
            spoke_end = wheel_center + Vector((x*.131,-rise*.053,rise*.131))
            bar("Saav steering spoke",spoke_start,spoke_end,.015,DARK)
        bar("Saav steering column",wheel_center,(.35,-.536,.838),.030,DARK)
        box("Saav instrument hood",.35,-.529,.924,.434,.156,.174,DARK,.032)
        box("Saav boost gauge pod",.130,-.481,.993,.089,.073,.093,DARK,.021)
        dial_print = material("Saav ivory dial printing",(.73,.73,.60),0,.76)
        marks, quads = [], []
        for x, height, radius in ((.233,.934,.049),(.350,.939,.055),(.468,.934,.049),(.130,1.005,.034)):
            face = cylinder("Saav analog dial",(x,-.442,height),radius,.015,BLACK,
                            False,32,root)
            face.rotation_euler.x = -math.pi/2
            speedometer = x == .468
            # Print one scale across all four dials. Half steps sit between
            # the original graduations without changing the speedometer sweep.
            for tick in range(17):
                angle = math.radians(120 - tick*15 if speedometer else -126 + tick*15.75)
                radial = Vector((math.sin(angle),0,math.cos(angle)))
                across = Vector((math.cos(angle),0,-math.sin(angle)))
                outer = radius*.88
                length = radius*(.15 if tick%2 == 0 else .078)
                half_width = .00135 if tick%2 == 0 else .00072
                center = Vector((x,-.433,height))
                quads.append(tuple(range(len(marks),len(marks)+4)))
                for r,w in [(outer-length,-1),(outer,-1),(outer,1),(outer-length,1)]:
                    marks.append(center+radial*r+across*w*half_width)
            if speedometer:
                for speed in (0, 50, 100, 150, 200):
                    angle = math.radians(-30 + speed*1.2)
                    label = text_obj("Saav speed marking", str(speed),
                                     (x+.027*math.cos(angle),-.432,height+.027*math.sin(angle)),
                                     .010, dial_print, root=root, flat=True)
                    label.rotation_euler = (math.pi/2, 0, math.pi)
                    flat_lettering_uv(label)
                    vertices = label.data.vertices
                    label.location.x += (min(v.co.x for v in vertices) + max(v.co.x for v in vertices))*.5
                    label.location.z -= (min(v.co.y for v in vertices) + max(v.co.y for v in vertices))*.5
                pivot = bpy.data.objects.new("SpeedometerNeedle", None)
                bpy.context.collection.objects.link(pivot)
                pivot.parent = root
                pivot.location = (x,-.430,height)
                angle = math.radians(-30)
            else:
                angle = math.radians({.233:142,.350:71,.130:118}[x])
            # Keep each tapered needle and its centre cap in the same surface.
            hub = radius*.105
            outline = [(radius*.70,-.0006),(radius*.70,.0006)]
            for step in range(15):
                phase = math.radians(22.5+step*22.5)
                outline.append((hub*math.cos(phase),hub*math.sin(phase)))
            pointer_mesh = bpy.data.meshes.new("Fastback needle")
            points = [(r*math.cos(angle)-w*math.sin(angle),0,
                       r*math.sin(angle)+w*math.cos(angle)) for r,w in outline]
            points.append((0,0,0))
            pointer_mesh.from_pydata(points,[],[(len(outline),(i+1)%len(outline),i)
                                                for i in range(len(outline))])
            pointer_mesh.materials.append(PAINT_RED)
            pointer = bpy.data.objects.new("Saav speedometer pointer" if speedometer else
                                           "Saav dial pointer",pointer_mesh)
            bpy.context.collection.objects.link(pointer)
            pointer.parent = pivot if speedometer else root
            if not speedometer:
                pointer.location = (x,-.431,height)
        scale_mesh = bpy.data.meshes.new("Fastback printed scales")
        scale_mesh.from_pydata(marks,[],quads)
        scale_mesh.materials.append(dial_print)
        scales = bpy.data.objects.new("Saav dial graduations",scale_mesh)
        bpy.context.collection.objects.link(scales)
        scales.parent = root
    if key == "sport_sedan":
        carpet = material("BWM graphite carpet", (.038,.040,.042), 0,.93)
        cavity = box("BWM cabin cavity tool", 0,.174,.755, 1.445,1.598,1.077, carpet,.085)
        cut = body.modifiers.new("Open passenger compartment", "BOOLEAN")
        cut.object = cavity
        cut.operation = "DIFFERENCE"
        cut.material_mode = "TRANSFER"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cavity, do_unlink=True)
        # Apply the body edge treatment before the shared unwrap pass so cut edges get UVs.
        for modifier in list(body.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        box("BWM carpeted cabin floor",0,.171,.229,1.37,1.514,.041,carpet,.012)
        box("BWM centre tunnel",0,.028,.340,.239,1.17,.239,carpet,.055)
        box("BWM rear bench cushion",0,.661,.398,1.316,.381,.112,DARK,.042)
        seat_cloth = material("BWM smoke grey seat cloth",(.075,.079,.084),0,.87)
        seat_trim = material("BWM dark seat bolsters",(.030,.032,.037),0,.54)
        for x in (-.39,.39):
            box("BWM seat runner",x,.015,.322,.389,.464,.065,RUBBER,.014)
            cushion = profile_loft("BWM sport seat cushion",[
                [(x+u*width,y,z+height*rise) for u,height in (
                    (-.83,-.06),(-1,-.027),(-1,.024),(-.83,.078),
                    (-.65,.084),(-.49,.051),(.49,.051),(.65,.084),
                    (.83,.078),(1,.024),(1,-.027),(.83,-.06),
                )] for y,width,z,rise in (
                    (-.219,.163,.393,.54),(-.180,.211,.395,.85),
                    (-.091,.222,.395,1),(.073,.219,.388,1),(.209,.187,.388,.82),
                )
            ],seat_trim,root,unwrap=True)
            cushion.data.materials.append(seat_cloth)
            for face in cushion.data.polygons:
                if face.normal.z > .55 and abs(face.center.x-x) < .080:
                    face.material_index = 1

            back = profile_loft("BWM sculpted sport seatback",[
                [(x+u*width,y-.055+depth*d,z) for u,d in (
                    (-.73,.091),(-.97,.055),(-1,-.025),(-.69,-.118),
                    (-.48,-.062),(.48,-.062),(.69,-.118),(1,-.025),
                    (.97,.055),(.73,.091),
                )] for z,width,y,depth in (
                    (.438,.158,.146,.72),(.495,.203,.151,.93),
                    (.615,.218,.173,1),(.790,.212,.201,.91),
                    (.941,.173,.216,.74),(1.021,.116,.221,.64),
                )
            ],seat_trim,root,unwrap=True)
            back.data.materials.append(seat_cloth)
            for face in back.data.polygons:
                if face.normal.y < -.55 and abs(face.center.x-x) < .072:
                    face.material_index = 1
            for offset in (-.060,.060):
                cylinder("BWM head restraint post",(x+offset,.165,1.060),.009,.095,
                         METAL,False,16,root)
            box("Head restraint",x,.160,1.139,.26,.131,.119,seat_trim,.036)
        for side in (-1,1):
            box("BWM cabin door trim",side*.701,.142,.646,.077,1.32,.370,DARK,.036)
            box("BWM padded door armrest",side*.657,.072,.756,.097,.625,.067,RUBBER,.024)
    if key in ["sport_sedan","classic_estate"]:
        glass.diffuse_color=(.12,.17,.19,.40)
        shader=next(node for node in glass.node_tree.nodes if node.type=="BSDF_PRINCIPLED")
        shader.inputs["Alpha"].default_value=.40
        if key == "classic_estate":
            for x in (-.39,.39):
                box("Front seat back",x,.10,.805,.45,.16,.65,DARK,.065)
                box("Head restraint",x,.14,belt+.285,.26,.14,.13,RUBBER,.042)
        if key == "classic_estate":
            box("Rear bench backrest",0,.77,.785,1.36,.18,.61,DARK,.07)
        else:
            box("Rear bench backrest",0,.72,belt+.075,1.39,.18,.26,DARK,.07)
        for x in [-.42,.42]:
            box("Rear headrest",x,.73,belt+.237,.25,.13,.105,RUBBER,.045)
        if key == "sport_sedan":
            add_sport_instrument_cluster(root, belt, white)
        else:
            for x in [-.465,-.327]:
                dial=cylinder("Recessed dashboard dial",(x,-.483,belt+.079),.056,.023,RUBBER,False,24,root)
                dial.rotation_euler.x=math.pi/2
                bar("Instrument pointer",(x,-.469,belt+.079),(x-.021,-.469,belt+.102),.005,white)
        box("Instrument panel",0,-.59,belt+.024,1.42,.23,.11,DARK,.040)
        if key == "sport_sedan":
            fascia = material("BWM console textured ABS",(.062,.066,.069),0,.68)
            vane_finish = material("BWM satin black vent vanes",(.082,.087,.090),0,.51)
            box("BWM centre console housing",.096,-.493,.870,.355,.153,.283,fascia,.023)
            for x in (.023,.169):
                box("BWM vent recessed face",x,-.413,.964,.131,.015,.069,RUBBER,.005)
                for level in range(4):
                    vane = box("BWM vent louvre",x,-.401,.943+level*.014,
                               .119,.015,.006,vane_finish,.002)
                    vane.rotation_euler.x = math.radians(12)
                box("BWM vent thumb tab",x+.016,-.391,.966,.016,.012,.018,DARK,.003)
            box("BWM heater inset",.096,-.410,.873,.292,.014,.078,RUBBER,.006)
            for x in (-.003,.096,.195):
                control = cylinder("BWM heater rotary control",(x,-.394,.873),
                                   .022,.026,vane_finish,False,24,root)
                control.rotation_euler.x = math.pi/2
                box("BWM heater setting mark",x,-.379,.885,.003,.003,.009,white,.001)
            for x in (.049,.079,.111):
                box("BWM blower scale tick",x,-.400,.842,.011,.003,.003,white,.0008)
        bpy.ops.mesh.primitive_torus_add(location=(-.39,-.405,belt+.11),
            rotation=(math.radians(57),0,0),major_radius=.136,minor_radius=.015)
        rim=bpy.context.object
        rim.name="Steering rim"
        rim.parent=root
        rim.data.materials.append(RUBBER)
        box("Steering wheel hub",-.39,-.405,belt+.11,.244,.034,.037,DARK)
    if key=="classic_estate":
        carpet = material("Estate charcoal cargo carpet",(.049,.052,.054),.0,.94)
        side_trim = material("Estate moulded cargo trim",(.090,.088,.080),.0,.72)
        box("Estate cargo floor base",0,1.547,1.010,1.48,1.417,.031,side_trim,.009)
        # A narrow reveal marks the two storage lids under the carpeted floor.
        box("Estate main luggage floor lid",-.160,1.543,1.036,1.088,1.369,.028,carpet,.008)
        box("Estate side storage lid",.549,1.543,1.036,.313,1.369,.028,carpet,.008)
        box("Estate loading sill",0,2.262,1.023,1.456,.061,.041,side_trim,.012)
        for x in (-.160,.549):
            box("Estate cargo floor recessed grip",x,2.026,1.051,.105,.047,.009,RUBBER,.003)
            box("Estate cargo floor pull tab",x,2.031,1.057,.069,.021,.009,DARK,.003)
        for side in (-1,1):
            # Taper the cargo cover inside the sloped glass while retaining the floor overlap.
            profile_loft("Estate inner wheel arch trim", [
                [(side*x,y,z) for x,z in (
                    (.688,1.018),(.688,top-.036),(.709,top),(.731,top-.014),
                    (.747,1.052),(.748,1.018))]
                for y,top in ((.93,1.079),(1.05,1.134),(1.23,1.161),
                              (1.45,1.155),(1.60,1.113),(1.75,1.074))
            ],side_trim,root,unwrap=True)
            for y in (1.044,2.137):
                box("Estate tie-down mount",side*.641,y,1.053,.066,.059,.013,DARK,.004)
                bpy.ops.mesh.primitive_torus_add(major_segments=16,minor_segments=8,
                    location=(side*.641,y,1.072),rotation=(0,math.pi/2,0),
                    major_radius=.019,minor_radius=.0045)
                eyelet = bpy.context.object
                eyelet.name = "Estate cargo tie-down eyelet"
                eyelet.parent = root
                eyelet.data.materials.append(METAL)
        reverse=material("Reverse lamp classic saloon",(.76,.79,.74),.09,.21)
        top,bottom=sections[-2:]
        for t in [.045,.2,.32,.44,.56,.68,.8,.95]:
            left=Vector(top[1]).lerp(Vector(bottom[1]),t)
            right=Vector(top[2]).lerp(Vector(bottom[2]),t)
            left.y+=.006
            right.y+=.006
            bar("Rear screen seal" if t in [.045,.95] else "Heated screen filament",
                left,right,.022 if t in [.045,.95] else .003,RUBBER)
        def rear_pane(u, t):
            upper = Vector(top[1]).lerp(Vector(top[2]),u)
            lower = Vector(bottom[1]).lerp(Vector(bottom[2]),u)
            return upper.lerp(lower,t)

        # At the back of each rear door, separate its pane from the cargo glass.
        cargo_start = .94
        fraction = (cargo_start-cabin[2][0])/(cabin[3][0]-cabin[2][0])
        for bottom_edge, roof_edge in ((0,1),(3,2)):
            lower = Vector(sections[2][bottom_edge]).lerp(Vector(sections[3][bottom_edge]),fraction)
            upper = Vector(sections[2][roof_edge]).lerp(Vector(sections[3][roof_edge]),fraction)
            bar("Estate cargo window pillar",lower,upper,.065,paint)
        for u in (0,1):
            bar("Rear screen side gasket",rear_pane(u,0)+Vector((0,.007,0)),
                rear_pane(u,1)+Vector((0,.007,0)),.018,RUBBER)
        wiper_base = rear_pane(.51,.91)+Vector((0,.018,0))
        wiper_centre = rear_pane(.320,.809)+Vector((0,.031,0))
        spindle=cylinder("Estate rear wiper spindle",wiper_base,.020,.034,DARK,False,16,root)
        spindle.rotation_euler.x=math.pi/2
        cap = cylinder("Estate rear wiper hinge cap",wiper_base+Vector((0,.019,0)),
                       .016,.018,side_trim,False,20,root)
        cap.rotation_euler.x = math.pi/2
        elbow = wiper_base.lerp(wiper_centre,.39)+Vector((0,.018,-.012))
        bar("Estate rear wiper spring housing",wiper_base+Vector((0,.022,0)),
            elbow,.024,side_trim)
        bar("Estate rear wiper tapered arm",elbow,wiper_centre,.012,DARK)
        for label,finish,rise,section in (
            ("Estate rear wiper rubber lip",RUBBER,0,
             ((.009,-.005),(.017,-.004),(.017,.004),(.009,.005))),
            ("Estate rear wiper blade frame",side_trim,-.003,
             ((.019,-.007),(.029,-.006),(.031,0),(.029,.006),(.019,.007))),
        ):
            profile_loft(label,[
                [rear_pane(.151+.338*t,.797+.024*t)+Vector((0,lift+rise,dz))
                 for lift,dz in section]
                for t in (0,.055,.18,.50,.82,.945,1)
            ],finish,root,unwrap=True)
        box("Estate rear wiper blade clip",*wiper_centre,
            .026,.019,.027,side_trim,.005)
        nozzle = rear_pane(.55,.925)+Vector((0,.012,0))
        box("Estate rear glass washer jet",*nozzle,.021,.022,.015,DARK,.004)
        box("Tailgate window lower rail",0,2.284,.976,1.52,.115,.066,paint,.016)
        gutter_finish = material("Estate satin gutter trim", (.12,.13,.13), .65,.38)
        gutter_profile = [(-.013,.002),(-.003,-.006),(.013,-.006),(.020,.002),
                          (.020,.009),(.016,.010),(.015,.002),(.010,-.002),
                          (-.002,-.002),(-.010,.005)]
        gutter_stations = [(-.53,.700,1.431,.32),(-.44,.706,1.431,1),
                           (.20,.700,1.448,1),(1.85,.704,1.439,1),
                           (1.98,.698,1.437,.32)]
        for side in (-1,1):
            profile_loft("Estate folded roof gutter", [
                [(side*(x + offset*scale),y,z + rise*scale)
                 for offset,rise in gutter_profile]
                for y,x,z,scale in gutter_stations
            ],gutter_finish,root,unwrap=True)
    estate_sill_finish = material("Estate satin rocker trim", (.043,.048,.048), .12,.62) if key == "classic_estate" else None
    if key == "classic_fastback":
        mouldings = []
        mirror_glass = material("Fastback silvered glass", (.44,.53,.58), .83, .14)
        door_gap = material("Saav recessed panel gap", (.014,.017,.016), 0, .94)
    elif key == "sport_sedan":
        door_gap = material("Sports sedan panel gap", (.014,.014,.016), 0, .94)
    for side in [-1,1]:
        if key in ["sport_sedan","classic_estate"]:
            # Solid sail panel joins the roof to the rear deck behind the quarter glass.
            y1,z1,w1=cabin[-2]
            y2,z2,w2=cabin[-1]
            pillar_rings=[]
            for depth in [.0,.032]:
                pillar_rings.append([(side*(width*w1+depth),y1-.025,z1-.035),
                                     (side*(width*w1+depth),y1+.065,z1-.035),
                                     (side*(width*.91+depth),y2+.008,belt-.019),
                                     (side*(width*.91+depth),y2-.23,belt-.019)])
            profile_loft("Painted rear quarter pillar",pillar_rings,paint,root)
            for y in ([.12,.94] if key=="classic_estate" else []):
                bar("Door shut line",(side*width*.992,y,belt-.045),
                    (side*width*.994,y-.018,.55),.012,DARK)
        if key=="sport_sedan":
            mount_y=cabin[1][0]-.07
            bar("Mirror stalk",(side*(width-.06),mount_y,belt+.08),
                (side*(width+.055),mount_y+.009,belt+.14),.047,DARK)
            shell=[]
            for dy,w,h in [(-.078,.042,.037),(-.057,.085,.053),(.021,.104,.061),(.059,.095,.054)]:
                shell.append([(side*(width+.109+w*math.cos(t)),mount_y+dy,belt+.15+h*math.sin(t))
                              for t in [math.tau*i/20 for i in range(20)]])
            profile_loft("Aero mirror housing",shell,paint,root)
            box("Mirror glass",side*(width+.108),mount_y+.062,belt+.15,.159,.009,.077,METAL,.004)
        elif key == "classic_fastback":
            mount_y = cabin[1][0] - .07
            box("Mirror door gasket",side*.752,mount_y,.913,.062,.098,.058,RUBBER,.012)
            # A narrow chromed stem enters the underside of a shallow pressed housing.
            bar("Mirror angled stalk",(side*.772,mount_y,.917),
                (side*.862,mount_y-.023,.997),.019,METAL)
            sections = [(-.042,.040,.026),(-.035,.068,.041),(-.020,.086,.051),
                        (.006,.090,.053),(.012,.088,.052),(.014,.083,.047),
                        (.010,.080,.045),(.008,.077,.042),(.009,.044,.024)]
            def mirror_ring(depth, width, height):
                ring = []
                for i in range(24):
                    angle = math.tau*i/24
                    c, s = math.cos(angle), math.sin(angle)
                    u = width*math.copysign(abs(c)**.61,c)
                    v = height*math.copysign(abs(s)**.61,s)
                    ring.append((side*(.895+u),mount_y+depth+.20*u,1.034+v+.04*u))
                return ring
            mirror = profile_loft("Fastback wing mirror",
                                  [mirror_ring(*section) for section in sections],METAL,root,unwrap=True)
            mirror.data.materials.append(RUBBER)
            mirror.data.materials.append(mirror_glass)
            for face in mirror.data.polygons[:-2]:
                ring = face.index // 24
                if ring >= 7:
                    face.material_index = 2
                elif ring >= 5:
                    face.material_index = 1
            mirror.data.polygons[-1].material_index = 2

            # Leave breaks at the door edges and around the fuel cap.
            rear_trim = [(.630,1.865)] if side < 0 else [(.630,1.51),(1.65,1.865)]
            for start, stop in [(-1.695,-.664),(-.648,.611),*rear_trim]:
                rings = []
                steps = math.ceil((stop-start)/.06)
                for i in range(steps+1):
                    y = start+(stop-start)*i/steps
                    radius = .72 if i in (0,steps) else 1.0
                    ring = []
                    for depth, height in [(-.003,-.012),(.007,-.012),(.011,-.008),
                                          (.011,.008),(.007,.012),(-.003,.012)]:
                        z = .716+height*radius
                        hit, point, _, _ = body.ray_cast((side*1.1,y,z),(-side,0,0))
                        if not hit:
                            raise ValueError(f"Side moulding misses panel at {y}, {z}")
                        ring.append((point.x+side*depth*radius,y,z))
                    rings.append(ring)
                strip = profile_loft("Fastback side moulding",rings,METAL,root,unwrap=True)
                mouldings.append(strip)
                strip.data.materials.append(RUBBER)
                for face in strip.data.polygons[:-2]:
                    if face.index % 6 == 2:
                        face.material_index = 1
        elif key == "electric_sedan":
            mount_y = cabin[1][0] - .082
            box("Teslo mirror mounting seal",side*.853,mount_y,.971,
                .055,.134,.090,RUBBER,.018)
            bar("Teslo mirror support",(side*.869,mount_y,.981),
                (side*.984,mount_y-.012,1.019),.046,DARK)
            # Recess the glass inside a continuous shell and rubber seal.
            # The shared rings prevent coincident faces at either material seam.
            sections = [
                (-.109,.021,.018), (-.093,.052,.030), (-.066,.082,.041),
                (-.021,.104,.051), (.024,.110,.053), (.049,.103,.050),
                (.060,.097,.047), (.063,.093,.045), (.059,.088,.042),
                (.051,.086,.041), (.051,.076,.036), (.052,.039,.018),
            ]
            segments = 36
            mirror = profile_loft("Teslo mirror shell and inset glass", [
                [(side*(1.039+w*math.cos(angle)),
                  mount_y+dy-.105*w*math.cos(angle),
                  1.034+h*math.sin(angle))
                 for angle in (math.tau*j/segments for j in range(segments))]
                for dy,w,h in sections
            ],paint,root,unwrap=True)
            mirror.data.materials.append(RUBBER)
            mirror.data.materials.append(METAL)
            for face in mirror.data.polygons[:-2]:
                ring = face.index // segments
                if ring >= 9:
                    face.material_index = 2
                elif ring >= 6:
                    face.material_index = 1
            mirror.data.polygons[-1].material_index = 2
        else:
            box("Mirror",side*(width+.065),cabin[1][0]-.07,belt+.12,.17,.22,.13,paint)
        if key in ("classic_fastback", "sport_sedan"):
            # Project the shut line onto the curved outer panel.
            if key == "sport_sedan":
                name = "Sports sedan door shut line"
                outline = [(-.831,.900),(.351,.900),(.337,.404),(.293,.364),
                           (-.772,.364),(-.831,.404)]
            else:
                name = "Saav door shut line"
                outline = [(-.657,.897),(.536,.897),(.625,.815),(.611,.360),
                           (.532,.281),(-.582,.281),(-.655,.347)]
            seam = bpy.data.curves.new(name, "CURVE")
            seam.dimensions = "3D"
            seam.bevel_depth = .003
            seam.bevel_resolution = 0
            trace = seam.splines.new("POLY")
            segments = 192 if key == "sport_sedan" else 14
            path = []
            trace.use_cyclic_u = True
            for edge, (start_y,start_z) in enumerate(outline):
                end_y,end_z = outline[(edge+1) % len(outline)]
                samples = []
                for step in range(segments+1):
                    t = step/segments
                    y = start_y+(end_y-start_y)*t
                    z = start_z+(end_z-start_z)*t
                    hit, surface, normal, _ = body.ray_cast((side*1.1,y,z),(-side,0,0))
                    if not hit:
                        raise ValueError(f"Door seam misses the panel at {y}, {z}")
                    point = surface + normal*.0015
                    samples.append(point)
                path.extend(simplify_door_edge(samples) if key == "sport_sedan" else samples[:-1])
            trace.points.add(len(path)-1)
            for vertex, point in zip(trace.points, path):
                vertex.co = (*point,1)
            seam.materials.append(door_gap)
            trim = bpy.data.objects.new(name, seam)
            bpy.context.collection.objects.link(trim)
            trim.parent = root
        if key == "classic_fastback":
            box("Saav handle gasket",side*.775,.384,.769,.024,.174,.058,RUBBER,.011)
            box("Saav door pull",side*.793,.375,.777,.025,.131,.030,METAL,.008)
            cylinder("Saav door lock",(side*.794,.450,.769),.012,.010,METAL,True,20,root)
        elif key == "electric_sedan":
            for name, outline, handle_y in [
                ("Front", [(-1.013,.852),(.095,.861),(.102,.397),
                           (.055,.316),(-.952,.317),(-1.055,.417)], -.050),
                ("Rear", [(.113,.861),(1.139,.855),(1.118,.666),
                          (.997,.418),(.912,.320),(.162,.317),(.117,.390)], .840),
            ]:
                seam = bpy.data.curves.new(f"Teslo {name} door shut line","CURVE")
                seam.dimensions = "3D"
                seam.bevel_depth = .0028
                seam.bevel_resolution = 2
                trace = seam.splines.new("POLY")
                outline = [Vector(point) for point in outline]
                segments = 24
                trace.points.add(len(outline)*segments-1)
                trace.use_cyclic_u = True
                for edge,start in enumerate(outline):
                    end_point = outline[(edge+1) % len(outline)]
                    for step in range(segments):
                        y,z = start.lerp(end_point,step/segments)
                        hit,surface,normal,_ = body.ray_cast((side*1.2,y,z),(-side,0,0))
                        if not hit:
                            raise RuntimeError(f"Teslo {name} door seam misses side panel")
                        trace.points[edge*segments+step].co = (*(surface + normal*.0024),1)
                seam.materials.append(RUBBER)
                border = bpy.data.objects.new(seam.name,seam)
                bpy.context.collection.objects.link(border)
                border.parent = root

                # Sample the door skin along the handle so both ends stay flush.
                for part_name, finish, half_length, half_height, inside, outside in (
                    ("Flush door handle gasket", RUBBER, .080, .019, -.004, .004),
                    ("Satin door handle", METAL, .073, .013, .001, .009),
                ):
                    rings = []
                    for station, height in ((-1,.46),(-.95,.78),(-.86,1),
                                            (0,1),(.86,1),(.95,.78),(1,.46)):
                        y = handle_y + half_length*station
                        ring = []
                        for depth, edge in ((inside,-.72),(inside+.002,-1),
                                            (outside-.002,-1),(outside,-.72),
                                            (outside,.72),(outside-.002,1),
                                            (inside+.002,1),(inside,.72)):
                            z = .766 + edge*half_height*height
                            hit, surface, normal, _ = body.ray_cast((side*1.2,y,z),(-side,0,0))
                            if not hit:
                                raise RuntimeError(f"Teslo {name} door handle misses side panel")
                            ring.append(surface + normal*depth)
                        rings.append(ring)
                    profile_loft(part_name, rings, finish, root, unwrap=True)
            camera_y, camera_z = -.961, .806
            hit, surface, _, _ = body.ray_cast((side*1.2,camera_y,camera_z),(-side,0,0))
            if not hit:
                raise ValueError("Side camera misses fender")
            box("Teslo side camera gasket",surface.x,camera_y,camera_z,
                .023,.111,.056,RUBBER,.007)
            box("Teslo side camera housing",surface.x+side*.011,camera_y,camera_z,
                .021,.093,.043,DARK,.006)
            cylinder("Teslo side camera lens",(surface.x+side*.022,camera_y+.020,camera_z),
                     .012,.010,glass,True,16,root)
            if side == -1:
                # Project the charge-door seal onto the curved rear quarter.
                vertices, faces = [], []
                count = 40
                for index in range(count):
                    angle = index*math.tau/count
                    for thickness in (.965,1.035):
                        y = 1.97 + .099*math.cos(angle)*thickness
                        z = .753 + .048*math.sin(angle)*thickness
                        hit, location, normal, _ = body.ray_cast((side*1.2,y,z),(-side,0,0))
                        if not hit:
                            raise ValueError("Charge door misses rear quarter")
                        vertices.append(location + normal*.0021)
                for index in range(count):
                    first = index*2
                    after = (first+2) % len(vertices)
                    faces.append((first,after,after+1,first+1))
                mesh = bpy.data.meshes.new("Teslo charge door seal")
                mesh.from_pydata(vertices,[],faces)
                mesh.materials.append(RUBBER)
                uv = mesh.uv_layers.new(name="Charge door seal")
                for face in mesh.polygons:
                    for loop, (u,v) in zip(face.loop_indices,((0,0),(1,0),(1,1),(0,1))):
                        uv.data[loop].uv = ((face.index+u)/count,v)
                cover = bpy.data.objects.new("Teslo charge door seal",mesh)
                bpy.context.collection.objects.link(cover)
                cover.parent = root
        elif key != "classic_estate":
            box("Door handle",side*width*.99,.22,belt-.14,.032,.15,.04,DARK)
        if key=="classic_estate":
            for y in (-.045,.795):
                z = belt-.14
                hit, surface, _, _ = body.ray_cast((side*1.3,y,z),(-side,0,0))
                if not hit:
                    raise ValueError("Estate door handle misses door skin")
                x = surface.x
                box("Estate door handle gasket",x,y,z,.022,.184,.054,RUBBER,.010)
                box("Estate door handle bezel",x+side*.012,y,z,.020,.167,.046,DARK,.008)
                box("Estate recessed finger pocket",x+side*.022,y-.013,z,
                    .008,.107,.026,RUBBER,.005)
                grip = []
                for along, offset, taper in ((-.075,.020,.60),(-.066,.028,.92),
                                              (-.050,.032,1),(.029,.032,1),
                                              (.045,.028,.92),(.052,.020,.60)):
                    grip.append([(x+side*(offset+depth*taper),y+along,z+.006+height*taper)
                                 for depth,height in ((-.004,-.007),(.004,-.007),(.007,-.003),
                                                      (.007,.003),(.004,.006),(-.004,.006))])
                profile_loft("Estate molded door pull",grip,METAL,root,unwrap=True)
                if y < .5:
                    cylinder("Estate front door lock cylinder",(x+side*.022,y+.060,z),
                             .009,.009,METAL,True,16,root)
                    box("Estate front door key slot",x+side*.027,y+.060,z,.003,.003,.010,DARK,.001)
            box("Rectangular headlamp seal",side*.59,-end-.025,belt*.73,.39,.065,.245,DARK)
            box("Fluted rectangular headlamp",side*.59,-end-.064,belt*.73,.35,.034,.205,HEADLAMP)
            box("Corner indicator",side*.802,-end+.015,belt*.73,.065,.16,.20,amber)
            box("Rubber door protector",side*width,0,.54,.038,1.91,.075,RUBBER)
            # Follow the pressed rocker rather than spanning the curved ends with a box.
            sill_sections = []
            for y, taper in ((-.89,.42),(-.855,1),(-.60,1),(-.30,1),
                             (0,1),(.30,1),(.60,1),(.855,1),(.89,.42)):
                section = []
                for height, offset in ((-.040,-.007),(-.040,.004),(-.029,.015),
                                       (.024,.017),(.036,.008),(.036,-.007)):
                    z = .344 + height*taper
                    hit, point, normal, _ = body.ray_cast((side*1.3,y,z),(-side,0,0))
                    if not hit:
                        raise ValueError(f"Estate sill leaves body at {y:.3f}, {z:.3f}")
                    section.append(point + normal * offset*taper)
                sill_sections.append(section)
            profile_loft("Contoured estate rocker trim", sill_sections,
                         estate_sill_finish, root, unwrap=True)
        elif key=="sport_sedan":
            box("Sculpted sill",side*(width-.012),0,.29,.115,1.87,.115,paint,.032)
            box("Front brake cooling duct",side*.51,-end-.077,.35,.27,.023,.064,DARK)
            box("Twin lamp grille surround",side*.577,-end-.026,belt*.73,.515,.075,.267,DARK,.026)
            for x in [.461,.687]:
                lamp_x, lamp_z = side*x, belt*.73
                gasket = cylinder("Lamp rubber seat",(lamp_x,-end-.061,lamp_z),
                                  .103,.023,RUBBER,False,32,root)
                gasket.rotation_euler.x = math.pi/2
                bezel = cylinder("Headlight retaining ring",(lamp_x,-end-.074,lamp_z),
                                 .099,.018,METAL,False,32,root)
                bezel.rotation_euler.x = math.pi/2
                lens_profile = [(.080,.095),(.087,.096),(.092,.091),
                                (.096,.072),(.098,.039),(.099,.012)]
                profile_loft("Headlight",[
                    [(lamp_x+radius*math.cos(i*math.tau/40),-end-depth,
                      lamp_z+radius*math.sin(i*math.tau/40)) for i in range(40)]
                    for depth,radius in lens_profile
                ],HEADLAMP,root)
            box("Front indicator housing",side*.657,-end-.047,.483,
                .246,.077,.077,RUBBER,.012)
            box("Front amber indicator",side*.657,-end-.087,.483,
                .213,.022,.056,amber,.008)
        elif key == "classic_fastback":
            x = side*.501
            # Blend both lamps into the swept wings. The buried end clears
            # the wheel opening and the front lip overlaps the rubber seal.
            rings = []
            for y, center, half_width, half_height, exponent in [
                (-1.615,.593,.157,.142,.74),(-1.781,.611,.183,.166,.64),
                (-1.973,.610,.187,.170,.43),(-2.082,.611,.182,.165,.30),
                (-2.109,.612,.177,.160,.28),(-2.114,.612,.169,.154,.28),
            ]:
                ring = []
                for i in range(32):
                    angle = math.tau*i/32
                    u,v = math.cos(angle),math.sin(angle)
                    ring.append((x+half_width*math.copysign(abs(u)**exponent,u),y,
                                 center+half_height*math.copysign(abs(v)**exponent,v)))
                rings.append(ring)
            profile_loft("Fastback painted lamp carrier",rings,paint,root,unwrap=True)
            box("Headlamp pocket",x,-end-.043,.657,.337,.026,.222,RUBBER,.009)
            box("Headlamp bright surround",x,-end-.061,.657,.318,.020,.204,METAL,.007)
            box("Headlamp lens",x,-end-.076,.657,.281,.024,.169,HEADLAMP,.008)
            box("Front indicator housing",x,-end-.041,.492,.225,.037,.075,RUBBER,.012)
            box("Front indicator bezel",x,-end-.064,.492,.205,.019,.059,METAL,.006)
            box("Front amber indicator",x,-end-.079,.492,.184,.020,.045,amber,.006)
        elif key == "electric_sedan":
            # The outboard tips rise and sweep backward into the front corners.
            lamp_stations = [
                (.409,-.028,.661,.014), (.455,-.039,.654,.036),
                (.565,-.029,.674,.049), (.685,-.008,.711,.041),
                (.777,.019,.745,.025), (.819,.044,.761,.008),
            ]
            for label, finish, depth, margin, span in [
                ("Swept headlamp housing", DARK, .008, .009, 1.0),
                ("Headlight lens", material("Teslo headlamp glass", (.66,.73,.78), .18,.20), -.011, 0, .97),
            ]:
                profile_loft(label, [
                    [(side*(.614+(x-.614)*span), -end+y+depth+dy, z+(height+margin)*dz)
                     for dy,dz in [(.012,-.65),(.002,-1),(-.009,-.72),
                                   (-.011,.59),(-.004,1),(.012,.72)]]
                    for x,y,z,height in lamp_stations
                ],finish,root)
            projector_glass = material("Teslo projector optics", (.27,.44,.55), .22,.16)
            for label, outward, radius, depth, finish in (
                ("Headlamp projector gasket", .048, .037, .017, RUBBER),
                ("Headlamp projector collar", .057, .031, .014, METAL),
                ("Headlamp projector optic", .067, .024, .012, projector_glass),
            ):
                optic = cylinder(label,(side*.560,-end-outward,.676),radius,depth,
                                 finish,False,32,root)
                optic.rotation_euler.x = math.pi/2
            indicator_stations = [
                (.571,-.023,.557,.008), (.603,-.030,.559,.015),
                (.679,-.024,.568,.015), (.738,-.002,.580,.012),
                (.777,.023,.591,.005),
            ]
            for label, finish, offset, margin, span in [
                ("Front indicator seat", DARK, .003, .006, 1.0),
                ("Front amber indicator", amber, -.007, 0, .95),
            ]:
                profile_loft(label, [
                    [(side*(.674+(x-.674)*span),-end+y+offset+depth,z+(height+margin)*rise)
                     for depth,rise in [(.017,-.65),(.007,-1),(-.006,-.72),
                                        (-.006,.70),(.006,1),(.017,.65)]]
                    for x,y,z,height in indicator_stations
                ],finish,root)
        else:
            box("Headlamp",side*width*.68,-end-.02,belt*.72,width*.40,.065,.18,HEADLAMP)
        if key=="classic_estate":
            box("Six-cell lamp gasket",side*.605,end+.018,.725,.405,.075,.226,RUBBER,.017)
            for row,finishes in enumerate([(RED_LAMP,RED_LAMP,RED_LAMP),(RED_LAMP,reverse,amber)]):
                for column,finish in enumerate(finishes):
                    x=side*(.478+column*.127)
                    box("Rear lamp cell",x,end+.062,.674+row*.102,.122,.029,.094,finish,.008)
            box("Bumper quarter return",side*.819,end-.16,.435,.103,.42,.154,RUBBER,.024)
        elif key=="sport_sedan":
            box("Rear light cluster seal",side*.57,end+.018,.708,.468,.078,.203,RUBBER,.018)
            clear_lens=material("Reverse lamp coupe",(.77,.80,.74),.15,.18)
            for x,w,finish in [(.399,.105,clear_lens),(.544,.175,RED_LAMP),(.715,.151,amber)]:
                label = "Rear indicator lens" if finish == amber else "Rear lamp upper lens"
                box(label,side*x,end+.062,.755,w,.032,.075,finish,.007)
            box("Rear lamp stop lens",side*.57,end+.062,.661,.443,.032,.088,RED_LAMP,.009)
        elif key == "classic_fastback":
            # Crown the indicator over the stop lens and the lower reflector.
            x = side*.55
            def optic(label, points, finish, layers):
                rings = [[(x+u*scale,end+depth,.636+v*scale) for u,v in points]
                         for depth,scale in layers]
                profile_loft(label,rings,finish,root,unwrap=True)

            outline = [(-.081,-.022),(-.079,-.067),(-.067,-.089),(-.039,-.1),
                       (0,-.103),(.039,-.1),(.067,-.089),(.079,-.067),(.081,-.022),
                       (.077,.024),(.066,.054),(.048,.078),(.026,.096),(0,.102),
                       (-.026,.096),(-.048,.078),(-.066,.054),(-.077,.024)]
            optic("Rear combination lamp housing",outline,RUBBER,
                  [(-.082,1.10),(.022,1.10),(.032,1.04)])
            optic("Rear lamp bezel",outline,METAL,[(.028,1.025),(.039,1.01)])
            layers = [(.036,.99),(.054,.95),(.059,.9)]
            optic("Rear indicator lens",outline[9:],amber,layers)
            optic("Ruby tail lens",[(-.081,-.022),(-.054,-.022),(-.016,-.038),
                  (.016,-.038),(.054,-.022),(.081,-.022),(.077,.021),(-.077,.021)],RED_LAMP,layers)
            reflector = material("Fastback ruby reflector",(.45,.009,.006),.03,.28)
            optic("Rear reflector",outline[:9]+[(.054,-.026),(.016,-.042),(-.016,-.042),
                  (-.054,-.026)],reflector,layers)
            for dx in (-.058,.058):
                box("Lamp fixing",x+dx,end+.059,.627,.009,.005,.009,METAL,.002)
            box("Reverse light gasket",x,end+.004,.467,.112,.060,.054,RUBBER,.009)
            box("Reversing lens",x,end+.036,.467,.095,.013,.036,reverse_glass,.005)
        elif key == "electric_sedan":
            # The light wraps onto the quarter panel and tapers toward the boot.
            rear_stations = [
                (.363,.028,.665,.019), (.420,.041,.665,.045),
                (.558,.048,.678,.062), (.705,.027,.701,.056),
                (.797,-.018,.716,.041), (.846,-.080,.723,.016),
            ]

            def rear_lamp(label, stations, finish, depth, margin=0, span=1.0):
                profile_loft(label, [
                    [(side*(.6045+(x-.6045)*span),end+y+depth+dy,z+(height+margin)*dz)
                     for dy,dz in [(-.012,-.64),(.003,-1),(.010,-.61),
                                   (.010,.59),(.003,1),(-.012,.66)]]
                    for x,y,z,height in stations
                ],finish,root)

            rear_lamp("Teslo rear lamp gasket",rear_stations,RUBBER,-.007,.008)
            rear_lamp("Ruby tail lens",rear_stations,
                      material("Tail lamp Teslo ruby glass",(.56,.015,.023),.18,.23),.008,span=.97)
            rear_lamp("Rear indicator lens", [
                (.633,.055,.719,.010), (.674,.052,.725,.014),
                (.738,.029,.735,.012), (.771,.009,.741,.006),
            ],amber,.006)
            rear_lamp("Reversing lens", [
                (.439,.057,.647,.006), (.470,.060,.648,.011),
                (.548,.062,.654,.011), (.579,.061,.657,.006),
            ],material("Reverse lamp Teslo glass",(.68,.73,.77),.14,.23),.006)
        else:
            box("Ruby tail lens",side*width*.66,end+.025,belt*.73,width*.44,.07,.12,RED_LAMP)
            box("Amber lens",side*width*.84,end+.03,belt*.75,.07,.07,.09,amber)
    for y in [-end,end]:
        if key=="classic_estate" and y>0:
            box("Rear impact bumper",0,y+.052,.435,1.72,.21,.158,RUBBER,.030)
            box("Bumper bright edge",0,y+.115,.512,1.62,.045,.019,METAL,.007)
            box("Boot trailing edge",0,y-.027,.907,1.46,.12,.034,paint,.012)
            box("Number plate gasket",0,y+.012,.692,.54,.028,.15,RUBBER,.009)
            box("Registration plate",0,y+.031,.692,.504,.013,.116,white,.006)
            plate=text_obj("Registration lettering","SJO 240",(.165,y+.039,.657),.09,DARK,root=root,flat=True)
            plate.rotation_euler=(math.pi/2,0,math.pi)
            box("Boot release",0,y+.03,.804,.098,.040,.028,METAL,.009)
        elif key=="sport_sedan" and y>0:
            bumper=[]
            for x in [-.85,-.83,-.78,-.67,0,.67,.78,.83,.85]:
                setback=.14*(abs(x)/.85)**12
                bumper.append([(x,y+dy-setback,z) for dy,z in
                               [(-.16,.27),(.050,.28),(.097,.342),(.123,.475),
                                (.104,.518),(.055,.534),(-.15,.519)]])
            profile_loft("Wraparound rear apron",bumper,paint,root)
            rub_strip = []
            for section in bumper[1:-1]:
                x = section[3][0]
                crest = section[3][1]
                end_taper = .75 if abs(x) > .82 else 1.0
                rub_strip.append([
                    (x, crest + depth * end_taper, .471 + height * end_taper)
                    for depth, height in [
                        (-.012, -.022), (.010, -.022), (.018, -.014), (.018, .013),
                        (.010, .022), (-.012, .022),
                    ]
                ])
            profile_loft("BWM wraparound rear rub strip", rub_strip, RUBBER, root, unwrap=True)
            box("Rear plate surround",0,y+.019,.694,.591,.041,.164,DARK,.014)
            box("Rear number plate",0,y+.047,.694,.504,.013,.113,white,.006)
            plate=text_obj("Coupe registration","SJO 030",(.151,y+.055,.665),.082,DARK,root=root,flat=True)
            plate.rotation_euler=(math.pi/2,0,math.pi)
            for x in [.515,.604]:
                pipe=cylinder("Tailpipe rolled rim",(x,y+.043,.238),.042,.134,METAL,False,24,root)
                pipe.rotation_euler.x=math.pi/2
                bore=cylinder("Exhaust opening",(x,y+.112,.238),.034,.006,DARK,False,24,root)
                bore.rotation_euler.x=math.pi/2
        elif key == "classic_fastback":
            outward = math.copysign(1,y)
            profile = [(-.078,.314),(.035,.304),(.063,.320),(.067,.341),
                       (.067,.392),(.051,.416),(.022,.424),(-.078,.412)]
            sections = []
            for x in (-.759,-.750,-.716,-.65,-.54,-.375,0,.375,.54,.65,.716,.750,.759):
                corner = (abs(x)/.759)**6
                section_height = 1.0 - .20*corner
                sections.append([(x, y+outward*(depth-(.142 if y > 0 else .223)*corner),
                                  .36+(z-.36)*section_height) for depth,z in profile])
            profile_loft("Saav wraparound bumper",sections,RUBBER,root)
        elif key == "electric_sedan" and y < 0:
            profile = [(-.093,.220),(.017,.214),(.052,.248),(.081,.345),
                       (.078,.412),(.046,.453),(-.012,.467),(-.095,.440)]
            sections = []
            for step in range(41):
                u = (step - 20) / 20
                corner = abs(u)**6
                sections.append([
                    (.914*u, y-depth+.188*corner, .34+(z-.34)*(1-.21*corner))
                    for depth,z in profile
                ])
            profile_loft("Teslo wraparound front bumper",sections,paint,root)

            # Dark lower insert follows the bow rather than protruding at the corners.
            intake = []
            for step in range(33):
                u = (step - 16) / 16
                taper = 1 - .73*abs(u)**8
                setback = .036*abs(u)**3
                intake.append([
                    (.645*u, y-depth-.018+setback, .303+(z-.303)*taper)
                    for depth,z in [(.045,.259),(.056,.250),(.070,.257),(.084,.295),
                                    (.088,.330),(.079,.349),(.054,.352)]
                ])
            profile_loft("Teslo lower intake insert",intake,DARK,root)
            # Follow the same bowed and tapered surface as the lower insert.
            # Seat each continuous blade 2 mm into its supporting panel.
            for edge, fraction in [(2,.68),(3,.66)]:
                rings = []
                for section in intake[2:-2]:
                    base = Vector(section[edge]).lerp(Vector(section[edge+1]),fraction)
                    rings.append([base+Vector((0,depth,rise)) for depth,rise in [
                        (.002,-.004),(-.006,-.004),(-.008,-.002),
                        (-.008,.002),(-.006,.004),(.002,.004)]])
                profile_loft("Lower intake horizontal rib",rings,RUBBER,root,unwrap=True)
        elif key == "electric_sedan":
            # Wrap the painted bumper and its lower insert around the rear quarters.
            rear_profile = [
                (-.086,.218),(.010,.214),(.043,.245),(.063,.303),
                (.060,.392),(.034,.438),(-.012,.451),(-.081,.431),
            ]
            sections = []
            for step in range(49):
                u = (step - 24) / 24
                corner = abs(u)**8
                sections.append([
                    (.862*u, y+depth-.123*corner, .34+(z-.34)*(1-.34*corner))
                    for depth,z in rear_profile
                ])
            profile_loft("Teslo wraparound rear bumper",sections,paint,root)
            diffuser = []
            for step in range(41):
                u = (step - 20) / 20
                taper = 1 - .7*abs(u)**8
                diffuser.append([
                    (.674*u,y+depth-.018*abs(u)**4,.279+(z-.279)*taper)
                    for depth,z in [(.028,.242),(.060,.237),(.070,.259),
                                    (.077,.291),(.070,.309),(.048,.318)]
                ])
            profile_loft("Teslo rear lower valance",diffuser,RUBBER,root)
            reflector = material("Teslo passive reflector",(.41,.012,.022),.13,.24)
            for side in (-1, 1):
                # Follow the same sweep as the painted bumper above the lower insert.
                for name, finish, inset in (
                    ("Rear reflector surround", DARK, False),
                    ("Rear reflector glass", reflector, True),
                ):
                    rings = []
                    for step in range(25):
                        t = step / 24
                        x = (.482 + .245*t) if inset else (.468 + .273*t)
                        corner = (x / .862)**8
                        depth = y + .062 - .123*corner
                        center = .338 + .015*t*t
                        height = (.014 if inset else .023) * (.58 + .42*math.sin(math.pi*t))
                        lip = .011 + (.002 if step % 2 else 0) if inset else .005
                        rings.append([
                            (side*x, depth+dy, center+height*dz)
                            for dy,dz in (
                                ((-.002,-.82), (lip-.003,-1), (lip,-.65),
                                 (lip,.65), (lip-.003,1), (-.002,.82)) if inset else
                                ((-.010,-.88), (.002,-1), (lip,-.77),
                                 (lip,.77), (.002,1), (-.010,.88))
                            )
                        ])
                    profile_loft(name, rings, finish, root, unwrap=True)
        elif key == "sport_sedan":
            # Keep the brake ducts on a flat face, then turn the lip into each wing.
            half = [(.653, .000, 0), (.733, .009, 15), (.783, .037, 42),
                    (.799, .091, 76), (.803, .213, 89)]
            sections = []
            for side, stations in ((-1, reversed(half)), (1, half)):
                for x, setback, angle in stations:
                    outward = math.sin(math.radians(angle))
                    forward = math.cos(math.radians(angle))
                    sections.append([
                        (side*(x+depth*outward), y+setback-depth*forward, z)
                        for depth, z in [(-.048,.231), (.056,.231), (.072,.244),
                                         (.072,.259), (.067,.274), (.072,.408),
                                         (.066,.431), (.044,.447), (-.044,.447)]
                    ])
            profile_loft("Bumper", sections, paint, root, unwrap=True)
        else:
            box("Bumper",0,y,.36,width*1.96,.13,.13,RUBBER)
    if key == "classic_estate":
        exhaust_steel = material("Estate aluminised exhaust steel", (.32,.35,.36), .65,.48)
        # The rear silencer lies across the car; the tailpipe curves around its left end.
        silencer_rings = [
            [(x,end-.43+depth*math.cos(angle),.139+height*math.sin(angle))
             for angle in (math.tau*i/28 for i in range(28))]
            for x,depth,height in ((-.455,.082,.043),(-.444,.111,.056),
                (-.426,.107,.053),(.255,.107,.053),(.274,.111,.056),(.285,.082,.043))
        ]
        profile_loft("Estate transverse rear silencer",silencer_rings,exhaust_steel,root,unwrap=True)
        for x in (-.335,.169):
            box("Estate rear silencer hanger",x,end-.43,.195,.026,.067,.044,RUBBER,.006)
        tail_stations = [
            (-.438,-.445,.145,.028),(-.484,-.407,.145,.028),
            (-.537,-.319,.144,.028),(-.557,-.199,.142,.028),
            (-.555,.012,.137,.028),(-.555,.022,.137,.026),
            (-.555,.022,.137,.021),(-.555,-.103,.139,.021),
        ]
        tail = profile_loft("Estate curved tailpipe with rolled lip", [
            [(x+radius*math.cos(angle),end+y,z+radius*math.sin(angle))
             for angle in (math.tau*i/28 for i in range(28))]
            for x,y,z,radius in tail_stations
        ], exhaust_steel,root,unwrap=True)
        tail.data.materials.append(DARK)
        for face in tail.data.polygons:
            if 6*28 <= face.index < 7*28 or face.index == len(tail.data.polygons)-1:
                face.material_index = 1

    if key == "classic_fastback":
        # Follow the panel crown with a narrow closed service-hatch shut line.
        outline_xy = [(-.215,-1.80), (.215,-1.80), (.240,-1.75), (.240,-1.26),
                      (.205,-1.216), (-.205,-1.216), (-.240,-1.26), (-.240,-1.75)]
        hatch_vertices = []
        hatch_faces = []
        for i, (x, y) in enumerate(outline_xy):
            end_x, end_y = outline_xy[(i+1) % len(outline_xy)]
            for step in range(10):
                fraction = step/10
                px = x+(end_x-x)*fraction
                py = y+(end_y-y)*fraction
                for inset in (.994, 1.006):
                    hit, location, normal, _ = body.ray_cast((px*inset,-1.51+(py+1.51)*inset,2.1),(0,0,-1))
                    if not hit:
                        raise ValueError("Service hatch left the bonnet surface")
                    hatch_vertices.append(location + normal*.0025)
        for i in range(0,len(hatch_vertices),2):
            following = (i+2) % len(hatch_vertices)
            hatch_faces.append((i,i+1,following+1,following))
        hatch_mesh = bpy.data.meshes.new("Bonnet service hatch seam")
        hatch_mesh.from_pydata(hatch_vertices,[],hatch_faces)
        hatch_mesh.materials.append(DARK)
        hatch_uv = hatch_mesh.uv_layers.new(name="Bonnet seam strip")
        for face in hatch_mesh.polygons:
            for loop, (u,v) in zip(face.loop_indices, ((0,0),(0,1),(1,1),(1,0))):
                hatch_uv.data[loop].uv = ((face.index+u)/len(hatch_faces),v)
        hatch = bpy.data.objects.new("Bonnet service hatch seam",hatch_mesh)
        bpy.context.collection.objects.link(hatch)
        hatch.parent = root
        outline = [(-.340,.748),(.340,.748),(.368,.699),(.357,.445),
                   (.310,.406),(-.310,.406),(-.357,.445),(-.368,.699)]
        seam = bpy.data.curves.new("Saav boot shut line","CURVE")
        seam.dimensions = "3D"
        seam.bevel_depth = .003
        seam.bevel_resolution = 2
        trace = seam.splines.new("POLY")
        segments = 16
        trace.points.add(len(outline)*segments-1)
        trace.use_cyclic_u = True
        for edge,(start_x,start_z) in enumerate(outline):
            end_x,end_z = outline[(edge+1) % len(outline)]
            for step in range(segments):
                t = step/segments
                x,z = start_x+(end_x-start_x)*t, start_z+(end_z-start_z)*t
                hit,surface,normal,_ = body.ray_cast((x,end+.3,z),(0,-1,0))
                point = surface + normal*.002 if hit else Vector((x,end,z))
                trace.points[edge*segments+step].co = (*point,1)
        seam.materials.append(DARK)
        trim = bpy.data.objects.new("Saav boot shut line",seam)
        bpy.context.collection.objects.link(trim)
        trim.parent = root
        hit, cap_surface, cap_normal, _ = body.ray_cast((1.1,1.58,.746),(-1,0,0))
        if not hit:
            raise ValueError("Fuel filler cap left the rear quarter surface")
        for label, radius, depth, offset, finish in (
            ("Saav fuel cap seal", .061, .031, .002, RUBBER),
            ("Saav fuel cap rim", .052, .023, .017, METAL),
            ("Saav fuel cap face", .043, .011, .026, paint),
            ("Saav filler lock", .012, .008, .034, METAL),
        ):
            cap = cylinder(label,cap_surface+cap_normal*offset,radius,depth,finish,False,32,root)
            cap.rotation_euler = cap_normal.to_track_quat("Z", "Y").to_euler()
        box("Saav boot release gasket",0,end+.012,.635,.135,.027,.041,RUBBER,.009)
        box("Saav boot release handle",0,end+.029,.639,.105,.023,.019,METAL,.006)
        lock = cylinder("Saav boot lock",(0,end+.027,.622),.009,.012,METAL,False,16,root)
        lock.rotation_euler.x = math.pi/2
        # The rolled seams and clamp use the same surface as the shell.
        # This gives the metal band a raised edge without overlapping facets.
        silencer_profile = [
            (-.422,.089,.036), (-.410,.115,.049), (-.403,.121,.053),
            (-.396,.121,.053), (-.389,.116,.048), (-.183,.116,.048),
            (-.179,.122,.054), (-.150,.122,.054), (-.146,.116,.048),
            (-.086,.116,.048), (-.078,.121,.053), (-.070,.121,.053),
            (-.064,.115,.049), (-.054,.089,.036),
        ]
        exhaust_height = .142
        silencer_rings = [
            [(-.460 + width*math.cos(angle), end+y, exhaust_height + height*math.sin(angle))
             for angle in (math.tau*i/32 for i in range(32))]
            for y,width,height in silencer_profile
        ]
        silencer = profile_loft("Saav silencer with mounting band", silencer_rings, DARK, root, unwrap=True)
        silencer.data.materials.append(METAL)
        for face in silencer.data.polygons:
            y = face.center.y - end
            if -.183 < y < -.146 or -.410 < y < -.389 or -.086 < y < -.064:
                face.material_index = 1
            if len(face.vertices) == 32:
                face.use_smooth = False
        outlet_profile = [(-.144,.034),(.062,.034),(.125,.033),(.134,.028),
                          (.125,.022),(-.144,.022)]
        steps = 32
        vertices = []
        for y,radius in outlet_profile:
            for step in range(steps):
                angle = math.tau*step/steps
                vertices.append((-.460+radius*math.cos(angle), end+y,
                                 exhaust_height+.003+radius*math.sin(angle)))
        faces = []
        for ring in range(len(outlet_profile)):
            following = (ring+1) % len(outlet_profile)
            for step in range(steps):
                neighbor = (step+1) % steps
                faces.append((ring*steps+step,following*steps+step,
                              following*steps+neighbor,ring*steps+neighbor))
        exhaust_mesh = bpy.data.meshes.new("Saav rolled exhaust pipe")
        exhaust_mesh.from_pydata(vertices,[],faces)
        exhaust_mesh.update()
        exhaust_mesh.materials.append(METAL)
        exhaust_mesh.materials.append(DARK)
        for face in exhaust_mesh.polygons:
            face.use_smooth = True
            if face.index >= 4*steps:
                face.material_index = 1
        exhaust = bpy.data.objects.new("Saav exhaust outlet",exhaust_mesh)
        bpy.context.collection.objects.link(exhaust)
        exhaust.parent = root
        blue = material("Saav registration country blue",(.025,.106,.43),.06,.40)
        for outward, height, offset in [(-1,.360,.079),(1,.464,.039)]:
            y = outward*(end+offset)
            box("Saav plate gasket",0,y,height,.510,.034,.120,RUBBER,.010)
            plate_name = "Rear registration plate" if outward > 0 else "Saav front number plate"
            box(plate_name,0,y+outward*.021,height,.478,.012,.105,white,.006)
            box("Saav plate country band",outward*.211,y+outward*.029,height,
                .039,.004,.092,blue,.003)
            for text, x, z, size, finish in [
                ("SJO 097",.150,-.025,.073,DARK),("S",.216,-.030,.022,white),
            ]:
                glyph = text_obj("Saav plate "+text,text,(outward*x,y+outward*(.0325 if text == "S" else .0285),height+z),
                                 size,finish,root=root,flat=True)
                glyph.rotation_euler = (math.pi/2,0,math.pi if outward > 0 else 0)
                flat_lettering_uv(glyph)
            for x in (-.161,.161):
                screw = cylinder("Saav plate screw",(x,y+outward*.032,height+.038),
                                 .006,.007,METAL,False,12,root)
                screw.rotation_euler.x = math.pi/2
        lamp_y = end + .080
        box("Saav plate lamp gasket",0,lamp_y-.021,.543,.133,.026,.043,RUBBER,.007)
        box("Saav plate lamp chrome housing",0,lamp_y,.544,.124,.058,.035,METAL,.009)
        lens_finish = material("Saav plate lamp opal glass",(.72,.76,.76),.10,.28)
        box("Rear plate lamp diffuser",0,lamp_y+.007,.524,.096,.037,.008,lens_finish,.002)
    if key!="electric_sedan":
        box("Grille",0,-end-.033,belt*.74,width*.91,.05,.22,DARK)
        if key=="classic_estate":
            grille_y = -end - .083
            box("Volva grille badge",0,grille_y,.735,.19,.025,.14,DARK,.009)
        elif key=="sport_sedan":
            # Fixed grille parts share three finishes. Keep the rounded outer
            # frames and use a single chamfer on the narrow bars.
            bright, inserts, uprights = [], [], []
            for centre_x in (-.09, .09):
                bright.append(box("Twin grille surround", centre_x, -end-.071, belt*.74,
                                  .15, .035, .20, METAL, .016))
                inserts.append(box("Twin grille recessed insert", centre_x, -end-.090,
                                   belt*.74, .119, .009, .164, RUBBER, .010))
                for offset in (-.041, -.021, 0, .021, .041):
                    uprights.append(cube("Twin grille upright",
                                         (centre_x+offset, -end-.099, belt*.74),
                                         (.008, .014, .142), DARK, .002, root, bevel_segments=1))
            for i in range(4):
                bright.append(cube("Grille slat", (0, -end-.065, belt*.65+i*.043),
                                   (width*.83, .018, .011), METAL, .002, root, bevel_segments=1))
            for group in (bright, inserts, uprights):
                with bpy.context.temp_override(active_object=group[0], selected_editable_objects=group):
                    bpy.ops.object.join()
        if key == "classic_fastback":
            box("Saav grille backing",0,-end-.034,.657,.669,.075,.225,DARK,.020)
            for z in (.554,.761):
                box("Grille bright trim",0,-end-.079,z,.656,.022,.016,METAL,.005)
            for i in range(5):
                box("Grille slat",0,-end-.078,.574+i*.037,.621,.019,.012,METAL,.003)
            box("Saav grille emblem backing",0,-end-.094,.677,.14,.025,.063,DARK,.006)
        elif key != "sport_sedan":
            for i in range(4):
                box("Grille slat",0,-end-.065,belt*.65+i*.043,width*.83,.018,.011,METAL,.002)
    else:
        for y in [-end-.003, end+.003]:
            z = .649 if y < 0 else .723
            box("Teslo emblem backing",0,y,z,.102,.016,.062,DARK,.011)
    if key == "electric_sedan":
        for side_name,x in [("left",-.297),("right",.461)]:
            hit, surface, normal, _ = body.ray_cast((x,-1.335,1.25),(0,0,-1))
            if not hit:
                raise RuntimeError("Teslo wiper spindle misses the cowl")
            box("Wiper spindle mounting gasket",*surface,.048,.039,.008,RUBBER,.002)
            spindle_at = surface + normal*.010
            spindle = cylinder(f"Windscreen wiper spindle {side_name}",spindle_at,
                               .017,.016,RUBBER,False,20,root)
            spindle.rotation_euler = Vector((0,-.40,.68)).to_track_quat("Z","Y").to_euler()
            blade_start = Vector((x-.390,-1.285,.934))
            blade_end = Vector((x-.040,-1.317,.915))
            bar(f"Windscreen wiper rubber edge {side_name}",blade_start,blade_end,.008,RUBBER)
            rail_offset = Vector((0,-.007,.004))
            bar(f"Windscreen wiper blade rail {side_name}",blade_start+rail_offset,
                blade_end+rail_offset,.009,DARK)
            # Raise the arm above the rail at their connector.
            connector_lift = Vector((0,0,.005))
            bar(f"Windscreen wiper arm {side_name}",spindle_at + connector_lift,
                blade_start.lerp(blade_end,.54)+rail_offset+connector_lift,.012,DARK)

        hood = bpy.data.curves.new("Teslo bonnet shut line","CURVE")
        hood.dimensions = "3D"
        hood.bevel_depth = .0021
        hood.bevel_resolution = 1
        # Trace one half from the nose to the cowl, then mirror at the centre.
        half = []
        for step in range(17):
            t = step/16
            half.append((.508*t, -2.388+.074*t*t))
        for step in range(1,33):
            t = step/32
            half.append((.508+.216*t+.024*math.sin(math.pi*t), -2.314+.991*t))
        for step in range(1,17):
            t = 1-step/16
            half.append((.724*t, -1.38+.057*t*t))
        outline = half + [(-x,y) for x,y in reversed(half[1:-1])]
        contour = hood.splines.new("POLY")
        contour.points.add(len(outline)-1)
        contour.use_cyclic_u = True
        for point,(x,y) in zip(contour.points,outline):
            hit,surface,normal,_ = body.ray_cast((x,y,1.25),(0,0,-1))
            if not hit:
                raise RuntimeError("Teslo bonnet seam misses the upper panel")
            point.co = (*(surface + normal*.0014),1)
        hood.materials.append(RUBBER)
        hood_seam = bpy.data.objects.new(hood.name,hood)
        bpy.context.collection.objects.link(hood_seam)
        hood_seam.parent = root
        for x in (-.285,.285):
            nozzle_y = -1.435
            hit,surface,normal,_ = body.ray_cast((x,nozzle_y,1.25),(0,0,-1))
            if not hit:
                raise RuntimeError("Teslo washer nozzle misses the bonnet")
            gasket = box("Teslo washer nozzle seal",*surface,.035,.039,.006,RUBBER,.002)
            nozzle = box("Teslo washer nozzle",*(surface+normal*.007),.023,.029,.012,DARK,.004)
            for part in (gasket,nozzle):
                part.rotation_euler = normal.to_track_quat("Z","Y").to_euler()

        seam = bpy.data.curves.new("Teslo boot shut line","CURVE")
        seam.dimensions = "3D"
        seam.bevel_depth = .0026
        seam.bevel_resolution = 2
        trace = seam.splines.new("POLY")
        trace.points.add(127)
        trace.use_cyclic_u = True
        for step, point in enumerate(trace.points):
            angle = math.tau*step/128
            x = .334 * math.copysign(abs(math.cos(angle))**.36,math.cos(angle))
            z = .624 + .172 * math.copysign(abs(math.sin(angle))**.36,math.sin(angle))
            hit, surface, normal, _ = body.ray_cast((x,end+.3,z),(0,-1,0))
            if not hit:
                raise RuntimeError("Teslo boot seam missed the rear panel")
            point.co = (*(surface + normal*.001),1)
        seam.materials.append(DARK)
        boot_seam = bpy.data.objects.new("Teslo boot shut line",seam)
        bpy.context.collection.objects.link(boot_seam)
        boot_seam.parent = root
        box("Teslo boot release gasket",0,end+.007,.652,.138,.016,.031,RUBBER,.008)
        box("Teslo boot release",0,end+.018,.652,.111,.013,.018,DARK,.005)

        plate_enamel = material("Teslo registration enamel",(.88,.91,.93),.08,.31)
        country_blue = material("Teslo plate blue",(.024,.13,.48),.06,.30)
        plate_lens = material("Teslo plate lamp glass",(.72,.76,.76),.10,.24)
        for outward, height in [(-1,.508),(1,.541)]:
            plate_name = "Front registration plate" if outward < 0 else "Rear registration plate"
            y = outward * end
            box("Teslo plate holder",0,y+outward*.012,height,.518,.025,.121,RUBBER,.008)
            box(plate_name,0,y+outward*.029,height,.498,.011,.106,plate_enamel,.005)
            box("Registration country band",outward*.222,y+outward*.036,height,
                .041,.003,.098,country_blue,.002)
            for label, x, bottom, size, finish in [
                ("S",-.231,-.028,.025,white),
                ("SJZ 315",-.149,-.029,.079,DARK),
            ]:
                letters = text_obj("Teslo plate lettering",label,(-outward*x,y+outward*(.039 if label == "S" else .036),height+bottom),
                                   size,finish,root=root,flat=True)
                letters.rotation_euler = (math.pi/2,0,math.pi if outward > 0 else 0)
                flat_lettering_uv(letters)
        for x in (-.143,.143):
            box("Rear plate lamp housing",x,end+.019,.617,.083,.034,.027,DARK,.005)
            box("Rear plate lamp diffuser",x,end+.040,.607,.066,.012,.010,plate_lens,.002)
    if key == "classic_fastback":
        # Keep the seven disconnected lengths in two shared material surfaces.
        bpy.ops.object.select_all(action="DESELECT")
        for strip in mouldings:
            strip.select_set(True)
        bpy.context.view_layer.objects.active = mouldings[0]
        bpy.ops.object.join()
        badge_height = .582
        box("Saav rear badge bezel", 0, end+.007, badge_height,
            .221, .023, .048, METAL, .005)
        box("Saav rear badge enamel", 0, end+.019, badge_height,
            .208, .006, .037, DARK, .002)
    if key=="sport_sedan":
        # Project the thin flap joint onto the finished quarter panel.
        outline = [(1.545,.839),(1.702,.839),(1.715,.847),(1.715,.893),
                   (1.704,.902),(1.545,.902),(1.534,.893),(1.534,.849)]
        surface = body.evaluated_get(bpy.context.evaluated_depsgraph_get())
        vertices, faces = [], []
        for index, (y,z) in enumerate(outline):
            end_y, end_z = outline[(index+1)%len(outline)]
            for step in range(8):
                sample_y = y+(end_y-y)*step/8
                sample_z = z+(end_z-z)*step/8
                for inset in (.976,1.024):
                    hit, point, normal, _ = surface.ray_cast(
                        (1.2,1.625+(sample_y-1.625)*inset,.870+(sample_z-.870)*inset),(-1,0,0))
                    if not hit:
                        raise ValueError("Fuel flap left the BWM rear quarter")
                    vertices.append(point+normal*.002)
        for index in range(0,len(vertices),2):
            following = (index+2)%len(vertices)
            faces.append((index,index+1,following+1,following))
        flap_seam = bpy.data.meshes.new("BWM fuel flap seam")
        flap_seam.from_pydata(vertices,[],faces)
        flap_seam.materials.append(DARK)
        flap = bpy.data.objects.new("BWM fuel flap seam",flap_seam)
        bpy.context.collection.objects.link(flap)
        flap.parent = root
        for side in [-1,1]:
            feet=[]
            for z,y,d,w in [(belt-.063,end-.16,.168,.069),(belt-.042,end-.16,.139,.047),
                             (belt+.097,end-.13,.096,.035),(belt+.132,end-.13,.129,.050)]:
                feet.append([(side*.61+x*w,y+v*d,z) for x,v in [(-1,-.5),(1,-.5),(1,.5),(-1,.5)]])
            profile_loft("Swept spoiler pedestal",feet,paint,root)
        wing=[]
        for x in [-.78,-.755,-.61,0,.61,.755,.78]:
            section_scale=1.0-.30*(abs(x)/.78)**4
            wing.append([(x,end-.13+y*section_scale,belt+.125+z*section_scale+.009*(abs(x)/.78)**2)
                         for y,z in [(-.112,.011),(-.101,.026),(-.046,.034),(.032,.033),
                                     (.106,.045),(.111,.025),(.032,.009),(-.071,.0),(-.104,.002)]])
        profile_loft("Cambered boot spoiler",wing,paint,root)
    if bus:
        for side in [-1,1]:
            box("White waist stripe",side*width,0,.87,.03,length*.96,.15,white)
        for y in [-3.6,.3,3.5]:
            for off in [-.25,.25]: box("Passenger door",-width-.025,y+off,1.36,.035,.46,2.03,DARK)
        box("Destination board",0,-end-.03,2.68,1.75,.08,.34,DARK)
        box("Roof ventilation",0,0,3.10,1.5,3,.22,white)
    if key == "electric_sedan":
        carpet = material("Teslo cabin carpet", (.034,.038,.042), 0,.91)
        leather = material("Teslo graphite upholstery", (.072,.080,.086), 0,.64)
        cavity = box("Teslo cabin cavity tool",0,.055,.825,1.49,2.26,1.10,carpet,.088)
        cut = body.modifiers.new("Open Teslo passenger compartment","BOOLEAN")
        cut.object = cavity
        cut.operation = "DIFFERENCE"
        cut.material_mode = "TRANSFER"
        bpy.context.view_layer.objects.active = body
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cavity,do_unlink=True)

        box("Teslo carpeted floor",0,.055,.305,1.42,2.16,.045,carpet,.016)
        box("Teslo dashboard",0,-.979,.876,1.54,.32,.153,DARK,.044)
        box("Teslo dashboard satin trim",0,-.807,.854,1.38,.025,.037,METAL,.010)
        display = box("Teslo centre touchscreen",0,-.778,.870,.341,.038,.203,DARK,.011)
        display.rotation_euler.x = -.20
        screen = box("Teslo screen glass",0,-.757,.871,.317,.017,.177,glass,.005)
        screen.rotation_euler.x = display.rotation_euler.x
        box("Teslo centre console",0,-.248,.433,.237,.89,.220,DARK,.046)
        for x in (-.40,.40):
            box("Teslo seat rails",x,-.078,.352,.39,.45,.053,DARK,.014)
            box("Teslo front seat cushion",x,-.078,.446,.459,.492,.143,leather,.049)
            back = box("Teslo front backrest",x,.140,.713,.445,.138,.48,leather,.047)
            back.rotation_euler.x = -.17
            box("Teslo front headrest",x,.185,1.008,.229,.109,.137,leather,.037)
            box("Teslo door liner",x/.40*.747,.055,.652,.064,2.12,.334,DARK,.023)
            box("Teslo front armrest",x/.40*.707,-.338,.689,.113,.58,.071,leather,.021)
        box("Teslo rear bench cushion",0,.773,.446,1.38,.475,.143,leather,.047)
        rear_back = box("Teslo rear bench backrest",0,1.055,.687,1.38,.147,.410,leather,.046)
        rear_back.rotation_euler.x = -.16
        for x in (-.40,0,.40):
            box("Teslo rear headrest",x,1.088,.924,.228,.105,.116,leather,.029)
        wheel_center = Vector((.40,-.503,.922))
        wheel_tilt = math.radians(-68)
        bpy.ops.mesh.primitive_torus_add(major_segments=40,minor_segments=12,
            major_radius=.132,minor_radius=.014,location=wheel_center,rotation=(wheel_tilt,0,0))
        rim = bpy.context.object
        rim.name = "Teslo steering rim"
        rim.parent = root
        rim.data.materials.append(RUBBER)
        for face in rim.data.polygons:
            face.use_smooth = True
        hub = box("Teslo steering wheel hub",*wheel_center,.121,.046,.079,DARK,.018)
        hub.rotation_euler.x = wheel_tilt + math.pi / 2
        for direction in (math.radians(16), math.radians(164), math.radians(270)):
            spoke_x, rise = math.cos(direction), math.sin(direction)
            spoke_start = wheel_center + Vector((spoke_x*.041,-rise*.015,rise*.041))
            spoke_end = wheel_center + Vector((spoke_x*.128,-rise*.052,rise*.128))
            if rise < 0:
                spoke_start += (spoke_start - spoke_end).normalized() * .015
            bar("Teslo steering spoke",spoke_start,spoke_end,.019,DARK)
        bar("Teslo steering column",wheel_center,(.40,-.816,.824),.038,DARK)
        # Unwrap the final body triangles so the wheel opening bevels have UVs.
        bpy.context.view_layer.objects.active = body
        triangles = body.modifiers.new("Body export triangles", 'TRIANGULATE')
        triangles.keep_custom_normals = True
        for modifier in list(body.modifiers):
            bpy.ops.object.modifier_apply(modifier=modifier.name)
        # Collapse sub-micrometre splits left where the Boolean met the shell.
        bpy.ops.object.select_all(action="DESELECT")
        body.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.remove_doubles(threshold=.000001)
        bpy.ops.object.mode_set(mode="OBJECT")
        while body.data.uv_layers:
            body.data.uv_layers.remove(body.data.uv_layers[0])
    if key == "classic_estate":
        cabin_carpet = material("Estate charcoal cabin carpet", (.038,.041,.045), 0,.93)
        cavity = box("Estate cabin volume tool",0,-.045,.775,1.42,1.83,1.05,cabin_carpet,.038)
        bpy.context.view_layer.objects.active = body
        for modifier_name in [modifier.name for modifier in body.modifiers]:
            bpy.ops.object.modifier_apply(modifier=modifier_name)
        cut = body.modifiers.new("Open passenger compartment", "BOOLEAN")
        cut.operation = 'DIFFERENCE'
        cut.solver = 'EXACT'
        cut.material_mode = 'TRANSFER'
        cut.object = cavity
        bpy.ops.object.modifier_apply(modifier=cut.name)
        bpy.data.objects.remove(cavity, do_unlink=True)
        cabin_mesh = bmesh.new()
        cabin_mesh.from_mesh(body.data)
        bmesh.ops.dissolve_degenerate(cabin_mesh, dist=.0002, edges=list(cabin_mesh.edges))
        cabin_mesh.to_mesh(body.data)
        cabin_mesh.free()
        box("Estate cabin floor",0,-.046,.278,1.36,1.77,.046,cabin_carpet,.016)
        box("Estate transmission tunnel",0,-.04,.347,.216,1.53,.145,cabin_carpet,.037)
        for side in (-1, 1):
            x = side*.39
            box("Estate inner sill",side*.690,-.04,.435,.048,1.73,.30,DARK,.014)
            box("Estate front seat runner",x,-.12,.364,.33,.417,.133,DARK,.017)
            box("Estate front seat cushion",x,-.12,.46,.443,.416,.132,DARK,.047)
        box("Estate rear bench base",0,.61,.364,1.27,.421,.133,DARK,.024)
        box("Estate rear bench cushion",0,.598,.461,1.351,.439,.132,DARK,.043)
        lettering = bmesh.new()
        label_mesh = bpy.data.objects["Registration lettering"].data
        lettering.from_mesh(label_mesh)
        bmesh.ops.triangulate(lettering, faces=list(lettering.faces))
        bmesh.ops.dissolve_degenerate(lettering, dist=.0001, edges=list(lettering.edges))
        lettering.to_mesh(label_mesh)
        lettering.free()
    if key in ("sport_sedan", "classic_estate", "classic_fastback", "electric_sedan"):
        repair_uv = ("Painted bodyshell", "Registration lettering")
        parts = [part for part in root.children_recursive
                 if part.type == "MESH" and (not part.data.uv_layers or
                                             (key != "electric_sedan" and part.name in repair_uv))]
        if parts:
            bpy.ops.object.select_all(action="DESELECT")
            for part in parts:
                part.select_set(True)
            bpy.context.view_layer.objects.active = parts[0]
            bpy.ops.object.mode_set(mode="EDIT")
            bpy.ops.mesh.select_all(action="SELECT")
            bpy.ops.uv.smart_project(island_margin=.015)
            bpy.ops.object.mode_set(mode="OBJECT")
    if key == "classic_fastback":
        fastback_quarters(root, body, paint)
    if key == "sport_sedan":
        from passenger_trim_finish import prepare
        prepare()
    export_vehicle(root,key+".glb")
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/(key+".blend")))

# Running without a model key still rebuilds the entire fleet.
requested = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
if not requested or "sport_sedan" in requested:
    build("sport_sedan",4.35,.86,[-1.28,1.28],(.57,.018,.023),.93,[(-1.02,.97,.89),(-.49,1.40,.77),(.20,1.42,.76),(.69,1.40,.76),(1.30,.97,.89)])
if not requested or "classic_estate" in requested:
    build("classic_estate",4.77,.86,[-1.32,1.32],(.89,.23,.035),.99,[(-.96,1.03,.89),(-.53,1.46,.81),(.20,1.48,.80),(1.98,1.47,.81),(2.28,1.03,.89)])
if not requested or "classic_fastback" in requested:
    build("classic_fastback",4.15,.79,[-1.23,1.23],(.12,.38,.30),.90,[(-.88,.95,.88),(-.49,1.38,.76),(-.23,1.47,.73),(.28,1.48,.73),(.69,1.41,.74),(1.09,1.22,.79),(1.57,.91,.82)])
if not requested or "electric_sedan" in requested:
    build("electric_sedan",4.97,.97,[-1.48,1.48],(.82,.84,.86),.90,[(-1.31,.94,.89),(-.63,1.31,.75),(-.2,1.43,.71),(.39,1.44,.71),(.88,1.35,.74),(1.47,1.13,.78),(1.93,.93,.81)])
if not requested or "city_bus" in requested:
    build("city_bus",10.4,1.24,[-3.12,2.94],(.65,.025,.038),1.45,[(-5.2,1.50,.90),(-4.99,2.96,.94),(-3.45,2.98,.94),(-1.9,2.98,.94),(-.4,2.98,.94),(1.1,2.98,.94),(2.6,2.98,.94),(4.97,2.98,.94),(5.2,1.50,.90)])
