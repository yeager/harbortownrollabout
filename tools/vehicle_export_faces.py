"""Preserve checked hard-surface triangulation and usable UVs at GLB export."""
import math

import bmesh
import bpy


def triangulate_panel(obj):
    # glTF's default ear clipping can span concave cutouts and collinear corners.
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def map_solid_parts(parts):
    """Make projection islands for parts with solid, untextured finishes."""
    bpy.ops.object.select_all(action="DESELECT")
    for obj in parts:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(65), island_margin=.0005)
    bpy.ops.object.mode_set(mode="OBJECT")


def finish_ferry_rails():
    rails = [obj for obj in bpy.context.scene.objects if obj.type == "CURVE" and
             obj.name.startswith(("Fender line and eye splice", "Moulded fender eye",
                                  "Rounded landing handrail return"))]
    if rails:
        bpy.ops.object.select_all(action="DESELECT")
        for obj in rails:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = rails[0]
        bpy.ops.object.convert(target="MESH")
        map_solid_parts(list(bpy.context.selected_objects))
