extends SceneTree

const GAME := preload("res://main.tscn")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := make_game()
	game._on_vehicle_selected(game.LADDER_TRUCK)
	game._start_game()
	var signals = game.street_signals
	var keys := {}
	for entry in signals.breakable_masts + signals.breakable_furniture:
		var key: Vector3i = signals._mast_checkpoint_key(entry.mast)
		assert(not keys.has(key), "Multiple breakable props share %s" % key)
		keys[key] = true
	var lamp: Dictionary = first_lamp(signals)
	var sign: Dictionary = first_sign(signals)
	var damaged := [lamp, sign, signals.breakable_masts[0]]
	for entry in damaged:
		var at: Vector3 = entry.bounds.get_center()
		at.y = entry.mast.global_position.y
		var forward := Vector3.RIGHT if entry == lamp else Vector3.FORWARD
		var approach := Transform3D(Basis.looking_at(forward), at - forward * 3.0)
		signals.strike_masts(approach, at, .24, .4, .45)
		assert(entry.get("broken", false) and not game.roadside_solids.has(entry.bounds))
		var sound: AudioStreamPlayer3D = signals.fall_sound
		assert(sound.playing and sound.global_position.distance_to(entry.mast.global_position) < 1.0)
		var expected := "sign" if entry == sign else "mast"
		assert(sound.stream.resource_path == "res://audio/" + expected + "_fall.wav")
		sound.stop()
		signals.strike_masts(approach, at, .24, .4, .45)
		assert(not sound.playing)
	var saved_damage: Dictionary = signals.damaged_furniture()
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = make_game()
	var resume := game.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null)
	resume.pressed.emit()
	signals = game.street_signals
	lamp = first_lamp(signals)
	sign = first_sign(signals)
	assert(signals.damaged_furniture() == saved_damage)
	assert(not signals.fall_sound or not signals.fall_sound.playing)
	for entry in [lamp, sign]:
		assert(entry.get("broken", false) and entry.mast.basis.y.dot(Vector3.UP) < .25)
		for support in entry.get("supports", [entry.bounds]):
			assert(not game.roadside_solids.has(support))
		for lens in entry.get("lamps", []):
			assert(not lens.visible)
	var traffic_head: Dictionary = signals.breakable_masts[0]
	assert(not traffic_head.get("broken", false) and game.roadside_solids.count(traffic_head.bounds) == 1)
	game.time_mode = 1
	game._update_daylight(0.0)
	assert(not lamp.lamps[0].visible)
	await capture(game, lamp.mast, "resumed-fallen-night")
	game.mode = "menu"
	game._start_game()
	assert(signals.damaged_furniture().is_empty())
	for entry in [lamp, sign]:
		assert(entry.mast.basis.y.dot(Vector3.UP) > .99)
		for support in entry.get("supports", [entry.bounds]):
			assert(game.roadside_solids.count(support) == 1)
	await capture(game, lamp.mast, "new-trip-upright-night")
	print("Road sign and street lamp restored fallen. The signal was repaired and a new trip reset both props.")
	game._finish_quit(false)

func capture(game: Node, mast: Node3D, name: String) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var output := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--images="):
			output = argument.trim_prefix("--images=")
	if output.is_empty():
		return
	assert(output.is_absolute_path() and DirAccess.make_dir_recursive_absolute(output) == OK)
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(1280, 800)
	game.camera.global_position = mast.global_position + Vector3(10, 6, 9)
	game.camera.look_at(mast.global_position + Vector3(1.8, 1, 0))
	for frame in 20:
		await process_frame
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(name + ".png")) == OK)

func first_lamp(signals: Node) -> Dictionary:
	for entry in signals.breakable_furniture:
		if entry.mast.name.begins_with("Breakable street lamp"):
			return entry
	return {}

func first_sign(signals: Node) -> Dictionary:
	for entry in signals.breakable_furniture:
		if entry.has("supports"):
			return entry
	return {}

func make_game() -> Node:
	var game := GAME.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	return game
