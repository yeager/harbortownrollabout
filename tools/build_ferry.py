"""Build the twin-ended Lotten passenger ferry for the Sjöstad canal."""
import json
import math
import os
import subprocess
import sys
import tempfile
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import (clear_scene, cube, cylinder, mesh_from_rings, material,
                            text_obj, export_vehicle, pipe, profile_loft, SOURCE_DIR)

from build_camping_models import unwrap_body

clear_scene()
root = bpy.data.objects.new("Lotten", None)
bpy.context.collection.objects.link(root)
white = material("Painted aluminium", (.94,.924,.845), .24,.32)
navy = material("Ship lettering", (.012,.045,.13))
deck = material("Non-slip deck", (.19,.22,.21))
glass = material("Wheelhouse glazing", (.13,.29,.33), .45,.16)
saloon_glass = material("Light sea-green saloon glass", (.57,.74,.72), .12,.15)
next(node for node in saloon_glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED").inputs["Alpha"].default_value = .32
seat = material("Blue-grey upholstered seating", (.13,.24,.28), .04,.76)
rubber = material("Fender rubber", (.027,.031,.035))
orange = material("Rescue orange", (.97,.16,.035))
steel = material("Galvanised fittings", (.49,.54,.56), .8,.27)

def box(name, point, size, finish, bevel=.025):
    return cube(name, point, size, finish, bevel, root)

def pole(name, point, radius, length, finish):
    return cylinder(name, point, radius, length, finish, False, 12, root)

def tube(name, a, b, radius, finish):
    a, b = Vector(a), Vector(b)
    rod = pole(name, (a+b)*.5, radius, (b-a).length, finish)
    rod.rotation_euler = (b-a).to_track_quat("Z","Y").to_euler()
    return rod

def merge_parts(parts, name):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    parts[0].name = name
    return parts[0]


def passenger_decks():
    finishes = {"Door_threshold": deck, "Treads": deck, "Nosings": gold, "Port_stringer": white,
                "Starboard_stringer": white, "Shelter_roof": rubber,
                "Saloon_window_header": white, "Forward_pane": glass, "Aft_pane": glass,
                "Port_forward": glass, "Port_aft": glass, "Starboard_pane": glass}
    with tempfile.TemporaryDirectory() as work:
        source = Path(work) / "access.obj"
        subprocess.run(["bob", "eval", "--scene", "--out", source,
                        Path(__file__).with_name("lotten_access.bob")], check=True)
        bpy.ops.wm.obj_import(filepath=str(source), forward_axis="Y", up_axis="Z")
    parts = {obj.name: obj for obj in bpy.context.selected_objects}
    assert parts.keys() == finishes.keys()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for name, part in parts.items():
        part.parent = root
        part.data.materials.append(finishes[name])
        part.name = "Companionway " + name.replace("_", " ")
        if name in ("Shelter_roof","Saloon_window_header"):
            part.name = name.replace("_"," ")
        if name == "Forward_pane":
            part.name = "Pilot glass"
        unwrap_body(part)

    # Keep a clear side entry on the lower landing, then return both rails
    # onto the upper promenade. The inner rail does not cross the foot.
    handrails = []
    for x, end_x in ((.774,.68),(1.496,1.59)):
        box("Stair upper bracket",(x,-3.749,2.689),(.092,.123,.082),steel,.009)
        for y,z in ((-5.447,1.01),(-4.61,1.94),(-3.83,2.64)):
            fraction = min(1,(y+5.447)/1.307)
            height = 1.67 + 1.68*fraction
            post_x = x + (end_x-x)*fraction if y < -4.14 else x
            handrails.append(tube("Stair post",(x,y,z-.025),(post_x,y,height),.024,white))
        for dz in (0,-.29):
            points = [(x,-5.447,1.67+dz),(end_x,-4.14,3.35+dz),
                      (x,-3.79,3.358+dz)]
            for a,b in zip(points,points[1:]):
                handrails.append(tube("Stair rail",a,b,.027,white))
    merge_parts(handrails,"Companionway rails")


def landing_gate(end):
    pivot = bpy.data.objects.new("Bow gate pivot" if end == 1 else "Stern gate pivot",None)
    bpy.context.collection.objects.link(pivot)
    pivot.parent = root
    pivot.location = (-.84,end*6.06,0)
    # All moving pieces use the gate finish. Galvanised fittings are baked
    # into the game's fixed hardware batch and must stay on the posts.
    leaf = [tube("Landing gate",(-.84,end*6.06,h),(.772,end*6.06,h),.026,gold)
            for h in (.91,1.27)]
    for x in (-.54,-.27,0,.27,.54,.758):
        leaf.append(pole("Gate spindle",(x,end*6.06,1.09),.014,.36,gold))
    part = merge_parts(leaf,"Landing gate " + ("bow" if end == 1 else "stern"))
    part.parent = pivot
    part.location -= pivot.location


# The shuttle has two broad landing ends, a shallow keel, and a raised sheer.
stations = [(-6.4,1.18,.12,.65),(-6.05,1.52,-.13,.67),(-5.5,1.78,-.35,.69),
            (-4.65,1.94,-.46,.66),(-2.7,2,-.50,.65),(0,2,-.50,.65),
            (2.7,2,-.50,.65),(4.65,1.94,-.46,.66),(5.5,1.78,-.35,.69),
            (6.05,1.52,-.13,.67),(6.4,1.18,.12,.65)]
def section(y,w,b,s,c):
    return [(-w*.60,y,b),(-w*.89,y,b+(c-b)*.22),(-w,y,s),(-w,y,c),
            (w,y,c),(w,y,s),(w*.89,y,b+(c-b)*.22),(w*.60,y,b)]
mesh_from_rings("Chined displacement hull", [(y,w,b,.39,c) for y,w,b,c in stations],
                white,root,.035,section)
# The game replaces the lower shell with its passenger floor and side walls.
# Leave both ends open even when viewing the exported model by itself.
merge_parts([box("Main saloon",(side*1.841,0,1.05),(.085,8.55,1.03),white,.018)
             for side in (-1,1)],"Main saloon")
merge_parts([box("Continuous tinted glazing",(side*1.835,0,2.07),
                 (.05,8.39,1.18),saloon_glass,.009) for side in (-1,1)],
            "Continuous tinted glazing")
for row in range(7):
    for side in [-1,1]:
        box("Window seat back",(side*1.26,-2.92+row*.99,1.67),(.80,.13,.49),seat,.05)
        box("Headrest",(side*1.26,-2.92+row*.99,1.90),(.66,.16,.13),seat,.045)
for side in [-1,1]:
    for i in range(11):
        box("Saloon mullion",(side*1.865,-4.10+.82*i,2.06),(.065,.073,1.21),white,.01)
    text_obj("Vessel name","LOTTEN",(side*1.895,-side*1.13,.88),.63,navy,-side,root)
    text_obj("Home port","Stockholm",(side*1.895,side*3.08,1.04),.13,navy,-side,root)
    for end in [-1,1]:
        posts = [(side*w,end*y) for w,y in [(1.86,4.24),(1.85,4.64),(1.80,5.03),
                  (1.70,5.43),(1.52,5.83),(1.21,6.21)]]
        for x,y in posts:
            pole("Bulwark stanchion",(x,y,1.0),.029,.70,white)
        for (x,y),(xx,yy) in zip(posts,posts[1:]):
            for height in [.88,1.11,1.35]:
                tube("Boarding deck rail",(x,y,height),(xx,yy,height),.022,white)
        # Return the handrail down to the deck clear of the landing ramp.
        terminal_x = side*1.105
        pipe("Rounded landing handrail return",
             [(side*1.21,end*6.21,1.35),(side*1.17,end*6.227,1.35),
              (side*1.138,end*6.24,1.339),(side*1.115,end*6.248,1.313),
              (terminal_x,end*6.25,1.278),(terminal_x,end*6.25,.745)],
             .022,white,root)
        box("Landing handrail foot plate",(terminal_x,end*6.25,.736),
            (.138,.146,.028),steel,.010)
        for offset in (-.047,.047):
            pole("Landing handrail foot bolt",(terminal_x,end*(6.25+offset),.752),.012,.011,steel)
        for i in range(1,len(stations)):
            y,w,_,_ = stations[i-1]
            yy,ww,_,_ = stations[i]
            if (y+yy)*end > 0:
                tube("Hull rubbing strake",(side*w,y,.43),(side*ww,yy,.43),.043,white)
fender_line = material("Braided fender line",(.68,.57,.40),0,.87)
for side in (-1,1):
    for end in (-1,1):
        x, y = side*1.905, end*5.31
        rings = [[(x+r*math.cos(j*math.tau/24),y+r*math.sin(j*math.tau/24),z)
                  for j in range(24)] for z,r in
                 ((.12,.041),(.155,.085),(.205,.113),(.57,.113),(.614,.083),(.649,.035))]
        profile_loft("Hanging quarter fender",rings,rubber,root)
        eye = [(x,y+.042*math.cos(j*math.tau/24),.671+.047*math.sin(j*math.tau/24))
               for j in range(25)]
        pipe("Moulded fender eye",eye,.013,rubber,root)
        hull_x = side*1.80
        box("Fender tie plate",(hull_x,y,.721),(.110,.091,.084),steel,.008)
        pipe("Fender line and eye splice",
             [(hull_x,y-.027,.760),(x-side*.042,y-.021,.722),(x,y-.009,.678),
              (x+side*.022,y,.666),(x+side*.005,y+.019,.681),
              (x-side*.029,y+.024,.724),(hull_x,y+.021,.762)],.010,fender_line,root)
# Pilot windows angle outward above an inset white console.
# Retain a port opening through the lower coaming as well as the glazing.
coaming = [box("Wheelhouse coaming",(.9975,-.46,2.98),(.075,2.36,.42),white,.018)]
for end in (-1,1):
    coaming.append(box("Wheelhouse end",(0,end*1.1425-.46,2.98),(1.92,.075,.42),white,.016))
    coaming.append(box("Wheelhouse jamb",(-.9975,end*.815-.46,2.98),(.075,.73,.42),white,.016))
merge_parts(coaming,"Wheelhouse coaming")
for end in [-1,1]:
    lower_y = end*(1.22*.89+.016)-.46
    upper_y = end*(1.22+.016)-.46
    seal = [(-.914,lower_y,3.190),(.914,lower_y,3.190),
            (1.045,upper_y,4.685),(-1.045,upper_y,4.685)]
    for start,end_point in zip(seal,seal[1:]+seal[:1]):
        tube("Wheelhouse window seal",start,end_point,.014,rubber)
    # Park one wiper across each pane, just above the lower seal.
    for pane_x in (-.684,0,.684):
        pivot = (pane_x-.14,end*1.103-.46,3.197)
        blade_start = Vector((pane_x-.14,end*1.124-.46,3.458))
        blade_end = Vector((pane_x+.20,end*1.148-.46,3.771))
        pole("Pilot wiper spindle",pivot,.018,.027,steel)
        tube("Pilot wiper arm",pivot,(blade_start+blade_end)/2,.010,steel)
        tube("Pilot wiper blade",blade_start,blade_end,.014,rubber)
    for x in [-1.09,-.36,.36,1.09]:
        tube("Raked pilot frame",(x*.88,end*1.22*.89-.46,3.16),
             (x,end*1.22-.46,4.71),.03,white)
    for side in [-1,1]:
        tube("Wheelhouse side mullion",(side*.977,end*.45-.46,3.16),
             (side*1.09,end*.45-.46,4.71),.025,white)
    pole("Wheelhouse door jamb",(-.9975,end*.45-.46,2.990),.028,.418,white)
    box("Lower landing ramp",(0,end*6.23,.70),(1.95,.46,.11),deck)
    box("Ramp nosing",(0,end*6.40,.74),(1.95,.10,.07),rubber)
    for row_y in (6.13,6.21,6.29):
        box("Ramp anti-slip strip",(0,end*row_y,.760),(1.77,.031,.016),rubber,.004)
    for side in (-1,1):
        box("Ramp edge strip",(side*.927,end*6.20,.761),(.048,.32,.017),steel,.004)
    for side in [-1,1]:
        bitt_x, bitt_y = side*1.39, end*5.43
        if end == -1 and side == 1:
            bitt_x, bitt_y = 1.665, -4.85
        box("Mooring bitt base",(bitt_x,bitt_y,.684),(.22,.47,.034),steel,.010)
        for offset in (-.124,.124):
            pole("Mooring bitt post",(bitt_x,bitt_y+offset,.811),.049,.238,steel)
            pole("Mooring bitt head",(bitt_x,bitt_y+offset,.935),.073,.034,steel)
        for offset in (-.19,.19):
            pole("Mooring base fastener",(bitt_x,bitt_y+offset,.706),.018,.014,steel)
        box("Landing fender backing plate",(side*1.11,end*6.377,.466),
            (.467,.062,.354),steel,.018)
        box("Fender upper retaining flange",(side*1.11,end*6.384,.633),
            (.29,.075,.031),steel,.008)
        for offset in (-.085,.085):
            pole("Fender retaining bolt",(side*1.11+offset,end*6.408,.645),
                 .017,.017,steel)
        box("Landing fender",(side*1.11,end*6.33,.46),(.43,.25,.32),rubber,.095)
        # Both sliding door leaves are parked beside the through passage.
        door_x = side*1.239
        # The stern starboard panel is set inboard behind the companionway.
        station = 3.616 if end == -1 and side == 1 else 4.235
        box("Saloon door jamb",(side*1.742,end*station,1.635),(.174,.101,1.97),white,.018)
        box("Boarding door",(door_x,end*station,1.635),(.881,.075,1.954),white,.026)
        box("Boarding window gasket",(door_x,end*(station+.041),1.91),(.674,.026,.944),rubber,.009)
        box("Boarding door window",(door_x,end*(station+.049),1.91),(.63,.027,.90),glass,.010)
        box("Boarding deck lamp housing",(side*.98,end*(station+.084),2.573),
            (.30,.135,.063),steel,.016)
        box("Boarding deck lamp lens",(side*.98,end*(station+.109),2.540),
            (.241,.083,.012),white,.005)
        handle_x = side*.898
        for z in (1.098,1.272):
            box("Door handle mounting pad",(handle_x,end*(station+.043),z),
                (.078,.028,.049),steel,.008)
            tube("Door handle return",(handle_x,end*(station+.052),z),
                 (handle_x,end*(station+.101),z),.017,steel)
        tube("Door grab handle",(handle_x,end*(station+.101),1.098),
             (handle_x,end*(station+.101),1.272),.017,steel)
box("White wheelhouse roof",(0,-.46,4.76),(2.34,2.58,.12),white,.042)
# The two pitches share a polished bracket and one static render surface.
with tempfile.TemporaryDirectory() as work:
    path = Path(work) / "horn.glb"
    report = subprocess.check_output([
        "bob", "eval", "--json", "--scene", "--out", path,
        Path(__file__).with_name("lotten_horn.bob"),
    ], text=True)
    stats = json.loads(report)["parts"]
    bpy.ops.import_scene.gltf(filepath=str(path))

bpy.ops.object.select_all(action="DESELECT")
for name, count in (("Low", 1), ("High", 1), ("Foot", 1), ("Cradles", 2)):
    info = stats[name]
    assert info["watertight"] and info["volume"] > 0, name
    assert info["components"] == count and info["genus"] == 0, name
    part = bpy.data.objects[name]
    part.data.materials.clear()
    part.select_set(True)
horn = bpy.data.objects["Low"]
bpy.context.view_layer.objects.active = horn
bpy.ops.object.join()
horn.name = "Lotten twin departure horn"
horn.parent = root
horn.location.z += 1.27
horn.data.materials.append(material("Polished horn steel", (.68,.72,.74), .75,.24))
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=.000001)
bpy.ops.uv.smart_project(island_margin=.005)
bpy.ops.object.mode_set(mode="OBJECT")

