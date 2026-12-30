"""Bake two opposing Bob display cases and planar UVs into a single Godot mesh."""

import subprocess
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parents[1]


def build():
    with TemporaryDirectory() as work:
        source = Path(work) / "display.obj"
        subprocess.run(["bob", "eval", "--strict", Path(__file__).with_name("tariff_display.pipe"),
                        "--out", source], check=True)
        rows = [line.split() for line in source.read_text().splitlines()]
    points = [tuple(map(float, row[1:])) for row in rows if row and row[0] == "v"]
    faces = [list(map(int, row[1:])) for row in rows if row and row[0] == "f"]
    lines = ["o Tariff", "s off"]
    for side in (-1, 1):
        for x, y, z in points:
            lines.append(f"v {side * (.2395 + z):.6f} {y:.6f} {-side * x:.6f}")
    # Project the graphic onto the flat fronts. Keep the bevels in the
    # silver outer margin and preserve an upright image on both approaches.
    for x, y, z in points:
        width, height = (1.784, 2.444) if z > 0 else (1.82, 2.48)
        lines.append(f"vt {.5 + x / width:.6f} {.5 + y / height:.6f}")
    for offset in (0, len(points)):
        for face in faces:
            lines.append("f " + " ".join(f"{i + offset}/{i}" for i in face))
    (ROOT / "environment/tariff_display.obj").write_text("\n".join(lines) + "\n")


if __name__ == "__main__":
    build()
