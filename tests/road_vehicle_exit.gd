extends SceneTree

func _initialize() -> void:
	check_exits.call_deferred()

func check_exits() -> void:
	OS.unset_environment("SteamDeck")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	if DisplayServer.get_name() != "headless":
		await process_frame
		RenderingServer.force_draw()
	game.set_process(false)
	game.traffic_data.clear()
	var index: int = game.vehicle_index
	var car: Node3D = game.ambulance
	car.position = Vector3(28, game._surface_height(28, 0), 0)
	car.rotation.y = .3
	var footprint: Rect2 = game.parked_footprints[index]
	var obstacles: Array[AABB] = []
	# Simulate a model whose mirrors are wider than the dimensions used to drive it.
	game.player_half_size.x = footprint.size.x * .25
	game.speed = .15
	game.vehicle_audio.update(game, 1.0 / 60.0)
	var motor: AudioStreamPlayer3D = car.get_meta("motor_player")
	if not motor.playing:
		printerr("The exit test needs an active engine at walking pace")
		quit(1)
		return
	game._honk()
	if not game.horn.playing:
		printerr("The exit test needs an active horn")
		quit(1)
		return
	game.vehicle_audio.play_indicator_click(game, true)
	game._flash_headlights()
	var stalk: AudioStreamPlayer = game.vehicle_audio.beam_stalk
	assert(stalk.playing and game.vehicle_audio.indicator_click.playing)
	stalk.stop()
	game._flash_headlights()
	assert(not stalk.playing)  # Rejected by the cooldown.
	game._update_emergency_lights()
	assert(not stalk.playing)
	game._update_complaint_flashes(1.3)
	game._flash_headlights()
	assert(stalk.playing)
	if not game.player_high_beams.is_visible_in_tree():
		printerr("The exit test needs an active high-beam flash")
		quit(1)
		return
	game.weather.snow = .8
	game._change_seat()
	assert(not stalk.playing and not game.vehicle_audio.indicator_click.playing)
	game._flash_headlights()
	assert(not stalk.playing)
	if not game.footstep.playing or game.footstep.stream not in game.SNOW_STEPS:
		printerr("Missing snow contact outside the cab at ", game.walker.position)
		quit(1)
		return
	game.footstep.stop()
	game.weather.snow = 0.0
	var door: AudioStreamPlayer = game.vehicle_audio.cab_door
	if not is_instance_valid(door) or not door.playing:
		printerr("No cab door sound on exit")
		quit(1)
		return
	var outside_gain := door.volume_db
	door.stop()
	if not check_landing(game, index):
		quit(1)
		return
	if motor.playing:
		printerr("Leaving a vehicle must silence its engine before the next frame")
		quit(1)
		return
	if game.horn.playing:
		printerr("Leaving a vehicle must stop its horn before the next frame")
		quit(1)
		return
	if game.player_high_beams.visible or game.headlight_flash.lit():
		printerr("Leaving a vehicle must cancel the flash before the next frame")
		quit(1)
		return
	game._change_seat()
	if game.footstep.playing:
		printerr("Entering the cab repeated the road step")
		quit(1)
		return
	if not door.playing or door.volume_db >= outside_gain:
		printerr("Expected quieter door sound inside the cab")
		quit(1)
		return
	if game.walker.visible:
		printerr("Could not re-enter the vehicle from its normal landing point")
		quit(1)
		return
	if game.player_high_beams.visible or game.headlight_flash.lit():
		printerr("Re-entering the vehicle must not restart the old flash")
		quit(1)
		return
	game.speed = .15
	game.vehicle_audio.update(game, 1.0 / 60.0)
	if not motor.playing:
		printerr("The engine must work again when the player starts driving")
		quit(1)
		return
	game._honk()
	if not game.horn.playing:
		printerr("The horn must work again after re-entering the vehicle")
		quit(1)
		return
	game.speed = 0.0
	var usual_landing: Vector3 = game._road_exit_position(game.parked_cars[index], index)
	var traffic := Node3D.new()
	game.add_child(traffic)
	traffic.position = usual_landing
	game.traffic_data.append({"actor": traffic, "length": 2.0, "width": .9})
	if game._on_foot_clear(usual_landing):
		printerr("A traffic car at the landing must block it")
		quit(1)
		return
	traffic.hide()
	if not game._on_foot_clear(usual_landing):
		printerr("Hidden traffic must not block a clear landing")
		quit(1)
		return
	traffic.show()
	traffic.position.y += 4.0
	game._change_seat()
	if not game.footstep.playing or game.footstep.stream not in game.DRY_STEPS:
		printerr("Expected dry road contact at ", game.walker.position)
		quit(1)
		return
	if not check_landing(game, index) or not game.walker.position.is_equal_approx(usual_landing):
		printerr("Traffic on a higher deck must not divert a normal landing")
		quit(1)
		return
	game.traffic_data.pop_back()
	traffic.queue_free()
	game._change_seat()
	if game.walker.visible:
		printerr("Could not re-enter after landing below traffic")
		quit(1)
		return
	car.rotation.y = 0.0
	var thin_wall := AABB(Vector3(footprint.end.x + .08, 0, footprint.position.y),
		Vector3(.03, 3.0, footprint.size.y))
	game.roadside_solids.append(car.global_transform * thin_wall)
	game._change_seat()
	if not check_landing(game, index) or car.to_local(game.walker.position).x >= 0.0:
		printerr("A clear landing beyond a thin wall must not take precedence over the open side")
		quit(1)
		return
	var open_landing: Vector3 = game.walker.position
	var blocked_approach := car.to_global(Vector3(footprint.end.x + .55, 0, game._parked_driver_door_z(index)))
	blocked_approach.y = game._foot_height(blocked_approach.x, blocked_approach.z)
	game.walker.position = blocked_approach
	if not game._on_foot_clear(blocked_approach):
		printerr("The test on the far side of the wall needs a clear walking position")
		quit(1)
		return
	game._update_entry_button()
	if not game.seat_button.disabled or game.entry_marker.visible:
		printerr("The enter prompt must be inactive on the blocked side")
		quit(1)
		return
	game._change_seat()
	if not game.walker.visible or car.visible:
		printerr("A driver walking on the far side of the wall must not be offered entry through it")
		quit(1)
		return
	game.walker.position = open_landing
	game._update_entry_button()
	if game.seat_button.disabled or not game.entry_marker.visible:
		printerr("The enter prompt must be active on the open side")
		quit(1)
		return
	game._change_seat()
	game.roadside_solids.pop_back()
	if game.walker.visible:
		printerr("Could not re-enter after using the open side")
		quit(1)
		return
	# Both sides are tight, but there is room beyond a bumper.
	for side: float in [-1.0, 1.0]:
		var edge := footprint.end.x if side > 0 else footprint.position.x
		var wall := AABB(Vector3(edge + side * .38 - .09, 0, footprint.position.y - .5),
			Vector3(.18, 3, footprint.size.y + 1.0))
		obstacles.append(car.global_transform * wall)
	game.roadside_solids.append_array(obstacles)
	game._change_seat()
	if not check_landing(game, index):
		quit(1)
		return
	var local: Vector3 = game.parked_door_offset
	if local.z > footprint.position.y and local.z < footprint.end.y:
		printerr("The player should step down near a bumper when the sides are blocked")
		quit(1)
		return
	game._update_entry_button()
	var expected_prompt := car.to_global(local) + Vector3.UP * 2.05
	if not game.entry_marker.visible or not game.entry_marker.global_position.is_equal_approx(expected_prompt):
		printerr("The enter marker must indicate the usable bumper approach")
		quit(1)
		return
	var marker_format := tr("{key} · Enter {vehicle}")
	var vehicle_name := tr(game.VEHICLE_NAMES_ALL[index])
	game.seat_f3 = true
	game._update_entry_button()
	game._refresh_status()
	if game.entry_marker.text != marker_format.format({"key": "F / F3", "vehicle": vehicle_name}) \
			or not game.seat_button.text.ends_with(" · F / F3") \
			or not game.status_label.text.contains("F / F3"):
		printerr("The marker and the button must show both enabled keyboard shortcuts")
		quit(1)
		return
	game.active_gamepad = 0
	game._update_entry_button()
	game._refresh_status()
	if game.entry_marker.text != marker_format.format({"key": "X", "vehicle": vehicle_name}) \
			or not game.seat_button.text.ends_with(" · X") \
			or not game.status_label.text.is_empty():
		printerr("The marker and the button must show the controller shortcut")
		quit(1)
		return
	game.active_gamepad = -1
	game.seat_f3 = false
	game._change_seat()
	if game.walker.visible:
		printerr("Could not re-enter the vehicle from its fallback landing point")
		quit(1)
		return
	game.roadside_solids.append(AABB(car.position - Vector3(7, 0, 7), Vector3(14, 3, 14)))
	game.footstep.stop()
	door.stop()
	game._change_seat()
	if game.footstep.playing or door.playing or game.walker.visible or not car.visible or game.parked_cars[index].visible:
		printerr("The player left the vehicle despite the lack of a safe landing point")
		quit(1)
		return
	game.sound_on = true
	for vehicle in [1, 2, game.BUS, game.HARLY]:
		game.vehicle_index = vehicle
		game.vehicle_audio.play_cab_door(game, false)
		var crank: AudioStreamPlayer = game.vehicle_audio.starter
		var data: Dictionary = game.vehicle_audio.profile(game.VEHICLE_SCENES_ALL[vehicle], vehicle)
		motor.stop()
		for frame in 60:
			game.vehicle_audio._drive(motor, data, 0.0, 0.0, true, .016, false, 0.0, true)
		assert(motor.volume_db > -55.0 and motor.volume_db < -30.0)
		var kind := "small" if vehicle == game.HARLY else "car" if vehicle == 1 else "diesel"
		assert(crank.playing and crank.stream.resource_path.ends_with("starter_" + kind + ".wav"))
		game.vehicle_audio.play_cab_door(game, true)
		assert(not crank.playing)
		var tail: AudioStreamPlayer3D = game.vehicle_audio.shutdown
		assert(tail.playing and tail.stream.resource_path.ends_with("shutdown_" + kind + ".wav"))
		assert(tail.global_position.is_equal_approx(car.to_global(game.vehicle_audio.MOTOR_OFFSET)))
		assert(tail.stream.loop_mode == AudioStreamWAV.LOOP_DISABLED)
	game.sound_on = false
	game.speed = 0.0
	for emergency in [0, 1, 2, game.XC60_POLICE, game.POLICE_MOTORCYCLE, game.DOCTOR_CAR, game.SANDCAT, game.LADDER_TRUCK]:
		game.vehicle_index = emergency
		game._update_siren()
		game.vehicle_audio.play_cab_door(game, false)
		game.vehicle_audio.update(game, .016)
		assert(game.vehicle_audio.starter.playing and not game.siren_player.playing)
		game.vehicle_audio.play_cab_door(game, true)
		game.vehicle_audio.update(game, .016)
		assert(game.vehicle_audio.shutdown.playing and not game.siren_player.playing)
	print("Starter and shutdown verified with siren disabled on eight emergency vehicles.")
	game.vehicle_index = game.HARLY
	game.vehicle_audio.play_cab_door(game, true)
	assert(not game.vehicle_audio.shutdown.playing)
	game.vehicle_audio.play_cab_door(game, false)
	assert(not game.vehicle_audio.starter.playing)
	game.sound_on = true
	game.vehicle_audio.play_cab_door(game, false)
	game.paused = true
	game.vehicle_audio.update(game, .016)
	assert(not game.vehicle_audio.starter.playing)
	game.paused = false
	# Menu swaps can bypass the usual exit and entry sequence.
	game.vehicle_index = 1
	game.vehicle_audio.play_cab_door(game, false)
	game.vehicle_audio.update(game, .016)
	assert(door.playing and game.vehicle_audio.starter.playing)
	game._change_mission_vehicle(game.ELECTRIC_SEDAN)
	game.vehicle_audio.update(game, .016)
	if door.playing or game.vehicle_audio.starter.playing:
		printerr("Motor starter or door carried over to the electric car")
		game._finish_quit(false, 1)
		return
	game.vehicle_audio.play_cab_door(game, false)
	assert(game.vehicle_audio.ev_power.playing)
	game._change_mission_vehicle(1)
	game.vehicle_audio.update(game, .016)
	assert(not game.vehicle_audio.ev_power.playing and not door.playing)
	game.vehicle_audio.play_cab_door(game, true)
	game._change_mission_vehicle(game.HARLY)
	game.vehicle_audio.update(game, .016)
	assert(not game.vehicle_audio.shutdown.playing and not door.playing)
	game.vehicle_index = 1
	game.vehicle_audio.play_cab_door(game, false)
	game.vehicle_index = game.HARLY
	game.vehicle_audio.play_cab_door(game, false)
	assert(not door.playing and game.vehicle_audio.starter.playing)
	game.vehicle_index = 1
	game.vehicle_audio.play_cab_door(game, false)
	game.paused = true
	game.vehicle_audio.update(game, .016)
	assert(not door.playing and not game.vehicle_audio.starter.playing)
	game.paused = false
	for vehicle in [game.ELECTRIC_SEDAN, game.SYBERTRAK]:
		game.vehicle_index = vehicle
		game.vehicle_audio.play_cab_door(game, false)
		assert(not game.vehicle_audio.starter.playing)
		var power: AudioStreamPlayer = game.vehicle_audio.ev_power
		assert(power.playing and power.stream == preload("res://audio/ev_ready.wav"))
		assert(is_equal_approx(power.pitch_scale, .86 if vehicle == game.SYBERTRAK else 1.0))
		game.vehicle_audio.play_cab_door(game, true)
		assert(power.playing and power.stream == preload("res://audio/ev_off.wav"))
		assert(not game.vehicle_audio.shutdown.playing)
		door.stop()
	for open_vehicle in [game.HARLY, game.POLICE_MOTORCYCLE, game.MOWER, game.BUS]:
		game.vehicle_index = open_vehicle
		game.vehicle_audio.play_cab_door(game, true)
		assert(not game.vehicle_audio.ev_power.playing)
		if door.playing:
			printerr("Unexpected cab door on vehicle ", open_vehicle)
			quit(1)
			return
	for vehicle in [1, 2]:
		game.vehicle_index = vehicle
		game.vehicle_audio.play_cab_door(game, true)
		var expected := "door_car.wav" if vehicle == 1 else "door_truck.wav"
		if not door.playing or not door.stream.resource_path.ends_with(expected):
			printerr("Incorrect cab sound ", door.stream.resource_path, " on ", vehicle)
			quit(1)
			return
		door.stop()
	game.vehicle_index = index
	print("Verified off-bay exit, visible and hidden traffic, vertical separation, thin-wall fallback, bumper fallback, re-entry and a fully blocked exit.")
	game._finish_quit(false)

func check_landing(game: Node, index: int) -> bool:
	var walker: Node3D = game.walker
	if not walker.visible or game.ambulance.visible or not game.parked_cars[index].visible \
			or not game._on_foot_clear(walker.position):
		printerr("No usable landing point outside the stopped vehicle")
		return false
	return true
