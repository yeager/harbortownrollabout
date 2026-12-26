# Pinna wheel V2 in-city visual gate — 26 December 2026

Status: visual and functional checks passed in detached local worktrees; the active wheel remains unchanged. A guarded frame-cost result is still missing.

The exact current `main` base was `07c8c346`. Its `vehicles/fait_pinna.glb` SHA256 matched the private V2 trial's control. The candidate worktree changed only that GLB to the previously reviewed V2 wheel material. Both worktrees imported with pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` and fresh absolute XDG profiles. The candidate's imported wheel retained one shared 860-triangle surface on four rolling nodes with normal, roughness and metallic maps. `pinna_wheel_pbr_pilot`, `everyday_cars` and `everyday_traffic` passed.

Independent material references remain the [Michelin tyre construction guide](https://www.michelinman.com/auto/auto-tips-and-advice/tires-101/how-are-tires-made) and [Bridgestone sidewall/rim diagram](https://www.bridgestonetire.com/content/dam/bst/PDF/Replacement_Warranty_EN_2014.pdf#page=28). No reference pixels or manufacturer marks are in the candidate.

## Moving city comparison

Native AMD OpenGL Compatibility under private XWayland captured the actual selected Pinna in the city at frames 0, 30, 60 and 90 of the same 3.450546 m straight drive. The camera followed the car; other traffic actors and parked cars were hidden to keep the visual comparison stable. Day and night runs used the same route, camera, fixed seed and 1280 × 720 viewport. Control and candidate positions matched exactly at every capture. Day draw counts matched at 4,036 / 4,056 / 4,110 / 4,219; night counts matched at 3,824 / 3,832 / 3,897 / 3,971. These are draw checks, not frame timings.

At all eight paired captures, pixels differing by more than two channel levels stayed within the two wheel regions (combined bounding box x 214–663, y 329–638). The V2 tyre has a broader upper sidewall highlight at night and a quieter alloy face; the five-spoke shape remains visible in the inspected poses. The original low-poly spoke silhouette and aliasing remain.

![Original day wheel](../verification/pinna-wheel-city-before-day-20261226.png)

![V2 day wheel](../verification/pinna-wheel-city-v2-day-20261226.png)

![Original night wheel](../verification/pinna-wheel-city-before-night-20261226.png)

![V2 night wheel](../verification/pinna-wheel-city-v2-night-20261226.png)

## Frame-cost gate

The 30-second quiet-host preflight stopped at second 1: unrelated load on the intended benchmark cores was 0.33 cores against the 0.25-core limit (memory full avg10 was 0.48%). No timed A/B pair was run. The earlier full-fleet wheel pilot had held-out p95 regressions, so this visual pass is insufficient to promote V2. Comparable guarded moving-camera frame cost, normal traffic, and native Windows acceptance remain open. Linux results cannot establish Windows performance.
