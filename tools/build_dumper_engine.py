"""Render a steady articulated hauler loop from a local Firing Order checkout."""
import hashlib
from pathlib import Path
import subprocess
import sys
import tempfile

import numpy as np
from scipy import signal
from scipy.io import wavfile

# https://github.com/Meenic/firing-order/tree/2f74473149e094b00201583b7b38842c8f90b2c6
SOURCE_SHA256 = "22d86aeeff58b2af98488c68bd99ab933b1916e41963249dc115ff655227eea6"
RENDERER = r"""
#define FIRING_ORDER_NO_APP
#include "firing-order.cpp"
int main() {
    auto spec = makeEngines().at(15);
    Engine engine(spec);
    Studio studio;
    engine.warmStart();
    engine.hold(1200, 0.38);
    std::vector<float> stereo(48000 * 8 * 2);
    studio.render(engine, stereo.data(), stereo.size() / 2);
    return std::fwrite(stereo.data(), sizeof(float), stereo.size(), stdout) != stereo.size();
}
"""


def render(source):
    if hashlib.sha256(source.read_bytes()).hexdigest() != SOURCE_SHA256:
        raise ValueError("Expected the pinned firing-order.cpp")
    with tempfile.TemporaryDirectory() as folder:
        root = Path(folder)
        (root / "render.cpp").write_text(RENDERER)
        subprocess.run(["g++", "-std=c++17", "-O2", "-I", str(source.parent),
                        str(root / "render.cpp"), "-o", str(root / "render")], check=True)
        raw = subprocess.check_output([str(root / "render")])
    stereo = np.frombuffer(raw, dtype=np.float32).reshape(-1, 2)
    mono = signal.resample_poly(stereo.mean(axis=1, dtype=np.float64), 1, 2)
    mono = signal.sosfilt(signal.butter(2, 32, 'highpass', fs=24000, output='sos'), mono)
    # At 1200 rpm a four-stroke cycle takes 100 ms. Align 28 cycles and
    # blend four more into the start after the turbo has settled.
    loop = mono[96000:163200].copy()
    blend = np.sin(np.linspace(0, np.pi / 2, 9600)) ** 2
    loop[:9600] = mono[163200:172800] * (1 - blend) + loop[:9600] * blend
    loop -= loop.mean()
    loop *= 0.15 / np.std(loop)
    if not np.max(np.abs(loop)) < 0.98:
        raise ValueError("Insufficient peak headroom")
    return np.rint(loop * 32767).astype('<i2')


if __name__ == "__main__":
    wavfile.write(Path(sys.argv[2]), 24000, render(Path(sys.argv[1]).resolve()))
