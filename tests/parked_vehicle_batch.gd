extends SceneTree
const Candidate = preload("res://scripts/parked_vehicle_batch.gd")
func _initialize() -> void:
	verify.call_deferred()
func verify() -> void:
	check_encoded_signature()
	check_transformed_cache()
	check_index_widths()
	var car := Node3D.new()
	root.add_child(car)
	var material := StandardMaterial3D.new()
	var groups := {material: []}
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.ONE, Vector3.UP])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0,1,2,0,2,3])
	var source := ArrayMesh.new()
	source.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.1: PackedInt32Array([0,1,2]), .4: PackedInt32Array([0,2,3])})
	for i in 3:
		var part := MeshInstance3D.new()
		part.mesh = source
		part.material_override = material
		car.add_child(part)
		part.position.x = i * 4
		part.scale = Vector3.ONE * [.7, 1.0, 2.0][i]
		part.lod_bias = [1.0, 2.0, .5][i]
		groups[material].append(part)
	# Include a non-indexed, non-LOD mesh in the same material group.
	var unindexed := arrays.duplicate()
	unindexed[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
	unindexed[Mesh.ARRAY_INDEX] = null
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, unindexed)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	car.add_child(part)
	groups[material].append(part)
	var merged: ArrayMesh = Candidate._merge_geometry(groups, Transform3D.IDENTITY)
	assert(merged.surface_get_array_len(0) == 15)
	assert(merged.surface_get_array_index_len(0) == 21)
	var lods: Dictionary = Candidate._native_lods(merged, 0)
	assert(lods.size() >= 3)
	for threshold in lods:
		var expected := PackedInt32Array()
		var offset := 0
		for original in groups[material]:
			var native: Dictionary = Candidate._native_lods(original.mesh, 0)
			var selected: PackedInt32Array = original.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] if original.mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] != null else PackedInt32Array([0,1,2])
			var keys: Array = native.keys()
			keys.sort()
			for error in keys:
				if float(error) * original.scale.x * original.lod_bias > float(threshold): break
				selected = native[error]
			for index in selected: expected.append(index + offset)
			offset += original.mesh.surface_get_array_len(0)
		assert(lods[threshold] == expected, "Every merged LOD must consist only of the selected original indices, with scale/bias compensation")
	var signature: String = Candidate._geometry_signature(groups, Transform3D.IDENTITY)
	groups[material][0].lod_bias = 3.0
	assert(signature != Candidate._geometry_signature(groups, Transform3D.IDENTITY))
	signature = Candidate._geometry_signature(groups, Transform3D.IDENTITY)
	source.clear_surfaces()
	source.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {.1: PackedInt32Array([0,3,2]), .4: PackedInt32Array([0,2,3])})
	assert(signature != Candidate._geometry_signature(groups, Transform3D.IDENTITY), "Changing only native LOD topology must invalidate the cache")
	car.scale = Vector3(1,2,1)
	assert(Candidate.build(car) == Vector2i.ZERO, "Nonconformal car transforms keep original geometry")
	var scene = load("res://vehicles/sandcat.glb").instantiate()
	root.add_child(scene)
	var counts: Vector2i = Candidate.build(scene)
	var batch: MeshInstance3D = scene.get_node("Batched park geometry")
	var level_count := 0
	for surface in batch.mesh.get_surface_count():
		level_count += Candidate._native_lods(batch.mesh, surface).size()
	assert(counts.x > counts.y and level_count > 0)
	print("Native combined LODs: mixed indexed/unindexed surfaces, exact topology, scale/bias compensation and bias cache invalidation passed; SandCat ", counts, " with ", level_count, " combined levels")
	car.queue_free()
	scene.queue_free()
	quit()

