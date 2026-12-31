"""Generate ten compact road bodies. Run in Blender after installing Bob."""
import re
import sys
from pathlib import Path
from math import pi, cos, sin
import bpy
from mathutils import Vector, geometry
sys.path.insert(0,str(Path(__file__).parent))
from specialist_parts import attach, Vehicle, bob_parts, Batch, pivot, finish, save, ROOT, DARK, LIGHT, TYRE, TRIM, STEEL

# Nose glass, roof start/end, backlight, roof crest, tumblehome, default enamel.
profiles = {
    'Pinna': (-1.026,-.495,1.388,1.566,1.618,.102,'95b947'),
    'Tindra': (-1.30,-.31,1.015,1.684,1.974,.206,'e36c40'),
    'Ylva': (-1.151,-.265,.895,1.657,1.916,.235,'bc243c'),
    'Glimt': (-1.078,-.312,1.385,1.965,1.877,.164,'3053a2'),
    'Tour': (-1.165,-.188,1.816,2.209,1.904,.202,'16695f'),
    'Otta': (-1.176,-.229,1.798,2.226,1.921,.171,'bfc6ce'),
    'Sal': (-.932,-.093,.915,1.687,1.882,.208,'526679'),
    'Juni': (-1.227,-.316,.828,1.829,2.034,.254,'dfad25'),
    'Dunge': (-1.167,-.295,1.477,2.068,1.912,.173,'616949'),
    'Brygga': (-1.39,-.77,1.898,2.087,1.801,.092,'c7c4b8')
}
keys = ['fait_pinna','renaud_tindra','toya_ylva','voksmark_glimt','pejo_tour',
        'skova_otta','volva_sal','nissla_juni','dassa_dunge','citron_brygga']
parts = bob_parts("everyday")
white = 'ffffff'
def registration_plate(trim, sign, plate, index):
    """Continuous sans strokes for the original AHT registrations, in mm."""
    def point(x, y, depth):
        return (sign*(centre+x)*.001, .557+y*.001, sign*(plate+depth))

    def solid(path):
        trim.loft([[point(x, y, z) for x,y in path] for z in depths], DARK)

    def countered(*loops):
        # Close both faces around the holes without covering the plate beneath.
        # Rotate only the tessellation input so horizontal strokes do not share scan lines.
        rings = [[Vector((10*x-y, x+10*y)) for x,y in ring] for ring in loops]
        caps = geometry.tessellate_polygon(rings)
        vertices = [v for ring in rings for v in ring]
        for a,b,c in caps:
            assert (vertices[b]-vertices[a]).cross(vertices[c]-vertices[a]) != 0
        points = [p for ring in loops for p in ring]
        n = len(points)
        faces = caps + [tuple(i+n for i in face) for face in caps]
        start = 0
        for ring in loops:
            for i in range(len(ring)):
                a, b = start+i, start+(i+1)%len(ring)
                faces.append((a,b,b+n,a+n))
            start += len(ring)
        trim.add([point(x,y,z) for z in depths for x,y in points], faces, DARK)

    depths = (.0105, .0155)
    for letter,centre in zip(f"AHT0{index}5", (-160,-94,-28,68,134,200)):
        if letter == "A":
            outline = [(-28,-37),(-8,37),(8,37),(28,-37),(14,-37),(10,-20),
                       (-10,-20),(-14,-37),(-7,-8),(0,19),(7,-8)]
            caps = [(0,1,9,8),(1,2,9),(2,3,10,9),(3,4,5,10),
                    (5,6,8,10),(6,7,0,8)]
            walls = [(i,j,j+11,i+11) for ring in [list(range(8)),[8,9,10]]
                     for i,j in zip(ring,ring[1:]+ring[:1])]
            trim.add([point(x,y,z) for z in depths for x,y in outline],
                     caps+[tuple(i+11 for i in face) for face in caps]+walls, DARK)
        elif letter == "H":
            solid([(-25,-37),(-25,37),(-12,37),(-12,7),(12,7),(12,37),
                   (25,37),(25,-37),(12,-37),(12,-6),(-12,-6),(-12,-37)])
        elif letter == "T":
            solid([(-26,37),(26,37),(26,24),(7,24),(7,-37),(-7,-37),(-7,24),(-26,24)])
        elif letter == "0":
            outer = [(13,37),(25,25),(25,-25),(13,-37)]
            inner = [(6,24),(12,18),(12,-18),(6,-24)]
            trim.loft([[point(s*x,s*y,depths[k]) for (x,y),k in
                        [(a,0),(a,1),(b,1),(b,0)]]
                       for s in (1,-1) for a,b in zip(outer,inner)], DARK, closed=True)
        elif letter == "1":
            solid([(-18,20),(-2,37),(10,37),(10,-24),(22,-24),(22,-37),
                   (-20,-37),(-20,-24),(-4,-24),(-4,17),(-18,4)])
        elif letter == "2":
            solid([(-25,15),(-22,27),(-12,37),(11,37),(23,27),(25,12),(20,1),
                   (-10,-24),(25,-24),(25,-37),(-25,-37),(-25,-23),(9,9),
                   (11,18),(6,24),(-6,24),(-12,15)])
        elif letter == "3":
            solid([(-24,37),(23,37),(23,24),(7,7),(18,3),(25,-7),(25,-23),
                   (12,-37),(-12,-37),(-24,-26),(-26,-15),(-13,-15),(-7,-24),
                   (6,-24),(12,-18),(12,-10),(6,-5),(-8,-5),(-8,7),(8,24),(-24,24)])
        elif letter == "4":
            countered([(3,37),(18,37),(18,-9),(26,-9),(26,-22),(18,-22),
                       (18,-37),(5,-37),(5,-22),(-26,-22),(-26,-9)],
                      [(-12,-9),(5,-9),(5,17)])
        elif letter in "69":
            # The two bowls are half-turns of each other.
            s = 1 if letter == "6" else -1
            outer = [(19,37),(-6,4),(12,4),(25,-8),(25,-25),(13,-37),
                     (-12,-37),(-25,-24),(-25,-7),(-19,7),(2,37)]
            inner = [(-12,-13),(-12,-20),(-7,-25),(7,-25),(12,-20),
                     (12,-13),(7,-8),(-7,-8)]
            countered(*[[(s*x,s*y) for x,y in loop] for loop in (outer, inner)])
        elif letter == "7":
            solid([(-24,37),(25,37),(25,24),(-5,-37),(-20,-37),(10,24),(-24,24)])
        elif letter == "8":
            outer = [(-13,37),(13,37),(24,26),(24,10),(16,1),(25,-8),
                     (25,-26),(14,-37),(-14,-37),(-25,-26),(-25,-8),(-16,1),
                     (-24,10),(-24,26)]
            inner = [(-11,20),(-11,13),(-6,7),(6,7),(11,13),(11,20),(6,25),(-6,25)]
            countered(outer, inner, [(-x,-y) for x,y in inner])
        else:
            solid([(23,37),(-21,37),(-23,-4),(5,-4),(12,-10),(12,-19),
                   (6,-25),(-7,-25),(-13,-18),(-26,-18),(-22,-29),(-11,-37),
                   (10,-37),(21,-31),(25,-21),(25,-7),(18,4),(7,9),(-10,9),
                   (-9,24),(23,24)])

