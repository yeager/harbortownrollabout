extends RefCounted

# Both parking and driving simplify the same geometry. Retain only index arrays,
# never the other import's materials, textures or mutable mesh resources.
const INDEX_BUDGET := 24 * 1024 * 1024
static var _levels: Dictionary[String, Dictionary] = {}
static var _bytes := 0
static var _lock := Mutex.new()


static func prepare_shell(shell: ImporterMesh) -> void:
	if not shell or not shell.get_surface_count() or shell.get_surface_lod_count(0):
		return
	if shell.get_blend_shape_count():
		shell.generate_lods(60.0, 25.0, [])
		return
	var surfaces: Array[Array] = []
	var digest := HashingContext.new()
	digest.start(HashingContext.HASH_SHA256)
	for i in shell.get_surface_count():
		var arrays := shell.get_surface_arrays(i)
		surfaces.append(arrays)
		digest.update(var_to_bytes([shell.get_surface_primitive_type(i), shell.get_surface_format(i), arrays]))
	var key := digest.finish().hex_encode()
	_lock.lock()
	var cached: Array = _levels.get(key, {}).get("levels", [])
	_lock.unlock()
	if not cached.is_empty():
		var attributes := []
		for i in surfaces.size():
			attributes.append([shell.get_surface_primitive_type(i), shell.get_surface_material(i),
					shell.get_surface_name(i), shell.get_surface_format(i)])
		shell.clear()
		for i in surfaces.size():
			var info: Array = attributes[i]
			shell.add_surface(info[0], surfaces[i], [], cached[i], info[1], info[2], info[3])
		return
	shell.generate_lods(60.0, 25.0, [])
	var levels := []
	var size := 0
	for i in surfaces.size():
		var lods := {}
		for j in shell.get_surface_lod_count(i):
			var indices := shell.get_surface_lod_indices(i, j)
			lods[shell.get_surface_lod_size(i, j)] = indices
			size += 4 * indices.size()
		levels.append(lods)
	if size > 0 and size <= INDEX_BUDGET:
		_lock.lock()
		if not _levels.has(key):
			while _bytes + size > INDEX_BUDGET:
				var first: String = _levels.keys()[0]
				_bytes -= _levels[first]["size"]
				_levels.erase(first)
			_levels[key] = {"levels": levels, "size": size}
			_bytes += size
		_lock.unlock()
