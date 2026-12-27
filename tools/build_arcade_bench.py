"""Build the Glasgarden arcade bench."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly

def finish_boards(mesh):
    # Linear oak colours, one finish per plank with darker cut ends.
    oak = mesh.materials["Oak"]
    colors = mesh.color_attributes.new(name="Timber", type="FLOAT_COLOR", domain="CORNER")
    for face in mesh.polygons:
        if mesh.materials[face.material_index] != oak:
            for index in face.loop_indices:
                colors.data[index].color = (1, 1, 1, 1)
            continue
        _, y, z = face.center
        if z > .5:
            rgb = (.45, .226, .092) if z > .68 else (.37, .168, .061)
        elif y < -.148:
            rgb = (.41, .197, .073)
        elif y < .015:
            rgb = (.47, .235, .093)
        else:
            rgb = (.39, .186, .069)
        tone = .64 if abs(face.normal.x) > .9 else 1.0
        for index in face.loop_indices:
            colors.data[index].color = (*((value * tone) ** (1.0 / 2.2) for value in rgb), 1.0)
    tree = oak.node_tree
    tint = tree.nodes.new("ShaderNodeVertexColor")
    tint.layer_name = colors.name
    shader = next(node for node in tree.nodes if node.type == "BSDF_PRINCIPLED")
    tree.links.new(tint.outputs["Color"], shader.inputs["Base Color"])



if __name__ == "__main__":
    body = import_assembly("arcade_bench.pipe", "Left", 15, {})
    body.name = "Arcade timber and steel"
    assert len(body.data.materials) == 2
    finish_boards(body.data)
    save_assembly(body, "ArcadeBench", "arcade_bench.glb")
