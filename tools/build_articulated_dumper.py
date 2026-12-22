"""Volva AX40 development model, measured from the Volvo A40J product drawing.

Isolated Blender process only. See docs/model-reviews/a40-sandcat-20261211.md.
Blender -Y is the nose; exported glTF +Z is the nose. +X is driver's LEFT.
No manufacturer logos.
"""
import argparse
import json
import math
from pathlib import Path
import subprocess
import sys
import tempfile
import bpy
import bmesh
from mathutils import Vector, Matrix

ROOT = Path(__file__).resolve().parents[1]
RADIUS = .951
TRACK = 2.636
AXLES = (-1.277, 3.351, 5.291)
FRONT_END, REAR_END = -4.361, 6.900
ROOF = 3.626
HOIST_BASE = (1.60,1.30,1.10)
HOIST_TOP = (1.60,4.20,2.62)
# Inferred underfloor hinge fits the 7.4m raised envelope without the rear
# chute sweeping through the last axle. Exact factory pin dimensions are open.
TIP_HINGE = (0,5.75,1.9314145)


def empty(name, at=(0,0,0), parent=None):
    obj = bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(obj)
    obj.location = at
    bpy.context.view_layer.update()
    if parent:
        world = obj.matrix_world.copy();obj.parent=parent;obj.matrix_world=world
    return obj


def material(name,color,roughness=.5,metallic=0,alpha=1,emission=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color,alpha)
    nodes=mat.node_tree.nodes
    bsdf=next(n for n in nodes if n.type=='BSDF_PRINCIPLED')
    bsdf.inputs['Base Color'].default_value=(*color,alpha)
    bsdf.inputs['Metallic'].default_value=metallic
    bsdf.inputs['Roughness'].default_value=roughness
    bsdf.inputs['Alpha'].default_value=alpha
    if emission:
        bsdf.inputs['Emission Color'].default_value=(*color,1)
        bsdf.inputs['Emission Strength'].default_value=emission
    if alpha<1:mat.surface_render_method='DITHERED'
    return mat


def project_uv(obj):
    data=obj.data
    layer=data.uv_layers.active or data.uv_layers.new(name='UVMap')
    data.update()
    for face in data.polygons:
        axes=sorted(range(3),key=lambda a:abs(face.normal[a]))[:2]
        for loop in face.loop_indices:
            point=data.vertices[data.loops[loop].vertex_index].co
            layer.data[loop].uv=(point[axes[0]],point[axes[1]])


def mesh(name,verts,faces,finish,parent,bevel=0):
    data=bpy.data.meshes.new(name)
    data.from_pydata(verts,[],faces)
    bm=bmesh.new();bm.from_mesh(data)
    if name=='Earthmover_tread_blocks':
        caps=[face for face in bm.faces if all(abs(v.co.x)<.000001 for v in face.verts)]
        bmesh.ops.delete(bm,geom=caps,context='FACES_ONLY')
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000001)
    bm.verts.index_update()
    coincident={}
    for face in bm.faces:coincident.setdefault(tuple(sorted(v.index for v in face.verts)),[]).append(face)
    internal=[face for group in coincident.values() if len(group)>1 for face in group]
    if internal:bmesh.ops.delete(bm,geom=internal,context='FACES_ONLY')
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    bm.to_mesh(data);bm.free();data.update()
    obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj)
    data.materials.append(finish)
    bpy.context.view_layer.update()
    if parent:
        world=obj.matrix_world.copy();obj.parent=parent;obj.matrix_world=world
    project_uv(obj)
    if bevel:
        mod=obj.modifiers.new('Manufactured_edge_radius','BEVEL')
        mod.width=bevel;mod.segments=2;mod.use_clamp_overlap=True;mod.harden_normals=True
        mod.limit_method='ANGLE'
        obj.modifiers.new('Area_weighted_normals','WEIGHTED_NORMAL')
    return obj


def box(name,at,size,finish,parent,bevel=.015):
    verts=[tuple(Vector(at)+Vector((x*size[0]/2,y*size[1]/2,z*size[2]/2)))
           for z in [-1,1] for y in [-1,1] for x in [-1,1]]
    return mesh(name,verts,[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)],finish,parent,min(bevel,min(size)*.20))


def slab(name,points,thickness,finish,parent,bevel=.007):
    normal=(Vector(points[1])-Vector(points[0])).cross(Vector(points[2])-Vector(points[0])).normalized()
    verts=[tuple(Vector(p)+normal*offset) for offset in [-thickness/2,thickness/2] for p in points]
    n=len(points)
    return mesh(name,verts,[tuple(reversed(range(n))),tuple(range(n,n*2))]+
                [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],finish,parent,min(bevel,thickness*.20))


def cylinder(name,a,b,radius,finish,parent,segments=16,cap_start=True):
    a,b=Vector(a),Vector(b);axis=(b-a).normalized()
    u=axis.cross(Vector((0,0,1)))
    if u.length<.01:u=axis.cross(Vector((0,1,0)))
    u.normalize();v=axis.cross(u)
    verts=[tuple(center+radius*(u*math.cos(i*math.tau/segments)+v*math.sin(i*math.tau/segments)))
           for center in [a,b] for i in range(segments)]
    faces=([tuple(reversed(range(segments)))] if cap_start else [])+[tuple(range(segments,segments*2))]
    faces += [(i,(i+1)%segments,(i+1)%segments+segments,i+segments) for i in range(segments)]
    return mesh(name,verts,faces,finish,parent)


def ring_profile(name,profile,finish,parent,segments=64):
    verts=[(x,r*math.sin(i*math.tau/segments),r*math.cos(i*math.tau/segments))
           for x,r in profile for i in range(segments)]
    faces=[]
    for j in range(len(profile)):
        for i in range(segments):
            k=(i+1)%segments;l=(j+1)%len(profile)
            faces.append((j*segments+i,j*segments+k,l*segments+k,l*segments+i))
    obj=mesh(name,verts,faces,finish,parent)
    for face in obj.data.polygons:face.use_smooth=True
    return obj


