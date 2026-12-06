"""Build the twin-installation patrol boat's reusable outboard in metres."""

from math import copysign, cos, pi, sin, tau
from pathlib import Path
import sys

import bmesh
import bpy

ROOT = Path(__file__).resolve().parents[1]


def material(name, color, metallic=0.0, roughness=.35):
    finish = bpy.data.materials.new(name)
    finish.diffuse_color = (*color, 1)
    finish.use_nodes = True
    shader = next(node for node in finish.node_tree.nodes if node.type == "BSDF_PRINCIPLED")
    shader.inputs["Base Color"].default_value = finish.diffuse_color
    shader.inputs["Metallic"].default_value = metallic
    shader.inputs["Roughness"].default_value = roughness
    return finish


def profile(name, rings, sides, exponent, finish):
    vertices = []
    for height, width, depth, center in rings:
        for index in range(sides):
            angle = tau * index / sides
            x, y = cos(angle), sin(angle)
            vertices.append((width * copysign(abs(x)**exponent, x),
                             center + depth * copysign(abs(y)**exponent, y), height))
    faces = [tuple(reversed(range(sides)))]
    for row in range(len(rings) - 1):
        for index in range(sides):
            a, b = row * sides + index, row * sides + (index + 1) % sides
            faces.append((a, b, b + sides, a + sides))
    faces.append(tuple(range(len(vertices) - sides, len(vertices))))
    data = bpy.data.meshes.new(name)
    data.from_pydata(vertices, [], faces)
    data.update()
    uv = data.uv_layers.new()
    for face in data.polygons:
        face.use_smooth = 0 < face.index < len(faces) - 1
        for corner, loop in enumerate(face.loop_indices):
            vertex = vertices[data.loops[loop].vertex_index]
            if face.use_smooth:
                row, column = divmod(face.index - 1, sides)
                u = (column + int(corner in (1, 2))) / sides
                v = (row + int(corner >= 2)) / (len(rings) - 1)
                uv.data[loop].uv = (u, .33 + .65 * v)
            else:
                center = .21 if face.index == 0 else .72
                uv.data[loop].uv = (center + vertex[0] * .7, .16 + vertex[1] * .33)
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    data.materials.append(finish)
    return obj


def fitting(name, location, size, bevel, finish):
    bpy.ops.mesh.primitive_cube_add(size=1, location=location)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(finish)
    modifier = obj.modifiers.new("Rounded edges", "BEVEL")
    modifier.width = bevel
    modifier.segments = 3
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    mesh = bmesh.new()
    mesh.from_mesh(obj.data)
    bmesh.ops.triangulate(mesh, faces=list(mesh.faces))
    mesh.to_mesh(obj.data)
    mesh.free()


def build_propeller(casing):
    axle_height = -.335
    shaft = profile("Torpedo gearcase", [
        (.065, .030, .034, 0), (.100, .061, .063, 0),
        (.195, .063, .063, 0), (.279, .052, .052, 0),
        (.330, .043, .043, 0),
    ], 24, 1, casing)
    shaft.rotation_euler.x = pi / 2
    shaft.location.z = axle_height

    steel = material("Satin propeller steel", (.51, .57, .60), .68, .28)
    hub = profile("Propeller hub", [
        (.302, .043, .043, 0), (.319, .054, .054, 0),
        (.391, .052, .052, 0), (.418, .039, .039, 0),
    ], 24, 1, steel)
    hub.rotation_euler.x = pi / 2
    hub.location.z = axle_height
    for index in range(3):
        blade = profile(f"Swept propeller blade {index + 1}", [
            (.039, .016, .009, .004), (.065, .030, .010, .001),
            (.097, .034, .008, -.005), (.125, .025, .006, -.010),
            (.144, .012, .004, -.015), (.149, .003, .002, -.016),
        ], 14, .72, steel)
        # Rake aft toward the tip and give the blade a pitched cross section.
        for vertex in blade.data.vertices:
            vertex.co.y += vertex.co.x * (.65 - vertex.co.z * 1.8)
            vertex.co.x -= (vertex.co.z - .039) * .32
        blade.location = (0, -.360, axle_height)
        blade.rotation_euler.y = index * tau / 3 + .28


def build():
    enamel = material("Slate enamel", (.052, .085, .116), .44, .29)
    casing = material("Anodized aluminum", (.15, .20, .22), .66, .32)
    seal = material("Rubber seal", (.021, .027, .031), 0, .74)
    accent = material("Satin trim", (.32, .39, .42), .57, .33)
    profile("Molded engine cover", [
        (.216, .213, .216, -.085), (.253, .246, .245, -.092),
        (.606, .258, .253, -.124), (.703, .229, .231, -.128),
        (.753, .171, .180, -.116),
    ], 24, .58, enamel)
    profile("Lower apron seal", [(.184, .212, .207, -.085), (.219, .215, .217, -.085)],
            24, .64, seal)
    profile("Tapered lower unit", [
        (-.476, .049, .066, -.126), (-.385, .070, .139, -.119),
        (-.075, .090, .139, -.103), (.116, .142, .168, -.085),
        (.187, .210, .204, -.085),
    ], 20, .78, casing)
    fitting("Transom bracket", (0, .121, .18), (.32, .24, .32), .023, casing)
    fitting("Anti-ventilation plate", (0, -.12, -.155), (.265, .337, .028), .012, casing)
    fitting("Inset upper intake", (0, -.378, .618), (.285, .035, .063), .016, seal)
    for side in (-1, 1):
        fitting(f"Cowling side trim {side}", (side * .243, -.13, .444),
                (.025, .213, .024), .009, accent)
    build_propeller(casing)


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build()
    arguments = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    target = Path(arguments[0]) if arguments else ROOT / "vehicles" / "PatrolOutboard.glb"
    bpy.ops.export_scene.gltf(
        filepath=str(target), export_format="GLB",
    )
