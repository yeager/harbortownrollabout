"""Build the Glasgarden arcade bench."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    body = import_assembly("arcade_bench.pipe", "Left", 7, {})
    body.name = "Arcade timber and steel"
    assert len(body.data.materials) == 2
    save_assembly(body, "ArcadeBench", "arcade_bench.glb")
