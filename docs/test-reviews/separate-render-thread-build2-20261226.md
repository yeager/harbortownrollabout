# Separate rendering on the pinned build

On AMD Linux, Godot NG `26443087b` includes the earlier text-atlas fix. With OpenGL Compatibility on a private Weston compositor, the atlas test passed in safe and separate modes. The separate-thread equipment warmup passed all material checks with no remaining warmup viewport. The full graphical stress test completed 154 vehicle and locale transitions and 4,158 drawn frames without a logged runtime error.

A matched Bakery timing attempt was rejected by the existing CPU-cluster guard because a Godot worker widened its affinity outside the measured cluster. This is the previously documented affinity limitation. No timing from that attempt is accepted.

The project still defaults to safe rendering. The experimental thread remains unverified for normal gameplay over longer sessions and on Windows and macOS. No FPS improvement is claimed from these tests.
