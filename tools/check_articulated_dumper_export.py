"""Isolated Blender QA of the AX40 GLB reimport, with the shared asset QA skill."""
import argparse
import json
from pathlib import Path
import sys
import bpy

parser=argparse.ArgumentParser()
parser.add_argument('--model',type=Path,required=True)
parser.add_argument('--qa-scripts',type=Path,required=True)
parser.add_argument('--output',type=Path,required=True)
args=parser.parse_args(sys.argv[sys.argv.index('--')+1:])
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
assert bpy.ops.import_scene.gltf(filepath=str(args.model))=={'FINISHED'}
sys.path.insert(0,str(args.qa_scripts))
import qa_check
result=qa_check.run(objects=[o.name for o in bpy.context.scene.objects if o.type=='MESH'],profile='game')
args.output.parent.mkdir(parents=True,exist_ok=True)
args.output.write_text(json.dumps(result,indent=2,default=str)+'\n')
print('AX40_REIMPORT',result['pass'],'meshes',len(result['objects']),'triangles',sum(v['tris'] for v in result['objects'].values()),'errors',result['errors'])
if not result['pass']:raise RuntimeError('AX40 reimport QA rejected')
