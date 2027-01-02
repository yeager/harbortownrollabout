# Harbortown engine work

History of the engine work done for this game, moved from the engine repository's `HARBORTOWN.md` on 2027-01-02. Current engine documentation is in the [Godot NG repository](https://github.com/yeager/godot-ng).

This development branch starts at upstream Godot 4.8 RC 2, commit
`5ba7e0ac415f3c73859c42241a0c4c174f7d29a1`. The existing DLSS branches in
this fork are preserved. This branch does not yet merge their changes.
All game-engine development stays in the yeager fork; no upstream pull requests
are part of this work.

## First correction: perspective occlusion far plane

The correction and its probe are described in the engine's [occlusion note](https://github.com/yeager/godot-ng/blob/main/misc/harbortown/OCCLUSION_FAR_PLANE.md). In this game: the previously missing villa roof is restored. Enabling corrected occlusion in four local driving captures reduced median frame intervals from about 84 ms to 64–67 ms. That is still slow and is not a Windows RTX result or proof that the engine work is done.

## Performance work still required

- Profile rendering submission and dirty-instance/BVH updates under real driving.
- Preserve scene appearance while reducing draw calls and repeated state changes.
- Complete light-budget, emergency-light and weather checks. The global OpenGL
  light cap is separate from the per-object cap. Raising it from 32 to 64 fixed
  a parking-night discrepancy but added light passes; it is not itself a speed fix.
- Resolve the remaining small occlusion image differences and measure memory.
- Build and verify Windows/NVIDIA as well as Linux before adopting game defaults.

Verification details and limitations are tracked in the
[game review](https://github.com/yeager/harbortownrollabout/blob/main/docs/test-reviews/godot-occlusion-far-plane-fixed-20261212.md)
and [native profiling report](https://github.com/yeager/harbortownrollabout/blob/main/docs/test-reviews/native-render-cost-20261212.md).

## Matched desktop builds for the game

The dedicated `Harbortown engine builds` workflow builds the Linux editor and
matched Linux/Windows/macOS debug and release templates. Engine prerelease tags
start with `harbortown-4.8-rc2-`. The first build uses engine status
`rc2_harbortown1`, so its templates do not overwrite official RC2 templates.
Artifacts contain source metadata and SHA-256 checksums. The game must pin the
published revision and asset hashes before switching its local editor or CI.
No automatic upstream PR is configured or requested.

## Compatibility primitive counts for instanced geometry

See the engine's [primitive count note](https://github.com/yeager/godot-ng/blob/main/misc/harbortown/MULTIMESH_PRIMITIVES.md). Six fixed-window reel-tine images from this game were byte-identical across the three engine builds compared there.
