"""Check all tyre surface clearances against the heavy recovery lower body.
Run from the project root using Blender --background --python this-file.
Samples steering every 3 degrees and wheel roll every 30 degrees; not a
continuous clearance proof. Writes .cache/heavy-recovery/lower-body/wheel-sweep.json.
"""
import bpy,math,json
from pathlib import Path
from mathutils.bvhtree import BVHTree
r=Path.cwd();(r/'.cache/heavy-recovery/lower-body').mkdir(parents=True,exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(r/'source_blender/heavy_recovery.blend'))
def bvh(obj):
 deps=bpy.context.evaluated_depsgraph_get();ev=obj.evaluated_get(deps);me=ev.to_mesh();me.calc_loop_triangles()
 points=[ev.matrix_world@v.co for v in me.vertices];faces=[tuple(t.vertices) for t in me.loop_triangles]
 result=BVHTree.FromPolygons(points,faces,all_triangles=True);ev.to_mesh_clear();return result
obstacles=[o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith(('Rolled recovery','Moulded wheel','Contoured','Lower locker','Heavy axle rubber','Lower rear skirt','Recessed cab step','Formed aluminium','Cab tread','Cab pressed lower shell','Formed wraparound','Lower grille','Bumper upper','Bumper tow','Heavy headlamp','Heavy front indicator','Heavy indicator reflector'))]
assert len(obstacles)>35, 'Missing lower body parts'
fixed={o.name:bvh(o) for o in obstacles}
pivots=[o for o in bpy.data.objects if o.name.startswith('Rolling wheel')]
assert len(pivots)==8
assert sum(len([o for o in p.children if o.name.startswith(('Road tire','Inner twin tire'))]) for p in pivots)==12
checks=0
for pivot in pivots:
 tires=[o for o in pivot.children if o.name.startswith(('Road tire','Inner twin tire'))]
 assert tires
 for steer in (range(-33,34,3) if pivot.location.y<0 else [0]):
  for roll in range(0,360,30):
   pivot.rotation_euler=(math.radians(roll),0,math.radians(steer));bpy.context.view_layer.update()
   for tire in tires:
    moving=bvh(tire)
    for name,other in fixed.items():
     if moving.overlap(other):raise RuntimeError(f'{pivot.name}: {tire.name}, steer {steer}, roll {roll} intersects {name}')
   checks+=1
 pivot.rotation_euler=(0,0,0)
assert checks==1152
report={'wheel_pivots':len(pivots),'tyres':12,'poses':checks,'steering_degrees':[-33,33],'steering_step_degrees':3,'roll_step_degrees':30,'tested_parts':list(fixed),'intersections':0}
(r/'.cache/heavy-recovery/lower-body/wheel-sweep.json').write_text(json.dumps(report,indent=2)+'\n');print(report,flush=True)
