extends SceneTree
## Run with --headless --fixed-fps 60 --script res://tests/crash_tow.gd.

func _initialize() -> void:
	call_deferred("check_crash_tow")

func check_crash_tow() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(3)
	game._start_game()
	game.traffic_data.clear()
	game.allow_crashes = true
	game.allow_red_lights = true
	var car: Node3D = game.ambulance
	car.rotation.y = -PI * .5
	var start := Vector3(-200, game._surface_height(-200, 0), 0)
	var barrier := AABB(start + Vector3(game._player_extent().x + .03, -1.0, -1.0), Vector3(.5, 3.0, 2.0))
	game.roadside_solids.append(barrier)
	car.position = start
	game._update_camera(0.0, true)
	game._update_camera(0.0)
	game._update_camera(20.1)
	assert(game.idle_camera_active)
	var vehicle: int = game.vehicle_index
	var mission: int = game.mission_index
	for scenario in [Vector2(17, 0), Vector2(3, 1), Vector2(17, 1)]:
		var impact_speed: float = scenario.x
		game.allow_crashes = scenario.y > 0
		car.position = start
		game.mouse_gas = true
		game.speed = impact_speed
		for frame in 12:
			game._drive(1.0 / 60.0)
			if game.speed == 0 or game.bumper_impact.playing:
				break
		var heavy_impact: bool = game.allow_crashes and impact_speed >= game.CRASH_TOW_IMPACT
		if game.bumper_impact.playing != game.allow_crashes:
			printerr("Incorrect impact sound ", scenario, " speed ", game.speed, " travel ", car.position - start)
			quit(1)
			return
		if game.allow_crashes and not heavy_impact:
			assert(game.bumper_impact.stream == preload("res://audio/bumper_tap.wav"))
			assert(game.bumper_impact.volume_db < -12.0 and game.crash_tow_left == 0)
			assert(car.to_local(game.bumper_impact.global_position).z < 0)
		if heavy_impact:
			assert(game.bumper_impact.stream == preload("res://audio/bumper_impact.wav"))
		if game.crash_smoke.emitting or game.phone.messages.has(game.CRASH_TOW_CALL) or game.crash_tow_left > 0.0:
			printerr("A road impact must leave the driver in control")
			quit(1)
			return
		if game.allow_crashes and game.speed >= 0.0:
			printerr("Expected a rebound after contact ", scenario)
			quit(1)
			return
	# Existing saves with a recovery in progress must still be supported.
	game._start_crash_tow(17.0)
	assert(game.bumper_impact is AudioStreamPlayer3D)
	assert(is_equal_approx(car.to_local(game.bumper_impact.global_position).z, -game.front_reach))
	assert(is_equal_approx((car.global_basis.inverse() * game._impact_offset(car.global_basis.z)).z, game.rear_reach))
	for side in [-1, 1]:
		var offset: Vector3 = game._impact_offset(car.global_basis.x * side)
		assert(is_equal_approx((car.global_basis.inverse() * offset).x, side * game.player_half_size.x))
	assert(game.bumper_impact.stream.get_length() < game.CRASH_TOW_WAIT - 6.4)
	assert(game.bumper_impact.volume_db > -12.0 and game.bumper_impact.volume_db <= -7.0)
	game.bumper_impact.stop()
	var crash_position := car.position
	game._drive(1.0 / 60.0)
	assert(not game.bumper_impact.playing)
	if car.position != crash_position or game.phone.messages.count(game.CRASH_TOW_CALL) != 1:
		printerr("A disabled car must stay stopped and get only one call")
		quit(1)
		return
	game._save_checkpoint()
	if game.road_checkpoint.crash_tow_left != game.CRASH_TOW_WAIT:
		printerr("The pending callout must be saved")
		quit(1)
		return
	game._advance_crash_tow(3.1)
	if not game.phone.call_voice.playing:
		printerr("The incoming call must play its spoken line after the ringtone")
		quit(1)
		return
	if not is_instance_valid(game.crash_tow_truck):
		printerr("The tow truck must appear when the approach behind the car is free")
		quit(1)
		return
	assert(game.crash_tow_truck.find_child("Blue beacon*", true, false) == null)
	assert(game.crash_tow_truck.find_child("Blue optic*", true, false) == null)
	assert(game.crash_tow_truck.find_children("Amber lens barrel*", "MeshInstance3D", true, false).size() == 2)
	assert(game.tow_optics.get_shader_parameter("strength") == 1.0)
	var focus: Vector3 = car.position + Vector3.UP * .9 + game.crash_tow_approach * 5.0 + game.crash_tow_lane_offset * .5
	var roadside: Vector3 = car.to_global(Vector3(9, 5.2, 0)) + game.crash_tow_approach * 9.0
	assert(game._tow_camera_clear(focus, roadside))
	game.building_bounds.append(AABB(focus.lerp(roadside, .5) - Vector3.ONE, Vector3.ONE * 2))
	assert(not game._tow_camera_clear(focus, roadside))
	game.building_bounds.pop_back()
	game._update_camera(1.0 / 60.0)
	assert(not game.idle_camera_active and game.idle_camera_seconds == 0.0,
		"The towing camera must end the previous idle orbit")
	var wheel: Node3D = game.crash_tow_wheels.front() if not game.crash_tow_wheels.is_empty() else null
	var wheel_basis := wheel.basis if wheel else Basis.IDENTITY
	game.vehicle_audio.update(game, .05)
	assert(not game.crash_tow_truck.has_meta("special_motor_player"))
	game._advance_crash_tow(.35)
	game.vehicle_audio.update(game, .35)
	var rescue_motor: AudioStreamPlayer3D = game.crash_tow_truck.get_meta("special_motor_player")
	var profile: Dictionary = game.vehicle_audio.profile(game.VEHICLE_SCENES_ALL[game.RECOVERY], game.RECOVERY)
	assert(rescue_motor.playing and rescue_motor.get_parent() == game.crash_tow_truck)
	assert(rescue_motor.stream == game.vehicle_audio.loop(profile.engine))
	game._toggle_pause()
	assert(not rescue_motor.playing)
	game._toggle_pause()
	game._advance_crash_tow(.1)
	game.vehicle_audio.update(game, .1)
	assert(rescue_motor.playing)
	game.vehicle_audio.update(game, .05)
	assert(not rescue_motor.playing)
	if not wheel or wheel.basis.is_equal_approx(wheel_basis):
		printerr("The approaching tow truck must roll its wheels")
		quit(1)
		return
	var remaining: float = game.crash_tow_left
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var passing: Dictionary = game.traffic_data.front()
	game.traffic_data.clear()
	game._resume_road_checkpoint()
	assert(not game.bumper_impact.playing)
	car = game.ambulance
	if not is_equal_approx(game.crash_tow_left, remaining) or not game.crash_smoke.emitting \
			or not car.position.is_equal_approx(crash_position) \
			or not is_instance_valid(game.crash_tow_truck) \
			or game.phone.messages.count(game.CRASH_TOW_CALL) != 1:
		printerr("Continuing the saved trip must restore the approaching truck, smoke and one call")
		quit(1)
		return
	var paused_truck_pose: Transform3D = game.crash_tow_truck.global_transform
	game._toggle_pause()
	game._process(1.0)
	assert(is_equal_approx(game.crash_tow_left, remaining) and game.crash_smoke.emitting)
	assert(game.crash_tow_truck.global_transform.is_equal_approx(paused_truck_pose))
	game._toggle_pause()
	game._advance_crash_tow(game.CRASH_TOW_WAIT)
	if game.crash_tow_left > 0.0 or game.crash_smoke.emitting \
			or car.position.distance_to(game.STATION_DROP) > 24.0 \
			or not game.phone.messages.has(game.CRASH_TOW_DONE) \
			or game.vehicle_index != vehicle or game.mission_index != mission \
			or game.road_checkpoint.crash_tow_left != 0.0:
		printerr("Workshop delivery must clear damage and keep the vehicle and mission")
		quit(1)
		return
	var repaired_position := car.position
	game.mouse_gas = true
	for frame in 30:
		game._drive(1.0 / 60.0)
	game.mouse_gas = false
	assert(car.position.distance_to(repaired_position) > .2, "The repaired car must be driveable from the workshop")
	assert(not game.crash_smoke.emitting and game.phone.messages.count(game.CRASH_TOW_CALL) == 1)
	car.rotation.y = -PI * .5
	car.position = Vector3(-200, game._surface_height(-200, 2.35), 2.35)
	var blocked_rear := car.to_global(Vector3(0, 0, 12))
	# Use the same approach as the solid barrier trial, but with only a
	# delivered container behind the car. It is not in the static road grid.
	game.container_jobs.restore_checkpoint(game, "done")
	game.container_jobs.cargo.global_position = blocked_rear
	game._show_crash_tow_truck()
	if not is_instance_valid(game.crash_tow_truck) or car.to_local(game.crash_tow_truck.position).z >= 0.0:
		printerr("A delivered container must divert the tow truck to the opposite lane")
		quit(1)
		return
	game._reset_crash_tow()
	game.container_jobs.reset()
	game._show_crash_tow_truck()
	if not is_instance_valid(game.crash_tow_truck) or car.to_local(game.crash_tow_truck.position).z <= 0.0:
		printerr("Removing the container must reopen the rear approach")
		quit(1)
		return
	game._reset_crash_tow()
	game.roadside_solids.append(AABB(blocked_rear - Vector3.ONE, Vector3.ONE * 2))
	game._start_crash_tow()
	game._advance_crash_tow(3.1)
	var rescue: Node3D = game.crash_tow_truck
	if not is_instance_valid(rescue) or car.to_local(rescue.position).z >= 0.0 \
			or not is_equal_approx(car.to_local(rescue.position).x, -4.7):
		printerr("The tow truck must use the clear opposite lane when the rear approach is blocked")
		quit(1)
		return
	var waiting_position := rescue.position
	var approach: Vector3 = game.crash_tow_approach
	passing.actor.position = waiting_position - approach * 6.0
	passing.actor.show()
	game.traffic_data.append(passing)
	game._advance_crash_tow(.8)
	if not rescue.position.is_equal_approx(waiting_position):
		printerr("The approaching tow truck must wait when traffic enters its path")
		quit(1)
		return
	game.traffic_data.clear()
	game._advance_crash_tow(.8)
	if rescue.position.distance_to(waiting_position) < .5:
		printerr("The tow truck must move again when the lane clears")
		quit(1)
		return
	var traffic_route := Curve3D.new()
	traffic_route.add_point(rescue.position + approach * 13.0)
	traffic_route.add_point(rescue.position - approach * 24.0)
	passing.route = traffic_route
	passing.distance = 0.0
	passing.speed = 4.0
	game.traffic_data.append(passing)
	game._place_traffic(passing)
	for frame in 220:
		game._update_traffic(.05)
	var bumper_gap: float = (passing.actor.position - rescue.position).dot(approach) \
		- passing.length - game.parked_sizes[game.RECOVERY].y
	if bumper_gap < .8 or bumper_gap > 2.0 or passing.speed > .1:
		printerr("Traffic should queue behind the tow truck with a clear bumper gap: ", bumper_gap)
		quit(1)
		return
	game._advance_crash_tow(game.CRASH_TOW_WAIT)
	if game.crash_tow_left > 0.0 or game.phone.messages.count(game.CRASH_TOW_DONE) != 2:
		printerr("The opposite-lane approach must still finish at the workshop")
		quit(1)
		return
	var queued_at: Vector3 = passing.actor.position
	for frame in 20:
		game._update_traffic(.05)
	if passing.actor.position.distance_to(queued_at) < .35:
		printerr("Traffic must continue when the tow truck leaves for the workshop")
		quit(1)
		return
	# Back into approaching traffic, then clip each front corner against
	# an oncoming car at 60 degrees. Its speed puts the impact over threshold.
	game.allow_crashes = true
	game.allow_red_lights = true
	game.traffic_data.clear()
	game.traffic_data.append(passing)
	for side in [0, -1, 1]:
		car.position = start + Vector3.RIGHT * 10
		car.rotation.y = -PI * .5
		var normal := Vector3.BACK if side == 0 else Vector3(side * sqrt(.75), 0, -.5)
		var corner := Vector3(0, 0, game.player_half_size.y) if side == 0 else Vector3(side * game.player_half_size.x, 0, -game.player_half_size.y)
		passing.actor.global_position = car.to_global(corner + normal * (passing.length + .01))
		passing.actor.global_basis = Basis.looking_at(-(car.global_basis * normal))
		passing.speed = 14.0
		game.mouse_gas = side != 0
		game.mouse_brake = side == 0
		game.speed = -3.0 if side == 0 else 6.0
		game._drive(1.0 / 60.0)
		var point := car.to_local(game.bumper_impact.global_position)
		var expected := Vector3(0, .55, game.rear_reach) if side == 0 else Vector3(side * game.player_half_size.x, .55, 0)
		if not game.bumper_impact.playing or point.distance_to(expected) > .001:
			printerr("Incorrect impact audio at ", point, " expected ", expected, " other speed ", passing.speed)
			quit(1)
			return
		game._reset_crash_tow()
	print("Rear and both oblique traffic impact sounds passed.")
	print("Both tow approaches, traffic queue, spoken call, saved pickup, and workshop repair passed.")
	game._finish_quit(false)
