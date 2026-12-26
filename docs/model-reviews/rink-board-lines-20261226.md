# Hockey rink board markings — 2026-12-26

## Reference and scope

The [IIHF Official Rule Book 2026/27, section 1.5, page 20](https://blob.iihf.com/iihf-media/iihfmvc/media/downloads/rule%20book/2026-27_iihf_rule_book.pdf#page=20) specifies that the centre, blue, and goal lines continue up the side boards. This change adds those painted extensions to the existing rink model. It does not change rink gameplay, ice coverage, or the collision envelope.

## Model

`tools/build_hockey_rink.py` paints the centre and two zone lines on both long boards and the goal-line extensions on both curved corners. The faces are inset 5 mm from the original board face. `source_blender/hockey_rink.blend` and `environment/hockey_rink.glb` were rebuilt with the existing Blender 5.3.1 workflow.

The GLB retains 11 meshes and the same primitive and material counts. Only the Dasher boards mesh changed: 576 vertices and 304 triangles were added. All other mesh accessor data matched the previous GLB. This is a geometry and visual improvement, not a measured frame-rate gain.

## Verification

The pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b` import and `ice_assets`, `rink_independent_bounds`, `rink_navigation`, `rink_activity`, `rink_ice_coverage`, and `rink_continuous_route` tests passed with fresh XDG paths. The continuous route covered all 27,816 eligible ice cells, with no missing cells. Board clearance remained above maximum tool reach.

Matched day and night renders from both long-board sides and the goal corners were inspected. The south-board centre line reaches the ice edge through the yellow kick plate; a Blender ray cast confirmed that the paint is the first visible face from the rink interior. Candidate captures and the independent isolated test record are under `/home/yeager/.cache/ht-rink-board-lines-0da6cd23/`.

The active checkout also produced all six day/night board, overview, and goal captures with the pinned engine on the AMD desktop. I inspected the active board-day image; the capture script exited 0 and wrote `RINK_BOARD_CAPTURE_OK`. Active images and the run log are under `/home/yeager/.cache/ht-rink-board-active-0da6/graphics/`.

Whole-game FPS, native Windows/macOS graphics, and the requested 99/100 model quality target remain unverified.
