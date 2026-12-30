"""Build the open two-seat electric cart from the four closed Bob mouldings."""
import sys
from pathlib import Path
from math import cos, sin, pi, tau

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).parent))
from specialist_parts import Vehicle, Batch, pivot, finish, attach, save, TRIM, DARK, LIGHT, TYRE, STEEL


def enamel(name, colour):
    mat = finish(name,.21,.33)
    nodes = mat.node_tree.nodes
    nodes.remove(next(node for node in nodes if node.type=="VERTEX_COLOR"))
    mat.diffuse_color = tuple((int(colour[k:k+2],16)/255)**2.2 for k in (0,2,4))+(1,)
    nodes.get("Principled BSDF").inputs["Base Color"].default_value = mat.diffuse_color
    return mat


def running_gear(car):
    rubber = Batch()
    for z in (-.875,.895):
        car.static.rod((-.588,.252,z),(.588,.252,z),.055,TRIM,12)
        for side in (-1,1):
            car.static.rod((side*.448,.253,z),(side*.328,.341,z*.79),.027,STEEL)
    # A wide low-pressure tread, rolled sidewall and recessed ten-spoke rim.
    profile = [(-.102,.139),(-.116,.17),(-.114,.207),(-.091,.239),(-.067,.252),
               (.067,.252),(.091,.239),(.114,.207),(.116,.17),(.102,.139)]
    rubber.loft([[(x,r*cos(a),r*sin(a)) for x,r in profile]
                 for a in (i*tau/28 for i in range(28))],TYRE,True)
    rubber.rod((-.094,0,0),(.09,0,0),.145,DARK,24)
    rubber.ring((.101,0,0),(1,0,0),.137,.011,LIGHT,28,5)
    for i in range(10):
        a = i*tau/10
        rubber.rod((.09,.025*cos(a),.025*sin(a)),(.104,.136*cos(a+.19),.136*sin(a+.19)),.014,STEEL,6)
    rubber.rod((.084,0,0),(.119,0,0),.048,LIGHT,14)
    rubber.rod((.114,0,0),(.123,0,0),.029,TRIM,12)
    mesh = None
    for axle,z in [('front',-.875),('rear',.895)]:
        for side in (-1,1):
            spin = pivot(f"Rolling wheel {axle} {side}",car.root,(side*.582,.252,z))
            if mesh is None:
                obj = rubber.build("Tire and rim",spin,car.paint,smooth=True)
                mesh = obj.data
            else:
                obj = attach(bpy.data.objects.new("Tire and rim",mesh),spin,(0,0,0))
            if side<0:
                obj.rotation_euler.z = pi


def controls(car):
    body = car.static
    pivot("Operator seat",car.root,(-.331,.77,.214))
    at = Vector((-.331,1.176,-.398))
    axis = Vector((0,.698,.716)).normalized()
    body.rod(at-axis*.394,at,.031,TRIM,12)
    steering = pivot("Steering wheel",car.root,at)
    rim = Batch()
    rim.ring((0,0,0),axis,.18,.015,TYRE,28,6)
    rim.rod(-axis*.053,axis*.024,.061,TRIM,16)
    for a in [0,pi,1.5*pi]:
        end = Vector((cos(a),sin(a)*axis.z,-sin(a)*axis.y))
        rim.rod(end*.042,end*.181,.013,STEEL,8)
    rim.rod(axis*.019,axis*.031,.037,TYRE,12)
    rim.build("Steering rim",steering,car.paint,smooth=True)
    for s,name in [(-1,"Left grip"),(1,"Right grip")]:
        pivot(name,steering,(s*.173,.038,-.037))
    body.box((0,.864,-.63),(1.251,.275,.16),DARK,.067)
    body.box((.357,.87,-.551),(.428,.147,.044),TRIM,.019)
    body.box((.357,.87,-.527),(.37,.105,.012),TYRE,.005)
    for x in (-.468,-.18):
        body.rod((x,.327,-.533),(x,.454,-.487),.014,STEEL)
        body.box((x,.452,-.482),(.127,.036,.083),TYRE,.017)
    body.box((-.315,1.005,-.587),(.334,.14,.12),TRIM,.059)
    body.box((-.315,1.008,-.525),(.267,.096,.018),DARK,.008)
    for i in range(5):
        body.box((-.411+i*.036,1.012,-.515),(.024,.043,.009),"9ac733" if i<4 else "324d41")
    for x in (.12,.348):
        body.box((x,.744,-.51),(.193,.058,.17),TRIM,.042)
        body.ring((x,.772,-.505),(0,1,0),.058,.01,STEEL,16,5)
        body.rod((x,.769,-.505),(x,.778,-.505),.044,DARK,16)


