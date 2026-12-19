"""Convert the Bob 0.1.5 intercom assembly into a single UV-mapped game mesh."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    post = import_assembly("dax_intercom.pipe", "Post", 13, {"Grille": 6}, floor=.007)
    post.name = "Dax order post"
    post.data.name = "Dax intercom assembly"
    assert abs(post.dimensions.z - 1.833) < .001
    save_assembly(post, "DaxIntercom", "dax_intercom.glb")


if __name__ == "__main__":
    build()
