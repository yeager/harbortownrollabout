"""Pressed cab doors and inset late-style pull handles, Blender metres."""
import math
import bmesh
import bpy
import build_vehicles as v
from truck_cab_glazing import contour, frame
from truck_pressed_panels import controlled_normals
from build_camping_models import unwrap_body


def side_point(side,u,z,d):
    return (side*(1.066-d),u+.12*max(0,z-2.42)*max(0,min(1,(-u-.75)/.25)),z)


def subtract(target,cutter):
    modifier=target.modifiers.new('Recessed door assembly','BOOLEAN')
    modifier.operation='DIFFERENCE';modifier.solver='EXACT';modifier.object=cutter
    bpy.context.view_layer.objects.active=target;bpy.ops.object.modifier_apply(modifier=modifier.name)
    bpy.data.objects.remove(cutter,do_unlink=True)


def clean_panel(obj):
    # Boolean intersections can leave sub-micrometre edges that collapse in glTF.
    bm=bmesh.new();bm.from_mesh(obj.data)
    bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00001)
    bmesh.ops.triangulate(bm,faces=list(bm.faces))
    bmesh.ops.dissolve_degenerate(bm,edges=list(bm.edges),dist=.000001)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bm.calc_volume(signed=True)<0:bmesh.ops.reverse_faces(bm,faces=list(bm.faces))
    bm.to_mesh(obj.data);bm.free();obj.data.update()
    finish=obj.data.materials[0]
    obj.data.materials.clear();obj.data.materials.append(finish)
    for face in obj.data.polygons:face.material_index=0


def build(model,cab,join):
    black=[];bright=[]
    for side in (-1,1):
        def lateral(u,z,d):return side_point(side,u,z,d)
        outside=contour(-1.045,-.045,1.595,3.075,.065)
        gap=contour(-1.051,-.039,1.589,3.081,.071)
        opening=contour(-.96,-.13,2.40,2.96,.045)
        cutter=v.profile_loft('Temporary full door opening',[[lateral(u,z,d) for u,z in gap] for d in (-.20,.20)],v.DARK,None)
        subtract(cab,cutter)
        door=frame('Peterbild pressed door',outside,opening,lateral,.004,.075,model.paint,model.root)
        bm=bmesh.new();bm.from_mesh(door.data)
        bmesh.ops.subdivide_edges(bm,edges=list(bm.edges),cuts=1,use_grid_fill=True)
        for vertex in bm.verts:
            y,z=vertex.co.y,vertex.co.z
            t=(z-1.595)/(2.37-1.595)
            if 0<t<1:
                crown=.006*max(0,1-((y+.545)/.50)**2)*math.sin(math.pi*t)**2
                vertex.co.x += side*crown
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(door.data);bm.free();door.data.update()
        for face in door.data.polygons:face.use_smooth=True
        black.append(frame('Peterbild door perimeter seal',gap,outside,lateral,.010,.060,v.RUBBER,model.root))
        pocket=contour(-.36,-.12,2.185,2.315,.028)
        cutter=v.profile_loft('Temporary handle pocket',[[lateral(u,z,d) for u,z in pocket] for d in (-.05,.045)],v.DARK,None)
        subtract(door,cutter)
        outer=contour(-.37,-.11,2.175,2.325,.032)
        inner=contour(-.345,-.135,2.195,2.305,.020)
        black.append(frame('Peterbild recessed handle bezel',outer,inner,lateral,-.003,.045,v.RUBBER,model.root))
        backing=v.profile_loft('Peterbild handle pocket backing',
            [[lateral(u,z,d) for u,z in inner] for d in (.041,.059)],v.RUBBER,model.root,unwrap=True)
        backing.data.set_sharp_from_angle(angle=math.radians(35))
        black.append(backing)
        bright.append(model.box('Peterbild pull paddle',(side*1.065,-.24,2.275),(.016,.175,.050),v.METAL,.007))
        for y in (-.32,-.16):
            bright.append(model.box('Peterbild paddle pivot',(side*1.042,y,2.29),(.045,.018,.026),v.METAL,.004))
        clean_panel(door);unwrap_body(door);controlled_normals(door)
    join(black,'Peterbild door perimeter and handle recesses')
    join(bright,'Peterbild exterior door handles')
