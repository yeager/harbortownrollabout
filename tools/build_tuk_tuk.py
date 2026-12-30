"""Build the three-wheel city taxi with a separate steering fork and handlebars."""
from math import cos, sin, pi, tau
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).parent))
from specialist_parts import Vehicle, Batch, pivot, finish, DARK, LIGHT, TRIM, TYRE, STEEL

GOLD = "ffc126"
INK = "171f23"
IVORY = "fff4cb"


def colour(name, rgb, roughness=.32, metal=.16):
    mat = finish(name, metal, roughness)
    nodes = mat.node_tree.nodes
    nodes.remove(next(node for node in nodes if node.type == "VERTEX_COLOR"))
    mat.diffuse_color = tuple((int(rgb[k:k+2],16)/255)**2.2 for k in (0,2,4))+(1,)
    nodes.get("Principled BSDF").inputs["Base Color"].default_value = mat.diffuse_color
    return mat


def tube(batch, points, radius, tint):
    for a,b in zip(points, points[1:]):
        batch.rod(a,b,radius,tint)


def running_gear(car):
    body = car.static
    body.rod((-.567,.227,.93),(.567,.227,.93),.042,DARK,12)
    for x,z,label in [(0,-1.12,"front 0"),(-.567,.93,"rear -1"),(.567,.93,"rear 1")]:
        hub = pivot("Rolling wheel "+label,car.root,(x,.227,z))
        wheel = Batch()
        profile = [(-.054,.118),(-.066,.15),(-.063,.19),(-.047,.219),
                   (-.029,.227),(.029,.227),(.047,.219),(.063,.19),(.066,.15),(.054,.118)]
        wheel.loft([[(dx,r*cos(t),r*sin(t)) for dx,r in profile]
                    for t in (tau*i/32 for i in range(32))],TYRE,True)
        wheel.rod((-.054,0,0),(.054,0,0),.122,STEEL,24)
        for s in (-1,1):
            if x*s < 0:
                continue
            wheel.ring((s*.054,0,0),(1,0,0),.111,.009,LIGHT,24,6)
            wheel.rod((s*.052,0,0),(s*.073,0,0),.05,TRIM,16)
            wheel.rod((s*.07,0,0),(s*.078,0,0),.031,LIGHT,12)
            for i in range(6):
                a = tau*i/6
                wheel.rod((s*.052,.079*cos(a),.079*sin(a)),(s*.056,.079*cos(a),.079*sin(a)),.015,DARK)
        wheel.build("Tire and pressed rim",hub,car.paint,smooth=True)
    fork = pivot("Front fork",car.root,(0,.227,-1.12))
    arms = Batch()
    for s in (-1,1):
        arms.rod((s*.098,0,0),(s*.098,.316,.045),.024,STEEL,12)
        arms.rod((s*.098,.16,.022),(s*.098,.34,.048),.032,DARK,12)
        arms.rod((s*.088,0,0),(s*.127,0,0),.023,TRIM,12)
    arms.rod((-.12,.334,.048),(.12,.334,.048),.032,TRIM)
    arms.build("Fork sliders",fork,car.paint,smooth=True)
    mud = Batch()
    mud.loft([[(x,r*cos(a),r*sin(a)) for x,r in
               [(-.123,.243),(-.123,.265),(-.088,.283),(0,.293),(.088,.283),(.123,.265),(.123,.243)]]
              for a in (-1.47+2.9*i/20 for i in range(21))],"ffffff")
    mud.build("Front mudguard",fork,green,smooth=True)


def controls(car):
    body = car.static
    pivot("Operator seat",car.root,(0,.74,-.21))
    body.rod((0,.527,-1.08),(0,1.15,-.8),.04,TRIM,14)
    bar = pivot("Steering wheel",car.root,(0,1.15,-.80))
    handle = Batch()
    handle.box((0,.008,0),(.19,.084,.129),DARK,.046)
    handle.rod((0,.043,0),(0,.058,0),.037,LIGHT,16)
    for s,label in [(-1,"Left grip"),(1,"Right grip")]:
        pivot(label,bar,(s*.255,0,.065))
        tube(handle,[(0,0,0),(s*.138,0,0),(s*.188,0,.065),(s*.32,0,.065)],.016,LIGHT)
        handle.rod((s*.191,0,.065),(s*.327,0,.065),.023,INK,12)
        handle.box((s*.18,0,.054),(.04,.053,.054),TRIM,.012)
        handle.rod((s*.177,.016,.046),(s*.302,.008,.012),.008,STEEL)
    handle.build("Twist grips and levers",bar,car.paint,smooth=True)
    body.box((0,1.013,-1.055),(1.014,.133,.237),DARK,.08)
    body.box((.339,1.123,-1.061),(.205,.125,.095),INK,.023)
    body.box((.339,1.129,-1.011),(.162,.069,.009),"8ebea7")
    for x in (-.17,.17):
        body.box((x,.38,-.773),(.126,.036,.16),TRIM,.016)


