#!/usr/bin/env python3
"""Check the global GL light capacity in an isolated, asset-free project."""
import argparse
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--godot", default="godot-4.8")
    parser.add_argument("--capacity", type=int, choices=(32, 64), default=32)
    args = parser.parse_args()
    tools = Path(__file__).resolve().parent
    cache = Path.home() / ".cache" / "harbortown-tests"
    cache.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="light-capacity-", dir=cache) as temporary:
        project = Path(temporary)
        shutil.copyfile(tools / "opengl_light_capacity_probe.gd", project / "probe.gd")
        (project / "project.godot").write_text(
            'config_version=5\n[application]\nconfig/name="Isolated light capacity probe"\n'
            '[rendering]\nrenderer/rendering_method="gl_compatibility"\n'
            f'limits/opengl/max_renderable_lights={args.capacity}\n', encoding="utf-8"
        )
        return subprocess.run([
            sys.executable, str(tools / "run_godot_scenario.py"), "--timeout", "45", "--",
            args.godot, "--path", str(project), "--rendering-method", "gl_compatibility",
            "--script", "res://probe.gd",
        ], check=False).returncode


if __name__ == "__main__":
    raise SystemExit(main())
