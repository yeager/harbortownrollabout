"""Rebuild the four-wheel electric ice machine using Bob 0.1.5 and Blender."""
from math import cos, sin, tau
from pathlib import Path
import json
import subprocess
import sys
import tempfile

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from mathutils import Vector
from ice_geometry import ROOT, Batch, pivot, finish, attach, save

bpy.ops.wm.read_factory_settings(use_empty=True)
root = pivot("Ice resurfacer")

teal, deep, black = "068c92","104d63","172332"
white, silver, gold = "f1f1df","aec3c5","ff9d18"
tyre, rubber, red = "222b34","121922","e23e31"
trim="51616e"
paint = finish("Ice machine", palette=[
    (.31,0,[]), (.28,1,[silver,"e0ebee"]), (.44,.95,[trim]), (.76,0,[rubber,tyre]),
    (.57,0,[black]), (.68,0,["374658"]), (.19,0,["d4f7ff",red,"86e3f2"]),
    (.85,0,["c5dcd6","8cbccb"])])
chassis, bin_body, head = Batch(), Batch(), Batch()
bin_axis = (0,.86,-1.69)
conditioner_axis = (0,.47,1.81)
bin_pivot = pivot("Snow bin hinge",root,bin_axis)
lift = pivot("Conditioner lift",root,conditioner_axis)


def form_parts():
    """Read the solid profiles without introducing extra material slots."""
    with tempfile.TemporaryDirectory() as work:
        obj = Path(work)/"pressings.obj"
        result = subprocess.check_output(["bob","eval","--scene","--json","--out",obj,
                                          ROOT/"tools/ice_resurfacer.bob"],text=True)
        for part in json.loads(result)["parts"].values():
            assert part["watertight"] and part["volume"]>0 and not part["non_manifold_edges"]
        sections = {}
        vertices = []
        for line in obj.read_text().splitlines():
            values=line.split()
            if not values: continue
            if values[0]=="o":
                label=values[1]
                sections[label]=([],[])
                start=len(vertices)+1
            if values[0]=="v":
                point=tuple(float(v) for v in values[1:])
                vertices.append(point)
                sections[label][0].append(point)
            if values[0]=="f":
                sections[label][1].append(tuple(int(f)-start for f in values[1:]))
        return sections


pressings=form_parts()
for key,batch,colour in [("Bin",bin_body,white),("Lid",bin_body,teal),("Frame",chassis,deep),
                         ("Water",chassis,teal),("Arch",chassis,teal),("Blade",head,deep)]:
    vertices,faces=pressings[key]
    batch.add([(x,z,-y) for x,y,z in vertices],faces,colour)
    if key=="Arch":
        # Cut back the left wing above the boarding steps.
        batch.add([(-x,z,min(-y,1.405)) for x,y,z in vertices],faces,colour)

# Full-width rubber front roller, tapered bin belt and lid seam.
# Ribbed intake between the lamps with a towing eye below it.
chassis.box((0,.652,-1.89),(.70,.151,.078),deep,.037)
for index in range(9):
    chassis.box((.072*(index-4),.651,-1.931),(.043,.106,.017),rubber,.008)
