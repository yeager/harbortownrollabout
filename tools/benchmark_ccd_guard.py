#!/usr/bin/env python3
"""Reject Linux frame benchmarks with unrelated work on the measured CPU cores."""

import argparse
import json
import os
import time
from pathlib import Path


DEFAULT_CORES = tuple(range(0, 8)) + tuple(range(16, 24))
TICKS_PER_SECOND = os.sysconf("SC_CLK_TCK")


def parse_cores(value: str) -> tuple[int, ...]:
    cores = set()
    for part in value.split(","):
        endpoints = part.split("-")
        if len(endpoints) == 1:
            cores.add(int(endpoints[0]))
        elif len(endpoints) == 2:
            first, last = map(int, endpoints)
            if first > last:
                raise ValueError("CPU range starts after its end")
            cores.update(range(first, last + 1))
        else:
            raise ValueError("Invalid CPU range")
    if not cores or min(cores) < 0:
        raise ValueError("CPU list must contain nonnegative cores")
    return tuple(sorted(cores))


def cpu_busy_ticks(stat_path: Path, cores: tuple[int, ...]) -> int:
    wanted = {f"cpu{core}" for core in cores}
    found = {}
    for line in stat_path.read_text().splitlines():
        fields = line.split()
        if fields and fields[0] in wanted:
            values = [int(value) for value in fields[1:]]
            if len(values) < 5:
                raise ValueError("Incomplete CPU counters")
            found[fields[0]] = sum(values) - values[3] - values[4]
    if len(found) != len(wanted):
        raise ValueError("Missing benchmark CPU in /proc/stat")
    return sum(found.values())


def process_ticks(proc_root: Path, pid: int) -> int:
    if not pid:
        return 0
    total = 0
    for task in (proc_root / str(pid) / "task").iterdir():
        try:
            fields = (task / "stat").read_text().rsplit(")", 1)[1].split()
            total += int(fields[11]) + int(fields[12])
        except (FileNotFoundError, ProcessLookupError):
            continue
    return total


def confined_threads(proc_root: Path, pid: int, cores: tuple[int, ...], affinity=os.sched_getaffinity) -> bool:
    """Require every live thread's allowed CPUs to stay inside the measured set."""
    if not pid:
        return True
    tasks = proc_root / str(pid) / "task"
    tids = [int(task.name) for task in tasks.iterdir()]
    if not tids:
        return False
    for tid in tids:
        try:
            if not set(affinity(tid)).issubset(cores):
                return False
        except ProcessLookupError:
            continue
    return True


def memory_full(pressure_path: Path) -> tuple[float, float]:
    for line in pressure_path.read_text().splitlines():
        if line.startswith("full "):
            fields = dict(field.split("=", 1) for field in line.split()[1:])
            return float(fields["avg10"]), float(fields["avg60"])
    raise ValueError("Missing full memory pressure")


def unrelated_cores(busy_delta: int, owned_delta: int, elapsed: float) -> float:
    return max(0.0, busy_delta - max(0, owned_delta)) / TICKS_PER_SECOND / elapsed


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cores", default="0-7,16-23", help="Measured Linux CPUs")
    parser.add_argument("--pid", type=int, default=0, help="Measured Godot PID confined to --cores")
    parser.add_argument("--seconds", type=int, default=30)
    parser.add_argument("--threshold", type=float, default=0.25)
    parser.add_argument("--memory-full-avg60", type=float, default=2.0)
    parser.add_argument("--memory-full-avg10", type=float, default=5.0)
    args = parser.parse_args()
    try:
        cores = parse_cores(args.cores)
        if args.seconds < 1 or args.threshold < 0 or args.pid < 0:
            raise ValueError("Seconds must be positive; threshold and PID cannot be negative")
        if args.pid and not confined_threads(Path("/proc"), args.pid, cores):
            raise ValueError("Measured thread affinity extends outside selected cores")
        stat_path = Path("/proc/stat")
        proc_root = Path("/proc")
        pressure_path = Path("/proc/pressure/memory")
        previous_busy = cpu_busy_ticks(stat_path, cores)
        previous_owned = process_ticks(proc_root, args.pid)
        high_memory = 0
        for sample in range(1, args.seconds + 1):
            if args.pid and not (proc_root / str(args.pid)).exists():
                raise ValueError("Measured process exited during gate")
            if args.pid and not confined_threads(proc_root, args.pid, cores):
                raise ValueError("Measured thread affinity changed outside selected cores")
            start = time.monotonic()
            time.sleep(1)
            elapsed = time.monotonic() - start
            busy = cpu_busy_ticks(stat_path, cores)
            owned = process_ticks(proc_root, args.pid)
            if args.pid and not confined_threads(proc_root, args.pid, cores):
                raise ValueError("Measured thread affinity changed outside selected cores")
            usage = unrelated_cores(busy - previous_busy, owned - previous_owned, elapsed)
            previous_busy, previous_owned = busy, owned
            avg10, avg60 = memory_full(pressure_path)
            high_memory = high_memory + 1 if avg10 > args.memory_full_avg10 else 0
            print(json.dumps({"second": sample, "unrelated_ccd_cores": round(usage, 4),
                              "memory_full_avg10": avg10, "memory_full_avg60": avg60}), flush=True)
            if usage > args.threshold or avg60 > args.memory_full_avg60 or high_memory >= 3:
                print("REJECT: benchmark host pressure exceeded threshold", flush=True)
                return 1
    except (OSError, ValueError, ZeroDivisionError) as error:
        print(f"REJECT: {error}", flush=True)
        return 1
    print("PASS: benchmark CPU and memory gates", flush=True)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