def cabin(car, paint):
    body = car.static
    car.shell("Apron","ffffff",paint)
    roof = Batch()
    car.shell("Canopy","ffffff",roof)
    # Wrap the fabric around the passenger bench, leaving a clear rear window.
    for s in (-1,1):
        roof.loft([[(s*x,y,z) for x,z in [(w,z0),(w,1.31),(w-.064,1.417),(.361,1.445),
                     (.361,1.415),(w-.084,1.381),(w-.03,1.30),(w-.03,z0)]]
                   for y,w,z0 in [(1.025,.678,.93),(1.37,.692,1.011),(1.82,.681,1.12),(1.925,.647,1.15)]],"ffffff")
        tube(body,[(s*.64,.854,.916),(s*.666,1.35,1.013),(s*.656,1.876,1.12)],.018,INK)
        body.rod((s*.657,.34,.034),(s*.676,1.92,.034),.021,STEEL)
        body.rod((s*.644,1.845,-.832),(s*.675,1.87,1.22),.021,INK)
        body.rod((s*.643,.935,.57),(s*.643,1.022,1.025),.017,LIGHT)
        body.rod((s*.643,.94,.57),(s*.643,.68,.57),.017,LIGHT)
    for y,h in [(1.191,.322),(1.816,.214)]:
        roof.box((0,y,1.429),(.746,h,.034),"ffffff",.012)
    body.box((0,1.344,1.446),(.752,.029,.026),INK)
    body.box((0,1.716,1.446),(.752,.029,.026),INK)
    car.windows.box((0,1.53,1.428),(.736,.36,.009),"a3c6d9")
    for s in (-1,1):
        body.rod((s*.365,1.347,1.442),(s*.365,1.719,1.442),.016,INK)
    roof.build("Canvas canopy",car.root,colour("Saffron canvas",GOLD,.76,0),smooth=True)
    # The windshield bows around the front corners and leans back at the header.
    def arc(y,w,z):
        return [(w*sin(t),y,z+.357*(1-cos(t))) for t in (1.39*i/10 for i in range(-10,11))]
    lower = arc(1.122,.624,-1.288)
    upper = arc(1.856,.558,-1.039)
    car.windows.loft([[*row,*[(x,y,z+.012) for x,y,z in reversed(row)]] for row in [lower,upper]],"b1d5e0")
    for row in (lower,upper):
        tube(body,row,.025,INK)
    for i in [0,-1]:
        body.rod(tuple(a+(b-a)*.012 for a,b in zip(lower[i],upper[i])),tuple(b+(b-a)*.014 for a,b in zip(lower[i],upper[i])),.043,GOLD,12)

    body.rod((0,1.121,-1.312),(-.158,1.407,-1.195),.011,INK)
    body.rod((-.302,1.28,-1.206),(-.053,1.506,-1.171),.014,INK)
    for s in (-1,1):
        tube(body,[(s*.574,1.248,-.953),(s*.735,1.345,-.976),(s*.735,1.458,-.976)],.011,STEEL)
        body.box((s*.735,1.455,-.976),(.117,.158,.051),INK,.022)
        body.box((s*.735,1.455,-.947),(.097,.134,.01),LIGHT,.004)
    body.box((0,1.806,-1.069),(.419,.082,.038),GOLD,.012)
    body.box((0,1.806,-1.091),(.352,.049,.008),INK)


