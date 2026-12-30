"""Generate the course motorcycle with Bob mouldings and a shared rider rig."""
from math import cos, sin, tau, pi
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from specialist_parts import Vehicle, Batch, pivot, finish, DARK, STEEL, LIGHT

ORANGE, WHITE, BLUE, RUBBER = "ff6112", "f7f6ec", "172550", "1c2026"
GOLD, BLACK, SILVER, BRONZE = "e9ad56", "171b21", "a6b0bd", "b78151"
FORK = (0,0,-.52)


def angles(count):
    return [tau*i/count for i in range(count)]


def path(batch, points, r, color):
    for a,b in zip(points,points[1:]):
        batch.rod(a,b,r,color)


def tyre(parent, front, material):
    radius, width, rim = (.355,.046,.265) if front else (.334,.063,.235)
    hub = pivot("Rolling wheel "+("front" if front else "rear"),parent,
                (0,radius,-.224 if front else .744))
    tire = Batch()

    def lathe(profile, color):
        tire.loft([[(x,r*cos(a),r*sin(a)) for x,r in profile] for a in angles(40)],color,True)

    lathe([(-width*.65,rim),(-width,rim+.029),(-width*.91,radius-.038),
           (-width*.55,radius-.019),(0,radius-.016),(width*.55,radius-.019),
           (width*.91,radius-.038),(width,rim+.029),(width*.65,rim)], RUBBER)
    # Three staggered rows of tapered blocks. Centre lugs reach the nominal radius.
    for a in angles(40):
        for s in [-1,0,1]:
            centre = s*width*.69
            angle = a+abs(s)*.076
            r = radius-.009*abs(s)
            tire.loft([[(centre+x*width*f,d*cos(angle+q),d*sin(angle+q))
                        for x,q in [(-1,-h),(1,-h),(1,h),(-1,h)]]
                       for d,h,f in [(r-.026,.055,.34),(r/cos(.041),.041,.276)]],"272b30")
    # Cross-laced spokes, recessed rim, machined axle and single brake rotor.
    lathe([(-.031,rim-.014),(-.035,rim+.008),(.035,rim+.008),(.031,rim-.014)],DARK)
    tire.rod((-.114,0,0),(.114,0,0),.017,STEEL,16)
    tire.rod((-.046,0,0),(.046,0,0),.044,GOLD,16)
    for s in [-1,1]:
        tire.ring((s*.034,0,0),(1,0,0),rim-.003,.004,ORANGE,40,5)
        for i,a in enumerate(angles(16)):
            t = a+.19*s
            u = t+(.39 if i%2 else -.39)
            tire.rod((s*.04,.036*cos(t),.036*sin(t)),
                     (s*.014,(rim-.006)*cos(u),(rim-.006)*sin(u)),.003,LIGHT,5)
    lathe([(.054,.092),(.054,.128),(.06,.128),(.06,.092)],SILVER)
    for a in angles(6):
        tire.rod((.057,.015*cos(a),.015*sin(a)),(.057,.103*cos(a),.103*sin(a)),.009,STEEL,6)
    for a in angles(16):
        tire.rod((.057,.112*cos(a),.112*sin(a)),(.062,.112*cos(a),.112*sin(a)),.006,DARK,6)
    tire.build("Road tire",hub,material,smooth=True)


