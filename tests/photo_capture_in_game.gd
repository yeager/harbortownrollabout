extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		quit(2)
		return
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output-dir="):
			output = argument.trim_prefix("--output-dir=")
	assert(output.is_absolute_path())
	assert(DirAccess.make_dir_recursive_absolute(output) == OK)
	var game := preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	for frame in 3:
		await RenderingServer.frame_post_draw
	var original: Transform3D = game.camera.global_transform
	var original_fov: float = game.camera.fov
	var baseline := root.get_texture().get_image()
	assert(baseline.save_png(output.path_join("normal.png")) == OK)
	var result: Dictionary = await game.photo_capture.capture(root, game.camera, game.ambulance, output)
	assert(result.ok, str(result.get("error", "Screenshot failed")))
	assert(FileAccess.file_exists(result.path))
	assert(game.camera.global_transform.is_equal_approx(original))
	assert(is_equal_approx(game.camera.fov, original_fov))
	var photo := Image.load_from_file(result.path)
	assert(photo.get_size() == baseline.get_size())
	assert(photo.get_data() != baseline.get_data(), "Photo view must differ from the normal camera")
	if "--test-key" in OS.get_cmdline_user_args():
		var folder: String = game.photo_capture.picture_folder()
		assert(folder.begins_with(output), "Use an isolated XDG pictures folder for this test")
		var before := DirAccess.get_files_at(folder).size() if DirAccess.dir_exists_absolute(folder) else 0
		var key := InputEventKey.new()
		key.keycode = KEY_F12
		key.shift_pressed = true
		key.pressed = true
		game._unhandled_key_input(key)
		for frame in 120:
			await RenderingServer.frame_post_draw
			if DirAccess.dir_exists_absolute(folder) and DirAccess.get_files_at(folder).size() > before:
				break
		assert(DirAccess.get_files_at(folder).size() == before + 1)
		assert(game.message.begins_with("Screenshot saved: "))
		assert(game.status_label.text == game.message, "The saved path must be visible in the HUD")
		assert(game.message.trim_prefix("Screenshot saved: ").begins_with(folder))
		assert(game.camera.global_transform.is_equal_approx(original))
	print("PASS in-game elevated screenshot and camera restoration: ", result.path)
	game._finish_quit(false)
