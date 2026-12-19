"""Check the pitch and transitions in the uncompressed two-tone sirens."""
from pathlib import Path
import unittest
import wave

import numpy as np


class SirenLoops(unittest.TestCase):
    def test_two_tone(self):
        for name, interval, pairs, tones in (
            ("ambulance", .5, 4, (480, 620)),
            ("fire", .8, 3, (390, 540)),
        ):
            with self.subTest(siren=name):
                path = Path(__file__).resolve().parents[1] / "audio" / f"siren_{name}.wav"
                with wave.open(str(path)) as stream:
                    rate = stream.getframerate()
                    self.assertEqual((rate, stream.getnchannels(), stream.getsampwidth()), (24000, 1, 2))
                    data = np.frombuffer(stream.readframes(stream.getnframes()), "<i2").astype(float)
                block = round(rate * interval)
                np.testing.assert_array_equal(data, np.tile(data[:2 * block], pairs))
                self.assertAlmostEqual(np.std(data), 7111, delta=5)
                for i, tone in enumerate(tones):
                    middle = data[i * block + rate // 10:(i + 1) * block - rate // 10]
                    peak = np.argmax(abs(np.fft.rfft(middle)))
                    self.assertAlmostEqual(peak * rate / len(middle), tone)
                # The highest intentional harmonic is 1860 Hz. Analyze the
                # complete loop without a window to include its wrap point.
                spectrum = np.fft.rfft(data)
                high = spectrum[round(4000 * len(data) / rate):]
                self.assertLess(np.linalg.norm(high) / np.linalg.norm(spectrum), 1e-4)
