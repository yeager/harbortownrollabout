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
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	assert(path.text == "performance-capture.csv")
	assert(path.tooltip_text == ProjectSettings.globalize_path(game.performance_capture.OUTPUT_PATH))
	for i in 3:
		await process_frame
	assert(game.performance_capture.rows.is_empty())
	game._toggle_pause()
	assert(not game.paused)
	for i in 24:
		await process_frame
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	var file := FileAccess.open("user://performance-capture.csv", FileAccess.READ)
	assert(file != null)
	var content := file.get_as_text()
	assert(content.contains("# Game version:") and content.contains("frame_ms,render_cpu_ms"))
	assert(content.contains("# Processor:") and content.contains("Logical processors: %d" % OS.get_processor_count()))
	assert(content.contains("# System:") and content.contains("Architecture: " + Engine.get_architecture_name()))
	assert(content.contains("# Engine build:") and content.contains(Engine.get_version_info().get("hash", "Unknown")))
	assert(content.contains("# Graphics memory: starting bytes textures="))
	assert(content.contains("shutdown bytes textures=") and content.contains("not driver residency"))
	var columns := 0
	var samples := 0
	var drew := false
	for line in content.split("\n", false):
		if line.begins_with("#"):
			continue
		var fields := line.split(",")
		if fields[0] == "frame_ms":
			assert(fields[-1] == "render_server_span_ms")
			columns = fields.size()
			continue
		assert(fields.size() == columns and fields[-1].is_valid_float())
		assert(fields[1].is_valid_float() and fields[2].is_valid_float())
		assert(fields[1].to_float() >= 0.0 and fields[2].to_float() >= 0.0)
		drew = drew or fields[-1].to_float() > 0.0
		samples += 1
	assert(samples > 0)
	if DisplayServer.get_name() != "headless":
		assert(drew)
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	print("Settings performance capture: button, path, focused gameplay rows, saved CSV and repeat recording passed")
	game._finish_quit(false)
