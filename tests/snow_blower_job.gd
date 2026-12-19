extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game.weather.season_setting = 2
	game.weather.weather_setting = 1
	game.weather.tick(160)
	game._on_vehicle_selected(game.SNOW_BLOWER)
	game.start_button.pressed.emit()
	var before: int = game.wallet
	if game.weather.snow >= .12 or not game.mission_marker.visible or game.phone.current_job.is_empty():
		printerr("The snow clearing practice job must be available on a clear day")
		quit(1)
		return
	game.sound_on = true
	var heard_snow := false
	Input.action_press("ui_up", .4)
	for frame in 420:
		game._drive(1.0 / 60.0)
		if game.blower_discharge.emitting and not heard_snow:
			game.vehicle_audio.update(game, .016)
			var sound: AudioStreamPlayer3D = game.vehicle_audio.snow_discharge
			heard_snow = is_instance_valid(sound) and sound.playing and sound.bus == &"Engines"
			assert(sound.global_position.is_equal_approx(game.blower_discharge.global_position))
		if game.work_vehicle_yard.blower_cleared_fraction() >= .4:
			break
	Input.action_release("ui_up")
	game.speed = 0.0
	game._drive(1.0 / 60.0)
	game.vehicle_audio.update(game, .4)
	if not heard_snow or game.vehicle_audio.snow_discharge.playing:
		printerr("Snow discharge should sound during clearing and fade when stationary")
		quit(1)
		return
	game._refresh_status()
	var cleared: float = game.work_vehicle_yard.blower_cleared_fraction()
	var cleared_rows: int = game.work_vehicle_yard.blower_snow_mask()
	if cleared < .4 or cleared >= .8 or game.wallet != before \
			or game.status_label.text != tr("Snow lane: %d%% cleared") % roundi(cleared * 100.0):
		printerr("The practice lane did not show partial progress")
		quit(1)
		return
	game._save_checkpoint()
	game.free()
	game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	if not resume or not resume.visible:
		printerr("The partial clearing job did not save")
		quit(1)
		return
	game.weather.season_setting = 4
	game.weather.snow = 1.0
	resume.pressed.emit()
	if game.vehicle_index != game.SNOW_BLOWER or game.work_vehicle_yard.blower_snow_mask() != cleared_rows \
			or game.blower_lane_complete or game.wallet != before or not game.mission_marker.visible:
		printerr("Resuming did not restore the exact cleared rows")
		quit(1)
		return
	for row: MeshInstance3D in game.work_vehicle_yard.blower_snow:
		if game.ground_work.cleared_at(row.global_position) == row.visible:
			printerr("Winter ground cover disagrees with the restored practice strips")
			quit(1)
			return
	game.weather.season_setting = 1
	game._process(0.0)
	if game.weather.snow > 0.0 or game.work_vehicle_yard.blower_snow_mask() != cleared_rows:
		printerr("Leaving winter should clear weather snow and preserve practice progress")
		quit(1)
		return
	game.weather.season_setting = 4
	game.weather.weather_setting = 3
	game.weather.tick(160.0)
	game._process(0.0)
	if game.weather.snow < .12:
		printerr("Returning to winter did not restore natural snowfall")
		quit(1)
		return
	for row: MeshInstance3D in game.work_vehicle_yard.blower_snow:
		if game.ground_work.cleared_at(row.global_position) == row.visible:
			printerr("New snowfall should restore the saved clearance pattern in the practice lane")
			quit(1)
			return
	game.weather.season_setting = 2
	game._process(0.0)
	Input.action_press("ui_up", .6)
	for frame in 420:
		game._drive(1.0 / 60.0)
		if game.blower_lane_complete:
			break
	Input.action_release("ui_up")
	if not game.blower_lane_complete or not game.work_vehicle_yard.blower_lane_clear() \
			or game.wallet != before + 15 or game.mission_marker.visible:
		printerr("Driving straight through the practice lane did not finish: ", game.ambulance.position)
		quit(1)
		return
	game.weather.season_setting = 4
	game.weather.weather_setting = 3
	game.weather.tick(160.0)
	game._process(0.0)
	var row: MeshInstance3D = game.work_vehicle_yard.blower_snow[10]
	var outside := Transform3D(Basis.IDENTITY, row.global_position + Vector3.RIGHT * 4.0)
	game.ground_work.sweep(outside, outside, Vector3.ZERO, Vector3.RIGHT, false)
	game.mode = "menu"
	game._on_vehicle_selected(game.SNOW_BLOWER)
	game.start_button.pressed.emit()
	if game.work_vehicle_yard.blower_snow_mask() != 0 or game.blower_lane_complete \
			or game.wallet != before + 15 or not game.ground_work.cleared_at(outside.origin):
		printerr("A new run should reset the practice lane and retain clearing outside it")
		quit(1)
		return
	for strip: MeshInstance3D in game.work_vehicle_yard.blower_snow:
		if game.ground_work.cleared_at(strip.global_position):
			printerr("The new winter practice lane still has a cleared strip")
			quit(1)
			return
	Input.action_press("ui_up", .6)
	for frame in 420:
		game._drive(1.0 / 60.0)
		if game.blower_lane_complete:
			break
	Input.action_release("ui_up")
	if not game.blower_lane_complete or not game.work_vehicle_yard.blower_lane_clear() \
			or game.wallet != before + 30 or game.mission_marker.visible \
			or game.phone.delivery_receipts.count("Snow clearing complete.") != 2:
		printerr("The new winter run did not clear the lane and pay once more")
		quit(1)
		return
	print("The snow blower cleared both practice runs, restored partial progress and paid once per run.")
	game._finish_quit(false)
