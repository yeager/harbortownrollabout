#!/usr/bin/env python3
"""Stop a local benchmark when Linux memory stalls invalidate its timing."""

import argparse
import os
import re
import signal
import subprocess
import sys
import time
from pathlib import Path


PRESSURE_FILE = Path("/proc/pressure/memory")


def full_average(path: Path, window: str) -> float:
    for line in path.read_text().splitlines():
        if not line.startswith("full "):
            continue
        match = re.search(r"\b" + re.escape(window) + r"=([0-9.]+)", line)
        if match:
            return float(match.group(1))
    raise ValueError(f"Missing full {window} in {path}")


def stop_group(process: subprocess.Popen) -> None:
    if process.poll() is not None:
        return
    os.killpg(process.pid, signal.SIGINT)
    try:
        process.wait(timeout=5)
    except subprocess.TimeoutExpired:
        os.killpg(process.pid, signal.SIGKILL)
        process.wait()


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pressure-file", type=Path, default=PRESSURE_FILE)
    parser.add_argument("--preflight-avg60", type=float, default=2.0)
    parser.add_argument("--abort-avg10", type=float, default=5.0)
    parser.add_argument("--abort-samples", type=int, default=3)
    parser.add_argument("--sample-seconds", type=float, default=1.0)
    parser.add_argument("command", nargs=argparse.REMAINDER)
    args = parser.parse_args()
    command = args.command[1:] if args.command[:1] == ["--"] else args.command
    if not command or args.abort_samples < 1 or args.sample_seconds <= 0:
        parser.error("a command, positive sample interval and at least one abort sample are required")
    preflight = full_average(args.pressure_file, "avg60")
    if preflight > args.preflight_avg60:
        print(f"Benchmark rejected before launch: memory full avg60={preflight:.2f}%", file=sys.stderr)
        return 2
    process = subprocess.Popen(command, start_new_session=True)
    over_limit = 0
    try:
        while process.poll() is None:
            time.sleep(args.sample_seconds)
            if process.poll() is not None:
                break
            current = full_average(args.pressure_file, "avg10")
            over_limit = over_limit + 1 if current > args.abort_avg10 else 0
            if over_limit >= args.abort_samples:
                print(f"Benchmark invalid: memory full avg10={current:.2f}% for {over_limit} samples", file=sys.stderr)
                stop_group(process)
                return 3
        return process.returncode
    except (KeyboardInterrupt, OSError, ValueError):
        stop_group(process)
        raise


if __name__ == "__main__":
    sys.exit(main())
