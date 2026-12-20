"""Build the terrace canopy. Keep both anchors aligned with the door jambs."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    canopy = import_assembly("dax_entrance.pipe", "Deck", 20, {}, floor=2.453)
    canopy.name = "Dax entrance canopy"
    assert abs(canopy.dimensions.x - 4.414) < .001
    save_assembly(canopy, "DaxEntrance", "dax_entrance.glb")
