"""Build the editable Volvo patrol SUV and its game-ready batches."""
from pathlib import Path
import sys

import bpy
from mathutils import Matrix

sys.path.insert(0,str(Path(__file__).resolve().parent))
from build_vehicles import clear_scene, export_vehicle, make_police_suv, SOURCE_DIR

from vehicle_export_faces import map_solid_parts
from patrol_fitting import fit_panels

clear_scene()
vehicle=make_police_suv()
# Preserve the wheel openings and lower the shoulder and roof together.
# The editable cage keeps lights, glazing and body seams on the same profile.
profile=bpy.data.lattices.new("Patrol SUV height profile")
profile.points_w=4
profile.interpolation_type_w="KEY_LINEAR"
cage=bpy.data.objects.new(profile.name,profile)
bpy.context.collection.objects.link(cage)
low=min(point.co.z for point in profile.points)
high=max(point.co.z for point in profile.points)
cage.scale=(3.0,6.0,2.82/(high-low))
cage.location.z=-low*cage.scale.z
for point in profile.points:
    if point.co.z*cage.scale.z+cage.location.z>1.5:
        point.co_deform.z-=.24/cage.scale.z
cage.hide_render=True
cage.hide_set(True)
for obj in vehicle.children:
    if not obj.get("xc_batch","").startswith("Performance tire XC60"):
        modifier=obj.modifiers.new("Lowered body profile","LATTICE")
        modifier.object=cage
bpy.context.preferences.filepaths.save_version=0

bpy.ops.object.select_all(action="DESELECT")
for obj in vehicle.children:
    obj.select_set(True)
bpy.context.view_layer.objects.active=vehicle.children[0]
bpy.ops.object.convert(target="MESH")
bpy.data.objects.remove(cage, do_unlink=True)
bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
fit_panels(vehicle)
# The transferred decals and lens covers need UVs in their new panel positions.
reproject = ("Patrol door lettering", "Bonnet police legend", "Tailgate police lettering",
             "Tailgate fleet marking", "Unit fleet identifier", "Rear registration",
             "Front registration", "Front plate country", "Rear plate country",
             "Patrol headlamp molded cover")
map_solid_parts([o for o in vehicle.children if o.type == "MESH"
                 and (not o.data.uv_layers or o.name.startswith(reproject))])
# Joining by optical finish should retain one UV channel across all decals.
for obj in vehicle.children:
    if obj.type=="MESH" and obj.data.uv_layers:
        obj.data.uv_layers.active.name = "UVMap"
bpy.ops.wm.save_as_mainfile(filepath=str(Path(SOURCE_DIR)/"police_suv.blend"),compress=True)
groups={}
for obj in vehicle.children:
    if obj.type!="MESH":
        continue
    if obj.name.startswith(("Front wiper pivot", "Rear wiper pivot cap", "Rear wiper spindle gasket")):
        obj.data.transform(Matrix.Diagonal(obj.scale.to_4d()))
        obj.scale = (1.0, 1.0, 1.0)
    if obj.name.startswith(("Patrol door lettering", "Bonnet police legend", "Tailgate police lettering")):
        # Project the flat glyphs in their original lettering plane before export.
        uv = obj.data.uv_layers.active or obj.data.uv_layers.new(name="Lettering UV")
        vertices = obj.data.vertices
        low_x = min(vertex.co.x for vertex in vertices)
        low_y = min(vertex.co.y for vertex in vertices)
        width = max(vertex.co.x for vertex in vertices) - low_x
        height = max(vertex.co.y for vertex in vertices) - low_y
        for loop in obj.data.loops:
            point = vertices[loop.vertex_index].co
            uv.data[loop.index].uv = ((point.x - low_x) / width, (point.y - low_y) / height)
        continue
    if obj.name.startswith(("FlashBlue","FlashRed","Centre brake lamp",
                            "Rear registration plate", "Rear plate lamp diffuser",
                            "Front amber indicator", "Rear indicator lens", "Mirror indicator optic",
                            "Front wiper", "Rear wiper")):
        continue
    # The canopy uses white paint and glass; Blender preserves its material slots on join.
    key=obj.get("xc_batch",obj.data.materials[0].name)
    if obj.name.startswith(("Patrol steering hub", "Patrol lateral steering spoke",
                            "Patrol lower steering spoke", "Patrol steering control bank")):
        key = "Patrol steering controls"
    groups.setdefault(key,[]).append(obj)
for name,parts in groups.items():
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active=parts[0]
    if len(parts)>1:
        bpy.ops.object.join()
    parts[0].name=name
export_vehicle(vehicle,"police_suv.glb")
