#!/usr/bin/env python3
"""Compare slow intervals in gameplay captures and station benchmark CSVs."""

import argparse
import csv
import math
import statistics
from pathlib import Path


SCHEDULER_FIELDS = tuple(
    f"{phase}_{counter}"
    for phase in ("draw", "update")
    for counter in ("running_ms", "runnable_wait_ms", "major_faults", "read_bytes", "write_bytes", "host_io_some_ms")
)


def percentile(values, fraction):
    ordered = sorted(values)
    return ordered[math.ceil(len(ordered) * fraction) - 1]


def summarize(path, limit, require_focus=False):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        lines = list(stream)
        rows = list(csv.DictReader(line for line in lines if not line.startswith("#")))
    if not rows or "frame_ms" not in rows[0] or "window_focused" not in rows[0]:
        raise ValueError(f"{path}: expected frame_ms and window_focused columns and sample rows")

    for index, row in enumerate(rows, start=1):
        if None in row or any(value is None for value in row.values()):
            raise ValueError(f"{path}: sample {index} has an incomplete or extra column")
        try:
            frame_ms = float(row["frame_ms"])
        except ValueError:
            raise ValueError(f"{path}: sample {index} has an invalid frame time") from None
        if not math.isfinite(frame_ms) or frame_ms < 0:
            raise ValueError(f"{path}: sample {index} needs a finite, nonnegative frame time")
        if row["window_focused"] not in ("0", "1"):
            raise ValueError(f"{path}: sample {index} has an invalid window focus value")
        for field in row:
            if field.startswith("pipelines_"):
                try:
                    count = int(row[field])
                except ValueError:
                    raise ValueError(f"{path}: sample {index} has an invalid {field}") from None
                if count < 0:
                    raise ValueError(f"{path}: sample {index} has a negative {field}")

    print(path)
    for line in lines:
        if line.startswith(("# Game version:", "# Processor:", "# System:", "# Engine build:", "# Renderer:", "# Graphics memory:")):
            print("  " + line.removeprefix("# ").strip())
    first_sample = 0 if "frame" in rows[0] else 1
    if first_sample:
        print(f"  Entry interval: {float(rows[0]['frame_ms']):.2f} ms (excluded)")
    focused = [
        index for index in range(first_sample, len(rows))
        if rows[index]["window_focused"] == "1"
    ]
    unfocused = len(rows) - first_sample - len(focused)
    if unfocused:
        if require_focus:
            raise ValueError(f"{path}: rejected comparison capture with {unfocused} unfocused intervals")
        print(f"  Warning: {unfocused} unfocused intervals excluded; this is a partial capture")
    times = [float(rows[index]["frame_ms"]) for index in focused]
    print(f"  In focus: {len(times)}/{len(rows) - first_sample}")
    if not times:
        return
    print(
        f"  Median {statistics.median(times):.2f} ms | "
        f"p95 {percentile(times, .95):.2f} ms | max {max(times):.2f} ms"
    )
    for field in SCHEDULER_FIELDS:
        if field not in rows[0]:
            continue
        # The Linux sampler leaves unavailable counters empty.
        values = []
        for index in focused:
            raw = rows[index][field]
            if not raw:
                continue
            value = float(raw)
            if not math.isfinite(value) or value < 0:
                raise ValueError(f"{path}: sample {index + 1} has an invalid {field}")
            values.append(value)
        if values:
            print(f"  {field} ({len(values)}/{len(focused)}) | median {statistics.median(values):.3f} "
                  f"| p95 {percentile(values, .95):.3f} | max {max(values):.3f}")
    pipeline_columns = [name for name in rows[0] if name.startswith("pipelines_")]
    slowest = sorted(focused, key=lambda index: float(rows[index]["frame_ms"]), reverse=True)
    for index in slowest[:limit]:
        row = rows[index]
        prior = rows[index - 1] if index else None
        context = []
        for field in (
            "world_x", "world_z", "night_blend", "darkness", "scale_3d",
            "sun_shadow_range_m", "game_update_ms", "frame_setup_cpu_ms", "physics_process_ms",
            "render_server_span_ms", "render_setup_cpu_ms", "prior_sample_readback_ms", "harness_preparation_ms", "process_frame_wait_ms", "render_cpu_ms", "render_gpu_ms",
            "viewport_render_cpu_ms", "viewport_render_gpu_ms", *SCHEDULER_FIELDS,
        ):
            if row.get(field):
                context.append(f"{field}={row[field]}")
        if prior:
            for field in pipeline_columns:
                if row.get(field) and prior.get(field):
                    change = int(row[field]) - int(prior[field])
                    if change:
                        context.append(f"{field} {change:+d}")
        suffix = " | " + " ".join(context) if context else ""
        print(f"  Frame {row.get('frame', index + 1)} | {float(row['frame_ms']):.2f} ms{suffix}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("captures", nargs="+", type=Path)
    parser.add_argument("--limit", type=int, default=5, help="slowest focused intervals per capture")
    parser.add_argument("--require-focus", action="store_true", help="reject any capture with unfocused measured intervals")
    args = parser.parse_args()
    if args.limit < 0:
        parser.error("--limit cannot be negative")
    for path in args.captures:
        try:
            summarize(path, args.limit, args.require_focus)
        except (OSError, ValueError, csv.Error) as error:
            parser.exit(1, f"{error}\n")


if __name__ == "__main__":
    main()
