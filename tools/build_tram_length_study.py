"""Generate the A35 envelope study without replacing the live tram assets."""
import math
from pathlib import Path
import sys
import subprocess
import tempfile

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_camping_models import unwrap_body
from build_vehicles import clear_scene, cube, material

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / ".cache" / "tram-length-study"
OUT.mkdir(parents=True, exist_ok=True)
clear_scene()

blue = material("Blue skirt enamel", (.017, .24, .48), .25, .31)
pearl = material("Pearl body panels", (.63, .69, .72), .29, .33)
rubber = material("Black rubber trim", (.023, .030, .034), .08, .74)
glass = material("Side glazing", (.043, .096, .115), .28, .23)
roof_equipment = material("Satin grey roof equipment", (.34, .39, .41), .42, .38)
vent_insert = material("Dark roof grille", (.061, .080, .086), .18, .63)
# Three body sections with a separate one-metre space for each articulation.
# The plan places the outer door centres 9.60 m either side of the middle door.
SECTIONS = [(-15.4, -5.3, -9.60), (-4.3, 4.3, 0), (5.3, 15.4, 9.60)]
HALF_WIDTH = 2.65 / 2
HALF_DOOR = 1.30 / 2
ROOF_RISE = .64
WINDOW_HEAD_RISE = .35
ROOF_TOP = 2.70 + ROOF_RISE


def ventilation_profiles():
    profiles = {}
    with tempfile.TemporaryDirectory() as work:
        path = Path(work) / "vent.glb"
        subprocess.run(["bob", "eval", "--strict", "--scene",
                        str(Path(__file__).with_name("tram_roof_vent.pipe")), "--out", str(path)], check=True)
        bpy.ops.import_scene.gltf(filepath=str(path))
    for key in ("Vane", "Inlet", "Collar", "Hub", "Rib"):
        obj = bpy.data.objects[key]
        obj.data.transform(obj.matrix_world)
        obj.data.materials.clear()
        obj.data.materials.append(vent_insert if key == "Inlet" else roof_equipment)
        unwrap_body(obj)
        profiles[key] = obj.data
        bpy.data.objects.remove(obj, do_unlink=True)
    return profiles


profiles = ventilation_profiles()


def vent_part(key, x, y, height, angle=0):
    part = bpy.data.objects.new("Roof ventilation " + key, profiles[key].copy())
    bpy.context.collection.objects.link(part)
    part.location = (x, y, ROOF_TOP + height)
    part.rotation_euler.z = angle


def build_roof_equipment(section):
    """Positions follow CAF's side elevation, with estimated widths."""
    if section == 1:
        cube("Roof equipment shallow cover", (0, -1.75, ROOF_TOP + .034),
             (1.14, 1.00, .086), roof_equipment, .028)
        for y in (-2.98, -.34):
            cube("Roof intake foot", (0, y, ROOF_TOP + .021),
                 (.84, .61, .060), vent_insert, .025)
            cube("Roof intake cap", (0, y, ROOF_TOP + .081),
                 (.74, .53, .080), roof_equipment, .035)
        return
    sign = -1 if section == 0 else 1
    y = sign * 7.45
    cube("Roof ventilation mounting plinth", (0, y, ROOF_TOP + .025),
         (1.70, 2.30, .064), vent_insert, .029)
    cube("Roof ventilation housing", (0, y, ROOF_TOP + .108),
         (1.59, 2.22, .138), roof_equipment, .062)
    for x in (-.43, .43):
        cube("Roof ventilation grille bed", (x, y, ROOF_TOP + .178),
             (.48, 1.72, .024), vent_insert, .006)
        for vane in range(12):
            vent_part("Vane", x, y + (vane - 5.5) * .133, .190, math.pi if sign < 0 else 0)
    # The guards fit inside the strip between the two louvre banks.
    for offset in (-.43, .43):
        for key in ("Inlet", "Collar", "Hub"):
            vent_part(key, 0, y + offset, .177)
        for rib in range(8):
            vent_part("Rib", 0, y + offset, .177, rib * math.tau / 8)
    cube("Roof electrical service cover", (0, sign * 11.55, ROOF_TOP + .035),
         (1.52, 1.75, .088), roof_equipment, .036)


def import_model(filename, name):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(ROOT / "vehicles" / filename))
    objects = set(bpy.data.objects) - before
    model = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(model)
    for obj in objects:
        if obj.parent is None:
            obj.parent = model
    bpy.context.view_layer.update()
    return model, objects


def section_root(name, position, children):
    parent = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(parent)
    parent.location.y = position
    bpy.context.view_layer.update()
    for obj in children:
        world = obj.matrix_world.copy()
        obj.parent = parent
        obj.matrix_world = world
    return parent


cabs = []
sections = []

for direction in (-1, 1):
    cab, meshes = import_model("tram_cab.glb", "End cab")
    # The existing cab lip is the alignment point for the new bodywork.
    tip = max((obj.matrix_world @ Vector(corner)).y for obj in meshes if obj.type == "MESH"
              for corner in obj.bound_box)
    cab.rotation_euler.z = math.pi if direction < 0 else 0
    cab.location.y = direction * (15.4 - tip)
    cab.scale.x = 1.06
    bpy.context.view_layer.update()
    # Preserve the lamp belt and cab footprint while the windscreen and brow rise.
    for obj in meshes:
        if obj.type != "MESH":
            continue
        world = obj.matrix_world
        inverse = world.inverted()
        obj.data = obj.data.copy()
        for vertex in obj.data.vertices:
            point = world @ vertex.co
            point.z += ROOF_RISE * min(1.0, max(0.0, (point.z - 1.18) / 1.36))
            vertex.co = inverse @ point
        obj.data.update()
    cabs.append(cab)

