"""Preserve clean hard-surface triangulation on the glazed estate."""
import bpy
import bmesh
import passenger_trim_finish


def prepare():
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type == "MESH" and obj.name.startswith((
                "Wheel arch rolled lip", "Long estate roof and pillars", "White estate body",
                "Rear indicator lens", "Wrapped tail lamp housing", "Tail lamp position lens", "Tail lamp brake lens")):
            obj.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    for obj in list(bpy.context.selected_objects):
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.remove_doubles(bm, verts=list(bm.verts), dist=.000025)
        bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
        bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=.000015)
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        bm.to_mesh(obj.data)
        bm.free()
        obj.data.update()
    passenger_trim_finish.prepare()
