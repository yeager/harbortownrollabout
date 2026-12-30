"""Build the three street meshes from the local metre-scale Tripo rest rigs."""

import sys
from pathlib import Path

import bpy
from mathutils import Matrix


def export_street(source, destination):
    bpy.ops.wm.open_mainfile(filepath=str(source), use_scripts=False)
    (body,) = (obj for obj in bpy.context.scene.objects if obj.type == "MESH" and obj.find_armature())
    if body.matrix_world != Matrix.Identity(4):
        raise ValueError(f"{source} must contain a rigged mesh with applied transforms")
    bpy.context.view_layer.objects.active = body
    body.select_set(True)
    group = body.vertex_groups.new(name="Street reduction")
    name = group.name
    head = body.dimensions.z - 0.24
    for vertex in body.data.vertices:
        x, _, z = vertex.co
        # Keep the lowest contacts and favour the face and hanging hands.
        weight = 0.88 if z > head or (abs(x) > 0.21 and z < 1.02) else 1.0
        group.add([vertex.index], 0.0 if z < 0.001 else weight, "REPLACE")

    modifier = body.modifiers.new("Street", "DECIMATE")
    bpy.ops.object.modifier_move_to_index(modifier=modifier.name, index=0)
    modifier.ratio = 0.18
    modifier.vertex_group = name
    modifier.vertex_group_factor = 0.25
    bpy.ops.object.modifier_apply(modifier=modifier.name)
    body.vertex_groups.remove(body.vertex_groups[name])
    bpy.ops.export_scene.gltf(
        filepath=str(destination), export_format="GLB", export_animations=False
    )


if __name__ == "__main__":
    models, output = (Path(arg).resolve() for arg in sys.argv[sys.argv.index("--") + 1:])
    output.mkdir()
    for coat in ("Blue", "Green", "Rust"):
        export_street(models / f"{coat}-rest.blend", output / f"{coat}-rest.glb")
