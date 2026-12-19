# Gameplay audio review

## Verified behavior

The road cockpit, tram driver view, police boat wheelhouse, combine cab and mobile crane operator cab now select interior weather and street attenuation according to the active camera. Exterior and idle orbit views return to outdoor sound. Tram passengers retain distance-dependent attenuation through open platform doors.

The spatial listener follows the combine operator, mobile crane turret and warehouse forklift driver. Tests cover movement, crane swing, leaving the machine and restored warehouse jobs. Ferry passenger velocity follows the ferry crossing in both directions and returns to walking velocity after disembarking.

Camera turns set vehicle stereo orientation. A fixed horn in front of the road vehicle produced approximately three times as much energy in the expected channel when looking to either side. The listener remains attached to the vehicle for distance attenuation.

Rain, roof rain, winter wind, checkout sounds, toy recovery cues, footsteps, cat calls and pickup chimes use the traffic audio bus for automatic speech ducking. The user-facing traffic slider controls traffic sirens, not the entire bus. There is currently no separate ambience slider. A programmatic weather bus mute was measured in the captured Master mix and produced zero energy, with nonzero energy before muting and after restoration.

Weather and city ambience stop immediately on pause and menu transitions. Fountain summer audio resumes after pause and remains off in winter. Fountain gain also follows street attenuation.

## Verification coverage

Relevant scenarios include vehicle_audio, special_vehicle_audio, work_audio_mix, rain_drive_mix, pause_effects, quay_audio, environment_playback, engine_playback, tram_passenger, tram_announcements, bus_announcements, dispatch_audio, sweeper_voice, mobile_crane, harvest_delivery, warehouse_loading, warehouse_resume, ferry_passenger, idle_camera and evening_parade.

Use the pinned Godot NG and isolated scenario launcher. For example, from the imported project root run:

```sh
python3 tools/run_godot_scenario.py --timeout 200 -- godot-ng --headless --script res://tests/rain_drive_mix.gd
```

The launcher isolates saved data and rejects logged script errors even when Godot exits with status zero. Inspect the complete log and the actual scope of each scenario before making broader claims.

The [asset integrity review](pcm-audio-audit-20261219.md) records 483 PCM WAV files and 1,059 compressed voice/dispatch files. Decodability and non-silence are verified independently of perceived quality.

## Remaining review

- Listen to a complete delivery with radio, traffic and speech active. This remains open in the work list.
- Assess pronunciation and intelligibility in all seven languages.
- Compare generated engine and equipment effects with suitable real vehicle recordings before claiming model-specific realism.
- Evaluate the complete mix on Windows hardware, including the reported RTX 4060 machine.
- Measure frame-time impact separately. Passing range or audio tests does not establish a frame-rate improvement.

Automated signal and behavior checks do not replace listening. This report does not assign a numerical quality score or establish completion of all sound design work.

## Literal resource references

A scan of GDScript files under scripts, environment and tests found 242 unique literal audio resource paths. Every referenced WAV, Ogg and MP3 file existed on disk. Paths built with format substitutions were excluded from this scan and need scenario or catalog verification.

## Crossing warning source comparison

A local comparison examined the first audio stream of the user-supplied IMG_4510.mov and audio/tram_crossing_warning.wav. Both were decoded to mono 16 kHz floating-point samples using FFmpeg. The decoded source contained about 5.695 seconds and the game asset 2.535 seconds.

FFT cross-correlation placed the largest absolute match at 0.6796875 seconds into the source. Pearson correlation over the aligned game-length interval was approximately -0.613. This suggests related signal content with a polarity or processing difference, but does not establish an exact extraction, processing recipe or proven provenance. Listening and a reproducible extraction history remain needed before claiming an exact source match. The source video was inspected locally and was not uploaded or added to the repository.

The separate local audition candidate can be recreated using:

```sh
python3 tools/extract_tram_warning.py /path/to/IMG_4510.mov /path/to/candidate.wav
```

The default interval is 0.68–3.215 seconds of the first audio stream, using the left channel at 24 kHz. A constant gain sets the peak to 0.5 and 15 ms fades protect the endpoints. Output metadata records the parameters and decoded PCM checksum. Re-extraction produced byte-identical PCM to the initial candidate. The tool refuses existing outputs and leaves the installed game asset unchanged.
