# Pinna wheel V2 native AMD visual gate — 2026-12-26

Status: isolated visual pass only. The game still uses the current wheel.

The private V2 tyre/alloy rebuild and its exact control were imported by the pinned Godot NG build `4.8.stable_harbortown2.harbortown.26443087b` with fresh absolute XDG directories. Native AMD OpenGL captured eight matched wheel poses in daylight, eight in synthetic night, and 24 consecutive 15-degree rolling frames for each model at 960 × 540. The images changed only in the wheel regions. V2 has a broader upper tyre highlight at night and no obvious new spoke disappearance in the inspected rolling frames. The original five-spoke silhouette and aliasing remain.

This small fixture omits city lighting, road contact, camera movement, traffic and full rendering load. It provides no frame-time or Windows evidence. The earlier fleet wheel pilot had held-out p95 regressions, so V2 still needs in-city moving-camera review and a guarded comparable AMD frame-cost gate before integration.

Reproducible private project, captures and detailed observations: `/home/yeager/.cache/ht-pinna-motion-20261226/REPORT.md`. No active model or game code was changed.
