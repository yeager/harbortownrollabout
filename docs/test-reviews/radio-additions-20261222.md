# Radio integration verification — 2026-12-22

Seven distinct stereo WAV masters were downloaded and decoded successfully. The game receives 192 kbit/s stereo MP3s at 48 kHz, encoded from those masters with constant gain to match the existing -16 LUFS radio target. The original masters stay outside the project/export. No existing MP3 changed: all 70 earlier file hashes match.

Complete decoded MP3 measurements are -16.26 to -16.24 LUFS and -4.77 to -3.46 dBTP. The 0.5 LU acceptance band is tighter than the existing library’s 1 LU per-track gain threshold. The small lossy-codec loudness shift stays within that policy; no runtime gain entry or compressor change is needed. Metadata, lengths, channel/sample format and complete decoding pass for all seven files. The manifest records source/output hashes and measured values.

There are now 21 full songs each in Swedish and English, six each in German, Spanish, French, Finnish and Norwegian Bokmål, and five unchanged station announcements. The language-aware filename/discovery path is unchanged. The radio regression minimums reflect these new counts.

Before download, automated Suno listening assessments reported the selected recordings in their intended languages with intelligible vocals and no material defects. This is separate from human listening and in-game mixing acceptance. The French car-wash draft with an unconfirmed headroom flag is not among the seven installed recordings.

Pinned-engine import, the complete vehicle_radio scenario and theme_music regression pass with isolated user data. All six translation catalogs pass with 1,216 messages each. All seven actual recordings were hash-checked and selected through the game radio in wide and narrow/large-text graphical captures; exact displayed titles and valid streams were asserted. Root reviewed both seven-language title sheets. The existing station illustration is the intentional fallback cover. See the [HUD review](side-hud-20261222.md) for the layouts. No Windows audio-device or frame-rate claim is made.
