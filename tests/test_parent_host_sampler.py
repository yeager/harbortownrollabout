import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / 'tools/sample_parent_host.py'


class ParentSamplerTests(unittest.TestCase):
    def test_only_direct_parent_and_passive_termination(self):
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / 'samples.jsonl'
            rejected = subprocess.run([sys.executable, str(SCRIPT), '--parent-pid', '-1', '--output', str(output)], capture_output=True)
            self.assertNotEqual(rejected.returncode, 0)
            self.assertFalse(output.exists())
            child = subprocess.Popen([sys.executable, str(SCRIPT), '--parent-pid', str(os.getpid()), '--output', str(output)])
            try:
                deadline = time.monotonic() + 5
                while time.monotonic() < deadline:
                    if output.exists() and output.stat().st_size: break
                    time.sleep(.02)
                child.terminate()
                self.assertEqual(child.wait(timeout=3), 0)
                rows = [json.loads(line) for line in output.read_text().splitlines()]
                self.assertTrue(rows)
                self.assertTrue(all(row['pid'] == os.getpid() for row in rows))
                self.assertTrue(all('hardware' in row for row in rows))
            finally:
                if child.poll() is None:
                    child.kill()
                    child.wait()


if __name__ == '__main__': unittest.main()
