extends SceneTree

func _initialize() -> void:
	call_deferred("check_registry")

func check_registry() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if not game._valid_fleet_home_registry():
		printerr("Fleet registry invalid after setup")
		quit(1)
		return
	for index in game.VEHICLE_SCENES_ALL.size():
		var entry: Dictionary = game.fleet_home_registry[index]
		if entry.id != index or entry.pose != game.parked_cars[index].transform:
			printerr("Fleet home pose mismatch: ", index)
			quit(1)
			return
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
	game.shoe_owner.show()
	game.shoe_owner.position = original.origin + Vector3.UP * .5
	game.container_jobs.restore_checkpoint(game, "done")
	game.container_jobs.cargo.position = moved.origin
	var fleet_snapshot = game._fleet_parked_snapshot()
	game._finalize_fleet_restore(fleet_snapshot)
	var restored_box: AABB = game.parked_cars[7].transform * game.parked_local_bounds[7]
	if restored_box.grow(.6).has_point(game.shoe_owner.position):
		printerr("ROLLBACK_HOME_NPC_OVERLAP reproduced")
		game._finish_quit(false, 1)
		return
	if game.parked_cars[7].position.x != -268.0 or not game.parked_cars[7].visible:
		printerr("Expected second spare bay: ", game.parked_cars[7].position)
		game._finish_quit(false, 1)
		return
	var npc_position: Vector3 = game.shoe_owner.position
	var blocked := AABB(Vector3(-270.0, -1.0, -69.0), Vector3(4.0, 4.0, 8.0))
	game.roadside_solids.append(blocked)
	game._finalize_fleet_restore(fleet_snapshot)
	if game.parked_cars[7].visible or game.pending_fleet_restore.size() != 1:
		printerr("Blocked fleet did not defer spawn")
		game._finish_quit(false, 1)
		return
	var pending_snapshot: Array[Dictionary] = game._fleet_parked_snapshot()
	if pending_snapshot.size() != 1 or pending_snapshot[0].id != 7:
		printerr("Pending fleet was lost from checkpoint snapshot")
		game._finish_quit(false, 1)
		return
	game._retry_pending_fleet_restore(2.0)
	if game.parked_cars[7].visible or game.shoe_owner.position != npc_position:
		printerr("Pending retry spawned into blocker or moved NPC")
		game._finish_quit(false, 1)
		return
	var selected_before: int = game.vehicle_index
	var player_before: Transform3D = game.ambulance.transform
	game.paused = true
	game._on_vehicle_selected(7)
	if game.vehicle_index != selected_before or game.ambulance.transform != player_before or not (game.vehicle_selector.get_child(7) as Button).disabled:
		printerr("Paused pending selection changed ownership")
		game._finish_quit(false, 1)
		return
	game._save_checkpoint()
	if not game.road_checkpoint.fleet_parked_v1.any(func(entry: Dictionary) -> bool: return entry.id == 7):
		printerr("Paused save lost pending fleet")
		game._finish_quit(false, 1)
		return
	var actual_pending: Array[Dictionary] = game.pending_fleet_restore.duplicate(true)
	game.pending_fleet_restore.clear()
	var keys: PackedStringArray = game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)
	for fleet_id in game.FLEET_RIGID_ROAD_CARS:
		game.pending_fleet_restore.append({"id": fleet_id, "key": keys[fleet_id], "pose": moved, "retry_slot": 0})
	game.paused = false
	game.fleet_restore_retry = 0.0
	game._retry_pending_fleet_restore(.016)
	var attempted := 0
	for entry in game.pending_fleet_restore:
		if entry.retry_slot != 0:
			attempted += 1
	if attempted != 1 or game.pending_fleet_restore.size() != game.FLEET_RIGID_ROAD_CARS.size():
		printerr("Worst-case pending queue exceeded one candidate budget")
		game._finish_quit(false, 1)
		return
	game._retry_pending_fleet_restore(.016)
	var attempted_again := 0
	for entry in game.pending_fleet_restore:
		if entry.retry_slot != 0:
			attempted_again += 1
	if attempted_again != 1:
		printerr("Pending queue retried before one second")
		game._finish_quit(false, 1)
		return
	game.pending_fleet_restore = actual_pending
	game.paused = false
	game.ambulance.position = Vector3(-100, 0, 0)
	game.camera.position = Vector3(-100, 10, 0)
	game.camera.look_at(Vector3(0, 10, 0))
	game.roadside_solids.pop_back()
	for retry in 4:
		game._retry_pending_fleet_restore(2.0)
	if not game.parked_cars[7].visible or not game.pending_fleet_restore.is_empty() or game.parked_cars[7].position.x != -268.0:
		printerr("Pending fleet did not recover into freed spare")
		game._finish_quit(false, 1)
		return
	var viewport_size: Vector2 = game.camera.get_viewport().get_visible_rect().size
	var edge_pose := Transform3D.IDENTITY
	edge_pose.origin = game.camera.project_position(Vector2(viewport_size.x + 1.0, viewport_size.y * .5), 100.0)
	if game.camera.is_position_in_frustum(edge_pose.origin):
		printerr("Edge visibility fixture origin must be outside camera")
		game._finish_quit(false, 1)
		return
	if game._fleet_candidate_outside_camera({"id": 7, "pose": edge_pose}):
		printerr("Edge-visible vehicle incorrectly allowed to materialize")
		game._finish_quit(false, 1)
		return
	var prior_feed = game.reverse_feed
	var prior_camera = game.reverse_camera
	game.reverse_feed = SubViewport.new()
	game.add_child(game.reverse_feed)
	game.reverse_camera = Camera3D.new()
	game.reverse_feed.add_child(game.reverse_camera)
	game.reverse_feed.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	game.reverse_camera.position = moved.origin + Vector3(0, 3, 10)
	game.reverse_camera.look_at(moved.origin)
	if game._fleet_candidate_outside_camera({"id": 7, "pose": moved}):
		printerr("Mirror-visible pending vehicle allowed to spawn")
		game._finish_quit(false, 1)
		return
	game.reverse_feed.queue_free()
	game.reverse_feed = prior_feed
	game.reverse_camera = prior_camera
	game._finish_quit(false)
	return
