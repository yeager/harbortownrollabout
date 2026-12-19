# Committed mission resume checks — AMD, 2026-12-19

These checks ran against an isolated export of game commit `849f0f0ae8e86583c9b4f8be922559ea688920a2`, recorded in `~/.cache/harbortown-main-export-849f0f0a/source-revision.txt`. They did not use the active dirty game worktree. The pinned Godot NG `a1e61e917` ran each scenario headlessly through `tools/run_godot_scenario.py` with a separate fresh user-data directory. All three commands exited 0:

| Scenario | Verified result |
| --- | --- |
| `tests/hooklift_delivery.gd` | Two container deliveries, checkpoint restore after an intentionally failed settings write, blocked restart and one payout per job. The expected failed-write warning appeared. |
| `tests/warehouse_resume.gd` | Two warehouse jobs restored a carried pallet and completed with exactly one receipt each. |
| `tests/recovery_route.gd` | Two deliveries with active traffic paid once each; score and wallet were restored after reopening. |

The older release-candidate reconciliation item in `docs/Arbetslista.md` describes a different, historical merge candidate. These headless checks show that the named container, warehouse and recovery flows pass in this committed game snapshot; they do not prove every flow in the old candidate, a graphical or audio pass, or Windows performance. The active worktree contained unrelated local changes and was not used for these results.

Private scenario user-data directories: `~/.cache/harbortown-tests/scenario-g81kv86a/`, `scenario-ev86prw3/` and `scenario-l2wad_ww/`. The command pattern was `python3 tools/run_godot_scenario.py --timeout 360 -- godot-4.8 --headless --script res://tests/<scenario>.gd` from the isolated project root.
