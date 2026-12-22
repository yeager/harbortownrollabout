# Bridge vehicle contact audit — AMD Linux

Source: exact game main `6bcc54ebe3f3b9ea37321c0fb1e20dd048cf1119`, extracted with `git archive` into `/home/yeager/.cache/bridge-fleet-audit-6bcc54eb/game`. Engine: pinned Godot NG build2 `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` (`godot-4.8`). Each test used fresh absolute XDG data, config, and cache paths. The active game checkout retained its 415 preexisting dirty files.

## Results

- `tests/water_exit.gd --bridge-contact-only` passed. It places each road vehicle with tyres at 121 positions on each bridge in both headings and checks each wheel against `_surface_height` within 2.5 cm. The articulated dumper is covered by its dedicated dynamic scenario.
- `tests/jumps.gd` passed, including fast and slow approaches, contact for its selected vehicles, and bridge camera clearance.
- `tests/articulated_dumper_bridge.gd --capture` passed four dynamic south-bridge crossings: both headings, straight and turning. Maximum measured six-wheel gap was `0.00199149 m`; maximum articulation in the turning passes was `8.633°`. The first unmodified capture was only 64×64 pixels, so I changed **only the isolated archive's test script** to set the root viewport to 1280×720 and reran it. The 12 graphical captures were inspected in [the montage](/home/yeager/.cache/bridge-fleet-audit-6bcc54eb/ax40-montage.jpg); visible wheels sit on the ramp and crest. Raw captures and logs are under `/home/yeager/.cache/bridge-fleet-audit-6bcc54eb/`.
- `tests/scooter_bridge_fit_probe.gd` passed 968 forced wheel contacts on both bridges/headings. Maximum wheel gap was `0.00161698 m`; maximum hand-to-grip gap was `0.000016 m`. The ordinary scooter route traverses no bridge positions, so this is forced-pose evidence.

No flying vehicle was reproduced. The fleet contact test uses scripted poses, so it does not establish dynamic driving behavior for every vehicle. The AX40 dynamic check covers the south bridge only; graphical captures were reviewed on AMD Linux/OpenGL Compatibility and do not establish Windows behavior. No production patch is justified by these results. The active project, engine pin, and release remain unchanged.
