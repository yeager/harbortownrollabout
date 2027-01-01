# Lotten rescue rings

The supplied Lotten and Lisen photographs show orange-red rings with pale bands near the rails. The [Lalizas product reference](https://www.flak.no/produkter/sikkerhetsutstyr/livboeyer/lalizas-livboeye-solas-med-pH1021851) informed the moulded body, perimeter grab line and tape. This is a compact prop fitted to the game brackets. Its diameter is 548 mm, smaller than the 720 mm catalogue example. The exact equipment on the vessel is unknown.

[Fixed views](../verification/lotten-lifebuoys.jpg) show the cabdd050 model, revised fitting and OpenCV difference map. Both original pin axes passed through the solid body on each side. The original centre was 60 mm forward of the bracket. The revised 336 mm bore rests on the top pin and the bottom of the line clears the lower arm. The line touches the ring under four tape bands. The first 24-section cord looked angular and the top pin intersected the polygonal bore by 0.6 mm. Increasing the cord to 48 sections and raising the centre by 0.64 mm corrected both issues.

Rebuild the rounded shell with Bob 1.3.1 using the command in [the profile](../../tools/lotten_lifebuoy.pipe). The game fits both rings to the existing GLB nodes. Both share the mesh, tape shader material and line geometry. The thin line casts no independent shadow and disappears beyond 22 m. It is fixed and has no separate braid texture, splices or flexible motion. Tape has a different roughness from the body but no retroreflection simulation.

| Version | Shape | Detail | Color | Material | Likeness | Fit | Minimum |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Original | 60 | 45 | 70 | 55 | 55 | 35 | 35 |
| Revised | 75 | 70 | 75 | 65 | 65 | 80 | 65 |

These are qualitative estimates for the pair of rings alone. Lotten as a whole still needs review.

## Verification

The passenger scenario tests both actual meshes against the pin axes, verifies support within 0.2 mm and checks the four attachment points and four free arcs. The south quay scenario exercises the existing passenger launch, which uses the same line builder at its original defaults.

In the paused city at 16 seconds, compare the originals, fitted rings and restored originals in order with five settling frames each. Use Godot NG 26443087b on Linux with Compatibility, llvmpipe, seed 74, adaptive resolution disabled, 42° field of view and 960 × 760 output. OpenCV found exact RGB matches in all six restoration checks. The difference column uses the maximum absolute channel difference amplified 30 times.

| View | Draws before → after | Change in submitted primitives |
| --- | ---: | ---: |
| Port | 1,724 → 1,722 | +800 |
| Port oblique | 531 → 530 | 0 |
| Starboard | 1,345 → 1,342 | +960 |
| Starboard oblique | 2,256 → 2,255 | 0 |
| Along hull | 2,902 → 2,900 | +880 |
| Night | 853 → 850 | +560 |

The close model uses 720 shell triangles and 480 grab line triangles per ring. These measurements do not establish frame rate changes.
