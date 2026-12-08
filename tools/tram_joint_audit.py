"""Measure full-length carbody contact at the two shared hinge points.

Run with Blender in background mode and TramFullLength.blend loaded.
"""

from math import radians, tan

import bpy
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree


def world_mesh(name):
    obj = bpy.data.objects[name]
    mesh = obj.data
    mesh.calc_loop_triangles()
    return (
        [obj.matrix_world @ vertex.co for vertex in mesh.vertices],
        [tuple(triangle.vertices) for triangle in mesh.loop_triangles],
    )


def audit_joint(middle_vertices, middle_triangles, end_name, hinge_y):
    end_vertices, end_triangles = world_mesh(end_name)
    middle = BVHTree.FromPolygons(middle_vertices, middle_triangles, all_triangles=True)
    hinge = Vector((0, hinge_y, 0))

    # A bisecting plane gives a sufficient clearance envelope for symmetric
    # turns. Report how far each shell breaches it along its own length.
    outer_side = 1 if hinge_y > 0 else -1
    for name, vertices, side in (
        ("Centre body", middle_vertices, -outer_side),
        (end_name, end_vertices, outer_side),
    ):
        for angle in (43, 45):
            slope = tan(radians(angle / 2))
            setback = max(abs(point.x) * slope - side * (point.y - hinge_y) for point in vertices)
            print(f"{name} at hinge {hinge_y:+.2f}: {max(0, setback):.3f} m maximum setback at {angle}°")

    for direction in (-1, 1):
        first_contact = None
        for step in range(181):
            angle = direction * step / 4
            rotation = Matrix.Rotation(radians(angle), 3, "Z")
            rotated = [hinge + rotation @ (point - hinge) for point in end_vertices]
            end = BVHTree.FromPolygons(rotated, end_triangles, all_triangles=True)
            contacts = len(middle.overlap(end))
            if contacts and first_contact is None:
                first_contact = angle
            if step in (0, 172, 180):
                print(f"{end_name}: {angle:+.2f}°: {contacts} intersecting triangle pairs")
        print(f"{end_name}: {direction:+d} direction, first sampled contact: {first_contact}°")


if __name__ == "__main__":
    middle_vertices, middle_triangles = world_mesh("Centre body")
    audit_joint(middle_vertices, middle_triangles, "Leading cab body", 5.35)
    audit_joint(middle_vertices, middle_triangles, "Trailing cab body", -5.35)