def platform(car, steel, plastic, seat):
    car.shell("Tank",BLACK,steel)
    car.shell("Saddle",BLUE,seat)
    car.shell("Tail",ORANGE,plastic)
    pivot("RiderSeat",car.root,(0,.939,.119))
    steel.rod((0,.989,-.323),(0,1.029,-.323),.043,BLACK,16)
    steel.rod((0,1.025,-.323),(0,1.034,-.323),.029,STEEL,12)
    # Closed, tapered radiator shrouds and contrasting side plates.
    for s in [-1,1]:
        def panel(outline, x, depth, tint):
            plastic.loft([[(s*d,h,z) for z,h in outline] for d in (x,x+depth)],tint)
        panel([(-.383,.939),(-.338,.739),(-.244,.644),(-.153,.829),(.124,.884),(-.145,.946)],.101,.043,ORANGE)
        panel([(-.36,.898),(-.296,.771),(-.27,.815),(-.107,.904)],.141,.007,BLUE)
        panel([(-.353,.934),(-.272,.882),(-.17,.908),(-.063,.923)],.142,.009,WHITE)
        panel([(.051,.865),(.209,.74),(.358,.812),(.664,.981),(.34,.932)],.09,.041,WHITE)
        panel([(.154,.861),(.217,.77),(.359,.846),(.529,.94)],.129,.006,BLUE)
        panel([(.282,.825),(.384,.875),(.356,.89)],.133,.006,ORANGE)
        # Tubular cradle and rear swingarm.
        x = s*.078
        path(steel,[(x,.953,-.426),(x,.715,-.264),(x,.394,-.244),(x,.326,-.19),
                    (x,.323,.064),(x,.454,.151),(x,.819,.109),(x,.963,-.414)],.022,ORANGE)
        steel.rod((x,.532,.136),(x,.97,.661),.021,LIGHT)
        steel.rod((x,.851,.104),(x,.983,.656),.019,STEEL)
        steel.rod((s*.105,.43,.128),(s*.112,.334,.744),.027,SILVER,10)
        steel.rod((s*.099,.425,.124),(s*.099,.369,.699),.014,DARK)
        steel.rod((s*.08,.364,-.038),(s*.288,.364,-.038),.018,STEEL,10)
        steel.rod((s*.171,.364,-.038),(s*.281,.364,-.038),.020,BLACK,12)
        pivot("Peg"+("Left" if s<0 else "Right"),car.root,(s*.23,.364,-.038))
        steel.rod((s*.086,.387,.741),(s*.086,.33,.741),.022,STEEL)
        if s > 0:
            steel.rod((s*.081,.345,.643),(s*.081,.407,.643),.017,DARK)
    steel.rod((-.121,.421,.123),(.121,.421,.123),.038,BLACK)
    steel.rod((-.085,.957,-.426),(.085,.957,-.426),.042,BLACK)
    steel.rod((0,.48,.325),(0,.815,.117),.029,BLACK,12)
    # Spring wraps the shock piston and seats on the two collars.
    for y,z in [(.51,.306),(.765,.147)]:
        steel.rod((0,y,z),(0,y+.021,z-.013),.053,STEEL,12)
    steel.loft([[((.043+.007*cos(a))*cos(t),.523+.25*i/96+(.043+.007*cos(a))*.53*sin(t)+.006*sin(a),
                  .297-.156*i/96+(.043+.007*cos(a))*.848*sin(t)-.004*sin(a)) for a in angles(5)]
                for i in range(97) for t in (tau*i/12,)],ORANGE)
    steel.box((0,.737,.2),(.185,.189,.168),DARK,.032)
    steel.box((0,.314,-.071),(.174,.032,.257),DARK,.035)
    steel.box((0,.706,-.275),(.152,.234,.046),DARK,.017)
    for i in range(7):
        steel.rod((-.074,.61+.031*i,-.298),(.074,.61+.031*i,-.298),.006,SILVER,6)
    for i in range(5):
        h = .95+.0075*i
        seat.rod((-.081,h,.27+i*.041),(.081,h,.27+i*.041),.006,"314470")

    steel.rod((0,.385,.339),(0,.565,.284),.025,STEEL)


def engine(batch):
    # Finned single cylinder, clutch cover, curved header and high exhaust.
    batch.rod((-.123,.465,-.004),(.129,.465,-.004),.119,STEEL,24)
    batch.rod((0,.491,-.045),(0,.729,-.143),.09,DARK,16)
    for i in range(7):
        y = .564+i*.021
        z = -.075-i*.0085
        batch.rod((0,y,z),(0,y+.008,z-.003),.104,SILVER,16)
    for s in [-1,1]:
        batch.rod((s*.116,.464,-.004),(s*.14,.464,-.004),.099,BRONZE,24)
        batch.rod((s*.136,.464,-.004),(s*.148,.464,-.004),.066,DARK,24)
        batch.rod((s*.144,.464,-.004),(s*.151,.464,-.004),.048,STEEL,16)
        for a in angles(8):
            y,z = .464+.082*cos(a),-.004+.082*sin(a)
            batch.rod((s*.137,y,z),(s*.145,y,z),.008,LIGHT,6)
    path(batch,[(0,.67,-.16),(.054,.625,-.28),(.128,.551,-.258),
                (.148,.56,-.174),(.153,.58,.122),(.173,.818,.501)],.024,BRONZE)
    batch.rod((.173,.795,.471),(.173,.948,.93),.061,SILVER,16)
    batch.rod((.173,.934,.888),(.173,.958,.956),.048,BLACK,16)
    batch.rod((.173,.951,.931),(.173,.964,.976),.03,STEEL,16)
    batch.rod((.173,.962,.964),(.173,.966,.982),.023,DARK,12)
    batch.rod((.078,.925,.646),(.17,.871,.682),.016,STEEL)
    # Sealed drive chain and sprockets on the opposite side.
    for z,y,r in [(.138,.454,.043),(.744,.334,.087)]:
        batch.rod((-.137,y,z),(-.117,y,z),r,STEEL,24)
        batch.rod((-.141,y,z),(-.133,y,z),r*.62,DARK,16)
    for s in [-1,1]:
        batch.rod((-.128,.454+s*.039,.138),(-.128,.334+s*.084,.744),.009,BLACK)


