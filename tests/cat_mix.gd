extends SceneTree
## Measure the Swedish reunion dialogue and positional purr through the game buses.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	TranslationServer.set_locale("sv")
	game.walker.show()
	game.walker.position = game.cat_owner.position
	game.lost_cat.position = game.walker.position + Vector3.RIGHT
	game.listener.reparent(game.walker, false)
	game.listener.position = Vector3.UP * 1.6
	game.listener.make_current()
	game.cat_quest = game.FootQuest.RETURNING
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	await create_timer(.3).timeout
	var taps := {}
	for bus in ["Speech", "Traffic and radio", "Master"]:
		var tap := AudioEffectCapture.new()
		tap.buffer_length = 6.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), tap)
		taps[bus] = tap
	game._update_cat_quest(.016)
	var valid: bool = game.cat_purr.playing and game.greeting_voice.playing
	valid = valid and game.greeting_voice.stream.resource_path.ends_with("/sv_cat_returned.wav")
	await create_timer(3.6).timeout
	var levels := {}
	for bus in taps:
		var tap: AudioEffectCapture = taps[bus]
		var frames := tap.get_buffer(tap.get_frames_available())
		var index := AudioServer.get_bus_index(bus)
		AudioServer.remove_bus_effect(index, AudioServer.get_bus_effect_count(index) - 1)
		var count := mini(frames.size(), roundi(AudioServer.get_mix_rate() * 2))
		var energy := 0.0
		var peak := 0.0
		for i in frames.size():
			if i < count:
				energy += frames[i].length_squared() * .5
			peak = maxf(peak, maxf(absf(frames[i].x), absf(frames[i].y)))
		levels[bus] = linear_to_db(sqrt(energy / maxi(1, count)))
		print(bus, " RMS during purr ", levels[bus], " peak ", linear_to_db(peak))
		valid = valid and count > 0 and peak < 1 and peak > .001
		if bus == "Master" and "--save-preview" in OS.get_cmdline_user_args():
			valid = valid and preload("res://tests/audio_preview.gd").save(frames, "user://reunion.wav") == OK
	var margin: float = levels.Speech - levels["Traffic and radio"]
	print("Speech margin ", margin)
	game._finish_quit(false, int(not valid or margin < 8 or margin > 22))
