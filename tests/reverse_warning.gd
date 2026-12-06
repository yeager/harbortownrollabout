extends SceneTree

const STEP := 1.0/60.0

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	var vehicles: Array[int] = [0, 2, game.RECOVERY, game.WHEEL_LOADER, game.FARM_TRACTOR,
		game.MOWER, game.REFUSE, game.TIPPER, game.BULLDOZER, game.PAVER, game.MIXER_TRUCK,
		game.VEHICLE_NAMES_ALL.size()] # Last entry is the tracked excavator.
	for index: int in vehicles:
		game.mode = "menu"
		game.vehicle_selector.get_child(index).pressed.emit()
		game.start_button.pressed.emit()
		game.traffic_data.clear()
		var actor: Node3D = game._player_actor()
		var start := actor.global_position
		Input.action_press("ui_down")
		for frame in range(35):
			game._process(STEP)
		Input.action_release("ui_down")
		var warning: AudioStreamPlayer3D = game.player_reverse_warning
		if actor.global_position.distance_to(start) < .05 or not is_instance_valid(warning) \
				or not warning.playing or warning.get_parent() != actor:
			fail("Expected a moving vehicle with a rear warning source at selector index %s" % index)
			return
		var rear_direction := -1.0 if game.operating_excavator else 1.0
		var sample := warning.stream as AudioStreamWAV
		if warning.position.z*rear_direction <= 0.0 or sample == null or sample.loop_mode != AudioStreamWAV.LOOP_FORWARD:
			fail("Expected a repeating sample at the rear of vehicle %s" % index)
			return
		game.paused = true
		game._process(STEP)
		if warning.playing:
			fail("The warning must stop while paused on vehicle %s" % index)
			return
		game.paused = false
		Input.action_press("ui_down")
		game._process(STEP)
		Input.action_release("ui_down")
		if not warning.playing:
			fail("The warning must resume with reverse movement on vehicle %s" % index)
			return
		game.speed = 0.0
		game.crawler_speed = 0.0
		game._process(STEP)
		if warning.playing:
			fail("The warning must stop once vehicle %s stands still" % index)
			return
	print("Reverse motion, rear warning source, stop, pause and resume verified on %d vehicles." % vehicles.size())
	game._finish_quit(false)

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)
