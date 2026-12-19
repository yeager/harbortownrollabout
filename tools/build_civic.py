"""Build the neighbourhood police station and hospital exteriors."""
import math
import sys
from pathlib import Path
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import (box, cylinder, window, text, mat, clear, export, SOURCE, OUT,
                               WHITE, GLASS, METAL, BRICK, TEAL, MORTAR, TILE)

def police_rainwater_goods(root, part, frame):
    from build_vehicles import profile_loft

    path = [(4.58,9.12),(4.58,8.98),(4.59,8.94),(4.63,8.88),
            (4.65,8.83),(4.65,8.77),(4.65,.42),(4.66,.35),
            (4.70,.30),(4.77,.265),(4.87,.244)]
    angles = [math.tau*i/24 for i in range(24)]
    for x in (-6.14,6.14):
        centres = [Vector((x,y,z)) for y,z in path]
        rings = []
        for i, centre in enumerate(centres):
            tangent = (centres[min(i+1,len(centres)-1)] - centres[max(i-1,0)]).normalized()
            cross = Vector((0,-tangent.z,tangent.y))
            rings.append([centre + .053 * (Vector((math.cos(angle),0,0)) +
                                           cross*math.sin(angle)) for angle in angles])
        tube = profile_loft("Rear downpipe with outlet elbow",rings,METAL,root,close_ends=False)
        wall = tube.modifiers.new("Downpipe metal and open rims","SOLIDIFY")
        wall.thickness = .004
        bpy.ops.object.select_all(action="DESELECT")
        tube.select_set(True)
        bpy.context.view_layer.objects.active = tube
        bpy.ops.object.modifier_apply(modifier=wall.name)
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.018)
        bpy.ops.object.mode_set(mode="OBJECT")
        for z in (1.32,3.96,6.74,8.55):
            part("Rainwater wall anchor",(x,4.545,z),(.125,.108,.043),frame,.008)
            cylinder("Rainwater pipe clamp",(x,4.65,z),.061,.038,frame,
                     root,vertices=24,bevel_width=.004)

def police_glass_markers(root, frame):
    import bmesh
    from mathutils import Matrix

    # Two bands of 50 mm roundels. The threshold is at 0.10 m and the
    # exterior glass face at -4.6905 m. Keep clear of the pulls and frames.
    data = bpy.data.meshes.new("Reception glass contrast dots")
    data.materials.append(WHITE)
    data.materials.append(frame)
    dots = bmesh.new()
    dots.loops.layers.uv.new("UVMap")
    for center, count in [(-1.11, 3), (-.46, 8), (.46, 8), (1.11, 3)]:
        for i in range(count):
            x = center + (i - (count - 1) / 2) * .10
            for z in (.94, 1.60):
                disc = bmesh.ops.create_cone(
                    dots, cap_ends=True, cap_tris=True, segments=10,
                    radius1=.025, radius2=.025, depth=.004, calc_uvs=True,
                    matrix=Matrix.Translation((x, -4.691, z)) @ Matrix.Rotation(math.pi/2, 4, 'X'))
                for vertex in disc['verts']:
                    for face in vertex.link_faces:
                        face.material_index = i % 2
    dots.to_mesh(data)
    dots.free()
    markers = bpy.data.objects.new(data.name, data)
    bpy.context.collection.objects.link(markers)
    markers.parent = root


