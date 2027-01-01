"""Export a hard-edged carton with matching folds on the two end panels."""
from pathlib import Path
import subprocess

import numpy as np


root = Path(__file__).resolve().parents[1]
obj = root / "environment/station_carton.obj"
subprocess.run(["bob", "eval", "--out", obj, root / "tools/station_carton.pipe"], check=True)
lines = []
vertices = {}
faces = []
for line in obj.read_text().splitlines():
    if line.startswith("v "):
        vertices[len(vertices) + 1] = np.array(line.split()[1:], dtype=float)
    if not line.startswith("f "):
        lines.append(line)
        continue
    ids = list(map(int, line.split()[1:]))
    if len(ids) == 4:
        faces.append(ids)
        continue
    # A fan across this concave face would cross the base of the seal.
    # Start on the rising edge from the bottom and pair vertices at equal heights.
    assert len(ids) == 8
    start = next(i for i, index in enumerate(ids)
                 if vertices[index][1] == -.5 and vertices[ids[(i + 1) % len(ids)]][1] > -.5)
    ids = ids[start:] + ids[:start]
    for j in range(3):
        faces.append([ids[j], ids[j+1], ids[6-j], ids[7-j]])

# Give each face its own normal so the renderer keeps crisp folds and flat shelves.
for face in faces:
    a, b, c, _ = (vertices[i] for i in face)
    n = np.cross(b - a, c - a)
    lines.append("vn " + " ".join(f"{v:.8g}" for v in n / np.linalg.norm(n)))
for index, face in enumerate(faces, 1):
    lines.append("f " + " ".join(f"{i}//{index}" for i in face))
obj.write_text("\n".join(lines) + "\n")
