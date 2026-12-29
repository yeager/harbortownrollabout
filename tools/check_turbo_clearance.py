"""Run with blender -b --factory-startup --python-exit-code 1 -P tools/check_turbo_clearance.py."""

import math
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix
from mathutils.bvhtree import BVHTree


def tree(obj, transform):
    return BVHTree.FromPolygons(
        [transform @ vertex.co for vertex in obj.data.vertices],
        [tuple(face.vertices) for face in obj.data.polygons],
    )


def main():
    if not bpy.app.background:
        raise RuntimeError("Run this check in a separate background Blender process.")
    path = Path(__file__).resolve().parents[1] / "vehicles/porsje_911_turbo86.glb"
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(path))
    objects = bpy.data.objects
    shell = objects["Pressed coupe body"]
    carpet = objects["Turbo carpet floor"]
    obstacles = [(obj.name, tree(obj, obj.matrix_world)) for obj in (shell, carpet)]
    tyres = [obj for obj in objects if obj.name.startswith("Road tire") and obj.matrix_world.translation.y < 0]
    assert len(tyres) == 2
    for tyre in tyres:
        center = tyre.matrix_world.translation
        for degrees in range(-33, 34):
            turn = Matrix.Rotation(math.radians(degrees), 4, "Z")
            pose = Matrix.Translation(center) @ turn @ Matrix.Translation(-center) @ tyre.matrix_world
            wheel = tree(tyre, pose)
            for name, obstacle in obstacles:
                assert not wheel.overlap(obstacle), f"{tyre.name} hits {name} at {degrees} degrees"

    # The glass and paint share an upper seam. Only the bottom and end caps are open.
    canopy = objects["Curved roof and glazing"]
    mesh = bmesh.new()
    mesh.from_mesh(canopy.data)
    bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=1e-6)
    assert len({face.material_index for face in mesh.faces}) == 2
    for edge in mesh.edges:
        if not edge.is_manifold:
            assert max((canopy.matrix_world @ v.co).z for v in edge.verts) < .83, "Open upper canopy"
    mesh.free()
    print("Both front tyres cleared the shell and carpet at 67 angles. Upper canopy seam closed.")


if __name__ == "__main__":
    main()
