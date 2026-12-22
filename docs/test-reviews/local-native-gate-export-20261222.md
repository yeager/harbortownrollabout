# Current local Linux export — 2026-12-22

Exact source `ed71c3d56839e90a41165bdebbe7bd84d509bb7c` was archived from `main` and built locally on the AMD workstation with pinned Godot NG build 2 and its matched Linux release template. This includes the generic vehicle-marking cleanup, the side HUD/radio changes and the repaired parking/gameplay gate. No original dirty project files were overwritten.

The fresh editor import and Linux export completed without logged errors. All 7,441 tracked source blobs match the exact Git tree after import/export. The release executable reached the menu and ready speedometer under an owned Xvfb/llvmpipe X11 OpenGL Safe display. The PCK contains 4,512 files and excludes editable sources, docs, tests, tools, packaging material and WAV masters. The pinned editor verified the west/east parking constants, seven language radio streams and 87 driving-header observations with zero failures against the actual PCK. A directory secret scan of the export found no leaks.

The verified `play-latest-main.sh` launcher now resolves to this build. `BUILD-INFO.json` beside the executable records the source/pin identity, file sizes and SHA-256 values. Previous verified builds remain in their separate cache directories. The native package workflow [51180600873](https://github.com/yeager/harbortownrollabout/actions/runs/51180600873) was dispatched for this exact source with empty release inputs and is pending; this local export does not prove Windows/macOS packaging or frame rate. No release was published.

Private build evidence: `/home/yeager/.cache/ht-main-ed71c3d5-linux/`.
