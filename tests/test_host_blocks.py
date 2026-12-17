import importlib.util
from pathlib import Path
import unittest

spec = importlib.util.spec_from_file_location('host_blocks', Path(__file__).resolve().parents[1] / 'tools/summarize_host_blocks.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


class HostBlockTests(unittest.TestCase):
    def fixture(self):
        return {'status': 'complete', 'records': [{'block': 0, 'enabled': False,
            'host_start': {'unix_usec': 1000000, 'ticks_usec': 100},
            'host_end': {'unix_usec': 2000000, 'ticks_usec': 1000100}}]}

    def row(self, usec, duration=1000):
        return {'unix_ns': usec * 1000, 'monotonic_ns': 0,
                'sample_finished_monotonic_ns': duration * 1000,
                'hardware': {'gpu/test/busy_percent': 42}}

    def test_only_fully_contained_samples(self):
        report = module.summarize(self.fixture(), [self.row(1000000), self.row(1500000), self.row(1949500), {'event': 'exit'}])
        self.assertEqual(report['blocks'][0]['samples'], 1)
        self.assertEqual(report['blocks'][0]['hardware']['gpu/test/busy_percent']['median'], 42)

    def test_pressure_deltas_and_counter_reset(self):
        a, b = self.row(1200000), self.row(1800000)
        a['monotonic_ns'], a['sample_finished_monotonic_ns'] = 1000000000, 1001000000
        b['monotonic_ns'], b['sample_finished_monotonic_ns'] = 1600000000, 1601000000
        a['io'] = {'full': {'total': '100'}}
        b['io'] = {'full': {'total': '300100'}}
        report = module.summarize(self.fixture(), [a, b])
        self.assertEqual(report['blocks'][0]['pressure']['io/full']['stall_fraction'], .5)
        b['io']['full']['total'] = '99'
        with self.assertRaises(ValueError): module.summarize(self.fixture(), [a, b])

    def test_process_identity_and_counter_reset(self):
        a, b = self.row(1200000), self.row(1800000)
        counters = {'starttime_ticks': 1, 'minor_faults': 5, 'major_faults': 1,
                    'user_ticks': 20, 'system_ticks': 3}
        a['process_fault_counters'] = counters.copy()
        b['process_fault_counters'] = counters.copy()
        b['process_fault_counters']['user_ticks'] = 30
        self.assertEqual(module.summarize(self.fixture(), [a, b])['blocks'][0]['process_counter_delta']['user_ticks'], 10)
        b['process_fault_counters']['starttime_ticks'] = 2
        with self.assertRaises(ValueError): module.summarize(self.fixture(), [a, b])
        b['process_fault_counters']['starttime_ticks'] = 1
        b['process_fault_counters']['major_faults'] = 0
        with self.assertRaises(ValueError): module.summarize(self.fixture(), [a, b])

    def test_reject_incomplete_jump_and_missing_samples(self):
        meta = self.fixture()
        meta['status'] = 'running'
        with self.assertRaises(ValueError): module.summarize(meta, [])
        meta = self.fixture()
        meta['records'][0]['host_end']['unix_usec'] += 10000
        with self.assertRaises(ValueError): module.summarize(meta, [self.row(1500000)])
        with self.assertRaises(ValueError): module.summarize(self.fixture(), [])


if __name__ == '__main__': unittest.main()
