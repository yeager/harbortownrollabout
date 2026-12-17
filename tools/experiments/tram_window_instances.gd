extends RefCounted
## Inactive native instancing of fixed opaque window jambs/gaskets only.
## Never reparent geometry across an articulated car, or include doors/seats/lights.
const Static = preload("res://scripts/static_mesh_instances.gd")
const Finishes = preload("res://scripts/tram_seat_instances.gd")
const ANCHORS = ["Interior window jamb", "Window horizontal gasket", "Window vertical gasket"]
var sources: Array[MeshInstance3D] = []
var views: Array[MultiMeshInstance3D] = []
var original_visible: Dictionary = {}
var cars: Array[Node3D] = []

func prepare(car: Node3D) -> Vector2i:
	assert(not cars.has(car) and not car.has_meta(Static.PREPARED_META))
	var representatives: Array[Material] = []
	for name in ANCHORS:
		var anchor = car.get_node_or_null(name) as MeshInstance3D
		assert(anchor != null and anchor.mesh is BoxMesh and Static._eligible(anchor))
		var material = anchor.get_active_material(0)
		if not representatives.any(func(other): return Finishes.same_finish(material, other)):
			representatives.append(material)
	var selected: Array[MeshInstance3D] = []
	var overrides: Dictionary = {}
	for child in car.get_children():
		var part = child as MeshInstance3D
		if part == null or not part.mesh is BoxMesh or not Static._eligible(part): continue
		# Generated repeated nodes have auto names; match all stored finish
		# properties against the explicit fixed-window source anchors.
		for material in representatives:
			if Finishes.same_finish(part.get_active_material(0), material):
				selected.append(part)
				overrides[part] = part.material_override
				original_visible[part] = part.visible
				part.material_override = material
				break
	assert(not selected.is_empty())
	var count: Vector2i = Static.build(car, [], selected)
	for part in overrides: part.material_override = overrides[part]
	var added := 0
	for child in car.get_children():
		if not child is MultiMeshInstance3D or not child.has_meta(Static.SOURCES_META): continue
		views.append(child)
		for part in child.get_meta(Static.SOURCES_META):
			assert(selected.has(part) and part.get_parent() == car)
			sources.append(part)
			added += 1
	assert(added == count.x and count.x > count.y)
	cars.append(car)
	select(false)
	return count

func select(enabled: bool) -> void:
	for part in sources: part.visible = false if enabled else original_visible[part]
	for view in views: view.visible = enabled
