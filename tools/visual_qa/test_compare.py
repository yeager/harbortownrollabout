"""Run with python -m unittest discover -s tools/visual_qa."""
import unittest

import numpy as np

from compare import measure


class ProfileTest(unittest.TestCase):
    def setUp(self):
        self.ref = np.zeros((40, 50), np.uint8)
        self.ref[10:30, 15:35] = 255

    def test_exact(self):
        self.assertEqual(measure(self.ref, self.ref),
                         dict(iou=1, mean_px=0, p95_px=0, missing=0, excess=0))

    def test_no_registration_after_translation(self):
        stats = measure(self.ref, np.roll(self.ref, 5, axis=1))
        self.assertAlmostEqual(stats['iou'], 300 / 500)
        self.assertEqual(stats['missing'], 100)
        self.assertEqual(stats['excess'], 100)
        self.assertEqual(stats['p95_px'], 5)

    def test_interior_gap(self):
        gap = self.ref.copy()
        gap[15:20, 20:25] = 0
        stats = measure(self.ref, gap)
        self.assertEqual(stats['missing'], 25)
        self.assertGreater(stats['mean_px'], 0)

    def test_invalid(self):
        for other in (self.ref[:-1], np.zeros_like(self.ref)):
            with self.assertRaises(ValueError):
                measure(self.ref, other)