def suv_cladding(trim, side, w, b, r, flare):
    """Sweep one closed moulding from the rear bumper to the front bumper."""
    hub = r-.062
    # Match the tyre opening and turn the two lower edges into the sill.
    profile = [(-.014,-.055),(-.014,.014),(.029,.026+flare*.56),
               (.083,.012+flare*.28),(.093,-.065)]

    def arch(axle, angle):
        # Square the outer shoulders while leaving the circular tyre envelope intact.
        shoulder = .035*sin(2*angle)**2
        ring = []
        for dr,x in profile:
            radius = r+dr+shoulder*max(0,dr)/.093
            ring.append((side*(w+x),hub+radius*sin(angle),axle+radius*cos(angle)))
        return ring

    def foot(axle, direction, outer):
        heights = (.218,.218,.268,.368,.388) if outer else (.212,.212,.274,.388,.409)
        return [(side*(w+x),height,axle+direction*(r+dr))
                for (dr,x),height in zip(profile,heights)]

    def corner(direction):
        # Tuck the return into the rounded bumper outside the wheel sweep.
        return [[(side*(w+x-inset),height,direction*z)
                 for (_,x),height in zip(profile,(.239,.239,.278,.383,.403))]
                for z,inset in [(2.175,.017),(2.253,.069),(2.285,.139)]]

    rings = corner(1)[::-1]
    for axle in (b,-b):
        rings.append(foot(axle,1,axle>0))
        rings.extend(arch(axle,pi*k/14) for k in range(15))
        rings.append(foot(axle,-1,axle<0))
    # Graphite moulded plastic uses the existing non-metallic trim palette.
    trim.loft(rings+corner(-1),TRIM)
    # Raised shield behind the front tyre and contrasting sill insert.
    trim.loft([[(side*(w+dx),y,z) for z,y in
                [(-.933,.32),(-.74,.32),(-.746,.707),(-.785,.741),(-.881,.733),(-.922,.587)]]
               for dx in (-.009,.029)],DARK)
    for y in (.49,.55,.61):
        trim.box((side*(w+.03),y,-.821),(.009,.025,.113),TRIM)
    trim.loft([[(side*(w+dx),y,z) for dx,y in
                [(.026,.296),(.066,.304),(.066,.337),(.026,.352)]]
               for z in (-.713,.801)],TYRE)


