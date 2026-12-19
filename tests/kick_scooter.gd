extends SceneTree

func _initialize() -> void:
	call_deferred("check_scooters")

func check_scooters() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game._change_seat()
	game.traffic_data.clear()
	var rider: Node3D = game.walker
	for alma in [false,true]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		rider.position = Vector3(20, game._foot_height(20, 6.8), 6.8)
		game._toggle_scooter()
		if game.scooter.visible or game.message != game.scooter.WALKWAY_MESSAGE:
			printerr("The scooter unfolded on a regular sidewalk")
			quit(1)
			return
		# The center is on the bridge footway and the leading wheel is over the water.
		rider.position = Vector3(71,game._foot_height(71,5.1),5.1)
		rider.rotation.y = PI
		var edge_pose := rider.transform
		if not game._feet_supported(rider.position):
			printerr("Expected supported feet at bridge edge")
			quit(1)
			return
		game._toggle_scooter()
		if game.scooter.visible or not rider.transform.is_equal_approx(edge_pose):
			printerr("Scooter unfolded with an unsupported front wheel")
			quit(1)
			return
		rider.position = Vector3(71,game._foot_height(71,0),0)
		rider.rotation.y = PI
		game.walk_camera_height = 1.4
		game._update_camera(0.0)
		var walking_camera_height: float = game.camera.position.y - rider.position.y
		game._toggle_scooter()
		var water = game.street_puddles
		var point: Vector3 = game.scooter.wheels[0].global_position + Vector3.BACK * .30
		point.y = game.scooter.global_position.y
		var cells: Dictionary = water.cells
		water.cells = {water._cell(point): [AABB(point - Vector3(.1,0,.1), Vector3(.2,.01,.2))]}
		water.update_weather(1,0,1)
		water.cooldown = 0.0
		game.scooter.ride(game, 0, 0, .1)
		assert(not water.player.playing)
		for frame in 30:
			game.scooter.ride(game, 1.0, 0.0, 1.0 / 60.0)
		game.vehicle_audio.update(game, .016)
		assert(water.player.playing and water.player.pitch_scale > 1.0)
		water.cells = cells
		game._toggle_scooter()
		game.vehicle_audio.update(game, .016)
		assert(not water.player.playing)
		water.update_weather(0,0,0)
		game._update_camera(0.0)
		if game.scooter.visible or game.scooter.helmet.visible or absf(game.camera.position.y - rider.position.y - walking_camera_height) > .01:
			printerr("Dismount failed to restore the selected walking camera height")
			quit(1)
			return
		rider.position = Vector3(71, game._foot_height(71, 0), 0)
		game._toggle_scooter()
		if not game.scooter.is_visible_in_tree() or not game.scooter.helmet.is_visible_in_tree() or not rider.is_visible_in_tree():
			printerr("Expected a visible mounted rider")
			quit(1)
			return
		if not grips_aligned(rider, game.scooter):
			quit(1)
			return
		var saved_pose := rider.transform
		game._save_checkpoint()
		game.queue_free()
		await process_frame
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		game.traffic_data.clear()
		rider = game.walker
		if not game.scooter.visible or not game.scooter.helmet.is_visible_in_tree() or not rider.transform.is_equal_approx(saved_pose) or not grips_aligned(rider, game.scooter):
			printerr("Mounted rider or deck height lost after restart")
			quit(1)
			return
		var start := rider.position
		if game.scooter.wheels.size() != 2:
			printerr("The scooter needs two rolling wheels")
			quit(1)
			return
		for frame in 60:
			if not check_wheel_step(game, 1.0):
				quit(1)
				return
		if game.scooter.speed < 2 or rider.position.z <= start.z+1:
			printerr("Scooter failed to accelerate")
			quit(1)
			return
		var prior_speed: float = game.scooter.speed
		for frame in 8:
			if not check_wheel_step(game, -1.0):
				quit(1)
				return
		if game.scooter.speed >= prior_speed:
			printerr("Brake should slow the scooter")
			quit(1)
			return
		var initial_yaw := rider.rotation.y
		for frame in 12:
			game.scooter.ride(game,1.0,.6,1.0/60.0)
			if not grips_aligned(rider, game.scooter):
				quit(1)
				return
		if absf(angle_difference(initial_yaw,rider.rotation.y)) < .025:
			printerr("Handlebar input failed to steer")
			quit(1)
			return
		if game.scooter.turn_signals.direction != 1 or not game.scooter.turn_signals.right[0].visible:
			printerr("The scooter did not signal right while turning")
			quit(1)
			return
		game.message = ""
		for frame in 120:
			game.scooter.ride(game,1.0,0.0,1.0/60.0)
		if game.scooter.turn_signals.direction != 0:
			printerr("The scooter did not cancel its indicator after the turn")
			quit(1)
			return
		var front := rider.position - rider.basis.z*.48
		if rider.position.z < 3.0 or not game._feet_supported(front) or game.scooter.speed != 0 \
				or game.message != game.scooter.WALKWAY_MESSAGE:
			printerr("Both wheels should stop on the bridge")
			quit(1)
			return
		game._refresh_status()
		assert(game.status_label.text == game.tr(game.scooter.WALKWAY_MESSAGE))
		game.roadside_solids.append(AABB(Vector3(19,-1,1.4),Vector3(2,4,2)))
		game.scooter.speed = 3
		game.scooter.yaw_input = .5
		game._recover_position()
		game.roadside_solids.pop_back()
		var recovered := rider.position
		var alternate := Vector2(recovered.x, recovered.z)
		if alternate.distance_to(Vector2(-23,-2.4)) > .01 and alternate.distance_to(Vector2(90,-24)) > .01:
			printerr("Mounted recovery must select a free alternate landing")
			quit(1)
			return
		if not check_wheel_step(game, 0.0):
			quit(1)
			return
		if not game.scooter.visible or game.scooter.speed != 0 or game.scooter.yaw_input != 0 or not rider.position.is_equal_approx(recovered):
			printerr("Mounted recovery must leave the rider stationary at deck height")
			quit(1)
			return
		for tick in 39:
			game._process(.1)
		if game.status_label.text != game.tr("Back in a safe place."):
			printerr("Recovery confirmation disappeared before four seconds")
			quit(1)
			return
		game._process(.11)
		if not game.speedometer.is_visible_in_tree() or game.speedometer.text != game.tr("%d km/h") % 0 or not game.status_label.text.is_empty():
			printerr("Scooter speed did not return after the recovery confirmation")
			quit(1)
			return
		game._change_seat()
		if game.scooter.visible or absf(rider.position.y-game._foot_height(rider.position.x,rider.position.z))>.001:
			printerr("Dismount should leave the player on safe ground")
			quit(1)
			return
		var limbs: Array = rider.get_meta("legs") + rider.get_meta("arms")
		for i in limbs.size():
			if not limbs[i].transform.is_equal_approx(game.scooter.stance[i]):
				printerr("Dismount failed to restore the standing pose")
				quit(1)
				return
	for item in game.walker_data:
		if item.has("scooter"):
			if not check_neighbour_wheels(game, item) or not grips_aligned(item.actor, item.scooter):
				quit(1)
				return
			print("Both playable riders and the scooter neighbour passed.")
			game._finish_quit()
			return
	printerr("Missing travelling scooter neighbour")
	quit(1)

