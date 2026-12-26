extends SceneTree
## Measure held-view recording overhead on a graphical renderer.
## Pass an absolute output folder after --. This is not a driving FPS benchmark.

const Recorder := preload("res://scripts/gameplay_clip.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(DisplayServer.get_name() != "headless" and not args.is_empty() and args[0].is_absolute_path())
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.time_mode = 0
	game._update_daylight(0)
	for frame in 20: await RenderingServer.frame_post_draw
	for block in 4:
		var active := block in [1, 2]
		var recorder: Node
		var results: Array[Dictionary] = []
		if active:
			recorder = Recorder.new()
			root.add_child(recorder)
			recorder.finished.connect(func(result: Dictionary): results.append(result))
			assert(recorder.start(root, args[0]).ok)
		for frame in 20: await RenderingServer.frame_post_draw
		var samples: Array[float] = []
		var previous := Time.get_ticks_usec()
		for frame in 90:
			await RenderingServer.frame_post_draw
			var now := Time.get_ticks_usec()
			samples.append((now - previous) / 1000.0)
			previous = now
		if active:
			recorder.stop()
			while results.is_empty(): await process_frame
			assert(results[0].ok)
			recorder.queue_free()
		samples.sort()
		print("CLIP_BENCH block=", block, " recording=", active, " median_ms=",
			(samples[44] + samples[45]) * .5, " p95_ms=", samples[85])
	game._finish_quit(false)
