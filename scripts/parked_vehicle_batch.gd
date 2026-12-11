extends RefCounted
## Combine compatible opaque meshes on a newly built parked vehicle.

const CACHE_FORMAT := 2

static func build(car: Node3D, cache_path := "", separate_parts: Array[Node3D] = [],
		trace_startup := false) -> Vector2i:
	var started := Time.get_ticks_usec() if trace_startup else 0
	var groups := {}
	var inverse := car.global_transform.affine_inverse()
	for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
		if not part.is_visible_in_tree() or part.get_child_count() != 0 or part.layers != 1 or part.material_overlay != null:
			continue
		if separate_parts.any(func(node: Node3D) -> bool: return node == part or node.is_ancestor_of(part)):
			continue
		if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0:
			continue
		if not part.mesh is ArrayMesh or part.mesh.get_surface_count() != 1 or part.mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		var material := part.get_active_material(0) as BaseMaterial3D
		if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.next_pass or material.emission_enabled or material.uv1_triplanar or material.uv2_triplanar:
			continue
		var transform := inverse * part.global_transform
		if transform.basis.determinant() <= 0.0 or not transform.basis.is_conformal():
			continue
		if not groups.has(material):
			groups[material] = []
		groups[material].append(part)
	for material in groups.keys():
		if groups[material].size() < 2:
			groups.erase(material)
	if groups.is_empty():
		return Vector2i.ZERO

	var mesh: ArrayMesh
	if not cache_path.is_empty():
		var signature_started := Time.get_ticks_usec() if trace_startup else 0
		var signature := _geometry_signature(groups, inverse)
		var read_started := Time.get_ticks_usec() if trace_startup else 0
		if FileAccess.file_exists(cache_path):
			mesh = ResourceLoader.load(cache_path, "ArrayMesh", ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
			if mesh and (mesh.get_meta("geometry_signature", "") != signature or mesh.get_surface_count() != groups.size()):
				mesh = null
		var read_finished := Time.get_ticks_usec() if trace_startup else 0
		var cache_hit := mesh != null
		if not cache_hit:
			mesh = _merge_geometry(groups, inverse)
			mesh.set_meta("geometry_signature", signature)
			_save_cache(mesh, cache_path)
		if trace_startup:
			print("Parked batch startup | %s | cache %s | signature %.2f ms | read %.2f ms | prepare %.2f ms" % [
				cache_path.get_file(), "hit" if cache_hit else "miss", (read_started - signature_started) / 1000.0,
				(read_finished - read_started) / 1000.0, (Time.get_ticks_usec() - started) / 1000.0,
			])
	else:
		mesh = _merge_geometry(groups, inverse)

	var originals := 0
	var surface_index := 0
	for material in groups:
		mesh.surface_set_material(surface_index, material)
		surface_index += 1
		for part: MeshInstance3D in groups[material]:
			part.layers = 0
			originals += 1
	var replica := MeshInstance3D.new()
	replica.name = "Batched park geometry"
	replica.mesh = mesh
	replica.lod_bias = 0.25
	car.add_child(replica)
	return Vector2i(originals, mesh.get_surface_count())


static func _merge_geometry(groups: Dictionary, inverse: Transform3D) -> ArrayMesh:
	var merged := ImporterMesh.new()
	for material in groups:
		var builder := SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		for part: MeshInstance3D in groups[material]:
			builder.append_from(part.mesh, 0, inverse * part.global_transform)
		merged.add_surface(Mesh.PRIMITIVE_TRIANGLES, builder.commit_to_arrays(), [], {}, null)
	merged.generate_lods(60.0, 25.0, [])
	return merged.get_mesh()


static func _geometry_signature(groups: Dictionary, inverse: Transform3D) -> String:
	var mesh_digests: Dictionary[Mesh, PackedByteArray] = {}
	var checksum := HashingContext.new()
	checksum.start(HashingContext.HASH_SHA256)
	checksum.update(var_to_bytes([CACHE_FORMAT, Engine.get_version_info().string, OS.get_name(), groups.size()]))
	for material in groups:
		checksum.update(var_to_bytes(groups[material].size()))
		for part: MeshInstance3D in groups[material]:
			checksum.update(var_to_bytes(inverse * part.global_transform))
			var mesh := part.mesh
			if not mesh_digests.has(mesh):
				var mesh_checksum := HashingContext.new()
				mesh_checksum.start(HashingContext.HASH_SHA256)
				mesh_checksum.update(var_to_bytes(mesh.surface_get_arrays(0)))
				mesh_digests[mesh] = mesh_checksum.finish()
			checksum.update(mesh_digests[mesh])
	return checksum.finish().hex_encode()


static func _save_cache(mesh: ArrayMesh, path: String) -> void:
	var destination := ProjectSettings.globalize_path(path)
	var temporary := "%s.%d.tmp.res" % [destination.get_basename(), OS.get_process_id()]
	if ResourceSaver.save(mesh, temporary, ResourceSaver.FLAG_COMPRESS) == OK:
		if DirAccess.rename_absolute(temporary, destination) == OK:
			return
	DirAccess.remove_absolute(temporary)