def ruled_body_plate(side,parent,finish):
    # Explicit mirrored triangles avoid opposite diagonals on warped side sheets.
    low0=Vector((side*1.25,1.28,1.80));low1=Vector((side*1.40,REAR_END,2.434))
    high0=Vector((side*1.62,1.039,3.458));high1=Vector((side*1.662,REAR_END,3.142))
    sections=4;stride=sections+1;verts=[]
    for offset in [-.0055,.0055]: # Manufacturer's nominal 11mm side plate.
        for row in [0,1]:
            for i in range(stride):
                t=i/sections;low=low0.lerp(low1,t);high=high0.lerp(high1,t)
                tangent=(low1-low0).lerp(high1-high0,row)
                normal=tangent.cross(high-low).normalized()*side
                verts.append(tuple(low.lerp(high,row)+normal*offset))
    faces=[]
    for layer in [0,1]:
        base=layer*stride*2
        for i in range(sections):
            a=base+i;b=a+1;c=b+stride;d=a+stride
            faces.extend([(a,b,c),(a,c,d)])
    for row in [0,1]:
        base=row*stride
        for i in range(sections):faces.append((base+i,base+i+1,base+i+1+2*stride,base+i+2*stride))
    for i in [0,sections]:faces.append((i,i+stride,i+stride*3,i+stride*2))
    return mesh('Flared_body_side',verts,faces,finish,parent)


def hood(parent,p):
    def loft(name,rings,finish,radius):
        n=len(rings[0])
        verts=[point for ring in rings for point in ring]
        faces=[tuple(range(n)),tuple(range(len(verts)-n,len(verts)))]
        for row in range(len(rings)-1):
            for i in range(n):
                a=row*n+i
                b=row*n+(i+1)%n
                faces.append((a,b,b+n,a+n))
        obj=mesh(name,verts,faces,p[finish],parent,radius)
        # Interpolate across rolled surfaces, with split normals on folds.
        for face in obj.data.polygons:
            face.use_smooth=True
        obj.data.set_sharp_from_angle(angle=math.radians(30))
        obj.modifiers['Area_weighted_normals'].keep_sharp=True
        return obj

    # A shallow crown rolls into the shoulders. Keep straight intake lands
    # between stations so the side seals seat against both ends.
    stations=[(-4.128,1.19,2.19),(-4.085,1.244,2.236),(-3.99,1.304,2.29),
              (-3.82,1.34,2.34),(-3.54,1.34,2.39),(-3.15,1.34,2.436),
              (-2.70,1.34,2.443),(-2.55,1.30,2.411)]
    body=[]
    cover=[]
    for y,w,top in stations:
        half=[(w-.04,1.387),(w,1.52),(w,top-.226),(w-.015,top-.151),
              (w-.054,top-.092),(w-.116,top-.05),(w-.21,top-.023),
              (w-.35,top-.009),(.64,top)]
        body.append([(x,y,z) for x,z in half]+[(-x,y,z) for x,z in reversed(half)])
        # Extend the front lip over the fascia and stop shy of the rear cap.
        y-=.035 if y==stations[0][0] else .02
        cover.append([(-.87,y,top-.05),(-.87,y,top+.011),(-.74,y,top+.034),
                      (0,y,top+.05),(.74,y,top+.034),(.87,y,top+.011),(.87,y,top-.05)])
    loft('Radiused_engine_hood',body,'paint',.021)
    loft('Bonnet_dark_center',cover,'polymer',.014)

    # Flared upper fascia above the lower air dam.
    def fascia(name,outline,y,depth,finish,bevel):
        slab(name,[(x,y,z) for x,z in outline],depth,p[finish],parent,bevel)
    half=[(.69,1.409),(.752,1.718),(1.144,1.831),(1.166,2.063),(.894,2.083),(.866,2.176)]
    fascia('Radiator_black_surround',half+[(-x,z) for x,z in reversed(half)],-4.137,.106,'polymer',.02)
    # The upper fascia is a closed shield. Cooling air enters below it.
    fascia('Bonnet_shield',[(-.64,1.536),(.64,1.536),(.816,2.127),(-.816,2.127)],
           -4.191,.037,'polymer',.007)
    fascia('Chin_intake',[(-.48,1.429),(.48,1.429),(.558,1.505),(-.558,1.505)],
           -4.191,.056,'recess',.008)
    for i in range(3):
        box('Original_front_badge_%d'%i,((i-1)*.075,-4.219,1.88),(.045,.028,.13),p['metal'],parent,.009)

    # Wrap the bumper around the engine cradle. Sweep the lower edge back
    # to the approach ramp and terminate ahead of the front tyre envelope.
    apron=[]
    for z,front,width,end in [(.856,-4.029,1.283,-2.61),(.955,-4.224,1.387,-2.53),
                              (1.104,-4.338,1.439,-2.49),(1.421,FRONT_END,1.476,-2.44)]:
        half=[(.74,front),(.876,front+.029),(width-.09,front+.31),
              (width-.022,front+.385),(width,front+.47),(width,end)]
        apron.append([(x,y,z) for x,y in half]+[(-x,y,z) for x,y in reversed(half)])
    loft('Formed_front_apron',apron,'paint',.029)
    slab('Approach_guard',[(-.72,-4.29,1.025),(.72,-4.29,1.025),(.72,-3.93,.807),(-.72,-3.93,.807)],
         .068,p['steel'],parent,.012)
    for side in [-1,1]:
        box('Tow_recovery_lug',(side*.53,-4.213,1.006),(.126,.20,.21),p['steel'],parent,.022)
        surround=[(.668,1.417),(1.242,1.417),(1.157,1.633),(.764,1.696)]
        fascia('LED_lamp_bezel',[(side*x,z) for x,z in surround],-4.146,.132,'polymer',.018)
        for z in [1.50,1.558]:
            box('Front_LED_strip',(side*.865,-4.216,z),(.177,.022,.021),p['lamp'],parent,.004)
        cylinder('Projector_rim',(side*1.065,-4.204,1.531),(side*1.065,-4.235,1.531),.072,p['recess'],parent)
        cylinder('Projector_lens',(side*1.065,-4.231,1.531),(side*1.065,-4.245,1.531),.049,p['lamp'],parent)
        intake=[(-3.728,1.818),(-3.531,1.547),(-2.902,1.547),(-2.761,1.921),
                (-2.857,2.268),(-3.518,2.211)]
        slab('Side_hood_air_inlet',[(side*1.337,y,z) for y,z in intake],.036,p['recess'],parent,.007)
        cooling_fan(side,parent,p)


