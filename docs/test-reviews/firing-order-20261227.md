# Engine synthesis preview

Built [Firing Order](https://github.com/Meenic/firing-order/tree/2f74473149e094b00201583b7b38842c8f90b2c6) locally on AMD Linux from its MIT-licensed C++17 source. Keep the tool and renders outside the game repository. The following commands reproduce the exterior microphone previews from that revision.

```sh
g++ -O2 -std=c++17 firing-order.cpp -o firing-order -pthread -ldl
./firing-order --render 9 rally-five.wav 12 0
./firing-order --render 16 heavy-diesel.wav 12 0
./firing-order --render 20 compact-diesel.wav 12 0
```

All three files contained 576,000 stereo frames of 16-bit PCM at 48 kHz. Sample peaks were −0.18, −0.18 and −1.88 dBFS respectively. Local wall times ranged from 0.66 to 0.96 seconds per file. Offline throughput does not establish audio callback deadlines or driving FPS.

The previews contain acceleration and gear changes. Looping them directly would conflict with the speed and load controls in scripts/vehicle_audio.gd. For a first game trial, use the upstream hold and render API offline at steady RPM and load, match perceived loudness against the existing engine, and check loop boundaries before replacing a clip. Keep the existing traffic audio path. No new runtime dependency or audio asset was added.

## Articulated dumper loop

The dumper now has a dedicated offline render. Its previous clip remains on the wheel loader. The [manufacturer archive and photographs](https://www.volvoce.com/global/en/products-and-services/past-products/articulated-haulers/volvo/a40g/) list the same 31,400 kg and 350 kW as the game profile. Use the 13 litre turbo diesel six from the pinned Firing Order revision above as a sound approximation. This is synthesized audio, not a recording of that vehicle.

With g++, Python 3, NumPy and SciPy installed, run the following command from the project root. Only the resulting WAV and its Godot import settings are required for playback.

```sh
python3 tools/build_dumper_engine.py /path/to/firing-order.cpp audio/dumper_diesel.wav
```

Render at 1,200 rpm and 38% pedal. Allow four seconds to settle. Blend four complete engine cycles across the loop boundary. The 2.8 s mono PCM16 asset uses 67,200 frames at 24 kHz. A second local build was byte-identical. FFmpeg ebur128 measured −17.8 LUFS against the previous −17.9 LUFS at source speed. Peak magnitude was 21,223. The difference across the seam was 1,574 PCM units against the 95th percentile internal step of 2,076. These checks do not replace listening in the full mix.

The first import used QOA compression. The playable test caught a missing PCM guard frame. Select uncompressed PCM for this file. The engine_playback test also exposed an existing QOA import on the golf cart. Restore PCM on that asset as well. This increases imported storage for the cart. The original source WAV remains unchanged. Godot NG 26443087b then mixed two complete loops for each of 44 unique road engine sounds matching the source samples. The playable dumper test verified the actual emitter, pitch response and guard frame. No synthesis runs during gameplay.

## Fleet engine bank

The [fleet builder](../../tools/build_fleet_audio.py) supersedes the earlier single-dumper recipe for current game audio. It uses the same pinned Firing Order revision. The numbered presets, speeds and pedal settings are design choices for a fictional fleet. Historical filenames ending in `recorded_engine` now contain synthesized loops. Preserve the paths for import UIDs and existing vehicle profiles.

- 51 combustion loops use the engine simulation, including a separate tandem roller and three marine sounds. Shared profiles still share clips. Existing pitch, load, traffic and range logic runs in Godot.
- Six short ignition and shutdown clips use the simulator's start and ignition controls.
- Six electric drives, tram rolling and two helicopter rotors use the original stems through Firing Order Studio. The [adapter](../../tools/fleet_audio.cpp) supplies the mechanical channel to the external microphone model. The temporary header generalizes the render input without changing the upstream checkout. These nine sounds are processed originals. The app has no native electric or rotor preset.
- Horns, EV ready tones, safety alerts, hydraulics, road noise and water wash remain separate. No runtime simulator or new audio process is required.

From a full checkout that includes the original stems at commit `672d01963e526cf6be3ecd30f5c5ef80a7d50082`, install g++, Python 3, SciPy, NumPy and FFmpeg. Build into a fresh staging directory.

```sh
stage=$(mktemp -d)
OPENBLAS_NUM_THREADS=1 python3 tools/build_fleet_audio.py /path/to/firing-order.cpp "$stage"
```

The four-second lead-in and cycle-aligned crossfade apply to steady loops. Non-piston stems repeat at their source period. Short events fade at both ends. The first loudness-only build missed the van RMS target by 4.5 dB. The final pass matches motor RMS and limits spectral adjustment to a 10 dB shelf in either direction. At source speed 51 of 66 renders fell within 1 LUFS of the original and the largest change was 3.8 LUFS. A listening pass in a busy city is still needed. Peak sample magnitude stayed below 0.94 full scale. Every boundary step was below the 95th percentile of internal steps. Two builds produced identical files, with 66 distinct outputs.

On Linux with Godot NG 26443087b, engine_playback checked two source-matched cycles of all 60 PCM loops including 44 road sounds. vehicle_audio passed 77 player vehicles and 18 traffic engines. special_vehicle_audio, articulated_dumper_playable and paving_job passed including the new roller selection. work_audio_mix passed with the same six ignition clips before the steady-loop rebalance. Uncompressed imports trade storage for PCM guard frames. No frame-rate change was measured.
