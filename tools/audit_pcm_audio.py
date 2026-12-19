#!/usr/bin/env python3
"""Inspect 16-bit PCM WAV assets without modifying them.

Full-scale samples are reported separately from decoding failures. A peak at
full scale alone does not establish audible clipping.
"""
import argparse
import array
import itertools
import json
from pathlib import Path
import sys
import wave


def inspect(root):
    result = {"pcm16_files": 0, "other_formats": [], "errors": [],
              "silent": [], "full_scale": []}
    for path in sorted(root.rglob("*.wav")):
        name = path.relative_to(root).as_posix()
        try:
            with wave.open(str(path)) as stream:
                frames = stream.getnframes()
                width = stream.getsampwidth()
                channels = stream.getnchannels()
                raw = stream.readframes(frames)
                if frames == 0 or len(raw) != frames * width * channels:
                    raise ValueError("Empty or truncated PCM data")
                if width != 2:
                    result["other_formats"].append(name)
                    continue
            samples = array.array("h", raw)
            if sys.byteorder != "little":
                samples.byteswap()
            result["pcm16_files"] += 1
            if not any(samples):
                result["silent"].append(name)
            # Inspect each channel independently so interleaving cannot hide a plateau.
            longest = 0
            full_count = 0
            for channel in range(channels):
                values = samples[channel::channels]
                full_count += sum(abs(value) >= 32767 for value in values)
                longest = max(longest, max(
                    (sum(1 for _ in group) for value, group in itertools.groupby(values)
                     if abs(value) >= 32767), default=0))
            if full_count:
                result["full_scale"].append({
                    "file": name, "samples": full_count,
                    "longest_identical_run": longest})
        except (OSError, EOFError, ValueError, wave.Error) as error:
            result["errors"].append({"file": name, "error": str(error)})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", nargs="?", type=Path, default=Path("audio"))
    args = parser.parse_args()
    if not args.directory.is_dir():
        parser.error("Audio directory does not exist")
    report = inspect(args.directory)
    print(json.dumps(report, ensure_ascii=False, indent=2))
    return int(bool(report["errors"] or report["silent"] or
                    not report["pcm16_files"]))


if __name__ == "__main__":
    sys.exit(main())
