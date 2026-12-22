"""Blender surface-intersection sweep for the editable AX40, not a physics test.

blender -b <source.blend> --python-exit-code 1 -P tools/verify_articulated_dumper_motion.py -- --output <report.json>
"""
import argparse
import json
import math
from pathlib import Path
import sys
import bpy
from mathutils import Vector, Matrix
from mathutils.bvhtree import BVHTree


def run():
    parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,required=True)
    parser.add_argument('--steering-step',type=int,choices=[1,5],default=1)
    parser.add_argument('--tip-step',type=int,choices=[1,3],default=1)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:])
    roles={o.get('rig_role'):o for o in bpy.context.scene.objects if o.get('rig_role')}
    front=roles['front'];tip=roles['tip']
    parts=[o for o in bpy.context.scene.objects if o.type=='MESH']
    source={};deps=bpy.context.evaluated_depsgraph_get()
    for obj in parts:
        evaluated=obj.evaluated_get(deps);data=evaluated.to_mesh();data.calc_loop_triangles()
        source[obj]=([v.co.copy() for v in data.vertices],[tuple(t.vertices) for t in data.loop_triangles])
        evaluated.to_mesh_clear()
    def below(obj,parent):
        cursor=obj.parent
        while cursor:
            if cursor==parent:return True
            cursor=cursor.parent
        return False
    body=[o for o in parts if below(o,tip)]
    frontal=[o for o in parts if below(o,front)]
    rear_wheels=[o for o in parts if any(below(o,roles['wheel_%d_%s'%(axle,side)]) for axle in [1,2] for side in ['L','R'])]
    rams=[]
    for kind in ['hoist','steering']:
        for side in [-1,1]:
            key='%s_%d'%(kind,side);obj=roles[key]
            rams.append((obj,obj.matrix_basis.copy(),roles[key+'_slider'],roles[key+'_end'],roles['%s_target_%d'%(kind,side)]))
    ram_parts={o:entry[0] for o in parts for entry in rams if below(o,entry[0])}
    moving=[o for o in ram_parts if o.name.endswith(('_barrel','_gland','_rod'))]
    static=[o for o in parts if o not in ram_parts and o not in frontal and o not in body]
    def pose(steering,tipping):
        front.rotation_euler.z=math.radians(steering);tip.rotation_euler.x=-math.radians(tipping)
        bpy.context.view_layer.update()
        for obj,rest,slider,end,target in rams:
            delta=obj.parent.matrix_world.inverted()@target.matrix_world.translation-obj.location
            rotate=rest.to_3x3().col[2].rotation_difference(delta.normalized())
            obj.matrix_basis=Matrix.Translation(rest.translation)@(rotate.to_matrix()@rest.to_3x3()).to_4x4()
            slider.scale.z=(delta.length-obj['barrel_length']-obj['eye_offset'])/obj['rod_rest_length']
            end.location.z=delta.length
        bpy.context.view_layer.update()
    def geometry(obj):
        vertices,faces=source[obj];vertices=[obj.matrix_world@v for v in vertices]
        low=Vector(tuple(min(v[i] for v in vertices) for i in range(3)))
        high=Vector(tuple(max(v[i] for v in vertices) for i in range(3)))
        return (low,high,BVHTree.FromPolygons(vertices,faces,all_triangles=True,epsilon=0))
    def overlap(a,b):return all(a[0][i]<=b[1][i] and b[0][i]<=a[1][i] for i in range(3))
    findings={};ram_findings={};poses=0;min_z=math.inf;max_z=-math.inf
    reflectors=[o for o in static if o.name.startswith(('Rear_road_reflector','Rear_reflector_mount'))]
    if len(reflectors)!=4:raise RuntimeError('Expected two fixed rear reflectors with mounts')
    lamps=[o for o in static if o.name.startswith(('Rear_lamp_outrigger','Rear_lamp_case','Rear_stop_lens'))]
    if len(lamps)!=6:raise RuntimeError('Expected two rear stop lamps with cases and outriggers')
    frame=[o for o in static if o.name.startswith(('Chassis_channel_', 'Frame_crossmember'))]
    rear_obstacles={o:geometry(o) for o in rear_wheels+reflectors+lamps+frame}
    fixed={o:geometry(o) for o in static}
    body_cache={};ram_cache={}
    def cached_geometry(cache,key,objects):
        if key not in cache:cache[key]={o:(geometry(o),o.matrix_world.copy()) for o in objects}
        # A cache reuse is valid only for the SAME rigid-part transform.
        for obj,(_,pose_matrix) in cache[key].items():
            assert obj.matrix_world==pose_matrix,'Motion changed a cached rigid part: '+obj.name
        return {o:entry[0] for o,entry in cache[key].items()}
    for steering in range(-45,46,args.steering_step):
        pose(steering,0)
        obstacles={o:geometry(o) for o in frontal};obstacles.update(rear_obstacles)
        for tipping in range(0,70,args.tip_step):
            pose(steering,tipping);poses+=1
            body_shapes=cached_geometry(body_cache,tipping,body)
            for obj in body:
                shape=body_shapes[obj];min_z=min(min_z,shape[0].z);max_z=max(max_z,shape[1].z)
                for other,obstacle in obstacles.items():
                    if not overlap(shape,obstacle):continue
                    hits=shape[2].overlap(obstacle[2])
                    if not hits:continue
                    key=obj.name+' <-> '+other.name
                    if key not in findings:findings[key]={'body':obj.name,'obstacle':other.name,'poses':0,'first_pose':[steering,tipping],'max_triangle_pairs':0}
                    entry=findings[key];entry['poses']+=1;entry['max_triangle_pairs']=max(entry['max_triangle_pairs'],len(hits))
            ram_shapes={}
            for kind,angle in [('hoist',tipping),('steering',steering)]:
                subset=[o for o in moving if ram_parts[o]['rig_role'].startswith(kind+'_')]
                ram_shapes.update(cached_geometry(ram_cache,(kind,angle),subset))
            solid={**fixed,**obstacles,**body_shapes,**ram_shapes}
            for obj,shape in ram_shapes.items():
                for other,obstacle in solid.items():
                    if other in ram_parts and ram_parts[other]==ram_parts[obj]:continue
                    if not overlap(shape,obstacle):continue
                    hits=shape[2].overlap(obstacle[2])
                    if not hits:continue
                    key=obj.name+' <-> '+other.name
                    if key not in ram_findings:ram_findings[key]={'ram_part':obj.name,'obstacle':other.name,'poses':0,'first_pose':[steering,tipping],'max_triangle_pairs':0}
                    entry=ram_findings[key];entry['poses']+=1;entry['max_triangle_pairs']=max(entry['max_triangle_pairs'],len(hits))
        if steering%15==0:print('AX40_CLEARANCE_PROGRESS',steering,poses,flush=True)
    pose(0,0)
    result={'pass':not findings and not ram_findings,'sampled_poses':poses,'steering_step_degrees':args.steering_step,'tip_step_degrees':args.tip_step,
            'scope':'evaluated surface intersections: tipping body vs front assembly, rear chassis rails and crossmembers, rear wheels, lamp assemblies and reflectors with mounts; barrels/glands/rods vs other cylinders and all non-ram parts. Excludes eyes/necks and intended same-cylinder contacts. No containment or full physical collision proof.',
            'body_min_z_m':min_z,'body_max_z_m':max_z,'findings':list(findings.values()),'ram_findings':list(ram_findings.values())}
    args.output.parent.mkdir(parents=True,exist_ok=True);args.output.write_text(json.dumps(result,indent=2)+'\n')
    print('AX40_CLEARANCE',json.dumps(result))
    if not result['pass']:raise RuntimeError('AX40 clearance sweep rejected')


if __name__=='__main__':run()
