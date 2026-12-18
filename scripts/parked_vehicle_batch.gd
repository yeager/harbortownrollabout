extends RefCounted
## Combine compatible opaque meshes on a newly built parked vehicle.
## Reuse imported LOD index topology; round transitions up to retain detail.
## Fleet batching remains opt-in. Immutable exhibits use the explicit display entry point.

const CACHE_FORMAT := 5
const LOD_STEP := 1.6

static func build(car: Node3D, cache_path := "", separate_parts: Array[Node3D] = [],
		trace_startup := false, local_space := false, only_parts: Array[MeshInstance3D] = [],
		batch_label := "Batched park geometry") -> Vector2i:
	assert(not local_space or cache_path.is_empty(),"Local display geometry does not use the fleet disk-cache signature")
	if not car.global_basis.is_conformal():
		return Vector2i.ZERO
	var started := Time.get_ticks_usec() if trace_startup else 0
	assert(only_parts.is_empty() or cache_path.is_empty(),"Explicit selections do not use fleet caches")
	for selected: MeshInstance3D in only_parts:assert(car.is_ancestor_of(selected),"Selected source must belong to batch root")
	var groups := {}
	var inverse := car.global_transform.affine_inverse()
	var candidates: Array = car.find_children("*", "MeshInstance3D", true, false) if only_parts.is_empty() else only_parts
	for part: MeshInstance3D in candidates:
		if not part.is_visible_in_tree() or part.get_child_count() != 0 or part.layers != 1 or part.material_overlay != null:
			continue
		if separate_parts.any(func(node: Node3D) -> bool: return node == part or node.is_ancestor_of(part)):
			continue
		if part.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_ON or part.visibility_range_begin != 0.0 or part.visibility_range_end != 0.0:
			continue
		if not part.mesh is ArrayMesh or part.mesh.get_surface_count() != 1 or part.mesh.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
			continue
		if part.skin != null or part.mesh.get_blend_shape_count() != 0 or part.lod_bias <= 0.0:
			continue
		var material := part.get_active_material(0) as BaseMaterial3D
		if material == null or material.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED or material.next_pass or material.emission_enabled or material.uv1_triplanar or material.uv2_triplanar:
			continue
		var transform := _part_transform(part,inverse,car if local_space else null)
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
		mesh = _merge_geometry(groups, inverse,car if local_space else null)

	var originals := 0
	var surface_index := 0
	for material in groups:
		mesh.surface_set_material(surface_index, material)
		surface_index += 1
		for part: MeshInstance3D in groups[material]:
			part.layers = 0
			originals += 1
	var replica := MeshInstance3D.new()
	replica.name = batch_label
	replica.mesh = mesh
	replica.lod_bias = 1.0
	car.add_child(replica)
	return Vector2i(originals, mesh.get_surface_count())

## Explicitly immutable yard exhibits only; never used for a driven articulated rig.
## Imported native LOD indices are retained. Fleet experiment behavior is unchanged.
static func build_immutable_display(car:Node3D) -> Vector2i:
	if car.has_node('Batched park geometry'):return Vector2i.ZERO
	if car.get_script()!=null or not car.find_children('*','AnimationPlayer',true,false).is_empty() or not car.find_children('*','AnimationTree',true,false).is_empty():return Vector2i.ZERO
	return build(car,"",[],false,true)

static func _part_transform(part:Node3D,inverse:Transform3D,local_root:Node3D) -> Transform3D:
	if local_root==null:return inverse*part.global_transform
	var result:=Transform3D.IDENTITY;var cursor:Node3D=part
	while cursor!=local_root:
		result=cursor.transform*result
		cursor=cursor.get_parent() as Node3D
		assert(cursor!=null,"A display part must descend from its display root")
	return result


## Decode native imported LODs; never generate simplified replacement topology.
static func _native_lods(mesh: ArrayMesh, surface: int) -> Dictionary:
	return preload("res://scripts/native_mesh_lods.gd").decode(mesh, surface)

