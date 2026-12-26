extends SceneTree
## Graphical capture smoke test. Pass an absolute output folder after --.

const Recorder := preload("res://scripts/gameplay_clip.gd")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(not args.is_empty() and args[0].is_absolute_path())
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	var tone := AudioStreamWAV.new()
	tone.format = AudioStreamWAV.FORMAT_16_BITS
	tone.mix_rate = 48000
	tone.loop_mode = AudioStreamWAV.LOOP_FORWARD
	tone.loop_end = 48000
	var pcm := PackedByteArray()
	pcm.resize(96000)
	for i in 48000:
		pcm.encode_s16(i * 2, roundi(sin(TAU * 440.0 * i / 48000.0) * 8000))
	tone.data = pcm
	var player := AudioStreamPlayer.new()
	player.stream = tone
	root.add_child(player)
	player.play()
	var results: Array[Dictionary] = []
	for automatic in [false, true]:
		var count := results.size()
		var recorder := Recorder.new()
		game.add_child(recorder)
		game.clip_recorder = recorder
		recorder.finished.connect(game._on_gameplay_clip_finished)
		recorder.finished.connect(func(result: Dictionary): results.append(result))
		var started := recorder.start(root, args[0])
		assert(started.ok)
		if automatic and "--real-deadline" in args:
			var limit := Time.get_ticks_usec() + 45000000
			while results.size() == count and Time.get_ticks_usec() < limit:
				await process_frame
			if results.size() == count or not results.back().ok or results.back().frames != Recorder.FPS * Recorder.MAX_SECONDS:
				push_error("The real-time recording deadline failed.")
				quit(1)
				return
			print("GAMEPLAY_CLIP_REAL_DEADLINE_PASS ", results.back())
			continue
		var deadline := Time.get_ticks_usec() + 15000000
		while recorder.scheduled == 0 and results.size() == count and Time.get_ticks_usec() < deadline:
			await process_frame
		if recorder.scheduled == 0:
			push_error("No video frame was captured.")
			quit(1)
			return
		var until := Time.get_ticks_usec() + 1000000
		while Time.get_ticks_usec() < until and results.size() == count:
			await process_frame
		if results.size() != count:
			push_error("Recording stopped early: %s" % str(results.back()))
			quit(1)
			return
		if automatic:
			recorder.started_usec = Time.get_ticks_usec() - 30000000
		else:
			var key := InputEventKey.new()
			key.keycode = KEY_F12
			key.ctrl_pressed = true
			key.pressed = true
			game._unhandled_key_input(key)
		while results.size() == count: await process_frame
		assert(results.back().ok)
		assert(results.back().frames > 0 and results.back().frames <= Recorder.FPS * Recorder.MAX_SECONDS)
		if automatic: assert(results.back().frames == Recorder.FPS * Recorder.MAX_SECONDS)
		print("GAMEPLAY_CLIP_RENDER_PASS automatic=", automatic, " result=", results.back())
	player.stop()
	game._finish_quit(false)
