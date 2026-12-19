"""Rebuild Dax seating with blender -b --factory-startup -P tools/build_dax_picnic.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Dax picnic set", None)
    bpy.context.collection.objects.link(root)
    verts, faces, pigments = [], [], []
    steel = (.078,.119,.118)
    wood = [(.40,.174,.075),(.46,.204,.088),(.435,.186,.079)]
    rust, cream = (.65,.164,.073),(.95,.783,.53)

    def loft(rows, colors, loop=False):
        n = len(rows[0])
        base = len(verts)
        for row in rows:
            verts.extend(row)
        last = len(verts)-n
        if not loop:
            faces.extend([tuple(range(base,base+n)),tuple(reversed(range(last,last+n)))])
            pigments.extend([colors[0],colors[-1]])
        for i, start in enumerate(range(base,last+(n if loop else 0),n)):
            end = base if start==last else start+n
            for j in range(n):
                k = (j+1)%n
                faces.append((start+j,start+k,end+k,end+j))
                pigments.append(colors[i%len(colors)])

    def plank(length, y, z, width, tint, vertical=False):
        a,b = width/2,.019
        profile = [(-a,-b), (a,-b), (a,b-.005), (a-.005,b), (-a+.005,b), (-a,b-.005)]
        loft([[(x,y-v if vertical else y+u,z+u if vertical else z+v)
               for u,v in profile] for x in (-length/2,length/2)],[tint])

    def tube(x, points):
        path = [Vector(point) for point in points]
        directions = [(b-a).normalized() for a,b in zip(path,path[1:])]
        tangents = [directions[0]]+[(a+b).normalized() for a,b in zip(directions,directions[1:])]+[directions[-1]]
        loft([[(x+.016*cos(t), y-.016*dz*sin(t), z+.016*dy*sin(t))
               for t in (tau*j/8 for j in range(8))]
              for (y,z),(dy,dz) in zip(path,tangents)],[steel])

    def lathe(profile,tint):
        loft([[(r*cos(j*tau/12),r*sin(j*tau/12),z) for j in range(12)]
              for r,z in profile],[tint])

    def finish(name,roughness):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        material = mat(name+" colours",steel,rough=roughness)
        mesh.materials.append(material)
        colors = mesh.color_attributes.new(name="Finish",type="FLOAT_COLOR",domain="CORNER")
        for face,tint in zip(mesh.polygons,pigments,strict=True):
            for index in face.loop_indices:
                colors.data[index].color = (*tint,1)
        shader = material.node_tree
        paint = shader.nodes.new("ShaderNodeVertexColor")
        paint.layer_name = colors.name
        bsdf = next(node for node in shader.nodes if node.type=="BSDF_PRINCIPLED")
        shader.links.new(paint.outputs["Color"],bsdf.inputs["Base Color"])
        obj = bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = root
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.normals_make_consistent(inside=False)
        bpy.ops.uv.smart_project(island_margin=.004)
        bpy.ops.mesh.quads_convert_to_tris(ngon_method="BEAUTY")
        bpy.ops.object.mode_set(mode="OBJECT")
        verts.clear()
        faces.clear()
        pigments.clear()

    # Two steel supports carry both seats. The central 44 mm opening
    # accepts the removable 36 mm parasol pole on the terrace.
    for side in (-1,1):
        for i,y in enumerate((.101,.269)):
            plank(1.48,side*y,.761,.158,wood[i])
        for i,y in enumerate((.561,.700)):
            plank(1.45,side*y,.431,.129,wood[i+1])
        for i,z in enumerate((.599,.719)):
            plank(1.45,side*.766,z,.102,wood[2-i])
        for x in (-.545,.545):
            points = [(.318,.732),(.109,.732),(.068,.718),(.047,.683),
                      (.047,.074),(.062,.035),(.102,.016),(.387,.016),
                      (.430,.033),(.448,.074),(.448,.347),(.465,.385),
                      (.505,.402),(.74,.402),(.777,.387),(.794,.349),(.794,0)]
            tube(x,[(side*y,z) for y,z in points])
            tube(x,[(side*.792,.355),(side*.794,.764)])
    for x in (-.545,.545):
        tube(x,[(-.048,.642),(.048,.642)])
    finish("Dax slatted table",.55)

    lathe([(.142,0),(.142,.026),(.105,.043),(.029,.059),(.029,.143)],steel)
    lathe([(.018,.113),(.018,2.38),(.013,2.389)],steel)
    lathe([(.055,2.35),(.055,2.387),(.03,2.413)],cream)
    # Eight gores, dipped at the centres. Return along the underside
    # to form a thin, closed shell with a striped hanging valance.
    fabric = [(.028,2.374),(.32,2.327),(.55,2.254),(.78,2.165),
              (1.095,2.04),(1.095,1.982),(1.095,1.925)]
    rows = []
    for underside in (False,True):
        for r,z in (reversed(fabric) if underside else fabric):
            ring=[]
            for j in range(32):
                dip = sin((j%4)*tau/8)
                radius = r*(1-.067*dip) - (.009 if underside else 0)
                height = z-.029*dip*r - (.009 if underside and z>=2.04 else 0)
                ring.append((radius*cos(j*tau/32),radius*sin(j*tau/32),height))
            rows.append(ring)
    bands = [rust,cream,rust,cream,rust,cream]
    loft(rows,bands+[cream]+list(reversed(bands))+[rust],loop=True)
    finish("Dax striped parasol",.77)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"DaxPicnic.blend"))
    export(root,str(Path(OUT)/"dax_picnic.glb"))


if __name__=="__main__":
    build()
