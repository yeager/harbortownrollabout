extends RefCounted
## Keep fixed fittings in one surface per finish, without changing its geometry.
## Names deliberately exclude moving equipment, glazing, paint and active lights.
# Fixed fittings inside the patient compartment. Keep the enclosing panels as casters.
# This drawer affects the rear camera view at daylight phase 0.18.
const EXPOSED_DRAWER := "Cabinet drawer_002"
const HARDWARE := [
	"Cabinet drawer", "Cabinet drawer seal", "Cabinet label holder", "Cabinet label insert",
	"Cabinet latch paddle", "Cot latch hook", "Cot latch jaw", "Cot lock base",
	"Cot lock release paddle", "Rail guide groove", "Recessed cabinet latch",
	"Stretcher guide rail", "Stretcher rail bolt"
]

const FIXED_TRIM := [
	"Fotstegets greppkant", "Fotstegets konsol", "Främre skyltens skruvspår",
	"Luftintagets horisontella lamell", "Luftintagets vertikala stöd",
	"Nedre luftintagets lamell", "Nedre luftintagets lodräta stöd",
	"Spoilerns vinklade lamell",
]
const FIXED_FINISHES := {
	"Dörrhandtagets stöd": "Lettering black",
	"Dörrhandtagets grepp": "Lettering black",
	"Dimljusets infattning": "Lettering black",
	"Främre blåljusinfattning": "Lettering black",
	"Grillblåljusets gummiram": "Lettering black",
	"Dörrreflex": "Ambulance reflective green",
	"Lucklåsets nyckelspår": "Lettering black",
	"Lucklåsets infattning": "Lettering black",
	"Lucklåsets låscylinder": "Vårdskåpets borstade gångjärnsstål",
	"Luckans dragspak": "Vårdskåpets borstade gångjärnsstål",
	"Luckans kantfog": "Vårdmodulens lucktätning",
	"LED-rampens kylfläns": "Graphite trim",
	"Projektorlinsens mörka infattning": "Graphite trim",
	"Skyltbelysningens hus": "Graphite trim",
	"Stötfångarreflexens ram": "Lettering black",
	"Strålkastarhus": "Lettering black",
	"Strålkastarhusets kromram": "Polished front chrome",
	"Strålkastarnas kromavdelare": "Polished front chrome",
	"Spoilerlampa kromram": "Polished front chrome",
	"Spoilerlampa gummihus": "Lettering black",
	"Reflexfält": "Ambulance reflective green",
	"Grön bakreflex": "Ambulance reflective green",
	"Gångjärnsskruv": "Graphite trim",
	"Fotstegets ändstycke": "Lettering black",
	"Baklyktans krominfattning": "Polished front chrome",
	"Övre reflex": "Ambulance reflective green",
	"Grillöppningens kant": "Grafitgrå grillinsats",
}
const BOLT_NAME := "Ambulance rolling fasteners"
const INTERIOR_NAME := "Ambulance fixed patient fittings"
const BATCH_NAME := "Ambulance fixed exterior trim"

static func is_patient_fitting(part: MeshInstance3D) -> bool:
	return part.name == INTERIOR_NAME or String(part.name).get_slice(".", 0).get_slice("_", 0) in HARDWARE

static func build(model: Node3D, retain_sources := false) -> int:
	var assembly := model.get_node_or_null("Ambulans | Pickup 9310") as Node3D
	if assembly == null or assembly.has_node(BATCH_NAME) or assembly.has_node(INTERIOR_NAME):
		return 0
	var groups := {}
	var interior := {}
	# Only direct children can belong to the fixed body. Never traverse a wheel,
	# door, steering or wiper pivot, even if a future asset reuses a trim name.
	for child in assembly.get_children():
		var part := child as MeshInstance3D
		if part == null or not part.visible or part.layers != 1 or part.get_child_count() != 0:
			continue
		var label := String(part.name).get_slice(".", 0).get_slice("_", 0)
		var enclosed := label in HARDWARE
		if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			continue
		if enclosed:
			if part.name == EXPOSED_DRAWER:
				continue
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif label not in FIXED_TRIM and not FIXED_FINISHES.has(label):
			continue
		if not part.mesh is ArrayMesh or part.mesh.get_surface_count() != 1:
			continue
		if part.mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES \
				or part.material_overlay != null or part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0:
			continue
		var finish := part.get_active_material(0) as StandardMaterial3D
		if finish == null or (not enclosed and finish.resource_name != FIXED_FINISHES.get(label, "Graphite trim")) \
				or finish.next_pass or finish.emission_enabled \
				or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or finish.uv1_triplanar or finish.uv2_triplanar:
			continue
		if part.basis.determinant() <= 0.0 or not part.basis.is_conformal():
			continue
		var target := interior if enclosed else groups
		if not target.has(finish):
			target[finish] = []
		target[finish].append(part)
	var count := _merge(assembly, groups, BATCH_NAME, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, retain_sources)
	return count + _merge(assembly, interior, INTERIOR_NAME, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, retain_sources)

static func _merge(assembly: Node3D, groups: Dictionary, label: String, shadows: GeometryInstance3D.ShadowCastingSetting, retain_sources: bool) -> int:
	var originals: Array[MeshInstance3D] = []
	var repeated := {}
	for finish in groups:
		if groups[finish].size() < 2:
			continue
		repeated[finish] = groups[finish]
		originals.append_array(groups[finish])
	if originals.is_empty():
		return 0
	# Keep the imported distance levels when joining fixed parts. Work in
	# assembly space so each rolling hub retains its own local geometry.
	var merged := preload("res://scripts/parked_vehicle_batch.gd")._merge_geometry(
		repeated, Transform3D.IDENTITY, assembly)
	var index := 0
	for finish in repeated:
		merged.surface_set_material(index, finish)
		index += 1
	var batch := MeshInstance3D.new()
	batch.name = label
	batch.cast_shadow = shadows
	batch.mesh = merged
	assembly.add_child(batch)
	# Layer masks do not stop transform notifications on a moving body.
	# Wheel pivots and the comparison profiler still inspect the source nodes.
	for part in originals:
		if retain_sources:
			part.layers = 0
		else:
			part.free()
	return originals.size()

# Run after rigging so the bolts rotate with their own hub, never the caliper.
static func group_bolts(pivot: Node3D) -> int:
	if pivot.has_node(BOLT_NAME):
		return 0
	var groups := {}
	for part: MeshInstance3D in pivot.find_children("Wheel bolt*", "MeshInstance3D", false, false):
		if not preload("res://scripts/static_mesh_instances.gd")._eligible(part):
			continue
		var finish := part.get_active_material(0) as StandardMaterial3D
		if not part.mesh is ArrayMesh or finish == null or finish.resource_name != "Graphite trim" \
				or finish.uv1_triplanar or finish.uv2_triplanar:
			continue
		if not groups.has(finish):
			groups[finish] = []
		groups[finish].append(part)
	return _merge(pivot, groups, BOLT_NAME, GeometryInstance3D.SHADOW_CASTING_SETTING_ON, true)
