extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._start_game()
	var indices := [game.QUATTRO, game.RECOVERY, game.BUS, game.LADDER_TRUCK, game.PORSJE_917, 2, game.DAM_PICKUP]
	var bounds_before: Array[AABB] = []
	for index in indices:
		bounds_before.append(game._parked_bounds(index))
		var count: Vector2i = game._prepare_parked_geometry_lod(index)
		assert(count.x > count.y and count.y > 0)
		assert(game._prepare_parked_geometry_lod(index) == Vector2i.ZERO, "Registration must be idempotent")
	var lod = game.parked_geometry_lod
	assert(lod.records.size() == 7)
	for i in indices.size():
		var record: Dictionary = lod.records[i]
		var car: Node3D = record.car
		lod.update(car.global_position)
		assert(game._parked_bounds(indices[i]) == bounds_before[i], "Batching must preserve collision bounds")
		assert(not record.batch.visible and record.originals.all(func(part): return part.visible and part.layers == 1))
		lod.update(car.global_position + Vector3(0, 0, 60))
		assert(record.far and record.batch.visible)
		assert(record.originals.all(func(part): return not part.visible and part.layers == 1))
		lod.update(car.global_position + Vector3(0, 0, 47))
		assert(record.far, "The hysteresis interval must retain the far state")
		lod.update(car.global_position + Vector3(0, 0, 45))
		assert(not record.far and not record.batch.visible)
		assert(record.originals.all(func(part): return part.visible and part.layers == 1))
		lod.update(car.global_position + Vector3(0, 0, 47))
		assert(not record.far, "The hysteresis interval must retain the near state")
		# Whole-car distance culling owns layers even while the representation changes.
		game.limit_parked_vehicle_view = true
		game.camera.global_position = car.global_position + Vector3(0, 0, 100)
		lod.update(game.camera.global_position)
		game._update_parked_render_distance()
		assert(game.culled_parked_layers.has(car))
		assert(record.batch.layers == 0 and record.originals.all(func(part): return part.layers == 0))
		game.camera.global_position = car.global_position + Vector3(0, 0, 10)
		lod.update(game.camera.global_position)
		assert(record.originals.all(func(part): return part.layers == 0), "LOD switching must not bypass whole-car culling")
		game._update_parked_render_distance()
		assert(not game.culled_parked_layers.has(car))
		assert(not record.far and not record.batch.visible and record.batch.layers == 1)
		assert(record.originals.all(func(part): return part.visible and part.layers == 1))
		game.limit_parked_vehicle_view = false
		game._update_parked_render_distance()
	# Fire-engine shutter and fittings retain their live geometry in either state.
	var fire: Dictionary = lod.records[indices.find(2)]
	var limited := 0
	for part: MeshInstance3D in fire.car.find_children("*", "MeshInstance3D", true, false):
		if part.visibility_range_end != 26.:
			continue
		var size := (part.global_transform * part.get_aabb()).size
		assert(size[size.max_axis_index()] <= .025 and part.visibility_range_end_margin == 2.)
		assert(not fire.originals.has(part), "Tiny details must stay out of the distant mesh")
		if part.mesh is CylinderMesh:
			assert(part.get_parent().name.get_slice("_", 0) in ["Crew seat mounts", "Deck stanchion",
					"Ladder carrier", "Crew entry tread", "Entry kick panel", "Galvanized rear footboard"])
		else:
			assert(part.name.get_slice("_", 0) in ["Speed graduation", "Speed dial numeral", "Mud flap clamp bolt"])
		limited += 1
	assert(limited >= 96, "Missing parked fastener and dial distance limits")
	var locker = game.parked_fire_locker
	assert(not fire.originals.has(locker.panel))
	for part in locker.fittings:
		assert(not fire.originals.any(func(source): return part == source or part.is_ancestor_of(source)))
	for far in [false, true, false]:
		lod.update(fire.car.global_position + Vector3(0, 0, 60 if far else 10))
		locker.advance(2, true)
		assert(locker.panel.scale.y < .1 and locker.hose_pack.visible)
		assert(locker.work_lights.all(func(light): return light.visible))
		locker.advance(2, false)
		assert(locker.fittings.all(func(part): return part.visible and is_equal_approx(part.position.y, part.get_meta("closed_y"))))
	var ladder: Dictionary = lod.records[indices.find(game.LADDER_TRUCK)]
	var chassis: Node3D = ladder.car.get_node("ladder_truck")
	var groups := chassis.find_children("Static detail instances*", "MultiMeshInstance3D", true, false)
	var grouped := {}
	for group: MultiMeshInstance3D in groups:
		var sources: Array = group.get_meta("static_detail_sources")
		assert(group.multimesh.instance_count == sources.size())
		for i in sources.size():
			var source: MeshInstance3D = sources[i]
			assert(not grouped.has(source) and not ladder.originals.has(source))
			assert(source.mesh == group.multimesh.mesh and source.get_active_material(0) == group.material_override)
			assert(source.get_parent() == group.get_parent() and group.transform == Transform3D.IDENTITY)
			# The headless renderer does not store individual instance transforms.
			if DisplayServer.get_name() != "headless":
				assert(source.global_transform.is_equal_approx(group.global_transform * group.multimesh.get_instance_transform(i)))
			grouped[source] = true
	assert(grouped.size() == 144 and groups.size() == 13)
	for distance in [0, 60, 0]:
		lod.update(ladder.car.global_position + Vector3(0, 0, distance))
		assert(groups.all(func(group): return group.visible and group.layers == 1))
		assert(grouped.keys().all(func(source): return not source.visible))
	for wheel in ladder.car.get_meta("ladder_wheels"):
		assert(not groups.any(func(group): return wheel.is_ancestor_of(group)))
		assert(not ladder.originals.any(func(source): return wheel == source or wheel.is_ancestor_of(source)))
	for shutter in ladder.car.find_children("Ribbed*locker*shutter*", "MeshInstance3D", true, false):
		assert(not ladder.originals.has(shutter))
	# Selecting a parked car loads a separate, complete driving model.
	for index in indices:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		game._start_game()
		game.set_process(false)
		assert(not game.parked_cars[index].visible)
		assert(game.vehicle_model.find_children("Batched park geometry", "MeshInstance3D", true, false).is_empty())
		assert(game.vehicle_model.find_children("*", "GeometryInstance3D", true, false).any(func(part): return part.is_visible_in_tree() and part.layers != 0))
		if index == 2:
			for mark in game.vehicle_model.find_children("Speed graduation*", "MeshInstance3D", true, false):
				assert(mark.visibility_range_end == 0., "The driven instrument must keep its full range")
		game._process(0)
		for record in lod.records:
			assert(not record.car.is_ancestor_of(game.vehicle_model))
	print("Parked LOD: seven models passed hysteresis, layer-culling restoration, collision bounds, live fire locker, ladder exclusions and driving-model selection")
	game._finish_quit(false, 0)
