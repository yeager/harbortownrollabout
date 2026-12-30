"""Rebuild street classics and the trail buggy from their individual Bob moulds."""
import sys
from pathlib import Path
from math import sin, cos, pi, tau
import bpy
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).parent))
from specialist_parts import Vehicle, Batch, pivot, attach, DARK, LIGHT, TRIM, STEEL, TYRE
from build_golf_cart import enamel, controls
from ice_geometry import finish

SUV, BUGGY, MUSCLE, TRUCK, TRAIL, GT, SS = (
    "performance_4x4","trail_buggy","muscle_coupe","classic_pickup","trail_suv","grand_tourer","stainless_coupe")
# Axles, track half-width, rolling radius, body ends, belt height and enamel.
specs = {
    SS: (-1.245,1.245,.787,.352,-2.245,2.25,1.029,"a7acb3"),
    SUV: (-1.51,1.38,.824,.405,-2.262,2.13,1.295,"69737a"),
    BUGGY: (-1.08,1.08,.745,.346,-1.398,1.433,.93,"ff6919"),
    MUSCLE: (-1.42,1.5,.787,.352,-2.539,2.542,1.037,"f76919"),
    TRUCK: (-1.49,1.49,.8,.373,-2.556,2.561,1.311,"2c89aa"),
    TRAIL: (-1.51,1.38,.874,.46,-2.262,2.13,1.275,"b7312c"),
    GT: (-1.42,1.5,.787,.352,-2.539,2.542,1.014,"214973"),
}
BLACK, CHROME, CREAM = "121920","dbe3e7","faeac2"


def wheel_set(car,kind,axles,track,r):
    offroad = kind in (TRAIL,BUGGY)
    half = .15 if offroad else .124
    wheel = Batch()
    shoulder = .925 if offroad else 1
    section = [(-.78,.53),(-1,.686),(-.98,.84),(-.76,shoulder),(.76,shoulder),
               (.98,.84),(1,.686),(.78,.53)]
    wheel.loft([[(x*half,y*r*cos(t),y*r*sin(t)) for x,y in section]
                for t in (tau*i/32 for i in range(32))],TYRE,True)
    if offroad:
        for i in range(24):
            for side in (-1,1):
                a = tau*i/24
                wheel.loft([[(x*side*half,y*r*cos(t+a+u),y*r*sin(t+a+u))
                             for y,u in [(.89,-.075),(1,-.068),(1,.068),(.89,.075)]]
                            for x,t in [(.018,.081),(.65,0),(.93,-.016)]],"2e3439")
    rim = half*.84
    wheel.rod((-rim,0,0),(rim,0,0),.566*r,BLACK,28)
    wheel.ring((rim,0,0),(1,0,0),.545*r,.016,CHROME,28,6)
    count = {SS:20,GT:16,MUSCLE:5,SUV:12,TRUCK:8,TRAIL:6,BUGGY:7}[kind]
    if kind == TRUCK:
        wheel.rod((rim-.007,0,0),(rim+.016,0,0),r*.48,CREAM,24)
    for i in range(count):
        a = i*tau/count
        wheel.rod((rim-.008,.034*cos(a),.034*sin(a)),
                  (rim+.005,.54*r*cos(a+.12),.54*r*sin(a+.12)),
                  .014 if count>8 else .025,STEEL if offroad or kind==SUV else LIGHT,7)
    wheel.rod((rim-.014,0,0),(rim+.028,0,0),r*.205,LIGHT,16)
    wheel.rod((rim+.026,0,0),(rim+.036,0,0),r*.143,TRIM if kind!=TRUCK else CHROME,16)
    mesh = None
    for z in axles:
        for s in (-1,1):
            spin = pivot(f"Rolling wheel {s} {z}",car.root,(s*track,r,z))
            if mesh is None:
                obj = wheel.build("Tire and alloy",spin,car.paint,smooth=True)
                mesh = obj.data
            else:
                obj = attach(bpy.data.objects.new("Tire and alloy",mesh),spin,(0,0,0))
            if s<0:
                obj.rotation_euler.z = pi
            for y in (.02,.144):
                car.static.rod((s*.31,r+y,z+.091),(s*track,r+.011,z),.032,TRIM)

    if kind == TRAIL:
        # Share the running gear mesh without registering a fifth rolling pivot.
        spare = attach(bpy.data.objects.new("Tailgate spare",mesh),car.root,(.113,1.089,2.337))
        spare.rotation_euler.z = -pi/2


def pane(car, points, delta, post=.026, tint=BLACK):
    car.windows.loft([points,[tuple(Vector(v)+Vector(delta)) for v in points]],"99bbce")
    for a,b in zip(points,points[1:]+points[:1]):
        if a[1] != b[1] and abs(a[1]-b[1]) > .3:
            continue
        axis = (Vector(b)-Vector(a)).normalized()
        car.static.rod(Vector(a)-axis*.008,Vector(b)+axis*.008,post,tint)


