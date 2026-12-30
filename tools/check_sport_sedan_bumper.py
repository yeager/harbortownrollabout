"""Run in background Blender against the exported sports sedan."""
from pathlib import Path

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree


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


def check_windscreen(parts):
    cabin = next(obj for obj in parts if obj.name == "Cabin")
    seals = [obj for obj in parts if obj.name.startswith("Windscreen gasket")]
    assert len(seals) == 2
    normal = Vector((0, -.65, .76)).normalized()
    for seal in seals:
        assert len(seal.data.polygons) <= 216
        points = [seal.matrix_world @ vertex.co for vertex in seal.data.vertices]
        xs = sorted({round(p.x, 5) for p in points})
        assert len(xs) == 11

        for x in xs:
            column = [p for p in points if abs(p.x-x) < .00001]
            center = sum(column, Vector()) / len(column)
            # Offset the ray slightly inwards to avoid missing the outer glass edge.
            center.x *= .999
            origin = center + normal * .05
            hit, surface, _, face = cabin.ray_cast(cabin.matrix_world.inverted() @ origin,
                                                   -normal, distance=.10)
            assert hit, center
            slot = cabin.data.polygons[face].material_index
            assert cabin.data.materials[slot].name.startswith(("Laminated", "Blue-green"))
            offsets = [(p - cabin.matrix_world @ surface).dot(normal) for p in column]
            assert -.002 < min(offsets) < 0 and .012 < max(offsets) < .015, offsets
    def triangles(part):
        vertices = [part.matrix_world @ v.co for v in part.data.vertices]
        return BVHTree.FromPolygons(vertices, [face.vertices[:] for face in part.data.polygons])

    body = triangles(next(obj for obj in parts if obj.name == "Painted bodyshell"))
    lower = triangles(min(seals, key=lambda obj: min(v.co.z for v in obj.data.vertices)))
    arms = [triangles(obj) for obj in parts if obj.name.startswith("Wiper arm")]
    blades = [triangles(obj) for obj in parts if obj.name.startswith("Wiper blade")]
    assert len(arms) == len(blades) == 2
    for trim in [lower, *arms, *blades]:
        assert not trim.overlap(body), "Bonnet cuts through the windscreen trim"
    for arm in arms:
        assert arm.overlap(lower)
        assert sum(bool(arm.overlap(blade)) for blade in blades) == 1
    assert all(any(blade.overlap(arm) for arm in arms) for blade in blades)
    print("Both continuous seals overlap the glass across all eleven columns.")


def check():
    asset = Path(__file__).resolve().parents[1] / "vehicles/sport_sedan.glb"
    bpy.ops.import_scene.gltf(filepath=str(asset))
    parts = bpy.context.selected_objects
    check_lamp_seats(parts)
    check_windscreen(parts)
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
