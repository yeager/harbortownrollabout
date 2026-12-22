# Paused phone playback CI diagnostic — AMD Linux

The non-release native package runs for game `1c5b6d9c` and `33c2431e` both failed only `tests/vehicle_radio.gd:548`: the recorded phone voice playback position differed after a 0.25-second paused interval. Both runs used locked Godot NG build 2. This was an assertion, not a reported game crash.

An isolated exact `1c5b6d9c` archive was imported with the locked editor. Seven fresh-XDG headless `vehicle_radio` runs passed, including two concurrent runs pinned to one CPU. Instrumented local offsets varied in approximately 92.88 ms mixer steps before pause, but both phone voices had zero measured movement during pause in all seven runs, with the same playback object and `stream_paused=true`. Local logs are under `/home/yeager/.cache/hb-radio-pause-1c/run{1..7}/run.log`.

The committed test now prints the before/after offsets, difference, pause flag, playback identity and playing state only if its existing exact-position assertion would fail. An isolated run with this diagnostic passed. This changes neither game audio nor the pass condition. The CI-specific cause remains unproven until a new native run logs the mismatch.
