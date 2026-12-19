# Dax drive-through intercom · 19 December 2026

The [HME SPP2 drawing on page 97 of the Knoxville planning submission](https://agenda.knoxplanning.org/appeals/4-D-23-SU.pdf#page=97) shows a compact post, a foundation plate, a sloping cap and separate audio openings. Dax uses a wider sign supported by a neck, a projecting rain hood, six through-slots in a satin grille and a round microphone in a metal collar. The sign still uses the game's translated text and the light still follows order state.

## Local build

The geometry and finishes are authored in [Bob-Pipe](../../tools/dax_intercom.pipe). The Linux x86-64 binary from [Bob 0.1.5](https://github.com/Bndrwe/bob/releases/tag/v0.1.5) matched the release's SHA256SUMS and GitHub asset digest, `4e4ab0d389d9c018c528f98fe07ee6930e842c0907718f41017d386d433990d3`. Only the CLI is required on PATH. The Blender script invokes Bob directly, checks the part reports, joins the parts, consolidates materials, moves the origin to ground level and unwraps the mesh.

```sh
bob eval --json --scene --out /tmp/dax-post.glb tools/dax_intercom.pipe
bob render --size 400x500 --spp 12 --out /tmp/dax-post.png tools/dax_intercom.pipe
blender -b --factory-startup --python-exit-code 1 -P tools/build_dax_intercom.py
```

## Verification

Bob reported 13 watertight solids, each with a single component and positive volume. A Blender surface intersection check connected all 13 to the post. Blender 5.3.1 game QA passed for the source and GLB with zero UV overlap. The only warning was 951 duplicate vertices from GLB seam splits. The source has no open boundaries or loose vertices. Six random-colour and wireframe views were inspected. The default wire overlay extended beyond narrow triangles, so a second review with even offset disabled confirmed that the lines were confined to the overlay. The exported mesh has 1,190 triangles and three material surfaces.

In an isolated main archive with the intercom changes, Godot NG a1e61e917 passed the headless drive-through route with gamepad and tablet controls. The foot meets the asphalt at 7 mm, and the hood stays within the former lane-side limit. X11 inspection from the lane showed readable text, a pale green ready lamp in daylight and an amber pending lamp at night. The existing collision box is unchanged.

The working tree with unrelated local edits failed an extra clearance check in the opposite lane at local (13.33334, 0, 5.118398) in both input modes. A separate copy of the working tree with the original Dax scene script and test reproduced the identical obstruction. The intercom is on the other side at x = −8.67 m.

![Dax intercom and day menu](../verification/dax-intercom-20261219.png)
