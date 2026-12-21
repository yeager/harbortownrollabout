"""Bake the street-facing side of the hospital window film into a single surface."""
from pathlib import Path
import sys

import bmesh

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    film = import_assembly("hospital_film.pipe", "Roundel", 14, {"Roundel": 1})
    film.name = "Entrance glass markings"
    film.data.name = "Frosted dots with cut-out cross"
    # The locked vestibule is never entered. Omit the adhesive side and edges.
    mesh = bmesh.new()
    mesh.from_mesh(film.data)
    back = [v for v in mesh.verts if v.co.y > 0]
    bmesh.ops.delete(mesh, geom=back, context="VERTS")
    assert len(mesh.faces) == 174 and all(face.normal.y < -.999 for face in mesh.faces)
    assert all(abs(v.co.y + .001) < .00001 for v in mesh.verts)
    mesh.to_mesh(film.data)
    mesh.free()
    assert len(film.data.materials) == 1
    save_assembly(film, "HospitalFilm", "hospital_film.glb")


if __name__ == "__main__":
    build()
