# Five local radio songs

| Language | Installed take | Suno only |
| --- | --- | --- |
| DE | [Der gelbe Bus](https://suno.com/song/c782b56e-7310-42aa-a28a-e2e5dc8c1db1) | [Alternate](https://suno.com/song/33f9a899-ed0c-4c2c-abbd-20c128354352) |
| ES | [La vuelta del tranvía](https://suno.com/song/b564808a-7c9f-47b1-9d2b-7a98145458e6) | [Alternate](https://suno.com/song/bea433d9-6ca7-4745-bd3e-70582943ebe5) |
| FR | [Le bal des balayeuses](https://suno.com/song/981620bf-9867-441b-a9fd-99a7d0990ff5) | [Alternate](https://suno.com/song/f554feab-a201-4ea2-bc31-8c53c1379df8) |
| FI | [Valot jäällä](https://suno.com/song/1ab5642e-9bac-4d73-83a7-5c6b32d33386) | [Alternate](https://suno.com/song/4be4445d-c0d8-41d1-a0de-a36e72b73227) |
| NB | [Under broa](https://suno.com/song/b6a087ca-dc0d-4856-99f4-c88cc171d547) | [Alternate](https://suno.com/song/2418d0cb-0a44-466b-9231-3395c52e234a) |

The [manifest](radio-additions-20261230.json) records lyrics, source IDs, master and output hashes and decoded measurements. The original Suno WAVs stay outside the game. Each first take uses a constant gain adjustment toward −16 LUFS. The German recording also fades over its final two seconds after automated listening flagged the cutoff. The final 100 ms of the MP3 measured −65 dB mean volume. The other four automated checks reported no obvious glitches. Human listening and native speaker review remain open.

All five stereo MP3s decoded fully at 48 kHz and 192 kbit/s. Integrated loudness ranged from −16.26 to −16.24 LUFS and true peak from −4.63 to −3.76 dBTP. Each file includes lyrics and a language tag. The pinned Godot NG importer produced the MP3 resource metadata in an isolated project.

The headless vehicle radio scenario on Godot NG 26443087b passed rotation, language changes, pause, vehicle audio and speech attenuation. It found seven full songs each for German, Spanish, Finnish, French and Norwegian Bokmål, and 21 each for Swedish and English.
