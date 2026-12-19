extends SceneTree
## After two full deliveries, rerun with the same test profile and -- --verify-rewards.
## Use -- --quit-loaded and then -- --resume-loaded with the same profile to test normal exit.

func _initialize() -> void:
	create_timer(135).timeout.connect(func(): quit(1))
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	if "--verify-rewards" in OS.get_cmdline_user_args():
		verify_completed_deliveries(game)
		return
	if "--resume-loaded" in OS.get_cmdline_user_args():
		verify_loaded_after_quit(game)
		return
	game._on_vehicle_selected(game.HOOKLIFT_TRUCK)
	await game._start_game()
	var job = game.hooklift_jobs
	var total: int = game.wallet
	assert(not game.free_drive and game.mission_marker.visible and game.phone.current_job == job.TASKS[0])
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("sv")
	assert(TranslationServer.translate(job.TASKS[0]) == "Backa till markeringen och stanna för att lasta.")
	assert(TranslationServer.translate(job.TASKS[1]) == "Kör rakt fram till nästa markering och stanna.")
	TranslationServer.set_locale(previous_locale)
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	check_sync(game, job)
	var parking: Vector3 = game.ambulance.position
	drive_to_bay(game, true)
	assert(game.ambulance.position.z > parking.z + 8.0, "The truck could not reverse out of its parking bay")
	assert(job.can_act(), "The truck could not stop in the pickup bay: %s" % game.ambulance.position)
	var bump: AABB = AABB(job.destination() + Vector3(.43, 0, 10.7), Vector3(.3, .12, .6))
	game.driving_surfaces.append(bump)
	game._help_at_target()
	assert(not job.working and job.stage == 0 and game.message == job.UNEVEN)
	game.driving_surfaces.pop_back()
	var obstruction: AABB = AABB(job.destination() + Vector3(-.25, 0, 6), Vector3(.5, 1, .5))
	game.roadside_solids.append(obstruction)
	game._help_at_target()
	assert(not job.working and job.stage == 0 and game.message == job.BLOCKED)
	game.roadside_solids.pop_back()
	request_action(game)
	assert(job.working, "Pickup bay obstructed in the ordinary town")
	game.sound_on = true
	game._process(.5)
	assert(game.vehicle_audio.hook_arm.playing and game.vehicle_audio.hook_contact == null)
	game._process(2.0)
	assert(game.vehicle_audio.hook_contact.playing and game.vehicle_audio.hook_contact.pitch_scale == 1.0)
	assert(game.vehicle_audio.hook_arm.global_position.is_equal_approx(job.rig.joint.global_position))
	assert(game.vehicle_audio.hook_contact.global_position.is_equal_approx(job.bar.global_position))
	assert(job.working and job.rig.hook.global_position.distance_to(job.bar.global_position) < .005)
	var before_pause: float = job.elapsed
	game.paused = true
	game._process(.5)
	assert(job.elapsed == before_pause)
	assert(not game.vehicle_audio.hook_arm.playing and not game.vehicle_audio.hook_contact.playing)
	game.paused = false
	game._process(2.6)
	assert(job.stage == 1 and not job.working and game._vehicle_payload() == job.PAYLOAD)
	assert(game.phone.current_job == job.TASKS[1] and game.mission_marker.visible)
	assert(game.wallet == total and game.vehicle_model.is_ancestor_of(job.container))
	check_sync(game, job)
	game._change_seat()
	assert(game.walker.visible and game.parked_cars[game.HOOKLIFT_TRUCK].is_ancestor_of(job.container))
	var parked: Node3D = game.parked_cars[game.HOOKLIFT_TRUCK]
	var eye: Vector3 = game.camera.global_position
	var limited: bool = game.limit_parked_vehicle_view
	var shadows: bool = game.limit_parked_vehicle_shadows
	game.limit_parked_vehicle_view = true
	game.limit_parked_vehicle_shadows = true
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 40
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	game.camera.global_position = parked.global_position + Vector3.RIGHT * 90
	game._update_parked_render_distance()
	assert(game.culled_parked_layers.has(parked) and game.suppressed_parked_shadows.has(parked))
	game._change_seat()
	assert(not game.walker.visible and game.vehicle_model.is_ancestor_of(job.container))
	for part in job.container.find_children("*", "GeometryInstance3D", true, false):
		if game.culled_parked_layers.get(parked, {}).has(part) or game.suppressed_parked_shadows.get(parked, []).has(part):
			printerr("Active hooklift cargo still belongs to the parked render snapshot")
			game._finish_quit(false, 1)
			return
	game.camera.global_position = eye
	game.limit_parked_vehicle_view = limited
	game.limit_parked_vehicle_shadows = shadows
	game._update_parked_render_distance()
	game._update_parked_shadow_distance()
	if "--quit-loaded" in OS.get_cmdline_user_args():
		print("Container loaded. Saving through the normal exit path.")
		game._finish_quit()
		return
	var seasons: Node = game.find_child("SeasonChoices", true, false)
	var conditions: Node = game.find_child("WeatherChoices", true, false)
	seasons.get_child(2).pressed.emit()
	conditions.get_child(1).pressed.emit()
	game._save_checkpoint()
	var saved_position: Vector3 = game.ambulance.position
	var saved_path: String = game.SETTINGS_PATH
	var pending_path := ProjectSettings.globalize_path(saved_path + ".pending")
	var saved_profile := FileAccess.get_file_as_string(saved_path)
	assert(not saved_profile.is_empty())
	assert(DirAccess.make_dir_absolute(pending_path) == OK)
	game.wallet += 10
	game._save_checkpoint()
	assert(FileAccess.get_file_as_string(saved_path) == saved_profile,
		"A failed write must leave the previous checkpoint and balance intact.")
	assert(DirAccess.remove_absolute(pending_path) == OK)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	conditions = game.find_child("WeatherChoices", true, false)
	assert(game.mode == "menu" and game.weather.weather_setting == 1)
	conditions.get_child(2).pressed.emit()
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null and resume.visible)
	resume.pressed.emit()
	job = game.hooklift_jobs
	assert(job.stage == 1 and game._vehicle_payload() == job.PAYLOAD and game.vehicle_model.is_ancestor_of(job.container))
	assert(game.ambulance.position.is_equal_approx(saved_position),
		"The loaded truck must resume at the saved pickup bay.")
	assert(game.phone.current_job == job.TASKS[1] and game.wallet == total)
	assert(game.weather.weather_setting == 2 and conditions.get_child(2).button_pressed)
	game.weather.tick(85.0)
	assert(game.weather.rain_particles.emitting and not game.weather.snow_particles.emitting)
	var departure: Vector3 = game.ambulance.position
	drive_to_bay(game, false)
	assert(game.ambulance.position.distance_to(departure) > 10.0, "The loaded truck could not drive between bays")
	assert(job.can_act(), "The truck could not stop in the delivery bay: %s" % game.ambulance.position)
	var passing_car := Node3D.new()
	game.add_child(passing_car)
	passing_car.position = job.destination() + Vector3.BACK * 8.0
	game.traffic_data.append({"actor": passing_car, "motor_profile": {"motorized": false}, "length": 2.2, "width": 1.0})
	game._help_at_target()
	assert(not job.working and job.stage == 1 and game.message == job.BLOCKED)
	passing_car.position.x += 8.0
	request_action(game)
	assert(job.working, "Delivery bay obstructed in the ordinary town")
	game.sound_on = true
	job.advance(2.5)
	game.vehicle_audio.update(game, .016)
	assert(game.vehicle_audio.hook_arm.playing)
	var time_before_block: float = job.elapsed
	var cargo_before_block: Transform3D = job.container.global_transform
	passing_car.position.x -= 8.0
	job.advance(1.0)
	game.vehicle_audio.update(game, .016)
	assert(not game.vehicle_audio.hook_arm.playing)
	assert(job.waiting_for_clearance and job.elapsed == time_before_block)
	assert(job.container.global_transform.is_equal_approx(cargo_before_block))
	passing_car.position.x += 8.0
	job.advance(.25)
	assert(not job.waiting_for_clearance and job.elapsed > time_before_block)
	game.traffic_data.pop_back()
	passing_car.free()
	game._process(1.35)
	assert(game.vehicle_audio.hook_arm.playing and game.vehicle_audio.hook_contact.playing)
	assert(is_equal_approx(game.vehicle_audio.hook_contact.pitch_scale, .82))
	game._process(job.DURATION + .1)
	game._help_at_target()
	game._process(job.DURATION + .1)
	assert(not game.vehicle_audio.hook_arm.playing)
	assert(job.stage == 2 and not job.working and game._vehicle_payload() == 0.0)
	assert(not game.mission_marker.visible and job.container.get_parent() == job)
	check_sync(game, job)
	assert(game.phone.delivery_receipts.count(job.TASKS[2]) == 1 and game.wallet == total + job.PAYOUT)
	assert(game.phone.take_job.visible)
	game.phone.toggle()
	game.roadside_solids.append(obstruction)
	game.phone.take_job.pressed.emit()
	assert(job.stage == 2 and game.wallet == total + job.PAYOUT)
	game.roadside_solids.pop_back()
	game.phone.take_job.pressed.emit()
	assert(job.stage == 0 and not game.phone.take_job.visible and game.mission_marker.visible)
	assert(game.phone.current_job == job.TASKS[0] and game.phone.delivery_receipts.count(job.TASKS[2]) == 1)
	drive_to_bay(game, true)
	request_action(game)
	assert(job.working)
	game._process(job.DURATION + .1)
	drive_to_bay(game, false)
	request_action(game)
	assert(job.working)
	game._process(job.DURATION + .1)
	assert(job.stage == 2 and game.wallet == total + 2 * job.PAYOUT)
	assert(game.phone.delivery_receipts.count(job.TASKS[2]) == 2)
	print("Two container deliveries, with checkpoint restore after a failed write, menu rain, blocked restart and one payout per job verified.")
	game._finish_quit(false)