def steering(car, fork, batch, shroud):
    car.shell("Beak",ORANGE,shroud)
    for s in [-1,1]:
        x = s*.096
        batch.rod((x,.326,-.755),(x,.751,-.601),.024,LIGHT,12)
        batch.rod((x,.655,-.636),(x,1.117,-.47),.033,GOLD,14)
        batch.rod((x,.32,-.757),(x,.398,-.729),.033,STEEL,10)
        batch.rod((x,.702,-.619),(x,.749,-.602),.038,BLACK,12)
        shroud.rod((x,.383,-.753),(x,.658,-.661),.029,WHITE,10)
        path(batch,[(0,1.086,-.469),(s*.12,1.094,-.469),(s*.19,1.154,-.428),
                    (s*.27,1.184,-.354),(s*.463,1.176,-.237)],.016,STEEL)
        batch.rod((s*.34,1.181,-.312),(s*.475,1.175,-.23),.022,BLACK,16)
        batch.rod((s*.30,1.184,-.338),(s*.343,1.18,-.312),.03,DARK,12)
        batch.rod((s*.31,1.18,-.341),(s*.46,1.162,-.297),.008,STEEL)
        pivot("Grip"+("Left" if s<0 else "Right"),fork,(s*.404,1.179,.25))
    for y,z in [(.869,-.557),(1.057,-.492)]:
        batch.rod((-.124,y,z),(.124,y,z),.038,DARK,12)
    batch.rod((0,.94,-.418),(0,.94,-.564),.043,STEEL,12)
    batch.rod((0,1.045,-.494),(0,1.096,-.47),.031,BLACK,10)
    path(batch,[(.29,1.178,-.347),(.124,1.224,-.493),(.017,1.163,-.507),
                (.009,1.083,-.556)],.006,BLACK)
    shroud.loft([[(-w,y,z),(w,y,z),(w*.76,y,z+.063),(-w*.76,y,z+.063)]
                 for w,y,z in [(.089,.88,-.65),(.137,1.023,-.631),(.149,1.126,-.586),
                               (.118,1.164,-.568)]],ORANGE)
    batch.loft([[(-w,y,z),(w,y,z),(w*.95,y,z+.064),(-w*.95,y,z+.064)]
                for y,w,z in [(.952,.065,-.665),(.984,.103,-.664),(1.064,.122,-.649),(1.079,.107,-.646)]],BLACK)
    shroud.rod((-.103,1.102,-.607),(.103,1.102,-.607),.009,WHITE)

    optic = Batch()
    optic.loft([[(-w,y,z),(w,y,z),(w*.93,y,z+.025),(-w*.93,y,z+.025)]
                for y,w,z in [(.971,.062,-.676),(.992,.089,-.674),(1.057,.107,-.658),(1.065,.095,-.655)]],"fff8df")
    batch.rod((-.076,.995,-.674),(.076,.995,-.674),.004,STEEL)

    optic.build("Headlamp optic",fork,finish("Headlight",.08,.2),FORK,True)


def signals(car, fork, fixed, moving):
    amber = finish("Amber",.11,.25)
    fixed.box((0,1.015,1.009),(.185,.067,.078),BLACK,.022)
    lamp = Batch()
    lamp.box((0,1.02,1.051),(.138,.043,.027),"ea2511",.012)
    lamp.build("Tail lens",car.root,finish("Tail lamp ruby",.12,.24),smooth=True)
    for batch,parent,origin,y,z,offset in [(fixed,car.root,(0,0,0),.998,1.015,.009),
                                           (moving,fork,FORK,1.075,-.579,-.009)]:
        for s in [-1,1]:
            batch.rod((s*.064,y,z),(s*.183,y,z),.012,BLACK)
            lens = Batch()
            lens.rod((s*.184,y,z-.017+offset),(s*.184,y,z+.017+offset),.021,"ff9610",12)
            lens.build("Harly indicator lens",parent,amber,origin,True)


def build():
    car = Vehicle("motocross")
    car.root.rotation_euler.z = pi
    fork = pivot("Harly fork",car.root,FORK)
    fixed, moving, fairing, shroud, seat = [Batch() for _ in range(5)]
    plastic = finish("Saffron paint",.08,.31)
    alloy = finish("Hardware",.55,.37)
    wheels = finish("Off-road rims and rubber",palette=[
        (.82,0,[RUBBER,"272b30"]),(.32,.68,[SILVER,STEEL,LIGHT]),(.31,.52,[GOLD]),
        (.46,.18,[DARK]),(.31,.08,[ORANGE]),(.4,.1,[]),(.4,.1,[]),(.4,.1,[])])
    tyre(fork,True,wheels)
    tyre(car.root,False,wheels)
    platform(car,fixed,fairing,seat)
    engine(fixed)
    steering(car,fork,moving,shroud)
    signals(car,fork,fixed,moving)
    seat.build("Grip saddle",car.root,finish("Textured vinyl",.01,.71),smooth=True)
    fixed.build("Frame and powertrain",car.root,alloy,smooth=True)
    moving.build("Fork and handlebars",fork,alloy,FORK,True)
    fairing.build("Race plastics",car.root,plastic,smooth=True)
    shroud.build("Fork protection",fork,plastic,FORK,True)
    car.save(closed_shells=True)


build()
