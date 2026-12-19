#!/usr/bin/env python3
"""Extract a local audition candidate from the supplied tram warning video.

Requires FFmpeg and NumPy. Does not install audio in the game or upload media.
"""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import wave

import numpy as np


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("output", type=Path)
    parser.add_argument("--start", type=float, default=.68)
    parser.add_argument("--duration", type=float, default=2.535)
    args = parser.parse_args()
    if not args.source.is_file() or args.start < 0 or args.duration <= .03:
        parser.error("Provide an existing source and a positive interval longer than 30 ms")
    if args.output.exists() or args.output.with_suffix(".json").exists():
        parser.error("Output or metadata already exists")
    rate = 24000
    decoded = subprocess.run([
        "ffmpeg", "-v", "error", "-nostdin", "-i", str(args.source),
        "-map", "0:a:0", "-ac", "2", "-ar", str(rate),
        "-f", "f32le", "-"
    ], capture_output=True, check=True).stdout
    stereo = np.frombuffer(decoded, dtype="<f4").reshape(-1, 2)
    begin, end = round(args.start * rate), round((args.start + args.duration) * rate)
    if end > len(stereo):
        parser.error("Requested interval extends beyond the source audio")
    clip = stereo[begin:end, 0].copy()
    if not np.isfinite(clip).all() or not np.any(clip):
        parser.error("Requested interval contains no usable audio")
    gain = .5 / float(np.max(np.abs(clip)))
    clip *= gain
    fade = round(.015 * rate)
    clip[:fade] *= np.linspace(0, 1, fade)
    clip[-fade:] *= np.linspace(1, 0, fade)
    pcm = np.rint(clip * 32767).astype("<i2").tobytes()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(args.output), "wb") as target:
        target.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        target.writeframes(pcm)
    metadata = {
        "source_filename": args.source.name,
        "stream": "first audio stream", "channel": "left",
        "start_seconds": args.start, "duration_seconds": len(clip) / rate,
        "sample_rate": rate, "gain": gain, "fade_seconds": .015,
        "pcm_sha256": hashlib.sha256(pcm).hexdigest(),
        "status": "local audition candidate, not installed in game"
    }
    args.output.with_suffix(".json").write_text(json.dumps(metadata, indent=2) + "\n")
    print(args.output)


if __name__ == "__main__":
    main()
