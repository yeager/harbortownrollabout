#!/usr/bin/env bash
# Run the local Linux game on the CPU cluster with the largest L3 cache.
set -euo pipefail

project_root="$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
engine=godot-4.8
config="${XDG_CONFIG_HOME:-$HOME/.config}/harbortown/godot-ng-revision"
if [[ ! -v HARBORTOWN_ENGINE_REVISION && -f "$config" ]]; then
    HARBORTOWN_ENGINE_REVISION="$(cat "$config")"
fi
if [[ -n "${HARBORTOWN_ENGINE_REVISION:-}" ]]; then
    if [[ ! "$HARBORTOWN_ENGINE_REVISION" =~ ^[0-9a-f]{40}$ ]]; then
        echo 'Expected a full Godot NG commit hash' >&2
        exit 2
    fi
    engine=godot-ng
    expected_revision="${HARBORTOWN_ENGINE_REVISION:0:9}"
else
    expected_revision="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["source_revision"][:9])' "$project_root/tools/godot_engine.json")"
fi
engine_version="$("$engine" --headless --version)"
if [[ "$engine_version" != *."$expected_revision" ]]; then
    printf 'Expected Godot NG %s, found %s\n' "$expected_revision" "$engine_version" >&2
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

printf 'Running Godot NG %s on L3 CPU set %s\n' "$expected_revision" "$cpu_set" >&2
# Use the measured mode only for the GL/X11 launch path. Explicit renderer
# overrides retain the Safe project default unless a thread mode is requested.
renderer=gl_compatibility
rendering_driver=opengl3
display=x11
arguments=("$@")
for ((index=0; index<${#arguments[@]}; index++)); do
  case "${arguments[index]}" in
    --) break ;;
    --rendering-method) renderer="${arguments[index+1]:-}" ;;
    --rendering-driver) rendering_driver="${arguments[index+1]:-}" ;;
    --display-driver) display="${arguments[index+1]:-}" ;;
    --headless) display=headless ;;
    --rendering-method=*) renderer="${arguments[index]#*=}" ;;
    --rendering-driver=*) rendering_driver="${arguments[index]#*=}" ;;
    --display-driver=*) display="${arguments[index]#*=}" ;;
  esac
done
default_thread=safe
if [[ "$renderer" == gl_compatibility && "$rendering_driver" == opengl3 && "$display" == x11 ]]; then
  default_thread=separate
fi
render_thread="${HARBORTOWN_RENDER_THREAD:-$default_thread}"
case "$render_thread" in
  safe|separate) ;;
  *) printf 'HARBORTOWN_RENDER_THREAD must be safe or separate\n' >&2; exit 2 ;;
esac
# Local source runs can use the private Tripo cast without packaging their files.
# Explicit command lines (including tests and review scripts) keep their own scene.
if (( $# == 0 )); then
  bodies="${HARBORTOWN_VEHICLE_BODIES-$project_root/vehicle_bodies}"
  if [[ "$bodies" = /* && -d "$bodies" ]]; then
    export HARBORTOWN_VEHICLE_BODIES="$bodies"
  fi
  residents="${HARBORTOWN_QUAY_MODELS-$(dirname "$project_root")/Quay-residents}"
  if [[ "$residents" = /* && -d "$residents" ]]; then
    complete=true
    for model in "$residents"/{Models,Street}/{Blue,Rust,Green}-rest.glb; do
      [[ -s "$model" ]] || complete=false
    done
    if [[ "$complete" == true ]]; then
      set -- --script res://tools/review_quay_residents.gd -- --menu "$residents"
    fi
  fi
fi
exec taskset -c "$cpu_set" "$engine" --path "$project_root" --display-driver x11 --rendering-method gl_compatibility --render-thread "$render_thread" "$@"
