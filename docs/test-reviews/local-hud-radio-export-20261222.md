# Current local Linux export — 2026-12-22

Exact source: `80f14f5fe8850902457e164f5f29e853fae5bc7d`, tree `e4e443721ca21816fbe42f173521af228dcf817e`. This includes the higher road camera, side-only HUD and seven new radio songs. Pinned Godot NG build 2 and its matched Linux release template are unchanged.

A fresh Git archive was imported/exported locally on the AMD workstation. All 7,428 tracked source blobs still match Git after export. The normal importer-generated boule scoreboard scale is recorded separately as a generated dependency. An initial exporter invocation could not find templates inside its nested isolated profile; that attempt is excluded. The successful export uses fresh absolute XDG directories with the matched template directory mapped explicitly.

Verification:

- Actual Linux release executable reaches the main menu and reports a ready speedometer on an owned Xvfb/llvmpipe display, X11/OpenGL Safe, with fresh user data and no logged errors. No desktop takeover or normal player profile was used.
- The 4,512-file PCK inventory excludes docs, editable Blender sources, tests, tools, packaging files and WAV masters. Pinned editor loading this PCK verifies the raised-camera constant, side-HUD script and all seven new MP3 streams with language-aware discovery.
- The actual PCK passes the driving-header scenario: 87 layout observations, zero failures. Source-level wide/narrow captures and full radio/theme scenarios are recorded in the [HUD](side-hud-20261222.md) and [radio](radio-additions-20261222.md) reviews.
- Export directory contains only executable, PCK, the matched optional DLSS library/notices and BUILD-INFO.json. Secret scanning of its contents passes. BUILD-INFO.json records all output sizes/checksums and source/pin identity.

`play-latest-main.sh` now resolves through `latest-verified-linux` to this build. Its previous 8e4b1a38 cache remains intact. `play-source-main.sh` continues to run the canonical current source.

Native package run [51164665545](https://github.com/yeager/harbortownrollabout/actions/runs/51164665545) was dispatched for this exact source with empty release inputs. It remains separate pending acceptance. This local build is not a public release, a hardware FPS result or Windows/macOS verification.

Private build evidence and metadata: `/home/yeager/.cache/ht-main-80f14f5f-linux/`.
