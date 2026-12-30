"""Tram shelter seat. Run blender -b --factory-startup -P tools/build_tram_bench_seat.py."""
from pathlib import Path
import sys

import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_environment import OUT, SOURCE, box, clear, export, mat


def build_frame(root):
    # All heights are measured from the seat centre, 510 mm above the slab.
    coat = mat("Powder coat and zinc", (1, 1, 1), metallic=.16, rough=.56)
    shader = coat.node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = "Coating"
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])
    parts = []

    def finish(obj, color):
        obj.parent = root
        obj.data.materials.append(coat)
        layer = obj.data.color_attributes.new(name="Coating", type="FLOAT_COLOR", domain="POINT")
        for value in layer.data:
            value.color = (*color, 1)
        parts.append(obj)

    # Extrude a single side profile from the flared leg to the backrest.
    # The return is behind the boards and stops short of the glass.
    profile = [(-.11, -.49), (.11, -.49), (.068, -.43),
               (.068, -.175), (.108, -.121), (.214, -.091),
               (.248, -.061), (.248, .393), (.222, .393),
               (.222, -.041), (-.183, -.041), (-.183, -.077),
               (-.102, -.109), (-.068, -.175), (-.068, -.43)]
    n = len(profile)
    for y in (-.90, .90):
        vertices = [(x, y + offset, z) for offset in (-.043, .043) for x, z in profile]
        faces = [list(range(n)), list(reversed(range(n, 2*n)))]
        for i in range(n):
            j = (i + 1) % n
            faces.append((j, i, i+n, j+n))
        mesh = bpy.data.meshes.new("Steel pedestal")
        mesh.from_pydata(vertices, [], faces)
        leg = bpy.data.objects.new(mesh.name, mesh)
        bpy.context.collection.objects.link(leg)
        bevel = leg.modifiers.new("Rolled edges", "BEVEL")
        bevel.width = .004
        bevel.segments = 1
        bpy.context.view_layer.objects.active = leg
        bpy.ops.object.modifier_apply(modifier=bevel.name)
        finish(leg, (.23, .315, .36))
        plate = box("Base flange", (0, y, -.499), (.33, .157, .022), None, 0)
        finish(plate, (.18, .24, .27))
        for x in (-.135, .135):
            bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=.017, radius2=.014,
                                            depth=.016, location=(x, y, -.482))
            finish(bpy.context.object, (.61, .67, .69))

    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    parts[0].name = "Bench frame"
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")


def build():
    clear()
    root = bpy.data.objects.new("Tram bench", None)
    bpy.context.collection.objects.link(root)
    finish = mat("Oiled timber and fittings", (.39, .18, .07), rough=.62)
    shader = finish.node_tree
    pigment = shader.nodes.new("ShaderNodeVertexColor")
    pigment.layer_name = "Finish"
    bsdf = next(node for node in shader.nodes if node.type == "BSDF_PRINCIPLED")
    shader.links.new(pigment.outputs["Color"], bsdf.inputs["Base Color"])

    def paint(obj, rgb):
        mesh = obj.data
        colors = mesh.color_attributes.new(name="Finish", type="FLOAT_COLOR", domain="POINT")
        for vertex, color in zip(mesh.vertices, colors.data):
            # Slightly darker end grain and shaded lower edges.
            tone = .80 if abs(vertex.co.y) > 1.249 or vertex.co.z < -.03 else 1
            color.color = (*(c*tone for c in rgb), 1)

    # Keep the platform collision envelope, including the rounded bolt heads.
    for side, wood in [(-1, (.41, .187, .063)), (1, (.35, .151, .048))]:
        seat = box("Timber board", (side*.111, 0, -.002), (.208, 2.50, .081),
                   finish, .009, root)
        paint(seat, wood)
        for y in (-.90, .90):
            bpy.ops.mesh.primitive_cone_add(vertices=8, radius1=.013, radius2=.009,
                                            depth=.006, location=(side*.111, y, .0395))
            stud = bpy.context.object
            stud.name = "Seat bolt"
            stud.parent = root
            stud.data.materials.append(finish)
            paint(stud, (.42, .47, .48))
    for y in (-.90, .90):
        # The steel spacers bridge the drainage gap above the leg brackets.
        spacer = box("Spacer", (0, y, -.019), (.022, .065, .016), finish, 0, root)
        paint(spacer, (.071, .094, .104))

    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = seat
    bpy.ops.object.join()
    seat.name = "Slatted seat"
    bpy.ops.object.transform_apply(location=True, rotation=False, scale=False)
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.quads_convert_to_tris()
    bpy.ops.uv.smart_project(island_margin=.004)
    bpy.ops.object.mode_set(mode="OBJECT")
    build_frame(root)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE)/"TramBenchSeat.blend"))
    export(root, str(Path(OUT)/"tram_bench_seat.glb"))


if __name__ == "__main__":
    build()