def cabin(car,paint,kind,deck,belt):
    body = car.static
    truck = kind==TRUCK
    low = kind in (GT,MUSCLE,SS)
    # Front and rear screen rake follow the individual roof stampings.
    a,b,c,d,top,tail,w = {
        SS:(-1.033,-.18,.711,1.727,1.648,1.633,.69),
        SUV:(-.897,-.672,2.009,2.079,1.948,1.941,.81),
        TRAIL:(-1.024,-.448,1.818,2.067,1.945,1.95,.788),
        TRUCK:(-1.005,-.55,.56,.594,1.951,1.946,.794),
        MUSCLE:(-1.012,-.338,1.217,1.949,1.637,1.477,.694),
        GT:(-1.112,-.215,1.02,1.703,1.648,1.545,.692),
    }[kind]
    front = [(-.84,belt,a),(.84,belt,a),(w,top,b),(-w,top,b)]
    rear = [(-.837,belt,d),(.837,belt,d),(w,tail,c),(-w,tail,c)]
    pane(car,front,(0,0,.012))
    pane(car,rear,(0,0,-.013))
    for s in (-1,1):
        f = 1 if s>0 else 0
        t = 2 if s>0 else 3
        z = c-(.35 if low else .125)
        x = .877
        back = d-(.64 if low else .127)
        pane(car,[(s*x,belt+.008,a+.061),(s*x,belt,back),(s*w,tail-.011,z),(s*w,top-.009,b+.052)],
             (-s*.012,0,0),.022)
        paint.loft([[(s*(xx+dx),y,zz) for xx,y,zz in
                     [(x,belt-.018,back-.045),(.893,belt-.037,d+.02), (w+.017,tail+.046,c+.019),(w,tail+.074,z-.076)]]
                    for dx in [-.037,.018]],"ffffff")
        paint.rod(Vector(front[f])-Vector((0,.026,0)),Vector(front[t])+Vector((0,.028,0)),.053,"ffffff",12)
        body.rod((s*.839,belt+.054,a+.17),(s*1.013,belt+.13,a+.24),.029,BLACK)
        body.box((s*1.006,belt+.148,a+.225),(.192,.128,.116),BLACK,.051)
        body.box((s*1.006,belt+.148,a+.284),(.16,.103,.015),LIGHT,.006)
        posts = [] if truck or kind in (GT,SS) else [.443]
        if kind == SUV:
            posts.append(1.256)
        if kind == TRAIL:
            # The rising rear door edge houses a recessed vertical pull.
            def quarter(y, zz, offset=0):
                return (s*(x+(w-x)*(y-belt)/(tail-belt)+offset),y,zz)
            body.loft([[quarter(y,zz,offset) for y,zz in
                        [(belt,1.078),(belt,1.312),(tail,1.56),(tail,1.428)]]
                       for offset in (-.032,.021)],BLACK)
            body.rod(quarter(1.373,1.247,.026),quarter(1.564,1.326,.026),.031,TRIM)
            body.rod(quarter(1.395,1.23,.046),quarter(1.552,1.296,.046),.014,STEEL)
            body.box((s*.921,belt-.177,1.122),(.011,.207,.012),TRIM)
        for p in posts:
            body.rod((s*x,belt,p),(s*w,top+(.002 if kind==MUSCLE else .011),p-.064),.046,BLACK)
        for p in ([.403,1.212] if kind==SUV else [.39]):
            body.box((s*.932,belt-.145,p-.148),(.041,.045,.186),CHROME if truck or kind==MUSCLE else BLACK,.013)
            body.box((s*.921,belt-.174,p),(.011,.269,.012),TRIM)
        car.operator((s*.405,deck+.377,.097),wheel=s<0,lever=False)
    body.box((0,belt-.165,-.873),(1.528,.29,.327),DARK,.067)
    body.box((0,belt-.106,-.702),(.304,.122,.021),"496275",.008)
    for x in (-.64,.084):
        body.rod((x,belt+.035,a+.003),(x+.46,belt+.082,a+.022),.013,BLACK)
    if not truck:
        body.box((0,deck+.293,.942),(1.27,.144,.497),DARK,.064)
        body.box((0,deck+.567,1.203),(1.27,.583,.132),TRIM,.062)


