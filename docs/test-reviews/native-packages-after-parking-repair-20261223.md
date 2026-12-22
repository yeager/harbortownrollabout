# Native package check after the parking repair — 23 December 2026

The non-release [Game packages run 51180600873](https://github.com/yeager/harbortownrollabout/actions/runs/51180600873) built exact game commit `ed71c3d56839e90a41165bdebbe7bd84d509bb7c` with pinned Godot NG build 2. Export, Linux, Windows 2022, macOS Apple Silicon and macOS Intel jobs succeeded. The release job was intentionally skipped. This CI version is `0.3.8-ci.78`, not a published release.

The export job passed its gameplay scenarios, tablet layouts, all platform exports, Linux graphical menu/startup checks and Steam Deck mode. Windows installed its Inno Setup package, compared installed files with the export, launched the game, and created the requested performance log from the packaged executable. Both macOS runners mounted their DMGs, verified the app code signature and pack against the export, and reached the menu and speedometer checks. Linux packages installed and launched under Ubuntu 22.04 and Fedora 43. These checks do not measure Windows or macOS gameplay frame rates or prolonged stability.

All four platform artifact sets were downloaded to the local audit cache. SHA-256 digests of the six contained packages are:

| Package | SHA-256 |
| --- | --- |
| Windows x64 installer | `26e131eaf2caa81d2d72df4da5c49bb2d5675e4cab38a3187c703ab26541f9b0` |
| macOS arm64 DMG | `61469811c640d3ad15c3c651ad7a52f377efa003c55a98d92e5a8b692f1d6f21` |
| macOS x86_64 DMG | `a2ac662c55d6c27393fc95a512e98c7cc8a477747955b28e0aabea364d22ccac` |
| Linux portable tar.gz | `66cf407e48a9c2233bd30304694f355daba7e056d36831f5ba18ccbdec72f3cf` |
| Linux DEB | `3112f70e7aad0c0003e9183690350d16ca659f4c017509b3ae13bb3964adbe2c` |
| Linux RPM | `7a4ab87c2eed7502a3fa1d6966316f65cd6d52fc8dece4796a03ac6c88499cbe` |

The downloaded Windows file identifies as a PE installer, the two DMGs have `koly` trailers, and Linux files identify as gzip, DEB and RPM packages. The portable archive has the expected executable, PCK, DLSS runtime and its provenance/license files. The DEB contains its executable, PCK, runtime, desktop entry and icon. The portable and DEB PCKs hash to `fc0685e99c1b4fc80dc0ca98b79b04c272c30e76c6264947ddade188b1a3dc61`, matching the Windows installed-file log and both mounted macOS app logs. The RPM was installed and launched by CI; this local audit did not independently extract its payload.

This verifies the repaired source can be packaged and started on all requested desktop platforms. A versioned release still needs its own exact-tag build and artifact audit. The original dirty development tree and generated local import files were not included in the CI checkout.
