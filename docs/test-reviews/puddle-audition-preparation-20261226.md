# Puddle splash listening preparation (2026-12-26)

The private evidence directory named in `docs/test-reviews/puddle-audio-original-synthesis-amd-20261222.md` is absent on this workstation. I restored the previous WAV with `git show 7d7c2694^:audio/tyre_puddle.wav` and copied the current committed WAV. The current copy's SHA-256 is `7b28fdb7322ed9a599dd0a69f09f3f9216d1bd7a7f19bdc628bfbc142f55d927`, matching the documented replacement.

`make_preview.py` creates `puddle-before-after-twice.wav`: previous, 0.5 s silence, current, repeated once. The original source levels are preserved: previous RMS -19.021 dBFS, current -18.910 dBFS, a 0.112 dB difference. `make_isolated_mix.py` creates two identical 3.2 s stereo rain/roof/motor/rolling-water beds with one splash inserted at 1.0 s at a fixed -4 dB gain. This is a local audition aid, **not an actual game mix**. Both mixes stay below full scale; previous peak -3.64 dBFS and current peak -7.26 dBFS. The scripts use only project-owned audio and write outside the repository.

The model's tool channel cannot receive local audio for listening; attempting to attach the WAV returned “audio content omitted because you do not support audio input.” No human or audio-capable listening result was available. A quality judgment and worklist item 2714 therefore remain open. No active repository files changed.

For later actual-mix acceptance, use a quiet host, fresh absolute XDG paths and the pinned binary from the project root:

```sh
HT_PUDDLE_PROFILE=$(mktemp -d /home/yeager/.cache/ht-puddle-mix-XXXXXX)
mkdir -p "$HT_PUDDLE_PROFILE/data" "$HT_PUDDLE_PROFILE/config" "$HT_PUDDLE_PROFILE/cache"
XDG_DATA_HOME="$HT_PUDDLE_PROFILE/data" XDG_CONFIG_HOME="$HT_PUDDLE_PROFILE/config" XDG_CACHE_HOME="$HT_PUDDLE_PROFILE/cache" \
  timeout 120 /home/yeager/.local/bin/godot-4.8 --headless --audio-driver PulseAudio \
  --script res://tests/rain_drive_mix.gd -- --save-preview
```

Confirm splash/motor/traffic/rain/radio overlap and zero discarded frames. The generated `user://rain-drive.wav` belongs to that fresh profile. Compare it by ear with the equal-level A/B and, ideally, a matched prior-asset full-game capture. The full-city run was deferred because available RAM was about 8 GiB with swap full while another development task was active.
