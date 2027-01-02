extends SceneTree
## Distant stand-ins for parked vehicles: coverage, change detection and lifetime.


func _initialize() -> void:
	run.call_deferred()


func settle(fleet: Node3D) -> void:
	var deadline := Time.get_ticks_msec() + 240000
	while not fleet.settled():
		assert(Time.get_ticks_msec() < deadline, "Stand-ins took too long")
		fleet._process(0.0)
		if fleet.job.has("task") or fleet.job.get("waiting", false):
			await process_frame


# Alternating paints share a draw, but each must keep its own palette entry.
func check_shared_paint() -> void:
	var fleet := preload("res://scripts/parked_far_models.gd").new()
	root.add_child(fleet)
	fleet.set_process(false)
	var car := Node3D.new()
	root.add_child(car)
	var paint := [StandardMaterial3D.new(), StandardMaterial3D.new()]
	paint[0].albedo_color = Color.RED
	paint[1].albedo_color = Color.BLUE
	var box := BoxMesh.new()
	for i in 12:
		var part := MeshInstance3D.new()
		part.mesh = box
		part.material_override = paint[i % 2]
		part.position.x = 2.0 * i
		car.add_child(part)
	# A unique tiny fitting still hides with the originals, but needs no mesh read.
	var stud := MeshInstance3D.new()
	stud.mesh = BoxMesh.new()
	stud.scale = Vector3.ONE * .015
	stud.material_override = paint[1]
	car.add_child(stud)
	fleet.track([[car]], {})
	for colour in [Color.RED, Color.GREEN]:
		paint[0].albedo_color = colour
		fleet.records[car].recheck = true
		fleet._choose(Vector3.UP * 500, false)
		while fleet.job.stage in ["scan", "read", "fetch"]:
			fleet._advance()
			if fleet.job.get("waiting", false):
				await process_frame
		assert(fleet.job.stage == "merge" and fleet.job.data.size() == 1)
		assert(fleet.job.parts.has(stud))
		await settle(fleet)
		var merged: Mesh = fleet.records[car].stand_in.mesh
		assert(merged.get_surface_count() == 1)
		var arrays := merged.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		assert(vertices.size() == box.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size() * 12)
		for j in vertices.size():
			var index := roundi(vertices[j].x / 2.0) % 2
			var texel := Vector2i(uv[j] * fleet.PALETTE_SIDE)
			assert(fleet.colours.get_pixelv(texel) == paint[index].albedo_color)
	fleet.free()
	car.free()


# One source reused at two offsets. The second instance reverses winding.
# Keep the same native level twice, change it, then repeat the coarser one.
func check_repeated_levels(fleet: Node3D) -> void:
	var arrays := BoxMesh.new().surface_get_arrays(0)
	var full: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var coarse := full.slice(0, 6)
	var source := {"arrays": arrays, "wide": true, "picked": {},
		"lods": [{"edge_length": .07, "index_data": coarse.to_byte_array()}]}
	var group := {"textured": false, "tangents": false, "colors": false, "items": []}
	for sign_x in [1.0, -1.0]:
		var pose := Transform3D(Basis.from_scale(Vector3(sign_x, 1, 1)), Vector3(sign_x, 0, 0))
		group.items.append({"source": source, "pose": pose, "bias": 1.0, "extent": 1.0, "uv": Vector2.ZERO})
	fleet._merge_group(group)
	assert(group.lods.keys() == [.08])
	var base: PackedInt32Array = group.arrays[Mesh.ARRAY_INDEX]
	var reduced: PackedInt32Array = group.lods[.08]
	assert(base.size() == full.size() * 2 and reduced.size() == coarse.size() * 2)
	assert(reduced.slice(0, 6) == base.slice(0, 6))
	assert(reduced.slice(6) == base.slice(full.size(), full.size() + 6))
	var offset: int = arrays[Mesh.ARRAY_VERTEX].size()
	assert(reduced[6] == reduced[0] + offset)
	assert(reduced[7] == reduced[2] + offset and reduced[8] == reduced[1] + offset)


