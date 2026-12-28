"""Run with Blender in background mode against the exported fastback."""
from pathlib import Path

import bpy
from mathutils import Vector


def check_roof(cabin):
    # Compare geometric edges across split normals on the roof and side panes.
    roof, sides = set(), set()
    for face in cabin.data.polygons:
        if face.normal.z > .7:
            edges = roof
        elif abs(face.normal.x) > .7:
            edges = sides
        else:
            continue
        for a, b in face.edge_keys:
            pair = tuple(sorted(tuple(round(v, 5) for v in cabin.data.vertices[i].co)
                                for i in (a, b)))
            edges.add(pair)
    for sign in (-1, 1):
        rail = [edge for edge in roof & sides
                if all(x*sign > .5 and -.49 <= y <= 1.09 and z >= 1.18 for x, y, z in edge)]
        points = sorted({(y, z) for edge in rail for _, y, z in edge})
        assert len(rail) >= 16 and len(points) == len(rail)+1, (sign, points)
        assert points[0] == (-.49, 1.345) and points[-1] == (1.09, 1.185)
        slopes = [(b[1]-a[1])/(b[0]-a[0]) for a, b in zip(points, points[1:])]
        assert all(0 < a-b < .10 for a, b in zip(slopes, slopes[1:])), slopes
    print("Both roof edges match the curved side panels from windscreen to rear glass.")


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/classic_fastback.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    check_roof(next(part for part in parts if part.name == "Cabin"))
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