def bodywork(car,paint,kind,axles,r,nose,end,belt,deck):
    body = car.static
    low = kind in (GT,MUSCLE,SS)
    truck = kind==TRUCK
    body.box((0,deck-.032,0),(1.366,.064,1.91),BLACK,.07)
    body.box((0,max(.124,deck-.111),0),(.86,.093,1.895),TRIM,.054)
    # The upper wings curve over independent open arches. The gaps beneath
    # them leave room for the front tyre shoulders at full steering lock.
    clearance = r+.093
    # Lower the leading corners of the fenders to follow the wedge profile.
    skin_start = len(paint.vertices)
    drop = {GT:.203, SS:.171}.get(kind,0)
    for s in (-1,1):
        for start,stop in [(nose+.063,axles[0]-clearance),(axles[0]+clearance,axles[1]-clearance),
                           (axles[1]+clearance,end-.047)]:
            floor = max(deck,.158) if start>nose+.1 and stop<end-.1 else r*.889
            paint.box((s*.812,(floor+belt-.16)/2,(start+stop)/2),
                      (.212,belt-.16-floor,stop-start),"ffffff",.069)
        for z in axles:
            flare = body if kind in (TRAIL,SUV) else paint
            outer = 1.038 if kind==TRAIL else .997 if kind==SUV else .955
            flare.loft([[(s*x,r+rad*cos(t),z+rad*sin(t)) for x,rad in
                        [(.641,clearance), (outer-.018,clearance),(outer,clearance+.03),
                         (outer-.044,clearance+.078),(.64,clearance+.086)]]
                       for t in (-1.59+i*3.18/24 for i in range(25))],BLACK if flare==body else "ffffff")
            if truck:
                # A shallow stamped lip fills the corners above the arch.
                # Keep the inner wall farther inboard on the steering axle.
                inner = .453 if z < 0 else .621
                body.box((s*inner,.586,z),(.028,.512,1.012),DARK)
                profile = [(-.505,.341),(-.505,.838),(.505,.838),(.505,.341)]
                profile += [(.443*cos(i*pi/8),r+.443*sin(i*pi/8)) for i in range(9)]
                body.loft([[(s*x,y,z+dz) for dz,y in profile] for x in (inner,.898)],DARK)
                # Follow the outer lip so the enamel covers the liner corners.
                span = clearance + .045
                wing = [(-span,.339),(-span,belt-.018),(span,belt-.018),(span,.339)]
                wing += [(.498*cos(i*pi/12),r+.498*sin(i*pi/12)) for i in range(13)]
                paint.loft([[(s*x,y,z+dz) for dz,y in wing] for x in (.665,.917)],"ffffff")
                continue
            cap = .934 if kind==MUSCLE else belt
            base = 2*r+(.029 if kind==MUSCLE else .063)
            paint.box((s*.79,(cap+base)/2,z),(.249,cap-base,clearance*2+.05),"ffffff",.038)
        if kind==MUSCLE:
            # Roll the shoulder out over the axles and back in at the waist.
            profile = [(nose+.055,.887,-.072),(nose+.221,.929,-.057),
                       (-1.52,.958,.012),(-1.06,.936,.008),(-.58,.922,-.009),
                       (.31,.921,-.012),(.655,.938,.023),(1.073,.969,.101),
                       (1.51,.984,.126),(1.96,.97,.113),(2.32,.951,.074),
                       (end-.083,.922,.038),(end-.033,.86,.009)]
            paint.loft([[(s*x,belt+dy,z) for x,dy in
                         [(.612,-.194),(.877,-.194),(w,-.165),(w-.004,h-.073),
                          (w-.028,h-.031),(w-.082,h-.004),(.737,h),(.612,min(h-.008,-.021))]]
                        for z,w,h in profile],"ffffff")
            body.loft([[(s*(w+dx),belt+h+dy,z) for dx,dy in
                        [(-.016,-.097),(.005,-.097),(.005,-.084),(-.016,-.084)]]
                       for z,w,h in profile[1:-1]],LIGHT)
        elif low:
            stations = [nose+.075,nose+.113,nose+.221,-1.47,-1.043,.39,1.63,end-.169,end-.095]
            paint.loft([[(s*x,y,z) for x,y in
                         [(.697,belt-.174),(.907,belt-.174),(.931,belt-.038),
                          (.913,belt-.014),(.861,belt+.002),(.696,belt-.013)]]
                        for z in stations],"ffffff")
            if kind!=SS:
                body.loft([[(s*x,belt+dy-drop*max(0,(-z-1.043)/(-nose-1.043)),z)
                            for x,dy in [(.919,-.078),(.944,-.078),(.944,-.054),(.919,-.054)]]
                           for z in stations[1:-1]],BLACK)
        else:
            paint.box((s*.812,belt-.081,(nose+end)/2),(.212,.176,end-nose-.166),"ffffff",.093)
            body.box((s*.926,belt-.05,(nose+end)/2),(.023,.031,end-nose-.379),BLACK)
        if not low:
            body.box((s*.915,.328,-.036),(.158,.068,1.794),STEEL,.061)
            for x in (.873,.92,.968):
                body.box((s*x,.364,-.036),(.013,.009,1.721),BLACK)
    paint.box((0,(belt+r)/2-.054,(nose-.977)/2),(.934,belt-r-.102,-nose-1.09),"ffffff",.102)
    if low and kind!=MUSCLE:
        for i in range(skin_start,len(paint.vertices)):
            x,y,z = paint.vertices[i]
            if z < -1.043 and y>.69:
                fraction = min(1,(y-.69)/.155)
                paint.vertices[i] = (x,y-drop*fraction*(-z-1.043)/(-nose-1.043),z)
    if truck:
        paint.box((0,.856,.535),(1.746,.896,.147),"ffffff",.067)
        body.box((0,.84,1.535),(1.59,.117,1.95),TRIM,.026)
        for i in range(13):
            body.box((-.684+i*.114,.912,1.561),(.047,.031,1.8),STEEL)
        for s in (-1,1):
            paint.box((s*.742,1.042,1.577),(.118,.486,1.819),"ffffff",.045)
            body.box((s*.918,1.049,0),(.01,.164,4.939),CREAM)
            body.box((s*.844,1.315,1.593),(.157,.027,1.871),LIGHT)
    else:
        paint.box((0,(belt+r)/2-.01,(1.277+end)/2),(1.286,belt-r-.002,end-1.296),"ffffff",.045)
    paint.box((0,(belt+r)/2-.023,end-.103),(1.78,belt-r-.012,.162),"ffffff",.061)
    # A recessed apron closes the gaps below the grille between the wings.
    bottom = .354 if low else .465
    height = .57 if low else (.751 if truck else .854)
    paint.box((0,(bottom+height)/2,nose+.121),(1.756,height-bottom,.196),"ffffff",.079)
    if truck or kind==TRAIL:
        body.box((0,.602,nose+.003),(1.212,.159,.059),BLACK,.024)
        for i in range(3):
            body.box((0,.542+i*.054,nose-.031),(1.137,.018,.021),STEEL)
    if low and kind != SS:
        body.box((0,.437,nose+.005),(1.006,.089,.057),BLACK,.013)
    cabin(car,paint,kind,deck,belt)


