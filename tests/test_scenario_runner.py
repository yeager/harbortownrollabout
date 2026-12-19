"""Behavioral tests for CI's failure/timeout handling, using only owned processes."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import time
import unittest

RUNNER = Path(__file__).resolve().parents[1] / "tools/run_godot_scenario.py"


class ScenarioRunnerTests(unittest.TestCase):
    def setUp(self):
        base = Path.home() / ".cache/harbortown-tests"
        base.mkdir(parents=True, exist_ok=True)
        self.directory = tempfile.TemporaryDirectory(prefix="runner-test-", dir=base)
        self.addCleanup(self.directory.cleanup)

    def execute(self, source, timeout=5):
        environment = os.environ.copy()
        environment["XDG_DATA_HOME"] = self.directory.name
        return subprocess.run([sys.executable, str(RUNNER), "--timeout", str(timeout),
                               "--", sys.executable, "-u", "-c", source],
                              capture_output=True, text=True, env=environment, timeout=8)

    def test_success_and_fresh_save_directory(self):
        code = "import os; from pathlib import Path; print('DATA=' + os.environ['XDG_DATA_HOME']); print('ordinary output')"
        first = self.execute(code)
        second = self.execute(code)
        self.assertEqual(first.returncode, 0, first.stderr)
        self.assertIn("ordinary output", first.stdout)
        a = next(line[5:] for line in first.stdout.splitlines() if line.startswith("DATA="))
        b = next(line[5:] for line in second.stdout.splitlines() if line.startswith("DATA="))
        self.assertNotEqual(a, b)
        self.assertEqual(Path(a).parent, Path(self.directory.name))

    def test_only_successful_private_shader_cache_is_removed(self):
        source = """
import os
from pathlib import Path
data = Path(os.environ["XDG_DATA_HOME"])
app = data / "godot/app_userdata/Game"
cache = app / "shader_cache"
cache.mkdir(parents=True)
(cache / "shader.cache").touch()
(app / "save.cfg").touch()
(app.parent / "Linked").symlink_to(data.parent)
print(app)
"""
        shared = Path(self.directory.name) / "shader_cache"
        shared.mkdir()
        for status in (0, 3):
            result = self.execute(source + f"raise SystemExit({status})")
            self.assertEqual(result.returncode, status, result.stderr)
            app = Path(result.stdout.splitlines()[-1])
            self.assertTrue((app / "save.cfg").exists())
            self.assertTrue(shared.exists())
            self.assertEqual((app / "shader_cache/shader.cache").exists(), status != 0)

    def test_logged_error_cannot_exit_green(self):
        result = self.execute("print('ERROR: failed to load scene')")
        self.assertEqual(result.returncode, 1, result.stdout)

    def test_wrapped_crash_cannot_exit_green(self):
        result = self.execute("print('Scenario passed.'); print('handle_crash: Program crashed with signal 11')")
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("Scenario stopped: logged error", result.stdout)

    def test_fragmented_crash_stops_hung_wrapper_and_keeps_trace(self):
        source = "import sys,time; sys.stdout.write('handle_crash: Program cra'); sys.stdout.flush(); time.sleep(.05); print('shed with signal 11'); print('GDScript backtrace: res://tests/focus.gd:6'); time.sleep(60)"
        start = time.monotonic()
        result = self.execute(source)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertLess(time.monotonic() - start, 3)
        self.assertIn("focus.gd:6", result.stdout)

    def test_quoted_crash_description_is_not_a_failure(self):
        result = self.execute("print('Expected message: handle_crash: Program crashed with signal 11')")
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_driver_context_loss_cannot_exit_green(self):
        result = self.execute("print('Scenario passed.'); print('amdgpu: The CS has cancelled because the context is lost. This context is innocent.')")
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertIn("Scenario stopped: logged error", result.stdout)

    def test_partial_driver_context_loss_stops_hung_child(self):
        source = "import sys,time; print('Scenario passed.'); sys.stdout.write('amdgpu: The CS has cancelled because the con'); sys.stdout.flush(); time.sleep(.05); print('text is lost. This context is innocent.'); time.sleep(60)"
        start = time.monotonic()
        result = self.execute(source)
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertLess(time.monotonic() - start, 3)

    def test_driver_information_is_not_an_error(self):
        result = self.execute("print('amdgpu: ordinary driver information'); print('Expected diagnostic: amdgpu: context is lost.')")
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_partial_colored_assertion_stops_hung_child_and_keeps_trace(self):
        start = time.monotonic()
        result = self.execute("import sys,time; sys.stdout.write('\\x1b[31mSCRIPT ER');sys.stdout.flush();time.sleep(.05);print('ROR: Assertion failed\\x1b[0m');print('at: res://tests/example.gd:17');time.sleep(60)")
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertLess(time.monotonic() - start, 3)
        self.assertIn("example.gd:17", result.stdout)
        self.assertIn("Scenario stopped: logged error", result.stdout)

    def test_timeout_without_output(self):
        result = self.execute("import time; time.sleep(60)", timeout=.2)
        self.assertEqual(result.returncode, 124, result.stdout)

    def test_closed_stdout_still_obeys_timeout(self):
        result = self.execute("import os,time;os.close(1);os.close(2);time.sleep(60)", timeout=.2)
        self.assertEqual(result.returncode, 124, result.stdout)

    def test_logged_error_then_closed_output_still_stops_promptly(self):
        start = time.monotonic()
        result = self.execute("import os,time;print('SCRIPT ERROR: assertion',flush=True);os.close(1);os.close(2);time.sleep(60)")
        self.assertEqual(result.returncode, 1, result.stdout)
        self.assertLess(time.monotonic() - start, 3)

    def test_nonzero_child_exit_is_preserved(self):
        result = self.execute("import sys;print('failing');sys.exit(23)")
        self.assertEqual(result.returncode, 23, result.stdout)

    def test_error_words_inside_normal_output_are_not_failures(self):
        result = self.execute("print('Expected message contains ERROR: but is not a Godot diagnostic')")
        self.assertEqual(result.returncode, 0, result.stdout)

    @unittest.skipUnless(os.name == "posix" and Path("/proc").exists(), "Linux process-group audit")
    def test_descendant_ignoring_term_does_not_survive_failure(self):
        child = ("import os,signal,time;from pathlib import Path;"
                 "signal.signal(signal.SIGTERM,signal.SIG_IGN);"
                 "Path(os.environ['XDG_DATA_HOME'],'ready').touch();time.sleep(60)")
        source = ("import os,subprocess,sys,time;from pathlib import Path;"
                  "p=subprocess.Popen([sys.executable,'-u','-c'," + repr(child) + "]);"
                  "print('CHILD_PID='+str(p.pid),flush=True);"
                  "ready=Path(os.environ['XDG_DATA_HOME'],'ready')\n"
                  "for _ in range(100):\n"
                  " if ready.exists(): break\n"
                  " time.sleep(.01)\n"
                  "assert ready.exists()\n"
                  "print('SCRIPT ERROR: owned descendant test',flush=True)\n"
                  "time.sleep(60)")
        result = self.execute(source)
        self.assertEqual(result.returncode, 1, result.stdout)
        pid = int(next(line[10:] for line in result.stdout.splitlines() if line.startswith("CHILD_PID=")))
        state_file = Path("/proc") / str(pid) / "stat"
        state = state_file.read_text().rsplit(")", 1)[1].split()[0] if state_file.exists() else None
        self.assertIn(state, (None, "Z"), "The owned descendant must be stopped, not left running")


if __name__ == "__main__":
    unittest.main()
