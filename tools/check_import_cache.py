"""Check Godot's source stamps before timing or photographing a local checkout."""

import hashlib
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def problem(sidecar: Path) -> str:
    """Check the single-output imports used by this project without modifying them."""
    source = sidecar.with_suffix("")
    if not source.is_file() or not sidecar.is_file():
        return "missing source or import settings"
    match = re.search(r'^path="res://\.godot/imported/([^"/]+)"$', sidecar.read_text(encoding="utf-8"), re.M)
    if not match:
        return "unsupported import path"
    output = ROOT / ".godot" / "imported" / match[1]
    stamp = output.with_suffix(".md5")
    if not output.is_file() or not stamp.is_file():
        return "missing import or stamp"
    # Godot records the source byte checksum separately from the generated resource.
    with source.open("rb") as stream:
        checksum = hashlib.file_digest(stream, "md5").hexdigest()
    if f'source_md5="{checksum}"' not in stamp.read_text(encoding="utf-8").splitlines():
        return "source changed since import"
    return ""


def main() -> int:
    # Documentation screenshots have old sidecars but docs/.gdignore excludes them.
    files = subprocess.check_output(
        ["git", "ls-files", "-z", "--", "*.import", ":(exclude)docs/**"], cwd=ROOT
    ).decode().rstrip("\0").split("\0")
    failures = 0
    for name in files:
        reason = problem(ROOT / name)
        if reason:
            print(name, reason, file=sys.stderr)
            failures += 1
    print(f"Checked {len(files)} tracked imports, {failures} problems.")
    return int(failures != 0)


if __name__ == "__main__":
    sys.exit(main())