for side in [-1,1]:
    for lift in (.4,.732):
        y = 1.59
        for tier in range(3):
            box("Stacked flotation platform",(side*.439,y,lift+2.45+tier*.09),(.76,1.19,.078),orange,.036)
        for offset in [-.34,.34]:
            strap_y = y+offset
            box("Raft cradle rail",(side*.439,strap_y,lift+2.399),(.84,.079,.031),steel,.006)
            box("Raft strap",(side*.439,strap_y,lift+2.55),(.78,.040,.268),rubber,.009)
            box("Raft buckle frame",(side*.619,strap_y,lift+2.697),(.103,.073,.022),steel,.006)
            box("Raft buckle webbing",(side*.619,strap_y,lift+2.710),(.075,.039,.010),rubber,.003)
            box("Raft buckle crossbar",(side*.619,strap_y,lift+2.718),(.018,.066,.012),steel,.003)
box("Mast roof backing plate",(0,-.8,4.83),(.36,.30,.027),steel,.010)
pole("Mast foot collar",(0,-.8,4.879),.085,.085,steel)
for x in (-.122,.122):
    for y in (-.887,-.713):
        cylinder("Mast foot bolt",(x,y,4.852),.018,.019,steel,False,6,root)
for x in (-.12,.12):
    tube("Mast foot brace",(x,-.8,4.850),(x*.29,-.8,5.013),.019,steel)