static func _merge_geometry(groups: Dictionary, inverse: Transform3D, local_root:Node3D=null) -> ArrayMesh:
	var merged := ArrayMesh.new()
	for material in groups:
		var builder := SurfaceTool.new()
		builder.begin(Mesh.PRIMITIVE_TRIANGLES)
		var descriptions: Array[Dictionary] = []
		var bins := {}
		var offset := 0
		for part: MeshInstance3D in groups[material]:
			var transform := _part_transform(part,inverse,local_root)
			var arrays: Array = part.mesh.surface_get_arrays(0)
			var base: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var source: ArrayMesh = part.mesh
			if base.is_empty():
				base.resize(arrays[Mesh.ARRAY_VERTEX].size())
				for i in base.size(): base[i] = i
				arrays[Mesh.ARRAY_INDEX] = base
				source = ArrayMesh.new()
				source.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			builder.append_from(source, 0, transform)
			var native := _native_lods(part.mesh, 0)
			var scaled := {}
			for error in native:
				var adjusted: float = float(error) * transform.basis.get_scale().x * part.lod_bias
				if adjusted <= 0.0: continue
				scaled[adjusted] = native[error]
				# Round transitions up, postponing simplification rather than advancing it.
				var bucket: float = pow(LOD_STEP, ceil(log(adjusted) / log(LOD_STEP)))
				bins[bucket] = true
			var thresholds: Array = scaled.keys()
			thresholds.sort()
			descriptions.append({"offset": offset, "base": base, "lods": scaled,
				"thresholds": thresholds, "next_level": 0, "shifted": PackedInt32Array()})
			offset += part.mesh.surface_get_array_len(0)
		var combined: Array = builder.commit_to_arrays()
		assert(combined[Mesh.ARRAY_VERTEX].size() == offset)
		var combined_lods := {}
		var thresholds: Array = bins.keys()
		thresholds.sort()
		var previous: PackedInt32Array = combined[Mesh.ARRAY_INDEX]
		for threshold: float in thresholds:
			var indices := PackedInt32Array()
			for description in descriptions:
				# Thresholds increase monotonically. A level change on one part
				# does not require remapping every other part's indices again.
				var levels: Array = description.thresholds
				var next: int = description.next_level
				while next < levels.size() and levels[next] <= threshold:
					next += 1
				if next != description.next_level or description.shifted.is_empty():
					var selected: PackedInt32Array = description.base if next == 0 else description.lods[levels[next - 1]]
					var offset_index: int = description.offset
					if offset_index != 0:
						for i in selected.size():
							selected[i] += offset_index
					description.shifted = selected
					description.next_level = next
				indices.append_array(description.shifted)
			if indices.size() < combined[Mesh.ARRAY_INDEX].size() and indices != previous:
				combined_lods[threshold] = indices
				previous = indices
		merged.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, combined, [], combined_lods)
	return merged


static func _geometry_signature(groups: Dictionary, inverse: Transform3D) -> String:
	var mesh_digests: Dictionary[Mesh, PackedByteArray] = {}
	var checksum := HashingContext.new()
	checksum.start(HashingContext.HASH_SHA256)
	checksum.update(var_to_bytes([CACHE_FORMAT, LOD_STEP, Engine.get_version_info().string, OS.get_name(), groups.size()]))
	for material in groups:
		checksum.update(var_to_bytes(groups[material].size()))
		for part: MeshInstance3D in groups[material]:
			checksum.update(var_to_bytes([inverse * part.global_transform, part.lod_bias]))
			var mesh := part.mesh
			if not mesh_digests.has(mesh):
				var mesh_checksum := HashingContext.new()
				mesh_checksum.start(HashingContext.HASH_SHA256)
				# Validate encoded vertices, attributes, indices and native LOD buffers
				# directly. Unpacking arrays/decoding every LOD made warm-cache startup
				# nearly as expensive as rebuilding. Material RIDs are process-local;
				# current material objects are rebound to cached surfaces in build().
				var surface := RenderingServer.mesh_get_surface(mesh.get_rid(), 0)
				surface.erase("material")
				mesh_checksum.update(var_to_bytes(surface))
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
