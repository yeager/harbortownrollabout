"""Run in background Blender against the exported sports sedan."""
from pathlib import Path

import bpy
from mathutils import Vector


def check_lamp_seats(parts):
    def bounds(name):
        spans = []
        for obj in parts:
            if obj.name.split(".")[0] == name:
                xs = [(obj.matrix_world @ v.co).x for v in obj.data.vertices]
                spans.append((min(xs), max(xs)))
        assert len(spans) == 4, name
        return sorted(spans)

    seats = bounds("Lamp rubber seat")
    rings = bounds("Headlight retaining ring")
    lenses = bounds("Headlight")
    for left, right in ((0, 1), (2, 3)):
        gap = seats[right][0] - seats[left][1]
        assert .019 < gap < .021, gap
    for seat, ring, lens in zip(seats, rings, lenses):
        for edge, sign in ((0, 1), (1, -1)):
            assert .003 < sign * (ring[edge] - seat[edge]) < .005
            assert .002 < sign * (lens[edge] - ring[edge]) < .004
    print("Both headlight pairs have separated seats and thin concentric trim.")


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/sport_sedan.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    check_lamp_seats(parts)
    bumper = next(part for part in parts if part.name == "Bumper")
    assert len(bumper.data.polygons) <= 188
    for side in (-1, 1):
        depths = []
        for x in (.65, .75, .81, .84, .865):
            hit, surface, _, _ = bumper.ray_cast((side*x, -3, .35), (0, 1, 0))
            assert hit
            depths.append(surface.y)
        assert all(a < b for a, b in zip(depths, depths[1:])), depths
    for prefix in ("Front brake cooling duct", "Front amber indicator"):
        fixtures = [p for p in parts if p.name.startswith(prefix)]
        assert len(fixtures) == 2
        for part in fixtures:
            local = bumper.matrix_world.inverted() @ part.matrix_world
            bounds = [local @ Vector(v) for v in part.bound_box]
            front, back = min(v.y for v in bounds), max(v.y for v in bounds)
            center = local.translation
            for dx in (-.10, 0, .10):
                for dz in (-.018, 0, .018):
                    origin = (center.x+dx, -3, center.z+dz)
                    hit, surface, _, _ = bumper.ray_cast(origin, (0, 1, 0))
                    if prefix == "Front amber indicator":
                        assert not hit, origin
                    else:
                        assert hit and front < surface.y < back, (origin, surface.y)
    print("Both corners sweep back, both ducts overlap and both indicators clear the bumper.")


if __name__ == "__main__":
    check()
