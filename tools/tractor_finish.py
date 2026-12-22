"""Preserve the field-dust grain and repair hard-surface joins before batching."""
import bmesh
import bpy
import math
from vehicle_export_faces import map_solid_parts


def prepare(root):
    bpy.ops.object.select_all(action="DESELECT")
    for obj in root.children:
        if obj.type in ("MESH","CURVE","FONT"):
            obj.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    parts = list(bpy.context.selected_objects)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    unmapped = []
    for obj in parts:
        data = obj.data
        bm = bmesh.new()
        bm.from_mesh(data)
        bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=.000001)
        for f in list(bm.faces):
            if f.calc_area() < 1e-10:
                bm.faces.remove(f)
        bm.to_mesh(data)
        bm.free()
        data.update()
        for layer in list(data.uv_layers):
            if layer != data.uv_layers.active:
                data.uv_layers.remove(layer)
        uv = data.uv_layers.active or data.uv_layers.new()
        uv.name = "UVMap"
        if obj.name.startswith("All terrain tire"):
            # Map the final bevels too. The packed tyre images tile every half metre.
            for face in data.polygons:
                axis = max(range(3), key=lambda i: abs(face.normal[i]))
                for loop in face.loop_indices:
                    p = data.vertices[data.loops[loop].vertex_index].co
                    uv.data[loop].uv = p[(axis+1)%3]*2, p[(axis+2)%3]*2
        else:
            unmapped.append(obj)
    map_solid_parts(unmapped)
