"""Rebuild Dax drive-through hatch with blender -b --factory-startup -P tools/build_dax_window.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Dax service hatch", None)
    bpy.context.collection.objects.link(root)
    verts, faces = [], []

    def sweep(rings):
        n = len(rings[0])
        base = len(verts)
        for ring in rings:
            verts.extend(ring)
        last = len(verts)-n
        faces.extend([tuple(range(base,base+n)),tuple(reversed(range(last,last+n)))])
        for start in range(base,last,n):
            for i in range(n):
                a,b = start+i,start+(i+1)%n
                faces.append((a,b,b+n,a+n))

    def bar(left, right, profile):
        sweep([[(x,y,z) for y,z in profile] for x in (left,right)])

    def post(x, y, width, depth, bottom, top):
        w,d = width/2,depth/2
        section = [(-w,d),(w,d),(w,-d+.005),(w-.005,-d),(-w+.005,-d),(-w,-d+.005)]
        sweep([[(x+dx,y+dy,z) for dx,dy in section] for z in (bottom,top)])

    def finish(name, material, parent):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        mesh.materials.append(material)
        obj = bpy.data.objects.new(name, mesh)
        bpy.context.collection.objects.link(obj)
        obj.parent = parent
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

    bronze = mat("Dark anodised aluminium",(.027,.043,.046),metallic=.34,rough=.41)
    satin = mat("Brushed steel",(.44,.49,.5),metallic=.68,rough=.34)
    # Local zero is the serving surface. Two parallel tracks run along X.
    for side in (-1,1):
        post(side*1.065,0,.097,.192,-.008,1.329)
    bar(-1.04,1.04,[(-.095,-.004),(.09,-.004),(.09,.058),(.067,.058),(.067,.031),
                    (.005,.031),(.005,.058),(-.009,.058),(-.009,.031),
                    (-.072,.031),(-.072,.058),(-.095,.058)])
    bar(-1.04,1.04,[(-.093,1.176),(-.072,1.176),(-.072,1.198),(-.009,1.198),
                    (-.009,1.176),(.005,1.176),(.005,1.198),(.067,1.198),
                    (.067,1.176),(.093,1.176),(.093,1.305),(-.093,1.305)])
    finish("Track and jambs",bronze,root)
    bar(-1.036,1.036,[(-.103,1.204),(-.089,1.204),(-.089,1.288),(-.101,1.288),
                     (-.106,1.283),(-.106,1.208)])
    finish("Hatch header cover",satin,root)

    for name,x,y in [("Fixed pane",.506,.036),("Sliding pane",-.506,-.041)]:
        leaf = bpy.data.objects.new(name,None)
        bpy.context.collection.objects.link(leaf)
        leaf.parent = root
        leaf.location = (x,y,0)
        for side in (-1,1):
            post(side*.479,0,.054,.052,.031,1.191)
        for z in (.037,1.133):
            bar(-.458,.458,[(-.023,z),(.024,z),(.024,z+.055),(-.023,z+.055)])
        finish(name+" frame",bronze,leaf)
        if name=="Sliding pane":
            for h in (.497,.694):
                sweep([[(-.479+.023*cos(i*tau/12),d,h+.023*sin(i*tau/12))
                        for i in range(12)] for d in (-.02,-.067)])
            post(-.479,-.074,.039,.036,.47,.721)
            finish("Sash pull",satin,leaf)

    # Rolled drip edge projects over the timber counter.
    bar(-1.17,1.17,[(-.337,-.09),(.31,-.09),(.31,0),(-.368,0),
                     (-.384,-.005),(-.39,-.018),(-.39,-.06),(-.38,-.073),
                     (-.362,-.073),(-.362,-.061),(-.337,-.061)])
    finish("Serving shelf",mat("Cream enamel",(.93,.84,.64),rough=.28),root)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"DaxWindow.blend"))
    export(root, str(Path(OUT)/"dax_window.glb"))


if __name__ == "__main__":
    build()
