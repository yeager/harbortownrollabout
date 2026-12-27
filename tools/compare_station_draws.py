#!/usr/bin/env python3
"""Compare Station rendering work using two CSVs and their matching game logs.

This measures counts only. The logs do not establish comparable host pressure.
"""

import argparse
import csv
import math
import re
import statistics
from pathlib import Path

MATCH = (
    "frame", "world_x", "world_z", "window_focused", "scale_3d", "view_range_m",
    "sun_shadow_range_m", "mesh_lod_threshold_px", "darkness", "building_occlusion_enabled",
    "depth_prepass_configured", "player_warning_lights", "player_siren_enabled",
)
COUNTERS = ("draw_calls", "primitives")


def read_run(path, log):
    text = log.read_text(encoding="utf-8")
    if "ERROR:" in text or "Benchmark rejected" in text:
        raise ValueError(f"{log}: failed benchmark")
    identity = []
    for label in ("Player path checksum", "Traffic trajectory checksum"):
        values = re.findall(rf"^{label}: (\d+)\b", text, re.MULTILINE)
        if len(values) != 1:
            raise ValueError(f"{log}: expected one {label}")
        identity.append(values[0])
    with path.open(encoding="utf-8-sig", newline="") as stream:
        reader = csv.DictReader(stream)
        header = reader.fieldnames or []
        if len(set(header)) != len(header) or not set(MATCH + COUNTERS).issubset(header):
            raise ValueError(f"{path}: missing or duplicate Station columns")
        rows = list(reader)
    if not rows or re.findall(r"^Unfocused frames: (\d+/\d+)\b", text, re.MULTILINE) != [f"0/{len(rows)}"]:
        raise ValueError(f"{log}: focus or sample count mismatch")
    for number, row in enumerate(rows, 1):
        if None in row or None in row.values() or row["frame"] != str(number) or row["window_focused"] != "1":
            raise ValueError(f"{path}: invalid or unfocused frame {number}")
        if not all(math.isfinite(float(row[k])) for k in MATCH) or any(int(row[k]) <= 0 for k in COUNTERS):
            raise ValueError(f"{path}: invalid data at frame {number}")
    return identity, header, rows


def compare(original, candidate):
    ids, header, before = original
    other_ids, other_header, after = candidate
    if ids != other_ids or header != other_header or len(before) != len(after):
        raise ValueError("Route checksums, capture columns or frame counts differ")
    for a, b in zip(before, after):
        for key in MATCH:
            if a[key] != b[key]:
                raise ValueError(f"Frame {a['frame']} differs in {key}")
    return {key: [int(a[key]) - int(b[key]) for a, b in zip(before, after)] for key in COUNTERS}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("original_csv", "original_log", "candidate_csv", "candidate_log"):
        parser.add_argument(name, type=Path)
    args = parser.parse_args()
    try:
        results = compare(read_run(args.original_csv, args.original_log),
                          read_run(args.candidate_csv, args.candidate_log))
    except (OSError, ValueError, csv.Error) as error:
        parser.error(str(error))
    print(f"Matched {len(results['draw_calls'])} frames. Positive savings favour the candidate.")
    for name, values in results.items():
        print(f"{name} savings | median {statistics.median(values):g} | mean {statistics.mean(values):.2f} | "
              f"range {min(values)} to {max(values)} | fewer {sum(v > 0 for v in values)} | "
              f"more {sum(v < 0 for v in values)}")


if __name__ == "__main__":
    main()
