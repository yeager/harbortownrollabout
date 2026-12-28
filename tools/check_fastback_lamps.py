"""Run with Blender in background mode against the exported fastback."""
from pathlib import Path

import bpy
from mathutils import Vector


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/classic_fastback.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    body = next(part for part in parts if part.name == "Painted bodyshell")
    lamps = [part for part in parts if part.name.startswith("Rear combination lamp housing")]
    assert len(lamps) == 2, "Expected two rear housings"
    sides = set()
    for lamp in lamps:
        local = body.matrix_world.inverted() @ lamp.matrix_world
        corners = [local @ Vector(v) for v in lamp.bound_box]
        low, high = [Vector([op(p[k] for p in corners) for k in range(3)])
                     for op in (min, max)]
        sides.add(low.x > 0)
        # Exclude the bevels. The shell should cross the housing behind the lens.
        for i in range(1, 10):
            for j in range(1, 10):
                start = low.lerp(high, i / 10)
                start.z = low.lerp(high, j / 10).z
                start.y = high.y + .1
                hit, surface, _, _ = body.ray_cast(start, (0, -1, 0))
                assert hit and low.y <= surface.y <= high.y, (lamp.name, i, j, surface)
    assert len(sides) == 2, "Both lamps on the same side"
    print("Both rear housings intersect the shell at all 162 samples.")
    carriers = [part for part in parts if part.name.startswith("Fastback painted lamp carrier")]
    assert len(carriers) == 2
    for side in (-1,1):
        carrier = next(part for part in carriers if part.bound_box[0][0]*side > 0)
        local = carrier.matrix_world.inverted() @ body.matrix_world
        for height in (.492, .57, .61, .657, .70, .74):
            for column in range(-4,5):
                x = side*(.501+column*(.021 if height < .5 else .034))
                hit, surface, _, _ = body.ray_cast((x,-3,height), (0,1,0))
                assert hit
                # Both the front and back of the carrier must enclose the body skin.
                for direction in (-1,1):
                    hit, point, _, _ = carrier.ray_cast(local @ surface, (0,direction,0))
                    assert hit, (side, height, column, direction)
                    if direction < 0:
                        assert abs(point.y+2.114) < .001, point
    print("Both front carriers enclose the shell at 108 samples.")


if __name__ == "__main__":
    check()
