"""Check front tyre surface clearance against the Sprintera bumper.
Run from the project root using Blender --background --python this-file.
Samples steering every 3 degrees and wheel roll every 30 degrees; not a
continuous clearance proof. Writes .cache/sprintera-bumper/wheel-sweep.json.
"""
import bpy,math,json
from pathlib import Path
from mathutils.bvhtree import BVHTree
r=Path.cwd();(r/'.cache/sprintera-bumper').mkdir(parents=True,exist_ok=True)
bpy.ops.wm.open_mainfile(filepath=str(r/'source_blender/sprintera_kebab.blend'))
def bvh(obj):
 deps=bpy.context.evaluated_depsgraph_get();ev=obj.evaluated_get(deps);me=ev.to_mesh();me.calc_loop_triangles()
 points=[ev.matrix_world@v.co for v in me.vertices];faces=[tuple(t.vertices) for t in me.loop_triangles]
 result=BVHTree.FromPolygons(points,faces,all_triangles=True);ev.to_mesh_clear();return result
obstacles=[o for o in bpy.data.objects if o.type=='MESH' and o.name.startswith(('Lower wraparound','Lower intake'))]
assert len(obstacles)==7, 'Missing bumper or intake parts in clearance check'
fixed={o.name:bvh(o) for o in obstacles}
pivots=[o for o in bpy.data.objects if o.name.startswith('Wheel pivot') and o.location.y<0]
assert len(pivots)==2, 'Expected both front wheel pivots'
checks=0
for pivot in pivots:
 tire=next(o for o in pivot.children if o.name.startswith('Commercial tire'))
 for steer in range(-33,34,3):
  for roll in range(0,360,30):
   pivot.rotation_euler=(math.radians(roll),0,math.radians(steer));bpy.context.view_layer.update()
   moving=bvh(tire)
   for name,other in fixed.items():
    if moving.overlap(other):raise RuntimeError(f'{pivot.name}: steer {steer}, roll {roll} intersects {name}')
   checks+=1
 pivot.rotation_euler=(0,0,0)
assert checks==552
report={'front_wheels':len(pivots),'poses':checks,'steering_degrees':[-33,33],'steering_step_degrees':3,'roll_step_degrees':30,'tested_parts':list(fixed),'intersections':0}
(r/'.cache/sprintera-bumper/wheel-sweep.json').write_text(json.dumps(report,indent=2)+'\n');print(report,flush=True)
