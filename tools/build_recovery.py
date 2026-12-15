"""Build the red and yellow flatbed recovery truck from a commercial truck cab."""
from math import cos, pi, sin
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0,str(Path(__file__).resolve().parent))
from build_vehicles import (clear_scene, make_fire_engine, cube, cylinder, text_obj,
    DARK, METAL, material, pipe, profile_loft, PAINT_RED, PAINT_YELLOW, PAINT_WHITE, BLACK, GLASS_HI, RED_LAMP, export_vehicle, SOURCE_DIR)


DECK_EXTENSION = .55

def add_lashing_eye(root, x, y):
    cube("Lashing pocket floor",(x,y,1.221),(.086,.166,.008),DARK,.003,root)
    for end in (-.045,.045):
        cube("Lashing eye support",(x,y+end,1.230),(.027,.018,.012),METAL,.003,root)
    bpy.ops.mesh.primitive_torus_add(major_segments=24,minor_segments=8,
                                     major_radius=.038,minor_radius=.007,
                                     location=(x,y,1.240))
    eye=bpy.context.object
    eye.name="Lashing eye"
    for vertex in eye.data.vertices:
        vertex.co.x *= .70
        vertex.co.y *= 1.20
    for face in eye.data.polygons:
        face.use_smooth=True
    eye.data.materials.append(METAL)
    eye.parent=root


def add_tail_lamp_housing(root, side):
    x = side*.98
    cube("Rear lamp housing",(x,3.88,1.09),(.415,.107,.156),DARK,.017,root)
    cube("Rear lamp carrier",(x,3.825,1.09),(.375,.060,.177),PAINT_RED,.011,root)
    cube("Tail lamp",(x-side*.059,3.931,1.09),(.200,.030,.100),RED_LAMP,.010,root)
    cube("Rear indicator lens",(x+side*.110,3.931,1.09),(.112,.030,.100),
         PAINT_YELLOW,.010,root)
    for offset in (-.187,.187):
        screw = cylinder("Rear lamp housing screw",(x+offset,3.938,1.09),
                         .009,.010,METAL,False,12,root)
        screw.rotation_euler.x = pi/2


clear_scene()
root=make_fire_engine()
root.name="Sjöstad roadside recovery"
bpy.context.view_layer.update()
for part in list(root.children):
    if part.type!="MESH": continue
    # The donor fire cab keeps its mounting tray, but no blue optics.
    if part.name.startswith(("Blue beacon lens", "Blue optic bezel", "LED reflector",
                             "Grouped Blue optic bezel", "Grouped LED reflector",
                             "LED emitter", "Forward scene lamp", "Flash")):
        bpy.data.objects.remove(part, do_unlink=True)
        continue
    center=part.matrix_world @ (sum((Vector(c) for c in part.bound_box),Vector())/8)
    if center.y<-.71 and not any(word in part.name.lower() for word in ("letter","identity","flash","light bar","scene light","crest","badge")):
        continue
    if center.z<.85 and .6<center.y<1.7:
        part.location.y+=.82
        continue
    wheel_parts = ("All terrain tire", "Alloy wheel", "Rear axle alloy", "Brake disc",
                   "Wheel bolt", "Tire valve", "Center cap", "Centre cap")
    if 1.7 < center.y < 2.45 and part.name.startswith(wheel_parts):
        part.location.y += .82
        continue
    bpy.data.objects.remove(part,do_unlink=True)
def box(name,xyz,size,finish,r=.025):
    return cube(name,xyz,size,finish,r,root)
