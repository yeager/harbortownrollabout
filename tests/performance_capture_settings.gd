extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var button := game.find_child("RecordPerformanceLog", true, false) as Button
	var path := game.find_child("PerformanceLogPath", true, false) as Label
	assert(button != null and path != null and not button.disabled)
	assert(button.text == game.tr("Record 30-second performance log"))
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	assert(path.text == "performance-capture.csv")
	assert(path.tooltip_text == ProjectSettings.globalize_path(game.performance_capture.OUTPUT_PATH))
	game.mode = "playing"
	game.paused = false
	for i in 4:
		await process_frame
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	var file := FileAccess.open("user://performance-capture.csv", FileAccess.READ)
	assert(file != null)
	var content := file.get_as_text()
	assert(content.contains("# Game version:") and content.contains("frame_ms,render_cpu_ms"))
	assert(content.split("\n").size() > 15)
	button.pressed.emit()
	assert(button.disabled and is_instance_valid(game.performance_capture))
	game.performance_capture.queue_free()
	await process_frame
	assert(not button.disabled and game.performance_capture == null)
	print("Settings performance capture: button, path, focused gameplay rows, saved CSV and repeat recording passed")
	game._finish_quit(false)
