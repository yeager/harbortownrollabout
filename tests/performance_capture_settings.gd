extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._start_game()
	for i in 12:
		await process_frame
	game._toggle_pause()
	assert(game.paused)
	var button := game.find_child("RecordPerformanceLog", true, false) as Button
	var path := game.find_child("PerformanceLogPath", true, false) as Label
	assert(button != null and path != null and not button.disabled)
	assert(button.text == game.tr("Record 30-second performance log"))
	var folder_button := game.find_child("OpenPerformanceLogFolder", true, false) as Button
	assert(folder_button != null and not folder_button.disabled)
	assert(folder_button.tooltip_text == ProjectSettings.globalize_path("user://"))
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	var output_path := ProjectSettings.globalize_path(game.performance_capture.OUTPUT_PATH)
	assert(path.text == game.tr("Recording starts when you drive. Log file: %s") % output_path)
	assert(path.tooltip_text == output_path)
	assert(FileAccess.file_exists(game.performance_capture.OUTPUT_PATH))
	assert(FileAccess.get_file_as_string(game.performance_capture.OUTPUT_PATH).begins_with("# Waiting for unpaused gameplay."))
	for i in 3:
		await process_frame
	assert(game.performance_capture.rows.is_empty())
	game._toggle_pause()
	assert(not game.paused)
	for i in 12:
		await process_frame
	var capture = game.performance_capture
	if "--capture-images" in OS.get_cmdline_user_args():
		assert(capture.capture_images)
		for i in 55:
			await process_frame
		assert(capture.images.size() == 48)
		assert(capture.images.keys()[0] == capture.rows.size() - 47)
		assert(capture.images[capture.rows.size()].get_size() == Vector2i(480, 300))
	else:
		assert(capture.images.is_empty())
	# Force a real scale adjustment before the next capture callback.
	var quality = game.graphics_quality
	quality.select("adaptive_resolution", 1)
	quality.select("render_scale", 85)
	Engine.max_fps = 60
	var transition := "--transition" in OS.get_cmdline_user_args()
	if transition:
		quality.apply_viewport(root)
		var baseline: int = capture.sampled_usec
		while capture.sampled_usec - baseline < 1200000:
			await process_frame
	var initial_count: int = quality.adaptive_change_count
	for i in 120:
		quality.update_adaptive_resolution(root, .025, true, 130)
	assert(quality.adaptive_change_count == initial_count + 1)
	var expected_row: int = capture.rows.size() + 2
	await process_frame
	assert(capture.adaptive_events.is_empty())
	await process_frame
	assert(capture.adaptive_events.size() == 1)
	var event_prefix := "# Adaptive graphics at data row %d | Count %d -> %d | Scale 0.75" % [
		expected_row, initial_count, initial_count + 1]
	if transition:
		var adjusted: int = capture.sampled_usec
		while capture.sampled_usec - adjusted < 1200000:
			await process_frame
	var segment := 1
	for action in ["quit", "pause", "focus"]:
		game.graphics_quality.sample_adaptive_frame(root, true, 1000000)
		game.graphics_quality.sample_adaptive_frame(root, true, 1500000)
		assert(capture.previous_tick > 0)
		var total: int = capture.sampled_usec
		var count: int = capture.rows.size()
		match action:
			"quit":
				game._request_quit()
				game._cancel_quit()
			"pause":
				game._toggle_pause()
				game._toggle_pause()
			"focus":
				game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				assert(game.paused)
				game._toggle_pause()
		if capture.previous_tick != 0 or game.graphics_quality.last_frame_usec != -1:
			printerr("Frame timing spans interruption ", action)
			game._finish_quit(false, 1)
			return
		await process_frame
		assert(capture.sampled_usec == total and capture.rows.size() == count)
		await process_frame
		assert(capture.rows.size() == count + 1)
		segment += 1
		assert(capture.rows[-1].split(",")[-2].to_int() == segment)
	for i in 12:
		await process_frame
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	var saved_rows: int = path.get_meta("capture_frames")
	assert(saved_rows > 0)
	assert(path.text == game.tr("Saved %d gameplay frames: %s") % [saved_rows, output_path])
	var file := FileAccess.open("user://performance-capture.csv", FileAccess.READ)
	assert(file != null)
	var content := file.get_as_text()
	if transition:
		var snapshot := FileAccess.open("user://transition.csv", FileAccess.WRITE)
		snapshot.store_string(content)
		snapshot.close()
	assert(content.contains("# Game version:") and content.contains("frame_ms,render_cpu_ms"))
	assert(not content.contains("# Launch timing:")) # Direct scene loads bypass the splash.
	assert(content.contains("# Focused stalls:"))
	assert(content.contains("First gameplay interval:"))
	assert(content.contains("# Focused frame budget:"))
	assert(content.count(event_prefix) == 1)
	var labels := preload("res://scripts/performance_capture.gd").CSV_HEADER.split(",")
	assert(content.contains("# Processor:") and content.contains("Logical processors: %d" % OS.get_processor_count()))
	assert(content.contains("# System:") and content.contains("Architecture: " + Engine.get_architecture_name()))
	assert(content.contains("# Engine build:") and content.contains(Engine.get_version_info().get("hash", "Unknown")))
	assert(content.contains("# Graphics memory: starting bytes textures="))
	assert(content.contains("approximately one-second window") and content.contains("not CPU utilization"))
	assert(content.contains("shutdown bytes textures=") and content.contains("not driver residency"))
	var columns := 0
	var engine_peak_column := -1
	var samples := 0
	var drew := false
	for line in content.split("\n", false):
		if line.begins_with("#"):
			continue
		var fields := line.split(",")
		if fields[0] == "frame_ms":
			assert(fields[-1] == "render_server_span_ms")
			engine_peak_column = fields.find("engine_process_peak_ms")
			assert(engine_peak_column >= 0)
			columns = fields.size()
			continue
		assert(fields.size() == columns and fields[-1].is_valid_float())
		assert(fields[labels.find("game_update_ms")].to_float() <= fields[0].to_float())
		assert(fields[engine_peak_column].is_valid_float() and fields[engine_peak_column].to_float() >= 0.0)
		assert(fields[1].is_valid_float() and fields[2].is_valid_float())
		assert(fields[1].to_float() >= 0.0 and fields[2].to_float() >= 0.0)
		drew = drew or fields[-1].to_float() > 0.0
		samples += 1
		if samples == expected_row:
			assert(fields[labels.find("scale_3d")] == "0.75")
			assert(fields[labels.find("adaptive_changes_total")].to_int() == initial_count + 1)
	assert(samples > 0)
	assert(content.contains("gameplay_segment,render_server_span_ms"))
	if DisplayServer.get_name() != "headless":
		assert(drew)
	game.launch_timing = "Menu 250.00 ms"
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	for i in 4:
		await process_frame
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	var repeated := FileAccess.get_file_as_string("user://performance-capture.csv")
	assert(repeated.count("# Launch timing: Menu 250.00 ms") == 1)
	game._toggle_pause()
	button.pressed.emit()
	assert(game.performance_capture.rows.is_empty())
	game.performance_capture.queue_free()
	await process_frame
	assert(path.text == game.tr("No gameplay frames recorded. Start driving and try again. File: %s") % output_path)
	assert(FileAccess.get_file_as_string("user://performance-capture.csv").begins_with("# Waiting for unpaused gameplay."))
	print("Settings performance capture: button, path, focused gameplay rows, saved CSV and repeat recording passed")
	game._finish_quit(false)
