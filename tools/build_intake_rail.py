"""Bake the rubber, recessed stripe and zinc fixings into one game surface."""
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bob_assembly import import_assembly, save_assembly


def build():
    rail = import_assembly("intake_rail.pipe", "Bumper", 3, {})
    assert all(abs(actual - expected) < .00001
               for actual, expected in zip(rail.dimensions, (.055, 1.10, .15)))
    mesh = rail.data
    finish = mesh.materials["Rubber"]
    colors = mesh.color_attributes.new(name="Finish", type="FLOAT_COLOR", domain="CORNER")
    stripe = 0
    for face in mesh.polygons:
        if mesh.materials[face.material_index].name == "Zinc":
            color = (.41, .48, .50)
        elif face.normal.x > .999 and abs(face.center.x - .038) < .00001:
            color = (.87, .49, .043)
            stripe += 1
        else:
            color = (.026, .038, .045)
        for corner in face.loop_indices:
            colors.data[corner].color = (*color, 1)
        face.material_index = 0
    assert stripe == 2
    mesh.materials.clear()
    mesh.materials.append(finish)
    shader = finish.node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = colors.name
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])
    save_assembly(rail, "IntakeRail", "intake_rail.glb")


if __name__ == "__main__":
    build()
