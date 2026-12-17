extends RefCounted
## Keep immutable exterior trim in one draw surface, without changing its geometry.
## Names deliberately exclude moving equipment, glazing, paint and light elements.
# Fixed fittings inside the patient compartment. Keep the enclosing panels as casters.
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
	"Spoilerns vinklade lamell", "Övre reflex", "Grillöppningens kant",
]
const FIXED_FINISHES := {
	"Övre reflex": "Ambulance reflective green",
	"Grillöppningens kant": "Grafitgrå grillinsats",
}
const BATCH_NAME := "Ambulance fixed exterior trim"

static func build(model: Node3D) -> int:
	var assembly := model.get_node_or_null("Ambulans | Pickup 9310") as Node3D
	if assembly == null or assembly.has_node(BATCH_NAME):
		return 0
	var groups := {}
	var originals: Array[MeshInstance3D] = []
	# Only direct children can belong to the fixed body. Never traverse a wheel,
	# door, steering or wiper pivot, even if a future asset reuses a trim name.
	for child in assembly.get_children():
		var part := child as MeshInstance3D
		if part == null or not part.visible or part.layers != 1 or part.get_child_count() != 0:
			continue
		var label := String(part.name).get_slice(".", 0).get_slice("_", 0)
		if label in HARDWARE and part.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		if not label in FIXED_TRIM or not part.mesh is ArrayMesh or part.mesh.get_surface_count() != 1:
			continue
		if part.mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES \
				or part.material_overlay != null or part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0 \
				or part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON:
			continue
		var finish := part.get_active_material(0) as StandardMaterial3D
		if finish == null or finish.resource_name != FIXED_FINISHES.get(label, "Graphite trim") \
				or finish.next_pass or finish.emission_enabled \
				or finish.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED \
				or finish.uv1_triplanar or finish.uv2_triplanar:
			continue
		if part.basis.determinant() <= 0.0 or not part.basis.is_conformal():
			continue
		if not groups.has(finish):
			groups[finish] = []
		groups[finish].append(part)
	var merged := ArrayMesh.new()
	for finish in groups:
		if groups[finish].size() < 2:
			continue
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		surface.set_material(finish)
		for part: MeshInstance3D in groups[finish]:
			surface.append_from(part.mesh, 0, part.transform)
			originals.append(part)
		surface.commit(merged)
	if originals.is_empty():
		return 0
	var batch := MeshInstance3D.new()
	batch.name = BATCH_NAME
	batch.mesh = merged
	assembly.add_child(batch)
	# Preserve node names and transforms for inspection and existing lookups.
	for part in originals:
		part.layers = 0
	return originals.size()