pole("Signal mast",(0,-.8,5.018),.046,.461,steel)
for height, width in [(5.02,.74),(5.104,.45)]:
    tube("Signal yardarm",(-width,-.8,height),(width,-.8,height),.018,steel)
for side, label in [(-1,"Left"),(1,"Right")]:
    box(label+" ferry sidelight bracket",(side*1.107,-.46,4.697),
        (.141,.24,.047),steel,.009)
    box(label+" ferry sidelight housing",(side*1.158,-.46,4.746),
        (.119,.202,.101),rubber,.017)
    box(label+" ferry sidelight lens",(side*1.222,-.46,4.746),
        (.021,.156,.067),glass,.010)
box("Mast lantern saddle",(.56,-.8,5.027),(.156,.109,.029),steel,.008)
for x in (.501,.619):
    cylinder("Mast lantern saddle bolt",(x,-.80,5.047),.012,.013,steel,False,6,root)
for y in (-.834,-.766):
    tube("Yardarm saddle clamp",(.56,y,5.033),(.56,y,4.988),.011,steel)
box("Mast lantern underside strap",(.56,-.8,4.987),(.092,.086,.016),steel,.004)
pole("Mast lantern lower housing",(.56,-.8,5.062),.055,.031,rubber)
lens_bands = [(5.074,.042)]
for band in range(5):
    z = 5.079 + band*.014
    lens_bands.extend(((z,.044),(z+.004,.050),(z+.010,.049)))
