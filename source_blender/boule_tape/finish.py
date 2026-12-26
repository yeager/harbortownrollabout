import bpy
from pathlib import Path
D=Path(__file__).resolve().parent
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(D/'tape.glb'))
for ob in list(bpy.context.scene.objects):
 if ob.type in ('LIGHT','CAMERA'): bpy.data.objects.remove(ob,do_unlink=True)
def material(name,color,metal=0):
 m=bpy.data.materials.new(name); m.diffuse_color=(*color,1); m.use_nodes=True; b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value=(*color,1); b.inputs['Metallic'].default_value=metal; b.inputs['Roughness'].default_value=.55; return m
yellow=material('Safety yellow reel',(.78,.52,.06)); dark=material('Black axle',(.07,.08,.08)); steel=material('Steel tape end',(.50,.54,.56),.6)
for ob in bpy.data.objects:
 if ob.type=='MESH' and ob.name.startswith('Tick'):
  ob.data.materials.clear(); ob.data.materials.append(dark)
for name,r,depth,z,mat in [('Reel flange front',.105,.012,.026,yellow),('Reel flange rear',.105,.012,-.026,yellow),('Reel centre',.065,.044,0,dark),('Axle pin',.018,.056,0,steel)]:
 bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=r,depth=depth,location=(0,.118,z)); ob=bpy.context.object; ob.name=name; ob.data.materials.append(mat)
for name,loc,scale,mat in [('Tape tail',(0,-.013,.028),(.014,.106,.002),steel),('Tape tip',(0,-.069,.028),(.038,.008,.003),steel)]:
 bpy.ops.mesh.primitive_cube_add(size=1,location=loc); ob=bpy.context.object; ob.name=name; ob.dimensions=scale; bpy.ops.object.transform_apply(location=False,rotation=False,scale=True); ob.data.materials.append(mat)
for mat in {o.data.materials[0] for o in bpy.data.objects if o.type=='MESH'}:
 group=[o for o in bpy.data.objects if o.type=='MESH' and o.data.materials[0]==mat]
 if len(group)>1:
  bpy.ops.object.select_all(action='DESELECT')
  for o in group:o.select_set(True)
  bpy.context.view_layer.objects.active=group[0]; bpy.ops.object.join()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.file.pack_all(); bpy.ops.wm.save_as_mainfile(filepath=str(D/'tape.blend'))
bpy.ops.export_scene.gltf(filepath=str(D/'boule_tape.glb'),export_format='GLB',export_apply=True)
