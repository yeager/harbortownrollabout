# Hospital public entrance · 20 December 2026

The [commercial entrance photographs and sections](https://mjint.tistory.com/176) informed the paired metal frames and inset rubber glazing beads. [CRL's ladder pull drawing](https://www.crlaurence.com/All-Products/Door-%26-Window-Hardware/Glass-Door-Handles-%26-Accessories/Locking-Ladder-Pulls-%26-Accessories/Standard-Locking-Ladder-Pulls/CRL-316-Polished-Stainless-84%22-Upwards-Locking-Ladder-Pull/p/LLPUA84PS) informed the projecting tubes and spaced round mounts. The game uses shorter 980 mm pulls and retains its own transparent glass.

Two solid blocks previously stood clear of the glass. Each new pair of stems connects a pull to two mounting discs. The discs overlap the existing 18 mm panes by 3 mm. The midrails line up with the fixed sidelights. The enamel leaves have separate stainless kick plates and hinge barrels. Collision and the closed ward are unchanged.

## Rebuild and checks

With [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) on PATH, run `blender -b --factory-startup --python-exit-code 1 -P tools/build_hospital_entry.py` from the repository root. The builder checks 20 closed positive-volume parts in [the Bob source](../../tools/hospital_entry.pipe), including two openings in each frame and seal.

Blender 5.3.1 game QA passed for the source and reimported GLB. The single object has 880 triangles, three materials and zero reported UV overlap. The source had no warnings. The GLB has 678 duplicate vertices from split seams, accepted to preserve flat edges and UVs. No loose vertices. Four random-colour and wire views were reviewed. Rechecking without the wireframe modifier's even offset eliminated the overlay spikes.

Godot NG a1e61e917 passed hospital_handoff and hospital_helicopter with separate fresh profiles in the active working tree. New handoff assertions cover the sill, transom and both panes. Two X11 night views on local AMD showed the illuminated entrance and bench through the glass. A separate clean archive of d5ef4f1f with only this hospital change was imported and viewed at noon on the same renderer. The [clear view](../verification/hospital-entry-day-20261220.jpg) shows the lower plates in sunlight and the grips in canopy shade. In the [rain view](../verification/hospital-entry-rain-20261220.jpg) the paving darkens outside the canopy and the door hardware remains visible. The test recorded ground wetness 0 then 1 with the rain emitter off then on. Snow was not reviewed.

![Public entrance under the canopy](../verification/hospital-entry-20261220.jpg)
