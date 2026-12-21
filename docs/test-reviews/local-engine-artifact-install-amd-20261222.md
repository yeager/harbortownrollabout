# Local checksum-pinned engine artifact install, AMD

The optional `--asset-dir` reads the two filenames listed in `tools/godot_engine.json` from an existing local directory. It checks each file's locked byte size and SHA-256 before the existing archive, editor version, and template-version checks. The default download path is unchanged. The local path does not create or read the download cache.

From the isolated game archive, `python3 -m unittest tests/test_engine_installer.py` passed all 10 tests. The added cases reject missing, wrong-size and wrong-checksum local artifacts, verify that the local mode makes no network call or download cache, and exercise an idempotent install with fixture editor and templates.

A full local install also passed using the unchanged build2 lock and the existing, checksum-pinned artifacts in `/home/yeager/.cache/harbortown-engine/26443087bfe952f18f84f3a1973f9c3bd2ad66eb`. The command installed to `/home/yeager/.cache/hb-local-installer-20261222/install`, leaving the user's editor and templates untouched:

```sh
python3 tools/install_godot_engine.py \
  --asset-dir /home/yeager/.cache/harbortown-engine/26443087bfe952f18f84f3a1973f9c3bd2ad66eb \
  --cache-dir /home/yeager/.cache/hb-local-installer-20261222/unused-cache \
  --engine-root /home/yeager/.cache/hb-local-installer-20261222/install/engine \
  --bin-dir /home/yeager/.cache/hb-local-installer-20261222/install/bin \
  --template-root /home/yeager/.cache/hb-local-installer-20261222/install/templates
```

The returned editor identity was `4.8.stable_harbortown2.harbortown.26443087b` and template directory `4.8.stable_harbortown2`. The lock's `build_manifest_sha256` remains descriptive metadata: the existing installer does not fetch or verify that manifest in either mode. This feature does not create new platform artifacts, validate Windows/macOS binaries, update the engine pin, or publish a release.
