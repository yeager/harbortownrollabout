"""Build the removable white winter hood for the Fält outlet."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


if __name__ == "__main__":
    hood = import_assembly("field_hood.pipe", "Hood", 1, {})
    assert abs(hood.dimensions.x - .47) < .0001
    assert abs(hood.dimensions.z - .181) < .0001
    # Approximate light scattered through white polycarbonate without a per-jet light.
    shader = hood.active_material.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Emission Color"].default_value = (.20, .185, .16, 1)
    shader.inputs["Emission Strength"].default_value = 1
    save_assembly(hood, "FieldHood", "field_hood.glb")
