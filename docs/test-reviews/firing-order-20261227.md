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
