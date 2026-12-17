"""Exercise the external sampler without loading the game or player settings."""
import json
import importlib.util
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

RUNNER = Path(__file__).resolve().parents[1] / 'tools/profile_host_pressure.py'
spec = importlib.util.spec_from_file_location('host_pressure_profile', RUNNER)
profile = importlib.util.module_from_spec(spec)
spec.loader.exec_module(profile)


class FaultCounterTests(unittest.TestCase):
    def test_field_numbers_with_parentheses_in_comm(self):
        fields = ['S'] + [str(number) for number in range(4, 53)]
        result = profile.fault_counters('123 (a ) tricky name) ' + ' '.join(fields))
        self.assertEqual(result, {'minor_faults': 10, 'major_faults': 12,
                                  'user_ticks': 14, 'system_ticks': 15,
                                  'starttime_ticks': 22})

    def test_missing_process_is_tolerated(self):
        result = profile.snapshot(-1)
        self.assertNotIn('process_fault_counters', result)
        self.assertIn('monotonic_ns', result)



class HardwareSamplerTests(unittest.TestCase):
    def test_numeric_optional_sensors_and_one_time_discovery(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            fixtures = {
                "devices/system/cpu/cpufreq/policy0/scaling_cur_freq": "1800000",
                "class/drm/card1/device/gpu_busy_percent": "42",
                "class/drm/card1/device/hwmon/hwmon6/temp1_input": "51000",
                "class/drm/card1/device/hwmon/hwmon6/freq1_input": "700000000",
                "class/drm/card1/device/hwmon/hwmon6/power1_average": "9000000",
                "class/drm/card1-HDMI-A-1/device/gpu_busy_percent": "99",
            }
            for name, value in fixtures.items():
                path = root / name
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(value)
            sampler = profile.HardwareSampler(root)
            values = sampler.sample()
            self.assertEqual(len(values), 5)
            self.assertEqual(values["gpu/card1/busy_percent"], 42)
            self.assertEqual(values["cpu/policy0/scaling_cur_freq_khz"], 1800000)
            (root / "class/drm/card1/device/gpu_busy_percent").write_text("unavailable")
            (root / "class/drm/card1/device/hwmon/hwmon6/temp1_input").unlink()
            self.assertEqual(len(sampler.sample()), 3)
            row = profile.snapshot(-1, sampler)
            self.assertEqual(row["hardware"], sampler.sample())
            self.assertGreaterEqual(row["sample_finished_monotonic_ns"], row["monotonic_ns"])

    def test_absent_sysfs(self):
        with tempfile.TemporaryDirectory() as directory:
            self.assertEqual(profile.HardwareSampler(Path(directory)).sample(), {})


@unittest.skipUnless(Path('/proc/pressure/io').exists(), 'Linux PSI required')
class HostPressureTests(unittest.TestCase):
    def run_probe(self, destination, source, timeout='5'):
        return subprocess.run([sys.executable, str(RUNNER), '--output', str(destination),
                               '--interval', '.03', '--timeout', timeout, '--',
                               sys.executable, '-c', source], capture_output=True, timeout=10)

    def test_samples_and_exit_code(self):
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / 'pressure.jsonl'
            result = self.run_probe(output, 'import time; time.sleep(.15); raise SystemExit(7)')
            self.assertEqual(result.returncode, 7, result.stderr)
            rows = [json.loads(line) for line in output.read_text().splitlines()]
            self.assertGreaterEqual(len(rows), 4)
            self.assertEqual(rows[-1]['returncode'], 7)
            self.assertFalse(rows[-1]['timed_out'])
            for row in rows[:-1]:
                self.assertIn('full', row['io'])
                self.assertGreaterEqual(row['sample_finished_monotonic_ns'], row['monotonic_ns'])
            faults = [row['process_fault_counters'] for row in rows if 'process_fault_counters' in row]
            self.assertTrue(faults)
            self.assertTrue(all(row['minor_faults'] >= 0 and row['major_faults'] >= 0 for row in faults))
            self.assertEqual(len({row['starttime_ticks'] for row in faults}), 1)
            clocks = [row['monotonic_ns'] for row in rows[:-1]]
            self.assertEqual(clocks, sorted(clocks))
            original = output.read_bytes()
            repeated = self.run_probe(output, 'raise SystemExit(0)')
            self.assertNotEqual(repeated.returncode, 0)
            self.assertEqual(output.read_bytes(), original)

    def test_timeout_terminates_owned_child(self):
        with tempfile.TemporaryDirectory() as directory:
            output = Path(directory) / 'pressure.jsonl'
            result = self.run_probe(output, 'import time; time.sleep(10)', '.08')
            self.assertEqual(result.returncode, 124, result.stderr)
            end = json.loads(output.read_text().splitlines()[-1])
            self.assertTrue(end['timed_out'])
            self.assertNotEqual(end['returncode'], 0)
            self.assertFalse(Path('/proc', str(end['pid'])).exists())


if __name__ == '__main__':
    unittest.main()
