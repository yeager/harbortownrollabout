extends RefCounted
## Optional native instancing for the full-length tram's immutable seat geometry.
## Original nodes/materials remain independent; zero render layers retain their children.
const SOURCES_META := &"tram_seat_sources"
const PREPARED_META := &"tram_seats_prepared"
static func build(car: Node3D) -> Vector2i:
	if not car.is_inside_tree() or car.has_meta(PREPARED_META): return Vector2i.ZERO
	var groups := {}
	for chair: MeshInstance3D in car.find_children("Moquette seat*", "MeshInstance3D", false, false):
		var candidates: Array[MeshInstance3D] = [chair]
		for part: MeshInstance3D in chair.find_children("*", "MeshInstance3D", false, false):
			if str(part.name) in ["Seat pedestal", "Seat base shell", "Seat back shell", "Upper grab loop mount", "Lower grab loop mount"]:
				candidates.append(part)
		for part in candidates:
			if not part.is_visible_in_tree() or part.layers != 1 or part.mesh == null or part.mesh.get_surface_count() != 1 or part.material_overlay != null:
				continue
			var pose := local_pose(car,part)
			if not pose.basis.is_conformal() or pose.basis.determinant() <= 0.0 or not pose.basis.get_scale().is_equal_approx(Vector3.ONE): continue
			if part.skin != null or (part.mesh is ArrayMesh and part.mesh.get_blend_shape_count() != 0): continue
			if part.transparency != 0.0 or part.custom_aabb != AABB() or part.extra_cull_margin != 0.0: continue
			if part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0 or part.visibility_parent != NodePath(""): continue
			var material := part.get_active_material(0) as BaseMaterial3D
			if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.next_pass != null or material.emission_enabled: continue
			var role := "Moquette seat" if part == chair else str(part.name)
			var key := [part.mesh, role, part.cast_shadow, part.lod_bias, part.gi_mode, part.ignore_occlusion_culling]
			if not groups.has(key): groups[key] = []
			var group: Array = groups[key]
			if not group.is_empty() and not same_finish(group[0].get_active_material(0),material): continue
			group.append(part)
	var count := Vector2i.ZERO
	for parts: Array in groups.values():
		if parts.size() < 2: continue
		var first: MeshInstance3D = parts[0]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = first.mesh
		multi.instance_count = parts.size()
		var bounds := AABB()
		for index in parts.size():
			var part: MeshInstance3D = parts[index]
			var pose := local_pose(car,part)
			multi.set_instance_transform(index,pose)
			var part_bounds: AABB = pose * part.get_aabb()
			bounds = part_bounds if index == 0 else bounds.merge(part_bounds)
		multi.custom_aabb = bounds
		var view := MultiMeshInstance3D.new()
		view.name = "Static seat instances %d" % count.y
		view.multimesh = multi
		view.material_override = first.get_active_material(0).duplicate()
		view.cast_shadow = first.cast_shadow
		view.lod_bias = first.lod_bias
		view.gi_mode = first.gi_mode
		view.ignore_occlusion_culling = first.ignore_occlusion_culling
		view.set_meta(SOURCES_META,parts.duplicate())
		car.add_child(view)
		for part: MeshInstance3D in parts: part.layers = 0
		count += Vector2i(parts.size(),1)
	if count.x > 0: car.set_meta(PREPARED_META,true)
	return count

static func same_finish(a: Material, b: Material) -> bool:
	if a == b: return true
	if a.get_class() != b.get_class(): return false
	for property in a.get_property_list():
		if (int(property.usage) & PROPERTY_USAGE_STORAGE) == 0: continue
		if str(property.name).begins_with("resource_"): continue
		if a.get(property.name) != b.get(property.name): return false
	return true

static func local_pose(car: Node3D, part: Node3D) -> Transform3D:
	var pose := part.transform
	var parent := part.get_parent() as Node3D
	while parent != car:
		assert(parent != null)
		pose = parent.transform * pose
		parent = parent.get_parent() as Node3D
	return pose
