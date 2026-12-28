extends MultiMeshInstance3D

const PALETTE := [Color("#ba4932"), Color("#efb337"), Color("#317b77")]
const IVORY := Color("#fff9df")
const FRAME := Color("#475356")

func _init() -> void:
	name = "Station grocery bays"
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The cartons sit behind glass and posters inside a closed shop.
	visibility_range_end = 24.0
	visibility_range_end_margin = 2.0
	var geometry := BoxMesh.new()
	geometry.size = Vector3.ONE
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .68
	finish.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	geometry.material = finish
	var parts := MultiMesh.new()
	parts.transform_format = MultiMesh.TRANSFORM_3D
	parts.use_colors = true
	parts.mesh = geometry
	# Each bay has a plinth, two posts and four stocked shelves.
	parts.instance_count = 2 * (3 + 4 * (2 + 7 * 2))
	var slot := 0
	for x: float in [-4.8, -2.75]:
		slot = _part(parts, slot, Vector3(x, .245, 1.66), Vector3(1.95, .25, .58), FRAME)
		for side in [-1, 1]:
			slot = _part(parts, slot, Vector3(x + side * .94, 1.37, 1.87), Vector3(.065, 2.0, .11), FRAME)
		for level in 4:
			var y := .40 + level * .51
			slot = _part(parts, slot, Vector3(x, y, 1.59), Vector3(1.95, .06, .47), IVORY)
			slot = _part(parts, slot, Vector3(x, y, 1.35), Vector3(1.94, .037, .016), FRAME)
			for j in 7:
				var kind := (level + floori(j / 3.0)) % 3
				var height := .25 + kind * .036
				var center := Vector3(x + (j - 3) * .255, y + .03 + height * .5, 1.54)
				slot = _part(parts, slot, center, Vector3(.205, height, .23), PALETTE[kind])
				slot = _part(parts, slot, center + Vector3(0, .022, -.115), Vector3(.158, .078, .004), IVORY)
	assert(slot == parts.instance_count)
	multimesh = parts

static func _part(parts: MultiMesh, slot: int, center: Vector3, size: Vector3, tint: Color) -> int:
	parts.set_instance_transform(slot, Transform3D(Basis.from_scale(size), center))
	parts.set_instance_color(slot, tint)
	return slot + 1
