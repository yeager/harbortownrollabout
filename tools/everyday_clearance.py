"""Check tyre envelopes against static assemblies at all whole-degree steer angles."""
from math import sin, cos, radians, tau
from pathlib import Path
import sys
import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

failed = 0
keys = ('fait_pinna renaud_tindra toya_ylva voksmark_glimt pejo_tour '
        'skova_otta volva_sal nissla_juni dassa_dunge citron_brygga').split()
for name in keys:
    key = Path(__file__).resolve().parents[1]/'source_blender'/(name+'.blend')
    if '--glb' in sys.argv:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        bpy.ops.import_scene.gltf(filepath=str(key.parents[1]/'vehicles'/(name+'.glb')))
        bpy.context.view_layer.update()
    else:
        bpy.ops.wm.open_mainfile(filepath=str(key))
    bodies = {}
    for ob in bpy.context.scene.objects:
        if ob.type != 'MESH' or ob.name.startswith('Tire'):
            continue
        coords = [ob.matrix_world @ v.co for v in ob.data.vertices]
        bodies[ob.name] = (BVHTree.FromPolygons(coords,[p.vertices[:] for p in ob.data.polygons]),ob)
    hits = {}
    checks = 0
    for wheel in bpy.context.scene.objects:
        if not wheel.name.startswith('Rolling wheel'):
            continue
        hub = wheel.matrix_world.translation
        # Trace from inside the tyre cavity towards the near-side liner.
        # Limit the ray so the opposite arch cannot hide a missing panel.
        inward = Vector((-1 if hub.x > 0 else 1, 0, 0))
        for angle in range(0, 181, 3):
            for gap in (.012, .032):
                radius = hub.z + gap
                start = hub + Vector((0, radius*cos(radians(angle)), radius*sin(radians(angle))))
                point = bodies['Fittings'][0].ray_cast(start, inward, .34)[0]
                assert point is not None, (key.stem, wheel.name, angle, gap)
        ring = [(x,hub.z*m) for x,m in [(-.09,.49),(-.106,.78),(-.074,.96),(-.049,1),(.049,1),(.074,.96),(.106,.78),(.09,.49)]]
        profile = [(x,r*sin(j*tau/48),r*cos(j*tau/48)) for j in range(48) for x,r in ring]
        faces = [(j*8+i,j*8+(i+1)%8,(j+1)%48*8+(i+1)%8,(j+1)%48*8+i) for j in range(48) for i in range(8)]
        for deg in (range(-33,34) if hub.y < 0 else [0]):
            checks += 1
            c,s=cos(radians(deg)),sin(radians(deg))
            tyre=BVHTree.FromPolygons([hub+Vector((c*x-s*y,s*x+c*y,z)) for x,y,z in profile],faces)
            for name,(tree,ob) in bodies.items():
                for _,p in tyre.overlap(tree):
                    center=ob.matrix_world @ ob.data.polygons[p].center
                    hits.setdefault((name,p), (deg,tuple(round(x,3) for x in center)))
    assert checks==136 and len(bodies)>=7
    print('Sweep',key.stem,len(hits),list(hits.items())[:5],flush=True)
    failed+=bool(hits)
assert failed==0
