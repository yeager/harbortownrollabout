extends SceneTree

func _initialize() -> void:
	call_deferred("check_registry")

func check_registry() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	check_scenery(game)
	if not game._valid_fleet_home_registry():
		printerr("Fleet registry invalid after setup")
		quit(1)
		return
	assert(game._fleet_keys == game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL))
	for index in game.VEHICLE_SCENES_ALL.size():
		var entry: Dictionary = game.fleet_home_registry[index]
		for field in ["rigid_road_car", "reserved_purpose"]:
			var original_flag: bool = entry[field]
			entry[field] = not original_flag
			assert(not game._valid_fleet_home_registry(), str("Changed ", field, " accepted for ", index))
			entry[field] = original_flag
		if entry.id != index or entry.pose != game.parked_cars[index].transform:
			printerr("Fleet home pose mismatch: ", index)
			quit(1)
			return
	for fleet_id in game.BENCH_AND_CAR_DRIVERS + game.TOURING_CARS:
		var footprint: AABB = game._parked_bounds(fleet_id)
		for other_id in game.parked_cars.size():
			if other_id == fleet_id or not game.parked_cars[other_id].visible:
				continue
			var other: AABB = game._parked_bounds(other_id)
			if footprint.intersects(other):
				printerr("Everyday bay overlaps vehicle ", fleet_id, " and ", other_id)
				quit(1)
				return
			if absf(footprint.get_center().z - other.get_center().z) < 3.0:
				var gap := maxf(other.position.x - footprint.end.x, footprint.position.x - other.end.x)
				if gap >= 0.0 and gap < 1.0:
					printerr("Everyday bay leaves less than a metre beside vehicle ", fleet_id, " and ", other_id)
					quit(1)
					return
	var legacy_everyday_entries: Array = []
	for slot in game.BENCH_AND_CAR_DRIVERS.size():
		var fleet_id: int = game.BENCH_AND_CAR_DRIVERS[slot]
		var new_home: Transform3D = game.fleet_home_registry[fleet_id].pose
		var old_home := new_home
		var old_x: float = -372.0 + (slot - 5) * 6.0
		old_home.origin = Vector3(old_x, game._surface_height(old_x, -65.0), -65.0)
		legacy_everyday_entries.append({"id": fleet_id, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[fleet_id], "pose": old_home})
		if not game._restore_fleet_parked([{"id": fleet_id, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[fleet_id], "pose": old_home}]) or game.parked_cars[fleet_id].transform != new_home:
			printerr("Legacy everyday-car home did not migrate out of villa driveway: ", fleet_id)
			quit(1)
			return
	if not game._restore_fleet_parked(legacy_everyday_entries):
		printerr("Whole legacy everyday row did not migrate together")
		quit(1)
		return
	var six_metre_row := []
	for id in range(66,75):
		var old_pose: Transform3D = game.fleet_home_registry[id].pose
		old_pose.origin.x = -498.0 + 6.0 * (id - 66)
		six_metre_row.append({"id": id, "key": game._fleet_keys[id], "pose": old_pose})
	assert(game._restore_fleet_parked(six_metre_row))
	for id in range(66,75):
		assert(game.parked_cars[id].transform == game.fleet_home_registry[id].pose)
	var original: Transform3D = game.parked_cars[7].transform
	var moved := original
	moved.origin.x = -304.0
	moved.origin.z = -65.0
	moved.origin.y = game._surface_height(-304.0, -65.0)
	game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": moved}])
	if game.parked_cars[7].transform != moved:
		printerr("Valid vacant bay restore rejected")
		quit(1)
		return
	game._set_parked_pose(7, original)
	game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": game.parked_cars[8].transform}])
	if game.parked_cars[7].transform != original:
		printerr("Overlapping restore accepted")
		quit(1)
		return
	var malformed := moved
	malformed.basis = malformed.basis.scaled(Vector3(2.0, 1.0, 1.0))
	game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": malformed}])
	if game.parked_cars[7].transform != original:
		printerr("Scaled parked pose accepted")
		quit(1)
		return
	malformed = moved
	malformed.origin.y += 10.0
	game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": malformed}])
	if game.parked_cars[7].transform != original:
		printerr("Flying parked pose accepted")
		quit(1)
		return
	game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": moved}, {"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": moved}])
	if game.parked_cars[7].transform != original:
		printerr("Duplicate saved fleet ID accepted")
		quit(1)
		return
	if game._restore_fleet_parked([{"id": 7, "key": "wrong_vehicle", "pose": moved}]):
		printerr("Mismatched fleet identity accepted")
		quit(1)
		return
	malformed = moved
	malformed.basis = Basis(Vector3.RIGHT, PI)
	if game._restore_fleet_parked([{"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": malformed}]):
		printerr("Upside-down fleet pose accepted")
		quit(1)
		return
	game._start_game()
	game._set_parked_pose(7, moved)
	game._save_checkpoint()
	var checkpoint: Dictionary = game.road_checkpoint.duplicate(true)
	game.mode = "menu"
	game._resume_road_checkpoint()
	if game.parked_cars[7].transform != moved:
		printerr("Checkpoint did not restore relocated parked car")
		quit(1)
		return
	game._on_vehicle_selected(game.SPORT_SEDAN)
	game.ambulance.transform = original
	game._set_parked_pose(7, moved)
	game._save_checkpoint()
	var saved_player: Vector3 = game.ambulance.position
	game.mode = "menu"
	game._resume_road_checkpoint()
	if game.ambulance.position.distance_to(saved_player) > .05 or game.parked_cars[7].transform != moved:
		printerr("Vacated bay transaction failed: ", game.ambulance.position, " expected ", saved_player)
		quit(1)
		return
	var owner_position: Vector3 = game.shoe_owner.position
	game.shoe_owner.show()
	game.shoe_owner.position = moved.origin + Vector3.UP * .5
	var fleet_snapshot = game._fleet_parked_snapshot()
	if game._finalize_fleet_restore(fleet_snapshot) or (game.parked_cars[7].transform * game.parked_local_bounds[7]).grow(.6).has_point(game.shoe_owner.position):
		printerr("Final mission overlap did not roll fleet back")
		quit(1)
		return
	var home_box: AABB = game.parked_cars[7].transform * game.parked_local_bounds[7]
	if game._checkpoint_obstacle_overlap_depth(home_box, game._player_extent(), game.ambulance.basis) > .02:
		printerr("Vehicle rollback left player overlapping home car")
		quit(1)
		return
	game._set_parked_pose(7, moved)
	game.walker.show()
	game.ambulance.hide()
	game.walker.position = original.origin
	if game._finalize_fleet_restore(fleet_snapshot) or (game.parked_cars[7].transform * game.parked_local_bounds[7]).grow(.5).has_point(game.walker.position):
		printerr("On-foot rollback left player inside home car")
		quit(1)
		return
	game.shoe_owner.position = owner_position
	game.walker.hide()
	game.ambulance.show()
	game.ambulance.position = Vector3(-200, 0, 0)
	game._set_parked_pose(7, moved)
	game._show_crash_tow_truck()
	game.crash_tow_truck.position = moved.origin
	if game._restore_fleet_parked(fleet_snapshot):
		printerr("Fleet restore accepted crash tow overlap")
		quit(1)
		return
	game._reset_crash_tow()
	game.container_jobs.restore_checkpoint(game, "done")
	game.container_jobs.cargo.position = moved.origin
	if game._restore_fleet_parked(fleet_snapshot):
		printerr("Fleet restore accepted ground container overlap")
		quit(1)
		return
	game.container_jobs.reset()
	game.road_checkpoint = checkpoint
	game.road_checkpoint.erase("fleet_parked_v1")
	game.mode = "menu"
	game._resume_road_checkpoint()
	if game.parked_cars[7].transform != original:
		printerr("Legacy checkpoint did not leave parked car at home")
		quit(1)
		return
	game.paused = true
	game._on_vehicle_selected(7)
	game._save_checkpoint()
	var selected_checkpoint: Dictionary = game.road_checkpoint.duplicate(true)
	game._on_vehicle_selected(game.SPORT_SEDAN)
	game.pending_fleet_restore.append({"id": 7, "key": game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)[7], "pose": moved})
	(game.vehicle_selector.get_child(7) as Button).disabled = true
	game.road_checkpoint = selected_checkpoint
	game.mode = "menu"
	game._resume_road_checkpoint()
	if game.vehicle_index != 7 or not game.pending_fleet_restore.is_empty() or (game.vehicle_selector.get_child(7) as Button).disabled:
		printerr("Profile restore rejected previously pending selected vehicle")
		quit(1)
		return
	game.fleet_home_registry[1].id = 0
	if game._valid_fleet_home_registry():
		printerr("Duplicate fleet ID accepted")
		quit(1)
		return
	print("All fleet home poses matched; duplicate ID rejected")
	game._finish_quit(false)