# Drop the frame behind the rear axle to leave clearance under the tilted deck.
profile_loft("Chassis", [
    [(-.82, y, bottom), (.82, y, bottom), (.82, y, top), (-.82, y, top)]
    for y, bottom, top in (
        (-3.15, .55, .89), (2.65, .55, .89), (4.34, .27, .39)
    )
], DARK, root, unwrap=True)
box("Flatbed",(0,1.59 + DECK_EXTENSION/2,1.14),(2.49,4.57 + DECK_EXTENSION,.16),PAINT_RED,.06)
box("Deck grip",(0,1.548 + DECK_EXTENSION/2,1.226),(2.35,4.354 + DECK_EXTENSION,.024),DARK,.004)
# Raised chevrons mark the two tire tracks without increasing the loading edge.
grip_finish = material("Textured deck traction steel", (.12,.141,.147), .35,.63)
vertices, faces = [], []
for side in (-1,1):
    for row in range(35):
        y = -.29 + row*.126
        for column in range(5):
            x = side*.77 + (column-2)*.084
            start = len(vertices)
            for z, width, length in ((1.237,.026,.044),(1.247,.019,.035)):
                vertices.extend((x+dx*width,y+dy*length+side*dx*.013,z)
                                for dx,dy in ((-1,0),(0,-1),(1,0),(0,1)))
            faces.append(tuple(start+index for index in (4,5,6,7)))
            for edge in range(4):
                following = (edge+1)%4
                faces.append((start+edge,start+following,start+following+4,start+edge+4))
grip_mesh = bpy.data.meshes.new("Raised deck chevrons")
grip_mesh.from_pydata(vertices,[],faces)
grip_uv = grip_mesh.uv_layers.new(name="UVMap")
for face in grip_mesh.polygons:
    for loop, uv in zip(face.loop_indices, ((.05,.05),(.95,.05),(.95,.95),(.05,.95))):
        grip_uv.uv[loop].vector = uv
grip_mesh.materials.append(grip_finish)
grip = bpy.data.objects.new("Deck traction tracks",grip_mesh)
bpy.context.collection.objects.link(grip)
grip.parent = root
# The scuff plate caps the deck at the loading end.
profile_loft("Flatbed loading lip", [
    [(x,y+DECK_EXTENSION,z) for y,z in ((3.73,1.199), (3.73,1.241), (3.786,1.241),
                        (3.941,1.177), (3.934,1.143), (3.882,1.144))]
    for x in (-1.175,1.175)
], METAL, root, unwrap=True)
for index in range(-5,6):
    cylinder("Loading lip fastener", (index*.201,3.756 + DECK_EXTENSION,1.242), .009,.005,
             DARK,False,16,root)
for side in [-1,1]:
    box("Locker",(side*1.01,.15,.76),(.38,1.52,.66),PAINT_RED)
    box("Yellow livery",(side*1.208,.15,.83),(.03,1.5,.30),PAINT_YELLOW)
    box("Cab stripe",(side*1.109,-1.76,1.52),(.032,1.91,.20),PAINT_YELLOW)
    # Recessed locker door hardware sits on the outer face below the deck.
    x = side * 1.211
    box("Locker door seal", (x,.15,.78), (.028,1.39,.49), DARK,.021)
    box("Locker door panel", (side*1.228,.15,.78), (.026,1.35,.45), PAINT_RED,.019)
    box("Locker door stripe", (side*1.244,.15,.83), (.008,1.336,.238), PAINT_YELLOW,.004)
    for hinge_y in (-.37,.67):
        box("Locker hinge leaf", (side*1.247,hinge_y,.562), (.020,.108,.069), METAL,.009)
        cylinder("Locker hinge pin", (side*1.262,hinge_y,.552), .016,.123,
                 DARK,False,20,root).rotation_euler.x = pi/2
    box("Locker latch surround", (side*1.251,.15,.876), (.016,.173,.088), DARK,.012)
    box("Locker paddle handle", (side*1.262,.15,.877), (.013,.121,.049), METAL,.008)
    cylinder("Locker lock cylinder", (side*1.272,.187,.875), .012,.012,
             DARK,True,16,root)
    box("Flatbed lower side rail", (side*1.04,1.68 + DECK_EXTENSION/2,1.043), (.133,4.22 + DECK_EXTENSION,.154), DARK,.016)
    box("Headboard upright",(side*1.11,-.62,1.71),(.13,.17,1.06),PAINT_RED)
    # Two continuous lips and the steel webs form open pockets around the eyes.
    for x in (1.151,1.243):
        box("Flatbed edge lip",(side*x,1.59 + DECK_EXTENSION/2,1.237),(.022,4.34 + DECK_EXTENSION,.036),METAL,.006)
    pocket_centers = [-.35 + index*.54 for index in range(9)]
    start = -.58
    for y in pocket_centers:
        end = y - .088
        box("Flatbed edge web",(side*1.197,(start+end)/2,1.237),
            (.086,end-start,.036),METAL,.006)
        add_lashing_eye(root,side*1.197,y)
        start = y + .088
    box("Flatbed edge web",(side*1.197,(start+3.76+DECK_EXTENSION)/2,1.237),
        (.086,3.76+DECK_EXTENSION-start,.036),METAL,.006)
    add_tail_lamp_housing(root,side)
    box("Amber marker",(side*.69,-1.63,2.73),(.41,.22,.15),PAINT_YELLOW,.055)