func verify_loaded_after_quit(game: Node3D) -> void:
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null and resume.visible)
	resume.pressed.emit()
	var job = game.hooklift_jobs
	assert(game.vehicle_index == game.HOOKLIFT_TRUCK and job.stage == 1 and not job.working)
	assert(game.vehicle_model.is_ancestor_of(job.container) and game._vehicle_payload() == job.PAYLOAD)
	assert(game.phone.current_job == job.TASKS[1] and game.mission_marker.visible)
	var balance: int = game.wallet
	drive_to_bay(game, false)
	request_action(game)
	assert(job.working)
	game._process(job.DURATION + .1)
	assert(job.stage == 2 and game._vehicle_payload() == 0.0)
	assert(game.wallet == balance + job.PAYOUT and game.phone.delivery_receipts.count(job.TASKS[2]) == 1)
	print("Normal exit restored the loaded container in a fresh process and paid once after delivery.")
	game._finish_quit(false)


func verify_completed_deliveries(game: Node3D) -> void:
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null and resume.visible)
	resume.pressed.emit()
	var job = game.hooklift_jobs
	assert(game.vehicle_index == game.HOOKLIFT_TRUCK and job.stage == 2)
	assert(not job.working and game._vehicle_payload() == 0.0)
	assert(not game.mission_marker.visible and game.phone.take_job.visible)
	assert(game.wallet == 2 * job.PAYOUT and game.delivery_points == 2 * job.PAYOUT)
	assert(game.phone.delivery_receipts.count(job.TASKS[2]) == 2)
	for index in game.phone.delivery_receipts.size():
		if game.phone.delivery_receipts[index] == job.TASKS[2]:
			assert(game.phone.delivery_receipt_vehicles.get(index) == game.VEHICLE_NAMES_ALL[game.HOOKLIFT_TRUCK])
	game._help_at_target()
	assert(game.wallet == 2 * job.PAYOUT and game.phone.delivery_receipts.count(job.TASKS[2]) == 2)
	print("A fresh process restored both container receipts and the completed job without a duplicate payout.")
	game._finish_quit(false)


