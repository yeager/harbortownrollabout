extends SceneTree

# Use an external timeout to catch a blocked join during shutdown.
func _initialize() -> void:
	if "--manual-close" in OS.get_cmdline_user_args():
		auto_accept_quit = false
	change_scene_to_file("res://branding/splash.tscn")
	_check.call_deferred()

func _check() -> void:
	while not current_scene:
		await process_frame
	var splash := current_scene
	var original_quit := auto_accept_quit
	while not splash.city_load or not root.close_requested.is_connected(splash.city_load._close_during_load):
		if splash.game:
			printerr("No background load observed")
			quit(1)
			return
		await process_frame
	if "--capture-loading" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://loading.png")
	var worker: Thread = splash.city_load.worker
	var active: bool = worker.is_alive() and splash.progress_bar.indeterminate
	if not active or auto_accept_quit:
		printerr("No active load or close handler")
		quit(1)
		return
	if "--reload-splash" in OS.get_cmdline_user_args():
		var previous := splash
		if reload_current_scene() != OK:
			quit(1)
			return
		await scene_changed
		splash = current_scene
		while not splash.city_load and worker.is_alive():
			await process_frame
		var shared: bool = splash.city_load and splash.city_load.worker == worker
		print("Previous splash freed=", not is_instance_valid(previous), " worker reused=", shared)
		if is_instance_valid(previous) or not shared:
			quit(1)
			return
	if "--remove-splash" in OS.get_cmdline_user_args():
		var loader: Node = splash.city_load
		splash.queue_free()
		await process_frame
		while worker.is_alive():
			await process_frame
		var deadline := Time.get_ticks_msec() + 3000
		while worker.is_started() and Time.get_ticks_msec() < deadline:
			await process_frame
		await process_frame
		var restored := auto_accept_quit == original_quit
		var released := not is_instance_valid(loader)
		print("Splash freed=", not is_instance_valid(splash), " joined=", not worker.is_started(), " restored=", restored, " loader freed=", released)
		var passed := not is_instance_valid(splash) and not worker.is_started() and restored and released
		quit(0 if passed else 1)
		return
	splash.tree_exiting.connect(func():
		print("Worker joined=", not worker.is_started())
		assert(not worker.is_started()))
	root.close_requested.emit()
	print("Loading during close=", active, " close pending=", splash.city_load.close_pending)
	if not splash.city_load.close_pending:
		quit(1)