def buggy(car, paint):
    body = car.static
    controls(car)
    body.box((0,.293,0),(1.226,.078,1.366),BLACK,.059)
    body.box((0,.415,0),(.715,.214,2.407),TRIM,.041)
    body.box((0,.555,.191),(1.185,.314,.533),BLACK,.07)
    for s in (-1,1):
        x = s*.644
        body.box((s*.331,.714,.172),(.557,.112,.512),BLACK,.083)
        body.box((s*.331,1.137,.511),(.554,.819,.14),BLACK,.063)
        body.box((s*.331,1.149,.436),(.357,.664,.035),"87442c",.016)
        body.box((s*.331,1.548,.508),(.344,.21,.122),DARK,.057)
        pts = [(x,.333,-.656),(x,1.115,-.704),(s*.598,1.963,-.34),
               (s*.612,1.947,.698),(x,.956,1.329),(s*.494,.407,1.171)]
        for a,b in zip(pts,pts[1:]):
            body.rod(a,b,.038,BLACK,12)
        body.rod((x,.31,.611),(s*.612,1.936,.698),.037,BLACK)
        body.rod((x,.397,-.67),(x,.366,.683),.036,TRIM)
        body.rod((x,.948,-.665),(x,.521,.527),.032,BLACK)
        body.rod((x,.639,-.663),(x,.96,.584),.033,BLACK)
        paint.loft([[(s*u,y,z) for z,y in [(-.671,.433),(.62,.421),(.627,.764),(.393,.608),(-.593,.881)]]
                    for u in (.613,.661)],"ffffff")
        for z in (-1.08,1.08):
            shock = s*(.378 if z < 0 else .498)
            body.rod((shock,.989,z),(shock,.356,z),.046,TRIM)
            body.rod((shock,.895,z),(s*.523,.965,z),.028,BLACK)
            for i in range(6):
                paint.rod((shock,.663+.05*i,z),(shock,.686+.05*i,z),.068,"ffffff",10)
            paint.loft([[(s*u,y,z+dz) for u,y in [(.49,h),(.857,h-.039),(.853,h+.027),(.494,h+.078)]]
                        for dz,h in [(-.393,.776),(-.272,.908),(.196,.953),(.416,.795)]],"ffffff")
        body.rod((s*.612,1.906,.686),(-s*.626,.718,.613),.024,TRIM)
        body.rod((s*.404,.455,-1.421),(s*.368,.615,-1.147),.031,BLACK)
    body.rod((-.46,.455,-1.421),(.46,.455,-1.421),.041,BLACK)
    body.rod((-.65,1.94,-.344),(.65,1.94,-.344),.033,BLACK)
    body.box((0,.806,1.067),(1.187,.318,.683),DARK,.068)
    body.box((0,.669,-1.213),(.804,.363,.326),BLACK,.059)
    for i in range(7):
        body.box((0,.544+i*.039,-1.383),(.51,.012,.034),STEEL)


def pickup_panel(batch, end, x, y, width, height, bevel, start, stop, colour):
    w, h = width/2, height/2
    outline = [(-w+bevel,-h),(w-bevel,-h),(w,-h+bevel),(w,h-bevel),
               (w-bevel,h),(-w+bevel,h),(-w,h-bevel),(-w,-h+bevel)]
    batch.loft([[(x+i,y+j,end+d) for i,j in outline] for d in (start,stop)],colour)


