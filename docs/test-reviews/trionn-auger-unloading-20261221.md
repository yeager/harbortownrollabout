# Trionn 530 unloading sequence — isolated candidate

The model and gameplay changes were verified from an isolated archive of game main `a26aa59a` using pinned Godot NG build 2 (`26443087b`).

## Files

- `environment/harvest_landmark.gd`: auger deployment, transfer, fold, projected outlet alignment gate, near-stop requirement, grain stream, stop guide, save/resume and swept collision bound.
- `tests/harvest_delivery.gd`: driven delivery, false trigger checks, mid-transition resume, recovery exit, legacy save compatibility, reward once and swept bound checks.
- `l10n/messages.pot`, `de.po`, `es.po`, `fi.po`, `fr.po`, `nb.po`, `sv.po`: localized unloading guidance.
- `tools/build_trionn.py`, `source_blender/trionn_530.blend`, `vehicles/trionn_530.glb`: model pivot and export from the model candidate.
- `tools/trionn_auger_runtime_review.gd`, `tools/trionn_auger_stop_audit.gd`: development-only graphical review probes, not intended for promotion.

## Geometry and behavior

The model pivot is `Claars Trionn 530/Discharge auger pivot`; +PI/2 about imported local Y extends the tube to the combine's +X side. The chosen road stop is farm-local `(28.8, -11.65)` at yaw `-PI/2`, on the dedicated farm access surface. At that pose the tip projects to `(30.03, -6.00)` over the receiving grate centred `(30, -6)`. The measured surface and foot height there are both -0.02 and the swept combine bound overlaps no static building bound. The actual driven route unloaded at centre `(26.944, -11.256)`, yaw `-1.361`, projected tip `(29.32, -5.985)` inside the 3.64×1.72m grate. The gate checks a conservative 3.0×1.3m rectangle and speed ≤0.20m/s. Driving over the grate or passing the stop at speed cannot unload. There is no gameplay teleport or snap.

The pivot takes 1.2s to extend, transfers for 1.0s, then folds over 1.2s. A thin visible grain stream runs from the chute to the grate only during transfer. Collision uses a precomputed union of five swing poses with a .12m margin; each animation frame only swaps this cached bound, without rescanning the model subtree. Progress, phase and transfer timer are saved. Old checkpoints default to a folded idle auger. Ordinary exit is blocked during unloading; recovery folds the auger and exits without granting a reward. Completion records one reward and receipt, then hides the stop guide and beacon.

## References and visual review

The auger form follows the official [CLAAS TRION brochure photo](https://www.claas.com/caas/claas/media/373930/data/67b40a2a65bb0903e113d7d70febcb14#page=20) and [TRION product page](https://www.claas.com/en-gb/agricultural-machinery/combine-harvesters/trion-600). No third-party image is bundled. The stop guide is procedural geometry based on the existing farm intake.

Pinned graphical review passed with captures in `docs/verification/`: `trionn-auger-folded-20261221.png`, `trionn-auger-extending-20261221.png`, `trionn-auger-unloading-20261221.png`, `trionn-auger-folded-after-20261221.png`. The unloading capture shows the stream meeting the grate; the folded-after capture shows the tube stowed and reward. The review probe directly sets `loaded=12`, so its unchanged HUD text still displays `0/12`; the playable route test harvests all 12 slots and checks its monitor. The top view in `stop-audit/data/godot/app_userdata/Axels Utryckning/trionn-auger-stop-top.png` shows road and grate clearance.

## Verification

- Pinned import and playable graphical sequence: exit 0, `AUGER_RUNTIME_REVIEW_PASS`.
- `harvest_delivery.gd -- --resume-harvest`: exit 0, including mid-extension resume, recovery and legacy checkpoint.
- `harvest_delivery.gd`: exit 0, full driven field-to-grate route and reward once.
- Localization check: 1,098 translated entries per locale. Existing unused-message warnings remain.
- Full 132-scenario pinned gate: **132/132 exit 0, no scripted errors**; see `full-gate-final-summary.log` and per-case logs under `full-gate-final/`.

The Linux tests and screenshots establish Linux behavior only; they do not prove Windows or macOS performance. No FPS improvement is claimed for this gameplay feature.