lens_bands.append((5.151,.044))
rings = [[(.56+r*math.cos(j*math.tau/32),-.8+r*math.sin(j*math.tau/32),z)
          for j in range(32)] for z,r in lens_bands]
profile_loft("Mast lantern lens",rings,white,root)
pole("Mast lantern rain cap",(.56,-.8,5.160),.057,.025,rubber)
pole("Mast lantern cap fastener",(.56,-.8,5.176),.013,.009,steel)
for x,y in [(-.8,-1.25),(.72,.16)]:
    pole("Whip antenna roof gasket",(x,y,4.828),.056,.018,rubber)
    cylinder("Whip antenna locknut",(x,y,4.849),.041,.032,steel,False,6,root)
    pole("Whip antenna insulator",(x,y,4.892),.031,.064,rubber)
    pole("Whip antenna ferrule",(x,y,4.927),.022,.028,steel)
    tube("Whip antenna",(x,y,4.928),(x,y,5.385),.012,steel)
pole("Radar mounting collar",(0,-.8,5.175),.069,.076,steel)
box("Radar drive housing",(0,-.8,5.221),(.218,.160,.087),white,.020)
radar_pivot = bpy.data.objects.new("Radar swivel", None)
bpy.context.collection.objects.link(radar_pivot)
radar_pivot.parent = root
radar_pivot.location = (0,-.8,5.275)
scanner_parts = [box("Radar scanner",(0,0,0),(.728,.121,.070),white,.017)]
# Keep rotating end caps out of the fixed galvanised batch.
scanner_steel = material("Rotating radar caps",(.49,.54,.56),.8,.27)
for x in (-.372,.372):
    scanner_parts.append(box("Radar scanner end cap",(x,0,0),(.054,.125,.073),scanner_steel,.012))
