"""Audit the game's imported mesh files with the project's Blender Asset QA skill."""
import argparse
import json
from pathlib import Path
import sys

import bpy


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".agents/skills/blender-asset-qa/scripts"))
from qa_check import run as audit


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="JSON Lines report path")
    parser.add_argument("--max-tris", type=int, default=300000,
                        help="Skip pairwise overlap and contact checks above this triangle count")
    parser.add_argument("models", nargs="*", type=Path, help="Optional paths relative to the project")
    options = parser.parse_args(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else [])
    models = options.models or sorted(
        path.relative_to(ROOT)
        for folder in ("vehicles", "characters", "environment")
        for path in (ROOT / folder).rglob("*")
        if path.suffix.lower() in (".glb", ".obj")
    )
    failures = 0
    with options.out.open("w", encoding="utf-8") as report:
        for path in models:
            bpy.ops.wm.read_factory_settings(use_empty=True)
            source = str(ROOT / path)
            try:
                imported = (bpy.ops.import_scene.gltf(filepath=source) if path.suffix.lower() == ".glb"
                            else bpy.ops.wm.obj_import(filepath=source))
                if imported != {"FINISHED"}:
                    raise RuntimeError(f"Import returned {imported}")
                result = audit(profile="game", max_tris=options.max_tris)
            except Exception as error:
                failures += 1
                result = {"ok": False, "error": str(error)}
            report.write(json.dumps({"asset": str(path), **result}, ensure_ascii=False) + "\n")
            report.flush()
            print(f"Audited {path}: {'pass' if result.get('pass') else 'review required'}", flush=True)
    if failures:
        raise RuntimeError(f"The audit could not process {failures} files")


if __name__ == "__main__":
    main()
