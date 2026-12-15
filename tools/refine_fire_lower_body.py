"""Refine the current pumper/ladder lower body without rebuilding unrelated detail.

Blender: -b --factory-startup --python-exit-code 1 -P tools/refine_fire_lower_body.py
The ladder GLB is authoritative because its previous blend predates its generator.
All geometry is metres in Blender, vehicle forward -Y, up Z.
"""
from pathlib import Path
import bpy, bmesh, math, sys, json, shutil
from mathutils import Vector
ROOT=Path(__file__).resolve().parents[1]
PREFIX='Fire lower '
OUT=Path('/tmp/fire-lower-body-20261215')
OUT.mkdir(exist_ok=True)

def bounds(obj):
    p=[obj.matrix_world@Vector(v) for v in obj.bound_box]
    return [[min(v[i] for v in p) for i in range(3)],[max(v[i] for v in p) for i in range(3)]]

def finish_mesh(name,vertices,faces,mat,parent):
    mesh=bpy.data.meshes.new(PREFIX+name)
    mesh.from_pydata(vertices,[],faces);mesh.update()
    bm=bmesh.new();bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(mesh);bm.free()
    mesh.materials.append(mat)
    obj=bpy.data.objects.new(PREFIX+name,mesh);bpy.context.collection.objects.link(obj)
    obj.parent=parent
    bpy.ops.object.select_all(action="DESELECT")
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    with bpy.context.temp_override(object=obj,active_object=obj,selected_objects=[obj],selected_editable_objects=[obj]):
        bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(island_margin=.025)
        bpy.ops.object.mode_set(mode='OBJECT')
    obj.select_set(False)
    return obj

def loft(name,rings,mat,parent):
    n=len(rings[0]);v=[p for r in rings for p in r];f=[]
    for row in range(len(rings)-1):
        for i in range(n):f.append((row*n+i,row*n+(i+1)%n,(row+1)*n+(i+1)%n,(row+1)*n+i))
    f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
    return finish_mesh(name,v,f,mat,parent)

def skirt(name,side,stations,mat,parent):
    # Rolled lower edge, near-flat painted face, return behind the existing shell.
    rings=[]
    for y,outer,bottom,top in stations:
        fillet=min(.025,(top-bottom)*.22)
        rings.append([(side*x,y,z) for x,z in [(outer-.14,bottom+fillet),(outer-.035,bottom),
            (outer-.010,bottom+fillet*.4),(outer,bottom+fillet),(outer,top-fillet),
            (outer-.012,top-fillet*.32),(outer-.035,top),(outer-.14,top)]])
    return loft(name,rings,mat,parent)

def arch(name,side,y,z,inner,outer,xback,xface,mat,parent):
    rings=[]
    for step in range(33):
        a=math.pi*step/32
        profile=[(xback,inner+.006),(xface-.012,inner),(xface,inner+.012),
                 (xface,outer-.012),(xface-.014,outer),(xback,outer-.006)]
        rings.append([(side*x,y-r*math.cos(a),z+r*math.sin(a)) for x,r in profile])
    return loft(name,rings,mat,parent)

def rounded_rect(y0,y1,z0,z1,r):
    points=[]
    for cy,cz,angle in [(y1-r,z1-r,0),(y0+r,z1-r,90),(y0+r,z0+r,180),(y1-r,z0+r,270)]:
        for i in range(5):
            a=math.radians(angle+i*22.5)
            points.append((cy+r*math.cos(a),cz+r*math.sin(a)))
    return points

def entry_frame(side,y0,y1,z0,z1,outer,mat,parent):
    loops=[rounded_rect(y0,y1,z0,z1,.05),rounded_rect(y0+.04,y1-.04,z0+.04,z1-.04,.022)]
    n=len(loops[0]);v=[];faces=[]
    for x in [outer-.13,outer]:
        for loop in loops:v.extend((side*x,y,z) for y,z in loop)
    for i in range(n):
        j=(i+1)%n
        for offset in [0,2*n]:faces.append((offset+i,offset+j,offset+n+j,offset+n+i))
        faces.extend([(i,j,2*n+j,2*n+i),(n+i,n+j,3*n+j,3*n+i)])
    return finish_mesh('recessed entry surround',v,faces,mat,parent)

def merge_by_material(parts,parent):
    grouped=[]
    by_material={}
    for part in parts:by_material.setdefault(part.data.materials[0],[]).append(part.name)
    for mat,names in by_material.items():
        group=[bpy.data.objects[name] for name in names]
        bpy.ops.object.select_all(action='DESELECT')
        for p in group:p.select_set(True)
        active=group[0];bpy.context.view_layer.objects.active=active
        bpy.ops.object.join();active.name=PREFIX+('painted pressings' if 'red' in mat.name.lower() or 'vermilion' in mat.name.lower() else 'satin sill rails')
        with bpy.context.temp_override(object=active,active_object=active,selected_objects=[active],selected_editable_objects=[active]):
            bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
            bpy.ops.uv.smart_project(island_margin=.025)
            bpy.ops.object.mode_set(mode='OBJECT')
        grouped.append(active)
    return grouped

