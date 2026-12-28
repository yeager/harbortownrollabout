"""Check the sports sedan export in background Blender."""
from pathlib import Path

import bpy


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/sport_sedan.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    shell = next(part for part in parts if part.name == "Painted bodyshell")
    gaps = [part for part in parts if part.name.startswith("Sports sedan door shut line")]
    assert len(gaps) == 2
    sides = set()
    for gap in gaps:
        local = shell.matrix_world.inverted() @ gap.matrix_world
        points = [local @ v.co for v in gap.data.vertices]
        side = 1 if points[0].x > 0 else -1
        sides.add(side)
        assert len(gap.data.polygons) <= 192
        # Both vertical edges must reach the window and sill.
        for y in (-.831, .351):
            for z in (.90, .364):
                assert any(abs(p.y-y) < .07 and abs(p.z-z) < .01 for p in points)
        offsets = []
        for face in gap.data.polygons:
            p = local @ face.center
            hit, surface, normal, _ = shell.ray_cast((side*1.1, p.y, p.z), (-side, 0, 0))
            assert hit, p
            offsets.append((p-surface).dot(normal))
        assert -.002 < min(offsets) < 0 < max(offsets) < .0055
    assert sides == {-1, 1}
    print("Both sports sedan seams fit the panels from window to sill.")


if __name__ == "__main__":
    check()