scanner_parts.append(box("Radar antenna face",(0,-.062,0),(.673,.013,.042),glass,.005))
for part in scanner_parts:
    part.parent = radar_pivot
gold = material("Signal yellow", (.99,.66,.035))
red = material("Lifebuoy vermilion", (.82,.045,.022), .04,.46)
oxide = material("Waterline oxide red", (.39,.065,.043), .13,.50)
brass = material("Funnel bronze", (.34,.13,.068), .45,.43)

# Follow the chines down to their intersection with the waterline.
for side in [-1,1]:
    vertices = []
    # Stop at the last submerged station before the keel rises above the stripe.
    for y,w,b,c in stations[1:-1]:
        shoulder = b+(c-b)*.22
        for z in [.016,.090]:
            if z < shoulder:
                fraction = .60+.29*(z-b)/(shoulder-b)
            else:
                fraction = .89+.11*(z-shoulder)/(.39-shoulder)
            vertices.append((side*w*fraction+side*.011,y,z))
    mesh = bpy.data.meshes.new("Waterline ribbon")
    mesh.from_pydata(vertices,[],[(i,i+1,i+3,i+2) for i in range(0,len(vertices)-2,2)])
    band = bpy.data.objects.new("Antifouling stripe",mesh)
    bpy.context.collection.objects.link(band)
    band.parent = root
    mesh.materials.append(oxide)

