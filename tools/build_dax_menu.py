"""Build the three-window Dax menu cabinet from its Bob-Pipe source."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    frame = import_assembly("dax_menu.pipe", "Back", 11, {"Surround": 3, "Trim": 3, "Gasket": 3})
    frame.name = "Dax menu cabinet"
    frame.data.name = "Dax menu assembly"
    assert abs(frame.dimensions.y - 5.595) < .001
    save_assembly(frame, "DaxMenu", "dax_menu.glb")


if __name__ == "__main__":
    build()