def police_reception(part, facade, plinth, frame):
    cutter = box("Reception opening tool", (0, -4.19, 1.27),
                 (2.66, 1.50, 2.45), None, 0)
    for wall in (facade, plinth):
        opening = wall.modifiers.new("Reception vestibule opening", "BOOLEAN")
        opening.operation = "DIFFERENCE"
        opening.object = cutter
        bpy.context.view_layer.objects.active = wall
        bpy.ops.object.modifier_apply(modifier=opening.name)
    bpy.data.objects.remove(cutter, do_unlink=True)

    glass = mat("Police vestibule clear glazing", (.48,.64,.69), .02, .17)
    shader = next(node for node in glass.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Alpha"].default_value = .17
    glass.surface_render_method = "BLENDED"
    oak = mat("Reception oak joinery", (.48,.29,.15), .02,.49)
    plaster = mat("Warm interior plaster", (.62,.56,.45), 0,.72)
    part("Vestibule stone threshold", (0,-4.49,.056), (2.62,.58,.087), MORTAR,.009)
    part("Vestibule floor", (0,-3.85,.075), (2.64,.72,.050), MORTAR,.006)
    part("Vestibule back wall lining", (0,-3.46,1.27), (2.63,.036,2.38), plaster,.006)
    part("Reception desk base", (.37,-3.65,.53), (1.55,.27,.87), oak,.018)
    part("Reception desk top", (.37,-3.662,.983), (1.61,.305,.052), MORTAR,.009)
    part("Reception privacy panel", (.37,-3.49,1.49), (1.56,.027,.79), GLASS,.009)
    for x in (-1.30, -.92, 0, .92, 1.30):
        part("Vestibule vertical frame", (x,-4.681,1.28), (.060,.107,2.40), frame,.006)
    for z in (.12, 2.10, 2.46):
        part("Vestibule horizontal frame", (0,-4.687,z), (2.56,.106,.064), frame,.006)
    for side in (-1, 1):
        part("Reception door glazing", (side*.46,-4.680,1.111),
             (.844,.021,1.937), glass,0)
        part("Reception sidelight", (side*1.11,-4.680,1.111),
             (.322,.021,1.937), glass,0)
        part("Reception transom glazing", (side*.658,-4.680,2.279),
             (1.254,.021,.294), glass,0)


def create(hospital):
    clear()
    name = "Sjöstads sjukhus" if hospital else "Polisstation"
    root = bpy.data.objects.new(name,None)
    bpy.context.collection.objects.link(root)
    width = 20 if hospital else 13
    floors = 4 if hospital else 3
    depth = 9
    accent = TEAL if hospital else mat("Police blue",(.024,.095,.23))
    def part(label, loc, dims, finish, bevel=.03):
        radius = bevel if hospital else min(bevel,.36*min(dims))
        return box(label,loc,dims,finish,radius,root)
    frame = mat("Police graphite window trim",(.061,.083,.101),.37,.38) if not hospital else None
    facade_finish = WHITE if hospital else mat("Police clay masonry",(.42,.18,.12))
    brick_header = mat("Police brick relief",(.32,.107,.068),.01,.79) if not hospital else None

    def police_window(axis, outward, along, z, span=1.92):
        def trim(label, outside, height, thickness, window_width, window_height, finish, bevel):
            position = (outward*outside,along,height) if axis == "side" else (along,outward*outside,height)
            dimensions = (thickness,window_width,window_height) if axis == "side" else (window_width,thickness,window_height)
            part(label,position,dimensions,finish,bevel)

        wall = width/2 if axis == "side" else depth/2
        trim("Window dark reveal",wall+.014,z,.067,span+.16,1.66,frame,.012)
        glazing = "Side glazing" if axis == "side" else ("Front glazing" if outward < 0 else "Rear glazing")
        trim(glazing,wall+.067,z,.061,span,1.50,GLASS,.012)
        trim("Window mullion",wall+.101,z,.039,.043,1.51,frame,.006)
        trim("Window granite sill",wall+.086,z-.801,.23,span+.25,.098,MORTAR,.015)
        trim("Raised brick window header",wall+.047,z+.895,.16,span+.28,.134,brick_header,.014)

    height=3*floors
    base_top = 0 if hospital else .44
    facade = part("Facade",(0,0,(height+base_top)/2),(width,depth,height-base_top),facade_finish)
    plinth = part("Granite plinth",(0,0,.22),(width+.12,depth+.12,.44),MORTAR)
    for level in range(floors):
        z=1.4+3*level
        for bay in range(-3 if hospital else -2,4 if hospital else 3):
            if level==0 and bay==0: continue
            if hospital:
                window(root,bay*2.6,-4.54,z,1.92,1.55)
            else:
                police_window("front",-1,bay*2.6,z)
        if not hospital and level > 0:
            for x in (-5.2,-2.6,0,2.6,5.2):
                police_window("rear",1,x,z)
        for side in (-1,1):
            for y in (-2.8,-.1,2.6):
                if hospital:
                    part("Side glazing",(side*(width/2+.04),y,z),(.08,1.93,1.56),GLASS)
                    part("Window surround",(side*(width/2+.08),y,z-.82),(.15,2.06,.09),METAL)
                else:
                    police_window("side",side,y,z)
        part("Shadow line",(0,0,z+1.35),(width+.16,depth+.12,.13),MORTAR)
    if hospital:
        part("Reception glazing",(0,-4.59,1.22),(2.55,.17,2.44),GLASS)
        for x in [-1.24,0,1.24]:
            part("Door frame",(x,-4.71,1.22),(.065,.06,2.44),METAL)
    else:
        police_reception(part, facade, plinth, frame)
        police_glass_markers(root, frame)
    part("Entrance canopy",(0,-5.52,2.77),(5.8,2.25,.23),accent)
    for x in [-2.69,2.69]:
        part("Portico column",(x,-6.48,1.35),(.12,.12,2.70),METAL)
    part("Sign band",(0,-4.59,height-.35),(width,.20,.82),accent)
    sign = text("Station name","SJÖSTADS SJUKHUS" if hospital else "POLIS",(-3.45 if hospital else -1,-4.707,height-.55),.62,WHITE,root)
    if hospital:
        text("Emergency entrance","AKUT",(-.58,-6.67,2.67),.31,WHITE,root)
        for x in [-5.5,4.9]:
            part("Air handling plant",(x,.8,height+.57),(3,2.8,1.12),TILE,.12)
    else:
        bpy.context.view_layer.objects.active = sign
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.uv.smart_project(island_margin=.02)
        bpy.ops.object.mode_set(mode="OBJECT")
        for x in (-6.4,6.4):
            part("Raised facade corner pier",(x,-4.57,3.83),(.19,.19,7.23),brick_header,.017)
        police_rainwater_goods(root, part, frame)
        for x in (-2.7, 2.7):
            for rail in (-.48, .48):
                part("Ventilation support rail",(x+rail,1.15,9.29),(.14,1.62,.12),METAL)
            part("Roof ventilation casing",(x,1.15,9.72),(1.72,1.41,.76),WHITE,.044)
            part("Roof ventilation intake",(x,1.869,9.72),(1.29,.032,.47),TILE,.015)
            for slat in range(6):
                grille = part("Roof ventilation louvre",(x,1.892,9.535+slat*.074),(1.23,.060,.032),METAL,.005)
                grille.rotation_euler.x = -.35
            part("Roof ventilation service panel",(x,.432,9.72),(1.20,.029,.55),METAL,.012)
            part("Roof ventilation service handle",(x+.42,.400,9.72),(.035,.052,.11),TILE,.008)
    part("Parapet",(0,0,height+.12),(width+.30,depth+.28,.22),TILE)
    filename="sjukhus" if hospital else "polisstation"
    export(root,str(Path(OUT)/(filename+".glb")))
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/(filename+".blend")))
create(False)
if "--police-only" not in sys.argv:
    create(True)
