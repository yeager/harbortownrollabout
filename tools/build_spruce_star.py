"""Build the square spruce topper and its hollow mounting sleeve."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    star = import_assembly("spruce_star.pipe", "Star", 2, {"Socket": 1})
    assert abs(star.dimensions.z - 1.08) < .0001
    assert len(star.data.materials) == 1
    save_assembly(star, "SpruceStar", "spruce_star.glb")