def bag(body):
    body.box((0,.511,1.258),(.942,.084,.307),TRIM,.078)
    body.rod((-.521,1.187,.797),(.521,1.187,.797),.031,DARK)
    for x,colour in [(-.231,"c37035"),(.231,"336f86")]:
        body.rod((x,.536,1.266),(x,1.435,1.095),.139,colour,16)
        body.rod((x,1.383,1.105),(x,1.464,1.091),.15,TYRE,16)
        body.rod((x,.529,1.266),(x,.631,1.246),.145,DARK,16)
        body.rod((x,.796,1.347),(x,1.032,1.298),.084,colour,12)
        body.rod((x,1.16,.789),(x,1.16,1.047),.03,DARK)
        body.rod((x,1.148,1.148),(x,1.196,1.136),.149,TRIM,16)
        for i in range(5):
            a = tau*i/5
            top = Vector((x+.139*cos(a),1.586+.041*i,1.012+.124*sin(a)))
            body.rod((x+.084*cos(a),1.422,1.101+.088*sin(a)),top,.009,LIGHT)
            body.rod(top-Vector((.004,0,.002)),top+Vector((.05,.021,.027)),.022 if i!=4 else .035,
                     LIGHT if i!=4 else DARK,8)


def canopy_post(body, side, rear):
    # Follow the windshield rake up to the header, then turn into a wider roof foot.
    y0, z0, slope = (.752, .783, .040) if rear else (.967, -.775, .141)
    rings = []
    for y, inset, radius in [(y0,0,.033), (y0+.051,0,.03), (1.87,0,.028),
                             (1.94,.008,.029), (1.986,.029,.033),
                             (2.016,.063,.041), (2.052,.106,.054)]:
        z = z0 + slope*(y-y0)
        rings.append([(side*(.607-inset)+radius*cos(tau*i/10), y,
                       z+radius*sin(tau*i/10)) for i in range(10)])
    body.loft(rings, DARK)


def wrap_bumper(body):
    # Keep the centre plate and frame mounts, curl the exposed ends towards the tyres.
    rings = []
    for x, sweep, scale in [(-.646,.114,.62),(-.624,.074,.92),(-.572,.036,1),
                            (-.469,.009,1),(-.31,0,1),(.31,0,1),(.469,.009,1),
                            (.572,.036,1),(.624,.074,.92),(.646,.114,.62)]:
        rings.append([(x,.293+h*scale,-1.254+sweep+d*scale) for h,d in
                      [(-.057,-.062),(-.041,-.086),(.038,-.086),(.057,-.065),
                       (.057,.061),(.035,.086),(-.036,.086),(-.057,.061)]])
    body.loft(rings, TYRE)


def upholstery(body):
    # Keep the original hip height. The rolled edge drops away behind each knee.
    body.loft([[(x,.714+h*scale,z) for z,h in
                [(-.085,-.012),(-.079,.024),(-.048,.049),(.036,.056),
                 (.32,.056),(.411,.041),(.43,.012),(.415,-.045),(-.047,-.055)]]
               for x,scale in [(-.653,.48),(-.633,.84),(-.585,1),(.585,1),(.633,.84),(.653,.48)]],
              "d4ae7c")
    # Two padded backrests with an inset centre panel and a contrasting welt.
    for side in (-1,1):
        cx = side*.317
        for width,front,base,height,colour in [(.306,.424,.818,.519,"b28a60"),
                                              (.253,.409,.869,.429,"f2dfbb")]:
            body.loft([[(cx+u*width*scale,base+height*v,front+depth+.047*v)
                        for u,depth in [(-1,.03),(-.93,.009),(-.58,0),(.58,0),(.93,.009),
                                        (1,.03),(.966,.087),(.85,.105),(-.85,.105),(-.966,.087)]]
                       for v,scale in [(0,.836),(.05,.98),(.19,1),(.83,.979),(.954,.92),(1,.777)]],
                      colour)
        for h in (.998,1.048,1.098):
            z = .409+.047*(h-.869)/.429
            body.rod((cx-.164,h,z),(cx+.164,h,z),.004,"ceab81",6)


