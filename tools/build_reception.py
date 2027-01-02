"""Bake the Bob counter, recessed shelf and curved walnut frontage in Blender."""
from math import cos, pi, sin
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def frontage():
    """Follow each straight facet of the Bob shell, including the two returns."""
    for i in range(60):
        yield Vector(((i - 29.5) * .051, .40, 0)), Vector((0, 1, 0))
    for sign in (-1, 1):
        for i in range(6):
            angle = (i + .5) * pi / 12
            normal = Vector((sign * sin(angle), cos(angle), 0))
            yield Vector((sign * 1.53, .2, 0)) + .2 * cos(pi / 24) * normal, normal
        for i in range(12):
            yield Vector((sign * 1.73, .2 - (i + .5) * .051, 0)), Vector((sign, 0, 0))


def build():
    desk = import_assembly("reception.bob", "Carcass", 5, {})
    mesh = bmesh.new()
    mesh.from_mesh(desk.data)
    uv = mesh.loops.layers.uv.verify()
    wood = list(desk.data.materials).index(bpy.data.materials["Walnut"])
    backing = list(desk.data.materials).index(bpy.data.materials["Plinth"])
    # The grain in wood.png runs along U. Lay it across the shelf and up the ribs.
    for face in mesh.faces:
        if face.material_index != wood:
            continue
        center = face.calc_center_median()
        if (center.y > .27 and face.normal.y > .1) or (abs(center.x) > 1.61 and abs(face.normal.x) > .1):
            face.material_index = backing
            continue
        for loop in face.loops:
            x, y, z = loop.vert.co
            loop[uv].uv = (x, y * 2) if abs(face.normal.z) > .9 else (z, (x + y) * 2)
    for index, (anchor, normal) in enumerate(frontage()):
        tangent = Vector((normal.y, -normal.x, 0))
        vertices = bmesh.ops.create_cube(mesh, size=1)["verts"]
        for vert in vertices:
            x, y, z = vert.co
            vert.co = anchor + tangent * (.038 * x) + normal * (.004 + .010 * y)
            vert.co.z = .571 + z * .978
        for face in {f for v in vertices for f in v.link_faces}:
            # The upper end meets the stone. The rear sits inside the backing.
            face.normal_update()
            if face.normal.z > .99 or face.normal.dot(normal) < -.99:
                mesh.faces.remove(face)
                continue
            face.material_index = wood
            for loop in face.loops:
                v = loop.vert.co
                across = (v - anchor).dot(tangent + normal)
                loop[uv].uv = (v.z + index * .137 + (v - anchor).dot(normal), across * 2 + index * .317)
    mesh.to_mesh(desk.data)
    mesh.free()
    desk.name = "Reception desk base"
    save_assembly(desk, "Reception", "reception.glb")


if __name__ == "__main__":
    build()
