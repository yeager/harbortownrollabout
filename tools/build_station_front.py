"""Rebuild Sjömacken shopfront with blender -b --factory-startup -P tools/build_station_front.py."""
from math import cos, pi, sin
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Station shopfront", None)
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

    def bar(x, width, profile):
        sweep([[(end,y,z) for y,z in profile] for end in (x-width/2, x+width/2)])

    def post(x, y, width, bottom, top):
        # The glazing rests behind a slim rebate on each vertical extrusion.
        profile = [(-width/2,-.048),(width/2,-.048),(width/2,.055),
                   (width/2-.006,.061),(-width/2+.006,.061),(-width/2,.055)]
        sweep([[(x+dx,y+dy,z) for dx,dy in profile] for z in (bottom,top)])

    def finish(name, material):
        mesh = bpy.data.meshes.new(name)
        mesh.from_pydata(verts, [], faces)
        mesh.materials.append(material)
        obj = bpy.data.objects.new(name, mesh)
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

    # Blender +Y faces the forecourt. Preserve the three existing glass bays
    # and run the transoms just over the top margins of the posters.
    for x in (-3.8,-1.2,3.4):
        for side in (-1,1):
            post(x+side*1.126,2.171,.064,.95,2.505)
        for z,h in [(1.00,.065),(2.305,.047),(2.464,.071)]:
            bar(x,2.21,[(2.114,z-h/2),(2.218,z-h/2),(2.225,z-h/2+.007),
                        (2.225,z+h/2-.007),(2.218,z+h/2),(2.114,z+h/2)])
        bar(x,2.47,[(2.08,.913),(2.308,.889),(2.311,.867),(2.346,.867),
                    (2.346,.926),(2.225,.972),(2.08,.972)])
    for x in (.584,1.656):
        post(x,2.204,.084,.013,2.502)
    for z,h in [(.236,.423),(2.296,.049),(2.465,.074)]:
        bar(1.12,1.002,[(2.154,z-h/2),(2.246,z-h/2),(2.254,z-h/2+.008),
                        (2.254,z+h/2-.008),(2.246,z+h/2),(2.154,z+h/2)])
    bar(1.12,1.164,[(2.095,0),(2.33,0),(2.30,.041),(2.095,.041)])
    finish("Shopfront frames", mat("Powder-coated aluminium",(.035,.055,.062),metallic=.32,rough=.42))

    # A bent return at each end fixes the outside pull to the lock stile.
    path = [(2.244,.942,0)]
    for height,start in [(.99,0),(1.337,90)]:
        for i in range(5):
            angle=(start+i*22.5)*pi/180
            path.append((2.318+.048*sin(angle),height-.048*cos(angle),angle))
    path.append((2.244,1.385,pi))
    sweep([[(1.656+.018*cos(i*pi/6),y-.018*sin(i*pi/6)*sin(a),
             z+.018*sin(i*pi/6)*cos(a)) for i in range(12)] for y,z,a in path])
    for z in (.942,1.385):
        sweep([[(1.656+r*cos(i*pi/8),y,z+r*sin(i*pi/8)) for i in range(16)]
               for y,r in [(2.254,.033),(2.274,.033),(2.279,.028)]])
    for z in (.495,1.246,2.157):
        sweep([[ (.562+.015*cos(i*pi/6),2.266+.015*sin(i*pi/6),h)
                 for i in range(12)] for h in (z-.071,z+.071)])
    bar(1.12,.956,[(2.248,.064),(2.263,.064),(2.263,.372),(2.248,.372)])
    finish("Door hardware",mat("Satin stainless steel",(.44,.48,.50),metallic=.72,rough=.34))
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"StationFront.blend"))
    export(root, str(Path(OUT)/"station_front.glb"))


if __name__ == "__main__":
    build()
