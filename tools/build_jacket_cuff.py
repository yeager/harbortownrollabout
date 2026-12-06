"""Fit Alma's adjustment tab to the wrist of the existing walking sleeve."""

import math
from pathlib import Path
import sys

import bpy
from mathutils import Vector
from mathutils.bvhtree import BVHTree

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from build_vehicles import material, profile_loft


def build():
    vertices = []
    faces = []
    for line in (ROOT / "characters/Sleeve.obj").read_text().splitlines():
        if line.startswith("v "):
            x, y, z = map(float, line.split()[1:])
            vertices.append(Vector((x, -z, y)))
        elif line.startswith("f "):
            faces.append(tuple(int(index.split("/")[0]) - 1 for index in line.split()[1:]))
    shell = BVHTree.FromPolygons(vertices, faces)
    root = bpy.data.objects.new("Jacket cuff tab", None)
    bpy.context.collection.objects.link(root)
    rings = []
    for index in range(25):
        t = index / 24
        angle = -.37 + 1.80 * t
        outward = Vector((math.cos(angle), math.sin(angle), 0))
        centre = -.296 + .015 * t
        half_width = .022 - .008 * t**4
        ring = []
        for dz, depth in ((-half_width, -.0015), (-half_width, .004),
                          (-half_width + .003, .006), (half_width - .003, .006),
                          (half_width, .004), (half_width, -.0015)):
            probe = outward + Vector((0, .024, centre + dz))
            hit, _, _, _ = shell.ray_cast(probe, -outward)
            if hit is None:
                raise ValueError(f"Wrist tab does not intersect the sleeve at {probe}")
            ring.append(hit + outward * depth)
        rings.append(ring)
    twill = material("Dark cuff twill", (.22, .10, .084), .0, .88)
    profile_loft("CuffAdjustmentTab", rings, twill, root, unwrap=True)


if __name__ == "__main__":
    bpy.ops.wm.read_factory_settings(use_empty=True)
    build()
    bpy.ops.export_scene.gltf(
        filepath=str(ROOT / "characters/JacketCuff.glb"),
        export_format="GLB",
    )
