"""Build the town square's two-finish training hydrant."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    body = import_assembly("square_hydrant.pipe", "Foot", 8, {})
    body.name = "Practice standpipe"
    assert len(body.data.materials) == 2
    save_assembly(body, "SquareHydrant", "square_hydrant.glb")
