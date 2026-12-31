"""Export Bob's triangulation with flat panel normals and metre-scale UVs."""

from pathlib import Path
import struct
import subprocess
import tempfile


def build():
    source = Path(__file__).with_name("workboat_wheelhouse.pipe")
    target = source.parents[1] / "environment" / source.with_suffix(".obj").name
    with tempfile.TemporaryDirectory() as folder:
        mesh = Path(folder) / "shell.stl"
        subprocess.run(["bob", "eval", source, "--out", mesh], check=True)
        data = mesh.read_bytes()

    vertices, normals, uvs = {}, {}, {}
    faces = []
    for record in struct.iter_unpack("<12fH", data[84:]):
        normal = record[:3]
        n = normals.setdefault(normal, len(normals) + 1)
        corners = []
        for offset in (3, 6, 9):
            point = record[offset:offset + 3]
            v = vertices.setdefault(point, len(vertices) + 1)
            x, y, z = point
            # Map upright plates along their run, including the swept windscreens.
            uv = (x, z) if abs(normal[1]) > .9 else (x * normal[2] - z * normal[0], y)
            t = uvs.setdefault(uv, len(uvs) + 1)
            corners.append(f"{v}/{t}/{n}")
        faces.append("f " + " ".join(corners))

    with target.open("w", encoding="ascii") as output:
        print("o Wheelhouse", file=output)
        for keyword, values in (("v", vertices), ("vt", uvs), ("vn", normals)):
            for value in values:
                print(keyword, *(f"{v:.9g}" for v in value), file=output)
        print(*faces, sep="\n", file=output)


if __name__ == "__main__":
    build()