func check_transformed_cache() -> void:
	var car := Node3D.new()
	root.add_child(car)
	var material := StandardMaterial3D.new()
	var sources: Array[MeshInstance3D] = []
	var expected: Array[Vector3] = []
	for i in 3:
		var part := MeshInstance3D.new()
		var box := BoxMesh.new()
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, box.surface_get_arrays(0))
		part.mesh = mesh
		part.material_override = material
		car.add_child(part)
		part.position = Vector3(i*2, i*.3, i*.5)
		part.rotation.y = i*.2
		sources.append(part)
		if i < 2:
			var arrays := mesh.surface_get_arrays(0)
			for index in arrays[Mesh.ARRAY_INDEX]:
				expected.append(part.transform * arrays[Mesh.ARRAY_VERTEX][index])
	var separate: Array[Node3D] = [sources[2]]
	var count: Vector2i = Candidate.build(car, "user://parked-native-lod.res", separate)
	assert(count == Vector2i(2,1))
	assert(sources[2].layers == 1, "Working geometry remains separate")
	var batch := car.get_node("Batched park geometry") as MeshInstance3D
	assert(batch.mesh.surface_get_material(0) == material)
	var arrays := batch.mesh.surface_get_arrays(0)
	var actual: Array[Vector3] = []
	for index in arrays[Mesh.ARRAY_INDEX]:
		actual.append(arrays[Mesh.ARRAY_VERTEX][index])
	assert(actual.size() == expected.size())
	for i in expected.size():
		assert(actual[i].distance_to(expected[i]) < .00001, "Full-detail vertices must survive batching")
	var cached := load("user://parked-native-lod.res") as ArrayMesh
	assert(cached != null and cached.get_meta("geometry_signature", "") != "")
	var signature: String = cached.get_meta("geometry_signature")
	batch.free()
	for source in sources: source.layers = 1
	count = Candidate.build(car, "user://parked-native-lod.res", separate)
	assert(count == Vector2i(2,1), "Cache reuse preserves complete geometry")
	car.get_node("Batched park geometry").free()
	for source in sources: source.layers = 1
	sources[0].position.x += .25
	Candidate.build(car, "user://parked-native-lod.res", separate)
	var refreshed := ResourceLoader.load("user://parked-native-lod.res", "ArrayMesh", ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
	assert(refreshed.get_meta("geometry_signature") != signature, "Geometry changes invalidate the cache")
	print("Parked batch: transformed triangles, shared material, separate working part, cache reuse and invalidation passed")
	car.queue_free()

func check_index_widths() -> void:
	for count in [65535, 65536, 65537]:
		var vertices := PackedVector3Array()
		vertices.resize(count)
		vertices[1] = Vector3.RIGHT
		vertices[count - 1] = Vector3.UP
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0,1,count-1,count-1,1,0])
		var source := ArrayMesh.new()
		var expected := {1.0: PackedInt32Array([count-1,1,0])}
		source.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], expected)
		assert(Candidate._native_lods(source, 0) == expected, "Decode both index widths, including 65,536 vertices")
	print("Parked batch: native 16/32-bit LOD index boundaries passed")

func check_encoded_signature() -> void:
	var car := Node3D.new()
	root.add_child(car)
	var material := StandardMaterial3D.new()
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.UP])
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK,Vector3.BACK,Vector3.BACK])
	arrays[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE,Color.WHITE,Color.WHITE])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2.ZERO,Vector2.RIGHT,Vector2.UP])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0,1,2])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	car.add_child(part)
	var groups := {material:[part]}
	var original := Candidate._geometry_signature(groups,Transform3D.IDENTITY)
	for field: int in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
		var changed := arrays.duplicate(true)
		match field:
			Mesh.ARRAY_VERTEX: changed[field][0] = Vector3(.1,0,0)
			Mesh.ARRAY_NORMAL: changed[field][0] = Vector3.UP
			Mesh.ARRAY_COLOR: changed[field][0] = Color.RED
			Mesh.ARRAY_TEX_UV: changed[field][0] = Vector2(.2,.3)
		mesh.clear_surfaces()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,changed)
		assert(Candidate._geometry_signature(groups,Transform3D.IDENTITY) != original,
			"Changing only vertex/normal/color/UV data must invalidate encoded-buffer signatures")
	mesh.clear_surfaces()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	mesh.surface_set_material(0,material)
	assert(Candidate._geometry_signature(groups,Transform3D.IDENTITY) == original)
	# GLES may omit material from the encoded surface dictionary.
	assert(RenderingServer.mesh_surface_get_material(mesh.get_rid(), 0) == material.get_rid())
	var replacement := StandardMaterial3D.new()
	mesh.surface_set_material(0, replacement)
	assert(RenderingServer.mesh_surface_get_material(mesh.get_rid(), 0) == replacement.get_rid())
	assert(Candidate._geometry_signature(groups,Transform3D.IDENTITY) == original,
		"Process-local material RIDs must not invalidate geometry caches")
	print("Parked batch: encoded vertex/normal/color/UV invalidation and material-RID independence passed")
	car.queue_free()
