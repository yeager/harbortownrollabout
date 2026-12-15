"""Pressed panels for the long-nose Peterbild; coordinates in metres, Blender Z-up."""
import math
import bmesh
import bpy
import build_vehicles as v


def shell(name, vertices, faces, finish, parent):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    if bm.calc_volume(signed=True) < 0:
        bmesh.ops.reverse_faces(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    mesh.materials.append(finish)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    for face in mesh.polygons:
        face.use_smooth = True
    return obj


def hood(model):
    # Broad central crown, rolled shoulders and near-vertical removable sides.
    # A gentle rear rise leads into the cowl, rather than a beveled cuboid.
    sections = []
    for i in range(25):
        t = i/24
        y = -3.395 + 2.25*t
        width = .566 + .045*math.sin(math.pi*t*.5)
        top = 2.224 + .075*t - .016*math.sin(math.pi*t)
        bottom = 1.30 + .015*t
        half = [(0,top+.018),(.30*width,top+.014),(.63*width,top),
                (.83*width,top-.026),(.95*width,top-.081),
                (width,top-.153),(width,bottom+.080),(.98*width,bottom+.018),
                (.88*width,bottom)]
        section = [(x,y,z) for x,z in half]
        section += [(-x,y,z) for x,z in reversed(half[1:])]
        sections.append(section)
    return v.profile_loft('Long hood', sections, model.paint, model.root, unwrap=True)


def fender(model, side):
    # Closed crowned brow, including the short tails below wheel-centre height.
    # The hood apron uses only the monotonic upper half of the wheel arc.
    rows=49
    cross=[(.625,.622),(.68,.648),(.83,.666),(1.05,.668),
           (1.20,.650),(1.252,.615),(1.252,.571),(1.210,.560),
           (1.160,.591),(.83,.608),(.68,.598),(.625,.580)]
    vertices=[]
    for row in range(rows):
        angle=math.radians(-18+215*row/(rows-1))
        vertices.extend((side*x,-2.54+radius*math.cos(angle),
                         .502+radius*math.sin(angle)) for x,radius in cross)
    count=len(cross);faces=[]
    for row in range(rows-1):
        for col in range(count):
            a=row*count+col;b=row*count+(col+1)%count
            faces.append((a,b,b+count,a+count))
    faces += [tuple(reversed(range(count))),tuple(range((rows-1)*count,rows*count))]
    brow=shell('Front fender',vertices,faces,model.paint,model.root)
    vertices=[];rows=37
    for row in range(rows):
        angle=math.pi*row/(rows-1)
        y=-2.54+.622*math.cos(angle)
        vertices.extend([(side*.575,y,1.315),
                         (side*.625,y,.502+.622*math.sin(angle)),
                         (side*.625,-2.54+.580*math.cos(angle),.502+.580*math.sin(angle)),
                         (side*.575,y,1.285)])
    faces=[]
    for row in range(rows-1):
        for col in range(4):
            a=row*4+col;b=row*4+(col+1)%4
            faces.append((a,b,b+4,a+4))
    faces += [(3,2,1,0),tuple(range((rows-1)*4,rows*4))]
    apron=shell('Peterbild inner fender apron',vertices,faces,model.paint,model.root)
    from peterbild_doors import clean_panel
    from build_camping_models import unwrap_body
    # Separate closed mating panels follow the reference assembly. A Boolean
    # union of the two arc tessellations leaves thin non-manifold fragments.
    for panel in (brow,apron):
        clean_panel(panel);unwrap_body(panel)
        panel.data.set_sharp_from_angle(angle=math.radians(45))
    return brow


def cab_roof(model):
    # The roof is lower at the rain gutters and rises to a shallow central crown.
    sections=[]
    for i in range(13):
        t=i/12;y=-1.145+1.285*t
        end_roll=.035*math.cos(math.pi*t)**8
        section=[]
        for j in range(25):
            a=math.pi*j/24
            x=-1.055*math.cos(a)
            z=3.140+.145*math.sin(a)**.75-end_roll
            section.append((x,y,z))
        section += [(1.055,y,3.085),(-1.055,y,3.085)]
        sections.append(section)
    return v.profile_loft('Cab crowned roof',sections,model.paint,model.root,unwrap=True)


def lower_sills(model):
    for side in (-1,1):
        sections=[]
        for i in range(13):
            t=i/12;y=-1.115+1.30*t
            inset=.045*(math.cos(math.pi*t)**8)
            sections.append([(side*x,y,z) for x,z in
                [(1.018-inset,1.56),(1.075-inset,1.50),(1.090-inset,1.385),
                 (1.057-inset,1.319),(.945-inset,1.305),(.945-inset,1.56)]])
        v.profile_loft('Cab rolled lower sill',sections,model.paint,model.root,unwrap=True)


def sleeper(model):
    sections=[]
    stations=[(-.09,1.055,3.285),(.02,1.085,3.33),(.16,1.135,3.42),
              (.28,1.16,3.46),(1.72,1.16,3.46),(1.83,1.14,3.43),(1.91,1.08,3.36)]
    for y,width,top in stations:
        bottom=1.34
        half=[(0,top),(.60*width,top-.009),(.86*width,top-.039),
              (.97*width,top-.116),(width,top-.235),(width,bottom+.14),
              (.97*width,bottom+.044),(.86*width,bottom)]
        section=[(x,y,z) for x,z in half]
        section += [(-x,y,z) for x,z in reversed(half[1:])]
        sections.append(section)
    return v.profile_loft('Raised sleeper',sections,model.paint,model.root,unwrap=True)