func check_neighbour_wheels(game: Node3D, item: Dictionary) -> bool:
	var rider: Node3D = item.actor
	var wheels: Array[Node3D] = item.scooter.wheels
	if wheels.size() != 2 or not item.scooter.is_visible_in_tree() or not item.scooter.helmet.is_visible_in_tree():
		printerr("The scooter neighbour needs two visible rolling wheels")
		return false
	assert(item.get("traffic_route",false), "The road rider must use a closed traffic circuit")
	var all_traffic: Array[Dictionary] = game.traffic_data.duplicate()
	game.traffic_data.clear()
	game.traffic_data.append(item)
	var directions := {}
	for desired in [-1.0,1.0]:
		var route: Curve3D = item.route
		var point := Vector3(-28,0,-3.2 if desired < 0 else -44.8)
		item.distance = route.get_closest_offset(point)
		item.speed = item.cruise
		game._place_traffic(item)
		for step in 10:
			var start := rider.position
			var old_distance: float = item.distance
			var before: Array = wheels.map(func(wheel: Node3D): return wheel.basis)
			game._update_traffic(.1)
			var travel: float = item.distance - old_distance
			if absf(rider.position.x - start.x) > .04:
				directions[signf(rider.position.x-start.x)] = true
			var angle := -travel / (.118 * rider.scale.y)
			for i in wheels.size():
				if not wheels[i].basis.is_equal_approx(before[i] * Basis(Vector3.RIGHT, angle)):
					printerr("Scooter neighbour wheel ", i, " did not match rider travel")
					return false
	game.traffic_data.clear()
	game.traffic_data.append_array(all_traffic)
	if directions.size() != 2:
		printerr("The scooter neighbour did not follow both directional lanes")
		return false
	return true

func check_wheel_step(game: Node3D, throttle: float) -> bool:
	var start: Vector3 = game.walker.position
	var wheels: Array[Node3D] = game.scooter.wheels
	var before: Array = wheels.map(func(wheel: Node3D): return wheel.basis)
	game.scooter.ride(game, throttle, 0.0, 1.0 / 60.0)
	var distance := start.distance_to(game.walker.position)
	var angle: float = -distance / (.118 * game.walker.scale.y)
	for i in wheels.size():
		if not wheels[i].basis.is_equal_approx(before[i] * Basis(Vector3.RIGHT, angle)):
			printerr("Scooter wheel ", i, " did not match rider travel")
			return false
	return true


func grips_aligned(rider: Node3D, scooter: Node3D) -> bool:
	var handles := scooter.find_children("Handle grip*", "MeshInstance3D", true, false)
	if handles.size() != 2:
		printerr("Expected two handlebar grips in the scooter model")
		return false
	for grip: MeshInstance3D in handles:
		var centre := grip.to_global(grip.get_aabb().get_center())
		var side := 0 if rider.to_local(centre).x < 0 else 1
		var palm: Node3D = rider.get_meta("gait").palms[side]
		if palm.global_position.distance_to(centre) > .005:
			printerr("Scooter rider missed handlebar grip ", grip.name)
			return false
	return true
