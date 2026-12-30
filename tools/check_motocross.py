"""Check the motorcycle's rolling radii and its mudguard clearance through full lock."""
from math import radians
from pathlib import Path

import bpy
from mathutils.bvhtree import BVHTree


def surface(part):
    return BVHTree.FromPolygons([part.matrix_world @ v.co for v in part.data.vertices],
                                [tuple(p.vertices) for p in part.data.polygons])


def check():
    bpy.context.view_layer.update()
    objects = bpy.data.objects
    fork = objects["Harly fork"]
    shroud = objects["Fork protection"]
    wheels = [p for p in objects if p.type == "MESH" and p.name.startswith("Road tire")]
    assert len(wheels) == 2
    front = next(p for p in wheels if p in fork.children_recursive)
    rear = next(p for p in wheels if p != front)
    static = [(p,surface(p)) for p in objects if p.type == "MESH"
              and p not in fork.children_recursive and p != rear]
    for wheel,radius in [(front,.355),(rear,.334)]:
        heights = [(wheel.matrix_world @ v.co).z for v in wheel.data.vertices]
        assert abs(min(heights)) < .0001 and abs(max(heights)-2*radius) < .0001
    rear_tree = surface(rear)
    for part,tree in static:
        # The hub, axle ends and brake rotor share mounts with the swingarm.
        for face,_ in rear_tree.overlap(tree):
            for corner in rear.data.polygons[face].vertices:
                assert rear.data.vertices[corner].co.yz.length < .14, part.name
    for degree in range(-34,35):
        fork.rotation_euler.z = radians(degree)
        bpy.context.view_layer.update()
        for moving in [front,shroud]:
            tree = surface(moving)
            for part,fixed in static:
                assert not tree.overlap(fixed), (degree,moving.name,part.name)
    print("Both tyres grounded. Front tyre and guard clear at 69 steering angles.")


root = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(root / "source_blender/motocross.blend"))
check()
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(root / "vehicles/motocross.glb"))
check()
