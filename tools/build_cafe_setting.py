"""Bake the two-seat shopping centre cafe setting with Bob and Blender."""
from pathlib import Path
import sys

import bpy
from mathutils.bvhtree import BVHTree

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def verify_contacts(path):
    """Check that the exported chair frames, backs and seats are supported."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    bpy.context.view_layer.objects.active = next(o for o in bpy.context.scene.objects if o.type == "MESH")
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=.000001)
    bpy.ops.mesh.separate(type="LOOSE")
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.view_layer.update()
    trees = []
    supported = set()
    for part in bpy.context.scene.objects:
        if part.type != "MESH":
            continue
        vertices = [part.matrix_world @ v.co for v in part.data.vertices]
        bottom = min(v.z for v in vertices)
        assert bottom >= -.0001
        if bottom < .0001:
            supported.add(len(trees))
        trees.append(BVHTree.FromPolygons(vertices, [list(face.vertices) for face in part.data.polygons]))
    assert len(trees) == 22 and len(supported) == 9
    while len(supported) < len(trees):
        linked = {i for i, tree in enumerate(trees) if i not in supported
                  and any(tree.overlap(trees[j]) for j in supported)}
        assert linked, "Furniture contains a disconnected part"
        supported.update(linked)


if __name__ == "__main__":
    setting = import_assembly("cafe_setting.bob", "Base", 22, {})
    setting.name = "Cafe table and chairs"
    assert len(setting.data.materials) == 3
    save_assembly(setting, "CafeSetting", "cafe_setting.glb")
    verify_contacts(Path(__file__).resolve().parents[1] / "environment/cafe_setting.glb")
