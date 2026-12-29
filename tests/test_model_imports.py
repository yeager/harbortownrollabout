"""Exercise the GLB comparison command without modifying a developer cache."""
import hashlib
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


class ModelImports(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.root = Path(directory.name)
        self.command = self.root / "tools/check_model_imports.py"
        self.command.parent.mkdir()
        shutil.copyfile(Path(__file__).resolve().parents[1] / "tools" / self.command.name,
                        self.command)
        self.model = self.root / "vehicles/car.glb"
        self.scene = self.root / ".godot/imported/car.glb-123.scn"
        self.model.parent.mkdir()
        self.scene.parent.mkdir(parents=True)
        self.model.write_bytes(b"model")
        self.scene.write_bytes(b"scene")
        self.model.with_suffix(".glb.import").write_text(
            'path="res://.godot/imported/car.glb-123.scn"\n')
        self.record(self.scene)

    def record(self, scene):
        source = hashlib.md5(self.model.read_bytes()).hexdigest()
        dest = hashlib.md5(scene.read_bytes()).hexdigest()
        scene.with_suffix(".md5").write_text(
            f'source_md5="{source}"\ndest_md5="{dest}"\n')

    def check_exit(self, code, *args):
        process = subprocess.run([sys.executable, self.command, *args],
                                 capture_output=True, text=True)
        self.assertEqual(process.returncode, code, process.stderr)
        self.assertNotIn("Traceback", process.stderr)

    def test_source_and_destination(self):
        self.check_exit(0)
        self.model.write_bytes(b"changed")
        self.check_exit(1)
        self.model.write_bytes(b"model")
        self.scene.write_bytes(b"changed")
        self.check_exit(1)

    def test_missing_files(self):
        self.model.unlink()
        self.check_exit(1)
        self.model.write_bytes(b"model")
        self.scene.with_suffix(".md5").unlink()
        self.check_exit(1)

    def test_valid_but_different_imports(self):
        other = self.root / "other"
        for folder in ("vehicles", ".godot"):
            shutil.copytree(self.root / folder, other / folder)
        self.check_exit(0, "--compare", other)
        scene = other / self.scene.relative_to(self.root)
        scene.write_bytes(b"different scene")
        self.record(scene)
        self.check_exit(1, "--compare", other)


if __name__ == "__main__":
    unittest.main()
