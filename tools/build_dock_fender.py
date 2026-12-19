"""Pontoon P-profile fender. Run blender -b --factory-startup -P tools/build_dock_fender.py."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, clear, export, mat


def build():
    clear()
    root = bpy.data.objects.new("Dock bumper", None)
    bpy.context.collection.objects.link(root)
    # X is shoreward, Z up. The flat back meets the rubbing strip, and
    # the lip rests on the deck while clearing the adjacent splice plates.
    outer = [(.0125,.006), (.0125,.150), (.0125,.185), (.055,.185),
             (.059,.189), (.059,.195), (.055,.199), (.004,.199),
             (-.002,.195), (-.004,.172)]
    inner = [(-.001,.023), (-.001,.140), (-.001,.155), (-.006,.155)]
    for i in range(1, 13):
        angle = tau*i/24
        outer.append((-.004-.076*sin(angle), .089+.083*cos(angle)))
        inner.append((-.006-.060*sin(angle), .089+.066*cos(angle)))
    # Triangulate the P-shaped end around the open channel, keeping
    # the flat fixing lip separate from the curved contact surface.
    n = len(outer)
    stride = n+len(inner)
    vertices = [(x,y,z) for y in (-.20,.20) for x,z in outer+inner]
    faces = []
    end = [(0,1,n+1,n), (1,2,n+2,n+1), (2,3,4,5,6,7), (2,7,8,9,n+3,n+2)]
    for j in range(9,n):
        k = (j+1) % n
        end.append((j,k,k+n-6 if k else n,j+n-6))
    for face in end:
        faces.extend([face, tuple(i+stride for i in reversed(face))])
    curved = []
    for j in range(stride):
        k = j+1 if j not in (n-1,stride-1) else (0 if j == n-1 else n)
        if 9 <= j < n-1 or n+3 <= j < stride-1:
            curved.append(len(faces))
        face = (j,j+stride,k+stride,k)
        faces.append(face if j < n else tuple(reversed(face)))
    rubber_count = len(vertices)
    for y in (-.15,0,.15):
        start = len(vertices)
        for radius, z in [(.008,.195), (.008,.201), (.005,.203)]:
            for j in range(8):
                angle = tau*j/8
                vertices.append((.042+radius*cos(angle), y+radius*sin(angle), z))
        for j in range(8):
            for row in (0,8):
                a, b = start+row+j, start+row+(j+1) % 8
                faces.append((a,b,b+8,a+8))
        for j in range(1,7):
            faces.extend([(start,start+j+1,start+j), (start+16,start+16+j,start+17+j)])

    mesh = bpy.data.meshes.new("Pontoon fender")
    mesh.from_pydata(vertices, [], faces)
    finish = mat("Marine bumper", (.031,.041,.046), rough=.69)
    mesh.materials.append(finish)
    colors = mesh.color_attributes.new(name="Rubber and hardware", type="FLOAT_COLOR", domain="POINT")
    for j, color in enumerate(colors.data):
        color.color = (.031,.041,.046,1) if j < rubber_count else (.43,.49,.52,1)
    shader = finish.node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = colors.name
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])
    for face in mesh.polygons:
        face.use_smooth = face.index in curved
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
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"DockFender.blend"))
    export(root, str(Path(OUT)/"dock_fender.glb"))


if __name__ == "__main__":
    build()
