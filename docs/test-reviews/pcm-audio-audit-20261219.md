# PCM audio asset review

Run from the project root using `python3 tools/audit_pcm_audio.py`.

The review read 483 16-bit PCM WAV files, with 0 decoding or truncation failures and 0 silent files. 71 files reached digital full scale. The longest identical full-scale run was 1 sample per channel.

The checker preserves every asset and reports full-scale peaks separately from failures. A single full-scale peak does not prove audible clipping. This review does not assess perceived realism, speech intelligibility, compressed audio or the complete game mix. Manual listening to a complete delivery remains open in the work list.

The report lists paths relative to the audio directory and checks channels individually. Empty input directories, empty or truncated WAV data, decoding failures and entirely silent PCM files produce a nonzero exit status.
