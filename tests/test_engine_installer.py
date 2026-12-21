import hashlib
import importlib.util
import io
import json
from pathlib import Path
import tempfile
import unittest
from unittest.mock import patch
import zipfile

SPEC = importlib.util.spec_from_file_location(
    "engine_installer", Path(__file__).resolve().parents[1] / "tools/install_godot_engine.py")
engine = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(engine)


class EngineInstallerTests(unittest.TestCase):
    def test_rejects_archive_escape_and_symlink(self):
        for name, symlink in [("templates/../../escape", False), ("/escape", False),
                              ("templates/link", True), ("other/file", False)]:
            with self.subTest(name=name), io.BytesIO() as data:
                with zipfile.ZipFile(data, "w") as archive:
                    info = zipfile.ZipInfo(name)
                    if symlink:
                        info.external_attr = 0o120777 << 16
                    archive.writestr(info, "payload")
                data.seek(0)
                with zipfile.ZipFile(data) as archive, self.assertRaises(ValueError):
                    engine.check_archive(archive, "templates/")

    def test_corrupt_download_never_becomes_cached_engine(self):
        with tempfile.TemporaryDirectory() as temporary:
            cache = Path(temporary)
            lock = {"repository": "yeager/godot-ng", "tag": "harbortown-4.8-rc2-1",
                    "assets": {"editor.zip": {"sha256": hashlib.sha256(b"expected").hexdigest(), "size": 8}}}
            with patch.object(engine, "urlopen", return_value=io.BytesIO(b"corrupt!")):
                with self.assertRaises(ValueError):
                    engine.download_asset(lock, "editor.zip", cache)
            self.assertEqual(list(cache.iterdir()), [])

    def test_local_asset_requires_exact_size_and_checksum_without_network(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            asset_dir = root / "artifacts"
            asset_dir.mkdir()
            name = "editor.zip"
            artifact = asset_dir / name
            artifact.write_bytes(b"matched")
            lock = {"assets": {name: {"sha256": engine.digest(artifact), "size": artifact.stat().st_size}}}
            with patch.object(engine, "urlopen") as network:
                self.assertEqual(engine.local_asset(lock, name, asset_dir), artifact)
                artifact.write_bytes(b"changed")
                with self.assertRaisesRegex(ValueError, "checksum/size mismatch"):
                    engine.local_asset(lock, name, asset_dir)
                artifact.unlink()
                with self.assertRaisesRegex(ValueError, "checksum/size mismatch"):
                    engine.local_asset(lock, name, asset_dir)
                network.assert_not_called()

    def test_matched_install_preserves_official_engine_and_is_idempotent(self):
        self._check_matched_install("4.8.rc2_harbortown1", "harbortown-4.8-rc2-1")

    def test_stable_install_preserves_official_engine_and_is_idempotent(self):
        self._check_matched_install("4.8.stable_harbortown1", "harbortown-4.8-stable-1")

    def _check_matched_install(self, version, tag):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            revision = "a" * 40
            cache = root / "cache" / revision
            cache.mkdir(parents=True)
            editor = cache / "godot-harbortown-linux-x86_64.zip"
            templates = cache / "godot-harbortown-export-templates.tpz"
            with zipfile.ZipFile(editor, "w") as archive:
                for name, value in [("godot-harbortown-linux.x86_64", b"fixture, not executed"),
                                    ("LICENSE.txt", b"license"), ("COPYRIGHT.txt", b"copyright")]:
                    archive.writestr(name, value)
            with zipfile.ZipFile(templates, "w") as archive:
                archive.writestr("templates/version.txt", version)
                for name in ["linux_debug.x86_64", "linux_release.x86_64", "windows_debug_x86_64.exe",
                             "windows_release_x86_64.exe", "macos.zip"]:
                    archive.writestr("templates/" + name, "fixture")
            lock = {"repository": "yeager/godot-ng", "tag": tag,
                    "source_revision": revision, "template_version": version, "assets": {
                        p.name: {"sha256": engine.digest(p), "size": p.stat().st_size}
                        for p in (editor, templates)}}
            lock_path = root / "engine.json"
            lock_path.write_text(json.dumps(lock))
            old = root / "official-editor"
            old.write_text("keep official editor")
            bin_dir = root / "bin"
            bin_dir.mkdir()
            (bin_dir / "godot-4.8").symlink_to(old)
            template_root = root / "templates"
            official_templates = template_root / version.split("_")[0]
            official_templates.mkdir(parents=True)
            (official_templates / "keep").write_text("keep official templates")
            with patch.object(engine.subprocess, "run") as run, patch.object(engine, "urlopen") as network:
                run.return_value.stdout = version + ".harbortown." + revision[:9]
                first = engine.install(lock_path, root / "cache", root / "engine", bin_dir,
                                       template_root, "godot-ng")
                second = engine.install(lock_path, root / "cache", root / "engine", bin_dir,
                                        template_root, "godot-ng")
                local = engine.install(lock_path, root / "unused-cache", root / "engine", bin_dir,
                                       template_root, "godot-ng", cache)
                network.assert_not_called()
            self.assertEqual(first, second)
            self.assertEqual(first, local)
            self.assertFalse((root / "unused-cache").exists())
            self.assertEqual(old.read_text(), "keep official editor")
            backups = list(bin_dir.glob("godot-4.8.before-harbortown-*"))
            self.assertEqual(len(backups), 1)
            self.assertEqual(backups[0].resolve(), old)
            self.assertEqual((official_templates / "keep").read_text(), "keep official templates")
            self.assertEqual((bin_dir / "godot-4.8").resolve(), Path(first["binary"]))
            self.assertEqual(list(template_root.glob("*.before-harbortown-*")), [])
            self.assertTrue((Path(first["templates"]) / "linux_release.x86_64").exists())

    def test_dlss_editor_install_requires_declared_runtime_and_notices(self):
        for valid in [True, False]:
            with self.subTest(valid=valid), tempfile.TemporaryDirectory() as temporary:
                root = Path(temporary)
                revision = "c" * 40
                version = "4.8.rc2_harbortown2"
                cache = root / "cache" / revision
                cache.mkdir(parents=True)
                editor = cache / "godot-harbortown-linux-x86_64.zip"
                templates = cache / "godot-harbortown-export-templates.tpz"
                runtime = ["libnvidia-ngx-dlss.so.1.2.3", "NVIDIA-DLSS-LICENSE.txt", "NVIDIA-DLSS-PROVENANCE.json"]
                with zipfile.ZipFile(editor, "w") as archive:
                    for name in ["godot-harbortown-linux.x86_64", "LICENSE.txt", "COPYRIGHT.txt"] + runtime:
                        archive.writestr(name, "fixture, not executed")
                with zipfile.ZipFile(templates, "w") as archive:
                    archive.writestr("templates/version.txt", version)
                    for name in ["linux_debug.x86_64", "linux_release.x86_64", "windows_debug_x86_64.exe", "windows_release_x86_64.exe", "macos.zip"]:
                        archive.writestr("templates/" + name, "fixture")
                lock = {"repository": "yeager/godot-ng", "tag": "harbortown-4.8-rc2-2",
                        "source_revision": revision, "template_version": version,
                        "dlss": {"linux_editor_files": runtime if valid else runtime[:1]},
                        "assets": {p.name: {"sha256": engine.digest(p), "size": p.stat().st_size} for p in (editor, templates)}}
                metadata = root / "engine.json"
                metadata.write_text(json.dumps(lock))
                with patch.object(engine.subprocess, "run") as run:
                    run.return_value.stdout = version + ".harbortown." + revision[:9]
                    arguments = (metadata, root / "cache", root / "engine", root / "bin", root / "templates", "godot-ng")
                    if valid:
                        result = engine.install(*arguments)
                        destination = Path(result["binary"]).parent
                        for name in runtime:
                            self.assertEqual((destination / name).read_text(), "fixture, not executed")
                    else:
                        with self.assertRaisesRegex(ValueError, "license and provenance"):
                            engine.install(*arguments)
                        run.assert_not_called()

    def test_official_binary_cannot_satisfy_fork_identity(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            revision = "b" * 40
            cache = root / "cache" / revision
            cache.mkdir(parents=True)
            editor = cache / "godot-harbortown-linux-x86_64.zip"
            templates = cache / "godot-harbortown-export-templates.tpz"
            with zipfile.ZipFile(editor, "w") as archive:
                for name in ("godot-harbortown-linux.x86_64", "LICENSE.txt", "COPYRIGHT.txt"):
                    archive.writestr(name, "fixture, not executed")
            templates.write_bytes(b"not reached before identity check")
            lock = {"repository": "yeager/godot-ng", "tag": "harbortown-4.8-rc2-1",
                    "source_revision": revision, "template_version": "4.8.rc2_harbortown1",
                    "assets": {p.name: {"sha256": engine.digest(p), "size": p.stat().st_size}
                               for p in (editor, templates)}}
            lock_path = root / "engine.json"
            lock_path.write_text(json.dumps(lock))
            bin_dir = root / "bin"
            bin_dir.mkdir()
            official = root / "official-editor"
            official.write_text("keep")
            command = bin_dir / "godot-4.8"
            command.symlink_to(official)
            with patch.object(engine.subprocess, "run") as run:
                run.return_value.stdout = "4.8.rc2.official.5ba7e0ac4"
                with self.assertRaisesRegex(ValueError, "Unexpected engine build identity"):
                    engine.install(lock_path, root / "cache", root / "engine", bin_dir,
                                   root / "templates", "godot-4.8")
            self.assertEqual(command.resolve(), official)
            self.assertFalse((root / "templates").exists())

    def test_wrong_repository_is_rejected_before_download(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            lock = root / "engine.json"
            lock.write_text(json.dumps({"repository": "godotengine/godot-builds"}))
            with patch.object(engine, "download_asset") as download, self.assertRaises(ValueError):
                engine.install(lock, root / "cache", root / "engine", root / "bin", root / "templates", "godot")
            download.assert_not_called()

    def test_tag_template_mismatch_is_rejected_before_download(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            lock = root / "engine.json"
            lock.write_text(json.dumps({"repository": "yeager/godot-ng", "source_revision": "a" * 40,
                                       "tag": "harbortown-4.8-stable-1", "template_version": "4.8.rc2_harbortown1"}))
            with patch.object(engine, "download_asset") as download, self.assertRaisesRegex(ValueError, "must match"):
                engine.install(lock, root / "cache", root / "engine", root / "bin", root / "templates", "godot")
            download.assert_not_called()
            self.assertFalse((root / "cache").exists())

    def test_numeric_release_identity_and_invalid_tags(self):
        self.assertEqual(engine.template_version_for_tag("harbortown-4.8.1-stable-2"), "4.8.1.stable_harbortown2")
        for tag in ["latest", "harbortown-4.8-master-1", "harbortown-4.8-stable", "harbortown-4.8-stable-1/extra"]:
            with self.subTest(tag=tag), self.assertRaises(ValueError):
                engine.template_version_for_tag(tag)


if __name__ == "__main__":
    unittest.main()
