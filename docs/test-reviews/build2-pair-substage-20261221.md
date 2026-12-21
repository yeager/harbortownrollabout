# Build 2 pairing substage attribution (AMD Linux)

An isolated diagnostic editor was rebuilt from locked Godot NG source `26443087bfe952f18f84f3a1973f9c3bd2ad66eb` to aggregate timings around `RendererSceneCull::PairInstances::pair` BVH queries and pair-list processing. The active engine and game were not changed. The probe first removed the earlier per-callback type-mask counters, which had biased the query phase. It takes clocks once per pair call, not once per BVH callback.

A fresh absolute XDG profile ran the graphical 120-frame Bakery evening-rain drive on AMD Linux. The run exited zero, retained focus for 120/120 frames, and matched player checksum `2959828472` and traffic trajectory checksum `3535524723`. Over 1,200,000 pair calls in the measured route, aggregate query time was 228,291 µs (51.5%) and pair-list time was 215,349 µs (48.5%). A previous instrumented run with the callback counters present assigned 54.5% to queries, showing measurement sensitivity.

The diagnostic editor differs from the pinned CI executable; its clocks and logging perturb execution. These instrumented substage timings do not establish frame savings. The type-mask reorder was independently rejected because only 0.422% of 6.7 million callbacks had a rejecting mask. Earlier pair-record retention also lacked a repeatable frame-time gain. No engine product patch follows. Any new query or list optimization needs a behavior-preserving implementation and focused rendered A/B/B/A.

Raw evidence: `/home/yeager/.cache/pair-substage-20261221/clean/run.log` and `/home/yeager/.cache/build2-cpu-hotspots-20261221/substage-clean-build.log`.
