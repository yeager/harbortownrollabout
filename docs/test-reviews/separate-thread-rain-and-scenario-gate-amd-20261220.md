# Separate-render rain and scenario gate — AMD Linux, 2026-12-20

This follow-up used the isolated exact-game `016e4bbb` candidate and locally built Godot NG `bb1eea463c` source from the current-game FPS comparison. The product pin and default remain unchanged.

## Fixed-position airborne rain

The earlier camera route moved beyond most airborne rain after frame 30. A fixed camera/player pose at route frame 15 was therefore held for 31 frames. Safe and separate runs each had visible-versus-hidden rain changes in every frame. Changed-pixel minimum/median/maximum were 254/1,232/3,694 in safe mode and 273/1,454/3,145 in separate mode. Neither sequence repeated an adjacent frame exactly. The candidate retains animated rain, but particle positions and burst timing differ. These checks do not prove equal rain quality or a common activation clock.

## Scenario gate

All 132 scenarios in the game workflow were run with fresh isolated profiles against the separate-render candidate. 129 passed on first attempt. `tipper_delivery` and `tipper_delivery_touch` reported that the tipper has no dedicated selector image; the pinned a1 safe-mode baseline reproduced the first failure. `recovery_route` stalled behind traffic once; the pinned baseline passed and two candidate retries passed, so intermittent reliability remains open. This is not a clean 132/132 gate. The Godot NG experimental-thread warning appeared as expected.

The local rainy Bakery A/B/B/A remains a 7.461/6.0305 ms paired frame-time lead on AMD Linux. Neither these scenario results nor the rain pixel counts establish Windows/macOS FPS, monitor presentation, or production-ready weather parity. Keep the rendering default and engine pin unchanged while investigating a shared rain activation clock and native behavior.

Raw logs and captures: `/home/yeager/.cache/separate-candidate-current/full-gate{,-tail}.log`, `full-gate/`, `baseline-check/`, `recovery-retry/`, and `temporal-hold15-{safe,safe-hidden,separate,separate-hidden}/`.
