# Hay windrow instancing

The round baler plot now renders its 48 hay patches in one MultiMesh. Each collected segment retains its stable save index and can be hidden independently. The nonuniform scale is baked into the mesh with corrected normals.

## Verification

The pinned Godot NG build on AMD OpenGL reported 48 reference draw calls and 1 instanced draw call in the isolated rendered scene. The 960×540 captures differed in five pixels by at most one RGB level. Removing one segment changed the expected visible patch. The round baler driving, collection, reward and restoration regression passed.

This verifies the isolated draw reduction. City frame time and Windows performance remain unmeasured.

The graphical regression is `tests/hay_windrows_render.gd`. Run it with a graphical display and isolated absolute XDG directories. It writes reference, batched and collected images to its isolated user directory.