def pickup_tailgate(body, tail, reverse, end):
    # The upper gate closes the bed between the two upright lamp towers.
    pickup_panel(body,end,0,1.08,1.444,.422,.024,-.032,-.017,BLACK)
    pickup_panel(body,end,0,1.08,1.422,.402,.022,-.018,-.009,CHROME)
    pickup_panel(body,end,0,1.08,1.384,.357,.014,-.011,-.005,STEEL)
    body.box((0,1.049,end-.002),(1.376,.164,.012),CREAM)
    for y in (.959,1.139):
        body.box((0,y,end+.002),(1.39,.016,.018),CHROME)
    pickup_panel(body,end,0,1.2,.244,.092,.012,-.009,.004,BLACK)
    body.box((0,1.217,end+.016),(.202,.032,.03),CHROME)
    for side in (-1,1):
        x = side*.805
        pickup_panel(body,end,x,1.037,.159,.372,.03,-.046,-.006,CHROME)
        pickup_panel(body,end,x,1.037,.134,.346,.023,-.01,.001,BLACK)
        pickup_panel(tail,end,x,1.094,.112,.209,.018,-.002,.015,"ffffff")
        pickup_panel(reverse,end,x,.927,.112,.09,.015,-.002,.012,"ffffff")


def tourer_rear(car, tail, reverse, end):
    body = car.static
    pickup_panel(body,end,0,.802,.688,.207,.012,-.048,.002,BLACK)
    pickup_panel(body,end,0,.805,.527,.116,.007,.001,.006,"dbc48a")
    for side in (-1,1):
        # The boot cut slopes outwards through both rows of the lamp.
        def pane(batch, outline, start, stop, colour):
            batch.loft([[(side*x,y,end+z) for x,y in outline]
                        for z in (start,stop)],colour)

        pane(body,[(.326,.704),(.558,.691),(.858,.691),(.882,.709),
                   (.873,.892),(.859,.905),(.326,.905)],-.062,.01,BLACK)
        pane(tail,[(.337,.717),(.546,.702),(.502,.821),(.337,.821)],.006,.016,"ffffff")
        pane(tail,[(.557,.702),(.851,.702),(.87,.715),(.865,.821),(.513,.821)],.006,.016,"ffffff")
        pane(reverse,[(.337,.832),(.498,.832),(.475,.894),(.337,.894)],.006,.016,"ffffff")
        pane(body,[(.509,.832),(.865,.832),(.861,.883),(.85,.894),(.486,.894)],.006,.016,"b53721")
        pivot(f"Rear flasher {side}",car.root,(side*.774,.863,end+.016))


