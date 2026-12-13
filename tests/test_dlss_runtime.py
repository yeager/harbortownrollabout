import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location("stage_dlss", Path(__file__).resolve().parents[1] / "tools/stage_dlss_runtime.py")
stager = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(stager)


class RuntimeStagingTests(unittest.TestCase):
    def fixture(self, root):
        templates = root / "templates"
        for platform, name in [("linuxbsd", "libnvidia-ngx-dlss.so.1.2.3"), ("windows", "nvngx_dlss.dll")]:
            target = templates / "dlss" / platform
            target.mkdir(parents=True)
            runtime = b"runtime fixture, not executable"
            license = b"license fixture"
            (target / name).write_bytes(runtime)
            (target / "NVIDIA-DLSS-LICENSE.txt").write_bytes(license)
            (target / "NVIDIA-DLSS-PROVENANCE.json").write_text(json.dumps({
                "repository": "NVIDIA/DLSS", "revision": "a" * 40, "runtime": "rel/" + name,
                "sha256": hashlib.sha256(runtime).hexdigest(),
                "license_sha256": hashlib.sha256(license).hexdigest()}))
        return templates

    def test_legacy_templates_keep_exports_unchanged(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            self.assertEqual(stager.stage(root / "templates", root / "exports"), [])
            self.assertFalse((root / "exports").exists())

    def test_matching_runtime_and_notices_stay_beside_each_executable(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            templates = self.fixture(root)
            exports = root / "exports"
            (exports / "linux").mkdir(parents=True)
            (exports / "linux/harbortown").write_bytes(b"keep game")
            paths = stager.stage(templates, exports)
            self.assertEqual(len(paths), 6)
            self.assertEqual((exports / "linux/harbortown").read_bytes(), b"keep game")
            for platform in ["linux", "windows"]:
                self.assertTrue((exports / platform / "NVIDIA-DLSS-LICENSE.txt").is_file())
                self.assertTrue((exports / platform / "NVIDIA-DLSS-PROVENANCE.json").is_file())
            self.assertFalse((exports / "mac").exists())

    def test_corrupt_runtime_or_missing_notice_stops_packaging(self):
        for altered in ["libnvidia-ngx-dlss.so.1.2.3", "NVIDIA-DLSS-LICENSE.txt"]:
            with self.subTest(altered=altered), tempfile.TemporaryDirectory() as temporary:
                root = Path(temporary)
                templates = self.fixture(root)
                (templates / "dlss/linuxbsd" / altered).write_bytes(b"corrupt")
                with self.assertRaisesRegex(ValueError, "checksum"):
                    stager.stage(templates, root / "exports")
                self.assertFalse((root / "exports").exists())

    def test_unexpected_files_stop_packaging(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            templates = self.fixture(root)
            (templates / "dlss/linuxbsd/unrelated.txt").write_text("not a runtime component")
            with self.assertRaisesRegex(ValueError, "Unexpected files"):
                stager.stage(templates, root / "exports")

    def test_bad_windows_runtime_does_not_leave_partial_linux_export(self):
        with tempfile.TemporaryDirectory() as temporary:
            root = Path(temporary)
            templates = self.fixture(root)
            (templates / "dlss/windows/nvngx_dlss.dll").write_bytes(b"corrupt")
            with self.assertRaisesRegex(ValueError, "checksum"):
                stager.stage(templates, root / "exports")
            self.assertFalse((root / "exports").exists())
