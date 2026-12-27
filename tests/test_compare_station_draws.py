"""Reject mismatched Station routes before computing paired draw savings."""

import csv
import importlib.util
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parents[1] / "tools/compare_station_draws.py"
spec = importlib.util.spec_from_file_location("station", SCRIPT)
station = importlib.util.module_from_spec(spec)
spec.loader.exec_module(station)


class StationComparison(unittest.TestCase):
    def setUp(self):
        directory = tempfile.TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.path = Path(directory.name) / "drive.csv"
        self.log = self.path.with_suffix(".log")
        self.log.write_text("Player path checksum: 22 | finish: (0, 1)\n"
                            "Traffic trajectory checksum: 33\nUnfocused frames: 0/2\n")
        self.original = self.capture()

    def capture(self, **changes):
        row = dict.fromkeys(station.MATCH + station.COUNTERS, "1")
        with self.path.open("w", newline="") as stream:
            writer = csv.DictWriter(stream, fieldnames=row.keys())
            writer.writeheader()
            writer.writerow(row)
            row.update(frame="2", draw_calls="40", primitives="80")
            row.update(changes)
            writer.writerow(row)
        return station.read_run(self.path, self.log)

    def test_signed_changes(self):
        result = station.compare(self.original, self.capture(draw_calls="45", primitives="60"))
        self.assertEqual(result, {"draw_calls": [0, -5], "primitives": [0, 20]})

    def test_every_route_setting(self):
        for field in station.MATCH:
            with self.subTest(field=field), self.assertRaises(ValueError):
                station.compare(self.original, self.capture(**{field: "3"}))

    def test_bad_rows(self):
        for changes in ({"world_x": "nan"}, {"darkness": "inf"}, {"frame": "1"},
                        {"draw_calls": "-1"}, {"primitives": "0"}, {"window_focused": "0"}):
            with self.subTest(changes=changes), self.assertRaises(ValueError):
                self.capture(**changes)

    def test_reject_bad_log(self):
        original = self.log.read_text()
        for text in (original + original, original.replace("0/2", "0/3"),
                     original + "SCRIPT ERROR: failed", original + "Benchmark rejected",
                     original.replace("33", "34"), original.replace("22", "23")):
            with self.subTest(text=text), self.assertRaises(ValueError):
                self.log.write_text(text)
                station.compare(self.original, self.capture())


if __name__ == "__main__":
    unittest.main()