def refine(model):
    blend=ROOT/'source_blender'/f'{model}.blend';glb=ROOT/'vehicles'/f'{model}.glb'
    for p in [blend,glb]:
        backup=OUT/(p.name+'.before')
        if not backup.exists():shutil.copy2(p,backup)
    if model=='brandbil':bpy.ops.wm.open_mainfile(filepath=str(blend))
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(glb))
    for obj in list(bpy.data.objects):
        if obj.name.startswith(PREFIX):bpy.data.objects.remove(obj,do_unlink=True)
    meshes=[o for o in bpy.data.objects if o.type=='MESH']
    roots=[o for o in bpy.data.objects if o.parent is None and o.type=='EMPTY']
    assert len(roots)==1,[r.name for r in roots]
    parent=roots[0]
    assert max(abs(parent.matrix_world[i][j]-(1 if i==j else 0)) for i in range(4) for j in range(4))<1e-5
    red=next(m for m in bpy.data.materials if m.name.startswith('Fire appliance vermilion') or m.name=='Rescue red enamel')
    metal=next(m for m in bpy.data.materials if m.name.startswith('Brushed equipment metal'))
    before={'meshes':len(meshes),'triangles':sum(len(p.vertices)-2 for o in meshes for p in o.data.polygons)}
    parts=[]
    if model=='brandbil':
        for obj in list(bpy.data.objects):
            if obj.name.startswith('Wheel arch moulding'):bpy.data.objects.remove(obj,do_unlink=True)
        for side in [-1,1]:
            for y in [-2.46,2.06]:parts.append(arch('rolled wheel arch',side,y,.56,.600,.659,1.025,1.289,red,parent))
            parts.append(skirt('front corner return',side,[(-3.43,1.117,.43,.98),(-3.29,1.19,.43,1.04),(-3.10,1.26,.45,1.12)],red,parent))
            parts.append(entry_frame(side,-1.805,-.91,.488,1.11,1.239,red,parent))
            for a,b in [(-.88,.18),(.205,1.405)]:
                parts.append(skirt('equipment compartment lower panel',side,[(a,1.253,.495,.918),(a+.04,1.267,.482,.93),(b-.04,1.267,.482,.93),(b,1.253,.50,.918)],red,parent))
                parts.append(skirt('equipment sill edge',side,[(a+.035,1.269,.475,.498),(b-.035,1.269,.475,.498)],metal,parent))
            parts.append(skirt('rear departure apron',side,[(2.72,1.249,.50,.94),(2.77,1.265,.50,.94),(3.36,1.265,.61,.94),(3.49,1.24,.67,.94)],red,parent))
    else:
        for obj in list(bpy.data.objects):
            if obj.name.startswith('Front fender rolled edge'):bpy.data.objects.remove(obj,do_unlink=True)
        for side in [-1,1]:
            parts.append(arch('front rolled wheel arch',side,-2.58,.49,.539,.610,.795,1.231,red,parent))
            parts.append(entry_frame(side,-3.575,-3.123,.478,1.016,1.236,red,parent))
            for a,b in [(-.81,.045),(.073,1.035)]:
                parts.append(skirt('equipment compartment lower panel',side,[(a,1.198,.49,1.015),(a+.035,1.231,.47,1.015),(b-.035,1.231,.47,1.015),(b,1.198,.49,1.015)],red,parent))
                parts.append(skirt('equipment sill edge',side,[(a+.04,1.234,.461,.484),(b-.04,1.234,.461,.484)],metal,parent))
            parts.append(skirt('rear departure apron',side,[(3.265,1.203,.53,1.015),(3.31,1.23,.54,1.015),(3.80,1.23,.715,1.015)],red,parent))
    groups=merge_by_material(parts,parent)
    bpy.context.view_layer.update()
    report={'model':model,'before':before,'groups':[{'name':o.name,'bounds':bounds(o),'triangles':sum(len(p.vertices)-2 for p in o.data.polygons)} for o in groups]}
    meshes=[o for o in bpy.data.objects if o.type=='MESH']
    report['after']={'meshes':len(meshes),'triangles':sum(len(p.vertices)-2 for o in meshes for p in o.data.polygons)}
    (OUT/f'{model}-build.json').write_text(json.dumps(report,indent=2))
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(glb),export_format='GLB',use_selection=True,export_apply=True,export_yup=True,export_texcoords=True,export_normals=True,export_materials='EXPORT')
    print('REFINED',model,report)

if __name__=='__main__':
    for model in ['brandbil','ladder_truck']:refine(model)
