"""Birthday cake garnish. Run blender -b --factory-startup -P tools/build_cake_raspberries.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Birthday cake garnish", None)
    bpy.context.collection.objects.link(root)
    vertices, faces = [], []

    # Four angular samples per drupelet, with successive rows staggered.
    # Return the skin into the stem cavity, keeping a solid underside.
    columns = 24
    vertices.append((0, 0, 0))
    tones = [.3]
    profile = (  # radius, height, radial swell, vertical swell
        (.006, 0, 0, 0),
        (.009, .0025, .0008, 0),
        (.009, .0045, 0, 0),
        (.010, .007, -.0009, 0),
        (.0095, .009, 0, 0),
        (.010, .011, .0008, .0005),
        (.007, .0135, .0004, .0005),
        (.0045, .012, -.0004, .0003),
        (.003, .007, 0, 0),
    )
    for row, (radius, height, swell, rise) in enumerate(profile):
        for j in range(columns):
            angle = tau*j/columns
            lobe = cos(6*angle)
            r = radius+swell*lobe
            vertices.append((r*cos(angle), r*sin(angle), height+rise*lobe))
            # Darker recesses keep the small fruit legible in direct light.
            tones.append((.3, .72, .46, .74, .52, .78, .82, .40, .15)[row]
                         + swell*lobe*300)
            a = 1+row*columns+j
            b = 1+row*columns+(j+1) % columns
            if row:
                faces.append((a-columns, b-columns, b, a))
            else:
                faces.append((0, b, a))
    floor = len(vertices)
    vertices.append((0, 0, .006))
    tones.append(.1)
    for j in range(columns):
        faces.append((floor-columns+j, floor-columns+(j+1) % columns, floor))

    mesh = bpy.data.meshes.new("Raspberry")
    mesh.from_pydata(vertices, [], faces)
    mesh.materials.append(mat("Fresh raspberry", (.53, .011, .036), rough=.47))
    colors = mesh.color_attributes.new(name="Fruit pigment", type="FLOAT_COLOR", domain="POINT")
    for color, tone in zip(colors.data, tones):
        color.color = (.69*tone, .014*tone, .043*tone, 1)
    shader = mesh.materials[0].node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = colors.name
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])
    for face in mesh.polygons:
        face.use_smooth = True
    fruit = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(fruit)
    fruit.parent = root
    fruit.select_set(True)
    bpy.context.view_layer.objects.active = fruit
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"CakeRaspberries.blend"))
    export(root, str(Path(OUT)/"cake_raspberries.glb"))


if __name__ == "__main__":
    build()
