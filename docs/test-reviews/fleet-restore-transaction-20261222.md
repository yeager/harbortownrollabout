# Fleet restoration transaction — 2026-12-22

All edits remain in `/tmp/ht-fleet-registry`; no active repository edits.

The fleet snapshot records all 66 home poses and named rigid capability metadata. Relocated rigid cars save stable vehicle keys. During resume, static validated positions are staged before player collision recovery; final actor/mission/traffic validation follows quest and tow restoration.

If final arrangement is blocked, the invalid staged bodies are hidden before assigning safe alternatives. Each original pose, home and authored estate spare (-280,-65)/(-274,-65) is validated against live final bounds. Each successful assignment becomes a reservation for following entries. If every candidate is occupied, the entry stays hidden and pending, is preserved in checkpoint snapshots, and retries once per second during unpaused play. Empty pending state has only a guard; no fleet scanning each frame. This is restoration groundwork, not autonomous circulation. Specialty footprints remain unsupported by relocation restoration.

Fresh pinned build2 evidence: `/tmp/ht-txn9.log` focused identity/pose/transaction gates passed; `/tmp/ht-txn-latest-resume.log` full profile resume passed; `/tmp/ht-fallback1.log` blocked home+destination selected second spare; `/tmp/ht-fallback2.log` all slots blocked deferred spawn then resumed when clear; `/tmp/ht-fallback3.log` additionally preserved pending checkpoint snapshot. No NPC movement is used. On-foot and vehicle overlapping rollback cases are in fleet_home_registry.gd.

Independent source review found no remaining concrete correctness blocker after the pending/reset/frustum fixes. Native checks and AMD frame-time checks remain unmeasured. No FPS improvement claimed.

## Final pending ownership and budget changes

Pending gallery buttons are disabled; the selection handler rejects pending IDs before mutating ownership, while trusted profile resume clears old pending ownership before selection. Retry handles one candidate for one vehicle per second round-robin, inside captured update timing. Candidates must be 80m away and their grown2m world AABB entirely outside every active main/rear-camera frustum. Malformed retry slot values fall back to0 and integers are bounded with posmod.

Fresh pinned `/tmp/ht-pending-final-fleet_home_registry.log` and `/tmp/ht-pending-mirror.log` pass, including paused selection/save, selected vehicle profile reset, queue-budget, edge-frustum and active-mirror checks. No GUI was run against the user game; separate X11 software (llvmpipe) captures avoid the AMD driver contention encountered by isolated fixture setup. These are functional visual checks only, no AMD/Windows FPS claim.

Registry contains all66 road fleet IDs; snapshot restoration supports named30 rigid road vehicles with level support checks. Autonomous circulation and specialty relocation remain open.

## Graphical review

Pinned build2 X11/Safe llvmpipe control and candidate captured identical seeded daylight/dry static scenes. After normalizing focus-triggered pause state and daylight, RGB comparison found 2 differing pixels (maximum channel delta 15) in 3840 × 1080; this is near parity, not byte identity. Files: /tmp/ht-software3-{base,registry}.png. Earlier RGBA getbbox incorrectly masked RGB changes and is excluded; paused/unpaused pairs are excluded. The fallback /tmp/ht-software-fallback.png was reviewed: estate at the second spare is on paved ground, clear of the NPC at home and container at the saved destination. These software images do not verify AMD or Windows performance.
