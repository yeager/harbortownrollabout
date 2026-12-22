# Original puddle entry splash · 22 December 2026

## Scope and provenance

This isolated candidate starts from game `038beba7`, with pinned Godot NG build 2 `26443087b`. Only `tools/make_puddle_splash.py`, its generated `audio/tyre_puddle.wav`, and this review are proposed source changes. The canonical source and original dirty checkout were preserved. No circulation prototype was changed.

The generator synthesizes every sample locally from seeded NumPy noise and envelopes. No recording, downloaded sound, sample library, external audio model or third-party source is used. Seed: 4519. The original code and generated asset are covered by the repository's GPL-3.0-only license. Rebuild with `python3 tools/make_puddle_splash.py` from the project root. Two calls produced identical PCM.

The previous generator and WAV remain in the private evidence directory. The old sound combines three fixed low slaps with clusters of rising sinusoidal chirps. The replacement uses one short pressure pulse, modulated broadband spray and irregular short noise droplets. The existing separate `tire_water_spray.wav` rolling layer remains intact. This is a sound-design candidate, not a claim of field-recorded vehicle realism.

## Existing triggers retained

`StreetPuddles` already sweeps wheel paths against the visible puddle ellipses; it does not repeatedly trigger a wheel remaining inside. It excludes stationary movement, teleports, dry weather and snow. Speed controls gain and pitch; puddle fill scales gain. Narrow tires retain their softer, higher-pitched treatment. Trailer wheels retain their independent hitch transforms.

The 0.26 s cooldown intentionally merges rapid axle entries and limits nearby traffic. Four-wheel stress checks produced two axle events at 2 m/s and one merged event at 12 m/s. The replacement removes the old recording's three built-in impacts from each actual detected contact. No trigger, bus, attenuation, cooldown, voice count or runtime allocation was changed: at most two player voices and two reusable nearby-traffic sources remain.

## Waveform checks

Both assets are mono 44.1 kHz, 16-bit PCM, with zero-valued endpoints and no full-scale samples.

| Measurement | Previous | Candidate |
|---|---:|---:|
| Duration | 0.760 s | 0.580 s |
| Peak | -0.972 dBFS | -6.000 dBFS |
| RMS | -19.021 dBFS | -18.910 dBFS |
| Mean/DC | 0.00335246 | -0.000000031 |

The candidate is 0.112 dB higher in RMS while providing 5.029 dB more asset peak headroom. It is not simply a quieter version of the old asset. A conservative offline overlap sweep across pitches 0.78–1.65 and cooldown-spaced player plus traffic contacts reached -2.466 dBFS for the candidate. The same artificial sweep reached +1.337 dBFS for the old asset; that is a synthetic worst-case sum, **not evidence of clipping during actual play**. The unchanged Master limiter and other game sounds are not represented in that sum.

## Pinned runtime verification

Fresh absolute XDG directories, non-X3D CPU affinity 8–11, no GPU rendering:

- Headless editor import passed with no warnings or errors.
- `tests/street_puddles.gd` passed: all six rail crossings in both directions, 210 puddles, nearby traffic, player/traffic coexistence, interior attenuation, narrow vehicles, pause, exit, dry weather, snow and both avatars' wet footsteps.
- `tests/rain_drive_mix.gd -- --save-preview` passed with PulseAudio. Motor, traffic, rain, radio and puddle splash overlapped. Both capture taps recorded 155,136 stereo frames with zero discarded frames. Before/after limiter RMS: -26.94/-26.94 dBFS; peak: -9.61/-9.61 dBFS. Weather mute produced zero energy and restored audio afterwards.
- `tests/semitrailer.gd` passed, retaining forward/reverse trailer-wheel puddle behavior.
- A focused private trigger probe passed: actual axle counts, no inside-to-inside retrigger after cooldown expiry, reverse entry, narrow gain, wetness gain, stationary movement, teleport rejection, snow rejection and unchanged player polyphony. Two earlier probe attempts omitted the audio-thread drain before shutdown and logged resource leaks; they are excluded. The final probe waits for audio cleanup and logs no warnings or errors.

The full-mix result establishes headroom in this captured scenario, not an isolated comparison of complete baseline/candidate mixes or Windows behavior. No FPS or subjective quality improvement is claimed.

## Audition and retained evidence

No listening verification was performed. The tool environment provided signal analysis and a real audio-driver capture, but no verified auditory review. Listen to the before/after preview and actual rain mix before accepting the perceived quality or model-specific realism; the broader delivery/radio/speech listening task remains open.

Private evidence: `/home/yeager/.cache/ht-puddle-audio-evidence-20261222/`. It contains baseline code/WAV, `waveform-analysis.json`, `puddle-before-after.wav` (old clip, 0.5 s silence, new clip), `rain-drive.wav`, clean scenario logs/results, `trigger_probe.gd`, and the accepted `trigger3.log`. These local previews and test artifacts are not proposed package contents.

## Root confirmation on current main

The exact three-file candidate was composed onto `58a438b5`, preserving its verified player-position guard. Root independently rebuilt the PCM and confirmed byte equality, silent endpoints and negligible DC. The generated WAV SHA-256 is `7b28fdb7322ed9a599dd0a69f09f3f9216d1bd7a7f19bdc628bfbc142f55d927`.

Fresh-profile pinned editor import, `street_puddles`, `semitrailer` and `rain_drive_mix -- --save-preview` pass on the actual canonical checkout. The root rain capture contains all five expected layers, 155,648 frames per tap and zero discarded frames. Before/after limiter RMS is −26.45/−26.46 dBFS and peak is −9.11 dBFS. These independently captured levels vary slightly from the earlier isolated run; neither is an identical full-mix baseline comparison. Root listening acceptance is still open.

Root test profiles under `/home/yeager/.cache/harbortown-tests/`: `scenario-kxyrd1iz` (import), `scenario-1c97dw1o` (puddles), `scenario-ti59wl6f` (trailer), and `scenario-ekf5zgbe` (rain mix). The last retains its generated preview and Godot log.
