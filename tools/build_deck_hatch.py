"""Shared foredeck hatch. Run blender -b --factory-startup -P tools/build_deck_hatch.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Marine hardware", None)
    bpy.context.collection.objects.link(root)
    vertices, faces, pigments = [], [], []
    alloy = (.48, .54, .56)
    rubber = (.015, .020, .024)
    smoke = (.058, .097, .120)
    graphite = (.045, .052, .055)

    def loft(rows, colors):
        """Join closed, counterclockwise rings, listed from bottom to top."""
        start = len(vertices)
        count = len(rows[0])
        for row in rows:
            vertices.extend(row)
        top = start + (len(rows)-1)*count
        faces.extend([tuple(reversed(range(start, start+count))), tuple(range(top, top+count))])
        pigments.extend([colors[0], colors[-1]])
        for i, color in enumerate(colors[:-1]):
            offset = start + i*count
            for j in range(count):
                a, b = offset+j, offset+(j+1) % count
                faces.append((a, b, b+count, a+count))
                pigments.append(color)

    def rounded(x, y, w, h, radius, z, segments=4):
        return [(x+sx*(w-radius)+radius*cos(t), y+sy*(h-radius)+radius*sin(t), z)
                for k, (sx, sy) in enumerate([(1,1), (-1,1), (-1,-1), (1,-1)])
                for j in range(segments+1) for t in [(k+j/segments)*tau/4]]

    # Follow the outer extrusion up and over the seal into the smoked insert.
    profile = [(0, 0), (0, .012), (.004, .022), (.012, .029), (.021, .029),
               (.023, .025), (.031, .025), (.033, .027), (.038, .029)]
    loft([rounded(0, 0, .285-d, .230-d, .074-d, z) for d,z in profile],
         [alloy]*5 + [rubber]*2 + [smoke]*2)

    for side in (-1, 1):
        y = side*.127
        loft([rounded(.241, y, w, h, .009, z, 2)
              for w,h,z in [(.036,.039,.020), (.036,.039,.039), (.031,.034,.044)]],
             [graphite, graphite, graphite])
        # Barrel axis runs across the boat.
        loft([[(.273+r*cos(tau*j/10), y-u, .038+r*sin(tau*j/10)) for j in range(10)]
              for u,r in [(-.047,.009), (-.044,.013), (.044,.013), (.047,.009)]],
             [graphite, alloy, graphite, graphite])
        loft([[(-.198+r*cos(tau*j/12), y+r*sin(tau*j/12), z) for j in range(12)]
              for z,r in [(.026,.028), (.037,.028), (.043,.022)]],
             [rubber, graphite, graphite])
        loft([rounded(-.198, y-.024*side, w, h, .010, z, 2)
              for w,h,z in [(.018,.045,.040), (.018,.045,.052), (.014,.041,.056)]],
             [graphite, (.14,.16,.17), (.09,.106,.112)])

    mesh = bpy.data.meshes.new("Deck hatch")
    mesh.from_pydata(vertices, [], faces)
    finish = mat("Satin hatch", alloy, metallic=.35, rough=.30)
    mesh.materials.append(finish)
    colors = mesh.color_attributes.new(name="Finish", type="FLOAT_COLOR", domain="CORNER")
    for face, color in zip(mesh.polygons, pigments, strict=True):
        for index in face.loop_indices:
            colors.data[index].color = (*color, 1)
    shader = finish.node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = colors.name
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])
    obj = bpy.data.objects.new(mesh.name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = root
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris(ngon_method="CLIP")
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"DeckHatch.blend"))
    export(root, str(Path(OUT)/"deck_hatch.glb"))


if __name__ == "__main__":
    build()
