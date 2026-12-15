"""Recessed dual-round optics for the fictional tipper/hooklift cab (metres)."""
import math
import bmesh
import bpy
import build_vehicles as v


def mesh(name, vertices, faces, finish, parent):
    data=bpy.data.meshes.new(name)
    data.from_pydata(vertices,[],faces)
    bm=bmesh.new();bm.from_mesh(data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bm.calc_volume(signed=True)<0:
        bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
    bm.to_mesh(data);bm.free();data.update();data.materials.append(finish)
    obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj);obj.parent=parent
    for face in data.polygons:face.use_smooth=True
    return obj


def lathe(name, at, profile, finish, parent, segments=40):
    x,y,z=at;n=len(profile)
    vertices=[(x+r*math.cos(a),y+depth,z+r*math.sin(a))
              for depth,r in profile for a in [math.tau*i/segments for i in range(segments)]]
    faces=[]
    for row in range(n):
        for col in range(segments):
            a=row*segments+col;b=row*segments+(col+1)%segments
            c=((row+1)%n)*segments+(col+1)%segments;d=((row+1)%n)*segments+col
            faces.append((a,b,c,d))
    obj=mesh(name,vertices,faces,finish,parent)
    uv=obj.data.uv_layers.new(name='UVMap')
    for face in obj.data.polygons:
        row,col=divmod(face.index,segments)
        for k,loop in enumerate(face.loop_indices):
            uv.uv[loop].vector=(.025+.95*(col+int(k in (1,2)))/segments,
                                .025+.95*(row+int(k>=2))/n)
    return obj


def lens(name, at, radius, finish, parent):
    x,y,z=at;segments=40;rows=6
    vertices=[(x,y-.012,z)]
    for row in range(1,rows+1):
        r=radius*row/rows
        for i in range(segments):
            a=math.tau*i/segments
            vertices.append((x+r*math.cos(a),y-.012*math.sqrt(max(0,1-(r/radius)**2)),z+r*math.sin(a)))
    outer=1+(rows-1)*segments
    back=len(vertices)
    for i in range(segments):
        a=math.tau*i/segments
        vertices.append((x+radius*math.cos(a),y+.004,z+radius*math.sin(a)))
    pole=len(vertices);vertices.append((x,y+.004,z))
    faces=[(0,1+i,1+(i+1)%segments) for i in range(segments)]
    for row in range(rows-1):
        for i in range(segments):
            a=1+row*segments+i;b=1+row*segments+(i+1)%segments
            faces.append((a,b,b+segments,a+segments))
    for i in range(segments):
        j=(i+1)%segments
        faces.extend([(outer+i,outer+j,back+j,back+i),(pole,back+j,back+i)])
    obj=mesh(name,vertices,faces,finish,parent)
    uv=obj.data.uv_layers.new(name='UVMap')
    for face in obj.data.polygons:
        front=face.index<segments*rows
        for loop in face.loop_indices:
            p=obj.data.vertices[obj.data.loops[loop].vertex_index].co
            if face.index>=segments*rows and (face.index-segments*rows)%2==0:
                col=(face.index-segments*rows)//2
                corner=list(face.loop_indices).index(loop)
                uv.uv[loop].vector=(.025+.95*(col+int(corner in (1,2)))/segments,
                                    .005+.020*int(corner>=2))
            else:
                uv.uv[loop].vector=((.26 if front else .76)+.22*(p.x-x)/radius,.5+.45*(p.z-z)/radius)
    return obj


def join_parts(parts, name):
    bpy.ops.object.select_all(action='DESELECT')
    for obj in parts:obj.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    bpy.ops.object.join();bpy.context.object.name=name
    return bpy.context.object


def build(root):
    polymer=v.material('Tipper lamp satin graphite',(.024,.031,.039),.04,.52)
    alloy=v.material('Tipper optical aluminum',(.42,.48,.53),.78,.23)
    glass=v.material('Tipper projector coated glass',(.22,.29,.34),.08,.16)
    fog=v.material('Tipper unlit auxiliary glass',(.14,.19,.22),.06,.22)
    for side in (-1,1):
        x=side*.97
        casing=v.cube('Tipper headlamp housing',(x,-3.98,1.24),(.30,.16,.42),polymer,.026,root,bevel_segments=3)
        rims=[];bowls=[]
        for z,r in ((1.33,.071),(1.145,.061)):
            cutter=v.cylinder('Temporary lamp cavity',(x,-4.065,z),r+.006,.15,v.DARK,False,40)
            cutter.rotation_euler.x=math.pi/2
            cut=casing.modifiers.new('Recessed optical well','BOOLEAN');cut.operation='DIFFERENCE';cut.solver='EXACT';cut.object=cutter
            bpy.context.view_layer.objects.active=casing;bpy.ops.object.modifier_apply(modifier=cut.name)
            bpy.data.objects.remove(cutter,do_unlink=True)
            rim=lathe('Tipper headlamp rim',(x,-4.045,z),
                [(-.008,r+.012),(-.012,r+.008),(-.015,r),(-.015,r-.009),(.0,r-.009),(.020,r+.004),(.006,r+.012)],alloy,root)
            bowl=lathe('Tipper headlamp reflector',(x,-4.045,z),
                [(-.002,r-.001),(.005,r-.004),(.025,r*.70),(.048,r*.37),(.050,r*.25),
                 (.055,r*.25),(.052,r*.44),(.030,r*.77),(.010,r+.002)],alloy,root)
            rims.append(rim);bowls.append(bowl)
            lens('Projector headlight' if z>1.2 else 'Tipper headlamp lower glass',
                 (x,-4.060,z),r-.009,glass if z>1.2 else fog,root)
        from build_camping_models import unwrap_body
        unwrap_body(casing)
        join_parts(rims,'Tipper headlamp retaining rims')
        join_parts(bowls,'Tipper headlamp reflectors')