func full_scan(game, body: AABB) -> bool:
	for trunk: Vector3 in game.trunks:
		var dx := clampf(trunk.x, body.position.x, body.end.x) - trunk.x
		var dz := clampf(trunk.z, body.position.z, body.end.z) - trunk.z
		if Vector2(dx, dz).length_squared() < trunk.y * trunk.y:
			return false
	for solid: AABB in game.building_bounds:
		if body.intersects(solid):
			return false
	for solid: AABB in game.roadside_solids:
		if body.intersects(solid):
			return false
	return true

func check_scenery(game) -> void:
	var checked := 0
	var clear := 0
	var size := Vector3(2, 2, 5)
	for group in [game.trunk_bounds, game.building_bounds, game.roadside_solids]:
		for solid: AABB in group:
			for corner in [solid.position - size, solid.end - Vector3.ONE * .01, solid.get_center()]:
				var body := AABB(corner, size)
				var expected := full_scan(game, body)
				assert(game._fleet_scenery_clear(body) == expected, str("Scenery mismatch ", body))
				checked += 1
				clear += int(expected)
	assert(clear > 0 and clear < checked)
	var bay: AABB = game.parked_cars[7].transform * game.parked_local_bounds[7]
	assert(game._fleet_scenery_clear(bay))
	for group in [game.building_bounds, game.roadside_solids]:
		group.append(bay)
		assert(not game._fleet_scenery_clear(bay))
		group.pop_back()
	game.trunks.append(Vector3(bay.get_center().x, .25, bay.get_center().z))
	assert(not game._fleet_scenery_clear(bay))
	game.trunks.resize(game.trunks.size() - 1)
	assert(game._fleet_scenery_clear(bay))
	print("Fleet scenery matches full scan at ", checked, " positions, ", clear, " clear")
