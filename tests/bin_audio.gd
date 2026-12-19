extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.vehicle_selector.get_child(game.REFUSE).pressed.emit()
	await game._start_game()
	var sound: AudioStreamPlayer3D = game.refuse_contents
	var lid: AudioStreamPlayer3D = game.refuse_lid
	var valid := true
	for i in 3:
		var bin: Node3D = game.villa_refuse_bins[i]
		game._empty_refuse_bin(bin)
		var lift: Tween = game.refuse_lift
		lift.custom_step(1.05)
		valid = valid and game.refuse_pump.playing and not sound.playing
		lift.custom_step(.2)
		if i == 0:
			game._toggle_pause()
			await physics_frame
			await physics_frame
			valid = valid and not sound.playing and not game.refuse_pump.playing
			game._toggle_pause()
		await physics_frame
		await physics_frame
		var material: String = ["paper", "plastic", "glass"][i]
		print(material, " ", sound.stream.resource_path)
		valid = valid and sound.playing and sound.stream.resource_path.ends_with("bin_" + material + ".wav")
		valid = valid and sound.global_position.is_equal_approx(game.refuse_pump.global_position)
		game._toggle_pause()
		valid = valid and sound.stream_paused and not lift.is_running()
		game._toggle_pause()
		valid = valid and not sound.stream_paused and lift.is_running()
		valid = valid and not lid.playing
		lift.custom_step(.45)
		valid = valid and lid.playing and bin.get_node("LidHinge").rotation.x == 0.0
		valid = valid and lid.global_position.is_equal_approx(bin.get_node("LidHinge").global_position)
		await physics_frame
		await physics_frame
		game._toggle_pause()
		valid = valid and lid.stream_paused
		game._toggle_pause()
		valid = valid and not lid.stream_paused
		lid.stop()
		lift.custom_step(2.0)
		valid = valid and not lid.playing
		sound.stop()
	print("Recycling sounds ", valid)
	game._finish_quit(false, int(not valid))
