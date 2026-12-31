"""Index tracked runtime mesh sources separately from assembled game ratings."""
from pathlib import Path
import json
import struct
import subprocess

ROOT = Path(__file__).resolve().parents[1]


FOLDERS = ("characters", "environment", "vehicles", "vehicle_bodies")


def inspect(path):
    if path.suffix == ".obj":
        faces = [line.split()[1:] for line in path.read_text().splitlines() if line.startswith("f ")]
        return sum(len(face) - 2 for face in faces), "—", "—"
    with path.open("rb") as stream:
        magic, version, _, size, tag = struct.unpack("<4sIII4s", stream.read(20))
        assert (magic, version, tag) == (b"glTF", 2, b"JSON"), path
        data = json.loads(stream.read(size))
    triangles = 0
    for mesh in data["meshes"]:
        for primitive in mesh["primitives"]:
            assert primitive.get("mode", 4) == 4, path
            index = primitive.get("indices", primitive["attributes"]["POSITION"])
            triangles += data["accessors"][index]["count"] // 3
    return triangles, len(data.get("materials", [])), len(data.get("images", []))


def main():
    files = subprocess.check_output(
        ["git", "ls-files", "-z", *FOLDERS], cwd=ROOT
    ).decode().split("\0")
    paths = [name for name in files if name.endswith((".obj", ".glb"))]
    print("# Runtime mesh source register\n")
    print(f"{len(paths)} tracked files. See [assembled model scores](Modellbetyg.md). "
          "Each mesh is counted once before instancing. OBJ counts assume triangulated polygons. "
          "Material and image counts are GLB declarations. Runtime overrides, generated geometry "
          "and private local avatars fall outside this inventory. Counts do not measure quality.")
    for folder in FOLDERS:
        group = [name for name in paths if name.startswith(folder + "/")]
        title = "Fitted vehicle bodies" if folder == "vehicle_bodies" else folder.title()
        print(f"\n## {title} ({len(group)})\n")
        if folder == "vehicle_bodies":
            print("See [optional fleet scores](model-reviews/local-bodies.md#visual-review).\n")
        print("| Source | Triangles | Materials | Images |")
        print("| --- | ---: | ---: | ---: |")
        for name in group:
            triangles, materials, images = inspect(ROOT / name)
            print(f"| [{Path(name).name}](<../{name}>) | {triangles:,} | {materials} | {images} |")


if __name__ == "__main__":
    main()
