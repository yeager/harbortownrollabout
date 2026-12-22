"""Final UV and mesh sanitation for solid-color passenger trim."""
import bmesh
import bpy
from vehicle_export_faces import map_solid_parts


def prepare():
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in ("MESH", "CURVE", "FONT"):
            obj.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    parts = list(bpy.context.selected_objects)
    for obj in parts:
        if obj.data.users > 1:
            assert all(abs(s-1.0)<1e-6 for s in obj.scale)
            obj.select_set(False)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    mapped = set()
    untextured = []
    for obj in parts:
        if obj.data in mapped:
            continue
        mapped.add(obj.data)
        if any(m and m.node_tree and any(node.type == "TEX_IMAGE" for node in m.node_tree.nodes)
               for m in obj.data.materials):
            continue
        untextured.append(obj)
        data = obj.data
        bm = bmesh.new()
        bm.from_mesh(data)
        if obj.name.split(".")[0] in ("Door window", "Rear quarter window"):
            bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=.000001)
            bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
            if bm.calc_volume(signed=True) < 0:
                bmesh.ops.reverse_faces(bm, faces=list(bm.faces))
        if obj.name.startswith(("Pressed steel body","Painted hatchback cabin", "Rounded body and short bonnet")):
            bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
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
    map_solid_parts(untextured)

    # The untextured Boolean body has tiny concave corners. Isolate any
    # collapsed bevel triangles instead of stretching adjacent UV islands.
    for obj in untextured:
        if not obj.name.startswith("Rounded body and short bonnet"):
            continue
        uv = obj.data.uv_layers.active.data
        for face in obj.data.polygons:
            if len(face.loop_indices) != 3:
                continue
            a, b, c = [uv[i].uv for i in face.loop_indices]
            if abs((b-a).cross(c-a)) < 1e-10:
                for index, pt in zip(face.loop_indices, ((.001,.001),(.001,.002),(.002,.001))):
                    uv[index].uv = pt