chassis.ring((-.433,.327,-1.844),(1,0,0),.059,.015,gold,14,6)
chassis.box((0,.439,-1.89),(1.986,.183,.22),rubber,.105)
chassis.box((0,.803,-.732),(1.875,.068,2.035),deep,.18)
for s in [-1,1]:
    def front_band(d,y):
        return [(s*(.661+(.33+d)*cos(a)),y,-1.57-(.33+d)*sin(a))
                for a in [tau*i/48 for i in range(13)]]
    for lo,hi,c in [(1.039,1.15,teal),(1.15,1.183,gold)]:
        corners=[front_band(d,y) for d,y in [(-.014,lo),(.012,lo),(.012,hi),(-.014,hi)]]
        paths=[[(s*(.991+d),y,.223) for d,y in [(-.014,lo),(.012,lo),(.012,hi),(-.014,hi)]],
               *zip(*corners)]
        paths.append([(s*.001,y,-1.9-d) for d,y in [(-.014,lo),(.012,lo),(.012,hi),(-.014,hi)]])
        bin_body.loft(paths,c)
    bin_body.box((s*.49,1.653,-1.58),(.23,.055,.12),black,.023)
    bin_body.rod((s*.59,.844,-1.70),(s*.82,.844,-1.70),.067,silver,12)
    chassis.box((s*.662,.662,-1.899),(.388,.15,.082),black,.04)
    chassis.box((s*.626,.666,-1.944),(.247,.081,.026),"d4f7ff",.01)
    chassis.box((s*.803,.666,-1.944),(.075,.081,.026),gold,.01)
    chassis.box((s*.95,.518,0),(.026,.26,.745),deep)
    for i in range(8):
        chassis.box((s*.969,.526,-.283+i*.081),(.017,.153,.047),black)
    chassis.box((s*.992,.235,0),(.068,.095,.85),rubber,.024)
    for z in [-.28,.28]:
        chassis.rod((s*.895,.33,z),(s*.982,.235,z),.029,silver)
    # Front lamp bezel and retroreflective bumper chevrons.
    chassis.box((s*.667,.663,-1.942),(.399,.135,.015),"8297a2",.006)
    for k in range(3):
        x=s*(.622+.092*k)
        chassis.loft([[(x+s*u,y,z) for u,y in [(-.053,.397),(.005,.397),
                    (.049,.482),(-.009,.482)]] for z in (-2.005,-1.991)],gold)
    # The snow hopper's stiffening ribs roll over its front shoulder.
    # A shallow recessed centre is framed by a broad moulded return.
    for offset,shade in [(0,"dee6df"),(.021,white)]:
        cx = s*.322
        sections = []
        for y,z,width in [(1.224,-1.903,.084),(1.256,-1.902,.143),
                          (1.318,-1.901,.171),(1.36,-1.900,.174),
                          (1.518,-1.828,.174),(1.602,-1.69,.174),
                          (1.625,-1.614,.174)]:
            if offset and y==1.224: continue
            w = width-offset
            # Offset the raised panel along the shoulder's local slope.
            lip = .024 if offset else .015
            sections.append([(cx+x,y+(.003 if offset else 0),z+d) for x,d in
                             [(-w,.012-offset),(-w,-lip+.008),(-w+.012,-lip),
                              (w-.012,-lip),(w,-lip+.008),(w,.012-offset)]])
        bin_body.loft(sections,shade)
    # Rolled side panel reveals, paired toggle clasps and lid pressings.
    for y in (1.239,1.417):
        bin_body.rod((s*.986,y,-1.385),(s*.986,y,-.021),.015,"c5d5d4",10)
    for z in (-1.285,-.13):
        bin_body.box((s*.988,1.512,z),(.031,.158,.083),deep,.009)
        bin_body.box((s*1.004,1.525,z),(.021,.097,.046),silver,.007)
        bin_body.rod((s*.983,1.558,z-.039),(s*.983,1.558,z+.039),.021,trim)
    for x in (.268,.578):
        bin_body.box((s*x,1.722,-.588),(.106,.022,1.326),"0d7984",.05)
    for z in (-1.535,1.288):
        chassis.box((s*.943,.687,z),(.027,.071,.142),black,.01)
        chassis.box((s*.958,.687,z),(.014,.046,.11),gold,.005)
bin_body.build("Rounded snow bin and hinged cover",bin_pivot,paint,bin_axis,True)


