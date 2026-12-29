"""Check Godot's local GLB source and scene digests before visual comparisons."""
import argparse
import hashlib
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def digest(path: Path) -> str:
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "md5").hexdigest()


def check(root: Path, model: Path) -> tuple[str, str]:
    remap = model.with_suffix(".glb.import").read_text(encoding="utf-8")
    match = re.search(r'^path="res://(\.godot/imported/[^/"]+\.scn)"$', remap, re.M)
    if not match:
        raise ValueError("missing scene remap")
    scene = root / match[1]
    record = scene.with_suffix(".md5").read_text(encoding="utf-8")
    source, dest = digest(model), digest(scene)
    for key, value, path in (("source", source, model), ("dest", dest, scene)):
        if f'{key}_md5="{value}"' not in record.splitlines():
            raise ValueError(f"{path.name} differs from its import record")
    return source, dest


def audit(root: Path) -> dict[Path, tuple[str, str]]:
    models = set()
    for folder in ("vehicles", "environment", "characters"):
        models.update((root / folder).rglob("*.glb"))
        models.update(p.with_suffix("") for p in (root / folder).rglob("*.glb.import"))
    results = {}
    for model in sorted(models):
        try:
            results[model.relative_to(root)] = check(root, model)
        except (OSError, ValueError) as error:
            print(f"{model.relative_to(root)} - {error}", file=sys.stderr)

    print(f"{root} - {len(results)} of {len(models)} GLB imports verified.")
    if not results or len(results) != len(models):
        raise SystemExit(1)
    return results


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--compare", type=Path, help="Second Godot project to compare")
    args = parser.parse_args()
    current = audit(ROOT)
    if args.compare is None:
        return 0
    other = audit(args.compare)
    differences = sorted(key for key in current.keys() | other.keys()
                         if current.get(key) != other.get(key))
    for key in differences:
        print(f"{key} - model or imported scene differs between projects", file=sys.stderr)
    return int(bool(differences))


if __name__ == "__main__":
    sys.exit(main())