# The upper promenade wraps the wheelhouse and life-saving equipment.
passenger_decks()
# Run the rail around the deck up to the two upper stair returns.
corners = [(.68,-4.14),(-1.74,-4.14),(-1.74,4.14),(1.74,4.14),
           (1.74,-4.14),(1.59,-4.14)]
for segment,(a,b,count) in enumerate(zip(corners,corners[1:],(2,6,4,6,1))):
    for i in range(count + int(segment == 4)):
        x,y = [a[k]+(b[k]-a[k])*i/count for k in (0,1)]
        pole("Promenade baluster",(x,y,3.060),.018,.58,white)
        box("Promenade stanchion deck plate",(x,y,2.790),
            (.082,.062,.015),steel,.005)
        pole("Promenade stanchion collar",(x,y,2.814),.027,.046,steel)
        for offset in (-.028,.028):
            cylinder("Promenade deck bolt",(x+offset,y,2.801),
                     .007,.010,steel,False,6,root)
    for z in (3.040,3.350):
        tube("Promenade rail",(*a,z),(*b,z),.022,white)

bench_slats = material("Powder-coated bench slats",(.19,.35,.40),.28,.45)
for side in (-1,1):
    center = side*.83
    for offset in (-.48,.48):
        x = center + offset
        box("Bench bolted deck foot",(x,3.780,2.800),(.15,.43,.032),steel,.009)
        for y in (3.620,3.940):
            pole("Bench deck fastener",(x,y,2.823),.015,.013,steel)
        tube("Bench front support",(x,3.620,2.821),(x,3.630,3.172),.025,steel)
        tube("Bench back support",(x,3.940,2.821),(x,4.004,3.508),.025,steel)
        tube("Slat support rail",(x,3.590,3.173),(x,3.970,3.156),.019,steel)
    for row in range(5):
        box("Drainage-spaced seat slat",(center,3.596+.084*row,3.204-.004*row),
            (1.28,.065,.037),bench_slats,.009).rotation_euler.x = -.048
    for row in range(4):
        box("Ventilated bench back slat",(center,3.958+.013*row,3.293+.072*row),
            (1.28,.036,.054),bench_slats,.009)
for side in [-1,1]:
    x = side*1.976
    box("Rescue ring mounting spine",(side*1.904,3.28,1.75),
        (.045,.082,.50),steel,.010)
    for z in (1.504,1.968):
        tube("Rescue ring cradle arm",(side*1.91,3.28,z),
             (side*2.026,3.28,z),.014,steel)
    pole("Rescue ring cradle lip",(side*2.026,3.28,1.523),.014,.068,steel)
    bpy.ops.mesh.primitive_torus_add(major_radius=.227, minor_radius=.062,
            major_segments=48, minor_segments=10, location=(x,3.22,1.75),
            rotation=(0,math.pi/2,0))
    ring = bpy.context.object
    ring.name = "Rescue ring"
    ring.parent = root
    ring.data.materials.append(red)
    ring.data.materials.append(white)
    for face in ring.data.polygons:
        angle = math.atan2(face.center.y,face.center.x)
        face.material_index = int(abs(math.sin(2*angle)) < .24)
        face.use_smooth = True
    for end in [-1,1]:
        # Heavy oblique cushions absorb impacts as the ferry meets the landing.
        tube("Docking buffer",(side*1.30,end*6.18,.40),(side*1.51,end*5.97,.66),.105,rubber)
for end in [-1,1]:
    for x in [-.84,.84]:
        pole("Gate upright",(x,end*6.06,.997),.028,.574,gold)
        box("Gate deck plate",(x,end*6.048,.752),(.105,.115,.021),steel,.006)
        for offset in (-.032,.032):
            pole("Gate base bolt",(x+offset,end*6.019,.768),.009,.014,steel)
    for z in (.877,1.135):
        pole("Gate hinge collar",(-.84,end*6.06,z),.039,.061,steel)
        pole("Gate hinge pin head",(-.84,end*6.06,z+.035),.022,.013,steel)
    box("Gate latch housing",(.84,end*6.06,1.195),(.085,.082,.067),steel,.010)
    tube("Gate latch pull",(.815,end*6.093,1.198),(.747,end*6.093,1.198),.014,steel)
    landing_gate(end)

