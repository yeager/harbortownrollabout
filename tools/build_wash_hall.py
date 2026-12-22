"""Generate the glazed vehicle wash, entrance portals and three powered brushes."""
import sys
from pathlib import Path
from math import sin, cos, tau
import bpy
sys.path.insert(0,str(Path(__file__).parent))
from specialist_parts import Batch, bob_parts, pivot, finish, attach, save

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = bob_parts("wash_hall")
root = pivot("Wash hall")
steel = finish("Powder coat",.17,.36)
cloth = finish("Microfibre",.02,.68)
shell,glass = Batch(),Batch()
blue,sky,navy = "2365bf","29b6d5","18365f"
white,slate,black = "eff5f5","8997a4","19283a"

def place(batch,key,z,colour):
    verts,faces = parts[key]
    batch.add([(x,y,Z+z) for x,y,Z in verts],faces,colour)

def drum(name,length,at,across=False):
    brush = Batch()
    for j in range(length):
        tone = [blue,blue,sky,white,white,sky][j%6]
        verts,faces = parts["Brush"]
        ring = []
        for x,y,z in verts:
            # Stagger the fabric tips between rows to expose the rotating profile.
            radius = (x*x+z*z)**.5
            factor = 1.0 if radius<.29 else 1+.08*sin(j*2.7+x*17+z*13)
            h = y+(j-(length-1)*.5)*.268
            ring.append((h,x*factor,z*factor) if across else (x*factor,h,z*factor))
        brush.add(ring,faces,tone)
    if across:
        brush.rod((-3.32,0,0),(3.32,0,0),.122,slate,14)
    else:
        brush.rod((0,-1.62,0),(0,3.83,0),.122,slate,14)
    joint = pivot(name,root,at)
    brush.build(name+" textile",joint,cloth,smooth=True)
    return joint

for side in (-1,1):
    place(shell,"Portal",side*6.67,"cad4db")
    shell.box((0,6.31,side*6.97),(5.82,.947,.144),blue,.049)
    shell.box((0,5.807,side*6.962),(5.836,.046,.128),sky)
    # Droplet and two reflected highlights on both entrance boards.
    for x in (-2.43,2.43):
        shell.loft([[(x+dx,y,side*z) for dx,y in [(-.185,6.218),(-.157,6.345),(0,6.624),
                    (.157,6.345),(.185,6.218),(.129,6.112),(0,6.068),(-.129,6.112)]]
                    for z in (7.026,7.064)],white)
        shell.rod((x-.073,6.215,side*7.055),(x-.073,6.215,side*7.071),.046,sky,10)
    for x in (-3.58,3.58):
        shell.box((x,.346,side*6.957),(1.024,.671,.095),slate,.028)
        shell.box((x,4.021,side*6.963),(.945,1.687,.062),"a9baca",.028)
        for y in (1.22,3.28,5.42):
            shell.box((x,y,side*6.951),(1.084,.023,.034),black)
        shell.box((x,2.46,side*6.978),(.369,1.016,.134),black,.04)
        for j,c in enumerate(["338872","a67b27","8a384f"]):
            shell.rod((x,2.158+j*.29,side*7.018),(x,2.158+j*.29,side*7.072),.115,c,14)
    # Ribbed side walls, window stools and individual insulated panes.
    for y,h in ((.476,.952),(5.698,2.398)):
        shell.box((side*3.93,y,0),(.342,h,12.86),slate)
    for j in range(9):
        z=(j-4)*1.58
        shell.box((side*3.955,2.729,z),(.381,3.61,.111),black)
        shell.box((side*4.101,5.684,z),(.024,2.387,.026),black)
    shell.box((side*3.96,4.488,0),(.412,.159,12.79),black)
    shell.box((side*3.96,.965,0),(.417,.126,12.768),black)
    glass.box((side*3.959,2.71,0),(.022,3.535,12.738),"87bbd2")
    shell.box((side*2.447,.029,0),(.122,.04,12.86),slate)
    shell.box((side*1.759,.016,0),(.105,.012,13.43),"ffd344")
    for z in (-4.65,-2.14,2.77,4.89):
        shell.box((side*3.726,4.777,z),(.215,.12,1.81),white)
    shell.box((side*3.512,1.8,1.82),(.36,3.60,.31),navy)
    shell.box((side*3.493,3.838,1.82),(.391,4.57,.196),"b7cde0")
    shell.box((side*3.42,.242,-1.51),(.595,.47,.71),black,.073)
    shell.box((side*3.411,2.763,-1.177),(.225,3.85,.039),sky)
    shell.box((side*2.68,5.793,-1.51),(1.05,.334,.321),black)
shell.box((0,.009,0),(7.986,.008,13.835),"697a88")
for z in (-5.85,5.85):
    shell.box((0,.015,z),(3.34,.008,.28),black)
    for i in range(-14,15):
        shell.box((i*.114,.021,z),(.031,.01,.256),"8794a2")
shell.box((0,6.668,0),(8.163,.608,12.814),white)
shell.box((0,6.948,0),(8.39,.132,14.035),black,.066)
shell.box((0,6.168,1.82),(7.13,.436,.315),blue,.06)
place(shell,"Gantry",-1.51,blue)
shell.box((0,5.98,-1.175),(4.81,.351,.104),black,.051)
for j in range(17):
    shell.box(((j-8)*.262,5.976,-1.116),(.174,.132,.022),"f7c74d")
shell.build("Hall and guide rails",root,steel)
glass.build("Insulated windows",root,finish("Glass",.14,.176,.32))
left = drum("West roller",12,(-2.684,1.96,-1.51))
right = pivot("East roller",root,(2.684,1.96,-1.51))
attach(bpy.data.objects.new("East roller textile",left.children[0].data),right,(0,0,0))
drum("Crown roller",14,(0,5.223,1.82),True)
save("wash_hall","environment",root)