def wheel():
    assembly=Batch()
    # Revolve a grooved, crowned tread in local axle coordinates.
    profile=[(-.104,.172),(-.111,.222),(-.108,.28),(-.084,.316),
             (-.052,.32),(-.049,.312),(-.041,.312),(-.037,.32),(.037,.32),
             (.041,.312),(.049,.312),(.052,.32),(.084,.316),(.108,.28),
             (.111,.222),(.104,.172)]
    assembly.loft([[(x,r*cos(t),r*sin(t)) for x,r in profile]
                   for t in (tau*i/40 for i in range(40))],tyre,True)
    vertices,faces=pressings["Rim"]
    assembly.add([(.095+z,x,y) for x,y,z in vertices],faces,silver)
    # Raised bead seat and alternating rim vents.
    assembly.ring((.129,0,0),(1,0,0),.166,.007,"e0ebee",28,5)
    assembly.rod((.111,0,0),(.146,0,0),.060,deep,16)
    for i in range(6):
        a=tau*i/6
        vent=a+tau/12
        yc,zc=.111*cos(vent),.111*sin(vent)
        assembly.rod((.099,yc,zc),(.107,yc,zc),.019,rubber,8)
        y,z=.094*cos(a),.094*sin(a)
        assembly.rod((.10,y,z),(.131,y,z),.014,trim,6)
    return assembly


wheel_mesh=None
for side,s in [("left",-1),("right",1)]:
    for label,z in [("Front",-.98),("Rear",.98)]:
        axle=pivot(label+" "+side+" steering",root,(s*.866,.32,z))
        spin=pivot(label+" "+side+" wheel",axle)
        if wheel_mesh is None:
            tyre_node=wheel().build("Ice tyre",spin,paint,smooth=True)
            wheel_mesh=tyre_node.data
        else:
            tyre_node=attach(bpy.data.objects.new("Ice tyre",wheel_mesh),spin,(0,0,0))
        if s<0: tyre_node.rotation_euler.z=tau*.5
        chassis.rod((s*.53,.32,z),(s*.867,.32,z),.082,trim,12)

# Left footwell. The open rear corner is the only boarding side.
chassis.box((-.322,.768,1.092),(.699,.065,1.495),black,.076)
for x,y in [(-.956,.255),(-.768,.511)]:
    chassis.box((x,y-.025,1.66),(.209,.05,.465),gold,.023)
    for z in [1.50,1.58,1.66,1.74,1.82]:
        chassis.box((x,y+.004,z),(.175,.009,.023),trim)
    for z in [1.47,1.85]:
        chassis.rod((x,y-.045,z),(-.54,.552,z),.025,trim)
pivot("Boarding point",root,(-1.51,0,1.65))
pivot("Operator deck",root,(-.393,.801,.924))
# A sprung seat with rounded bolster, grab rail and a high padded back.
chassis.box((-.393,.927,1.383),(.378,.27,.39),trim,.06)
for i in range(4):
    chassis.box((-.393,.92+i*.045,1.383),(.404,.031,.41),rubber,.06)
chassis.box((-.393,1.13,1.39),(.529,.128,.455),black,.075)
chassis.box((-.393,1.214,1.39),(.518,.068,.451),"374658",.074)
chassis.box((-.393,1.527,1.655),(.476,.679,.092),black,.043)
chassis.box((-.393,1.552,1.592),(.453,.586,.06),"374658",.028)
pivot("Operator seat",root,(-.393,1.248,1.39))
for x in [-.683,-.109]:
    chassis.rod((x,.772,1.808),(x,1.625,1.808),.026,silver)
chassis.rod((-.683,1.625,1.808),(-.109,1.625,1.808),.026,silver)
for y in [1.08,1.37]:
    chassis.rod((-.884,y,.17),(-.884,y,.606),.022,silver)
chassis.rod((-.884,1.08,.606),(-.884,1.37,.606),.022,black)
# Tilted wheel, speed lever, reservoir level sight and switch panel.
hub=Vector((-.393,1.66,.768))
axis=Vector((0,.698,.716)).normalized()
# Operator binnacle and angled charge indicator.
chassis.box((-.395,1.411,.434),(.434,.142,.206),deep,.032)
chassis.box((-.395,1.423,.54),(.365,.102,.018),black,.008)
for i in range(5):
    chassis.box((-.54+i*.035,1.43,.553),(.022,.032,.012),"72dec9" if i<4 else gold)
