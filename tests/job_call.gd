extends SceneTree
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.vehicle_selector.get_child(game.FAMILY_ESTATE).pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	game.traffic_data.clear()
	TranslationServer.set_locale("sv")
	var step := 1.0 / 60.0
	var threshold: float = game.JOB_CALL_DELAY
	var start_position: Vector3 = game.ambulance.global_position
	var star: Label3D = game.star_markers["main_street"]
	star.global_position = start_position + Vector3.UP * 1.35
	game.job_call_driving_time = threshold - 0.01
	game._process(step)
	assert("main_street" in game.collected_stars)
	assert(game.phone.star_album.get_node("main_street").text == "★")
	for stamp: Label in game.phone.star_album.get_children():
		var ink := stamp.get_theme_color("font_color") * stamp.self_modulate
		assert(ink.is_equal_approx(Color("#87520c") if str(stamp.name) in game.collected_stars else Color("#516963")))
	assert(game.wallet_label.text.begins_with(game._format_points(game.POINTS_PER_STAR)))
	game._flush_star_save()
	var progress := ConfigFile.new()
	assert(progress.load(game.SETTINGS_PATH) == OK)
	assert("main_street" in progress.get_value(game._profile_section(), "stars", []))
	assert(not game.job_call_offered and game.job_call_driving_time == 0.0)
	game.phone.job_ringtone.play()
	assert(game.phone.job_ringtone.playing)
	game.job_call_driving_time = threshold - 0.01
	game._change_mission_vehicle(0)
	assert(game.job_call_driving_time == 0.0 and not game.job_call_offered,
		"A new vehicle must start with a fresh job call timer")
	assert(not game.phone.job_ringtone.playing, "Switching vehicles must stop the previous ringtone")
	game._change_mission_vehicle(game.FAMILY_ESTATE)
	game.measured_speed = 5.0
	game.job_call_driving_time = threshold - .01
	game.map_goal = start_position + Vector3.RIGHT * 50.0
	game._update_job_call(threshold)
	assert(not game.job_call_offered and game.job_call_driving_time == 0.0,
		"A navigation destination must clear the timer and suppress the job call")
	game.map_goal = Vector3.INF
	game._update_job_call(threshold - .01)
	assert(not game.job_call_offered and game.phone.messages.count(game.JOB_CALL_MESSAGE) == 0,
		"The job call must wait until the full driving interval has elapsed")
	var driving_time: float = game.job_call_driving_time
	game.measured_speed = 0.0
	game._process(step)
	assert(not game.job_call_offered and is_equal_approx(game.job_call_driving_time, driving_time))
	game.paused = true
	game._process(step)
	assert(not game.job_call_offered and is_equal_approx(game.job_call_driving_time, driving_time))
	game.paused = false
	game.phone.open_button.pressed.emit()
	game.measured_speed = 5.0
	game._update_job_call(1.0)
	assert(not game.job_call_offered and is_equal_approx(game.job_call_driving_time, driving_time))
	game.phone.open_button.pressed.emit()
	game.mouse_gas = true
	for frame in 40:
		game._process(step)
	game.mouse_gas = false
	assert(game.job_call_offered and game.free_drive and game.phone.job_ringtone.playing)
	assert(game.phone.unread == 1 and game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	assert(game.status_label.text == "Inkommande samtal. Öppna telefonen för att ta ett uppdrag.")
	game._update_job_call(threshold)
	assert(game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	game.paused = true
	assert(not game.phone.job_ringtone.playing and game.phone.unread == 1)
	game.paused = false
	assert(not game.phone.job_ringtone.playing and game.job_call_offered)
	game.phone.job_ringtone.play()
	game._request_quit()
	assert(paused and not game.phone.job_ringtone.playing and game.phone.unread == 1)
	game._cancel_quit()
	assert(not paused and not game.phone.job_ringtone.playing and game.job_call_offered)
	game.phone.job_ringtone.play()
	var town_map: Window = game.get_node("TownMap")
	var backdrop := game.ui.get_node("TownMapBackdrop") as TextureRect
	var was_disabled := root.disable_3d
	var cancel_route := town_map.find_child("CancelRoute", true, false) as Button
	game.map_button.pressed.emit()
	assert(not cancel_route.is_visible_in_tree())
	assert(town_map.visible and not game.phone.job_ringtone.playing)
	if town_map.is_embedded() and not was_disabled and backdrop.texture:
		assert(backdrop.is_visible_in_tree() and root.disable_3d)
		game.ui.hide()
		assert(not root.disable_3d)
		game.ui.show()
		assert(root.disable_3d)
	assert(game.message == game.JOB_CALL_MESSAGE)
	town_map.find_child("TownMapChart", true, false).picked.emit(2)
	assert(not town_map.visible and game.map_goal != Vector3.INF)
	assert(not backdrop.visible and root.disable_3d == was_disabled)
	assert(not game.phone.job_ringtone.playing and game.phone.unread == 1)
	assert(game.message_timer == 0.0 and game.job_call_driving_time == 0.0)
	assert(game.status_label.text != game.tr(game.JOB_CALL_MESSAGE))
	# A caller that already disabled 3D retains ownership after cancellation.
	root.disable_3d = true
	game.map_button.pressed.emit()
	assert(not backdrop.visible)
	assert(cancel_route.is_visible_in_tree())
	cancel_route.pressed.emit()
	assert(root.disable_3d)
	root.disable_3d = was_disabled
	assert(game.map_goal == Vector3.INF)
	game._update_job_call(threshold)
	assert(game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	# Exercise the separate cleanup path when the driver steps out.
	game.phone.job_ringtone.play()
	game.message = game.JOB_CALL_MESSAGE
	game.message_timer = 8.0
	game.walker.show()
	game._update_job_call(step)
	assert(not game.phone.job_ringtone.playing and game.phone.unread == 1)
	assert(game.message_timer == 0.0)
	game._refresh_status()
	assert(game.status_label.text != game.tr(game.JOB_CALL_MESSAGE))
	assert(game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	game.walker.hide()
	game.phone.open_button.pressed.emit()
	assert(not game.phone.job_ringtone.playing and game.phone.take_job.is_visible_in_tree())
	game.phone.take_job.pressed.emit()
	game._process(step)
	assert(not game.free_drive and not game.job_call_offered and not game.phone.current_job.is_empty())
	game.phone.open_button.pressed.emit()
	game.job_call_driving_time = threshold - .01
	game.measured_speed = 5.0
	game._update_job_call(step)
	assert(game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1 and game.job_call_driving_time == 0.0,
		"An active mission must suppress repeat calls")
	game.phone.job_ringtone.play()
	game._start_game()
	assert(game.free_drive and not game.job_call_offered and game.job_call_driving_time == 0.0)
	assert(not game.phone.job_ringtone.playing and game.phone.messages.count(game.JOB_CALL_MESSAGE) == 0)
	game.measured_speed = 5.0
	game._update_job_call(threshold - .01)
	assert(not game.job_call_offered)
	game._update_job_call(step)
	assert(game.job_call_offered and game.phone.job_ringtone.playing)
	assert(game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	game.mode = "complete"
	assert(not game.phone.job_ringtone.playing and game.message != game.JOB_CALL_MESSAGE)
	assert(game.phone.unread == 1 and game.phone.messages.count(game.JOB_CALL_MESSAGE) == 1)
	game.mode = "playing"
	game._save_checkpoint()
	game.mode = "menu"
	game.phone.job_ringtone.play()
	game._resume_road_checkpoint()
	assert(game.mode == "playing" and game.free_drive)
	assert(not game.phone.job_ringtone.playing and not game.job_call_offered)
	assert(game.job_call_driving_time == 0.0)
	game.measured_speed = 5.0
	game._update_job_call(step)
	assert(not game.job_call_offered and not game.phone.job_ringtone.playing)
	print("Timed job call, stationary/paused/phone suppression, Swedish HUD, ringtone and opt-in passed.")
	game._finish_quit(false)
