# Forestry harvester workplace

The generic eight-wheel harvester is available directly from Work vehicles. Its dedicated plot sits west of Sjöstaden, outside the grain field. Players can board, drive, approach marked trees and press E or controller A to harvest. The crane turns toward the nearest reachable tree. Felled trees become log stacks. Completing the three-tree plot awards points once.

The pinned Godot NG scenario covers boarding, driving from home to a tree, harvesting, rewards, exit, invalid saves and restoration. Additional workplace selection and fresh-process resume checks cover the shared game integration. The AMD Linux OpenGL view was inspected after moving the site clear of the grain field.

[Workplace view](../verification/forestry-harvester-workplace-20261226.png) · [Model reference review](../model-reviews/forestry-harvester-20261226.md)

No city frame-rate gain is claimed. The added workplace has not been measured on Windows or macOS.

## Frame-cost preflight, 2026-12-26

Before a current-main AMD Linux present/hidden workplace comparison, the required X3D host guard was run once with `python3 tools/benchmark_ccd_guard.py --seconds 30 --cores 0-7,16-23 --threshold 0.25`. It stopped at second 1 because unrelated load on that cluster was 0.47 cores, above the 0.25-core limit. Memory pressure was low (full averages: 10 seconds 0.0%, 60 seconds 0.02%). No timed A/B was launched; there are no comparable frame, draw or image results from this attempt. Retry only after a quiet-host preflight, then verify matched route and camera views. Linux timing will not establish Windows performance.
