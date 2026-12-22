# North parking apron

The FamilyEstate reached an 82 mm step where its former parking slab at −0.100 m met the shared driveway at −0.018 m. The existing sidewalk blocks a straight exit from that bay. The usable route follows the aisle at z = 47.5 m, then turns into the eight-metre driveway centred at x = −207 m.

![The five north parking bays, driveway and aisle in the running game](../verification/north-parking-apron.jpg)

The [Nobina yard photograph on PDF page 28](https://www.nobina.com/siteassets/dokument/rapporter/2021/nobina_swe_ars2020.pdf#page=28) and [Swedish parking and access photograph on page 35](https://www.edsviken.se/files/contentFiles/dokument/evenemang/20160310/Lars_Erik_Widarsson.pdf#page=35) informed the continuous asphalt surface, white bay lines and open aisle. Dimensions come from the game.

## Geometry

The junction lay-by west of car 29 and the truck approach behind car 15 already meet the driveway height. Their respective gaps to the closest tyre edges are about 0.71 m and 1.77 m. Running a full 82 mm ramp through either gap would exceed 2% or put parked tyres on a slope.

The new slab therefore meets all three adjoining surfaces at −0.018 m, with flat support under all 20 tyres. The 4.1 m band between x = −218.1 and −214.0 m falls at 1% from each side toward x = −216.05 m. The low line is 20.5 mm below the tyre pads and extends to the open rear edge. There is no simulated water flow. The elevated sidewalk remains at +0.065 m up to the driveway opening. No bay changed its horizontal position, orientation or assigned car.

The two wings are one 52-triangle mesh replacing a 12-triangle box. They stop at the existing lay-by, driveway and truck approach. The game assigns the shared road finish to the imported surface so the rectangular puddle generator does not treat the whole outline as one flat road. Five rectangular pads and the analytical crossfall supply the same height to walkers and vehicles. All ten stripes use the existing paint batch. Each aligns to its own edge heights.

## Rebuild and verification

Astra 6.3 modeling pass on game revision `7bdc7afd6b4f0b599598036704b3cbc6260e4b01` with [Bob](https://github.com/Bndrwe/bob) 0.1.5 and Blender 5.3.1. Run in an isolated checkout with Bob on PATH.

```sh
blender -b --factory-startup --python-exit-code 1 --python tools/build_north_parking.py
godot-ng --headless --import
godot-ng --headless --script res://tests/north_parking.gd
godot-ng --headless --script res://tests/north_parking_restore.gd
```

Two exports matched SHA-256 `4de658eabb1e6b95245d0c747591a61ca6f4af70cc49325525b72174f5ae07be`. The standalone OBJ has two separate wings and relies on a runtime material. Blender game-profile QA with the shared asphalt finish and the existing 12-triangle driveway represented at its surveyed dimensions passed. The two warnings cover six pairs of internal contact faces against that separate pavement and the intentional −0.2 m base elevation. Six-direction random-colour and wire views were inspected. The 52 apron triangles have no degenerate faces or UV overlaps.

Pinned Godot NG build 2 (26443087b) passed both tests above plus fleet_home_registry, fleet_parking and tram_signals. The new tests compare the imported triangles with 1,860 surface and walking samples, traverse the aisle and driveway in both directions, check the 20 tyre footprints, both sides of each car and ten stripe transforms. Preliminary Mesa llvmpipe views covered the lot, estate, driveway and both adjoining approaches; final publication uses the later hardware captures below. The rendered paint batch contained all ten stripes with bottom faces 0.50 mm above the asphalt.

A separate circulation prototype sampled the two-metre-radius turns and approach at 1 cm intervals. The reverse-in check reversed the curve, calculated a new travel heading and faced the chassis opposite travel. Maximum wheel-plane residuals stayed below the unchanged 5 mm limit.

| Vehicle | Outbound | Reverse-in | Blocked or unsupported poses |
|---|---:|---:|---:|
| Vovlo 434 (29) | 2.4725 mm | 2.5695 mm | 0 of 5,460 |
| FamilyEstate (30) | 1.3029 mm | 0.9103 mm | 0 of 4,260 |

These are static sweeps against building, roadside and other parked vehicle bounds. The experimental route and lease scripts are separate from the apron. Live traffic scheduling, full fleet circulation and hardware frame time remain outside this check.

## Older saves

A former checkpoint placed the active FamilyEstate, its parked representation and its driver on foot 82 mm below the new pavement. Only a position at the former −0.100 m height inside the previously exposed slab qualifies for reprojection. This excludes the sidewalk, avenue, driveway, truck approach and service lay-by. Parked fleet records must also have all four former footprint corners on the old slab and pass the existing placement checks. The restore scenario exercised the active car, a walker, a moved fleet car, rejection of a formerly invalid straddling footprint, and the newly saved poses after switching away from and back to the original profile.

## Composed main and hardware gate

Root composed the frozen apron with `a9980013`, including the later local-coordinate Lotten colliders. Fresh-profile north parking, legacy restore, fleet registry, general profile resume and ferry collider stability scenarios all pass on this combined source. An independent archive with only the eleven scoped source/artifact overlays also passed the five model/registry/parking/tram scenarios. Both new tests fail against the former terrain for their intended geometry/restore assertions, without parse or import errors.

The published image comes from five fresh final 1280×800 AMD X11/OpenGL Safe views on the composed source, not the earlier software captures. All were reviewed; the diagnostic camera and hidden HUD are explicit. The observer freezes simulation and uses a fixed daytime setting. Run it with a fresh isolated profile:

```sh
python3 tools/run_godot_scenario.py -- godot-ng --display-driver x11 --rendering-method gl_compatibility --render-thread safe --resolution 1280x800 --script res://tools/north_parking_review.gd
```

A seeded headless A/B/B/A CPU guard (exact original `7bdc7afd` versus the eleven-file apron overlay, pinned build 2, X3D cores 0–7/16–23, fresh absolute XDG per run, 240 measured driving steps after ten warmups) retains identical player/traffic and tram traces. Movement medians are 0.758/0.754/0.762/0.763 ms. Candidate changes are within control drift; these samples establish no speedup or rendered FPS result. The mesh adds 40 triangles and no extra main surface over the previous box. Native Windows/macOS packaging and full-fleet circulation remain separate gates.

Evidence: `/home/yeager/.cache/ht-north-astra/`, `/home/yeager/.cache/ht-north-independent/` and `/home/yeager/.cache/ht-north-composed-a998/`. No private circulation helper is included in this change.
