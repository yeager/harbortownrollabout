extends SceneTree
## Compare the same player ladder with individual and instanced bars.
## Use a fresh profile, --fixed-fps 60, and optionally -- --reverse.

const FRAMES := 48
const OFFSETS := [Vector3(5, 3.8, 11), Vector3(-8, 2, -6)]

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name() == "headless":
		printerr("The ladder replay requires a graphical renderer.")
		quit(1)
		return
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.grab_focus()
	root.disable_3d = true
	root.add_child(game)
	await game._start_game()
	game.process_mode = Node.PROCESS_MODE_DISABLED
	game.ui.hide()
	game.paused = true
	game.hide()
	var actor: Node3D = game.ambulance
	game.show()
	game.time_mode = 0
	game._update_daylight(0)
	game.graphics_quality.select("adaptive_resolution", 0)
	root.disable_3d = false
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.vehicle_selector.get_child(game._road_card(game.LADDER_TRUCK)).pressed.emit()
	var job = game.pancake_rescue
	var groups: Array = game.vehicle_model.get_meta(job.ROAD_GROUPS, [])
	assert(groups.size() == 2)
	for frame in 32:
		await RenderingServer.frame_post_draw
	var start := actor.global_transform
	var order := [false, true, true, false, true, false, false, true]
	if "--reverse" in OS.get_cmdline_user_args():
		order.reverse()
	var captures := {}
	for view in OFFSETS.size():
		var target := start * Vector3(0, 1.8, 0)
		game.camera.set_perspective(46, .1, 65)
		game.camera.look_at_from_position(target + start.basis * OFFSETS[view], target)
		for block in 6 * order.size():
			var grouped: bool = order[block % order.size()]
			job.set_stowed_groups(game.vehicle_model, grouped)
			actor.global_transform = start
			for i in 12:
				await RenderingServer.frame_post_draw
			var key := "%d-%d" % [view, int(grouped)]
			if not captures.has(key):
				captures[key] = [root.get_texture().get_image()]
			var stamp := Time.get_ticks_usec()
			var draws := 0
			for step in FRAMES:
				actor.global_transform = start * Transform3D(Basis(Vector3.UP, step * .003), Vector3(0, 0, -step * .022))
				await RenderingServer.frame_post_draw
				draws += RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)
			var mean_ms := (Time.get_ticks_usec() - stamp) / (1000.0 * FRAMES)
			if captures[key].size() == 1:
				captures[key].append(root.get_texture().get_image())
			assert(DisplayServer.window_is_focused())
			print("SITE ", view, " ", int(grouped), " ", mean_ms, " ", draws)
		for pose in 2:
			var original: Image = captures["%d-0" % view][pose]
			var grouped_image: Image = captures["%d-1" % view][pose]
			assert(original.get_data() == grouped_image.get_data(), "Ladder replay image mismatch")
	game._finish_quit(false)
