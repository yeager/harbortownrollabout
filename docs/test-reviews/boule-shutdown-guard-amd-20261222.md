# Boule shutdown audio guard — AMD, 2026-12-22

Exact game main `40b7c96f` passed 131 of 132 fresh-profile workflow scenarios. `boule_rounds` passed gameplay assertions but intermittently logged two leaked ObjectDB instances and one resource in use at exit. A verbose repeat identified `AudioStreamPlaybackWAV` and `AudioStreamWAV` for `res://audio/voices/sv_hello.wav`, loaded after the scenario's success message during quit.

Fresh-profile baseline repeats failed 3 of 9 times. Clearing player streams failed 2 of 8; a longer drain failed 3 of 10; Safe render thread failed 3 of 8. These controls do not support stream clearing, a longer drain, or render-thread switching as fixes.

The scoped guard sets `shutting_down` at the start of `_finish_quit` and returns before `_say` starts a new greeting during shutdown. In the isolated exact-main archive, `boule_rounds` passed 10 of 10 fresh-profile repeats. `emergency_defaults`, `theme_music`, `mixer_hardware_instances`, `settings_localization`, `quit_realtime`, and `vehicle_audio` also passed. The exact `87e057cf` commit then passed all 132 workflow scenarios with pinned build2 and fresh profiles; no FPS or Windows claim follows from these checks. Full-gate results: `/home/yeager/.cache/full-main-gate-87e057cf/results.tsv`.

Logs: `/home/yeager/.cache/full-main-gate-40b7c96f-1797894542/` (local AMD machine). The active dirty checkout was not used for these tests.
