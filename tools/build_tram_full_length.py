"""Generate the three-section, full-size tram body study in Blender."""
import math
from pathlib import Path
import sys

import bmesh
import bpy

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_vehicles import SOURCE_DIR, clear_scene, material

LENGTH = 30.8
WIDTH = 2.65
BODY_TOP = 3.22
GANGWAY_GAP = 0.30

clear_scene()
bpy.context.scene.unit_settings.system = "METRIC"
blue = material("Baltic blue enamel", (0.015, 0.24, 0.49), 0.0, 0.31)
silver = material("Pearl grey enamel", (0.63, 0.69, 0.72), 0.0, 0.37)
dark = material("Rubber skirt", (0.025, 0.032, 0.036), 0.0, 0.67)
glazing_study = material("Glazing area study", (0.025, 0.055, 0.069), 0.12, 0.25)

# Right side rises from the underfloor edge to the centre of the roof.
half_profile = [
    (0.0, 0.34), (1.13, 0.34), (1.23, 0.42), (1.31, 0.58),
    (WIDTH / 2, 0.83), (WIDTH / 2, 1.27), (1.30, 2.55),
    (1.25, 2.77), (1.13, 2.99), (0.92, 3.13), (0.63, 3.19),
    (0.0, BODY_TOP),
]
profile = half_profile + [(-x, z) for x, z in reversed(half_profile[1:-1])]


def make_section(name, centre_y, stations, cab_end=0):
    """Loft closed cross sections with continuous side and roof surfaces."""
    vertices = []
    for y, width_factor, rake in stations:
        for x, z in profile:
            vertices.append((x * width_factor, y + rake * (z - 1.15), z))

    ring_size = len(profile)
    faces = []
    finishes = []
    for section in range(len(stations) - 1):
        for index in range(ring_size):
            next_index = (index + 1) % ring_size
            a = section * ring_size + index
            b = section * ring_size + next_index
            faces.append((a, b, b + ring_size, a + ring_size))
            height = (profile[index][1] + profile[next_index][1]) / 2
            finish = 2 if height < 0.49 else 0
            if height > 2.68:
                finish = 1
            elif 1.45 < height < 2.55:
                finish = 3
            finishes.append(finish)

    for section in (0, len(stations) - 1):
        ring = section * ring_size
        for index in range(1, len(half_profile) - 1):
            right_bottom = index
            right_top = index + 1
            left_top = (-right_top) % ring_size
            left_bottom = (-right_bottom) % ring_size
            strips = [(right_bottom, right_top, left_top, left_bottom)]
            if index == 1:
                strips = [(right_bottom, right_top, 0), (0, right_top, left_top), (0, left_top, left_bottom)]
            is_cab = (section == 0 and cab_end < 0) or (section > 0 and cab_end > 0)
            height = (half_profile[index][1] + half_profile[index + 1][1]) / 2
            finish = (3 if 1.45 < height < 2.75 else 0) if is_cab else 2
            for strip in strips:
                faces.append(tuple(ring + vertex for vertex in dict.fromkeys(strip)))
                finishes.append(finish)

    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    for finish in (blue, silver, dark, glazing_study):
        mesh.materials.append(finish)
    for polygon, finish in zip(mesh.polygons, finishes):
        polygon.material_index = finish
        polygon.use_smooth = polygon.loop_total == 4

    # Recalculate the closed loft normals before assigning a non-overlapping UV atlas.
    edit = bmesh.new()
    edit.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(edit, faces=edit.faces)
    edit.to_mesh(mesh)
    edit.free()
    uv = mesh.uv_layers.new(name="Body study atlas")
    columns = math.ceil(math.sqrt(len(mesh.polygons)))
    corners = ((0.08, 0.08), (0.92, 0.08), (0.92, 0.92), (0.08, 0.92))
    for polygon in mesh.polygons:
        column, row = polygon.index % columns, polygon.index // columns
        for loop_index, (u, v) in zip(polygon.loop_indices, corners):
            uv.data[loop_index].uv = ((column + u) / columns, (row + v) / columns)

    section = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(section)
    section.location.y = centre_y


half_end_body = (LENGTH - 10.4 - 2 * GANGWAY_GAP) / 4
cab_rake = 0.20
# Reserve the external end dimension for the foremost point of the raked cap.
cab_limit = half_end_body - cab_rake * (1.15 - half_profile[0][1])
front_stations = [
    (-half_end_body, 0.94, 0.0), (-half_end_body + 0.35, 1.0, 0.0),
    (0.0, 1.0, 0.0), (cab_limit - 1.35, 1.0, 0.0),
    (cab_limit - 0.34, 0.95, -cab_rake * 0.35), (cab_limit, 0.84, -cab_rake),
]
section_center = 5.2 + GANGWAY_GAP + half_end_body
make_section("Leading cab body", section_center, front_stations, 1)
make_section("Centre body", 0.0, [
    (-5.2, 0.94, 0.0), (-4.85, 1.0, 0.0), (0.0, 1.0, 0.0),
    (4.85, 1.0, 0.0), (5.2, 0.94, 0.0),
])
make_section("Trailing cab body", -section_center, [
    (-y, width, -rake) for y, width, rake in reversed(front_stations)
], -1)

bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR) / "TramFullLength.blend"))
