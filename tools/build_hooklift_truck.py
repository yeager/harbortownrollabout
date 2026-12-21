"""Build the fictional Volva Flakväx 460, with a rigged hooklift subframe."""
import json
import subprocess
import sys
import tempfile
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build_vehicles as v
from build_camping_models import unwrap_body

ROOT = Path(__file__).resolve().parents[1]
DECK = 1.11
CONTAINER_CENTRE = (0, 1.05, 1.08)
TILT_AXLE = (0, 3.78, .97)


def build():
    v.clear_scene()
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "vehicles/tipper.glb"))
    bpy.context.view_layer.update()
    donor = list(bpy.context.scene.objects)
    wheels = [obj for obj in donor if obj.type == "EMPTY" and obj.name.startswith("Wheel")]
    wheel_parts = {part for wheel in wheels for part in wheel.children_recursive}
    keep = set()

    def pivot(name, at, parent=None):
        obj = bpy.data.objects.new(name, None)
        bpy.context.collection.objects.link(obj)
        obj.parent = parent
        obj.location = at
        return obj

    root = pivot("Volva Flakvax 460", (0, 0, 0))
    paint = v.material("Deep marine blue cab enamel", (.024, .085, .228), .06, .34)
    orange = v.material("Orange lower trim", (.85, .12, .018), .15, .31)
    steel = v.material("Satin chassis steel", (.042, .057, .065), .43, .44)
    zinc = v.material("Brushed mechanism steel", (.31, .37, .39), .75, .32)
    rubber = v.material("Mudflap rubber", (.024, .028, .03), .01, .82)
    amber = v.material("Amber signal lens", (.85, .34, .018), .03, .24)
    red = v.material("Red tail lens", (.51, .018, .029), .03, .25)

    def box(name, at, size, material=steel, bevel=.021, parent=root):
        obj = v.cube(name, at, size, material, min(bevel, min(size) * .28), parent, bevel_segments=2)
        obj.matrix_parent_inverse = Matrix.Identity(4)
        return obj

    def pin(name, at, radius, length, material=zinc, parent=root):
        obj = v.cylinder(name, at, radius, length, material, vertices=20, root=parent)
        obj.matrix_parent_inverse = Matrix.Identity(4)
        return obj

    def cylinder_between(name, a, b, radius, material, parent):
        a, b = Vector(a), Vector(b)
        obj = v.cylinder(name, (a + b) * .5, radius, (b - a).length, material,
                         axis_x=False, vertices=20, root=parent)
        obj.matrix_parent_inverse = Matrix.Identity(4)
        obj.rotation_euler = (b - a).to_track_quat("Z", "Y").to_euler()
        return obj

    for obj in donor:
        if obj.type != "MESH" or obj in wheel_parts:
            continue
        limits = [obj.matrix_world @ Vector(point) for point in obj.bound_box]
        if max(point.y for point in limits) >= -1.4 or "mural" in obj.name.lower():
            continue
        if obj.name.startswith(("Leaf spring axle clamp", "Steering tie rod", "Mirror bracket", "Mirror housing")):
            continue
        if obj.name.startswith(("Grille bar", "Recessed grille")):
            continue
        world = obj.matrix_world.copy()
        obj.parent = None
        obj.matrix_world = world
        obj.location.y -= .75
        v.attach(obj, root)
        keep.add(obj)
        for slot in obj.material_slots:
            if slot.material and "Petrol blue cab enamel" in slot.material.name:
                slot.material = paint
            if slot.material and obj.name.startswith("Lower bumper") and "rubber" not in slot.material.name.lower():
                slot.material = orange

    for side in (-1, 1):
        for index, (donor_y, axle_y) in enumerate(((-2.77, -3.52), (1.74, 1.52), (1.74, 2.89))):
            template = next(wheel for wheel in wheels if wheel.matrix_world.translation.x * side > 0
                            and abs(wheel.matrix_world.translation.y - donor_y) < .02)
            centre = template.matrix_world.translation.copy()
            rolling = pivot(f"Wheel {side} {index}", (centre.x, axle_y, centre.z), root)
            for original in template.children_recursive:
                if original.type != "MESH":
                    continue
                obj = original.copy()
                bpy.context.collection.objects.link(obj)
                obj.parent = None
                obj.matrix_world = original.matrix_world.copy()
                obj.location.y += axle_y - centre.y
                bpy.context.view_layer.update()
                v.attach(obj, rolling)

    for obj in donor:
        if obj not in keep:
            bpy.data.objects.remove(obj, do_unlink=True)

    for side in (-1, 1):
        box("Pressed chassis beam", (side * .42, .20, .79), (.14, 8.20, .30))
        box("Cab tread and lower sill", (side * 1.05, -2.78, .94), (.39, 1.30, .11), orange)
        for y in (-1.49, .31):
            box("Side guard carrier", (side * .79, y, .56), (.60, .12, .115))
        box("Satin equipment locker", (side * .79, -.58, .74), (.49, 1.21, .35), zinc, .042)
        for y in (1.52, 2.89):
            box("Mudguard mounting bracket", (side * .66, y - .20, .985), (.46, .10, .22))
            box("Mudflap hanger", (side * 1.055, y + .535, .905), (.43, .079, .104), rubber)
            box("Rear mudflap", (side * 1.055, y + .575, .63), (.45, .063, .50), rubber)
        box("Underrun beam mounting leg", (side * .42, 4.08, .594), (.16, .14, .27))
        box("Work lamp bezel", (side * .855, 3.77, 1.137), (.144, .086, .10), rubber)
        box("Work lamp diffuser", (side * .855, 3.819, 1.137), (.106, .016, .068), zinc, .007)
    for y in (-2.96, -.95, .53, 2.21, 3.78):
        box("Chassis crossmember", (0, y, .787), (.92, .134, .20))
    for y in (-3.52, 1.52, 2.89):
        pin("Axle tube", (0, y, .53), .092, 1.84, steel)
    box("Rear underrun beam", (0, 4.08, .43), (2.27, .14, .15), zinc)
    # The two rails and four wings each share a surface, fixed to the chassis.
    for key, source, name, finish, count in (
        ("wings", "hooklift_mudguards.bob", "Flakvax rear mudguards", rubber, 4),
        ("rails", "hooklift_rails.bob", "Flakvax side underrun rails", zinc, 2),
    ):
        with tempfile.TemporaryDirectory() as work:
            output = Path(work) / f"{key}.glb"
            result = subprocess.check_output([
                "bob", "eval", "--json", "--scene", "--out", output, ROOT / "tools" / source
            ], text=True)
            part = json.loads(result)["parts"][key]
            assert part["watertight"] and part["volume"] > 0, name
            assert part["components"] == count and part["genus"] == 0, name
            bpy.ops.import_scene.gltf(filepath=str(output))
        obj = bpy.data.objects[key]
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root

    # Both toolbox latches share one mesh per finish.
    with tempfile.TemporaryDirectory() as work:
        latches = Path(work) / "latches.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", latches, ROOT / "tools/hooklift_latches.bob"
        ], text=True)
        parts = json.loads(result)["parts"]
        bpy.ops.import_scene.gltf(filepath=str(latches))
    for key, name, finish, count, holes in (
        ("pans", "Flakvax recessed latch pans", rubber, 2, 0),
        ("handles", "Flakvax folding handles", zinc, 2, 0),
    ):
        part = parts[key]
        assert part["watertight"] and part["volume"] > 0, name
        assert part["components"] == count and part["genus"] == holes, name
        obj = bpy.data.objects[key]
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root

    # The four swept louvres share a single finish and sit on the cooling fins.
    with tempfile.TemporaryDirectory() as work:
        grille = Path(work) / "grille.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", grille, ROOT / "tools/hooklift_grille.bob"
        ], text=True)
        parts = json.loads(result)["parts"]
        bpy.ops.import_scene.gltf(filepath=str(grille))
    for key, name, finish, count, holes in (
        ("radiator", "Flakvax cooling fins", rubber, 1, 0),
        ("surround", "Flakvax grille surround", zinc, 1, 1),
        ("louvres", "Flakvax grille louvres", steel, 4, 0),
    ):
        part = parts[key]
        assert part["watertight"] and part["volume"] > 0, name
        assert part["components"] == count and part["genus"] == holes, name
        obj = bpy.data.objects[key]
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root

    # The rear combination lamps stand on the underrun beam.
    with tempfile.TemporaryDirectory() as work:
        tail = Path(work) / "tail.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", tail, ROOT / "tools/hooklift_tail.bob"
        ], text=True)
        parts = json.loads(result)["parts"]
        bpy.ops.import_scene.gltf(filepath=str(tail))
    clear = v.material("Clear reverse lens", (.77, .84, .87), .03, .24)
    for key, name, finish in (("housings", "Rear lamp housings", rubber),
                              ("stop", "Tail lenses", red),
                              ("clear", "Reverse lenses", clear),
                              ("turn", "Indicator lenses", amber)):
        part = parts[key]
        assert part["watertight"] and part["volume"] > 0, name
        assert part["components"] == 2 and part["genus"] == 0, name
        obj = bpy.data.objects[key]
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root

    # Widen the tipper opening by 24 mm per side, keeping the outer
    # silhouette and mirror feet fixed. The inner loop ends at x=1.055,
    # the outer loop starts at 1.075. Match the seal and pane to that loop.
    for name in ("Cab windscreen surround", "Windscreen bonded seal", "Wide windscreen"):
        obj = bpy.data.objects[name]
        obj.data = obj.data.copy()
        inverse = obj.matrix_world.inverted()
        for vertex in obj.data.vertices:
            point = obj.matrix_world @ vertex.co
            if abs(point.x) < 1.065:
                point.x *= 1 + .024 / 1.055
                vertex.co = inverse @ point

    with tempfile.TemporaryDirectory() as work:
        wipers = Path(work) / "wipers.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", wipers, ROOT / "tools/hooklift_wipers.bob"
        ], text=True)
        pair = json.loads(result)["parts"]["wipers"]
        assert pair["watertight"] and pair["components"] == 2 and pair["genus"] == 0
        bpy.ops.import_scene.gltf(filepath=str(wipers))
    obj = bpy.data.objects["wipers"]
    obj.name = "Parked windscreen wipers"
    obj.data.materials.clear()
    obj.data.materials.append(rubber)
    obj.parent = root

    # Two door assemblies share one dark finish and one glass surface.
    with tempfile.TemporaryDirectory() as work:
        mirrors = Path(work) / "mirrors.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", mirrors, ROOT / "tools/hooklift_mirrors.bob"
        ], text=True)
        parts = json.loads(result)["parts"]
        for name, count in (("housings", 2), ("panes", 4)):
            part = parts[name]
            assert part["watertight"] and part["volume"] > 0, name
            assert part["components"] == count and part["genus"] == 0, name
        bpy.ops.import_scene.gltf(filepath=str(mirrors))
    glass = v.material("Silvered mirror glass", (.53, .68, .75), .62, .18)
    for key, name, finish in (("housings", "Split mirror housings", steel),
                              ("panes", "Split mirror glass", glass)):
        obj = bpy.data.objects[key]
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root

    # Keep the eight lenses in a single mesh for the game's beacon shader.
    with tempfile.TemporaryDirectory() as work:
        bar = Path(work) / "bar.glb"
        result = subprocess.check_output([
            "bob", "eval", "--json", "--scene", "--out", bar, ROOT / "tools/hooklift_lightbar.bob"
        ], text=True)
        parts = json.loads(result)["parts"]
        for name, count, holes in (("tray", 1, 2), ("cap", 1, 0), ("lenses", 8, 0)):
            part = parts[name]
            assert part["watertight"] and part["volume"] > 0, name
            assert part["components"] == count and part["genus"] == holes, name
        bpy.ops.import_scene.gltf(filepath=str(bar))
    tray, cap, lenses = (bpy.data.objects[key] for key in ("tray", "cap", "lenses"))
    bpy.ops.object.select_all(action="DESELECT")
    tray.select_set(True)
    cap.select_set(True)
    bpy.context.view_layer.objects.active = tray
    bpy.ops.object.join()
    for obj, name, finish in ((tray, "Cab roof beacon base", steel),
                              (lenses, "Amber roof lightbar", amber)):
        obj.name = name
        obj.data.materials.clear()
        obj.data.materials.append(finish)
        obj.parent = root
        obj.location = (0, -3.50, 3.315)

    tilt = pivot("Hooklift tilt axle", TILT_AXLE, root)
    pin("Tilt pivot pin", (0, 0, 0), .104, 1.36, parent=tilt)
    hose = v.material("Hydraulic hose rubber", (.018, .021, .023), .01, .88)
    hose_parts = []
    port_parts = []
    def hose_run(name, points, radius=.019):
        path = bpy.data.curves.new(name, "CURVE")
        path.dimensions = "3D"
        path.resolution_u = 1
        path.bevel_depth = radius
        path.bevel_resolution = 2
        spline = path.splines.new("POLY")
        spline.points.add(len(points) - 1)
        for point, position in zip(spline.points, points):
            point.co = (*position, 1)
        obj = bpy.data.objects.new(name, path)
        bpy.context.collection.objects.link(obj)
        obj.parent = tilt
        obj.data.materials.append(hose)
        bpy.context.view_layer.objects.active = obj
        obj.select_set(True)
        bpy.ops.object.convert(target="MESH")
        obj.select_set(False)
        hose_parts.append(obj)
    for side in (-1, 1):
        box("Roller bed guide", (side * .52, -2.767, DECK - TILT_AXLE[2] - .07), (.17, 5.84, .14), steel, parent=tilt)
        pin("Rear deck roller", (side * .52, -.11, .038), .102, .26, parent=tilt)
        box("Container lock", (side * .556, -2.04, .172), (.104, .30, .11), orange, parent=tilt)
        cylinder_between("Lift hydraulic barrel", (side * .28, -2.54, -.35),
                         (side * .28, -1.39, -.13), .086, steel, tilt)
        cylinder_between("Lift piston rod", (side * .28, -1.41, -.133),
                         (side * .28, -.66, .01), .050, zinc, tilt)
        # Flexible lines stay with the tilting subframe and clear the piston sweep.
        for offset in (-.032, .032):
            x = side * (.69 + offset)
            hose_run("Lift hydraulic hose", [
                (x, -2.61, -.14), (x, -2.52, -.23), (x, -2.30, -.27),
                (x, -2.04, -.25), (x, -1.79, -.18), (x, -1.64, -.06),
                (x, -1.56, -.01),
            ])
        port_parts.append(box("Hydraulic hose rear port", (side * .62, -2.61, -.06),
                              (.22, .11, .16), steel, .008, tilt))
        port_parts.append(box("Hydraulic hose front port", (side * .62, -1.56, .08),
                              (.22, .11, .18), steel, .008, tilt))
    for parts, name in ((hose_parts, "Four hydraulic hose runs"),
                        (port_parts, "Hydraulic hose ports")):
        bpy.ops.object.select_all(action="DESELECT")
        for obj in parts:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = parts[0]
        bpy.ops.object.join()
        parts[0].name = name
    reach = pivot("Hooklift reach arm", (0, 0, 0), tilt)
    box("Lower reach beam", (0, -1.395, .015), (.48, 2.79, .19), steel, parent=reach)
    joint = pivot("Hooklift jib joint", (0, -2.85, 0), reach)
    pin("Jib joint pin", (0, 0, .032), .105, .58, parent=joint)
    box("Telescoping guide cassette", (0, -.77, .035), (.37, 1.60, .182), steel, parent=joint)
    slide = pivot("Hooklift telescoping slide", (0, -2.10, .035), joint)
    box("Inner telescopic arm", (0, .22, .029), (.30, 2.27, .13), zinc, parent=slide)
    box("Hook mast", (0, -.97, .828), (.244, .19, 1.55), orange, .040, slide)
    box("Hook jaw back", (0, -.972, 1.595), (.270, .224, .21), orange, .041, slide)
    box("Hook jaw saddle", (0, -.838, 1.499), (.210, .30, .106), steel, .028, slide)
    box("Hook retaining lip", (0, -.748, 1.553), (.236, .086, .17), steel, .025, slide)
    pivot("Hook bar contact", (0, -.97, 1.602), slide)
    pivot("Container transport seat", CONTAINER_CENTRE, root)

    for obj in root.children_recursive:
        if obj.type != "MESH":
            continue
        obj.data = obj.data.copy()
        mesh = bmesh.new()
        mesh.from_mesh(obj.data)
        bmesh.ops.remove_doubles(mesh, verts=list(mesh.verts), dist=.00001)
        bmesh.ops.dissolve_degenerate(mesh, edges=list(mesh.edges), dist=.00001)
        bmesh.ops.recalc_face_normals(mesh, faces=list(mesh.faces))
        if mesh.calc_volume(signed=True) < 0:
            bmesh.ops.reverse_faces(mesh, faces=list(mesh.faces))
        mesh.to_mesh(obj.data)
        mesh.free()
        obj.data.update()
        textured = any(slot.material and slot.material.use_nodes
                       and any(node.type == "TEX_IMAGE" for node in slot.material.node_tree.nodes)
                       for slot in obj.material_slots)
        if not textured:
            unwrap_body(obj)

    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(ROOT / "source_blender" / "hooklift_truck.blend"))
    v.export_vehicle(root, "hooklift_truck.glb")


if __name__ == "__main__":
    build()
