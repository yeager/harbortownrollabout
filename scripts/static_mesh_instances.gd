extends RefCounted
## Instance immutable details sharing the same native mesh and material.
## Groups stay under their original parent so parent movement/visibility is retained.
const SOURCES_META := &"static_detail_sources"
const PREPARED_META := &"static_details_prepared"

static func build(root: Node3D, allowed_finishes: Array = [], only_parts: Array[MeshInstance3D] = [], minimum_count := 2,
		verified_mesh_groups: Dictionary = {}) -> Vector2i:
	if not root.is_inside_tree() or root.has_meta(PREPARED_META):
		return Vector2i.ZERO
	var groups := {}
	for part in only_parts: assert(root.is_ancestor_of(part))
	var candidates: Array = root.find_children("*", "MeshInstance3D", true, false) if only_parts.is_empty() else only_parts
	for part: MeshInstance3D in candidates:
		if not _eligible(part):
			continue
		if not allowed_finishes.is_empty() \
				and not String(part.get_active_material(0).resource_name) in allowed_finishes:
			continue
		var parent := part.get_parent() as Node3D
		if parent == null or not parent.global_basis.is_conformal():
			continue
		var key := [parent, verified_mesh_groups.get(part.mesh, part.mesh), part.get_active_material(0), part.lod_bias,
			part.gi_mode, part.ignore_occlusion_culling]
		if not groups.has(key):
			groups[key] = []
		groups[key].append(part)
	var count := Vector2i.ZERO
	for parts: Array in groups.values():
		if parts.size() < minimum_count:
			continue
		var first: MeshInstance3D = parts[0]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = first.mesh
		multi.instance_count = parts.size()
		var bounds: AABB = first.transform * first.get_aabb()
		var detail_bias := first.lod_bias
		for i in parts.size():
			var part: MeshInstance3D = parts[i]
			multi.set_instance_transform(i, part.transform)
			bounds = bounds.merge(part.transform * part.get_aabb())
			# Group-level LOD selection must retain detail for the largest instance.
			detail_bias = maxf(detail_bias, part.lod_bias * part.basis.get_scale().x)
		multi.custom_aabb = bounds
		var view := MultiMeshInstance3D.new()
		view.name = "Static detail instances %d" % count.y
		view.multimesh = multi
		view.material_override = first.get_active_material(0)
		view.lod_bias = detail_bias
		view.gi_mode = first.gi_mode
		view.ignore_occlusion_culling = first.ignore_occlusion_culling
		view.set_meta(SOURCES_META, parts.duplicate())
		first.get_parent().add_child(view)
		for part: MeshInstance3D in parts:
			part.hide()
		count += Vector2i(parts.size(), 1)
	if count.x > 0:
		root.set_meta(PREPARED_META, true)
	return count

static func _eligible(part: MeshInstance3D) -> bool:
	if not part.is_visible_in_tree() or part.mesh == null or part.mesh.get_surface_count() != 1 \
			or part.get_child_count() != 0 or part.layers != 1 or part.material_overlay != null:
		return false
	if not (part.mesh is ArrayMesh or part.mesh is BoxMesh or part.mesh is CylinderMesh \
			or part.mesh is SphereMesh or part.mesh is TorusMesh or part.mesh is CapsuleMesh \
			or part.mesh is PlaneMesh or part.mesh is PrismMesh or part.mesh is QuadMesh):
		return false
	if part.skin != null or (part.mesh is ArrayMesh and part.mesh.get_blend_shape_count() > 0) \
			or part.transparency != 0.0 or part.custom_aabb != AABB() or part.extra_cull_margin != 0.0:
		return false
	if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
			or part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0 \
			or part.visibility_parent != NodePath(""):
		return false
	if part.basis.determinant() <= 0.0 or not part.basis.is_conformal():
		return false
	var material := part.get_active_material(0) as BaseMaterial3D
	return material != null and material.transparency == BaseMaterial3D.TRANSPARENCY_DISABLED \
		and material.next_pass == null and not material.emission_enabled
