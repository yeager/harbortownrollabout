"""Check the classic estate cargo trim in the Blender generator and delivered GLB."""
from pathlib import Path

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def check(parts):
    cabin = next(p for p in parts if p.name == "Cabin")
    inverse = cabin.matrix_world.inverted()
    glass = BVHTree.FromPolygons([v.co for v in cabin.data.vertices],
                                 [f.vertices[:] for f in cabin.data.polygons if f.material_index == 1])
    sides = set()
    gaps = []
    for part in parts:
        if not part.name.startswith("Estate inner wheel arch trim"):
            continue
        local = inverse @ part.matrix_world
        vertices = [local @ v.co for v in part.data.vertices]
        trim = BVHTree.FromPolygons(vertices, [f.vertices[:] for f in part.data.polygons])
        assert not trim.overlap(glass), part.name
        side = 1 if vertices[0].x > 0 else -1
        sides.add(side)
        assert min(v.z for v in vertices) < 1.025 and max(v.z for v in vertices) > 1.15
        for v in vertices:
            hit = glass.ray_cast(Vector((side*1.1, v.y, v.z)), Vector((-side, 0, 0)))[0]
            assert hit is not None, v
            gaps.append(side*(hit.x-v.x))
    assert len(sides) == 2 and min(gaps) > .010, min(gaps)
    print("Both cargo panels clear the glass. Minimum sampled clearance %.1f mm." % (1000*min(gaps)))


if __name__ == "__main__":
    if bpy.data.filepath:
        check(bpy.context.scene.objects)
    else:
        path = Path(__file__).resolve().parents[1] / "vehicles/classic_estate.glb"
        bpy.ops.import_scene.gltf(filepath=str(path))
        check(bpy.context.selected_objects)
