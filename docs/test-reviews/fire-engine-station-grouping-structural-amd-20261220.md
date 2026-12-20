# Fire-engine grouping structural gate (AMD, 2026-12-20)

A previous audit mistakenly read active dirty files and an initial run used the e3 engine binary; both observations are excluded. The accepted test used a fresh `git archive 42e3e896` extracted to `/tmp/fire-clean-42`; `tools/station_frame_times.gd` SHA-256 matches `git show` at `7a236ee227f0dc36267ff5a09590390c242d017913682cd78cb70912d0b3b0e1`. The candidate `/tmp/fire-candidate-42` changes only that fixture to call its existing traffic grouping helper for model names containing `brandbil`. No active files were copied or edited.

Both archives imported successfully with installed pinned Godot NG `4.8.stable_harbortown1.harbortown.a1e61e917` (binary SHA-256 `bf9563e2ba546cf18d3a38067ff3a1219ae1eeecd4a538afbc3c03ddd9a83b65`) under separate fresh absolute XDG profiles. Both completed the same 60-frame Station drive, dry night, 130 m view, 75% 3D scale, 24 m sun shadows, safe render thread, no radio, CPUs 0-7 and 16-23. Traffic trajectory checksum matched at `1468417323`.

| Variant | Median draws | Median primitives |
| --- | ---: | ---: |
| Exact main | 9,257 | 813,467 |
| Fire-engine condition | 9,258 | 813,477 |

There is no structural reduction; the candidate either did not select the intended model or did not reduce visible work on this camera route. The gate failed, so no graphical parity or warm ABBA timing was run and no FPS improvement is claimed. Logs: `/tmp/fire-{clean,candidate}-pin-{import,run}.log`. The cache-only candidate was not promoted. A future test would need to prove the actor selection and a per-model RID/draw reduction before timing.
