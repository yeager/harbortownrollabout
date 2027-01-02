extends SceneTree
## Compare cached driving surfaces against a fresh simplification of every fitted body.
## Run with HARBORTOWN_VEHICLE_BODIES=res://vehicle_bodies in the editor.

const Catalog := preload("res://scripts/vehicle_body_catalog.gd")
const Levels := preload("res://scripts/shell_levels.gd")


func _initialize() -> void:
	run.call_deferred()


func run() -> void:
	assert(Catalog.directory() == Catalog.ROOT)
	var count := 0
	for path in Catalog.files():
		if path.get_extension() != "glb":
			continue
		var document := GLTFDocument.new()
		var state := GLTFState.new()
		state.set_meta(&"parking_textures", true)
		assert(document.append_from_file(path, state) == OK)
		var fresh: ImporterMesh = state.get_meshes()[0].mesh
		var copy := ImporterMesh.new()
		var first := ImporterMesh.new()
		for i in fresh.get_surface_count():
			for target: ImporterMesh in [first, copy]:
				target.add_surface(fresh.get_surface_primitive_type(i), fresh.get_surface_arrays(i), [], {},
						StandardMaterial3D.new(), fresh.get_surface_name(i), fresh.get_surface_format(i))
		fresh.generate_lods(60.0, 25.0, [])
		var material := copy.get_surface_material(0)
		var start := Time.get_ticks_usec()
		Levels.prepare_shell(first)
		var cold := Time.get_ticks_usec() - start
		var retained := Levels._bytes
		start = Time.get_ticks_usec()
		Levels.prepare_shell(copy)
		var warm := Time.get_ticks_usec() - start
		assert(copy.get_surface_material(0) == material)
		assert(copy.get_surface_count() == fresh.get_surface_count())
		for i in fresh.get_surface_count():
			assert(copy.get_surface_name(i) == fresh.get_surface_name(i))
			assert(copy.get_surface_format(i) == fresh.get_surface_format(i))
			assert(copy.get_surface_primitive_type(i) == fresh.get_surface_primitive_type(i))
			assert(copy.get_surface_arrays(i) == fresh.get_surface_arrays(i), path)
			assert(copy.get_surface_lod_count(i) == fresh.get_surface_lod_count(i), path)
			for j in fresh.get_surface_lod_count(i):
				assert(copy.get_surface_lod_size(i, j) == fresh.get_surface_lod_size(i, j), path)
				assert(copy.get_surface_lod_indices(i, j) == fresh.get_surface_lod_indices(i, j), path)
		assert(retained == Levels._bytes and retained <= Levels.INDEX_BUDGET)
		print("LEVELS ", path, " ", cold, " ", warm, " ", Levels._bytes)
		count += 1
		await process_frame
	assert(count > 0 and Levels._bytes > 0)
	print("Verified shell detail on ", count, " bodies.")
	quit()
