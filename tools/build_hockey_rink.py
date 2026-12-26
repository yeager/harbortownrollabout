"""Outdoor rink with hinged gates and removable goals. Rebuild in Blender."""
import sys
from pathlib import Path
from math import atan2, cos, sin, sqrt, pi, tau

sys.path.insert(0, str(Path(__file__).resolve().parent))
import bpy
from ice_geometry import Batch, pivot, finish, save

bpy.ops.wm.read_factory_settings(use_empty=True)
root = pivot("Hockey rink")
white, yellow, red, blue = "f2f5ef", "f7bb1a", "db293b", "1662a7"
steel, trim = "778996", "263b51"
paint = finish("Rink hardware", palette=[
    (.4,0,[]),(.32,1,[steel]),(.5,0,[trim]),(.48,0,[yellow]),
    (.33,0,[blue]),(.34,0,[red]),(.52,0,[white]),(.65,0,["cee4ed"])])
deck = finish("Chilled rink slab", 0, .54)
glass = finish("Safety glazing", 0, .16, .15)
boards, shields, lines = Batch(), Batch(), Batch()


def corner(index, steps=32):
    cx, cz = [(21.5,6.5),(-21.5,6.5),(-21.5,-6.5),(21.5,-6.5)][index]
    return [(cx+8.5*cos(t),cz+8.5*sin(t),cos(t),sin(t))
            for t in ((index+i/steps)*pi*.5 for i in range(steps+1))]


def band(batch, path, low, high, inner, outer, colour):
    batch.loft([[(x+nx*d, y, z+nz*d) for d,y in
                 [(inner,low),(outer,low),(outer,high),(inner,high)]]
                for x,z,nx,nz in path], colour)


# Separate the playable footprint from the dasher face. A recessed
# perimeter strip bridges the edge to the kick plate without enlarging
# the scored area or introducing another draw surface.
CLEARANCE = .05


def board(path, spacing=1):
    band(boards,path,-.065,-.003,-.005,CLEARANCE+.015,"b7cfd4")
    path = [(x+nx*CLEARANCE,z+nz*CLEARANCE,nx,nz) for x,z,nx,nz in path]
    band(boards,path,0,.197,0,.158,yellow)
    band(boards,path,.197,1.035,0,.158,white)
    band(boards,path,1.035,1.09,-.006,.17,blue)
    band(shields,path,1.09,2.50,.072,.089,"b3dfea")
    for x,z,nx,nz in path[:-1:spacing]:
        low=(x+nx*.194,.04,z+nz*.194)
        boards.rod(low,(low[0],2.50,low[2]),.043,steel,8)
        # Insulated clamps tie the glass to the outside of each upright.
        for y in (1.21,2.37):
            boards.rod((x+nx*.083,y,z+nz*.083),(x+nx*.176,y,z+nz*.176),.056,trim,8)
        boards.box((low[0],.047,low[2]),(.14,.088,.14),trim)


def straight(a,b,n,normal):
    return [(a[0]+(b[0]-a[0])*i/n,a[1]+(b[1]-a[1])*i/n,*normal) for i in range(n+1)]


surface = Batch()
outline = [(x,z) for i in range(4) for x,z,_,_ in corner(i)]
surface.loft([[(x,y,z) for x,z in outline] for y in [-.189,0]],"cee4ed")
surface.build("Rink ice",root,deck)
for i in range(4):
    # Keep the chord inset under 0.65 mm per quadrant segment.
    board(corner(i,64),16)
for side in [-1,1]:
    board(straight((21.5*side,15*side),(-21.5*side,15*side),22,(0,side)))
board(straight((-30,6.5),(-30,-6.5),7,(-1,0)))
for a,b,n in [(-6.5,-2.55,2),(-.95,1.75,2),(6.25,6.5,1)]:
    board(straight((30,a),(30,b),n,(1,0)))
for a,b in [(-2.55,-.95),(1.75,6.25)]:
    band(boards,straight((30,a),(30,b),1,(1,0)),-.063,-.004,-.004,CLEARANCE+.014,"b7cfd4")
for z in [-2.55,-.95,1.75,6.25]:
    boards.box((30.077+CLEARANCE,1.255,z),(.15,2.53,.066),steel)
    for y in [.31,.90]:
        boards.rod((30.172+CLEARANCE,y-.069,z),(30.172+CLEARANCE,y+.069,z),.038,trim,10)