def lamps(car,paint,kind,nose,end,head,tail,reverse):
    body = car.static
    low = kind in (MUSCLE,GT,SS)
    bug = kind==BUGGY
    fx,fy,rx,ry = ((.537,.84,.562,.907) if bug else
                   (.73,.436,.74,.703) if low else (.76,1.22,.69,.55))
    for s in (-1,1):
        for label,x,y,z in [("Front",fx,fy,nose),("Rear",rx,ry,end)]:
            if kind==GT:
                if label=="Rear":
                    continue
                pivot(f"Front flasher {s}",car.root,(s*.765,.636,nose-.038))
                continue
            # Bring the housing forward of the bumper or moulded wheel arch.
            offset = ({BUGGY:.084, TRAIL:.032, SS:.047}.get(kind,0)
                      if label=="Front" else (-.049 if bug else 0))
            z -= offset
            depth = .068 + abs(offset)
            pivot(f"{label} flasher {s}",car.root,(s*x,y,z))
            if kind==TRUCK:
                pickup_panel(body,z,s*x,y,.175,.079,.011,0,depth if label=="Front" else -depth,BLACK)
                continue
            body.box((s*x,y,z+depth*(.5 if label=="Front" else -.5)),(.175,.079,depth),BLACK,.014)
        if kind==MUSCLE:
            # Inset rear panel with separated lenses and bright bumper surround.
            body.box((s*.607,.827,end-.028),(.57,.199,.092),CHROME,.044)
            body.box((s*.607,.827,end+.017),(.518,.157,.019),BLACK)
            for x in (.524,.746):
                tail.box((s*x,.827,end+.03),(.194,.112,.017),"ffffff")
            reverse.box((s*.394,.827,end+.028),(.052,.105,.018),"ffffff")
            body.rod((s*.574,.189,end-.049),(s*.574,.364,end-.217),.044,TRIM,10)
            body.rod((s*.574,.176,end-.066),(s*.574,.176,end+.076),.057,CHROME,12)
            body.rod((s*.574,.176,end+.074),(s*.574,.176,end+.08),.046,BLACK,12)
            continue
        if kind in (TRUCK,GT):
            continue
        tx,ty = ((.48,.81) if bug else (.608,.827) if low else (.702,.733))
        body.box((s*tx,ty,end-.036),(.54 if low else .288,.171,.082),BLACK,.027)
        tail.box((s*tx,ty,end+.009),(.492 if low else .243,.116,.032),"ffffff",.014)
        reverse.box((s*(tx-(.194 if low else .073)),ty,end+.026),(.067,.084,.013),"ffffff",.005)
    if kind==GT:
        tourer_rear(car,tail,reverse,end)
    if kind==TRUCK:
        pickup_tailgate(body,tail,reverse,end)
    if bug:
        for s in (-1,1):
            head.box((s*.365,.889,nose+.007),(.178,.069,.061),"ffffff",.029)
        return
    truck = kind==TRUCK
    bumper = CHROME if kind in (TRUCK,MUSCLE) else BLACK
    for z in (nose,end):
        body.box((0,.311 if low else .418,z+(.054 if z<0 else -.048)),(1.896,.145,.169),bumper,.079)
    if kind==MUSCLE:
        body.box((0,.805,end-.031),(.718,.221,.08),TRIM,.029)
        body.box((0,.803,end+.014),(.434,.128,.024),BLACK)
        body.box((0,.803,end+.03),(.391,.096,.014),LIGHT)
    if kind in (SUV,TRUCK,MUSCLE):
        y = .692 if low else 1.015
        body.box((0,y,nose+.082),(1.806,.448 if not low else .328,.142),bumper,.062)
        body.box((0,y,nose+.017),(1.744,.39 if not low else .293,.052),BLACK,.021)
        if truck:
            for i in range(13):
                body.box((i*.094-.564,y,nose-.017),(.016,.364,.038),LIGHT)
            for i in range(3):
                body.box((0,y+.137*(i-1),nose-.046),(1.222,.022,.021),CHROME)
            for s in (-1,1):
                body.box((s*.742,y,nose-.008),(.304,.334,.043),STEEL,.024)
        elif kind==SUV:
            for i in range(15):
                body.box((i*.067-.469,y,nose-.017),(.021,.365,.035),LIGHT)
            body.rod((0,y,nose-.038),(0,y,nose-.059),.122,BLACK,24)
            body.ring((0,y,nose-.059),(0,0,1),.115,.009,CHROME,24,6)
            for s in (-1,1):
                body.box((s*.783,1.295,-1.962),(.162,.091,.229),BLACK,.044)
                body.box((s*.783,1.349,-1.962),(.138,.034,.201),"f3d9ab",.056)
                for z in (.275,.468,1.078):
                    for h in (.771,1.165):
                        body.box((s*.94,h,z),(.041,.062,.107),TRIM,.011)
                for z in (.637,.76):
                    body.rod((s*.747,.26,z),(s*.981,.26,z),.046,STEEL,14)
            body.box((0,.628,nose+.027),(1.734,.26,.159),BLACK,.061)
            for i in range(3):
                body.box((0,.545+.067*i,nose-.058),(1.577,.021,.029),TRIM)
        else:
            for i in range(5):
                body.box((0,y-.108+i*.054,nose-.019),(.954,.015,.029),TRIM)
            body.box((0,y,nose-.035),(.064,.31,.038),CHROME)
            body.loft([[(-w,h-.084,z),(w,h-.084,z),(w,h+.029,z),(-w,h+.029,z)]
                       for z,h,w in [(-2.282,.98,.341),(-2.093,1.008,.377),(-1.36,1.049,.436),(-1.077,1.051,.421)]],BLACK)
            body.box((0,1.074,-1.726),(.46,.101,.527),BLACK,.045)
            body.box((0,1.082,-1.993),(.394,.052,.019),TRIM)
            body.box((0,1.232,2.315),(1.723,.054,.181),BLACK,.042)
            for s in (-1,1):
                body.rod((s*.568,1.016,2.231),(s*.568,1.219,2.327),.028,BLACK)
        for s in (-1,1):
            for x in ([.537,.781] if low else [.738 if truck else .692]):
                rad = .086 if low else .129
                if low:
                    # The lens hides the centre of the bezel. Use a capped radial profile.
                    body.loft([[(s*x+radius*cos(i*tau/24),y+radius*sin(i*tau/24),nose+dz)
                                for i in range(24)] for radius,dz in
                               [(.11,.01),(.11,-.043),(.1,-.059),(.081,-.06)]],CHROME)
                    head.rod((s*x,y,nose-.055),(s*x,y,nose-.064),rad,"ffffff",24)
                    continue
                body.rod((s*x,y,nose+.018),(s*x,y,nose-.054),rad+.024,BLACK,28)
                body.ring((s*x,y,nose-.056),(0,0,1),rad+.005,.011,CHROME,28,6)
                head.rod((s*x,y,nose-.049),(s*x,y,nose-.063),rad,"ffffff",24)
    elif kind==SS:
        # Graphite impact strip, inset lower intake and wraparound corner returns.
        for s in (-1,1):
            body.loft([[(s*x,y,nose+dz) for y,dz in
                        [(.365,.094),(.365,d+.025),(.391,d),(.511,d),(.534,d+.024),(.534,.094)]]
                       for x,d in [(.492,-.031),(.842,-.031),(.91,.028),(.936,.082)]],"566069")
            body.box((s*.727,.437,nose-.032),(.225,.108,.021),BLACK,.009)
        body.box((0,.567,nose-.016),(1.857,.104,.125),"252930",.055)
        body.box((0,.437,nose+.025),(1.035,.178,.074),BLACK)
        for y in (.402,.446,.49):
            body.box((0,y,nose-.018),(.977,.013,.018),"596269")
        # End the upper fascia inside the impact strip, clear of the lower grille.
        body.box((0,.66975,nose+.035),(1.802,.3095,.151),TRIM,.063)
        body.box((0,.726,nose-.042),(1.771,.187,.041),BLACK,.013)
        for i in range(6):
            body.box((0,.663+i*.026,nose-.066),(.79,.012,.014),STEEL)
        for s in (-1,1):
            for x in (.524,.746):
                head.box((s*x,.723,nose-.072),(.194,.126,.024),"ffffff",.011)
            body.box((s*.938,.813,.016),(.032,.077,4.181),BLACK)
            for z,tint in [(-1.874,"efa32c"),(1.924,"ce2528")]:
                body.box((s*.958,.816,z),(.011,.048,.172),tint)
            body.box((s*.926,.253,.022),(.042,.098,1.53),TRIM,.016)
            for z in [-.754,.649]:
                body.box((s*.922,.556,z),(.012,.566,.01),TRIM)
            # Fit the inset toll window and the quarter vents to the glass rake.
            def side_point(y,z,offset=.008):
                return (s*(.877-.187*(y-1.029)/.593+offset),y,z)
            outline = [(1.039,-.594),(1.204,-.489),(1.235,-.43),(1.235,.359),
                       (1.216,.397),(1.039,.449)]
            for start,stop in zip(outline,outline[1:]):
                body.rod(side_point(*start),side_point(*stop),.012,BLACK,6)
            body.loft([[side_point(y,z,dx) for y,z in
                       [(1.024,.556),(1.024,.668),(1.65,.365),(1.65,.292)]]
                       for dx in (-.021,.022)],BLACK)
            for i in range(6):
                h = 1.073+.045*i
                body.loft([[side_point(y,z,dx) for y,dx in
                           [(h,-.005),(h,.026),(h+.021,.012),(h+.021,-.005)]]
                           for z in [.688-.48*(h-1.073),.988-1.2*(h-1.073)]],BLACK)
            body.rod((s*.59,.214,2.073),(s*.59,.214,2.289),.039,STEEL,14)
            body.rod((s*.59,.214,2.283),(s*.59,.214,2.295),.031,BLACK,14)
            body.rod((s*.731,1.649,.735),(s*.85,1.035,1.814),.056,BLACK)
            for i in range(6):
                body.box((s*(.386+.086*i),.818,end+.032),(.009,.128,.012),BLACK)
        for i in range(10):
            body.box((0,1.642-.061*i,.795+.106*i),(1.442+.019*i,.045,.147),BLACK,.012)
        body.box((0,.614,end-.016),(1.795,.131,.078),BLACK)
    elif kind==GT:
        # Painted chin spoiler and recessed lower air intake.
        paint.box((0,.337,nose+.032),(1.878,.222,.236),"ffffff",.104)
        body.box((0,.341,nose-.088),(1.115,.106,.019),BLACK)
        for y in (.321,.36):
            body.box((0,y,nose-.098),(1.087,.009,.009),TRIM)
        body.box((0,.636,nose+.05),(1.821,.207,.14),BLACK,.061)
        for s in (-1,1):
            body.box((s*.092,.633,nose-.024),(.169,.117,.038),LIGHT,.016)
            for i in range(5):
                body.box((s*(.035+i*.029),.633,nose-.045),(.021,.097,.012),BLACK)
            # Taper the covers back into the bonnet above the paired optics.
            body.loft([[(s*x,y,z) for x,y in ((.403,.798),(.789,.798),
                        (.781,h),(.411,h))] for z,h in ((-2.343,1.025),(-1.913,.925))],BLACK)
            paint.loft([[(s*x,y,z) for x,y in ((.397,h-.029),(.795,h-.029),
                         (.784,h),(.408,h))] for z,h in ((-2.355,1.049),(-1.88,.937))],"ffffff")
            for x,r in ((.509,.066),(.68,.077)):
                body.rod((s*x,.937,-2.337),(s*x,.937,-2.353),r,STEEL,16)
                head.rod((s*x,.937,-2.35),(s*x,.937,-2.36),r-.01,"ffffff",16)
            body.box((s*.456,.636,nose-.027),(.469,.11,.026),LIGHT)
            body.box((s*.765,.636,nose-.026),(.141,.109,.024),"ff9d29")
            body.box((s*.623,.636,nose-.041),(.009,.103,.008),TRIM)
            body.box((s*.706,.345,nose-.087),(.201,.072,.018),LIGHT)
    else:
        body.box((0,1.029,nose+.027),(1.824,.355,.101),BLACK,.042)
        for i in range(4):
            body.box((0,.935+.066*i,nose-.035),(1.03,.024,.026),TRIM)
        for s in (-1,1):
            head.box((s*.695,1.035,nose-.029),(.29,.194,.039),"ffffff",.016)
            body.box((s*.812,.856,nose-.024),(.167,.074,.026),"ffa823")
            body.rod((s*.347,.427,nose-.099),(s*.347,.819,nose-.075),.031,TRIM)
            body.rod((s*.61,1.958,1.704),(s*.61,2.069,1.704),.034,TRIM)
            body.rod((s*.61,1.958,-.24),(s*.61,2.069,-.24),.034,TRIM)
            body.rod((s*.61,2.061,-.24),(s*.61,2.061,1.704),.031,BLACK)
        body.rod((-.515,.813,nose-.075),(.515,.813,nose-.075),.03,STEEL)
    if kind==TRAIL:
        # Twin hinges and a braced swing-away frame under the full-size spare.
        for y in (.938,1.164):
            body.box((.764,y,2.124),(.157,.109,.081),TRIM,.019)
            body.rod((.759,y-.081,2.171),(.759,y+.081,2.171),.038,BLACK,12)
            body.rod((.759,y,2.173),(.299,1.058,2.144),.031,TRIM)
        body.rod((.759,.948,2.171),(.759,1.152,2.171),.022,STEEL)
        body.rod((.386,1.054,2.142),(-.465,1.054,2.142),.034,TRIM)
        body.box((-.462,1.051,2.121),(.121,.135,.087),BLACK,.018)
        body.rod((.113,1.089,2.101),(.113,1.089,2.211),.115,BLACK,16)
        body.box((-.568,.903,2.118),(.368,.112,.044),BLACK,.017)
        body.box((-.568,.903,2.143),(.344,.086,.012),LIGHT)
        body.rod((-.626,1.311,2.061),(-.174,1.442,2.019),.016,BLACK)
    elif kind==SUV:
        body.rod((0,1.077,2.08),(0,1.077,2.396),.401,BLACK,40)
        body.ring((0,1.077,2.366),(0,0,1),.384,.024,STEEL,40,6)
        body.rod((0,1.077,2.385),(0,1.077,2.42),.355,TRIM,40)
        body.ring((0,1.077,2.42),(0,0,1),.144,.009,LIGHT,28,6)


