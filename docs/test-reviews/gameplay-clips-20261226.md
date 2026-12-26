# Gameplay clips

Press Ctrl+F12 during gameplay to start recording. Press it again to stop. Recording ends automatically after 30 seconds or when the game is paused. The HUD reports the saved path or a failure.

Clips are written to the system Pictures folder under `Harbortown Rollabout/Clips`. If the Pictures folder is unavailable, the game uses its user-data directory. Output is AVI with Motion JPEG video and stereo 16-bit PCM audio, at up to 960 × 540 and 15 frames per second. A player with MJPEG/AVI support can open the file.

The recorder bounds queued images and audio storage. It repeats frames when rendering cannot keep up with the output rate, and aligns the audio stream length to the video duration. A separate reader drains the master audio capture independently of rendering. Encoding and file writes run on a worker. A partial file is renamed only after successful finalization. Lost audio or write failures are reported.

## Verification

- `tests/gameplay_clip_avi.gd` generated a two-second clip with a 440 Hz signal. FFprobe identified 30 MJPEG frames at 15 fps and 96,000 stereo PCM frames at 48 kHz. The writer rejected a frame count beyond the cap.
- `tests/gameplay_clip_render.gd` ran against the pinned Godot NG build and AMD OpenGL. Manual stop and the simulated 30-second deadline produced playable clips. The captured image was inspected and the audio stream was decoded. The initial deadline test advanced the clock. A subsequent `--real-deadline` run recorded continuously to the real 30-second deadline. FFprobe confirmed 450 video frames and 1,323,000 stereo audio frames at 44.1 kHz. Both streams decoded successfully.
- `tools/benchmark_gameplay_clip.gd` measures held-view frame intervals with recording off/on/on/off. On AMD OpenGL, off/on/on/off medians were 21.190 / 21.008 / 21.475 / 21.248 ms and p95 values were 23.062 / 24.415 / 24.505 / 23.539 ms. This includes readback and encoding while recording, but does not measure a driving route.

Native Windows and macOS playback and performance remain unverified. Recording adds GPU readback, CPU encoding and disk traffic, so its cost depends on the system.
