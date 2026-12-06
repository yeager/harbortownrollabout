"""Fit sewn trim panels to the existing Godot jacket mesh."""

from math import cos, sin, tau
from pathlib import Path
import sys

import bpy
import bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT / "tools"))
JACKET = ROOT / "characters" / "Jacket.obj"


def jacket_surface():
    vertices = []
    faces = []
    for line in JACKET.read_text().splitlines():
        if line.startswith("v "):
            x, y, z = map(float, line.split()[1:])
            vertices.append(Vector((x, -z, y)))
        elif line.startswith("f "):
            faces.append(tuple(int(index.split("/")[0]) - 1 for index in line.split()[1:]))
    return BVHTree.FromPolygons(vertices, faces)


def build(*, hem=False, reflector=False):
    shell = jacket_surface()
    columns, rows = (72, 8) if hem else (20, 4) if reflector else (24, 8)
    stride = columns + 1
    layer_count = stride * (rows + 1)
    vertices = []
    faces = []

    for offset in ((.0027, -.0008) if reflector else (.002, -.003)):
        for row in range(rows + 1):
            t = row / rows
            for column in range(stride):
                u = 2 * column / columns - 1
                if hem:
                    # Follow the shell around both hips, leaving a gap at the zip.
                    angle = .047 + (tau - .094) * column / columns
                    outward = Vector((sin(angle), cos(angle), 0))
                    bottom = -.343 + .008 * sin(angle)**2
                    top = bottom + .023 + .004 * sin(angle)**2
                    height = bottom + (top - bottom) * t
                    origin = outward + Vector((0,0,height))
                elif reflector:
                    x = u * (.082 - .003 * abs(2 * t - 1)**4)
                    height = -.233 + .010 * u**2 + .020 * t
                    outward = Vector((0, -1, 0))
                    origin = Vector((x, -1, height))
                else:
                    x = u * (.176 - .022 * t**4)
                    bottom = .165 + .032 * u**2
                    top = .310 - .033 * u**2
                    height = bottom + (top - bottom) * t
                    outward = Vector((0,-1,0))
                    origin = Vector((x,-1,height))
                hit, _, _, _ = shell.ray_cast(origin, -outward)
                if hit is None:
                    raise ValueError(f"Jacket trim missed the shell from {origin}")
                vertices.append(hit + outward * offset)

    for row in range(rows):
        for column in range(columns):
            a = row * stride + column
            quad = (a, a + 1, a + stride + 1, a + stride)
            faces.append(quad)
            faces.append(tuple(vertex + layer_count for vertex in reversed(quad)))

    edge = list(range(stride))
    edge.extend(row * stride + columns for row in range(1, rows + 1))
    edge.extend(rows * stride + column for column in reversed(range(columns)))
    edge.extend(row * stride for row in reversed(range(1, rows)))
    for a, b in zip(edge, edge[1:] + edge[:1]):
        faces.append((b, a, a + layer_count, b + layer_count))

    name = "HemBinding" if hem else "BackReflector" if reflector else "ShoulderYoke"
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    topology = bmesh.new()
    topology.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(topology, faces=list(topology.faces))
    topology.to_mesh(mesh)
    topology.free()
    mesh.update()

    uv = mesh.uv_layers.new()
    for polygon in mesh.polygons:
        polygon.use_smooth = polygon.index < rows * columns * 2
        for index in polygon.loop_indices:
            vertex = mesh.vertices[mesh.loops[index].vertex_index]
            if polygon.use_smooth:
                layer = vertex.index // layer_count
                if hem or reflector:
                    row, column = divmod(vertex.index % layer_count, stride)
                    uv.data[index].uv = (.03 + layer*.5 + .44*column/columns, .10+.87*row/rows)
                else:
                    uv.data[index].uv = (.03 + layer*.5 + .44*(vertex.co.x+.18)/.36,
                                         .10 + .87*(vertex.co.z-.14)/.17)
            else:
                edge_index = polygon.index - rows * columns * 2
                along = vertex.index % layer_count == edge[(edge_index + 1) % len(edge)]
                uv.data[index].uv = ((edge_index + along) / len(edge),
                                     .025 if vertex.index >= layer_count else 0)

    panel = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(panel)
    fabric = bpy.data.materials.new("M_ReflectiveTrim" if reflector else "M_ShoulderTwill")
    if reflector:
        fabric.use_nodes = True
        finish = next(node for node in fabric.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
        finish.inputs["Base Color"].default_value = (.58, .62, .66, 1)
        finish.inputs["Metallic"].default_value = .18
        finish.inputs["Roughness"].default_value = .36
    else:
        fabric.diffuse_color = (.10, .17, .22, 1)
    panel.data.materials.append(fabric)
    return panel


def build_chin_guard():
    from build_vehicles import material, profile_loft

    # The flap folds back into the collar above the existing zipper slider.
    rings = []
    for z, left, right, depth in (
        (.287,.019,.039,.106),(.295,.014,.042,.105),(.305,.004,.046,.102),
        (.314,-.009,.048,.098),(.322,-.012,.045,.093),(.329,-.006,.038,.090),
        (.333,.005,.028,.088),
    ):
        rings.append([(x,depth + offset,z) for x,offset in (
            (left,-.002),(right,-.009),(right+.002,-.004),(right-.003,.001),
            (left+.003,.007),(left-.001,.003)
        )])
    fabric = material("Brushed chin guard twill", (.092,.144,.171), .0,.89)
    return profile_loft("ChinGuard",rings,fabric,None,unwrap=True)


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build()
    build(hem=True)
    build_chin_guard()
    build(reflector=True)
    bpy.ops.export_scene.gltf(
        filepath=str(ROOT / "characters" / "JacketYoke.glb"), export_format="GLB",
    )
