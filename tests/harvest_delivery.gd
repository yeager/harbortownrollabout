extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func check_harvest_resume(game: Node3D) -> void:
	var farm = game.harvest_landmark
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving)
	assert(not game.walker.visible and farm.operator.visible)
	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded >= 3:
			break
	assert(farm.loaded >= 3 and farm.loaded < farm.LOAD_TARGET)
	assert(farm.barley_load.visible and farm.barley_load.scale.y < 1.0)
	var saved_scale: Vector3 = farm.barley_load.scale
	var saved_pose: Transform3D = farm.combine.transform
	var saved_cut: Dictionary = farm.harvested.duplicate()
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._resume_road_checkpoint()
	farm = game.harvest_landmark
	assert(farm.driving and farm.operator.visible and not game.walker.visible and farm.combine.transform.is_equal_approx(saved_pose))
	assert(is_zero_approx(farm.cab_hinge.rotation.y))
	assert(farm.barley_load.visible and farm.barley_load.scale.is_equal_approx(saved_scale))
	assert(farm.harvested == saved_cut and farm.loaded == saved_cut.size())
	_assert_crop_visibility(farm)
	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded == farm.LOAD_TARGET:
			break
	assert(farm.loaded == farm.LOAD_TARGET and farm.grate_beacon.visible)
	assert(farm.barley_load.visible and farm.barley_load.scale.is_equal_approx(Vector3.ONE))
	var balance: int = game.wallet
	farm.combine.position = Vector3(farm.DELIVERY.x, farm.combine.position.y, farm.DELIVERY.z)
	farm.combine.rotation.y = -PI * .5
	farm.drive_speed = 0.0
	assert(not farm._ready_to_unload(), "Driving over the grate must not start unloading.")
	var delivery_position := Vector3(farm.UNLOAD_PARK.x, farm.combine.position.y, farm.UNLOAD_PARK.z)
	farm.combine.position = delivery_position
	farm.combine.rotation.y = -PI * .5
	farm.drive_speed = 1.0
	assert(not farm._ready_to_unload(), "The combine must stop before unloading.")
	farm.drive_speed = 0.0
	assert(farm._ready_to_unload())
	farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.unload_phase == 1 and not farm.delivered and game.wallet == balance)
	assert(not farm._ready_to_unload() or farm.drive_speed == 0.0)
	for frame in 36:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(farm.auger_progress > 0.4 and farm.auger_progress < 1.0)
	assert(farm.vehicle_bounds.encloses(game._model_bounds(farm.combine, farm.combine)))
	var partial_unload: Dictionary = farm.checkpoint()
	game._save_checkpoint()
	assert(farm.leave(true))
	assert(farm.unload_phase == 0 and is_zero_approx(farm.auger_progress))
	assert(game.walker.visible and not farm.operator.visible and game.wallet == balance)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._resume_road_checkpoint()
	farm = game.harvest_landmark
	assert(farm.driving and farm.unload_phase == 1 and not game.walker.visible)
	assert(absf(farm.auger_progress - partial_unload.auger_progress) < .001)
	assert(game.wallet == balance)
	var saw_discharge := false
	var last_scale := 1.0
	for frame in 250:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
		if farm.unload_phase == 2 and farm.unload_timer > 0:
			assert(farm.loaded == farm.LOAD_TARGET and farm.barley_load.visible)
			assert(farm.barley_load.scale.y < last_scale)
			last_scale = farm.barley_load.scale.y
			saw_discharge = true
		if farm.unload_phase == 0 and farm.delivered:
			break
	assert(saw_discharge and not farm.barley_load.visible)
	assert(farm.delivered and farm.loaded == 0 and farm.unload_phase == 0 and game.wallet == balance + 15)
	assert(game.road_checkpoint.kornvik_harvest.delivered)
	var receipt_count: int = game.phone.delivery_receipts.count("Barley delivered to Kornvik.")
	assert(receipt_count == 1)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._resume_road_checkpoint()
	farm = game.harvest_landmark
	assert(farm.driving and farm.delivered and farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(farm.combine.position.is_equal_approx(delivery_position))
	farm.advance(Vector2.ZERO, 1.0 / 60.0)
	assert(game.wallet == balance + 15 and game.phone.delivery_receipts.count("Barley delivered to Kornvik.") == receipt_count)
	game._change_seat()
	game._change_seat()
	assert(farm.driving and not game.walker.visible and not farm.delivered and farm.harvested.is_empty())
	assert(game.wallet == balance + 15)
	print("Partial harvest resumed, delivered once, and could start a fresh crop after reopening.")
	game._finish_quit(false)


func check_harvest_profiles(game: Node3D) -> void:
	game._select_player_profile(false, true)
	var farm = game.harvest_landmark
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving)
	assert(not game.walker.visible and farm.operator.visible)
	farm._cut_barley(Vector2(-28.0, 0.0))
	assert(farm.loaded == 1)
	_assert_crop_visibility(farm)
	var axel_cut: Dictionary = farm.harvested.duplicate()
	game._save_checkpoint()
	game._select_player_profile(true, true)
	assert(not farm.barley_load.visible)
	assert(farm.harvested.is_empty() and farm.loaded == 0 and not farm.driving)
	_assert_crop_visibility(farm)
	assert(farm.combine.position.is_equal_approx(farm.COMBINE_HOME))
	game._select_player_profile(false, true)
	assert(farm.harvested == axel_cut and farm.loaded == 1 and not farm.driving)
	_assert_crop_visibility(farm)
	print("Axel and Alma loaded independent crop progress in the same session.")
	game._finish_quit(false)


