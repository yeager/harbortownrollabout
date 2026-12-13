import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location("windows_runtime", Path(__file__).resolve().parents[1] / "tools/stage_windows_runtime.py")
stager = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(stager)


class WindowsRendererRuntimeTests(unittest.TestCase):
    def fixture(self, root):
        templates, export = root / "templates", root / "export"
        templates.mkdir()
        (export / "x86_64").mkdir(parents=True)
        (export / "harbortown.exe").write_bytes(b"keep game fixture")
        license_path = root / "licenses/MICROSOFT-D3D12-LICENSE.txt"
        license_path.parent.mkdir()
        license_path.write_text("license fixture, not a production notice")
        metadata = {"component": "Microsoft.Direct3D.D3D12", "version": "fixture", "architecture": "x86_64",
                    "license_file": license_path.name, "license_sha256": stager.digest(license_path), "files": {}}
        for name, destination in stager.EXPECTED.items():
            data = b"MZ fixture, not executable: " + name.encode()
            (templates / name).write_bytes(data)
            (export / destination).write_bytes(data)
            metadata["files"][name] = {"export": destination, "sha256": hashlib.sha256(data).hexdigest()}
        manifest = root / "runtime.json"
        manifest.write_text(json.dumps(metadata))
        return templates, export, manifest

    def test_matched_dependencies_stage_notices_and_preserve_game(self):
        with tempfile.TemporaryDirectory() as temporary:
            templates, export, manifest = self.fixture(Path(temporary))
            result = stager.stage(templates, export, manifest)
            self.assertTrue(result["notices_staged"])
            self.assertEqual((export / "harbortown.exe").read_bytes(), b"keep game fixture")
            self.assertEqual((export / "MICROSOFT-D3D12-PROVENANCE.json").read_bytes(), manifest.read_bytes())
            self.assertTrue((export / "MICROSOFT-D3D12-LICENSE.txt").is_file())

    def test_missing_or_changed_dependency_stops_before_notices(self):
        for location in ["template", "export"]:
            with self.subTest(location=location), tempfile.TemporaryDirectory() as temporary:
                templates, export, manifest = self.fixture(Path(temporary))
                path = templates / "D3D12Core.x86_64.dll" if location == "template" else export / "x86_64/D3D12Core.dll"
                path.write_bytes(b"corrupt")
                with self.assertRaisesRegex(ValueError, "checksum|mismatch"):
                    stager.stage(templates, export, manifest)
                self.assertFalse((export / "MICROSOFT-D3D12-LICENSE.txt").exists())

    def test_unexpected_path_or_license_stops_staging(self):
        for altered in ["path", "license"]:
            with self.subTest(altered=altered), tempfile.TemporaryDirectory() as temporary:
                templates, export, manifest = self.fixture(Path(temporary))
                metadata = json.loads(manifest.read_text())
                if altered == "path":
                    metadata["files"]["D3D12Core.x86_64.dll"]["export"] = "../harbortown.exe"
                    manifest.write_text(json.dumps(metadata))
                else:
                    (manifest.parent / "licenses/MICROSOFT-D3D12-LICENSE.txt").write_text("corrupt")
                with self.assertRaises(ValueError):
                    stager.stage(templates, export, manifest)
                self.assertFalse((export / "MICROSOFT-D3D12-PROVENANCE.json").exists())
