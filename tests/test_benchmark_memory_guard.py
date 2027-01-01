"""Exercise the Linux benchmark guard without exhausting host memory."""

import subprocess
import sys
import tempfile
import unittest
from pathlib import Path


GUARD = Path(__file__).resolve().parents[1] / "tools/benchmark_memory_guard.py"


class MemoryGuardTests(unittest.TestCase):
    def setUp(self):
        cache = Path.home() / ".cache" / "harbortown-tests"
        cache.mkdir(parents=True, exist_ok=True)
        scratch = tempfile.TemporaryDirectory(dir=cache)
        self.addCleanup(scratch.cleanup)
        self.root = Path(scratch.name)
        self.info = self.root / "meminfo"
        self.pressure = self.root / "pressure"
        self.pressure.write_text("full avg10=0.00 avg60=0.00 avg300=0.10 total=0\n")

    def guard(self, reserve, script):
        return subprocess.run(
            [sys.executable, str(GUARD), "--meminfo-file", str(self.info),
             "--pressure-file", str(self.pressure), "--min-available-mib", str(reserve),
             "--sample-seconds", "0.02", "--", sys.executable, "-c", script],
            cwd=self.root, capture_output=True, text=True, timeout=10,
        )

    def test_refuses_before_launch(self):
        self.info.write_text("MemTotal: 1048576 kB\nMemAvailable: 8191 kB\n")
        result = self.guard(8, "open('launched', 'w').close()")
        self.assertEqual(result.returncode, 2)
        self.assertFalse((self.root / "launched").exists())
        self.assertIn("below 8 MiB", result.stderr)

    def test_missing_reading_does_not_launch(self):
        self.info.write_text("MemFree: 99999 kB")
        result = self.guard(8, "open('launched', 'w').close()")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse((self.root / "launched").exists())
        self.assertIn("Missing MemAvailable", result.stderr)

    def test_drop_during_run(self):
        self.info.write_text("MemAvailable:    8192 kB\n")
        result = self.guard(8, """
from pathlib import Path
import time
Path('next').write_text('MemAvailable: 512 kB')
Path('next').replace('meminfo')
time.sleep(6)
""")
        self.assertEqual(result.returncode, 3, result.stderr)
        self.assertIn("below 8 MiB", result.stderr)

    def test_default_does_not_require_meminfo(self):
        self.assertEqual(self.guard(0, "raise SystemExit(7)").returncode, 7)

    def test_pressure_gate_still_applies(self):
        self.info.write_text("MemAvailable: 8192 kB\n")
        self.pressure.write_text("full avg10=0.00 avg60=3.00 avg300=0.00 total=0\n")
        result = self.guard(8, "raise SystemExit(7)")
        self.assertEqual(result.returncode, 2)
        self.assertIn("avg60=3.00%", result.stderr)


if __name__ == "__main__":
    unittest.main()
