extends SceneTree
## Verify the impact precedes dialogue on the actual output bus in each locale.

func _initialize() -> void:
	run.call_deferred()

func onset(frames: PackedVector2Array, threshold: float) -> float:
	for i in frames.size():
		if frames[i].length() > threshold:
			return i / AudioServer.get_mix_rate()
	return -1.0

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.walker.show()
	game.listener.reparent(game.walker, false)
	game.listener.position = Vector3.UP * 1.5
	game.listener.make_current()
	game.walker.global_position = game.boutique_owner.global_position + Vector3.FORWARD * 1.6
	game.shops.inside = 5
	for kind in ["AudioStreamPlayer", "AudioStreamPlayer3D", "AudioStreamPlayer2D"]:
		for player in game.find_children("*", kind, true, false):
			player.stop()
	var taps := {}
	for bus in ["Speech", "Traffic and radio", "Master"]:
		var tap := AudioEffectCapture.new()
		tap.buffer_length = 5.0
		AudioServer.add_bus_effect(AudioServer.get_bus_index(bus), tap)
		taps[bus] = tap
	var ok := true
	for locale in ["sv", "en", "de", "fi", "nb", "fr", "es"]:
		# A live bubble replays its previous line on language changes.
		game.bubble_time = 0.0
		game.greeting_voice.stop()
		TranslationServer.set_locale(locale)
		game.figurine_stage = game.FootQuest.RETURNING
		game._place_lost_figurine()
		await create_timer(.4).timeout
		for tap in taps.values():
			tap.clear_buffer()
		game._update_lost_figurine()
		var voice: AudioStreamPlayer = game.greeting_voice
		var valid: bool = voice.playing and voice.stream.resource_path.ends_with("/" + locale + "_figurine_returned.wav")
		await create_timer(voice.stream.get_length() + .2).timeout
		var starts := {}
		for bus in taps:
			var tap: AudioEffectCapture = taps[bus]
			var frames := tap.get_buffer(tap.get_frames_available())
			starts[bus] = onset(frames, .025)
			valid = valid and starts[bus] >= 0.0 and tap.get_discarded_frames() == 0
			if bus == "Master":
				for frame in frames:
					valid = valid and absf(frame.x) < 1 and absf(frame.y) < 1
				if locale == "sv" and "--save-preview" in OS.get_cmdline_user_args():
					valid = valid and preload("res://tests/audio_preview.gd").save(frames, "user://rabbit.wav") == OK
		print(locale, " onsets in seconds ", starts)
		ok = ok and valid and starts.Speech - starts.Master > .10 and absf(starts.Master - starts["Traffic and radio"]) < .04
	game._finish_quit(false, 0 if ok else 1)
