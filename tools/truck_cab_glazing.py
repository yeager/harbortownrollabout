"""Shaped upper day-cab panels and fitted glazing, Blender coordinates in metres."""
import math
import bmesh
import bpy
from build_camping_models import unwrap_body


def contour(lo, hi, bottom, top, radius, steps=6):
    points=[]
    for cx,cz,start in ((hi-radius,top-radius,0),(lo+radius,top-radius,90),
                        (lo+radius,bottom+radius,180),(hi-radius,bottom+radius,270)):
        for i in range(steps+1):
            a=math.radians(start+90*i/steps)
            points.append((cx+radius*math.cos(a),cz+radius*math.sin(a)))
    return points


def make(name, vertices, faces, finish, root):
    data=bpy.data.meshes.new(name);data.from_pydata(vertices,[],faces)
    bm=bmesh.new();bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bm.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
    bm.to_mesh(data);bm.free();data.update()
    obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj)
    obj.parent=root;data.materials.append(finish)
    # Flat frame faces avoid unwanted gradients across the broad pillars.
    unwrap_body(obj)
    return obj


def frame(name, outside, opening, mapping, front, back, finish, root):
    rings=[[mapping(u,z,d) for u,z in points] for points,d in
           ((outside,front),(opening,front),(opening,back),(outside,back))]
    n=len(outside);vertices=sum(rings,[]);faces=[]
    for row in range(4):
        for i in range(n):
            j=(i+1)%n;k=(row+1)%4
            faces.append((row*n+i,row*n+j,k*n+j,k*n+i))
    return make(name,vertices,faces,finish,root)


def glazing(name, edge, mapping, depth, finish, root):
    # Concentric triangulated patches follow the bowed front surface; no curved n-gon.
    n=len(edge);rows=6;cu=sum(u for u,z in edge)/n;cz=sum(z for u,z in edge)/n
    vertices=[];faces=[]
    for d in (depth,depth+.018):
        base=len(vertices);vertices.append(mapping(cu,cz,d))
        for row in range(1,rows+1):
            t=row/rows
            vertices.extend(mapping(cu+(u-cu)*t,cz+(z-cz)*t,d) for u,z in edge)
        for i in range(n):faces.append((base,base+1+i,base+1+(i+1)%n))
        for row in range(rows-1):
            for i in range(n):
                j=(i+1)%n;a=base+1+row*n
                faces.append((a+i,a+j,a+n+j,a+n+i))
    front=1+(rows-1)*n;back=1+rows*n+front
    for i in range(n):
        j=(i+1)%n;faces.append((front+i,front+j,back+j,back+i))
    obj=make(name,vertices,faces,finish,root)
    for p in obj.data.polygons:p.use_smooth=True
    obj.data.set_sharp_from_angle(angle=math.radians(35))
    return obj


def build(root, paint, glass, seal):
    # Front rolls back towards the corners and leans towards the roof.
    def front(u,z,d):
        return (u,-3.91+.22*(z-2.14)/.83+.105*(abs(u)/1.17)**4+d,z)
    outside=contour(-1.17,1.17,2.025,3.085,.095)
    opening=contour(-1.055,1.055,2.145,2.985,.075)
    glass_edge=contour(-1.035,1.035,2.165,2.965,.065)
    frame('Cab windscreen surround',outside,opening,front,0,.065,paint,root)
    frame('Windscreen bonded seal',opening,glass_edge,front,.004,.034,seal,root)
    glazing('Wide windscreen',glass_edge,front,.013,glass,root)
    for side in (-1,1):
        def lateral(u,z,d):
            # Front edge shares the front panel corner, rear edge meets the back wall.
            width=1.17-.045*(z-2.025)/1.06
            return (side*(width-d),u+.265*(z-2.14)*(-1.815-u)/1.99,z)
        outer=contour(-3.805,-1.815,2.025,3.085,.085)
        inner=contour(-3.675,-2.015,2.145,2.985,.065)
        edge=contour(-3.655,-2.035,2.165,2.965,.055)
        frame('Door window surround',outer,inner,lateral,0,.060,paint,root)
        frame('Door window bonded seal',inner,edge,lateral,.004,.029,seal,root)
        glazing('Door window',edge,lateral,.013,glass,root)