func touch_pad(pad: TouchScreenButton, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = pad.get_global_transform_with_canvas().origin
	event.pressed = pressed
	root.push_input(event, true)
	Input.flush_buffered_events()


func request_action(game: Node3D) -> void:
	if game.tablet_controls == null:
		game._help_at_target()
		return
	game._refresh_status()
	var pad: TouchScreenButton = game.tablet_controls.help_pad
	assert(pad.is_visible_in_tree(), "Tablet action is unavailable in the marked bay")
	touch_pad(pad, true)
	touch_pad(pad, false)


func drive_to_bay(game: Node3D, reversing: bool) -> void:
	var target: Vector3 = game.hooklift_jobs.destination()
	var pedal := "ui_down" if reversing else "ui_up"
	var pad: TouchScreenButton
	if game.tablet_controls != null:
		game._refresh_status()
		pad = game.tablet_controls.pedals.get_node("pad_brake" if reversing else "pad_accelerate")
		touch_pad(pad, true)
		assert(Input.is_action_pressed(pad.name), "Tablet pedal did not register the touch")
	else:
		Input.action_press(pedal, .65 if reversing else .35)
	for frame in 1200:
		game._drive(1.0 / 60.0)
		var z: float = game.ambulance.position.z
		if (reversing and z > target.z - .5) or (not reversing and z < target.z + .8):
			break
	if pad != null:
		touch_pad(pad, false)
		assert(not Input.is_action_pressed(pad.name), "Tablet pedal stayed pressed")
	else:
		Input.action_release(pedal)
	for frame in 150:
		game._drive(1.0 / 60.0)
		if absf(game.speed) < .12:
			break

func check_sync(game, job) -> void:
	var pose: Transform3D = job.container.global_transform
	var expected := AABB()
	if job.stage != 1:
		expected = pose * game._model_bounds(job.container, job.container)
	assert(game.roadside_solids[job.obstacle_index] == expected)
	# A repeated update must repair a displaced container and its obstacle.
	job.container.position.x += .25
	game.replace_roadside_solid(job.obstacle_index, AABB(Vector3.ZERO, Vector3.ONE))
	job.sync()
	assert(job.container.global_transform.is_equal_approx(pose))
	assert(game.roadside_solids[job.obstacle_index] == expected)
	if "--measure-sync" in OS.get_cmdline_user_args():
		var start := Time.get_ticks_usec()
		for i in 500:
			job.sync()
		print("500 syncs stage ", job.stage, " us ", Time.get_ticks_usec() - start)