for i, (start, end, doorway) in enumerate(SECTIONS):
    existing = set(bpy.data.objects)
    # The existing cab brow covers the final 0.6 m of each outer body.
    lower = start + (.60 if i == 0 else 0)
    upper = end - (.60 if i == 2 else 0)
    middle = (lower + upper) * .5
    depth = upper - lower
    cube("Section floor", (0, middle, .46), (2.53, depth - .012, .13), rubber, .035)
    cube("Rounded roof", (0, middle, ROOF_TOP - .22), (2.58, depth, .44), pearl, .19)
    build_roof_equipment(i)
    for side in (-1, 1):
        cube("Upper side fascia", (side * 1.247, middle, 2.875),
             (.134, depth - .012, .43), pearl, .035)
        for a, b in ((lower, doorway - HALF_DOOR), (doorway + HALF_DOOR, upper)):
            y = (a + b) * .5
            width = b - a
            cube("Skirt rail", (side * 1.225, y, .49), (.16, width, .28), blue, .061)
            cube("Painted waist panel", (side * 1.252, y, .824), (.136, width, .42), pearl, .052)
            bays = max(1, round(width / 1.48))
            for bay in range(bays):
                span = width / bays
                y = a + (bay + .5) * span
                cube("Bonded window surround", (side * 1.276, y, 1.68 + WINDOW_HEAD_RISE * .5),
                     (.056, span, 1.31 + WINDOW_HEAD_RISE), rubber, .022)
                cube("Side glass", (side * 1.304, y, 1.68 + WINDOW_HEAD_RISE * .5),
                     (.027, span - .082, 1.13 + WINDOW_HEAD_RISE), glass, .011)
        for half in (-1, 1):
            y = doorway + half * HALF_DOOR * .5
            cube("Sliding door leaf", (side * (HALF_WIDTH - .060), y, 1.401 + WINDOW_HEAD_RISE * .5),
                 (.096, HALF_DOOR - .012, 2.03 + WINDOW_HEAD_RISE), blue, .039)
            cube("Door window", (side * (HALF_WIDTH - .0105), y, 1.705 + WINDOW_HEAD_RISE * .5),
                 (.021, HALF_DOOR - .13, 1.09 + WINDOW_HEAD_RISE), glass, .009)
    for y in (lower, upper):
        if abs(y) > 14:
            # Keep the end header behind the display and above the glazed area.
            cube("Cab display backing", (0, math.copysign(14.55, y), 2.87),
                 (2.43, .11, .38), rubber, .032)
            continue
        # Extend the header into the roof bevel while keeping its lower edge fixed.
        header_height = .23 + ROOF_RISE
        cube("Vestibule header", (0, y, 2.19 + header_height * .5), (2.45, .11, header_height), rubber, .032)
    children = list(set(bpy.data.objects) - existing)
    if i != 1:
        children.append(cabs[0 if i == 0 else 1])
    sections.append(section_root(f"StudyCar{i}", (start + end) * .5, children))

for i, center in enumerate((-4.8, 4.8)):
    existing = set(bpy.data.objects)
    for fold in range(7):
        y = center + .14 * (fold - 3)
        for side in (-1, 1):
            cube("Articulation side pleat", (side * 1.115, y, 1.38 + ROOF_RISE * .5),
                 (.12, .138, 1.88 + ROOF_RISE), rubber, .035)
        cube("Articulation roof pleat", (0, y, 2.32 + ROOF_RISE), (2.29, .138, .22), rubber, .038)
    cube("Gangway floor", (0, center, .49), (1.7, 1.04, .11), rubber, .041)
    section_root(f"StudyJoint{i}", center, set(bpy.data.objects) - existing)

# A35 bogie centre spacing is 9.60 / 5.00 / 9.60 m.
for i, center in enumerate((-12.1, -2.5, 2.5, 12.1)):
    bogie, _ = import_model(OUT / "tram_full_length_bogie.glb", f"StudyBogie{i}")
    bogie.location.y = center

bpy.context.view_layer.update()
corners = [obj.matrix_world @ Vector(corner) for obj in bpy.context.scene.objects
           if obj.type == "MESH" for corner in obj.bound_box]
length = max(point.y for point in corners) - min(point.y for point in corners)
width = max(point.x for point in corners) - min(point.x for point in corners)
assert math.isclose(length, 30.8, abs_tol=.001), length
assert math.isclose(width, 2.65, abs_tol=.001), width
print(f"A35 envelope: {length:.3f} m long, {width:.3f} m wide")
bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(OUT / "TramLengthStudy.blend"))

# Keep individual parts in the editable file. Batch the fixed pieces of each
# car in the GLB by finish, so articulation never moves a neighbouring roof.
for section in sections:
    for finish in (roof_equipment, vent_insert):
        matching = [part for part in section.children
                    if part.type == "MESH" and part.name.startswith("Roof ")
                    and part.data.materials[0] == finish]
        if not matching:
            continue
        matching.sort(key=lambda part: part.name)
        bpy.ops.object.select_all(action="DESELECT")
        for part in matching:
            part.select_set(True)
        batch = matching[0]
        bpy.context.view_layer.objects.active = batch
        bpy.ops.object.join()
        unwrap_body(batch)
        batch.name = "Roof equipment" if finish == roof_equipment else "Roof grilles and mounts"

bpy.ops.export_scene.gltf(filepath=str(OUT / "tram_length_study.glb"), export_format="GLB",
                         export_apply=True, export_yup=True)