for name,hinge,stop in [("Service gate A",1.75,4),("Service gate B",6.25,4),("Skater gate",-2.55,-.95)]:
    # Each leaf rotates outwards about the outer edge.
    sign = 1 if stop>hinge else -1
    length = abs(stop-hinge)
    leaf = pivot(name,root,(30.172+CLEARANCE,0,hinge))
    parts = Batch()
    # Allow for the leading corner swing. The two leaves meet with a
    # 22 mm expansion joint and the skater leaf clears its 66 mm jamb.
    end_gap = .048 if name == "Skater gate" else .011
    start_gap = .042
    for lo,hi,c in [(0,.197,yellow),(.197,1.035,white),(1.035,1.09,blue)]:
        parts.box((-.094,(lo+hi)*.5,sign*(length+start_gap-end_gap)*.5),(.156,hi-lo,length-start_gap-end_gap),c)
    for height in [.31,.90]:
        parts.box((.008,height,sign*(length+.035)*.5),(.045,.065,length-.085),steel)
    parts.box((.015,.715,sign*(length-.126)),(.047,.36,.064),trim)
    # Sliding latch on the apron side. Keep the blade path flush.
    tip = sign*(length-.126)
    for y in (.576,.81):
        parts.box((.052,y,tip),(.062,.065,.115),steel)
    parts.rod((.085,.572,tip),(.085,.823,tip),.021,trim,10)
    parts.rod((.078,.696,tip),(.078,.696,tip-sign*.255),.023,steel)
    parts.rod((.078,.696,tip-sign*.141),(.078,.696,tip-sign*.27),.031,yellow)
    parts.build(name+" leaf",leaf,paint)
# The flush slotted drain catches meltwater at the threshold. Paint the
# 3 m service berth on the matching paved apron built by the town.
boards.box((30.14,-.024,4),(.28,.052,4.35),steel)
for i in range(42):
    boards.box((30.14,.001,1.97+i*.099),(.213,.006,.035),trim)
for z in [2.50,5.50]:
    boards.box((34.96,-.001,z),(9.40,.009,.088),blue)
boards.box((39.64,-.002,4),(.091,.008,2.98),blue)
# Carry the center and zone lines up both long dasher faces. The 2 mm
# surface paint stays inside the existing board clearance and draw batch.
for side in (-1, 1):
    for x, colour in ((-7.5,blue),(0,red),(7.5,blue)):
        z = side*(15+CLEARANCE-.005)
        for low, high in ((0,.197),(.197,1.035)):
            boards.box((x,(low+high)*.5,z),(.30,high-low,.002),colour)
# The 5 cm goal lines meet the curved corners. Lay the paint against the
# inset faceted face rather than adding a second material or draw surface.
for sx in (-1, 1):
    for sz in (-1, 1):
        cx, cz = sx*21.5, sz*6.5
        theta = atan2(sz*sqrt(8.5**2-4.5**2),sx*4.5)
        half = .05/(2*8.5)
        path = [(cx+8.5*cos(t),cz+8.5*sin(t),cos(t),sin(t))
                for t in (theta-half,theta,theta+half)]
        for low, high in ((0,.197),(.197,1.035)):
            band(boards,path,low,high,CLEARANCE-.005,CLEARANCE-.003,red)
boards.build("Dasher boards",root,paint)
shields.build("Clear shields",root,glass)


def stripe(x,z,w,d,c,y=.001):
    lines.box((x,y-.002,z),(w,.005,d),c)


def circle(x,z,radius,colour,stroke=.05,n=60):
    path=[(cos(i*tau/n),sin(i*tau/n)) for i in range(n)]
    lines.loft([[(x+a*r,y,z+b*r) for r,y in
                 [(radius-stroke,-.007),(radius,-.007),(radius,.003),(radius-stroke,.003)]]
                for a,b in path],colour,True)


stripe(0,0,.30,30,red)
circle(0,0,4.5,blue)
lines.rod((0,-.006,0),(0,.003,0),.15,blue,24)
for side in [-1,1]:
    stripe(side*7.5,0,.30,30,blue)
    stripe(side*26,0,.05,27.34,red)
    for z in [-7,7]:
        x = side*20
        circle(x,z,4.5,red)
        for cx in [side*6,x]:
            lines.rod((cx,-.006,z),(cx,.002,z),.30,red,24)
        for end in [-1,1]:
            for direction in [-1,1]:
                stripe(x+end*.60,z+direction*.625,.05,.75,red)
                stripe(x+end*1.05,z+direction*.20,.95,.05,red)
                stripe(x+end*.86,z+direction*4.75,.05,.55,red)
    front=[(side*(26-1.10-.73*cos(t)),1.22*sin(t)) for t in
           [-pi/2+i*pi/24 for i in range(25)]]
    profile=[(side*26,-1.22),*front,(side*26,1.22)]
    lines.loft([[(x,y,z) for x,z in profile] for y in [-.008,.003]],red)
    inner=[(x+side*.05, z*.96) for x,z in profile]
    inner[0]=(side*25.96,-1.17)
    inner[-1]=(side*25.96,1.17)
    lines.loft([[(x,y,z) for x,z in inner] for y in [.0004,.0045]],"7ec8ef")