func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	await game._start_game()
	var fleet: Node3D = game.get_node("Distant parked fleet")
	fleet.set_process(false)
	RenderingServer.render_loop_enabled = false
	# Far above the city every parked vehicle is distant.
	game.camera.global_position = Vector3(0, 500, 0)
	check_repeated_levels(fleet)
	await check_shared_paint()
	await settle(fleet)
	assert(fleet.vehicles.size() == game.parked_cars.size() + game.parked_displays.size())
	var made := 0
	var parts := 0
	var surfaces := 0
	for car: Node3D in fleet.vehicles:
		var record: Dictionary = fleet.records[car]
		assert(car.find_children("Distant vehicle*", "", true, false).is_empty())
		if not record.stand_in:
			continue
		made += 1
		parts += record.parts.size()
		surfaces += record.stand_in.mesh.get_surface_count()
		assert(record.stand_in.visibility_range_begin == fleet.FAR_DISTANCE)
	assert(made >= 70 and surfaces * 12 < parts)

	# The stand-in must cover the same space as the parts it replaces.
	for id in [game.LADDER_TRUCK, game.BUS, game.RECOVERY]:
		var record: Dictionary = fleet.records[game.parked_cars[id]]
		var low := Vector3.INF
		var high := -Vector3.INF
		for part: MeshInstance3D in record.parts:
			var pose: Transform3D = game.parked_cars[id].global_transform.affine_inverse() * part.global_transform
			for surface in part.mesh.get_surface_count():
				for point: Vector3 in pose * (part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					low = low.min(point)
					high = high.max(point)
		var built: AABB = record.stand_in.mesh.get_aabb()
		assert((built.position - low).length() < .1 and (built.end - high).length() < .1, "%s %s %s" % [low, high, built])

	# A part without tangents keeps its normals in the compressed format.
	var normal_map := StandardMaterial3D.new()
	normal_map.normal_enabled = true
	var box := BoxMesh.new()
	var bare := box.surface_get_arrays(0)
	bare[Mesh.ARRAY_TANGENT] = null
	var group := {"material": normal_map, "textured": true, "tangents": true, "colors": false, "items": [
		{"source": {"arrays": bare, "lods": [], "wide": false, "picked": {}}, "pose": Transform3D.IDENTITY, "bias": 1.0, "extent": 1.0}]}
	fleet._merge_group(group)
	var packed := ArrayMesh.new()
	packed.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, group.arrays, [], {}, Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
	var restored: Array = packed.surface_get_arrays(0)
	for i in restored[Mesh.ARRAY_VERTEX].size():
		var normal: Vector3 = restored[Mesh.ARRAY_NORMAL][i]
		assert(normal.dot(group.arrays[Mesh.ARRAY_NORMAL][i]) > .999)

	# An unchanged vehicle keeps its stand-in through a recheck.
	var car: Node3D = game.parked_cars[game.LADDER_TRUCK]
	var record: Dictionary = fleet.records[car]
	var first: MeshInstance3D = record.stand_in
	var distant_eye: Vector3 = game.camera.global_position
	game.camera.global_position = car.global_position
	fleet._follow(game.camera.global_position)
	assert(record.recheck and fleet.settled())
	game.camera.global_position = distant_eye
	assert(not fleet.settled())
	await settle(fleet)
	assert(record.stand_in == first and record.builds == 1)

	# Position, visibility and the shorter parked view distance follow the vehicle.
	var home := car.global_transform
	car.global_position += Vector3(3, 0, 0)
	fleet._process(0.0)
	assert(first.global_transform.is_equal_approx(car.global_transform))
	car.global_transform = home
	car.hide()
	fleet._process(0.0)
	assert(not first.visible)
	car.show()
	fleet.culled[car] = {}
	fleet._process(0.0)
	assert(not first.visible)
	fleet.culled.erase(car)
	fleet._process(0.0)
	assert(first.visible)

	# Hiding a part, moving a part or new paint each rebuild the stand-in.
	var part: MeshInstance3D = record.parts[0]
	for change in 3:
		var before: int = record.builds
		match change:
			0: part.hide()
			1: part.position.y += .2
			2: part.material_override = StandardMaterial3D.new()
		if change == 1:
			part.show()
		record.recheck = true
		await settle(fleet)
		assert(record.builds == before + 1 and record.stand_in, "Change %d" % change)
		assert((part in record.parts) == (change > 0))

	# A part that never stops changing ends with the original vehicle, not a stale copy.
	record.builds = fleet.MAXIMUM_BUILDS
	part.position.y += .05
	record.recheck = true
	await settle(fleet)
	assert(not record.stand_in, "A vehicle that keeps changing must return to its own parts")

	# A pool task that reads a mesh froze the game with a separate render thread on two cores:
	# the renderer waited for a free worker while the worker waited for the renderer.
	var source := FileAccess.get_file_as_string("res://scripts/parked_far_models.gd")
	assert(not source.contains("WorkerThreadPool."), "Keep the merge off the worker pool")
	# A direct read outside the render thread waits for it, which stalls or freezes the game.
	assert(source.count("_fetch(") == 2, "Read meshes only in _fetch_batch on the render thread")

	# Leaving during a build must not hang.
	fleet.records[game.parked_cars[game.BUS]].signature = 0
	fleet.records[game.parked_cars[game.BUS]].recheck = true
	while not fleet.job.has("task"):
		fleet._process(0.0)
	print("Distant stand-ins: %d vehicles, %d parts in %d surfaces. Changes, hiding and shutdown verified." % [made, parts, surfaces])
	RenderingServer.render_loop_enabled = true
	quit()
