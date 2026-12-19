extends SceneTree

func _initialize() -> void:
	create_timer(80).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	var tram = game.tram
	var voice = game.transit_voice
	tram.stop_at_station(0)
	tram.dwell = 0
	tram.velocity = 3
	game._update_transit_voice()
	assert(not voice.playing)
	game.tram_mode = 1
	var index := 0
	for locale in ["sv_SE", "de", "fr", "en", "es", "nb_NO", "fi"]:
		TranslationServer.set_locale(locale)
		tram.stop_at_station(index % 4)
		game._update_transit_voice()
		assert(not voice.playing)
		tram.dwell = 0
		game._update_transit_voice()
		assert(not voice.playing)
		tram.velocity = 3
		game._update_transit_voice()
		assert(voice.playing and voice.bus == &"Speech")
		var sequence = voice.stream
		assert(sequence.get_list_stream(0).resource_path.ends_with(locale.left(2) + "_tram_next.ogg"))
		assert(sequence.get_list_stream(1).resource_path.ends_with("sv_tram_stop_%d.ogg" % ((index + 1) % 4)))
		game.paused = true
		assert(voice.stream_paused)
		game.paused = false
		assert(not voice.stream_paused)
		game._update_transit_voice()
		assert(voice.stream == sequence)
		if index == 0:
			await voice.finished
			game._update_transit_voice()
			assert(not voice.playing)
		index += 1
	game.tram_mode = 0
	assert(not voice.playing)
	game.tram_mode = 2
	game._update_transit_voice()
	assert(voice.playing)
	game.mode = "menu"
	game._update_transit_voice()
	assert(not voice.playing and game.announced_stop == -1)
	print("Tram announcements passed all stops, locales, pause, replay prevention and exit")
	game._finish_quit(false)
