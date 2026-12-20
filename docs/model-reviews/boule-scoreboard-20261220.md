# Boule court score counter — AMD review (2026-12-20)

## Reference and scope
Official [Obut two-colour score counter](https://www.obut.com/en/court-decoration-and-equipment/75-two-colour-score-counter-obut.html) shows an anthracite plate, legible numerals, two yellow sliding counters and rails. The [holder](https://www.obut.com/en/court-decoration-and-equipment/100-two-colour-score-counter-holder-obut.html) is 630 mm wide and 1240 mm high assembled. This game prop is an original low-poly interpretation without branding; its score is static decorative context for the existing match rather than a new gameplay indicator. Astra 6.3 was unavailable in the local tool inventory; Bob and Blender 5.3.1 were used.

## Model
Bob source `score.pipe` defines seven closed solids; `bob eval --scene` exported all parts. Blender joined repeated finishes and added one 1024×256 alpha score-scale atlas. Final model is four material surfaces, 182 triangles, with one instance by the court bench. The numerical scale is 0–13, with two static yellow markers. No collision or extra light is added. Editable source files are in `source_blender/boule_scoreboard/`; the installed GLB is `environment/boule_scoreboard.glb`.

## Isolated integration and checks
A `git archive HEAD` snapshot of committed game main (active 331 dirty files untouched) was imported with pinned Godot NG `a1e61e917` under fresh absolute XDG data/config/cache paths. Only the snapshot adds the GLB and seven lines at the start of `_build_boule_court()` in `scripts/main.gd`: instantiate `res://environment/boule_scoreboard.glb`, set its name, set `score_at = BOULE_CENTRE + Vector3(3.0, 0, -2.5)`, set Y from `_foot_height`, rotate about Y by `-PI*.5`, add child. The isolated executable and script check saw the node and exited 0; day and midnight screenshots were visually inspected. `tests/boule_rounds.gd` passed three successive rounds at varying frame rates. No measured FPS or Windows claim follows from these checks.

Private evidence under `/home/yeager/.cache/harbortown-boule-score-1220/`: `game-day.png`, `game-night.png`, `qa.log`, `boule-test.log`, and `game/tools/score_qa.gd`. Final four-surface import and day/midnight graphical recheck passed; source screenshot files were refreshed after the four-surface build.

## Rebuild and delivery
In `source_blender/boule_scoreboard/`, run `bob eval --scene --out score.glb score.pipe`, then `/snap/blender/current/blender -b --python finish.py`. The `--scene` option is required so Bob exports all seven named parts. `finish.py` consumes the accompanying `score-scale.png`, joins four shared finishes, and writes `score.blend` and `score-final.glb`. Copy `score-final.glb` to `environment/boule_scoreboard.glb`; the score atlas is embedded in the GLB. The runtime insertion is at the start of `_build_boule_court()` in `scripts/main.gd`. The active project, Git index and engine were not modified by this subtask.
