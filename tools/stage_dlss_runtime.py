#!/usr/bin/env python3
"""Copy the pinned engine's optional DLSS runtime and notices beside game exports."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def stage(templates, exports):
    source_root = templates / "dlss"
    if not source_root.exists():
        return []
    staged = []
    plan = []
    for platform, target in [("linuxbsd", "linux"), ("windows", "windows")]:
        source = source_root / platform
        provenance = source / "NVIDIA-DLSS-PROVENANCE.json"
        data = json.loads(provenance.read_text())
        if data.get("repository") != "NVIDIA/DLSS":
            raise ValueError("Unexpected DLSS SDK source")
        runtime_name = Path(data["runtime"]).name
        if platform == "windows" and runtime_name != "nvngx_dlss.dll":
            raise ValueError("Unexpected Windows DLSS runtime")
        if platform == "linuxbsd" and not runtime_name.startswith("libnvidia-ngx-dlss.so."):
            raise ValueError("Unexpected Linux DLSS runtime")
        allowed = {runtime_name, "NVIDIA-DLSS-LICENSE.txt", provenance.name}
        if {path.name for path in source.iterdir()} != allowed:
            raise ValueError("Unexpected files in DLSS runtime directory")
        if digest(source / runtime_name) != data["sha256"]:
            raise ValueError("DLSS runtime checksum mismatch")
        if digest(source / "NVIDIA-DLSS-LICENSE.txt") != data["license_sha256"]:
            raise ValueError("DLSS license checksum mismatch")
        for name in sorted(allowed):
            path = source / name
            if path.is_symlink() or not path.is_file():
                raise ValueError("DLSS runtime entries must be regular files")
            plan.append((path, exports / target / name))
    # Validate both platforms before changing any export directory.
    for source, destination in plan:
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(source, destination)
        staged.append(str(destination))
    return staged


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--templates", type=Path, required=True)
    parser.add_argument("--exports", type=Path, default=Path("export"))
    args = parser.parse_args()
    print(json.dumps(stage(args.templates, args.exports), indent=2))
