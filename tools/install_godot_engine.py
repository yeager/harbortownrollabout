#!/usr/bin/env python3
"""Install the game's checksum-pinned Linux editor and matched desktop templates."""
import argparse
import hashlib
import json
import os
from pathlib import Path, PurePosixPath
import re
import shutil
import subprocess
import tempfile
from urllib.request import urlopen
import uuid
import zipfile


def digest(path):
    checksum = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            checksum.update(block)
    return checksum.hexdigest()


def download_asset(lock, name, cache):
    data = lock["assets"][name]
    expected = data["sha256"]
    if not re.fullmatch(r"[0-9a-f]{64}", expected):
        raise ValueError("An exact asset checksum is required")
    path = cache / name
    if path.exists() and digest(path) == expected:
        return path
    url = f'https://github.com/{lock["repository"]}/releases/download/{lock["tag"]}/{name}'
    with tempfile.NamedTemporaryFile(dir=cache, delete=False) as temporary:
        pending = Path(temporary.name)
        try:
            with urlopen(url, timeout=90) as response:
                shutil.copyfileobj(response, temporary)
            temporary.flush()
            if pending.stat().st_size != data["size"] or digest(pending) != expected:
                raise ValueError(f"Engine artifact checksum/size mismatch: {name}")
            os.replace(pending, path)
        finally:
            pending.unlink(missing_ok=True)
    return path


def local_asset(lock, name, asset_dir):
    data = lock["assets"][name]
    expected = data["sha256"]
    if not re.fullmatch(r"[0-9a-f]{64}", expected):
        raise ValueError("An exact asset checksum is required")
    path = asset_dir / name
    if not path.is_file() or path.stat().st_size != data["size"] or digest(path) != expected:
        raise ValueError(f"Engine artifact checksum/size mismatch: {name}")
    return path


def check_archive(archive, prefix=""):
    if sum(info.file_size for info in archive.infolist()) > 3 * 1024 ** 3:
        raise ValueError("Engine archive exceeds the expected size")
    for info in archive.infolist():
        name = PurePosixPath(info.filename)
        if (name.is_absolute() or ".." in name.parts or "\\" in info.filename
                or not info.filename.startswith(prefix)
                or (info.external_attr >> 16) & 0o170000 == 0o120000):
            raise ValueError(f"Unsafe engine archive member: {info.filename}")


def backup(path):
    if path.exists() or path.is_symlink():
        saved = path.with_name(path.name + ".before-harbortown-" + uuid.uuid4().hex[:8])
        path.rename(saved)
        return saved
    return None


def template_version_for_tag(tag):
    match = re.fullmatch(r"harbortown-([0-9]+\.[0-9]+(?:\.[0-9]+)?)-(stable|rc[0-9]+)-([0-9]+)", tag)
    if not match:
        raise ValueError("Invalid pinned engine tag")
    return f"{match[1]}.{match[2]}_harbortown{match[3]}"


