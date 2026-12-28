"""Combine the Bob cabinet with the rolling chassis. The drawer fronts face -Y."""
import sys
import bpy
from mathutils import Vector

source, output = sys.argv[-2:]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=source)
body = next(o for o in bpy.context.scene.objects if o.type == 'MESH')
red = body.active_material


def finish(name, rgb, rough, metallic):
    material = bpy.data.materials.new(name)
    material.use_nodes = True
    material.use_backface_culling = True
    inputs = material.node_tree.nodes.get('Principled BSDF').inputs
    inputs['Base Color'].default_value = (*rgb, 1)
    inputs['Roughness'].default_value = rough
    inputs['Metallic'].default_value = metallic
    return material


black = finish("Tread and mat", (.022, .027, .031), .83, 0)
steel = finish("Satin metal", (.45, .49, .53), .32, .62)
frame = finish("Coated steel", (.058, .078, .094), .45, .24)


def box(center, size, material):
    bpy.ops.mesh.primitive_cube_add(size=1, location=center)
    part = bpy.context.object
    for v in part.data.vertices:
        v.co = [a*b for a, b in zip(v.co, size)]
    part.data.materials.append(material)


def pin(a, b, radius, material, sides=12):
    a, b = Vector(a), Vector(b)
    bpy.ops.mesh.primitive_cylinder_add(vertices=sides, radius=radius, depth=(a-b).length,
        location=(a+b)/2, rotation=(b-a).to_track_quat('Z', 'Y').to_euler())
    part = bpy.context.object
    part.data.materials.append(material)
    for face in part.data.polygons:
        face.use_smooth = len(face.vertices) == 4


# Recessed drawer bank with a deep bottom drawer.
box((0,-.272,0), (.795,.012,.787), frame)
for bottom, top in [(-.381,-.165),(-.155,-.003),(.007,.129),(.139,.252),(.262,.375)]:
    box((0,-.285,(bottom+top)/2), (.765,.018,top-bottom), red)
    box((0,-.300,top-.021), (.713,.018,.032), frame)
    box((0,-.311,top-.014), (.716,.019,.013), steel)
box((0,0,.443), (.922,.586,.038), frame)
box((0,0,.465), (.867,.541,.012), black)
for side in [-1,1]:
    box((side*.447,0,.471), (.018,.575,.025), frame)
    box((0,side*.282,.469), (.877,.016,.028), frame)
    box((-.458,side*.189,.33), (.065,.037,.039), steel)
pin((-.487,-.21,.33),(-.487,.21,.33),.017,black)

for x in [-.342,.342]:
    for y in [-.192,.192]:
        box((x,y,-.436), (.092,.11,.022), frame)
        pin((x-.023,y,-.515),(x+.023,y,-.515),.065,black,16)
        for side in [-1,1]:
            box((x+side*.029,y,-.484), (.014,.044,.093), steel)
        pin((x-.041,y,-.515),(x+.041,y,-.515),.012,frame)

bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
body.name = 'Recovery tool trolley'
bpy.ops.object.mode_set(mode="EDIT")
bpy.ops.mesh.select_all(action="SELECT")
bpy.ops.mesh.remove_doubles(threshold=.00001)
bpy.ops.mesh.quads_convert_to_tris(quad_method="BEAUTY", ngon_method="BEAUTY")
bpy.ops.uv.smart_project(island_margin=.003)
bpy.ops.object.mode_set(mode="OBJECT")
bpy.ops.export_scene.gltf(filepath=output, export_format='GLB', export_yup=True)
