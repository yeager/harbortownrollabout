"""Build the fixed midsummer pole frame and finial."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    frame = import_assembly("midsummer_frame.pipe", "Mast", 5, {})
    assert abs(frame.dimensions.z - 7.928) < .0001
    assert abs(frame.dimensions.x - 4.7) < .0001
    assert len(frame.data.materials) == 2
    save_assembly(frame, "MidsummerFrame", "midsummer_frame.glb")