def install(lock_path, cache_root, engine_root, bin_dir, template_root, command_name, asset_dir=None):
    lock_path = lock_path.expanduser().resolve()
    cache_root, engine_root, bin_dir, template_root = (
        path.expanduser().resolve() for path in (cache_root, engine_root, bin_dir, template_root))
    lock = json.loads(lock_path.read_text(encoding="utf-8"))
    if lock["repository"] != "yeager/godot-ng":
        raise ValueError("This game uses the yeager/godot-ng fork")
    expected_version = template_version_for_tag(lock["tag"])
    if not re.fullmatch(r"[0-9a-f]{40}", lock["source_revision"]):
        raise ValueError("An exact source revision is required")
    if lock["template_version"] != expected_version:
        raise ValueError("The pinned engine tag and separate template version must match")
    if asset_dir is None:
        cache = cache_root / lock["source_revision"]
        cache.mkdir(parents=True, exist_ok=True)
        asset = lambda name: download_asset(lock, name, cache)
    else:
        source = asset_dir.expanduser().resolve(strict=True)
        asset = lambda name: local_asset(lock, name, source)
    editor_zip = asset("godot-harbortown-linux-x86_64.zip")
    templates_zip = asset("godot-harbortown-export-templates.tpz")
    destination = engine_root / lock["source_revision"]
    destination.mkdir(parents=True, exist_ok=True)
    binary = destination / "godot-harbortown-linux.x86_64"
    with zipfile.ZipFile(editor_zip) as archive:
        check_archive(archive)
        allowed = {binary.name, "LICENSE.txt", "COPYRIGHT.txt"}
        runtime_files = lock.get("dlss", {}).get("linux_editor_files", [])
        if runtime_files:
            if not {"NVIDIA-DLSS-LICENSE.txt", "NVIDIA-DLSS-PROVENANCE.json"}.issubset(runtime_files):
                raise ValueError("DLSS runtime license and provenance are required")
            for name in runtime_files:
                if not re.fullmatch(r"libnvidia-ngx-dlss\.so(?:\.[0-9]+)*|NVIDIA-DLSS-(?:LICENSE\.txt|PROVENANCE\.json)", name):
                    raise ValueError("Unexpected DLSS editor runtime name")
            allowed.update(runtime_files)
        if set(archive.namelist()) != allowed:
            raise ValueError("Unexpected editor archive contents")
        for name in sorted(allowed):
            pending = None
            try:
                with archive.open(name) as source, tempfile.NamedTemporaryFile(dir=destination, delete=False) as target:
                    pending = Path(target.name)
                    shutil.copyfileobj(source, target)
                os.replace(pending, destination / name)
            finally:
                if pending is not None:
                    pending.unlink(missing_ok=True)
    binary.chmod(0o755)
    version = subprocess.run([str(binary), "--headless", "--version"], check=True,
                             capture_output=True, text=True, timeout=20).stdout.strip()
    if not version.startswith(lock["template_version"] + ".harbortown.") or lock["source_revision"][:9] not in version:
        raise ValueError(f"Unexpected engine build identity: {version}")
    template_root.mkdir(parents=True, exist_ok=True)
    templates = template_root / lock["template_version"]
    receipt = templates / ".harbortown-engine.json"
    installed = False
    if receipt.is_file():
        try:
            installed = json.loads(receipt.read_text()) == lock
        except (ValueError, OSError):
            pass
    if not installed:
        with tempfile.TemporaryDirectory(dir=template_root, prefix=".harbortown-") as temporary:
            stage = Path(temporary)
            with zipfile.ZipFile(templates_zip) as archive:
                check_archive(archive, "templates/")
                if archive.read("templates/version.txt").decode().strip() != lock["template_version"]:
                    raise ValueError("Editor and template versions do not match")
                required = {"templates/" + name for name in (
                    "linux_debug.x86_64", "linux_release.x86_64", "windows_debug_x86_64.exe",
                    "windows_release_x86_64.exe", "macos.zip", "version.txt")}
                if not required.issubset(archive.namelist()):
                    raise ValueError("Desktop export templates are incomplete")
                for info in archive.infolist():
                    target = stage / PurePosixPath(info.filename)
                    if info.is_dir():
                        target.mkdir(parents=True, exist_ok=True)
                        continue
                    target.parent.mkdir(parents=True, exist_ok=True)
                    with archive.open(info) as source, target.open("wb") as output:
                        shutil.copyfileobj(source, output)
                    if target.name.startswith("linux_"):
                        target.chmod(0o755)
            (stage / "templates/.harbortown-engine.json").write_text(json.dumps(lock, indent=2))
            backup(templates)
            (stage / "templates").rename(templates)
    bin_dir.mkdir(parents=True, exist_ok=True)
    command = bin_dir / command_name
    names = [command_name] + (["godot-4.8"] if command_name == "godot-ng" else [])
    for name in names:
        link = bin_dir / name
        if not link.is_symlink() or link.resolve() != binary:
            backup(link)
            link.symlink_to(binary)
    return {"binary": str(binary), "command": str(command), "templates": str(templates),
            "version": version, "source_revision": lock["source_revision"]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lock", type=Path, default=Path(__file__).with_name("godot_engine.json"))
    parser.add_argument("--asset-dir", type=Path, help="Use checksum-pinned local artifacts without downloading")
    parser.add_argument("--cache-dir", type=Path, default=Path.home() / ".cache/harbortown-engine")
    parser.add_argument("--engine-root", type=Path, default=Path.home() / ".local/opt/godot-harbortown")
    parser.add_argument("--bin-dir", type=Path, default=Path.home() / ".local/bin")
    parser.add_argument("--template-root", type=Path, default=Path(os.environ.get("XDG_DATA_HOME", str(Path.home() / ".local/share"))) / "godot/export_templates")
    parser.add_argument("--command-name", choices=("godot", "godot-ng", "godot-4.8"), default="godot-ng")
    args = parser.parse_args()
    print(json.dumps(install(args.lock, args.cache_dir, args.engine_root, args.bin_dir,
                             args.template_root, args.command_name, args.asset_dir)))


if __name__ == "__main__":
    main()
