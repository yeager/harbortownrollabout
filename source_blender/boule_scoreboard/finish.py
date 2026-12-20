import bpy
from pathlib import Path
D=Path(__file__).resolve().parent
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(D/'score.glb'))
for ob in list(bpy.context.scene.objects):
    if ob.type in ('LIGHT','CAMERA'): bpy.data.objects.remove(ob,do_unlink=True)
mesh=bpy.data.meshes.new('Scale quad'); mesh.from_pydata([(-.29,1.235,.019),(.29,1.235,.019),(.29,1.465,.019),(-.29,1.465,.019)],[],[(0,1,2,3)]); mesh.update()
uv=mesh.uv_layers.new(name='Scale UV'); coords=((0,0),(1,0),(1,1),(0,1))
for poly in mesh.polygons:
 for li in poly.loop_indices: uv.data[li].uv=coords[mesh.loops[li].vertex_index]
mat=bpy.data.materials.new('Score numerals'); mat.use_nodes=True
nodes=mat.node_tree.nodes; bsdf=nodes.get('Principled BSDF'); tex=nodes.new('ShaderNodeTexImage'); tex.image=bpy.data.images.load(str(D/'score-scale.png')); mat.node_tree.links.new(tex.outputs['Color'],bsdf.inputs['Base Color']); mat.node_tree.links.new(tex.outputs['Alpha'],bsdf.inputs['Alpha']); mat.surface_render_method='DITHERED'
mesh.materials.append(mat); ob=bpy.data.objects.new('Score scale',mesh); bpy.context.collection.objects.link(ob)
from mathutils import Matrix
from math import pi
for obj in bpy.context.scene.objects:
    if obj.type=='MESH': obj.matrix_world = Matrix.Rotation(pi/2,4,'X') @ obj.matrix_world
# Group shared finishes into four draw surfaces.
objects={o.name:o for o in bpy.context.scene.objects if o.type=='MESH'}
for group in [('Frame','Post','Foot'),('LeftRail','RightRail'),('LeftSlider','RightSlider')]:
    main=objects[group[0]]; material=main.data.materials[0]
    for name in group[1:]:
        ob=objects[name]; ob.data.materials.clear(); ob.data.materials.append(material)
    bpy.ops.object.select_all(action='DESELECT')
    for name in group: objects[name].select_set(True)
    bpy.context.view_layer.objects.active=main
    bpy.ops.object.join()
bpy.ops.file.pack_all()
bpy.ops.wm.save_as_mainfile(filepath=str(D/'score.blend'))
bpy.ops.export_scene.gltf(filepath=str(D/'score-final.glb'),export_format='GLB',export_apply=True)
