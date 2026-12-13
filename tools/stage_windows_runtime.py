#!/usr/bin/env python3
"""Verify Windows D3D12 export dependencies and stage their license/provenance."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil

EXPECTED = {
    "D3D12Core.x86_64.dll": "x86_64/D3D12Core.dll",
    "d3d12SDKLayers.x86_64.dll": "x86_64/d3d12SDKLayers.dll",
}


def digest(path):
    if path.is_symlink() or not path.is_file():
        raise ValueError(f"Runtime entries must be regular files: {path.name}")
    with path.open("rb") as source:
        return hashlib.file_digest(source, "sha256").hexdigest()


def stage(templates, export, manifest):
    metadata = json.loads(manifest.read_text())
    if metadata.get("architecture") != "x86_64" or set(metadata["files"]) != set(EXPECTED):
        raise ValueError("Unexpected Direct3D 12 runtime set")
    if metadata.get("license_file") != "MICROSOFT-D3D12-LICENSE.txt":
        raise ValueError("Unexpected Direct3D 12 license name")
    license_path = manifest.parent / "licenses" / metadata["license_file"]
    if digest(license_path) != metadata["license_sha256"]:
        raise ValueError("Direct3D 12 license checksum mismatch")
    for name, destination in EXPECTED.items():
        entry = metadata["files"][name]
        if entry.get("export") != destination:
            raise ValueError("Unexpected Direct3D 12 export path")
        if digest(templates / name) != entry["sha256"]:
            raise ValueError(f"Direct3D 12 template checksum mismatch: {name}")
        if digest(export / destination) != entry["sha256"]:
            raise ValueError(f"Direct3D 12 exported runtime mismatch: {destination}")
    # Validate the complete set before changing any export notices.
    shutil.copy2(license_path, export / metadata["license_file"])
    shutil.copy2(manifest, export / "MICROSOFT-D3D12-PROVENANCE.json")
    return {"component": metadata["component"], "version": metadata["version"],
            "verified": list(EXPECTED.values()), "notices_staged": True}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--templates", type=Path, required=True)
    parser.add_argument("--export-dir", type=Path, default=Path("export/windows"))
    parser.add_argument("--manifest", type=Path,
                        default=Path(__file__).resolve().parents[1] / "packaging/windows/d3d12-runtime.json")
    args = parser.parse_args()
    print(json.dumps(stage(args.templates, args.export_dir, args.manifest), indent=2))