lines.build("Hockey markings",root,paint)


def goal(side):
    name="East" if side==1 else "West"
    net=pivot(name+" goal",root,(26*side,0,0))
    pivot(name+" goal storage",root,(36+side*3,0,-2.35))
    frame=Batch()
    for z in [-.915,.915]:
        frame.rod((0,.029,z),(0,1.249,z),.029,red,14)
    frame.rod((0,1.249,-.942),(0,1.249,.942),.029,red,14)
    upper,lower=[],[]
    for i in range(25):
        t=i*pi/24
        upper.append((side*.49*sin(t),1.221,.915*cos(t)))
        lower.append((side*1.12*sin(t),.029,.915*cos(t)))
    for row in [upper,lower]:
        for a,b in zip(row,row[1:]):frame.rod(a,b,.022,white)
    for i,(a,b) in enumerate(zip(upper[1:-1],lower[1:-1]),1):
        frame.rod(a,b,.021 if i==12 else .006,white,5)
        frame.rod((0,1.224,a[2]),a,.005,white,5)
    for step in range(1,10):
        row=[tuple(a+(b-a)*step/10 for a,b in zip(p,q)) for p,q in zip(lower,upper)]
        for a,b in zip(row,row[1:]):frame.rod(a,b,.0048,white,4)
    frame.build(name+" goal frame and net",net,paint)


for end in [-1,1]:
    goal(end)
pivot("Resurfacer home",root,(36,0,4))
pivot("Service entrance",root,(30+CLEARANCE,0,4))
pivot("Public entrance",root,(30+CLEARANCE,0,-1.75))
def floodlights():
    towers, optics = Batch(), Batch()
    for side in (-1, 1):
        for x in (-14, 14):
            z = side*15.59
            towers.box((x,.114,z),(.52,.26,.52),"a7b3b7")
            towers.box((x,.26,z),(.39,.036,.39),trim)
            for dx in (-.15,.15):
                for dz in (-.15,.15):
                    towers.rod((x+dx,.278,z+dz),(x+dx,.32,z+dz),.028,steel,6)
            towers.loft([[(x+r*cos(t*tau/10),h,z+r*sin(t*tau/10)) for t in range(10)]
                         for r,h in ((.126,.278),(.074,10.03))],steel)
            towers.box((x,1.3,z+side*.126),(.22,.41,.13),trim)
            towers.box((x,1.3,z+side*.195),(.19,.37,.018),blue)
            towers.box((x,10,z),(1.98,.125,.19),trim)
            pivot("Floodlight aim",root,(x,10.5,z))
            for wing in (-1,1):
                cx = x+wing*.54
                towers.rod((x,9.37,z),(cx,9.967,z),.033,steel)
                for edge in (-1,1):
                    a = cx+edge*.352
                    towers.box((a,10.298,z+side*wing*edge*.10),(.041,.49,.088),trim)
                towers.rod((cx-.39,10.5,z-side*wing*.114),(cx+.39,10.5,z+side*wing*.114),.037,steel)
                # Pan each half of a pair away from the pole centreline.
                def point(u,v,w):
                    forward = .6*v+.8*w
                    return (cx+.96*u+wing*.28*forward,10.5+.8*v-.6*w,
                            z-side*(.96*forward-wing*.28*u))
                def arc(r,d,i):
                    return point(r*cos(i*tau/16),r*sin(i*tau/16),d)
                towers.loft([[arc(r,d,i) for i in range(16)] for r,d in
                             ((.20,-.17),(.32,-.07),(.32,.08))],trim)
                towers.loft([[arc(r,d,i) for r,d in ((.32,-.015),(.337,-.015),
                             (.337,.21),(.32,.21))] for i in range(9)],steel)
                optics.rod(point(0,0,.079),point(0,0,.095),.29,"ebf7ff",16)
                for i in (0,4):
                    towers.rod(arc(.30,.1,i),arc(.30,.1,i+8),.014,trim,6)
                towers.rod(point(0,0,.094),point(0,0,.126),.047,trim,8)
    towers.build("Floodlight towers",root,paint,smooth=True)
    optics.build("Floodlight lenses",root,finish("Floodlight glass",0,.18))


floodlights()
save("hockey_rink","environment",root)
