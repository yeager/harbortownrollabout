"""Final pumper pass after refine_fire_lower_body, before runtime export."""
from pathlib import Path
import sys
import bpy
import bmesh
from mathutils import Vector

BASE = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(BASE / "tools"))
from vehicle_export_faces import map_solid_parts


def prepare():
    # Keep the existing floor, shutter, wheel and lamp nodes addressable.
    for obj in list(bpy.context.scene.objects):
        if obj.name.startswith("Raised Skania grille lettering"):
            bpy.data.objects.remove(obj, do_unlink=True)
    bpy.ops.object.select_all(action="DESELECT")
    for obj in bpy.context.scene.objects:
        if obj.type in ("MESH", "CURVE", "FONT"):
            obj.select_set(True)
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.object.convert(target="MESH")
    parts = list(bpy.context.selected_objects)
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    for obj in parts:
        name = obj.name.split(".")[0]
        frame = obj.matrix_world
        inverse = frame.inverted()
        data = obj.data
        side = 1 if (frame @ data.vertices[0].co).x > 0 else -1
        for vertex in data.vertices:
            p = frame @ vertex.co
            if name == "Brake disc":
                p.x += side*.020
            elif name == "Shutter lift handle":
                if abs(p.x) > 1.1:
                    p.y += .0031
                else:
                    p.x += .0031
            elif name == "Crew door reflective check":
                p.x -= side*.005
            elif name == "Rear combination lamp seal":
                if p.y > 3.481:
                    p.y += .0118
            elif name == "Number plate plinth":
                p.y -= .002
            elif name == "Rear pump compartment":
                p.y -= .003
            elif name == "Cab unit number":
                p.x += side*.0011
            elif name == "Ladder chassis":
                p.x *= .997
            elif name == "Upper corner running lamp":
                p.x = side*.9 + (p.x-side*.9)*.98
            elif name == "Sculpted cab corner apron":
                p.z += .003
                p.y -= .0045
            vertex.co = inverse @ p
        bm = bmesh.new()
        bm.from_mesh(data)
        if name == "Ladder chassis":
            # Make a recessed bed for the cab floor. Keep the existing frame-top
            # datum for the rubber liner, seat bases and crew mount functions.
            deck = max((f for f in bm.faces if f.normal.z > .95), key=lambda f: f.calc_area())
            assert len(deck.verts) == 4 and deck.calc_area() > 10
            old = list(deck.verts)
            bed = []
            for v in old:
                p = frame @ v.co
                p.x = .92 if p.x > 0 else -.92
                p.y = -1.02 if p.y > 0 else -3.03
                p.z = 1.48
                bed.append(bm.verts.new(inverse @ p))
            bm.faces.remove(deck)
            bm.faces.new(bed)
            for i in range(4):
                bm.faces.new([old[i-1], old[i], bed[i], bed[i-1]])
        if name in ("Fire crew cab", "Sculpted cab corner apron", "Wraparound crew cab bumper",
                    "Ladder chassis", "Crew cab floor"):
            bmesh.ops.triangulate(bm, faces=list(bm.faces), quad_method="BEAUTY", ngon_method="BEAUTY")
        bmesh.ops.dissolve_degenerate(bm, edges=list(bm.edges), dist=.000001)
        for f in list(bm.faces):
            if f.calc_area() < 1e-10:
                bm.faces.remove(f)
        if name in ("Sculpted cab corner apron","Wraparound crew cab bumper"):
            for e in list(bm.edges):
                if len(e.link_faces) == 4:
                    pair = sorted(e.link_faces, key=lambda face: face.calc_area())[:2]
                    if pair[1].calc_area() < 2e-6 and pair[0].normal.dot(pair[1].normal) < -.999:
                        for f in pair:
                            bm.faces.remove(f)
            for e in list(bm.edges):
                if not e.link_faces:
                    bm.edges.remove(e)
            for v in list(bm.verts):
                if not v.link_edges:
                    bm.verts.remove(v)
            bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(data)
        bm.free()
        data.update()
        for layer in list(data.uv_layers):
            if layer != data.uv_layers.active:
                data.uv_layers.remove(layer)
        uv = data.uv_layers.active or data.uv_layers.new()
        uv.name = "UVMap"
    map_solid_parts(parts)


def main():
    source = BASE / "source_blender" / "brandbil.blend"
    bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False)
    prepare()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(source))
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=str(BASE / "vehicles" / "brandbil.glb"),
                              export_format="GLB", use_selection=True, export_apply=True,
                              export_yup=True, export_texcoords=True, export_normals=True,
                              export_materials="EXPORT")


if __name__ == "__main__":
    main()
