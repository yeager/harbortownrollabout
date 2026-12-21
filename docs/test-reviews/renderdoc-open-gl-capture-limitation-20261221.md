# Portable RenderDoc capture feasibility

Official RenderDoc 1.47 Linux x86_64 binary tarball from https://renderdoc.org/stable/latest/renderdoc_latest.tar.gz was unpacked locally without sudo. SHA-256 of the downloaded archive: `200361c2761da1ca77a2acfe0c37e8db5839ba7cb9f204e8394d66dad7e6336a`. `renderdoccmd` reports build `b0e1370309f7d7bf986a73830446ca39d9b8c1fd` and OpenGL support.

A pinned Godot NG build 2 OpenGL construction-route run under `renderdoccmd capture` and a temporary local trigger library produced `api-construction_frame4.rdc` (136 MB). The CLI extracted its 960×600 thumbnail successfully. Capture instrumentation heavily distorted frame times; no benchmark timings from this run are valid.

Replay in `qrenderdoc` with its Python API did not produce action or counter data within 60, 70, or 150 seconds; `renderdoccmd replay` also produced only a startup line before a 30-second deadline. There is therefore no validated GPU pass attribution or optimization candidate. The active game and engine repositories were untouched.