def cooling_fan(side,parent,p):
    # Fixed hood insert with swept vanes and roots tucked beneath the boss.
    def radial(x,radius,angle):
        return (side*x,-3.137+radius*math.cos(angle),1.907+radius*math.sin(angle))

    def hub(name,start,end,radius,finish):
        cylinder(name,radial(start,0,0),radial(end,0,0),radius,p[finish],parent,16)

    hub('Fan_hub',1.350,1.389,.084,'polymer')
    hub('Fan_cap',1.385,1.396,.049,'steel')
    verts=[];faces=[]
    for i in range(12):
        start=len(verts)
        for x in [1.353,1.366]:
            angle=i*math.tau/12
            for radius,offset in [(.072,0),(.295,.135),(.295,.408),(.072,.245)]:
                verts.append(radial(x,radius,angle+offset))
        for face in [(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)]:
            faces.append(tuple(start+j for j in face))
    mesh('Swept_cooling_vanes',verts,faces,p['polymer'],parent)

    # Stepped annular guard over the vane tips.
    verts=[];faces=[]
    profile=[(1.351,.301),(1.376,.301),(1.376,.309),(1.368,.319),(1.351,.319)]
    n=len(profile)
    for i in range(32):
        verts.extend(radial(x,r,i*math.tau/32) for x,r in profile)
        for j in range(n):
            a=i*n;b=((i+1)%32)*n;k=(j+1)%n
            faces.append((a+j,b+j,b+k,a+k))
    mesh('Cooling_guard',verts,faces,p['steel'],parent)
    divider=[(-3.523,1.57),(-3.479,1.57),(-3.54,2.18),(-3.58,2.12)]
    slab('Cooling_divider',[(side*1.36,y,z) for y,z in divider],.023,p['polymer'],parent,.004)


def bob_solid(script):
    """Read the single local-space solid from Bob 0.1.5 (plain OBJ indices)."""
    with tempfile.TemporaryDirectory() as folder:
        target = Path(folder) / 'part.obj'
        subprocess.run(['bob', 'eval', '--out', target, ROOT / 'tools' / script], check=True)
        rows = [line.split() for line in target.read_text().splitlines() if line.strip()]
    verts = [Vector(tuple(map(float, row[1:]))) for row in rows if row[0] == 'v']
    faces = [tuple(int(i)-1 for i in row[1:]) for row in rows if row[0] == 'f']
    return verts, faces


