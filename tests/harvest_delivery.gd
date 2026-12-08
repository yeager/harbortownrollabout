extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	# Render each scene before the scripted part can replace it within one frame.
	if DisplayServer.get_name() != "headless":
		await process_frame
		RenderingServer.force_draw()
	game._change_seat()
	var farm = game.harvest_landmark
	# Check the farm lane against the grain apron, avenue spur and concrete yard.
	for seam: Vector3 in [Vector3(18, 0, -8), Vector3(46, 0, -8),
			Vector3(60, 0, -14.9), Vector3(83.5, 0, -11)]:
		var across := Vector3.BACK if is_equal_approx(seam.x,60.0) else Vector3.RIGHT
		for offset in [-.10, .10]:
			var sample: Vector3 = farm.to_global(seam + across * offset)
			var layers := 0
			for floor: AABB in game.driving_surfaces:
				if absf(floor.end.y + .02) < .005 and Rect2(floor.position.x,floor.position.z,floor.size.x,floor.size.z).has_point(Vector2(sample.x,sample.z)):
					layers += 1
			if layers != 1 or absf(game._surface_height(sample.x,sample.z) + .02) > .005:
				printerr("Gap, overlap or step at a farm road seam: ", sample, ", layers: ", layers)
				quit(1)
				return
	if not check_dock_lights(game, farm):
		quit(1)
		return
	game.walker.global_position = farm.combine.global_position + Vector3(3.0,0,1.0)
	game._change_seat()
	assert(farm.driving)
	assert(farm.wheel_pivots.size() == 4)
	assert(farm.reel_pivot != null)
	assert(farm.combine.to_local(farm.reel_pivot.global_position).z < -3.4)
	var coins_before_harvest: int = game.wallet
	var delivery_message := "Barley delivered to Kornvik."
	assert(not game.phone.delivery_receipts.has(delivery_message))
	var starting_pose: Transform3D = farm.combine.transform
	var wheel_before: Array = farm.wheel_pivots.map(func(wheel: Node3D): return wheel.rotation.x)
	for frame in 40:
		if not check_wheel_step(farm, Vector2.UP):
			quit(1)
			return
	var wheel_forward: Array = farm.wheel_pivots.map(func(wheel: Node3D): return wheel.rotation.x)
	for index in 4:
		assert(wheel_forward[index] > wheel_before[index])
		var axle_direction: Vector3 = farm.wheel_pivots[index].global_basis.x
		assert(axle_direction.dot(farm.combine.global_basis.x) < -.99)
	for frame in 45:
		if not check_wheel_step(farm, Vector2.DOWN):
			quit(1)
			return
	var reel_after_reversing: Basis = farm.reel_pivot.basis
	for frame in 45:
		if not check_wheel_step(farm, Vector2.DOWN):
			quit(1)
			return
	for index in 4:
		assert(farm.wheel_pivots[index].rotation.x < wheel_forward[index])
	assert(farm.reel_pivot.basis.is_equal_approx(reel_after_reversing))
	farm.combine.transform = starting_pose
	farm.drive_speed = 0.0
	var reel_before_cut: Basis = farm.reel_pivot.basis
	for frame in 180:
		farm.advance(Vector2.UP, 1.0 / 60)
	assert(farm.loaded > 0 and farm.loaded < farm.LOAD_TARGET)
	var partial_pose: Transform3D = farm.combine.transform
	var partial_crop: Dictionary = farm.harvested.duplicate()
	game._save_checkpoint()
	game = await reopen_game(game)
	farm = game.harvest_landmark
	assert(farm.driving and farm.drive_speed == 0.0)
	assert(farm.combine.transform.is_equal_approx(partial_pose))
	assert(farm.harvested == partial_crop and farm.loaded == partial_crop.size())
	assert(not farm.grate_beacon.visible)
	if DisplayServer.get_name() != "headless":
		_assert_crop_visibility(farm)
	for frame in 1120:
		farm.advance(Vector2.UP,1.0/60)
		if farm.loaded == farm.LOAD_TARGET:
			break
	assert(farm.loaded == farm.LOAD_TARGET)
	assert(not farm.reel_pivot.basis.is_equal_approx(reel_before_cut))
	assert(farm.harvested.size() == farm.LOAD_TARGET)
	if DisplayServer.get_name() != "headless":
		_assert_crop_visibility(farm)
	assert(farm.grate_beacon.visible)
	assert(game.wallet == coins_before_harvest and not game.phone.delivery_receipts.has(delivery_message))
	var full_pose: Transform3D = farm.combine.transform
	# Filling the hopper saves automatically before the player leaves the field.
	game = await reopen_game(game)
	farm = game.harvest_landmark
	assert(farm.driving and farm.loaded == farm.LOAD_TARGET and farm.grate_beacon.visible)
	assert(farm.combine.transform.is_equal_approx(full_pose))
	game._change_seat()
	assert(not farm.driving)
	game._change_seat()
	assert(farm.driving and farm.loaded == farm.LOAD_TARGET and farm.grate_beacon.visible)
	assert(game.phone.messages.front() == "Drive over the grain grate at Kornvik.",
		"Reboarding a full combine must remind the driver to deliver the barley.")
	# Leave the field along the access lane before turning toward the intake.
	var waypoints := [Vector2(12, -8), Vector2(farm.DELIVERY.x, farm.DELIVERY.z)]
	var waypoint := 0
	for frame in 3600:
		var position := Vector2(farm.combine.position.x, farm.combine.position.z)
		if waypoint == 0 and position.distance_to(waypoints[0]) < 1.0:
			waypoint = 1
		var forward: Vector3 = -farm.combine.basis.z
		var heading := Vector2(forward.x, forward.z)
		var turn := heading.angle_to(position.direction_to(waypoints[waypoint]))
		var throttle := lerpf(1.0, .35, minf(absf(turn), 1.0))
		Input.action_press("ui_right", clampf(turn * 2.4, 0.0, 1.0))
		Input.action_press("ui_left", clampf(-turn * 2.4, 0.0, 1.0))
		Input.action_press("ui_up", throttle)
		game._walk(1.0 / 60.0)
		if farm.delivered:
			break
	for action in ["ui_left", "ui_right", "ui_up"]:
		Input.action_release(action)
	assert(farm.delivered, "The combine did not reach Kornvik from the field: %s" % farm.combine.position)
	assert(farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(game.wallet == coins_before_harvest + 15)
	assert(game.phone.delivery_receipts.count(delivery_message) == 1)
	assert(game.phone.messages.count(delivery_message) == 1)
	# Reload the automatic save without saving again after the delivery.
	game = await reopen_game(game)
	farm = game.harvest_landmark
	assert(farm.driving and farm.delivered and farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(game.phone.delivery_receipts.count(delivery_message) == 1)
	for frame in 30:
		game._walk(1.0 / 60.0)
	assert(farm.delivered and farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(game.wallet == coins_before_harvest + 15 and game.phone.delivery_receipts.count(delivery_message) == 1)
	game._change_seat()
	assert(not farm.driving)
	game._change_seat()
	assert(farm.driving and farm.harvested.is_empty())
	if DisplayServer.get_name() != "headless":
		_assert_crop_visibility(farm)
	print("Combine restored a partial harvest, full hopper and paid delivery without repeating the payout.")
	game._finish_quit(false)

func reopen_game(game: Node) -> Node:
	for player in game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	for player in game.find_children("*", "AudioStreamPlayer", true, false):
		player.stop()
	game.queue_free()
	await process_frame
	var reopened = load("res://main.tscn").instantiate()
	root.add_child(reopened)
	reopened.set_process(false)
	reopened.set_physics_process(false)
	var continue_button := reopened.find_child("ResumeCheckpoint", true, false) as Button
	assert(continue_button != null)
	continue_button.pressed.emit()
	if DisplayServer.get_name() != "headless":
		await process_frame
		RenderingServer.force_draw()
	return reopened

func _assert_crop_visibility(farm: Node3D) -> void:
	var per_row: int = farm.BARLEY_SLOTS_PER_ROW
	var per_slot: int = farm.BARLEY_STEMS_PER_SLOT
	assert(farm.barley.instance_count == 16 * per_row * per_slot)
	assert(farm.ears.instance_count == farm.barley.instance_count)
	assert(farm.stubble.instance_count == farm.barley.instance_count)
	assert(farm.straw.instance_count == farm.stubble.instance_count)
	for row in 16:
		for slot in per_row:
			var cut: bool = farm.harvested.has(Vector2i(floori(slot / 10.0), row))
			var first := (row * per_row + slot) * per_slot
			for stem in per_slot:
				assert((farm.barley.get_instance_transform(first + stem).origin.y < 0) == cut)
				assert((farm.ears.get_instance_transform(first + stem).origin.y < 0) == cut)
				assert((farm.stubble.get_instance_transform(first + stem).origin.y >= 0) == cut)
				assert((farm.straw.get_instance_transform(first + stem).origin.y >= 0) == cut)


func check_wheel_step(farm: Node, input: Vector2) -> bool:
	var start: Vector3 = farm.combine.position
	var before: Array = farm.wheel_pivots.map(func(wheel: Node3D): return wheel.basis)
	farm.advance(input, 1.0 / 60.0)
	var motion: Vector3 = farm.combine.position - start
	var distance: float = motion.dot(-farm.combine.basis.z)
	for index in farm.wheel_pivots.size():
		var wheel: Node3D = farm.wheel_pivots[index]
		var angle := distance / wheel.position.y
		var expected: Basis = before[index] * Basis(Vector3.RIGHT, angle)
		if not wheel.basis.is_equal_approx(expected):
			printerr("Combine wheel ", index, " did not roll with the measured travel ", distance)
			return false
	return true


func check_dock_lights(game: Node, farm: Node3D) -> bool:
	var lights := farm.find_children("Loading dock beam*", "SpotLight3D", true, false)
	if lights.size() != 3:
		printerr("The three loading bays need one light each")
		return false
	var prior_time: int = game.time_mode
	for time in [0, 1, 0]:
		game.time_mode = time
		game._update_daylight(0.0)
		for lamp: SpotLight3D in lights:
			var heading := -lamp.global_basis.z
			if lamp.visible != (time == 1) or heading.y >= -.5 or heading.z >= -.2:
				printerr("Dock lights must follow the time setting and aim down toward the apron")
				return false
	game.time_mode = prior_time
	game._update_daylight(0.0)
	return true