box("Headboard crossbeam",(0,-.62,2.18),(2.34,.16,.18),PAINT_RED)
cable_finish = material("Galvanized winch rope", (.25,.277,.284), .43,.65)
cylinder("Winch drum core",(0,-.46,1.49),.171,.664,DARK,True,48,root)
# Model the wound rope as one continuous helix.
turns = 24
winding = []
for step in range(turns * 32 + 1):
    progress = step / (turns * 32)
    angle = -.77 + 2*pi*turns*progress
    winding.append((-.30+.60*progress,-.46+.180*cos(angle),1.49+.180*sin(angle)))
pipe("Wound winch rope", winding, .011, cable_finish, root)
pipe("Winch rope to fairlead", [winding[-1],(.222,-.255,1.377),(.102,-.185,1.382)],
     .011,cable_finish,root)
for side in (-1,1):
    cylinder("Winch drum flange",(side*.327,-.46,1.49),.222,.028,METAL,True,48,root)
    cylinder("Winch drum hub",(side*.35,-.46,1.49),.103,.032,DARK,True,32,root)
    x = side*.393
    box("Winch pedestal foot",(x,-.46,1.262),(.236,.34,.054),PAINT_RED)
    box("Winch bearing pedestal",(x,-.46,1.393),(.094,.26,.24),PAINT_RED)
    cylinder("Winch bearing cap",(side*.449,-.46,1.49),.093,.043,METAL,True,24,root)
    cylinder("Winch axle end",(side*.477,-.46,1.49),.044,.024,DARK,True,16,root)
    for y in (-.575,-.345):
        cylinder("Winch foot bolt",(side*.465,y,1.299),.019,.019,METAL,False,6,root)
box("Cable guide saddle",(0,-.205,1.289),(.346,.15,.095),PAINT_RED)
for z in (1.333,1.435):
    cylinder("Horizontal fairlead roller",(0,-.185,z),.029,.232,METAL,True,32,root)
    cylinder("Horizontal fairlead axle",(0,-.185,z),.012,.302,DARK,True,16,root)
for x in (-.138,.138):
    box("Fairlead cheek",(x,-.211,1.384),(.041,.074,.160),DARK,.009)
    cylinder("Vertical fairlead roller",(x,-.151,1.384),.023,.126,METAL,False,24,root)
    for z in (1.31,1.458):
        cylinder("Fairlead roller pin",(x,-.151,z),.012,.025,DARK,False,16,root)
# Keep the hook clipped into its keeper beside the roller fairlead.
box("Winch hook keeper base", (0,.175,1.251), (.201,.137,.025), PAINT_RED,.010)
pipe("Winch hook keeper loop", [(-.065,.208,1.259),(-.065,.208,1.306),
                               (.065,.208,1.306),(.065,.208,1.259)], .012,METAL,root)
pipe("Short stowed winch cable", [(.102,-.185,1.382),(.061,-.074,1.366),(0,.037,1.330)],
     .011,cable_finish,root)