def cab(parent,p):
    box('Cab_floor',(0,-1.48,1.99),(2.12,2.10,.10),p['polymer'],parent,.020)
    box('Rear_cab_lower_wall',(0,-.43,2.48),(2.10,.10,.88),p['paint'],parent,.025)
    for side in [-1,1]:box('Cab_lower_side_panel',(side*.98,-1.49,2.19),(.055,2.06,.30),p['polymer'],parent,.010)
    floor=empty('Cab_floor_anchor',(0,-1.80,2.04),parent);floor['rig_role']='cab_floor'
    # Rounded plan corners are independent of the thin sheet's edge bevel.
    # The rear corner must clear the spill canopy during the FIRST tip degrees,
    # including at full articulation, not only in parked/full-tip views.
    outline=[]
    for x,y,start in [(.90,-.53,0),(-.90,-.53,90),(-.90,-2.43,180),(.90,-2.43,270)]:
        for i in range(9):
            angle=math.radians(start+90*i/8)
            outline.append((x+.20*math.cos(angle),y+.20*math.sin(angle)))
    n=len(outline)
    verts=[(x,y,z) for z in [ROOF-.15,ROOF-.055] for x,y in outline]
    faces=[tuple(reversed(range(n))),tuple(range(n,n*2))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    mesh('Cab_roof',verts,faces,p['polymer'],parent,.014)
    # The skin projects forward over the screen. Keep the rear edge at -.33
    # and the stamped ribs within the drawing's 3.626 m roof envelope.
    skin,panels=bob_solid('ax40_roof.bob')
    mesh('Cab_roof_skin',[(v.x,-1.55+v.y,ROOF-.0375+v.z) for v in skin],panels,p['paint'],parent)
    for x in [-.58,0,.58]:
        box('Roof_pressing',(x,-1.64,ROOF-.010),(.105,1.66,.020),p['paint'],parent,.009)
    for side in [-1,1]:
        cylinder('Front_cab_pillar',(side*.98,-2.54,2.34),(side*.94,-2.37,3.48),.045,p['polymer'],parent)
        cylinder('Rear_cab_pillar',(side*.98,-.44,2.27),(side*.94,-.44,3.48),.047,p['polymer'],parent)
        cylinder('Door_upper_rail',(side*.94,-2.37,3.48),(side*.94,-.44,3.48),.037,p['polymer'],parent)
        cylinder('Door_lower_rail',(side*.98,-2.54,2.32),(side*.98,-.44,2.32),.040,p['polymer'],parent)
        cylinder('Door_lower_glass_seal',(side*.967,-2.50,2.37),(side*.967,-.48,2.37),.035,p['rubber'],parent)
        cylinder('Door_upper_glass_seal',(side*.933,-2.35,3.44),(side*.933,-.48,3.44),.030,p['rubber'],parent)
        slab('Door_safety_glazing',[(side*.966,-2.48,2.39),(side*.966,-.95,2.39),(side*.932,-.95,3.42),(side*.932,-2.33,3.42)],.009,p['glass'],parent,.002)
        slab('Door_quarter_glazing',[(side*.966,-.89,2.39),(side*.966,-.50,2.39),(side*.932,-.50,3.42),(side*.932,-.89,3.42)],.009,p['glass'],parent,.002)
        cylinder('Door_rear_gasket',(side*.966,-.92,2.37),(side*.932,-.92,3.44),.027,p['rubber'],parent,12)
        # Moulded pillar liner and upper corner infill follow the glazing rake.
        slab('Pillar_liner',[(side*x,-2.514+.17*(z-2.43),z) for x,z in
             [(.89,2.38),(.985,2.38),(.947,3.49),(.835,3.49),(.856,3.25)]],
             .079,p['polymer'],parent,.009)
        slab('Header_gusset',[(side*x,-2.359+.17*(z-3.43),z) for x,z in
             [(.877,3.265),(.632,3.437),(.875,3.454)]],.044,p['rubber'],parent,.006)
        # Recessed ends tie each pull into the rear jamb.
        grab_tube('Door_pull',[(side*.966,-.455,2.49),(side*1.038,-.515,2.51),
                  (side*1.062,-.545,2.55),(side*1.062,-.545,2.73),
                  (side*1.038,-.515,2.77),(side*.958,-.455,2.79)],.018,p['polymer'],parent)
    grab_tube('Interior_grip',[(.916,-2.446,2.62),(.884,-2.375,2.65),
              (.877,-2.351,2.69),(.865,-2.279,3.112),(.868,-2.299,3.151),
              (.887,-2.366,3.18)],.016,p['rubber'],parent)
    slab('Panoramic_windshield',[(-.95,-2.54,2.43),(.95,-2.54,2.43),(.915,-2.37,3.43),(-.915,-2.37,3.43)],.009,p['glass'],parent,.002)
    cylinder('Windshield_bottom_seal',(-.96,-2.56,2.39),(.96,-2.56,2.39),.040,p['polymer'],parent)
    cylinder('Windshield_header',(-.96,-2.38,3.48),(.96,-2.38,3.48),.038,p['polymer'],parent)
    cylinder('Windshield_top_gasket',(-.94,-2.377,3.44),(.94,-2.377,3.44),.018,p['rubber'],parent)
    slab('Cab_rear_glazing',[(-.88,-.425,2.92),(.88,-.425,2.92),(.88,-.425,3.44),(-.88,-.425,3.44)],.009,p['glass'],parent,.002)
    for z in [2.90,3.46]:cylinder('Rear_window_frame',(-.90,-.43,z),(.90,-.43,z),.035,p['polymer'],parent)
    for x in [-.90,.90]:cylinder('Rear_window_jamb',(x,-.43,2.90),(x,-.43,3.46),.030,p['polymer'],parent)
    for x in [-.42,.42]:
        cylinder('Wiper_blade',(x,-2.546,2.51),(x+.18,-2.468,2.96),.012,p['rubber'],parent,10)
        cylinder('Wiper_arm',(x,-2.56,2.39),(x,-2.546,2.51),.016,p['polymer'],parent,12)
    exterior=parent
    parent=empty('Cab_interior',parent=exterior);parent['rig_role']='cab_interior'
    # Recessed overhead inserts face the driver, just below the roof liner.
    trim,faces=bob_solid('ax40_header.bob')
    mesh('Overhead_trim',[(v.x,-2.20+v.z,3.439+v.y) for v in trim],faces,p['seat'],parent)
    for x in [-.482,.482]:
        box('Header_insert',(x,-2.104,3.433),(.267,.012,.056),p['metal'],parent,.005)
    # Current J-generation reference: central driver, landscape instruments,
    # portrait Co-Pilot and a separate right-hand operating console.
    box('Footwell_front_wall',(0,-2.51,2.285),(1.85,.07,.49),p['polymer'],parent,.014)
    slab('Molded_dashboard',[(-.91,-2.44,2.54),(.91,-2.44,2.54),(.91,-1.90,2.66),(-.91,-1.90,2.66)],.13,p['polymer'],parent,.024)
    for x,y,z,w,h in [(0,-2.04,2.85,.38,.26),(-.64,-1.92,2.87,.32,.54)]:
        box('Instrument_screen_bezel',(x,y,z),(w,.07,h),p['rubber'],parent,.018)
        box('Instrument_dark_screen',(x,y+.041,z),(w-.035,.009,h-.035),p['display'],parent,.004)
    box('Instrument_binnacle_base',(0,-2.05,2.69),(.28,.10,.09),p['polymer'],parent,.015)
    display=empty('Copilot_display_anchor',(-.64,-1.8745,2.87),parent);display['rig_role']='copilot_display'
    for side in [-1,1]:
        box('Dashboard_vent',(side*.43,-1.899,2.62),(.20,.025,.075),p['recess'],parent,.008)
        for z in [2.598,2.622,2.646]:box('Dashboard_vent_vane',(side*.43,-1.881,z),(.18,.012,.007),p['steel'],parent,.001)
    box('Right_operating_console',(-.63,-1.53,2.39),(.49,1.06,.68),p['polymer'],parent,.055)
    slab('Console_control_surface',[(-.41,-2.06,2.72),(-.84,-2.06,2.72),(-.84,-1.03,2.72),(-.41,-1.03,2.72)],.025,p['rubber'],parent,.004)
    for y in [-1.34,-1.58]:
        cylinder('Console_control_stalk',(-.64,y,2.72),(-.64,y+.035,2.85),.018,p['steel'],parent,12)
        box('Ergonomic_lever_grip',(-.64,y+.035,2.85),(.072,.10,.09),p['rubber'],parent,.018)
    seat=empty('Adjustable_driver_seat',parent=parent);seat['rig_role']='driver_seat'
    box('Seat_suspension_base',(0,-1.38,2.20),(.43,.46,.32),p['polymer'],seat,.035)
    box('Seat_cushion',(0,-1.40,2.40),(.54,.56,.14),p['seat'],seat,.045)
    box('Seat_back',(0,-1.23,2.75),(.54,.14,.67),p['seat'],seat,.065)
    box('Seat_headrest',(0,-1.20,3.10),(.33,.15,.22),p['seat'],seat,.035)
    for side in [-1,1]:
        cylinder('Seat_armrest_support',(side*.285,-1.26,2.44),(side*.285,-1.26,2.65),.022,p['steel'],seat,12)
        box('Seat_armrest',(side*.285,-1.39,2.67),(.075,.35,.055),p['rubber'],seat,.010)
    # Compact rear instructor seat is provisional; the central driving layout
    # and right console are established from the current manufacturer photo.
    box('Instructor_seat_base',(-.59,-.70,2.23),(.36,.36,.38),p['polymer'],parent,.025)
    box('Instructor_cushion',(-.59,-.70,2.44),(.42,.40,.10),p['seat'],parent,.020)
    box('Instructor_back',(-.59,-.48,2.70),(.42,.10,.48),p['seat'],parent,.020)
    hip=empty('Driver_hip_anchor',(0,-1.40,2.462),seat);hip['rig_role']='driver_hip'
    eye=empty('Driver_eye_anchor',(0,-1.40,3.24),seat);eye['rig_role']='driver_eye_reference'
    steering=empty('Steering_control',(0,-1.72,2.84),parent);steering['rig_role']='steering_control'
    # Ring in a plane inclined so its upper edge leans toward the windshield.
    verts=[];faces=[];rotation=Matrix.Rotation(math.radians(-65),4,'X')
    center=Vector((0,-1.72,2.84))
    for i in range(48):
        for j in range(8):
            a=i*math.tau/48;b=j*math.tau/8;r=.19+.018*math.cos(b)
            verts.append(tuple(center+rotation@Vector((r*math.cos(a),r*math.sin(a),.018*math.sin(b)))))
    for i in range(48):
        for j in range(8):faces.append((i*8+j,((i+1)%48)*8+j,((i+1)%48)*8+(j+1)%8,i*8+(j+1)%8))
    mesh('Inclined_steering_rim',verts,faces,p['rubber'],steering)
    normal=(rotation@Vector((0,0,1))).normalized()
    cylinder('Steering_hub',center-normal*.055,center+normal*.035,.075,p['polymer'],steering,32)
    for angle in [0,math.pi,math.pi/2]:
        along=Vector((math.cos(angle),math.sin(angle),0));across=Vector((-math.sin(angle),math.cos(angle),0))
        points=[tuple(center+rotation@v) for v in [along*.045-across*.035,along*.181-across*.023,along*.181+across*.023,along*.045+across*.035]]
        slab('Steering_spoke',points,.025,p['polymer'],steering,.004)
    cylinder('Steering_column',(0,-2.10,2.48),center,.035,p['polymer'],parent)
    controls=empty('Child_pedal_footrest',parent=parent);controls['rig_role']='driver_footrest'
    controls['child_adaptation_not_factory']=True
    box('Raised_footboard',(0,-1.91,2.20),(.60,.68,.04),p['rubber'],controls,.006)
    for index,(x,y) in enumerate([(x,y) for x in [-.22,.22] for y in [-1.66,-2.16]]):
        support=empty('Footboard_support_%d'%index,parent=parent)
        support['rig_role']='driver_footrest_support_%d'%index
        support['rest_length_m']=.14
        cylinder('Footboard_support',(0,0,0),(0,0,.14),.022,p['steel'],support,12)
        support.location=(x,y,2.04)
    contact=empty('Driver_foot_contact_anchor',(0,-1.81,2.22),controls);contact['rig_role']='driver_foot_contact'
    for x in [-.13,.13]:
        slab('Hanging_pedal',[(x-.06,-1.99,2.24),(x+.06,-1.99,2.24),(x+.06,-2.075,2.40),(x-.06,-2.075,2.40)],.018,p['rubber'],controls,.002)
        cylinder('Pedal_arm',(x,-2.18,2.51),(x,-2.075,2.39),.018,p['steel'],controls,12)
    parent=exterior
    tread,faces=bob_solid('ax40_step.bob')
    housing,panels=bob_solid('ax40_worklight.bob')
    for side in [-1,1]:
        for step in range(4):
            z=.66+step*.39;y=.04-step*.055
            offset=Vector((side*1.21,y,z))
            mesh('Access_step',[v+offset for v in tread],faces,p['paint'],parent)
        for x in [side*1.10,side*1.34]:cylinder('Ladder_stringer',(x,.05,.60),(x,-.20,2.04),.025,p['steel'],parent)
        box('Door_access_platform',(side*1.20,-.35,2.005),(.40,.70,.065),p['steel'],parent,.012)
        # Return the outboard handrail to the platform beside the ladder.
        grab_tube('Access_handrail',[(side*1.352,-.01,.93),(side*1.385,-.17,2.02),
                  (side*1.385,-.33,2.79),(side*1.385,-.37,2.845),(side*1.385,-.43,2.865),
                  (side*1.385,-.593,2.865),(side*1.385,-.655,2.84),
                  (side*1.385,-.68,2.78),(side*1.385,-.68,2.01)],.022,p['rail'],parent)
        grab_tube('Landing_return',[(side*1.385,-.68,2.802),(side*1.317,-.68,2.812),
                  (side*1.248,-.653,2.836),(side*.965,-.456,2.89)],.02,p['rail'],parent)
        mirror_bracket(side,parent,p)
        # Aim the paired lenses forward, above the bend in the mirror tube.
        x=side*1.345
        box('Worklight_saddle',(side*1.304,-2.52,3.575),(.090,.058,.068),p['steel'],parent,.009)
        mesh('Worklight_case',[(x+v.x,-2.52-v.z,3.65+v.y) for v in housing],panels,p['polymer'],parent)
        for dx in [-.068,.068]:
            box('Worklight_lens',(x+dx,-2.550,3.65),(.104,.012,.074),p['lamp'],parent,.002)
        # Tall main mirror with an independent, shorter near-field mirror.
        for z,height in [(3.166,.404),(2.856,.166)]:
            box('Mirror_housing',(side*1.51,-2.52,z),(.22,.16,height),p['polymer'],parent,.032)
            box('Mirror_glass',(side*1.51,-2.435,z),(.18,.015,height-.039),p['metal'],parent,.013)
    box('Beacon_mount',(0,-.65,3.645),(.20,.20,.084),p['polymer'],parent,.02)
    cylinder('Amber_roof_beacon',(0,-.65,3.684),(0,-.65,3.84),.085,p['amber'],parent,24)


def grab_tube(name,points,radius,finish,parent):
    # Transport an octagonal section around the bends, preserving its roll.
    path=[Vector(point) for point in points]
    directions=[(b-a).normalized() for a,b in zip(path,path[1:])]
    tangents=[directions[0]]+[(a+b).normalized() for a,b in zip(directions,directions[1:])]+[directions[-1]]
    axis=tangents[0].orthogonal().normalized()
    verts=[];faces=[]
    for ring,(point,tangent) in enumerate(zip(path,tangents)):
        axis=(axis-tangent*axis.dot(tangent)).normalized()
        cross=tangent.cross(axis)
        for i in range(8):
            angle=math.tau*i/8
            verts.append(tuple(point+radius*(axis*math.cos(angle)+cross*math.sin(angle))))
            if ring:
                a=ring*8+i;b=ring*8+(i+1)%8
                faces.append((a-8,b-8,b,a))
    for base in (0,len(verts)-8):
        for i in range(1,7):
            faces.append((base,base+i,base+i+1))
    mesh(name,verts,faces,finish,parent)


def mirror_bracket(side,parent,p):
    # One bent tube per side, seated in the A-pillar below and the roof above.
    # Each ring follows the tangent through the two 70 mm radius bends.
    path=[(.97,2.52,0)]
    for height,start in [(2.59,0),(3.48,90)]:
        for i in range(4):
            angle=math.radians(start+30*i)
            path.append((1.34+.07*math.sin(angle),height-.07*math.cos(angle),angle))
    path.append((1.0,3.55,math.pi))
    verts=[];faces=[];segments=8
    for ring,(x,z,angle) in enumerate(path):
        for i in range(segments):
            theta=math.tau*i/segments
            offset=.021*math.cos(theta)
            verts.append((side*(x-offset*math.sin(angle)),-2.52+.021*math.sin(theta),z+offset*math.cos(angle)))
            if ring:
                a=ring*segments+i;b=ring*segments+(i+1)%segments
                faces.append((a-segments,b-segments,b,a))
    for base in (0,len(verts)-segments):
        for i in range(1,segments-1):
            faces.append((base,base+i,base+i+1))
    mesh('Mirror_bracket',verts,faces,p['rail'],parent)


def wheel(parent,p):
    root=empty('Wheel_FR',parent=parent)
    profile=[(-.32,.34),(-.37,.47),(-.382,.62),(-.37,.78),(-.31,.87),(-.21,.900),
             (.21,.900),(.31,.87),(.37,.78),(.382,.62),(.37,.47),(.32,.34)]
    ring_profile('Tire_sidewall',profile,p['rubber'],root)
    verts=[];faces=[]
    for i in range(36):
        angle=i*math.tau/36
        for side in [-1,1]:
            xs=(-.34,0) if side<0 else (0,.34)
            offset=len(verts)
            for radius in [.889,RADIUS]:
                for x in xs:
                    for delta in [-.032,.032]:
                        theta=angle+abs(x)*.32+delta
                        verts.append((x,radius*math.sin(theta),radius*math.cos(theta)))
            faces += [tuple(offset+j for j in face) for face in [(0,2,3,1),(4,5,7,6),(0,1,5,4),(2,6,7,3),(0,4,6,2),(1,3,7,5)]]
    mesh('Earthmover_tread_blocks',verts,faces,p['tread'],root,.004)
    ring_profile('Dished_wheel_rim',[(-.325,.12),(-.34,.27),(-.30,.33),(-.28,.365),(.28,.365),(.30,.33),(.34,.27),(.325,.12)],p['paint'],root,48)
    for side in [-1,1]:
        cylinder('Wheel_hub',(side*.30,0,0),(side*.37,0,0),.16,p['paint'],root,24)
        for i in range(10):
            angle=i*math.tau/10
            cylinder('Hub_fastener',(side*.326,.215*math.sin(angle),.215*math.cos(angle)),
                     (side*.360,.215*math.sin(angle),.215*math.cos(angle)),.021,p['metal'],root,8,cap_start=False)
    return root


def frame(parent,p,front):
    start,end=(-3.95,-.27) if front else (.35,6.38)
    for side in [-1,1]:
        x=side*.57
        # Open fabricated channel: web and two flanges, not a solid beam.
        box('Chassis_channel_web',(x,(start+end)/2,1.25),(.065,end-start,.37),p['steel'],parent,.01)
        for z in [1.08,1.42]:box('Chassis_channel_flange',(x,(start+end)/2,z),(.25,end-start,.045),p['steel'],parent,.006)
    for y in ([ -3.2,-2.0,-.7,-.36] if front else [ .5,1.6,2.7,4.35,5.9,6.25]):
        box('Frame_crossmember',(0,y,1.25),(1.12,.14,.23),p['steel'],parent,.012)
    for y in ([AXLES[0]] if front else AXLES[1:]):
        cylinder('Axle_housing',(-1.12,y,RADIUS),(1.12,y,RADIUS),.13,p['steel'],parent,24)
        # Differential lower edge matches the drawing's583mm clearance.
        cylinder('Differential_casting',(-.32,y,RADIUS),(.32,y,RADIUS),.368,p['steel'],parent,24)
        for side in [-1,1]:
            cylinder('Suspension_link',(side*.52,y-.40,1.32),(side*.85,y,.99),.075,p['steel'],parent)
    if not front:
        for side in [-1,1]:
            box('Equalizer_rocker',(side*.85,4.321,1.16),(.16,2.15,.20),p['steel'],parent,.065)
            cylinder('Equalizer_pin',(side*.76,4.321,1.16),(side*.99,4.321,1.16),.15,p['metal'],parent,24)
            box('Rear_mudflap',(side*1.318,6.37,.82),(.70,.05,.84),p['rubber'],parent,.015)
            cylinder('Mudflap_support',(side*.57,6.37,1.27),(side*1.65,6.37,1.27),.035,p['steel'],parent)
            # Stay between the rear tire envelope and the bed at full tip.
            lamp_y=6.25
            box('Rear_lamp_outrigger',(side*.98,lamp_y,1.405),(.90,.13,.12),p['steel'],parent,.008)
            box('Rear_lamp_case',(side*1.40,lamp_y,1.53),(.34,.10,.18),p['polymer'],parent,.018)
            box('Rear_stop_lens',(side*1.40,lamp_y+.05,1.53),(.22,.015,.11),p['rear_red'],parent,.007)
            # Keep the reflector outboard of the tipping body's swept path.
            box('Rear_reflector_mount',(side*1.622,lamp_y,1.51),(.14,.060,.16),p['polymer'],parent,.014)
            cylinder('Rear_road_reflector',(side*1.63,lamp_y+.026,1.51),
                     (side*1.63,lamp_y+.048,1.51),.057,p['rear_red'],parent,12)
    else:
        for side in [-1,1]:
            verts=[];steps=28
            for x in [side*.90,side*1.70]:
                for radius in [1.035,1.105]:
                    for i in range(steps+1):
                        angle=math.radians(-95+165*i/steps)
                        verts.append((x,AXLES[0]+radius*math.sin(angle),RADIUS+radius*math.cos(angle)))
            stride=steps+1;faces=[]
            for i in range(steps):
                for a,b in [(0,stride),(stride,3*stride),(3*stride,2*stride),(2*stride,0)]:
                    faces.append((a+i,a+i+1,b+i+1,b+i))
            for i in [0,steps]:faces.append((i,stride+i,3*stride+i,2*stride+i))
            mesh('Formed_front_fender',verts,faces,p['polymer'],parent,.007)
            cylinder('Fender_mount',(side*.60,-.95,1.40),(side*1.30,-.95,1.95),.035,p['steel'],parent)


def bed(parent,p):
    root=empty('Tip_body_pivot',TIP_HINGE,parent)
    root['rig_role']='tip'
    slab('Load_bed_floor',[(-1.25,1.28,1.80),(1.25,1.28,1.80),(1.40,REAR_END,2.434),(-1.40,REAR_END,2.434)],.014,p['paint'],root,.002)
    # Optional rear-view camera stays with the tipping body below the rear rim.
    box('Rear_camera_mount',(0,REAR_END-.055,2.540),(.18,.16,.10),p['steel'],root,.008)
    camera_vertices,camera_faces=bob_solid('ax40_rear_camera.bob')
    mesh('Rear_camera_housing',[v+Vector((0,REAR_END+.045,2.555)) for v in camera_vertices],camera_faces,p['polymer'],root)
    cylinder('Rear_camera_lens',(0,REAR_END+.102,2.555),(0,REAR_END+.125,2.555),.040,p['glass'],root,12)
    for side in [-1,1]:
        ruled_body_plate(side,root,p['paint'])
        cylinder('Upper_body_rolled_edge',(side*1.62,1.039,3.458),(side*1.662,REAR_END,3.142),.055,p['paint'],root,16)
        for y in [1.60,2.45,3.30,4.15,5.00,5.85,6.55]:
            t=(y-1.28)/(REAR_END-1.28)
            low=1.80+(2.434-1.80)*t;high=3.458+(3.142-3.458)*t
            cylinder('Body_welded_rib',(side*(1.28+.15*t),y,low+.10),(side*(1.65+.045*t),y,high-.12),.048,p['paint'],root,8)
    slab('Body_front_bulkhead',[(-1.25,1.28,1.80),(1.25,1.28,1.80),(1.62,1.039,3.458),(-1.62,1.039,3.458)],.008,p['paint'],root,.001)
    slab('Front_spill_canopy',[(-1.62,.482,3.440),(1.62,.482,3.440),(1.62,1.10,3.440),(-1.62,1.10,3.440)],.055,p['paint'],root,.025)
    for side in [-1,1]:
        tip=empty('Hoist_body_pin_R' if side<0 else 'Hoist_body_pin_L',(side*HOIST_TOP[0],*HOIST_TOP[1:]),root)
        tip['rig_role']='hoist_target_%d'%side
        cylinder('Body_hoist_pin',(side*1.45,HOIST_TOP[1],HOIST_TOP[2]),(side*1.71,HOIST_TOP[1],HOIST_TOP[2]),.065,p['steel'],root,24)
        cylinder('Rear_tipping_hinge',(side*.62,TIP_HINGE[1],TIP_HINGE[2]),(side*.86,TIP_HINGE[1],TIP_HINGE[2]),.065,p['metal'],parent,24)
        box('Hinge_support',(side*.74,TIP_HINGE[1],1.61),(.16,.30,.52),p['steel'],parent,.025)
        eye=ring_profile('Body_hinge_bearing',[(-.045,.068),(-.045,.12),(.045,.12),(.045,.068)],p['steel'],root,24)
        pose=eye.matrix_world.copy();pose.translation=Vector((side*.74,TIP_HINGE[1],TIP_HINGE[2]));eye.matrix_world=pose
        box('Body_hinge_bracket',(side*.74,TIP_HINGE[1],2.14),(.12,.28,.32),p['steel'],root,.02)
    return root


def ram(name,parent,p,a,b,barrel_length,radius,rod_radius,role,eye_axis='X'):
    a,b=Vector(a),Vector(b);delta=b-a
    root=empty(name,parent=parent)
    root['rig_role']=role
    root['barrel_length']=barrel_length
    root['rest_distance']=delta.length
    root['rest_stroke']=delta.length-barrel_length
    root['barrel_body_length']=barrel_length-.15
    root['eye_offset']=.09
    root['rod_rest_length']=delta.length-barrel_length-.09
    root['max_stroke']=barrel_length-.30
    cylinder(name+'_base_neck',(0,0,.09),(0,0,.18),.045,p['steel'],root,24)
    cylinder(name+'_barrel',(0,0,.15),(0,0,barrel_length),radius,p['polymer'],root,24)
    cylinder(name+'_gland',(0,0,barrel_length-.06),(0,0,barrel_length+.035),radius+.005,p['metal'],root,24)
    slider=empty(name+'_slider',parent=root)
    slider['rig_role']=role+'_slider'
    # Geometry is local to the slider. Only the exposed chrome length scales.
    cylinder(name+'_rod',(0,0,0),(0,0,root['rod_rest_length']),rod_radius,p['chrome'],slider,24)
    slider.location.z=barrel_length
    end=empty(name+'_end',parent=root)
    end['rig_role']=role+'_end'
    for label,holder in [('base',root),('end',end)]:
        # A true bored eye around its own pin; fixed size at all strokes.
        eye=ring_profile(name+'_'+label+'_eye',[(-.045,.068),(-.045,.12),(.045,.12),(.045,.068)],p['steel'],holder,24)
        if eye_axis=='Y':eye.rotation_euler.z=math.pi/2
    end.location.z=delta.length
    root.location=a;root.rotation_euler=delta.to_track_quat('Z','Y').to_euler()
    bpy.context.view_layer.update()
    return root


def hydraulics(parent,p):
    for side in [-1,1]:
        a=(side*HOIST_BASE[0],*HOIST_BASE[1:]);b=(side*HOIST_TOP[0],*HOIST_TOP[1:])
        ram('Hoist_R' if side<0 else 'Hoist_L',parent,p,a,b,(Vector(b)-Vector(a)).length*.94,.095,.055,'hoist_%d'%side)
        cylinder('Hoist_lower_mount',(side*.57,HOIST_BASE[1],HOIST_BASE[2]),(side*1.70,HOIST_BASE[1],HOIST_BASE[2]),.065,p['steel'],parent,24)


def steering_rams(front,rear,p):
    for side in [-1,1]:
        a=(side*.60,1.90,1.60);b=(side*.60,-.30,1.60)
        target=empty('Steering_front_pin_%d'%side,b,front)
        target['rig_role']='steering_target_%d'%side
        for label,holder,point in [('front',front,b),('rear',rear,a)]:
            cylinder('Steering_'+label+'_pin',(point[0],point[1],1.385),(point[0],point[1],1.76),.065,p['steel'],holder,24)
            box('Steering_'+label+'_mount',(side*.49,point[1],1.48),(.26,.18,.16),p['steel'],holder,.02)
        ram('Steering_ram_%d'%side,rear,p,a,b,1.50,.060,.035,'steering_%d'%side,'Y')


def export_copy(root,path):
    bpy.context.view_layer.update()
    deps=bpy.context.evaluated_depsgraph_get()
    parents={};evaluated={};originals=[root]+list(root.children_recursive)
    collection=bpy.data.collections.new('AX40_export');bpy.context.scene.collection.children.link(collection)
    for obj in originals:
        if obj.type!='EMPTY':continue
        copy=bpy.data.objects.new(obj.name+'_export',None);collection.objects.link(copy)
        parents[obj]=copy;copy.matrix_world=obj.matrix_world
        for key in obj.keys():copy[key]=obj[key]
    for obj,copy in parents.items():
        if obj.parent in parents:
            world=copy.matrix_world.copy();copy.parent=parents[obj.parent];copy.matrix_world=world
    groups={}
    for obj in originals:
        if obj.type!='MESH':continue
        if obj.data not in evaluated:
            evaluated[obj.data]=bpy.data.meshes.new_from_object(obj.evaluated_get(deps),preserve_all_data_layers=True,depsgraph=deps)
            bm=bmesh.new();bm.from_mesh(evaluated[obj.data])
            bmesh.ops.triangulate(bm,faces=list(bm.faces))
            bm.to_mesh(evaluated[obj.data]);bm.free()
        copy=bpy.data.objects.new(obj.name+'_export',evaluated[obj.data]);collection.objects.link(copy)
        project_uv(copy)
        copy.matrix_world=obj.matrix_world;world=copy.matrix_world.copy();copy.parent=parents[obj.parent];copy.matrix_world=world
        transparent=any(m.diffuse_color[3]<.999 for m in copy.data.materials)
        key=(copy.parent,tuple(m.name for m in copy.data.materials),obj.name if transparent else '')
        groups.setdefault(key,[]).append(copy)
    # Keep moving branches separate, but collapse static trim by finish within each.
    for index,parts in enumerate(groups.values()):
        if len(parts)<2:continue
        bpy.ops.object.select_all(action='DESELECT')
        # Join mutates the active mesh: detach linked wheel prototypes first.
        for obj in parts:
            obj.data=obj.data.copy()
            obj.select_set(True)
        bpy.context.view_layer.objects.active=parts[0]
        assert bpy.ops.object.join()=={'FINISHED'}
        bpy.context.object.name='AX40_group_%03d'%index
    bpy.ops.object.select_all(action='DESELECT')
    for obj in collection.objects:obj.select_set(True)
    bpy.context.view_layer.objects.active=parents[root]
    assert bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,
          export_apply=True,export_yup=True,export_extras=True,export_animations=False)=={'FINISHED'}
    return [o.name for o in collection.objects if o.type=='MESH']


