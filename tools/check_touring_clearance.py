"""Check the touring fleet's tyre sweep in Blender source files or exported GLBs."""
from math import cos, radians, sin, tau
from pathlib import Path
import sys

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


MODELS = ("performance_4x4", "trail_buggy", "muscle_coupe", "classic_pickup", "trail_suv", "grand_tourer", "stainless_coupe")
ROOT = Path(__file__).resolve().parents[1]


def envelope(wheel):
    # Recover the casing and shoulder widths from the actual mesh. Rotate the
    # convex outer profile about the axle so all tread phases are represented.
    tire, = (child for child in wheel.children if child.name.startswith("Tire and alloy"))
    hub = wheel.matrix_world.translation
    radii = {}
    for vertex in tire.data.vertices:
        point = tire.matrix_world @ vertex.co - hub
        radius = point.yz.length
        if radius >= hub.z*.6:
            x = round(point.x,5)
            radii[x] = max(radii.get(x,0),radius)
    shoulder = []
    for x,r in sorted(radii.items()):
        while len(shoulder) >= 2:
            (a,b),(c,d) = shoulder[-2:]
            if (c-a)*(r-b) < (d-b)*(x-c):
                break
            shoulder.pop()
        shoulder.append((x,r))
    assert len(shoulder) >= 4 and abs(max(radii.values())-hub.z) < .001, (wheel.name, shoulder)
    # The suspension arms and hub attach inside the rim.
    shoulder += [(shoulder[-1][0]*.78,.53*hub.z), (shoulder[0][0]*.78,.53*hub.z)]
    count = len(shoulder)
    steps = 72
    points = [(x,r*cos(a),r*sin(a)) for a in (i*tau/steps for i in range(steps)) for x,r in shoulder]
    faces = [(i*count+j, i*count+(j+1)%count, (i+1)%steps*count+(j+1)%count, (i+1)%steps*count+j)
             for i in range(steps) for j in range(count)]
    return points, faces


def sweep(key, exported):
    if exported:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(ROOT/"vehicles"/(key+".glb")))
    else:
        bpy.ops.wm.open_mainfile(filepath=str(ROOT/"source_blender"/(key+".blend")))
    bpy.context.view_layer.update()
    bodies = {}
    wheels = []
    for part in bpy.context.scene.objects:
        if part.name.startswith("Rolling wheel"):
            wheels.append(part)
        elif part.type == "MESH" and not part.name.startswith("Tire and alloy"):
            bodies[part] = BVHTree.FromPolygons([part.matrix_world @ v.co for v in part.data.vertices],
                                              [p.vertices[:] for p in part.data.polygons])
    assert len(wheels) == 4 and bodies
    checked = 0
    hits = {}
    for wheel in wheels:
        hub = wheel.matrix_world.translation
        points,faces = envelope(wheel)
        for degrees in (range(-33,34) if hub.y < 0 else [0]):
            checked += 1
            c,s = cos(radians(degrees)),sin(radians(degrees))
            tyre = BVHTree.FromPolygons([hub+Vector((c*x-s*y,s*x+c*y,z)) for x,y,z in points],faces)
            for part,tree in bodies.items():
                for _,index in tyre.overlap(tree):
                    center = part.matrix_world @ part.data.polygons[index].center
                    hits.setdefault((wheel.name,part.name),{}).setdefault(index,
                        (degrees,tuple(round(k,3) for k in (center.x,center.z,center.y))))
    assert checked == 136, (key,checked)
    print("Sweep",key,checked,len(hits),"colliding pairs",flush=True)
    for pair,faces in sorted(hits.items()):
        print("Hit",key,pair,len(faces),list(faces.values())[:4],flush=True)
    return not hits


args = sys.argv[sys.argv.index("--")+1:] if "--" in sys.argv else []
selected = [name for name in args if name != "--glb"] or MODELS
assert all(name in MODELS for name in selected)
failed = [name for name in selected if not sweep(name,"--glb" in args)]
assert not failed, failed