chassis.rod(hub-axis*.51,hub,.044,black,14)
chassis.box((-.393,1.289,.406),(.293,.253,.227),deep,.049)
steering=pivot("Steering wheel",root,hub)
rim=Batch()
rim.ring(hub,axis,.182,.016,black)
rim.rod(hub-axis*.034,hub+axis*.029,.051,trim,16)
for t in [0,tau*.5,tau*.75]:
    direction=Vector((cos(t),sin(t)*axis.z,-sin(t)*axis.y))
    rim.rod(hub,hub+direction*.179,.014,silver)
rim.build("Three spoke wheel",steering,paint,hub,True)
for s in [-1,1]:
    pivot("Left grip" if s<0 else "Right grip",steering,(s*.173,.038,-.037))
chassis.box((-.027,1.331,1.018),(.194,.133,.45),deep,.04)
chassis.rod((-.026,.78,1.196),(-.026,1.32,1.196),.048,trim)
for i,c in enumerate([red,gold,"a6f6e0"]):
    x=-.086+.06*i
    chassis.rod((x,1.392,.872),(x,1.42,.872),.016,c,10)
lever=pivot("Drive lever",root,(-.048,1.397,1.095))
knob=Batch()
knob.rod((0,0,0),(0,.164,-.045),.012,silver)
knob.rod((0,.145,-.038),(0,.218,-.06),.033,gold,12)
knob.build("Lever handle",lever,paint)
pivot("Lever grip",lever,(0,.184,-.052))
# Separate foot stops avoid trapping either boot between the pedals.
for x in [-.54,-.246]:
    chassis.box((x,.82,.582),(.113,.045,.163),trim,.02)
# Back service panel, water hose reel and amber warning beacon.
chassis.box((.505,1.052,1.887),(.74,.318,.041),deep,.017)
for x in [.235,.78]:
    chassis.box((x,1.153,1.914),(.132,.088,.029),red,.014)
chassis.rod((.503,1.597,.858),(.503,1.694,.858),.131,deep,20)
chassis.rod((.503,1.687,.858),(.503,1.72,.858),.147,silver,20)
chassis.rod((.744,1.609,1.23),(.744,1.964,1.23),.023,trim)
chassis.rod((.744,1.945,1.23),(.744,1.993,1.23),.085,black,18)
chassis.rod((.744,1.99,1.23),(.744,2.095,1.23),.074,gold,18)
pivot("Amber beacon",root,(.744,2.044,1.23))
for i in range(3):
    chassis.ring((.97+i*.029,1.132,1.11),(1,0,0),.278,.015,black)
for z in [.87,1.35]:
    chassis.rod((.91,1.25,z),(1.054,1.25,z),.026,silver)
chassis.rod((.963,.919,.554),(.963,1.474,.554),.035,deep)
chassis.rod((.988,.93,.554),(.988,1.33,.554),.017,"86e3f2")
# A compact rotary brush tucked under the leading right corner.
chassis.rod((.592,.376,-1.528),(.826,.206,-1.747),.039,trim)
pivot_brush=pivot("Board brush",root,(.826,.107,-1.747))
brush=Batch()
brush.rod((0,-.106,0),(0,.055,0),.227,black,24)
brush.rod((0,.048,0),(0,.089,0),.221,gold,24)
brush.rod((0,.087,0),(0,.14,0),.081,trim,14)
for i in range(18):
    t=tau*i/18
    brush.rod((.175*cos(t),.037,.175*sin(t)),(.229*cos(t),-.10,.229*sin(t)),.011,trim,5)
brush.build("Nylon edge broom",pivot_brush,paint,smooth=True)
# Louvered rear air intake, charging socket and reflectors.
for y in (.959,1.006,1.053,1.10,1.147):
    chassis.box((.49,y,1.913),(.274,.021,.029),rubber,.009)