def build():
    parser=argparse.ArgumentParser();parser.add_argument('--qa-scripts',type=Path,required=True);parser.add_argument('--output-dir',type=Path,default=ROOT)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    bpy.context.scene.unit_settings.system='METRIC';bpy.context.scene.unit_settings.scale_length=1
    p={
        'paint':material('M_AX40_yellow',(.88,.57,.018),.36,.1),
        'polymer':material('M_AX40_graphite',(.045,.053,.058),.62),
        'recess':material('M_AX40_recess',(.014,.019,.022),.90),
        'steel':material('M_AX40_chassis',(.10,.12,.13),.70,.52),
        'metal':material('M_AX40_satin_metal',(.49,.54,.56),.36,.82),
        'chrome':material('M_AX40_piston_chrome',(.70,.74,.76),.18,.92),
        'rubber':material('M_AX40_sidewall',(.030,.035,.037),.84),
        'tread':material('M_AX40_tread',(.022,.027,.029),.95),
        'glass':material('M_AX40_safety_glass',(.25,.36,.38),.13,0,.24),
        'seat':material('M_AX40_seat_fabric',(.075,.085,.09),.94),
        'display':material('M_AX40_display',(.030,.070,.078),.29),
        'rail':material('M_AX40_handrail',(.78,.15,.025),.46,.12),
        'lamp':material('M_AX40_LED',(.80,.86,.84),.22,.05,1,.25),
        'rear_red':material('M_AX40_rear_stop_lens',(.75,.025,.018),.25,.04,1,.12),
        'amber':material('M_AX40_amber_beacon',(.98,.30,.015),.22,.05,1,.6)}
    root=empty('Volva_AX40');root['reference_variant']='Volvo A40J 2025 product guide';root['development_asset']=True
    root['drawing_length_m']=11.261;root['drawing_width_m']=3.400;root['cab_roof_height_m']=ROOF
    root['tire_radius_m']=RADIUS;root['axle_track_m']=TRACK;root['articulation_limit_deg']=45;root['tip_limit_deg']=69
    front=empty('Front_articulation',parent=root);front['rig_role']='front'
    rear=empty('Rear_frame',parent=root)
    frame(front,p,True);frame(rear,p,False);hood(front,p);cab(front,p);bed(rear,p);hydraulics(rear,p)
    cylinder('Articulation_vertical_pin',(0,0,.90),(0,0,1.65),.23,p['steel'],rear,32)
    for side in [-1,1]:box('Articulation_joint_cheek',(side*.28,0,1.25),(.18,.82,.46),p['steel'],rear,.025)
    box('Front_clevis_connection',(0,-.20,1.25),(.34,.36,.12),p['steel'],front,.015)
    steering_rams(front,rear,p)
    proto=wheel(front,p)
    wheel_nodes=[]
    for axle,y in enumerate(AXLES):
        for side in [-1,1]:
            parent=front if axle==0 else rear
            if axle==0 and side==-1:node=proto
            else:
                node=empty('Wheel_%d_%s'%(axle,'R' if side<0 else 'L'),parent=parent)
                for child in list(proto.children):
                    copy=child.copy();copy.data=child.data;bpy.context.collection.objects.link(copy)
                    copy.parent=node;copy.matrix_parent_inverse=Matrix.Identity(4);copy.location=child.location;copy.rotation_euler=child.rotation_euler;copy.scale=child.scale
            node.name='Wheel_%d_%s'%(axle,'R' if side<0 else 'L')
            node['rig_role']='wheel_%d_%s'%(axle,'R' if side<0 else 'L')
            node.location=(side*TRACK/2,y,RADIUS);wheel_nodes.append(node)
    bpy.context.view_layer.update()
    root['wheel_centers_blender']={o.name:list(o.location) for o in wheel_nodes}
    root['source_axes']='X lateral (positive driver left), -Y front, Z up; origin articulation pin'
    source=args.output_dir/'source_blender/articulated_dumper.blend';source.parent.mkdir(parents=True,exist_ok=True)
    bpy.context.preferences.filepaths.save_version=0
    assert bpy.ops.wm.save_as_mainfile(filepath=str(source))=={'FINISHED'}
    sys.path.insert(0,str(args.qa_scripts));import qa_check
    objects=[o.name for o in root.children_recursive if o.type=='MESH']
    qa=qa_check.run(objects=objects,profile='game')
    review=args.output_dir/'docs/model-reviews/a40-20261217';review.mkdir(parents=True,exist_ok=True)
    (review/'source-qa.json').write_text(json.dumps(qa,indent=2,default=str)+'\n')
    if not qa['pass']:raise RuntimeError('A40 source QA rejected: '+str(qa['errors']))
    target=args.output_dir/'vehicles/articulated_dumper.glb';target.parent.mkdir(parents=True,exist_ok=True)
    exported=export_copy(root,target)
    summary={'source':str(source),'export':str(target),'export_mesh_objects':len(exported),'materials':len(p),'wheel_pivots':6,
             'source_mesh_objects':len(objects),'phase':'playable development model; final quality not approved'}
    (review/'build.json').write_text(json.dumps(summary,indent=2)+'\n')
    print('AX40_BUILD',json.dumps(summary))


if __name__=='__main__':build()