def build():
    car = Vehicle("golf_cart")
    # One packed material for the chassis, rolling wheels and steering assembly.
    car.paint = finish("Cart fittings",palette=[
        (.61,.02,[TRIM,DARK]),(.83,0,[TYRE]),(.31,.77,[STEEL,LIGHT]),
        (.54,0,["d4ae7c","b28a60","f2dfbb","ceab81"]),
        (.35,0,["f0e2c6"]),(.79,0,["c37035","336f86"]),
        (.24,0,["9ac733","324d41"]),(.43,0,[])])
    car.root.rotation_euler.z = pi
    body = car.static
    panels = Batch()
    for name in ("Battery","Cowl","Wing"):
        car.shell(name,"ffffff",panels)
    car.shell("Canopy","f0e2c6")
    body.box((0,.209,.017),(.674,.126,1.945),TRIM,.049)
    body.box((0,.298,-.247),(1.343,.071,.697),DARK,.084)
    for i in range(14):
        body.box((-.557+i*.086,.333,-.286),(.024,.012,.554),TRIM)
    body.box((0,.487,-.831),(.666,.523,.422),TRIM,.066)
    body.box((0,.43,.891),(.766,.377,.641),TRIM,.05)
    for x in (-.225,.225):
        body.rod((x,.258,-1.268),(x,.258,-.903),.032,TRIM,8)
    wrap_bumper(body)
    body.box((0,.292,-1.337),(.611,.069,.032),STEEL,.015)
    # Padded bench and arm rests. Both footwells are open to the side.
    upholstery(body)
    for side in (-1,1):
        x = side*.607
        body.rod((x,.686,.387),(x,.945,.363),.019,STEEL)
        body.rod((x,.684,.003),(x,.938,.021),.019,STEEL)
        body.box((x,.934,.174),(.084,.052,.418),DARK,.039)
        body.rod((side*.498,.775,.565),(side*.498,1.236,.55),.024,TRIM)
        canopy_post(body, side, False)
        canopy_post(body, side, True)
        body.rod((x,.762,.76),(x,1.003,.513),.017,STEEL)
        body.box((side*.679,.275,-.245),(.088,.09,.680),STEEL,.034)
    car.windows.loft([[(x,y,z+dz) for x,dz in [(-.602,-.007),(.602,-.007),(.602,.007),(-.602,.007)]]
                      for y,z in [(1.025,-.769),(1.76,-.664)]],"99bdcc")
    body.rod((-.618,1.757,-.664),(.618,1.757,-.664),.014,TRIM)
    body.rod((-.62,1.366,-.72),(.62,1.366,-.72),.012,TRIM)
    body.rod((0,2.066,-.643),(0,1.924,-.648),.016,TRIM)
    body.box((0,1.908,-.644),(.302,.095,.044),TYRE,.018)
    body.box((0,1.908,-.618),(.272,.076,.022),LIGHT,.008)
    # Rubber lamp surrounds and a chrome cowl spear.
    for side in (-1,1):
        body.box((side*.449,.718,-1.253),(.23,.115,.085),TRIM,.041)
    body.box((0,.718,-1.276),(.541,.036,.023),LIGHT,.01)
    body.rod((0,.718,-1.267),(0,.718,-1.302),.044,DARK,12)
    body.rod((0,.718,-1.294),(0,.718,-1.305),.029,LIGHT,12)
    controls(car)
    running_gear(car)
    bag(body)
    for name,y,z,tint in [('Headlight lens',.718,-1.276,'fff4de'),
                          ('Tail lamp',.707,1.228,'d43d32'),('Reverse lamp',.638,1.229,'f4f3df')]:
        lamps = Batch()
        for s in (-1,1):
            lamps.box((s*.449,y,z),(.184,.043 if name=='Reverse lamp' else .082,.055),"ffffff",.027)
        lamps.build(name,car.root,enamel(name,tint),smooth=True)
    for s in (-1,1):
        pivot("Front flasher "+str(s),car.root,(s*.447,.635,-1.278))
        pivot("Rear flasher "+str(s),car.root,(s*.447,.777,1.222))
    panels.build("Cart enamel",car.root,enamel("Cart enamel","286553"),smooth=True)
    car.save(closed_shells=True)


if __name__ == "__main__":
    build()