func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game._refresh_ui()
	assert(game.siren_button.visible and game.light_button.visible and game.flash_button.visible)
	game._change_seat()
	var farm = game.harvest_landmark
	var legacy_checkpoint: Dictionary = farm.checkpoint()
	legacy_checkpoint.erase("auger_progress")
	legacy_checkpoint.erase("unload_phase")
	legacy_checkpoint.erase("unload_timer")
	farm.restore(legacy_checkpoint, false)
	assert(farm.unload_phase == 0 and is_zero_approx(farm.auger_progress))
	if "--harvest-profiles" in OS.get_cmdline_user_args():
		check_harvest_profiles(game)
		return
	if "--resume-harvest" in OS.get_cmdline_user_args():
		await check_harvest_resume(game)
		return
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
	game.walker.global_position = farm.combine.to_global(Vector3(0, 0, 5.5))
	assert(not farm.can_board(), "The rear of the combine is too far from the cab ladder to board.")
	var parked_pose: Transform3D = farm.combine.transform
	game._change_seat()
	assert(not farm.driving and game.walker.visible and farm.combine.transform.is_equal_approx(parked_pose))
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	assert(farm.can_board())
	var first_step := farm.combine.find_child("Cab ladder pressed tread", true, false) as Node3D
	var ladder: Vector3 = farm.combine.to_local(first_step.global_position)
	assert(ladder.x < 0 and absf(ladder.z - farm.CAB_LADDER_FOOT.z) < .1)
	farm._process(.1)
	assert(farm.cab_hinge.rotation.y > 0 and farm.cab_hinge.rotation.y < farm.CAB_OPEN_ANGLE)
	var paused_angle: float = farm.cab_hinge.rotation.y
	game._toggle_pause()
	farm._process(.5)
	assert(is_equal_approx(farm.cab_hinge.rotation.y, paused_angle))
	game._toggle_pause()
	game.walker.hide()
	farm._process(.5)
	assert(is_zero_approx(farm.cab_hinge.rotation.y) and not farm.can_board())
	game.walker.show()
	farm._process(.5)
	assert(is_equal_approx(farm.cab_hinge.rotation.y, farm.CAB_OPEN_ANGLE))
	for frame in 2: await process_frame
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280,800)
	await process_frame
	var original_locale := TranslationServer.get_locale()
	for locale in ["en","sv","de","es","fr","fi","nb"]:
		TranslationServer.set_locale(locale)
		game._update_entry_button()
		assert(not game.seat_button.disabled, "Ready combine must be boardable from the primary button")
		assert(game.seat_button.text.begins_with(game.tr("Enter %s") % game.tr("Combine harvester")))
		if game.tablet_controls: assert(not game.seat_button.text.contains(" · F"))
		await process_frame
		assert(root.get_visible_rect().encloses(game.seat_button.get_global_rect()), "Localized combine action extends beyond the window")
	TranslationServer.set_locale(original_locale)
	game._update_entry_button()
	game.seat_button.pressed.emit()
	assert(farm.driving)
	farm._process(.5)
	assert(is_zero_approx(farm.cab_hinge.rotation.y) and not farm.can_board())
	assert(not game.walker.visible and farm.operator.visible)
	assert_operator_pose(game, farm)
	# The pause menu can change portraits without leaving a shared-profile cab.
	game._toggle_pause()
	for alma in [true, false]:
		game._select_player_profile(alma, false)
		assert(farm.driving and not game.walker.visible and farm.operator.is_visible_in_tree())
		assert_operator_portrait(game, farm.operator, "Alma" if alma else "Axel")
		assert_operator_pose(game, farm)
		for angle in [-farm.CAB_LOCK, -.35, .35, farm.CAB_LOCK, 0.0]:
			farm._set_steering_wheel_angle(angle)
			farm._pose_operator_hands()
			assert_rim_contact(farm)
	game._toggle_pause()
	var doorway: Vector3 = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	var block_index: int = game.building_bounds.size()
	game.building_bounds.append(AABB(doorway - Vector3(.5, 0, .5), Vector3(1, 2, 1)))
	game._change_seat()
	assert(not farm.operator.visible and game.walker.visible)
	assert(farm.combine.to_local(game.walker.global_position).distance_to(farm.CAB_LADDER_FOOT) > .1)
	assert(farm.combine.to_local(game.walker.global_position).distance_to(farm.CAB_LADDER_FOOT) < 1.1)
	assert(game._on_foot_clear(game.walker.global_position))
	game.building_bounds.remove_at(block_index)
	game.play_as_alma = true
	game._apply_player_appearance()
	game._change_seat()
	assert_operator_portrait(game, farm.operator, "Alma")
	for braking in [true, false]:
		for step in 4:
			farm._update_cab_controls(0., braking, .065)
			assert_operator_pose(game, farm)
	game._change_seat()
	game.play_as_alma = false
	game._apply_player_appearance()
	game._change_seat()
	assert_operator_portrait(game, farm.operator, "Axel")
	block_index = game.building_bounds.size()
	game.building_bounds.append(AABB(farm.combine.global_position - Vector3(12, 1, 12), Vector3(24, 5, 24)))
	game._recover_position()
	assert(not farm.driving and game.walker.visible and game._on_foot_clear(game.walker.global_position))
	assert(game.walker.global_position.distance_to(farm.combine.global_position) > 12.0)
	game.building_bounds.remove_at(block_index)
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving and not game.walker.visible)
	assert(farm.monitor_speed.text == game.tr("%d km/h") % 0)
	assert(farm.monitor_load.text == "0/12" and not farm.monitor_fill.visible)
	game._refresh_ui()
	assert(game.camera_button.visible)
	assert(game.horn_button.visible and not game.walker.visible)
	assert(not game.siren_button.visible and not game.light_button.visible and not game.flash_button.visible)
	game.headlight_flash.reset()
	game._flash_headlights()
	assert(not game.headlight_flash.lit())
	var previous_sound: bool = game.sound_on
	game.sound_on = true
	game._update_siren()
	assert(not game.siren_player.playing)
	game.sound_on = previous_sound
	game.horn_button.pressed.emit()
	assert(game.horn.playing and game.horn.stream.resource_path.ends_with("horn_combine.wav"))
	game.horn.stop()
	game.camera_button.pressed.emit()
	assert(farm.cab_view)
	assert(game.camera.global_position.distance_to(farm.combine.global_position) < 4.0)
	assert(game.listener.is_current() and game.listener.get_parent() == farm.combine)
	assert(game.listener.global_transform.is_equal_approx(game.camera.global_transform))
	var saved_rain: Vector2 = game.weather.intensity
	game.weather.intensity = Vector2.RIGHT
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, false, false)
	assert(game.weather.roof_audio.playing and is_equal_approx(game.vehicle_audio.street_loss_db, 8.0))
	game._toggle_camera_view()
	game.vehicle_audio.update(game, .3)
	game._update_weather_audio(2.0, false, false)
	assert(game.listener.position.is_equal_approx(farm.driver_eye()))
	assert(game.listener.global_basis.is_equal_approx(game.camera.global_basis))
	assert(not game.weather.roof_audio.playing and is_zero_approx(game.vehicle_audio.street_loss_db))
	game.weather.intensity = saved_rain
	game._toggle_camera_view()
	assert(farm.wheel_pivots.size() == 4)
	assert(farm.reel_pivot != null)
	_check_pickup_rows(farm)
	_check_panel_enamel(farm.combine)
	assert(farm.combine.to_local(farm.reel_pivot.global_position).z < -3.4)
	var coins_before_harvest: int = game.wallet
	var delivery_message := "Barley delivered to Kornvik."
	assert(not game.phone.delivery_receipts.has(delivery_message))
	var starting_pose: Transform3D = farm.combine.transform
	var hubs: Array[Vector3] = []
	for wheel: Node3D in farm.wheel_pivots:
		hubs.append(farm.combine.to_local(wheel.global_position))
	var steering_hub: Vector3 = farm.steering_wheel.position
	assert(farm.steering_wheel.get_child_count() == 5)
	for frame in 30:
		farm.advance(Vector2.RIGHT, 1.0/60)
	assert(farm.steering_wheel_angle > 2.0 and farm.steering_wheel.position == steering_hub)
	check_rear_steering(farm, hubs, 1)
	assert(not farm.steering_wheel.basis.is_equal_approx(farm.wheel_rest))
	var rim_normal := Vector3(0, -.441, .897).normalized()
	assert((farm.steering_wheel.basis * rim_normal).is_equal_approx(farm.wheel_rest * rim_normal))
	for frame in 60:
		farm.advance(Vector2.LEFT, 1.0/60)
	assert(farm.steering_wheel_angle < -2.0 and farm.steering_wheel.position == steering_hub)
	check_rear_steering(farm, hubs, -1)
	for frame in 30:
		farm.advance(Vector2.ZERO, 1.0/60)
	assert(farm.steering_wheel.basis.is_equal_approx(farm.wheel_rest))
	check_rear_steering(farm, hubs, 0)
	assert(farm.combine.transform.is_equal_approx(starting_pose))
	assert(farm.brake_pedals.size() == 2 and farm.drive_lever.get_child_count() == 3)
	game.mouse_gas = true
	for frame in 30:
		game._walk(1.0/60)
	game.mouse_gas = false
	assert(farm.drive_speed > 0.0, "Combine must accelerate from the gas button")
	assert(game.mission_label.text == farm.hint())
	assert(farm.drive_lever.rotation.x > .2)
	assert_operator_pose(game, farm)
	game._update_camera(.016)
	assert(game.listener.global_position.distance_to(farm.combine.to_global(farm.driver_eye())) < .002)
	assert(game._listener_velocity().is_equal_approx(-farm.combine.global_basis.z * farm.drive_speed))
	assert(is_zero_approx(farm.brake_pedals[0].rotation.x))
	game.mouse_brake = true
	for frame in 10:
		game._walk(1.0/60)
	game.mouse_brake = false
	for pedal in farm.brake_pedals:
		assert(pedal.rotation.x > .2)
	assert(is_zero_approx(farm.drive_lever.rotation.x))
	assert_operator_pose(game, farm)
	for frame in 50:
		farm.advance(Vector2.DOWN, 1.0/60)
	assert(farm.drive_lever.rotation.x < -.2)
	assert_operator_pose(game, farm)
	for pedal in farm.brake_pedals:
		assert(is_zero_approx(pedal.rotation.x))
	farm.combine.transform = starting_pose
	farm.drive_speed = 0.0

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
	game.vehicle_audio.update(game, .05)
	var heard_reaping := false
	for frame in 1120:
		farm.advance(Vector2.UP,1.0/60)
		if frame % 3 == 0:
			game.vehicle_audio.update(game, .05)
			if farm.reaping and farm.combine.has_meta("special_motor_player"):
				var motor: AudioStreamPlayer3D = farm.combine.get_meta("special_motor_player")
				assert(game.vehicle_audio.combine_header.playing)
				assert(game.vehicle_audio.combine_header.get_parent() == farm.reel_pivot)
				if motor.playing:
					assert(motor.stream == game.vehicle_audio.loop("res://audio/combine_diesel.wav"))
					heard_reaping = heard_reaping or motor.volume_db > -13.0
		if farm.loaded == farm.LOAD_TARGET:
			break
	assert(heard_reaping, "The combine must sound under load while the header harvests.")
	assert(farm.loaded == farm.LOAD_TARGET)
	assert(farm.monitor_load.text == "12/12" and is_equal_approx(farm.monitor_fill.scale.x, 1.0))
	assert(farm.monitor_speed.text == game.tr("%d km/h") % roundi(farm.drive_speed * 3.6))
	assert(not farm.reel_pivot.basis.is_equal_approx(reel_before_cut))
	assert(farm.harvested.size() == farm.LOAD_TARGET)
	_assert_crop_visibility(farm)
	assert(farm.grate_beacon.visible)
	assert(game.wallet == coins_before_harvest and not game.phone.delivery_receipts.has(delivery_message))
	game._change_seat()
	game.vehicle_audio.update(game, .05)
	assert(game.listener.is_current() and game.listener.get_parent() == game.walker and game.listener.position.is_equal_approx(Vector3.UP * 1.6))
	assert(not game.vehicle_audio.combine_header.playing)
	assert(not farm.driving and not farm.cab_view)
	assert(farm.monitor_speed.text == game.tr("%d km/h") % 0)
	game._change_seat()
	assert(farm.driving and farm.loaded == farm.LOAD_TARGET and farm.grate_beacon.visible)
	assert(game.phone.messages.front() == "Stop beside the grain grate to unload.",
		"Reboarding a full combine must remind the driver to deliver the barley.")
	# Leave the field along the access lane before turning toward the intake.
	var waypoints := [Vector2(12, -8), Vector2(farm.UNLOAD_PARK.x, farm.UNLOAD_PARK.z)]
	var waypoint := 0
	var checked_moving_turn := false
	for frame in 3600:
		var position := Vector2(farm.combine.position.x, farm.combine.position.z)
		if waypoint == 0 and position.distance_to(waypoints[0]) < 1.0:
			waypoint = 1
		var forward: Vector3 = -farm.combine.basis.z
		var heading := Vector2(forward.x, forward.z)
		var turn := heading.angle_to(position.direction_to(waypoints[waypoint]))
		var distance := position.distance_to(waypoints[waypoint])
		var throttle := lerpf(1.0, .35, minf(absf(turn), 1.0))
		if waypoint == 1 and distance < 3.0:
			throttle = -1.0 if farm.drive_speed > .12 else 0.0
		Input.action_press("ui_right", clampf(turn * 2.4, 0.0, 1.0))
		Input.action_press("ui_left", clampf(-turn * 2.4, 0.0, 1.0))
		Input.action_press("ui_up", throttle)
		game._walk(1.0 / 60.0)
		if not checked_moving_turn and absf(farm.steering_wheel_angle) > 2.0 and farm.drive_speed > .5:
			check_rear_steering(farm, hubs, 1 if farm.steering_wheel_angle > 0 else -1)
			checked_moving_turn = true
		if farm.delivered:
			break
	for action in ["ui_left", "ui_right", "ui_up"]:
		Input.action_release(action)
	assert(game.vehicle_audio.grain_delivery.playing)
	assert(checked_moving_turn)
	assert(game.vehicle_audio.grain_delivery.position == farm.DELIVERY)
	game.vehicle_audio.grain_delivery.stop()
	assert(farm.delivered, "The combine did not reach Kornvik from the field: %s" % farm.combine.position)
	assert(farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(farm.monitor_load.text == "0/12" and not farm.monitor_fill.visible)
	assert(game.wallet == coins_before_harvest + 15)
	assert(game.phone.delivery_receipts.count(delivery_message) == 1)
	assert(game.phone.messages.count(delivery_message) == 1)
	for frame in 30:
		game._walk(1.0 / 60.0)
	assert(not game.vehicle_audio.grain_delivery.playing)
	assert(farm.delivered and farm.loaded == 0 and not farm.grate_beacon.visible)
	assert(game.wallet == coins_before_harvest + 15 and game.phone.delivery_receipts.count(delivery_message) == 1)
	for frame in 80:
		farm.advance(Vector2.ZERO, 1.0 / 60.0)
		if farm.unload_phase == 0:
			break
	assert(farm.unload_phase == 0 and is_zero_approx(farm.auger_progress))
	game._change_seat()
	assert(not farm.driving)
	game._change_seat()
	assert(farm.driving and farm.harvested.is_empty())
	_assert_crop_visibility(farm)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	assert(game.wallet == coins_before_harvest + 15)
	assert(game.phone.delivery_receipts.count(delivery_message) == 1)
	print("Combine boards, rolls forward and back on four wheels, harvests barley and delivers at Kornvik.")
	game._finish_quit(false)

func assert_operator_portrait(game: Node3D, driver: Node3D, who: String) -> void:
	var portrait := driver.get_node("LocalPortrait") as MeshInstance3D
	assert(portrait.is_visible_in_tree() and portrait.mesh and portrait.mesh == game.local_portraits.meshes[who])
	for legacy in ["Face", "Hair", "AxelPortrait", "AlmaPortrait"]:
		assert(not driver.get_node(legacy).visible)


func assert_operator_pose(game: Node3D, farm: Node3D) -> void:
	var driver: Node3D = farm.operator
	assert(driver.visible)
	assert(farm.combine.to_local(farm.lever_grip.global_position).x > driver.position.x)
	assert(farm.combine.to_local(farm.monitor_speed.global_position).x > driver.position.x)
	assert(is_equal_approx(driver.position.y + .66 * driver.scale.y, 2.548))
	var arms: Array = driver.get_meta("arms")
	var lever_target: Vector3 = farm.lever_grip.to_global(Vector3(.020, .042, .040))
	var rim_target: Vector3 = farm.steering_wheel.to_global(Vector3(.15,.053,.025))
	for index in 2:
		var hand: Node3D = arms[index].get_node("Hand")
		var target := rim_target if index == 0 else lever_target
		assert(hand.to_global(game.PALM_GRIP).distance_to(target) < .001)
		assert(arms[index].global_position.distance_to(target) < .74 * driver.scale.y)
	# For each hand vertex, use the outermost face plane of the convex grip.
	var cap: MeshInstance3D = farm.lever_grip
	var faces := cap.mesh.get_faces()
	var planes: Array[Plane] = []
	for i in range(0, faces.size(), 3):
		var face := Plane(faces[i], faces[i + 1], faces[i + 2])
		if not face.normal.is_zero_approx():
			planes.append(-face if face.d < 0 else face)
	var palm := arms[1].get_node("Hand") as MeshInstance3D
	var cuff := arms[1].get_node("Forearm") as MeshInstance3D
	var wrist := palm.to_global(Vector3.UP * .060)
	assert(cuff.to_global(Vector3.DOWN * .325).distance_to(wrist) < .017)
	var to_cap := cap.global_transform.affine_inverse() * palm.global_transform
	var nearest := INF
	for vertex: Vector3 in palm.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := to_cap * vertex
		var distance := -INF
		for plane in planes:
			distance = maxf(distance, plane.distance_to(point))
		nearest = minf(nearest, distance)
	assert(absf(nearest) < .001, "The driving hand must touch the lever without sinking through it")
	for boot_name in ["Left boot", "Right boot"]:
		var boot := driver.get_node("Combine driving legs").get_node(boot_name) as MeshInstance3D
		var heel := boot.to_global(Vector3(0, boot.get_aabb().position.y, .10))
		assert(absf(farm.combine.to_local(heel).y - 2.20) < .003)
		var pad := farm.brake_pedals[0].get_child(0) as MeshInstance3D
		if farm.combine.to_local(pad.global_position).x * boot.position.x < 0:
			pad = farm.brake_pedals[1].get_child(0)
		var bounds := pad.get_aabb()
		var column := farm.combine.find_child("Cab steering column base", true, false) as MeshInstance3D
		for part: MeshInstance3D in [boot, pad]:
			var local := column.global_transform.affine_inverse() * part.global_transform
			assert(not column.get_aabb().intersects(local * part.get_aabb()))
		var contact := INF
		var relative := pad.global_transform.affine_inverse() * boot.global_transform
		for vertex in boot.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			var point: Vector3 = relative * vertex
			if absf(point.x) < .04 and absf(point.z) < .035:
				contact = minf(contact, (point.y - bounds.end.y) * pad.global_basis.y.length())
		assert(absf(contact) < .002, "%s pedal clearance %f" % [boot_name, contact])
		for vertex in pad.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
			assert(farm.combine.to_local(pad.to_global(vertex)).y >= 2.199)

func _assert_crop_visibility(farm: Node3D) -> void:
	var per_row: int = farm.BARLEY_SLOTS_PER_ROW
	var per_slot: int = farm.BARLEY_STEMS_PER_SLOT
	assert(farm.barley.size() == 16 and farm.ears.size() == 16)
	var plant: ArrayMesh = farm.barley[0].mesh
	var ear: ArrayMesh = farm.ears[0].mesh
	assert(plant.get_surface_count() == 1 and ear.get_surface_count() == 1)
	# Two folded leaves, five stem sides and an upper cap. The lower cap is buried.
	assert(plant.surface_get_array_index_len(0) == (28 + 10 + 5) * 3)
	assert(ear.surface_get_array_index_len(0) == 98 * 3)
	assert(ear.surface_get_array_len(0) <= 162)
	for patch in 16:
		assert(farm.barley[patch].mesh == plant and farm.ears[patch].mesh == ear)
		assert(farm.barley[patch].instance_count == 8 * 20 * per_slot)
		assert(farm.ears[patch].instance_count == 8 * 20 * per_slot)
	assert(farm.stubble.instance_count == farm.LOAD_TARGET * 10 * per_slot)
	assert(farm.straw.instance_count == farm.stubble.instance_count)
	var sections: Array = farm.harvested.keys()
	assert(farm.stubble.visible_instance_count == sections.size() * 10 * per_slot)
	assert(farm.straw.visible_instance_count == farm.stubble.visible_instance_count)
	if DisplayServer.get_name() == "headless":
		return
	for row in 16:
		for slot in per_row:
			var cut: bool = farm.harvested.has(Vector2i(floori(slot / 10.0), row))
			var patch := floori(row / 8.0) * 8 + floori(slot / 20.0)
			var first := ((row % 8) * 20 + slot % 20) * per_slot
			for stem in per_slot:
				assert((farm.barley[patch].get_instance_transform(first + stem).origin.y < 0) == cut)
				assert((farm.ears[patch].get_instance_transform(first + stem).origin.y < 0) == cut)
				if not cut:
					continue
				var section := sections.find(Vector2i(floori(slot / 10.0), row))
				var index := (section * 10 + slot % 10) * per_slot + stem
				var stalk: Vector3 = farm.stubble.get_instance_transform(index).origin
				var straw: Vector3 = farm.straw.get_instance_transform(index).origin
				var phase := slot * 18.62 + row * .74 + stem * 2.07
				var x := -50.2 + slot*.408 + .12*sin(slot*5.31 + row*.88) + (stem - 1)*.10
				var z := -5.2 + row*1.77 + .13*cos(slot*14.37 + row) + (stem - 1)*.32 + .09*cos(phase)
				assert(stalk.y > 0 and Vector2(stalk.x - x, stalk.z - z).length() < .0001)
				assert(straw.y > 0 and absf(straw.x - stalk.x) <= .161 and absf(straw.z - stalk.z) <= .201)


func assert_rim_contact(farm: Node) -> void:
	var steering: Node3D = farm.steering_wheel
	var shaft := farm.combine.find_child("Cab steering shaft", true, false) as MeshInstance3D
	var axis := shaft.global_basis.y.normalized()
	var rim := steering.find_child("Cab steering wheel rim", true, false) as MeshInstance3D
	var vertices: PackedVector3Array = rim.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for vertex in vertices:
		var offset := rim.to_global(vertex) - steering.global_position
		assert(absf(axis.dot(offset)) < .017, "Rim must rotate perpendicular to the steering shaft")
	var hand: Node3D = farm.operator.get_meta("arms")[0].get_node("Hand")
	var grip: Vector3 = hand.to_global(farm.city.PALM_GRIP) - steering.global_position
	assert(absf(grip.dot(axis)) < .002 and absf(grip.length() - .162) < .002)
	# Measure the skin against the nominal tube, including triangle interiors.
	var skin := (hand as MeshInstance3D).mesh.get_faces()
	var nearest := INF
	var finger_edges := Vector2(INF, INF)
	for i in range(0, skin.size(), 3):
		var middle := (skin[i] + skin[i + 1] + skin[i + 2]) / 3.0
		for point: Vector3 in [skin[i], skin[i + 1], skin[i + 2], middle]:
			var p := hand.to_global(point) - steering.global_position
			var gap := Vector2(p.slide(axis).length() - .162, p.dot(axis)).length() - .016
			nearest = minf(nearest, gap)
			if point.z < -.012:
				finger_edges.x = minf(finger_edges.x, gap)
			if point.z > .012:
				finger_edges.y = minf(finger_edges.y, gap)
	assert(absf(nearest) < .0015, "Steering hand must meet the rim without deep clipping")
	assert(finger_edges.x < .002 and finger_edges.y < .002)

func check_rear_steering(farm: Node, hubs: Array[Vector3], direction: int) -> void:
	assert_rim_contact(farm)
	var rear_count := 0
	for index in hubs.size():
		var wheel: Node3D = farm.wheel_pivots[index]
		assert(farm.combine.to_local(wheel.global_position).distance_to(hubs[index]) < .001)
		var axle: Vector3 = farm.combine.global_basis.inverse() * wheel.global_basis.x
		if hubs[index].z > 0.0:
			rear_count += 1
			if direction != 0:
				assert(axle.z * direction > .2, "Rear wheels must steer opposite the turn")
				continue
		assert(axle.is_equal_approx(Vector3.LEFT))
	assert(rear_count == 2)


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

func _check_pickup_rows(farm: Node3D) -> void:
	var pivot: Node3D = farm.reel_pivot
	var initial := pivot.basis
	assert(farm.pickup_rows.size() == 6)
	var header := pivot.get_parent()
	var deck := header.get_node("Header cutting deck") as MeshInstance3D
	var flight := header.get_node("Feed flight") as MeshInstance3D
	var floor_y := (deck.transform * deck.get_aabb()).end.y
	var bounds := flight.transform * flight.get_aabb()
	var hub := bounds.get_center()
	var radius := bounds.size.y * .5
	var geometry: MultiMesh = farm.pickup_rows[0].multimesh
	assert(geometry.instance_count == 15)
	var points := PackedVector3Array()
	if DisplayServer.get_name() != "headless":
		var slots := {}
		for i in geometry.instance_count:
			var pose := geometry.get_instance_transform(i)
			var tip := pose * (Vector3.UP * geometry.mesh.get_aabb().position.y)
			assert(tip.y < -.09 and tip.z > .05)
			slots[tip.x] = true
		assert(slots.size() == 15)
		# All fingers share one cross section across the header.
		for i in 8:
			points.append(geometry.get_instance_transform(0) * geometry.mesh.get_aabb().get_endpoint(i))
	for step in 72:
		farm._advance_reel(TAU / 72.0)
		for row: MultiMeshInstance3D in farm.pickup_rows:
			assert(row.multimesh == geometry)
			var pose := pivot.transform * row.transform
			assert(pose.basis.is_equal_approx(Basis.IDENTITY))
			for point in points:
				var corner := pose * point
				assert(corner.y > floor_y + .01)
				assert(Vector2(corner.y - hub.y, corner.z - hub.z).length() > radius + .01)
	pivot.basis = initial
	farm._advance_reel(0.0)

func _check_panel_enamel(combine: Node3D) -> void:
	var finishes := {}
	for label in ["Leaf panel", "Upper side cover", "Threshing housing", "Rear hood", "Hood crown"]:
		var panel := combine.find_child(label, true, false) as MeshInstance3D
		var paint := panel.get_active_material(0) as ShaderMaterial
		assert(paint and paint.shader == preload("res://environment/refuse_body_enamel.gdshader"))
		assert(paint.get_shader_parameter("wear_height") == Vector2(1.54, 2.64))
		assert(paint.get_shader_parameter("fine_normal") and paint.get_shader_parameter("finish_grain"))
		var source := panel.mesh.surface_get_material(0)
		assert(source is StandardMaterial3D and finishes.get(source, paint) == paint)
		finishes[source] = paint
	assert(finishes.size() == 2)
	var covers := combine.find_child("Swept leaf covers", true, false) as MeshInstance3D
	var local := combine.find_child("Local combine panels", true, false)
	var leaf := combine.find_child("Leaf panel", true, false) as MeshInstance3D
	assert(leaf.visible == (local == null))
	for label in ["Upper side cover", "Service door seams", "Service latches"]:
		assert(combine.find_child(label, true, false).visible == (local == null or covers != null))
	if covers:
		assert(covers.visible and covers.get_active_material(0) == leaf.get_active_material(0))
		assert(covers.mesh.get_surface_count() == 3)
		var seal := covers.get_active_material(1) as StandardMaterial3D
		var tab := covers.get_active_material(2) as StandardMaterial3D
		assert(seal.albedo_color.v < .35 and tab.metallic > .6)