pole("Funnel deck flange",(1.36,.51,2.800),.151,.033,steel)
for index in range(4):
    angle = (index+.5)*math.tau/4
    pole("Funnel flange bolt",(1.36+.119*math.cos(angle),.51+.119*math.sin(angle),2.821),
         .016,.015,steel)
pole("Funnel",(1.36,.51,3.501),.091,1.463,brass)
rim_profile = [(4.205,.089),(4.219,.109),(4.317,.109),(4.350,.105),
               (4.353,.078),(4.338,.070),(4.244,.070),(4.226,.065)]
angles = [index*math.tau/32 for index in range(32)]
profile_loft("Recessed exhaust outlet",[
    [(1.36+radius*math.cos(angle),.51+radius*math.sin(angle),z) for angle in angles]
    for z,radius in rim_profile
],rubber,root)
blue = material("Ensign blue", (.012,.15,.43))
def flag(name,y,swedish):
    pole(name+" staff",(0,y,4.11),.032,2.68,steel)
    # Shared vertices give the fly and hem a gentle twist in the same wind.
    width,height = .88,.51
    us = sorted(set([i/12 for i in range(13)]+[.32,.46]))
    vs = [0,.38,.50,.62,1]
    coords,faces,indices = [],[],[]
    for u in us:
        for v in vs:
            coords.append((u*.16*math.sin(8*u+v*.8),y+width*u,
                           5.34-height*v-.085*u+.035*u*math.sin(7*u+v)))
    for i in range(len(us)-1):
        for j in range(len(vs)-1):
            n = i*len(vs)+j
            faces.append((n,n+len(vs),n+len(vs)+1,n+1))
            u,v = (us[i]+us[i+1])/2,(vs[j]+vs[j+1])/2
            mark = (.32<u<.46 or .38<v<.62) if swedish else abs(u-.48)*1.55+abs(v-.5)<.30
            indices.append(int(mark))
    mesh = bpy.data.meshes.new(name+" cloth")
    mesh.from_pydata(coords,[],faces)
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    mesh.materials.append(blue)
    mesh.materials.append(gold)
    for face,index in zip(mesh.polygons,indices):
        face.material_index = index
        face.use_smooth = True
flag("Swedish ensign",-2.60,True)
flag("House burgee",3.62,False)
# Stable deck datums for Godot. Blender +Y becomes Godot -Z.
for name, point in (
    ("Lower deck reference",(0,0,.68)),
    ("Promenade deck reference",(0,0,2.785)),
    ("Wheelhouse deck reference",(0,-.46,2.80)),
    ("Stair bottom reference",(1.135,-5.72,.68)),
    ("Stair top reference",(1.135,-3.79,2.785)),
    ("Wheelhouse door reference",(-1,-.46,2.80)),
):
    marker = bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(marker)
    marker.parent = root
    marker.location = point

# Opt-in export experiment. Only immutable hardware sharing a parent and
# material is joined. Keep optics, seating and runtime lookup targets separate.
if "--experimental-fixed-hardware" in sys.argv:
    for prefix in ("Promenade deck bolt", "Promenade stanchion collar",
                   "Promenade stanchion deck plate", "Bench deck fastener",
                   "Bench front support", "Bench back support", "Slat support rail"):
        parts = [obj for obj in root.children if obj.type == "MESH"
                 and (obj.name == prefix or obj.name.startswith(prefix + "."))]
        if len(parts) < 2:
            continue
        assert all(obj.parent == root and len(obj.data.materials) == 1
                   and obj.data.materials[0] == steel for obj in parts)
        bpy.ops.object.select_all(action="DESELECT")
        for obj in parts:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        parts[0].name = "Grouped " + prefix

# The lofted and lettered surfaces have no useful primitive UVs.
for obj in list(root.children_recursive):
    if obj.type == "MESH" and (not obj.data.uv_layers or obj.name.startswith(("Home port","Vessel name"))):
        unwrap_body(obj)

export_vehicle(root,"lotten.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=os.path.join(SOURCE_DIR,"Lotten.blend"))
