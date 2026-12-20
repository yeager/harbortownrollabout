"""One fixed awning with a continuous backing and 16 coloured drops."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    canopy = import_assembly("toy_canopy.pipe", "Fascia", 51, {}, floor=2.414)
    canopy.name = "Striped shop awning"
    canopy.data.name = "Toy Harbour fascia and scalloped canopy"
    assert abs(canopy.dimensions.x - 8.419) < .001
    save_assembly(canopy, "ToyCanopy", "toy_canopy.glb")