def build(i,label,l,b,w,r,h,n,t):
    a,f,g,d,H,inset,colour = profiles[label]
    key = keys[i]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    car = Vehicle.__new__(Vehicle)
    car.parts,car.wheels = parts,{}
    car.root = pivot(label)
    car.root.rotation_euler.z = pi
    car.paint = finish('Interior and running gear',.11,.46)
    car.static = trim = Batch()
    paint, glass, stop, reverse, head = [Batch() for j in range(5)]
    u = w-inset
    bow = [.042,.156,.121,.043,.061,.084,.064,.148,.037,.052][i]
    rise = [.022,.101,.164,.043,.083,.061,.054,.212,.028,.02][i]
    flare = [.023,.039,.073,.026,.046,.039,.032,.091,.069,.021][i]
    sweep = [.122,.259,.289,.173,.224,.205,.168,.285,.113,.154][i]
    y = H-.075-bow*.49
    def bulge(z):
        return flare*max(0,1-((abs(z)-b)/.787)**2)
    def belt(z):
        return h+rise*min(1,max(0,(z-.23)/(d-.23)))**2
    def corner(x):
        return sweep*(abs(x)/w)**3
    roof = trim if i in (1,2,7) else paint
    roof_colour = ['ffffff','fff3d4','201e2b','ffffff','ffffff','ffffff','ffffff','152338','ffffff','ffffff'][i]
    lift = .09 if i in (7,8) else 0
    compact = label == "Pinna"
    seat = .38 if compact else .507+lift
    deck = .12 if compact else seat-.377
    trim.box((0,deck-.024,0),(1.185,.048,1.63),DARK,.078)
    # Close the open sides and toe end between the floor pan and the sills.
    for side in (-1, 1):
        trim.box((side*.603,deck+.099,-.56),(.038,.216,.502),DARK)
    trim.box((0,deck+.099,-.801),(1.17,.216,.036),DARK)
    trim.box((0,deck+.084,.24),(1.386,.137,1.164),TRIM,.036)
    for s in (-1,1):
        # Both Bob pressings retain the negative space swept by the tyres.
        points,faces=parts[label]
        if label == "Glimt":
            points = [(x-.086 if z > l-.29 and Y > .99 else x,Y,z) for x,Y,z in points]
        paint.add([(s*(x-(sweep+.043)*max(0,(abs(z)-l+.418)/.302)**1.64),Y,z)
                   for x,Y,z in points],faces,white)
        stations = [a+(d-a)*k/12 for k in range(13)]
        def waist(z):
            width = w+bulge(z)
            Y = belt(z)
            return [(s*x,v,z) for x,v in [(w-.112,h-.21),(w-.007,h-.19),
                (width,h-.145),(width+.008,Y-.108),(width-.013,Y-.051),
                (w-.046,Y+.007),(w-.103,Y+.019),(w-.14,Y-.012)]]
        paint.loft([waist(z) for z in stations],white)
        # Only the rear haunch needs a separate pressing.
        haunch = []
        for j in range(8):
            v=j/7
            z=(d-.026)*(1-v)+max(d+.071,l-.257)*v
            Y=belt(d)*(1-v)+t*v+.035*sin(pi*v)
            width=w+bulge(z)-(.066+sweep*.206)*v**3
            low=max(2*r-.017,Y-.247)
            if label == "Glimt":
                # Carry the shoulder into the rounded tail instead of a pointed return.
                Y += .034 * (1-v)
                width -= .035 * v
            inner = min(w-.187, width-.094) if label == "Glimt" else w-.187
            haunch.append([(s*x,hi,z) for x,hi in
                           [(w-.178,low-.021),(width-.009,low),(width+.003,Y-.129),
                            (width-.012,Y-.078),(width-.071,Y-.036),(inner,Y-.042)]])
        paint.loft(haunch,white)
        trim.loft([[(s*(w+dx),belt(z)+dy,z) for dx,dy in
                    [(-.1,.014),(-.057,.002),(-.05,.024),(-.088,.045)]]
                   for z in [a+.011]+stations[1:-1]+[d-.012]],DARK)
        if label == "Dunge":
            suv_cladding(trim,s,w,b,r,flare)
        else:
            trim.box((s*(w-.028),.267,0),(.079,.097,b*2-r*2-.034),TYRE,.019)
        for z in [-b,b]:
            radius = r-.062
            # XL drawing, 1553 mm front track and 1567 mm rear track.
            track = (.7765 if z < 0 else .7835) if label == "Brygga" else w-.104
            if compact:
                track = .7015 if z < 0 else .703
            spin = pivot('Rolling wheel '+str(s)+' '+str(z),car.root,(s*track,radius,z))
            if not car.wheels:
                wheel = Batch()
                section = [(-.09,.49),(-.106,.78),(-.074,.96),(-.049,1),
                           (.049,1),(.074,.96),(.106,.78),(.09,.49)]
                if compact:
                    # 185/65 R15, with the bead meeting the 15-inch rim.
                    section = [(x*.0925/.106, .59 if m == .49 else m) for x,m in section]
                wheel.loft([[(x,radius*m*sin(j*pi/12),radius*m*cos(j*pi/12)) for x,m in section]
                            for j in range(24)],TYRE,True)
                rim = .1905 if compact else radius*.532
                wheel.rod((-.087,0,0),(.085,0,0),rim+.01 if compact else radius*.565,DARK,24)
                wheel.ring((.091,0,0),(1,0,0),rim,.016,LIGHT,24,5)
                spokes = 10 if i in (5,6) else 5+i%4
                # Keep the thick spoke roots behind the 116 mm hub face.
                root_x = .088 if i in (5,6) else .082
                spoke_end = rim if compact else radius*.533
                for k in range(spokes):
                    angle = 2*pi*k/spokes + (.128*(-1)**k if i == 6 else 0)
                    wheel.rod((root_x,0,0),(.094,spoke_end*cos(angle),spoke_end*sin(angle)),
                              .018 if i in (5,6) else .029,STEEL if i in (2,7,8) else LIGHT,6)
                wheel.rod((.076,0,0),(.116,0,0),.068,STEEL,12)
                obj=wheel.build('Tire and alloy',spin,car.paint,smooth=True)
                car.wheels[0]=obj.data
            else:
                obj=attach(bpy.data.objects.new('Tire and alloy',car.wheels[0]),spin,(0,0,0))
            if s<0: obj.rotation_euler.z=pi
            trim.rod((s*.012,radius,z),(s*(w-.078),radius,z),.075,TRIM)
            # Form a continuous wheel lip instead of a chain of straight rods.
            band = [.046,.031,.061,.025,.039,.024,.021,.093,.083,.04][i]
            surround = trim if i in (0,7,8,9) else paint
            lip_width = .043 if compact else .026+flare*.56
            def lip(angle):
                return [(s*(w+x),radius+R*sin(angle),z+R*cos(angle)) for R,x in
                    [(r-.014,-.055),(r-.014,.014),(r+band*.35,lip_width),
                     (r+band,.012+flare*.28),(r+band+.01,-.065)]]
            # Recessed mudguard closes the view into the opposite wheel well.
            trim.loft([[(s*(w-dx),radius+R*sin(angle),z+R*cos(angle))
                        for dx,R in [(.047,r-.011),(.392,r-.012),(.404,r+.018),(.049,r+.021)]]
                       for angle in [pi*k/12 for k in range(13)]],TYRE)
            # Cover the inboard opening down to the sill. The former hub disc
            # left daylight between its edge and the wheelhouse crown.
            reach = r + .016
            back = [(.219, z+reach)] + [
                (radius+reach*sin(pi*k/8), z+reach*cos(pi*k/8)) for k in range(9)
            ] + [(.219, z-reach)]
            trim.loft([[(s*(w-dx), y, depth) for y,depth in back]
                       for dx in (.393,.419)], TYRE)
            if label != "Dunge":
                surround.loft([lip(pi*k/14) for k in range(15)],TYRE if surround is trim else white)
        # Curved glass follows the rake of each cabin. Pillars widen below the roof.
        pp = [.44,.56,.47,.413,.373,.395,.427,.515,.39,.357][i]
        rear = [.103,.149,.174,.21,.091,.116,.14,.214,.18,.114][i]
        def frame(v):
            curve = 4*v*(1-v)
            x = w-.074+(u-w+.074)*v+.033*curve
            return (x,h+(y-h)*v,a+(f-a)*v-bow*.88*curve,d+(g-d)*v+bow*curve)
        levels = [0,.24,.53,.78,.935,1]
        for post in range(3):
            rings = []
            for v in levels:
                x,Y,z0,z1 = frame(v)
                z = [z0,pp-.068*v,z1][post]
                wide = [.056+.025*v,.048,rear*(.83-.23*v)][post]
                lo = Y+(1-v)*(belt(z)-h)-.017+.024*v
                return_scale = .36 + .36*v if label == "Glimt" and post == 2 else 1
                if post==2 and label in ("Tindra","Ylva","Dunge"):
                    return_scale = .57+.23*v
                    lo -= .049*(1-v)
                rings.append([(s*(x+dx),lo,z+wide*k*return_scale) for dx,k in
                              [(-.054,-.95),(.016,-1),(.038,-.74),(.038,.74),(.009,1),(-.054,.94)]])
            dark = post==1 or (i in (1,7) and post==2)
            (trim if dark else paint).loft(rings,DARK if dark else white)
        panes=[]
        for v in levels:
            x,Y,z0,z1 = frame(v)
            panes.append([(s*(x+dx),Y+(1-v)*(belt(z)-h),z)
                          for dx,z in [(-.007,z0+.033),(.007,z0+.033),(.007,z1-.054),(-.007,z1-.054)]])
        glass.loft(panes,'87b7c8')
        if i in (0,4,5,8,9):
            trim.rod((s*(w-.074),belt(1.245),1.245),(s*u,y,1.144),.036,DARK)
            if label == "Dunge":
                # Rise out of the curved roof at both ends of a low, flat rail.
                rail = [(f+.015,-.069,-.033),(f+.112,-.046,.026),
                        (f+.189,-.036,.051),(f+.352,-.026,.061),
                        (f+.41,.022,.063),(g-.405,.022,.063),
                        (g-.351,-.025,.061),(g-.19,-.036,.051),
                        (g-.108,-.046,.025),(g-.012,-.069,-.033)]
                trim.loft([[(s*(u-.109+dx),H+dy,z) for dx,dy in
                            [(-.037,lo),(.037,lo),(.037,hi-.012),(.021,hi),
                             (-.023,hi),(-.037,hi-.012)]] for z,lo,hi in rail],TRIM)
            else:
                rail_height = H-.028 if label == "Brygga" else H
                if compact:
                    rail_height = H-.037
                for z in (f+.174,g-.17):
                    trim.rod((s*(u-.109),H-.082,z),(s*(u-.109),rail_height+.049,z),.029,DARK)
                trim.rod((s*(u-.109),rail_height+.046,f+.142),(s*(u-.109),rail_height+.046,g-.134),.03,STEEL)
        for z,lo in [(-.729,.30),(.417,.293)]:
            trim.rod((s*(w+.004),lo,z),(s*(w+.004),h-.203,z),.007,TRIM,5)
            trim.rod((s*(w+.004),h-.204,z),(s*(w+bulge(z)+.014),h-.106,z),.007,TRIM,5)
            trim.rod((s*(w+bulge(z)+.014),h-.107,z),(s*(w-.038),h+.009,z),.007,TRIM,5)
        if label != "Dunge":
            trim.rod((s*w,.348,-.732),(s*w,.348,.417),.006,TRIM,5)
            trim.rod((s*w,.349,.415),(s*w,.348,b-r-.038),.006,TRIM,5)
        trim.rod((s*(w+.004),2*r-.054,b),(s*(w+bulge(b)+.01),belt(b)-.083,b-.077),.007,TRIM,5)
        if i == 9:
            # Segmented impact mouldings, sill insert and sliding-door track.
            for lo,hi in [(-.98,-.736),(-.713,.399),(.433,.972)]:
                trim.loft([[(s*(w+dx),Y,z) for dx,Y in
                            [(-.012,.338),(.017,.348),(.022,.39),(.022,.54),(.019,.573),(-.012,.584)]]
                           for z in (lo,hi)],TYRE)
            for z in [-.54,-.185,.17,.59]:
                trim.box((s*(w+.027),.46,z),(.014,.117,.25),STEEL if z==-.54 else TRIM)
                trim.box((s*(w+.032),.46,z),(.016,.075,.207),DARK)
            trim.loft([[(s*(w+bulge(z)+dx),belt(z)+dy,z) for dx,dy in
                        [(-.015,-.17),(.016,-.17),(.019,-.15),(.018,-.122),(-.015,-.121)]]
                       for z in (1.22,1.52,1.75,1.91,2.03)],TRIM)
            trim.rod((s*(w+.015),.60,.412),(s*(w+.014),h-.177,.412),.012,DARK,6)
        elif compact:
            for start,end in [(-.713,.399),(.431,.706)]:
                trim.loft([[(s*(w+dx),Y,z) for dx,Y in
                            [(-.012,.302),(.019,.311),(.027,.494),(.02,.53),(-.012,.537)]]
                           for z in (start,end)],TYRE)
                trim.box((s*(w+.026),.475,(start+end)*.5),(.014,.073,end-start-.017),STEEL)
        elif i == 7:
            trim.box((s*w,.404,.011),(.033,.095,2*(b-r)-.043),TRIM,.014)
        for z in [.236,1.086]:
            handle = w+bulge(z)+.014
            if label == "Brygga":
                handle = min(handle,.9005)
            if compact:
                handle = min(handle,.8075)
            trim.box((s*handle,belt(z)-.115,z),(.047,.039,.159),LIGHT,.018)
        mirror = .9405 if label == "Brygga" else w+.112
        if compact:
            mirror = .828
        trim.rod((s*(w-.067),h,a+.225),(s*(w+.085),h+.099,a+.29),.032,TRIM)
        trim.loft([[(s*(mirror+dx*cos(k*pi/6)),h+.123+dy*sin(k*pi/6),a+z)
                    for k in range(12)] for dx,dy,z in [(.041,.032,.176),(.109,.065,.231),(.113,.066,.328),(.101,.057,.345)]],DARK)
        trim.loft([[(s*(mirror+.092*cos(k*pi/6)),h+.123+.048*sin(k*pi/6),a+z)
                   for k in range(12)] for z in (.34,.351)],LIGHT)
        first=len(trim.vertices)
        seat_x = .363 if compact else .405
        car.operator((s*seat_x,seat,.097),wheel=s<0,lever=False)
        for j in range(first,len(trim.vertices)):
            x,Y,z=trim.vertices[j]
            trim.vertices[j]=(x,max(Y,deck-.007),z)
        # Recessed front and rear amber lens mounts.
        pivot("Front flasher "+str(s),car.root,(s*(w-.262),n-.362,-l+corner(w-.262)-.021))
        pivot("Rear flasher "+str(s),car.root,(s*(w-.342),t-.148,l-corner(w-.342)+.019))
        trim.rod((s*(w-.673),h+.009,a-.008),(s*.358,h+.092,a+.034),.012,TYRE,6)
        trim.rod((s*.358-.218,h+.068,a+.022),(s*.358+.212,h+.11,a+.046),.012,TYRE,6)
    crown = []
    for k in range(11):
        v = k/10
        z = f-.087+(g-f+.185)*v
        end = abs(2*v-1)
        high = H+.008-bow*.63*end**2-.036*end**6
        W = u+.056-.04*end**4
        crown.append([(x*W,high-dy,z) for x,dy in [(-1,.103),(-.986,.067),(-.923,.034),
                  (-.733,.013),(-.41,.003),(0,0),(.41,.003),(.733,.013),(.923,.034),
                  (.986,.067),(1,.103),(.965,.134),(.843,.097),(0,.077),(-.843,.097),(-.965,.134)]])
    if compact:
        # A shallower headliner leaves room over both seated occupants.
        for ring in crown:
            for index in (12,13,14):
                x,Y,z = ring[index]
                ring[index] = (x,Y+.03,z)
    roof.loft(crown,roof_colour)
    for sign in (-1,1):
        rings=[]
        for v in levels:
            x,Y,z0,z1=frame(v)
            z=z0 if sign<0 else z1
            high=Y+(1-v)*(belt(z)-h)-.024+.041*v
            rings.append([(x*X,high,z+sign*(dz+.056*(1-X**2))) for dz,path in
                         [(-.009,range(-4,5)),(.009,range(4,-5,-1))] for j in path for X in [j*.246]])
        glass.loft(rings,'9cc5db')
    if label in ("Pinna","Tindra","Ylva","Dunge"):
        # Follow the outer facet boundaries of the first full backlight row.
        # The rubber lip seats 0.4 mm into the glass across its entire length.
        edge = rings[1][9:14]
        height = edge[-1][1]
        reach = .58 if label=="Dunge" else .51
        def surface(x):
            for (right,_,zr),(left,_,zl) in zip(edge,edge[1:]):
                if left <= x <= right:
                    return zl+(zr-zl)*(x-left)/(right-left)
            raise ValueError("Rear blade outside the glass")
        stations = [.076]+[x for x,_,_ in reversed(edge) if .076<x<reach]+[reach]
        trim.loft([[(x,height+dy,surface(x)+dz) for dy,dz in
                    [(-.001,-.0004),(-.012,.021),(-.007,.03),(.007,.03),
                     (.012,.021),(.001,-.0004)]] for x in stations],TYRE)
        # The pivot sits just above the lower window seal.
        _,yb,zb = rings[0][13]
        pivot_y = yb+.29*(height-yb)
        pivot_z = zb+.29*(surface(0)-zb)
        trim.rod((0,pivot_y,pivot_z-.012),(0,pivot_y,pivot_z+.046),.032,DARK,12)
        middle = reach*.59
        trim.loft([[(x,y0+dy,z0+dz) for dy,dz in
                    [(-r,-.01),(-r,.011),(r,.011),(r,-.01)]]
                   for x,y0,z0,r in [(0,pivot_y,pivot_z+.037,.019),
                                    (.086,pivot_y+.039,pivot_z+.028,.016),
                                    (middle,height,surface(middle)+.033,.011)]],DARK)
        seal = [Vector(a).lerp(Vector(b),.34) for a,b in zip(rings[0][9:],rings[1][9:])]
        trim.loft([[(x*.98,y0+dy,z0+dz) for dy,dz in
                    [(-.059,-.014),(-.052,.046),(.014,.014),(.017,-.015)]]
                   for x,y0,z0 in seal],DARK)
    if label == "Glimt":
        # Follow the backlight's camber, including the lip above the tailgate.
        sill = belt(d) + .032
        trim.loft([[(x, sill + dy, d - .038 + .056*(1-fraction**2) + dz)
                    for dy,dz in [(-.019,-.023),(-.019,.021),(.036,.017),(.036,-.02)]]
                   for j in range(-4,5) for fraction in [j*.242] for x in [(w-.074)*fraction]], DARK)
        trim.rod((0,sill+.017,d+.015),(0,sill+.042,d+.050),.031,TYRE,10)
        trim.rod((0,sill+.042,d+.050),(.34,sill+.083,d-.011),.017,DARK,6)
        trim.loft([[(x,sill+.084+dy,d-.026-.056*(x/(w-.074))**2+dz)
                    for dy,dz in [(-.011,-.014),(-.011,.012),(.011,.009),(.011,-.014)]]
                   for x in (.12,.34,.57)], TYRE)
    # The short wheelbase brings the front arches under the dash and the
    # rear arches alongside the bench. Keep both out of the swept tyres.
    trim.box((0,seat+.25,-.873),(.856 if compact else 1.012,.367,.336),DARK,.075)
    trim.box((0,seat+.445,-.831),(1.352,.089,.37),TRIM,.081)
    trim.box((0,seat+.373,-.697),(.315,.199,.063),DARK,.031)
    trim.box((0,seat+.383,-.658),(.276,.153,.021),'428494')
    for x in [-.48,-.338]:
        trim.rod((x,seat+.38,-.716),(x,seat+.38,-.681),.061,STEEL,16)
        trim.rod((x,seat+.38,-.686),(x,seat+.38,-.67),.052,DARK,16)
        trim.rod((x,seat+.38,-.668),(x-.027,seat+.409,-.668),.005,'ed6951',5)
    trim.box((0,seat-.104,1.05),(1.14 if compact else 1.34,.24,.546),TRIM,.073)
    trim.box((0,seat+.24,1.31),(1.14 if compact else 1.341,.697,.19),DARK,.08)
    for s in (-1,1):
        trim.box((s*(.395 if compact else .459),seat+.61,1.312),(.304,.152,.135),TRIM,.058)
    # Record the front plate strip before unwrapping so the fittings UVs stay stable.
    plate_offsets = {}
    def plate_box(center, size, colour):
        first = len(trim.vertices)
        trim.box(center, size, colour)
        if center[2] < 0:
            for index in range(first, len(trim.vertices)):
                plate_offsets[index] = -2 * center[0]

    for sign,top,end in [(-1,n,a),(1,t,d)]:
        # Rounded plan corners and rolled edges of the hood and tailgate.
        rings=[]
        lower=[]
        for k in range(-10,11):
            p=k/10
            X=(w-.031)*p
            edge=abs(p)**8
            nose=max(b+r+.112,l-corner(X)-.061*edge)
            high=top-.057*p*p-.035*edge
            back=belt(end)+.019-.041*p*p-.031*edge
            Z=min(abs(end)-.032,nose-.227)
            gap=nose-Z
            rings.append([(X,V,sign*z) for V,z in [
                (.311,nose-.081),(.354,nose-.008),(.468,nose+.008),
                (high-.137,nose),(high-.077,nose-.038),(high-.028,nose-.091),
                (high+.003,nose-gap*.38),(high+(back-high)*.64+.025,nose-gap*.7),
                (back,Z),(back-.09,Z-.004),(high-.092,nose-.088),(.338,nose-.105)]])
            if sign < 0 and abs(k) == 10:
                # Return the bumper lip into the cheek instead of ending flush.
                for j in (0, 10, 11):
                    x0, height, depth = rings[-1][j]
                    rings[-1][j] = (x0, height, depth+.026)
                # Roll the outer hood edge down over the side pressing. Extend the
                # underside farther than the crown so the join stays closed.
                for j, drop in enumerate((.016, .036, .024, .083, .046), start=6):
                    _, height, depth = rings[-1][j]
                    rings[-1][j] = (p*(w-.004), height-drop, depth)
            lower.append([(X*.984,V,sign*(nose+z)) for V,z in
                         [(.238,-.067),(.26,-.021),(.312,.014),(.377,.008),(.412,-.044),(.37,-.085)]])
        paint.loft(rings,white)
        trim.loft(lower,TYRE)
        plate = l+.07 if sign<0 else l
        if sign<0:
            trim.box((0,.553,-l-.03),(.479,.086,.093),TRIM)
        trim.box((0,.557,sign*plate),(.505,.111,.025),'f4f3e7',.011)
        plate_box((-.225,.558,sign*(plate+.017)),(.042,.104,.012),'24518d')
        if not compact or sign > 0:
            trim.box((0,.334,sign*(l+.014)),(.963,.032,.022),LIGHT)
        registration_plate(trim, sign, plate, i)
    # Bands follow the actual rounded fascias on both ends. Coordinates give
    # lateral station, centre height and lens thickness at each station.
    def strip(batch,side,sign,stations,colour,depth=.027):
        batch.loft([[(side*x,Y+dy*width,sign*(l-corner(x)-.074*(x/w)**8+depth+dz))
                     for dy,dz in [(-.5,-.048),(-.49,-.007),(-.36,0),(.36,0),(.49,-.008),(.5,-.042)]]
                    for x,Y,width in stations],colour)
    def intake(low,high,base,cap,finish,depth=.022):
        trim.loft([[(x,Y,-l+corner(x)+dz-depth) for Y,W in [(low,base),(high,cap)]
                   for x,dz in ([(p*W,.082),(p*W,0)] if Y==low else [(p*W,0),(p*W,.082)])]
                   for p in [-1,-.923,-.71,-.39,0,.39,.71,.923,1]],finish)
    if compact:
        # Wrap the lower skid plate around the bumper. The vent returns
        # and lamp pods use the same material batches as the surrounding trim.
        def front_pad(batch, x, y, width, height, depth, colour):
            shape = [(-.8,-1),(.8,-1),(1,-.55),(1,.55),(.8,1),(-.8,1),(-1,.55),(-1,-.55)]
            batch.loft([[(x+i*width*k, y+j*height*k, -l+corner(x+i*width*k)-dz)
                         for i,j in shape] for k,dz in [(1,depth-.037),(.96,depth)]], colour)
        guard = [(.206,.344,.142),(.39,.342,.148),(.476,.348,.172),
                 (.63,.354,.17),(.68,.356,.072)]
        strip(trim,1,-1,[(-x,y,h0) for x,y,h0 in reversed(guard)]+guard,STEEL,.061)
        for side in (-1,1):
            for col in range(3):
                for row in range(2):
                    front_pad(trim,side*(.064+.126*col),.313+.061*row,.054,.021,.068,DARK)
            front_pad(trim,side*.541,.373,.108,.043,.069,DARK)
            front_pad(head,side*.541,.373,.082,.014,.078,white)
            trim.ring((side*.546,.303,-l-.026),(0,0,1),.033,.011,'b72b21',10,5)
            front_pad(trim,side*.553,.535,.115,.129,.027,TYRE)
            x = side*.397
            trim.rod((x,.654,-l+.031),(x,.654,-l-.043),.077,TYRE,12)
            trim.rod((x,.654,-l-.038),(x,.654,-l-.049),.053,STEEL,12)
            head.rod((x,.654,-l-.046),(x,.654,-l-.055),.039,white,12)
        trim.box((0,.711,l+.0065),(.731,.065,.037),TYRE,.018)
    # Different air dams, lattice orientation and radiator openings.
    lo,hi,base,cap = [
        (.44,.49,.368,.372),(.36,.612,.527,.414),(.328,.766,.669,.365),
        (.357,.604,.869,.792),(.389,.826,.277,.529),(.614,.856,.369,.482),
        (.575,.902,.369,.384),(.395,.949,.233,.519),(.696,.99,.645,.677),
        (.369,.731,.503,.452)][i]
    intake(lo-.02,hi+.022,base+.024,cap+.025,STEEL if i in (5,6,7) else TRIM)
    intake(lo,hi,base,cap,DARK,.036)
    if i in (4,5,6,8):
        for j in range(-6,7):
            x=j*min(base,cap)/7
            trim.rod((x,lo+.005,-l+corner(x)-.041),(x,hi-.005,-l+corner(x)-.041),.009,STEEL,5)
    elif not compact:
        for j in range(1,4):
            width=(base+(cap-base)*j/4)-.042
            Y=lo+(hi-lo)*j/4
            strip(trim,1,-1,[(k*width/4,Y,.018) for k in range(-4,5)],TRIM,.059)
    if i in (0,1,3,9):
        base, cap = (.36,.38) if compact else (.47,.49)
        intake(n-.271,n-.159,base,cap,DARK,.014 if i == 9 else .022)
    if i in (5,6,8):
        intake(.365,.484,.761,.683,TYRE)
    trim.rod((0,n-.222,-l+.059),(0,n-.222,-l-.064),.054,LIGHT,10)
    # Lamp graphics are part of the working light meshes, including upper DRLs.
    beams = [
        [(.46,.79,.124),(.507,.799,.194),(.736,.825,.19),(.807,.819,.119)],
        [],
        [(.352,.724,.025),(.54,.739,.088),(.709,.792,.141),(.859,.837,.038)],
        [(.34,.761,.063),(.485,.737,.127),(.771,.777,.108),(.907,.796,.058)],
        [(.472,.77,.067),(.666,.782,.098),(.936,.824,.022)],
        [(.482,.795,.057),(.69,.764,.137),(.898,.809,.107)],
        [(.39,.807,.052),(.608,.827,.066),(.911,.862,.042)],
        [(.381,.952,.029),(.656,.955,.064),(.877,.991,.031)],
        [(.575,.819,.07),(.755,.856,.083),(.95,.86,.158)],
        [(.351,.878,.045),(.646,.87,.062),(.79,.894,.04)]][i]
    tails = [
        [(.669,.898,.364),(.782,.913,.396),(.839,.936,.29)],
        [(.426,.842,.151),(.5,.837,.221),(.74,.837,.223),(.796,.849,.107)],
        [(.239,.879,.052),(.521,.885,.107),(.747,.951,.166),(.916,.928,.035)],
        [(.274,.882,.067),(.588,.891,.138),(.861,.922,.126)],
        [(.36,.918,.047),(.589,.927,.079),(.914,.92,.113)],
        [(.304,.878,.034),(.687,.863,.076),(.901,.937,.166)],
        [(.278,.976,.034),(.687,.992,.055),(.786,.955,.141),(.914,.924,.17),(.971,.931,.08)],
        [(.294,.971,.052),(.556,1.008,.147),(.861,1.092,.086),(.921,1.109,.021)],
        [(.552,.931,.082),(.733,.917,.175),(.949,.972,.091)],
        [(.574,.854,.416),(.739,.858,.433),(.8,.845,.338)]][i]
    if compact:
        beams = [(x*.84, y-.094, width) for x,y,width in beams]
    def pinna_optic(side):
        # The reflector follows the same chords as the working lens. Keep the
        # latter intact because its bounds anchor the in-game headlight beam.
        def point(x, y, depth):
            x, y = x*.84, y-.094
            for (a,_,_), (b,_,_) in zip(beams, beams[1:]):
                if x <= b or b == beams[-1][0]:
                    def front(u):
                        return l-corner(u)-.074*(u/w)**8+.049
                    z=front(a)+(front(b)-front(a))*(x-a)/(b-a)
                    return (side*x,y,-z-depth)
        rim = [(.811,.819),(.809,.885),(.738,.926),(.666,.919),
               (.582,.909),(.505,.902),(.456,.858),(.455,.823),
               (.455,.789),(.456,.724),(.506,.696),(.555,.703),
               (.612,.710),(.677,.717),(.737,.723),(.810,.754)]
        stations = []
        # Transition from the outer gasket to a continuous opening. A second
        # row of shallow cut facets follows the lower edge of the reflector.
        for k,(x,y) in enumerate(rim):
            angle = k*pi/8
            def soft(t):
                return (1 if t >= 0 else -1)*abs(t)**.58
            dx,dy = soft(cos(angle)),soft(sin(angle))
            def bevel(rx,ry,depth):
                return point(.628+rx*dx,.811+ry*dy+.013*cos(angle),depth)
            stations.append([point(x,y,-.015),point(x,y,.005),
                             bevel(.160,.086,.013),bevel(.151,.080,.009),
                             bevel(.142,.073,.003),bevel(.141,.072,-.010)])
        start=len(trim.faces)
        trim.loft(stations,STEEL,closed=True)
        for k in range(len(rim)):
            shoulder = STEEL if k in (0,1,6,7,8,15) else LIGHT
            facet = ('b2c2ca','e3ebec','c6d6de','9faeb9')[k%4]
            trim.colours[start+k*6:start+k*6+6] = [TYRE,shoulder,facet,LIGHT,STEEL,DARK]
    if i in (1,2,4,7):
        strip(trim,1,1,[(k*.109,t-.224,.214) for k in range(-8,9)],DARK,.011)
    for s in (-1,1):
        if beams:
            strip(trim,s,-1,[(x+(.009 if x!=beams[0][0] else -.009),v,width+.058) for x,v,width in beams],TYRE,.033)
            strip(head,s,-1,beams,white,.049)
            if compact:
                pinna_optic(s)
        if i in (1,7,9):
            X=s*[0,.606,0,0,0,0,0,.684,0,.659][i]
            Y=.721 if i!=7 else .666
            Z=-l+corner(X)+.036
            R=.139 if i!=9 else .096
            trim.rod((X,Y,Z+.09),(X,Y,Z-.056),R+.034,TYRE,20)
            head.rod((X,Y,Z-.043),(X,Y,Z-.07),R,white,20)
            if i == 1:
                # Deep stamped surround, with a larger opening below the
                # optical axis to clear the inset turn signal.
                profile = [(.155,.052),(.155,.075),(.144,.084),(.114,.074),(.114,.060)]
                start = len(trim.faces)
                trim.loft([[(X+r*cos(k*pi/10),Y+r*sin(k*pi/10)-(.030 if r < .12 else 0),Z-d)
                            for r,d in profile] for k in range(20)],STEEL,closed=True)
                for k in range(20):
                    facet = ('bdcad3','dbe3eb','ced9de','e4e9ec')[k%4]
                    trim.colours[start+k*5:start+k*5+5] = [TYRE,LIGHT,facet,DARK,STEEL]
            else:
                trim.ring((X,Y,Z-.068),(0,0,1),R,.012,STEEL,20,5)
        if i==4:
            strip(head,s,-1,[(.735,.56,.303),(.763,.571,.354)],white)
        if i==6:
            strip(head,s,-1,[(.674,.836,.142),(.718,.843,.167)],white,.041)
        if i==8:
            strip(head,s,-1,[(.58,.961,.065),(.757,.873,.067)],white,.043)
        if compact:
            # Round the vertical lens into the rear corner. Keep the amber
            # mount above the reversing strip and inside the red perimeter.
            strip(trim,s,1,[(0.531,0.789,0.216),(0.543,0.795,0.354),(0.574,0.800,0.405),
                            (0.671,0.809,0.391),(0.708,0.813,0.326),(0.724,0.811,0.203)],DARK,.034)
            strip(stop,s,1,[(0.543,0.788,0.207),(0.558,0.794,0.328),(0.580,0.802,0.372),
                            (0.663,0.808,0.356),(0.696,0.812,0.298),(0.712,0.810,0.196)],white,.051)
            strip(reverse,s,1,[(0.572,0.723,0.023),(0.580,0.722,0.044),(0.663,0.726,0.044),
                               (0.678,0.729,0.021)],white,.061)
        elif label == "Glimt":
            # A common recessed surround carries both working lamp meshes.
            strip(trim,s,1,[(.315,.895,.078),(.348,.883,.147),(.622,.9,.211),
                            (.809,.923,.198),(.882,.956,.076)],DARK,.014)
            strip(stop,s,1,[(.329,.894,.061),(.357,.884,.121),(.621,.901,.187),
                            (.801,.924,.173),(.869,.956,.061)],white,.025)
            strip(reverse,s,1,[(.36,.877,.016),(.392,.875,.033),(.584,.883,.041),
                               (.692,.895,.025),(.719,.906,.009)],white,.034)
        else:
            strip(trim,s,1,[(x+(.01 if x!=tails[0][0] else -.01),v,width+.065) for x,v,width in tails],DARK,.034)
            strip(stop,s,1,tails,white,.047 if i == 9 else .051)
            if label in ("Tindra","Ylva","Dunge"):
                lens = {
                    "Tindra":[(.463,.81,.02),(.493,.806,.044),(.664,.803,.042),(.708,.802,.018)],
                    "Ylva":[(.348,.867,.014),(.407,.871,.033),(.559,.884,.033),(.642,.903,.012)],
                    "Dunge":[(.587,.931,.022),(.62,.928,.043),(.758,.932,.04),(.799,.94,.014)],
                }[label]
                strip(reverse,s,1,lens,white,.061)
            else:
                strip(reverse,s,1,[(.428,t-.403,.047),(.593,t-.396,.042)],white,.048)
        if i == 6:
            # Lower return of the rear light and the two recessed exhaust finishes.
            strip(stop,s,1,[(.57,.82,.039),(.773,.832,.059),(.884,.864,.098)],white,.054)
            trim.box((s*.639,.331,l-.014),(.325,.113,.063),STEEL,.023)
            trim.box((s*.639,.331,l+.017),(.265,.074,.028),DARK,.012)
        if i in (4,8):
            for j in range(3 if i==4 else 1):
                X=.55+.108*j if i==4 else .674
                strip(stop,s,1,[(X,.823,.146),(X+.051,.85,.138)],white,.058)
    if i in (1,2,3,4,5,7,8):
        trim.box((0,y+.031,g+.102),(2*u,.069,.209),DARK,.079)
    if i==9:
        trim.rod((0,.63,l+.012),(0,t-.123,l+.012),.007,DARK)
    for batch,name,tint in [(paint,'Everyday enamel',colour),(stop,'Tail lamp','de1f2c'),
                            (reverse,'Reverse lamp','e3e3da'),(head,'Headlight lens','fff2da')]:
        mat=finish(name,.19,.348)
        mat.node_tree.nodes.remove(next(x for x in mat.node_tree.nodes if x.type=='VERTEX_COLOR'))
        c=tuple((int(tint[j:j+2],16)/255)**2.2 for j in (0,2,4))+(1,)
        mat.node_tree.nodes.get('Principled BSDF').inputs['Base Color'].default_value=c
        mat.diffuse_color=c
        batch.build(name,car.root,mat,smooth=True)
    fittings = trim.build('Fittings',car.root,car.paint,smooth=True)
    # Translate the blue strip without flipping normals or winding.
    if plate_offsets:
        for index, dx in plate_offsets.items():
            fittings.data.vertices[index].co.x += dx
        fittings.data.update()
    # Each pane is a closed loft with distinct inward and outward faces.
    glazing = finish('Safety glazing', .06, .128, .26)
    glazing.use_backface_culling = True
    glass.build('Safety glazing', car.root, glazing)
    save(key,'vehicles',car.root)

for i,(label,params) in enumerate(re.findall(r'^(\w+) = cheek\((.+)\)',(ROOT/'tools/everyday.bob').read_text(),re.M)):
    if '--' not in sys.argv or label in sys.argv:
        build(i,label,*map(float,params.split(',')))
