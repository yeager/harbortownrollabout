"""Deterministic counter and pressure checks for the Linux benchmark gate."""

import importlib.util
import tempfile
import unittest
from pathlib import Path


SCRIPT = Path(__file__).resolve().parents[1] / "tools/benchmark_ccd_guard.py"
spec = importlib.util.spec_from_file_location("benchmark_ccd_guard", SCRIPT)
guard = importlib.util.module_from_spec(spec)
spec.loader.exec_module(guard)


class BenchmarkCcdGuardTests(unittest.TestCase):
    def test_core_ranges_and_actual_core_counters(self):
        self.assertEqual(guard.parse_cores("0-1,4,1"), (0, 1, 4))
        with tempfile.TemporaryDirectory() as directory:
            stat = Path(directory) / "stat"
            stat.write_text("cpu 99 0 0 0 0 0 0 0\n"
                            "cpu0 40 0 20 100 5 2 3 0\n"
                            "cpu1 20 0 10 100 4 1 1 0\n")
            self.assertEqual(guard.cpu_busy_ticks(stat, (0, 1)), 97)
            with self.assertRaises(ValueError):
                guard.cpu_busy_ticks(stat, (0, 2))

    def test_subtracts_only_owned_cpu_and_keeps_memory_full(self):
        self.assertAlmostEqual(guard.unrelated_cores(130, 100, 1.0),
                               30 / guard.TICKS_PER_SECOND)
        self.assertEqual(guard.unrelated_cores(50, 80, 1.0), 0.0)
        with tempfile.TemporaryDirectory() as directory:
            pressure = Path(directory) / "pressure"
            pressure.write_text("some avg10=9.0 avg60=8.0 total=1\n"
                                "full avg10=1.5 avg60=0.2 total=2\n")
            self.assertEqual(guard.memory_full(pressure), (1.5, 0.2))

    def test_rejects_worker_thread_outside_measured_cores(self):
        with tempfile.TemporaryDirectory() as directory:
            tasks = Path(directory) / "42" / "task"
            (tasks / "42").mkdir(parents=True)
            (tasks / "43").mkdir()
            affinity = lambda tid: {0, 1} if tid == 42 else {8}
            self.assertFalse(guard.confined_threads(Path(directory), 42, (0, 1), affinity))
            self.assertTrue(guard.confined_threads(Path(directory), 42, (0, 1),
                                                   lambda tid: {0, 1}))


if __name__ == "__main__":
    unittest.main()
