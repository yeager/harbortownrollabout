"""Leave room for the moon rabbit's counter tap before speech ducking starts."""
from pathlib import Path
import struct
import wave


def pad(path):
    with wave.open(str(path), "rb") as src:
        params = src.getparams()
        assert params.sampwidth == 2 and params.nchannels == 1
        data = src.readframes(params.nframes)
    first = next(i for i, (x,) in enumerate(struct.iter_unpack("<h", data)) if abs(x) >= 330)
    gap = round(.32 * params.framerate) - first
    if gap > 0:
        with wave.open(str(path), "wb") as dst:
            dst.setparams(params)
            dst.writeframes(bytes(2 * gap) + data)


if __name__ == "__main__":
    for clip in (Path(__file__).resolve().parents[1] / "audio/voices").glob("*_figurine_returned.wav"):
        pad(clip)