def chassis(car, paint):
    body = car.static
    body.box((0,.279,.09),(.812,.122,1.816),TRIM,.058)
    body.box((0,.327,-.143),(1.318,.072,1.413),INK,.07)
    for s in (-1,1):
        paint.box((s*.641,.303,-.139),(.075,.111,1.43),"ffffff",.028)
        paint.box((s*.548,.465,-.951),(.156,.277,.21),"ffffff",.052)
        body.box((s*.681,.28,.279),(.092,.044,.467),STEEL,.021)
        body.rod((s*.65,.82,.039),(s*.65,.812,-.854),.018,STEEL)
        body.box((s*.62,.72,-.83),(.07,.654,.129),TRIM,.026)
        body.box((s*.594,.414,1.315),(.159,.41,.031),TYRE)
        for z in (.52,1.344):
            paint.box((s*.568,.408,z),(.23,.252,.183),"ffffff",.055)
        paint.loft([[(s*x,.227+r*cos(t),.93+r*sin(t)) for x,r in
                     [(.456,.264),(.675,.264),(.698,.285),(.659,.321),(.456,.321)]]
                    for t in (-1.382+2.764*i/18 for i in range(19))],"ffffff")
    paint.box((0,.674,.932),(1.362,.321,1.012),"ffffff",.114)
    paint.box((0,.933,1.23),(1.368,.245,.434),"ffffff",.113)
    paint.box((0,.425,1.335),(1.216,.256,.195),"ffffff",.074)
    body.box((0,.298,1.44),(1.301,.072,.098),INK,.045)
    body.box((0,.303,1.488),(1.19,.024,.009),LIGHT)
    body.box((0,.65,1.436),(.687,.442,.038),DARK,.012)
    for i in range(7):
        body.box((0,.489+.054*i,1.458),(.66,.024,.025),"289753",.01)
    body.box((0,.925,1.452),(.392,.106,.019),GOLD)
    body.box((0,.92,1.462),(.33,.028,.004),DARK)
    for s in (-1,1):
        body.rod((s*.473,.876,1.436),(s*.473,.955,1.436),.011,LIGHT)
    # Piped cushions with individual stitched channels on the rear backrest.
    body.box((0,.519,-.184),(.522,.325,.404),INK,.09)
    body.box((0,.688,-.21),(.612,.088,.484),TYRE,.086)
    body.box((0,.7355,-.21),(.59,.012,.46),"614538",.08)
    body.box((0,1.002,.066),(.592,.53,.105),TYRE,.047)
    body.box((0,.877,.756),(1.202,.124,.523),"52352b",.084)
    body.box((0,.918,.749),(1.218,.014,.54),"d69e58",.084)
    body.box((0,1.164,1.094),(1.221,.482,.14),INK,.062)
    for i in range(10):
        body.box((-.531+i*.118,1.163,1.024),(.115,.438,.057),"644639",.027)
    body.rod((-.632,1.26,.055),(.632,1.26,.055),.02,LIGHT)


def lights(car):
    body = car.static
    for s in (-1,1):
        body.rod((s*.431,.76,-1.288),(s*.431,.76,-1.379),.127,INK,24)
        body.ring((s*.431,.76,-1.377),(0,0,1),.101,.012,LIGHT,28,6)
        body.box((s*.48,.94,-1.319),(.167,.077,.064),INK,.014)
        body.box((s*.54,.737,1.421),(.185,.326,.062),INK,.025)
        pivot("Front flasher "+str(s),car.root,(s*.48,.94,-1.351))
        pivot("Rear flasher "+str(s),car.root,(s*.54,.845,1.455))
    for name,y,z,tint in [("Headlight lens",.76,-1.382,IVORY),
                          ("Tail lamp",.745,1.458,"dd3134"),("Reverse lamp",.634,1.458,"f3f5ea")]:
        lens = Batch()
        for s in (-1,1):
            if name == "Headlight lens":
                lens.rod((s*.431,y,z+.016),(s*.431,y,z-.011),.095,"ffffff",28)
            else:
                lens.box((s*.54,y,z),(.144,.098 if name=="Tail lamp" else .053,.029),"ffffff",.013)
        lens.build(name,car.root,colour(name,tint),smooth=True)
    for y,z in [(.704,-1.39),(.757,-1.39),(.81,-1.388)]:
        body.box((0,y,z),(.34,.018,.021),LIGHT,.008)


car = Vehicle("tuk_tuk")
car.root.rotation_euler.z = pi
car.glass.use_backface_culling = True
green = colour("Tuk enamel","15904f")
paint = Batch()
chassis(car,paint)
running_gear(car)
controls(car)
cabin(car,paint)
lights(car)
paint.build("Tuk enamel",car.root,green,smooth=True)
car.save(closed_shells=True)
