# Build 2 native package gate — 2026-12-21

[GitHub Actions run 50711921083](https://github.com/yeager/harbortownrollabout/actions/runs/50711921083) completed successfully from game commit `3009ec9aeb49c45d562d1e4745a98c8fcaf27664`, which pins published Godot NG build 2. The export job passed localization, import, installer, all 132 gameplay scenarios, tablet layouts, Windows/macOS/Linux exports, and a graphical Steam Deck-mode Linux startup check. The package jobs passed on Windows 2022, macOS Apple Silicon, macOS Intel, and Ubuntu 24.04, including the workflow's native package launch checks.

The workflow produced unpublished draft [`v0.3.7-ci.49`](https://github.com/yeager/harbortownrollabout/releases/tag/v0.3.7-ci.49) with a Windows x64 EXE, macOS arm64 and x86_64 DMGs, and Linux tar.gz, DEB, and RPM. All six packages and `SHA256SUMS` were downloaded to `/home/yeager/.cache/native-package-monitor-50711921083/`; `sha256sum -c SHA256SUMS` passed for every package. The draft targets the exact tested commit. Later `main` commit `cd4aec84` contains Dax worklist status and a generated Trionn review-script UID; this run does not cover that commit.

Native startup and package checks do not establish Windows or macOS frame-rate gains, extended gameplay stability, or graphical quality. The draft remains unpublished and is not a numbered game release.