def brushed_panels(mesh, material):
    """Align the rolling grain across seams on the doors, deck and bonnet."""
    import numpy as np
    uv = mesh.uv_layers.active.data
    for face in mesh.polygons:
        axis = max(range(3), key=lambda k: abs(face.normal[k]))
        for i in face.loop_indices:
            x,y,z = mesh.vertices[mesh.loops[i].vertex_index].co
            along,across = [(y,z), (x,z), (y,x)][axis]
            uv[i].uv = (along/.64, across/.32)

    # Wrap the strokes so the roughness tile repeats without a hard seam.
    width, height = 64, 256
    noise = np.random.default_rng(85).normal(size=(height,width))
    grain = sum(np.roll(noise,k,axis=1) for k in range(12))
    roughness = np.clip(.39 + .036*grain/grain.std(), .30, .48)
    image = bpy.data.images.new("Satin grain roughness",width,height,alpha=False)
    image.colorspace_settings.name = "Non-Color"
    rgba = np.ones((height,width,4),dtype=np.float32)
    rgba[:,:,:3] = roughness[:,:,None]
    image.pixels.foreach_set(rgba.ravel())
    image.pack()
    nodes = material.node_tree.nodes
    shader = nodes.get("Principled BSDF")
    shader.inputs["Metallic"].default_value = .78
    texture = nodes.new("ShaderNodeTexImage")
    texture.image = image
    material.node_tree.links.new(texture.outputs["Color"],shader.inputs["Roughness"])


