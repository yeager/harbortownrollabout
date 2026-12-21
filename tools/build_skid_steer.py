"""Mirror Bob fittings and add the cab screens, cooling louvres and tread."""
from math import cos, sin, tau
from pathlib import Path
import sys

import bmesh
import bpy
from mathutils import Matrix

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    body = import_assembly("skid_steer.pipe", "Frame", 43, {"R_TyreA": 1, "R_TyreB": 1})
    mesh = bmesh.new()
    mesh.from_mesh(body.data)
    # Right fittings are the only islands wholly on the positive side.
    seen = set()
    for v in list(mesh.verts):
        if v in seen:
            continue
        island = set()
        todo = [v]
        while todo:
            u = todo.pop()
            if u not in island:
                island.add(u)
                todo.extend(e.other_vert(u) for e in u.link_edges)
        seen.update(island)
        if min(u.co.x for u in island) > 0:
            faces = {f for u in island for f in u.link_faces}
            parts = bmesh.ops.duplicate(mesh, geom=list(faces))["geom"]
            verts = [u for u in parts if isinstance(u, bmesh.types.BMVert)]
            for u in verts:
                u.co.x *= -1
            bmesh.ops.reverse_faces(mesh, faces=[f for f in parts if isinstance(f, bmesh.types.BMFace)])

    def block(material, at, size, angle=0, rake=0):
        matrix = (Matrix.Translation(at) @ Matrix.Rotation(angle, 4, 'X')
                  @ Matrix.Rotation(rake, 4, 'Z') @ Matrix.Diagonal((*size, 1)))
        verts = bmesh.ops.create_cube(mesh, size=1, matrix=matrix)["verts"]
        for f in {f for v in verts for f in v.link_faces}:
            f.material_index = body.data.materials.find(material)
            assert f.material_index >= 0

    for i in range(7):
        block("Rubber", (0, -1.208, .68+i*.061), (.762, .023, .033))
    for sign in (-1, 1):
        for i in range(7):
            block("Graphite", (sign*.433, -.326+i*.105, 1.452), (.022, .024, .881))
        for i in range(8):
            block("Graphite", (sign*.443, .02-i*.007, 1.102+i*.102), (.026, .937-i*.014, .022))
        for y in (-.477, .422):
            for i in range(20):
                a = tau*i/20
                for half in (-1, 1):
                    block("Rubber", (sign*.625+half*.067, y-.354*sin(a), .375+.354*cos(a)),
                          (.107, .053, .042), a, half*.42)
            for i in range(8):
                a = tau*i/8
                block("Zinc", (sign*.681, y+.113*sin(a), .375+.113*cos(a)), (.032, .027, .027), -a)
    mesh.to_mesh(body.data)
    mesh.free()
    body.name = "SkidSteer"
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(island_margin=.001)
    bpy.ops.object.mode_set(mode="OBJECT")
    print(body.dimensions)
    save_assembly(body, "SiteLoader", "skid_steer.glb")


if __name__ == "__main__":
    build()
