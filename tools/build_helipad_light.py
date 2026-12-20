"""Build the hospital deck light with Bob and Blender."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

if __name__ == "__main__":
    light = import_assembly("helipad_light.pipe", "Base", 6, {})
    assert abs(light.dimensions.x - .290) < .0001
    assert abs(light.dimensions.z - .097) < .0001
    save_assembly(light, "HelipadLight", "helipad_light.glb")