swage = cylinder("Winch cable swage", (0,.027,1.333), .017,.048,METAL,False,20,root)
swage.rotation_euler.x = pi/2
pipe("Stowed recovery hook", [(0,.133+.067*cos(angle),1.319+.047*sin(angle))
                             for angle in (pi*(.88 + step*1.62/24) for step in range(25))],
     .014, PAINT_YELLOW, root)
pipe("Recovery hook safety latch", [(0,.111,1.365),(0,.074,1.331)], .006,METAL,root)
# Use a distinct fictional registration on both ends of the truck.
for part in list(root.children):
    if part.name.startswith("Fleet registration") and part.location.y < 0:
        bpy.data.objects.remove(part, do_unlink=True)
box("Front registration mount", (0,-3.525,.706), (.508,.066,.133), BLACK,.012)
box("Front registration plate", (0,-3.563,.706), (.478,.014,.106), PAINT_WHITE,.007)
plate_blue = material("Recovery plate blue", (.015,.07,.43), .12,.35)
box("Front registration country band", (-.212,-3.572,.706), (.037,.005,.096), plate_blue,.003)
box("Rear registration mount", (0,3.818,.937), (.511,.065,.138), BLACK,.013)
box("Registration plate", (0,3.857,.937), (.478,.014,.106), PAINT_WHITE,.007)
box("Rear registration country band", (.212,3.866,.937), (.037,.005,.096),
    plate_blue,.003)
for y,z,heading,start_x in ((-3.574,.676,0,-.159),(3.868,.907,pi,.166)):
    letters = text_obj("Recovery registration", "BGR 514", (start_x,y,z),
                       .077, BLACK,root=root,compact=True)
    letters.rotation_euler = (pi/2,0,heading)
for x in (-.147,.147):
    box("Rear plate lamp housing", (x,3.855,1.013), (.079,.053,.032), DARK,.008)
    box("Rear plate lamp diffuser", (x,3.881,1.004), (.056,.017,.013), GLASS_HI,.004)
box("Wheel lift",(0,3.68,.58),(.32,1.05,.18),DARK)
box("Wheel lift crossbar",(0,4.08,.51),(1.71,.17,.15),METAL)
for side in [-1, 1]:
    # Folded tyre cradle and its pinned hinge at either end of the rear yoke.
    box("Cradle pivot bracket", (side*.72,4.06,.53), (.21,.27,.22), DARK)
    cylinder("Cradle hinge pin", (side*.72,4.09,.53), .075,.25,METAL,True,24,root)
    box("Wheel cradle arm", (side*.72,4.30,.48), (.12,.52,.10), DARK)
    box("Tyre retaining toe", (side*.57,4.52,.50), (.40,.10,.13), METAL)
    for j in range(4):
        box("Locker reflector", (side*1.246,-.40+j*.34,.66), (.012,.18,.065), PAINT_YELLOW,.008)
# Rear lamps, plate and fixed towing hardware travel with the tail of the frame.
rear_hardware = ("Rear lamp", "Tail lamp", "Rear indicator", "Rear registration",
                 "Registration plate", "Recovery registration", "Rear plate",
                 "Wheel lift", "Cradle", "Wheel cradle", "Tyre retaining")
for part in root.children:
    if part.location.y > 3.6 and part.name.startswith(rear_hardware):
        part.location.y += DECK_EXTENSION
# Two ribbed amber rotators on the feet of the donor cab's tray.
amber = material("Recovery amber polycarbonate", (1.0, .275, .014), .03, .22)
for x in (-.56, .56):
    for name, z, radius, depth, finish in [
            ("Rotator rubber seal", 3.319, .111, .024, BLACK),
            ("Rotator collar", 3.348, .100, .034, DARK),
            ("Amber lens barrel", 3.416, .086, .102, amber),
            ("Amber lens crown", 3.476, .079, .018, amber)]:
        cylinder(name, (x, -2.73, z), radius, depth, finish, axis_x=False, vertices=24, root=root)
    for z in (3.381, 3.410, 3.439):
        cylinder("Lens prism band", (x, -2.73, z), .088, .009, amber,
                 axis_x=False, vertices=24, root=root)
export_vehicle(root,"bargare.glb")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"Bargare.blend"))