for x in (.246,.765):
    chassis.box((x,.979,1.916),(.135,.035,.024),gold,.009)
chassis.rod((.824,1.365,1.73),(.824,1.365,1.852),.066,black,16)
chassis.rod((.824,1.365,1.841),(.824,1.365,1.87),.049,silver,16)
chassis.rod((.503,1.665,.858),(.503,1.682,.858),.138,rubber,20)
chassis.box((.503,1.734,.858),(.198,.047,.049),black,.02)
chassis.build("Machine chassis and operator station",root,paint,smooth=True)

# The entire rear attachment rotates up about the transverse cross shaft.
chassis_pin=Batch()
chassis_pin.rod((-.79,.47,1.81),(.79,.47,1.81),.052,silver,16)
chassis_pin.build("Lift cross shaft",root,paint)
for s in [-1,1]:
    x=s*.712
    head.rod((x,.47,1.81),(x,.237,2.411),.053,silver,10)
    head.rod((x,.47,1.81),(x,.258,2.12),.036,trim,10)
    head.box((s*1.049,.135,2.474),(.031,.236,.834),silver,.015)
    head.rod((s*.919,.203,2.75),(s*.919,.273,2.91),.02,silver)
head.rod((0,.452,1.84),(0,.291,2.37),.117,trim,18)
head.rod((.277,.525,1.813),(.277,.366,2.416),.018,"4fbed0")
head.rod((.277,.366,2.416),(.277,.26,2.919),.018,"4fbed0")
head.rod((-.982,.252,2.912),(.982,.252,2.912),.034,silver,14)
for i in range(15):
    x=(i-7)*.133
    head.rod((x,.253,2.912),(x,.179,2.915),.011,deep)
head.box((0,.055,2.807),(1.956,.107,.041),rubber)
head.box((0,.0735,2.892),(1.948,.129,.034),"c5dcd6")
head.box((0,.014,2.953),(1.956,.024,.149),"c5dcd6")
# Flexible woven wings trail the central 1.956 m water bar. The ends
# wick water out to the boards, past the rigid stainless side shoes.
for side,label in [(-1,"left"),(1,"right")]:
    # The wet edge reaches full width at the outlet line. Round the
    # trailing corner inward so it follows the board during a 7.03 m turn.
    outline = [(.966,2.888),(.972,2.873),(.987,2.867),(1.089,2.867),
               (1.104,2.873),(1.110,2.888),(1.110,2.958),(1.105,2.969),
               (1.084,3.019),(1.057,3.052),(1.028,3.065),(.987,3.065),
               (.972,3.059),(.966,3.044)]
    head.loft([[(side*x,y,z) for x,z in outline] for y in (.004,.031)],"8cbccb")
    head.rod((side*.941,.202,2.914),(side*1.026,.041,2.958),.012,"51b3d2")
    pivot("Edge "+label,lift,(side*1.11,.004-conditioner_axis[1],2.958-conditioner_axis[2]))
# Matched blade-depth adjusters, threaded collars and clamp bolts.
for s in (-1,1):
    x=s*.86
    head.rod((x,.255,2.38),(x,.366,2.38),.053,trim,12)
    head.rod((x,.354,2.38),(x,.47,2.38),.018,silver,10)
    head.ring((x,.464,2.38),(0,1,0),.084,.011,gold,16,6)
    head.rod((x-.083,.464,2.38),(x+.083,.464,2.38),.009,black)
    for n in range(5):
        x=s*(.10+n*.187)
        head.rod((x,.247,2.654),(x,.301,2.654),.022,silver,6)
head.build("Conditioner, water bar and towel",lift,paint,conditioner_axis,True)
for name,x in [("Water left",-.978),("Water centre",0),("Water right",.978)]:
    pivot(name,lift,(x,.004-conditioner_axis[1],2.958-conditioner_axis[2]))
save("ice_resurfacer","vehicles",root)
