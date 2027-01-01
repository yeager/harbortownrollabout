# AMD benchmark CPU-cluster gate

`tools/benchmark_ccd_guard.py` samples actual Linux `/proc/stat` busy ticks on the measured CPU set, instead of treating every process whose affinity includes those CPUs as active there. The default set is the local X3D benchmark cluster `0-7,16-23`. Every live thread of an optional measured Godot PID must have affinity confined to that set before its CPU ticks are subtracted. Memory full-pressure limits match `benchmark_memory_guard.py` (2% avg60 preflight and three 5% avg10 samples). The tool reports one JSON row per second and rejects the first CPU sample over 0.25 unrelated cores.

Use a 30-second preflight before a paired frame-time series and run a second gate with `--pid` beside each measured Godot process. A passing gate is necessary, not sufficient: focus, route, draw, graphics, shader-cache and endpoint-image checks still apply. The 1-second `/proc/stat` sampling has jiffy resolution, and a process can migrate between CPUs during a sample. The tool does not alter system affinity or stop unrelated jobs. It is local measurement infrastructure, not a game FPS change.

The private prototype was checked with synthetic load pinned to CPU25 (accepted), CPU0 (rejected), owned CPU0 time (subtracted), and a measured PID whose affinity left the cluster (rejected). The tracked version's deterministic parser/counter/pressure tests are in `tests/test_benchmark_ccd_guard.py`. No product engine pin or graphics default changes.

A current-main Godot benchmark later failed the continuous gate when a worker TID widened its affinity to all 32 CPUs, despite the process starting on the measured cluster. The gate correctly rejected that run: subtracting the worker's total CPU time could hide unrelated work on the measured cores. This user session has no delegated `cpuset` controller, and `systemd-run --user --scope -p AllowedCPUs=...` did not restrict a synthetic worker's effective affinity. `taskset -apc` confined existing synthetic threads, but cannot guarantee the affinity of threads created later. Any such retry must retain the continuous per-thread gate and discard a run if a worker widens. A later 30-second preflight rejected 3.180 unrelated measured-cluster cores at second 20; no timing series followed.

## Keeping Mesa workers on the selected Linux CPUs

On AMD Linux, build the optional launcher with the libseccomp development headers in a private temporary directory.

```sh
bench_dir=$(mktemp -d)
cc -Wall -Wextra -Werror tools/benchmark_lock_affinity.c -lseccomp -o "$bench_dir/lock"
taskset -c 0-7,16-23 "$bench_dir/lock" godot-4.8 --version
```

Replace the version query with the benchmark arguments after the normal preflight. Use the same launcher for both sides of each comparison. It inherits the taskset mask, denies subsequent sched_setaffinity calls with EPERM, and executes the command in place so its PID stays the same. The restriction also prevents narrowing the mask and applies to descendants. It makes no persistent system change. Keep the PID guard running during each measurement and reject any failed sample.

On game revision 0771c77c with pinned NG 26443087b, the launcher denied widening in both a Python process and its worker. A graphical Kornvik diagnostic sampled thread masks roughly every 20 ms and found zero outside the selected CPUs, including during shader worker creation. Both the prototype and compiled launcher retained 180 focused frames, player checksum 1964299315 and traffic trajectory checksum 3530437085. The driven endpoint was x −584.6384. The 48 m scripted sweep does not describe the actual driven route. Check combine visibility before using this route for reel comparisons.

The unchanged PID guard rejected the compiled launcher run for 6.50 unrelated cores in the first second. Timing remains invalid. These checks establish confinement in the sampled run only.

## Optional Linux memory reserve

A city visibility probe lost its private display during severe memory pressure on January 1. The kernel reported an out-of-memory kill on the workstation. Discard the interrupted run. Pressure averages describe past stalls and can lag a drop in available memory.

For example, prefix a benchmark with `python3 tools/benchmark_memory_guard.py --min-available-mib 4096 --sample-seconds 0.5 --` to require 4 GiB available on the host. The wrapper reads Linux MemAvailable before launch and after each sampling interval. A reading below the threshold rejects launch with status 2 or stops the running benchmark group with status 3, even if the pressure averages are still low. The default reserve is zero and keeps the original pressure-only behavior.

This check cannot reserve physical memory or prevent allocations between samples. Use a separate memory-limited scope for the entire test including the private display on a busy machine. A scope limit alone cannot account for competing users of host memory.

Run `python3 -m unittest discover -s tests -p 'test_benchmark*py'` to exercise both guards. The reserve tests use temporary readings and child processes without consuming the simulated amount of RAM.