def build(kind):
    front,rear,x,r,nose,end,belt,colour = specs[kind]
    car = Vehicle(kind)
    if kind == TRUCK:
        # Keep brightwork, painted inserts and tyres on the same surface.
        car.paint = finish("Pickup fittings", palette=[
            (.61,.02,[DARK,TRIM]), (.83,0,[TYRE]), (.49,.01,[BLACK]), (.32,.03,[CREAM]),
            (.25,.62,[CHROME]), (.38,.54,[STEEL]), (.30,.58,[LIGHT]), (.19,0,["496275"])])
    car.root.rotation_euler.z = pi
    car.glass.use_backface_culling = True
    paint,head,tail,reverse = (Batch() for _ in range(4))
    car.shell("Roof",BLACK if kind==BUGGY else "ffffff",car.static if kind==BUGGY else paint)
    car.shell("Hood","ffffff",paint)
    wheel_set(car,kind,(front,rear),x,r)
    if kind==BUGGY:
        buggy(car,paint)
    else:
        bodywork(car,paint,kind,(front,rear),r,nose,end,belt,.095 if kind in (GT,MUSCLE,SS) else .368)
    lamps(car,paint,kind,nose,end,head,tail,reverse)
    for name,batch,tint in [("Buggy enamel" if kind==BUGGY else "Everyday enamel",paint,colour),
                            ("Headlight lens",head,"fff4e1"),("Tail lamp",tail,"e1302a"),
                            ("Reverse lamp",reverse,"f4f4ed")]:
        mat = enamel(name,"ac4541" if kind==GT and batch==reverse else tint)
        part = batch.build(name,car.root,mat,smooth=True)
        if kind==SS and batch==paint:
            brushed_panels(part.data,mat)
    car.save(closed_shells=True)


for name in (sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else specs):
    build(name)
