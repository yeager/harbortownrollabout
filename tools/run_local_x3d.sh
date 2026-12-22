#!/usr/bin/env bash
# Run the local Linux game on the CPU cluster with the largest L3 cache.
set -euo pipefail

project_root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
expected_revision="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["source_revision"][:9])' "$project_root/tools/godot_engine.json")"
engine_version="$(godot-4.8 --headless --version)"
if [[ "$engine_version" != *"$expected_revision"* ]]; then
	printf 'Expected pinned Godot NG %s, found %s\n' "$expected_revision" "$engine_version" >&2
	exit 1
fi

cpu_set="$(python3 - <<'PY'
from pathlib import Path

domains = {}
for cache in Path('/sys/devices/system/cpu').glob('cpu[0-9]*/cache/index3'):
    size = cache.joinpath('size').read_text().strip()
    shared = cache.joinpath('shared_cpu_list').read_text().strip()
    if not size.endswith('K') or not shared:
        continue
    domains[shared] = int(size[:-1])
if len(set(domains.values())) < 2:
    raise SystemExit('No distinct L3 cache clusters found on this machine')
print(max(domains, key=domains.get))
PY
)"

printf 'Running pinned Godot NG on L3 CPU set %s\n' "$cpu_set" >&2
render_thread="${HARBORTOWN_RENDER_THREAD:-safe}"
case "$render_thread" in
  safe|separate) ;;
  *) printf 'HARBORTOWN_RENDER_THREAD must be safe or separate\n' >&2; exit 2 ;;
esac
exec taskset -c "$cpu_set" godot-4.8 --path "$project_root" --display-driver x11 --rendering-method gl_compatibility --render-thread "$render_thread" "$@"
