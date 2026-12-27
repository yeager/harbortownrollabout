# Road milling machine crawler roller finish · 27 December 2026

An actual-city low-angle view showed a row of bright, near-white support rollers beneath each crawler. They read as exposed balls instead of part of the track undercarriage. The [official Wirtgen W 100 Fi series brochure, undercarriage photo on page 8](https://www.wirtgen-group.com/binary/full/o229540v77_W_brochuredatasheet_W100FiW130Fi_0922_V1_EN.pdf#page=8) provided an independent reference for a darker crawler assembly. The playable vehicle remains a generic design.

The five lower support rollers in each of the four crawler pods now use the existing dark frame finish. The rollers, shoes, end sprockets, animation pivots, collision and job behavior retain their geometry and positions. The exposed end hubs remain light steel, preserving axle legibility. This is a material assignment change in `environment/work_vehicle_yard.gd`; no new mesh or material was added.

| View | Before | After |
| --- | --- | --- |
| Low side daylight | ![Before, daylight](../verification/road-mill-track-rollers-control-day-20261227.png) | ![After, daylight](../verification/road-mill-track-rollers-candidate-day-20261227.png) |
| Low side night | ![Before, night](../verification/road-mill-track-rollers-control-night-20261227.png) | ![After, night](../verification/road-mill-track-rollers-candidate-night-20261227.png) |

The paired actual-city 1280×800 AMD OpenGL Compatibility captures used the pinned Godot NG `4.8.stable_harbortown2.harbortown.26443087b`, the same fixed camera and fresh absolute XDG profiles. The support-roller row is less visually dominant while the track loop and end hubs remain readable. Day and night captures retained 11,971/9,079 draw calls and 1,430,415/1,069,307 submitted primitives, respectively. These counters do not establish frame-time or Windows performance.

The pinned `road_milling_resume` scenario completed the eight-metre job, track-wheel motion in both directions, checkpoint resume and reset. `steering_rake` also passed. Broader material realism and a current six-axis quality reassessment remain open.
