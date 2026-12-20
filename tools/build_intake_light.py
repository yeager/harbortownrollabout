"""Build the hospital intake light with Bob and Blender."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    light = import_assembly("intake_light.pipe", "Housing", 13, {})
    assert abs(light.dimensions.x - 1.26) < .0001
    assert abs(light.dimensions.z - .091) < .0001
    save_assembly(light, "IntakeLight", "intake_light.glb")
