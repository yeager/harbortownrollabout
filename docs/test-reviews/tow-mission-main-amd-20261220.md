# Towing mission on exact main 9537e0d1

An isolated `git archive 9537e0d1` imported with the installed pinned Godot NG a1e61e917. Fresh absolute XDG profiles were used. The active 331-entry game worktree and engine were untouched.

`tests/recovery_route.gd` exited 0, completing both deliveries with once-only payment and a restored next round. `tests/heavy_recovery.gd` exited 0, covering heavy vehicle selection, pickup, convoy, checkpoint and completion. `tests/heavy_recovery_resume.gd` exited 0. `tests/heavy_recovery_swap_resume.gd` passed both required two-process sequences: `--seed-bus` then `--resume`, and `--seed-truck` then `--resume`, each with its own fresh save profile.

Two initial invocations are excluded: `tow_resume_wait.gd` is untracked and absent from committed main, and `heavy_recovery_swap_resume.gd` without its required seed argument asserted. Neither indicates a game regression. Logs are under `/home/yeager/.cache/tow-main-9537/`. No committed-main towing failure was reproduced; this does not prove full interactive play or the separate release-candidate source tree. No fix or graphics change was made.
