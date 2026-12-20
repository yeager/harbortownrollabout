extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var capture = load("res://scripts/performance_capture.gd").new()
	root.add_child(capture)
	capture.set_process(false)
	assert(capture.output_ready and capture.save_error.is_empty())
	var capture_path: String = capture.OUTPUT_PATH
	var path := ProjectSettings.globalize_path(capture_path)
	assert(path.is_absolute_path())
	assert(FileAccess.file_exists(capture_path))
	assert(FileAccess.get_file_as_string(capture_path).begins_with("# Waiting for unpaused gameplay."))
	capture.queue_free()
	await process_frame
	assert(FileAccess.file_exists(capture_path))
	print("Performance capture file created: ", path)
	quit()
