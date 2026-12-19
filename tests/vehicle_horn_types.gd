extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start_button.pressed.emit()
	var bells := {}
	for item in game.traffic_data:
		if item.has("scooter"):
			bells.scooter = item.horn.stream
		elif item.get("pedals") != null:
			bells.bicycle = item.horn.stream
	assert(bells.size() == 2)
	for kind in bells:
		var sound: AudioStreamWAV = bells[kind]
		assert(sound.resource_path == "res://audio/horn_%s.wav" % kind)
		var player := sound.instantiate_playback()
		player.start()
		var signal_frames := player.mix_audio(AudioServer.get_mix_rate() / float(sound.mix_rate), sound.mix_rate / 4)
		player.stop()
		# Compare equal windows on either side of the bicycle's second strike.
		var before := 0.0
		var after := 0.0
		var ms := sound.mix_rate / 1000
		for i in range(40 * ms):
			before += signal_frames[120 * ms + i].length_squared()
			after += signal_frames[180 * ms + i].length_squared()
		assert(before > 0.0)
		assert(after > 1.5 * before if kind == "bicycle" else after < .7 * before)
	var voices: Array[String] = []
	for pair in [[game.ICE_CREAM,"icecream"],[game.MONSTER_TRUCK,"monster"],[game.FOORD_T,"vintage_car"],[game.WILLIS_JIP,"classic_jeep"],[game.CONTINENTALE,"luxury_car"],[game.DAM_PICKUP,"pickup"],[game.HUNTSMAN,"atv"],[game.MOWER,"mower"],[game.HOOKLIFT_TRUCK,"hooklift_truck"],[game.HEAVY_RECOVERY,"heavy_recovery"],[game.RECOVERY,"recovery"],[game.SHOPPER,"shopping_trike"],[game.SYBERTRAK,"electric_pickup"],[game.ELECTRIC_SEDAN,"electric_sedan"]]:
		game.vehicle_index=pair[0]
		game.horn.stop()
		game._honk()
		assert(game.horn.playing)
		assert(game.horn.stream.resource_path=="res://audio/horn_"+pair[1]+".wav")
		assert(game.horn.stream.resource_path not in voices)
		voices.append(game.horn.stream.resource_path)
	game.boating=true
	for police in [false,true]:
		game.police_boating=police
		game.horn.stop()
		game._honk()
		assert(game.horn.playing)
		assert(game.horn.stream.resource_path.ends_with("horn_police_boat.wav" if police else "horn_motorboat.wav"))
	game.horn.stop()
	game.boating = false
	game.tram_mode = 1
	game._honk()
	assert(not game.horn.playing)
	game.tram_mode = 2
	game._honk()
	assert(game.horn.playing and game.horn.stream.resource_path == "res://audio/horn_tram.wav")
	var bell := game.horn.stream as AudioStreamWAV
	var playback := bell.instantiate_playback()
	playback.start()
	var rate := bell.mix_rate
	var frames := playback.mix_audio(AudioServer.get_mix_rate() / float(rate), rate)
	# The first strike should still ring as the second hammer hits at 240 ms.
	var strike := roundi(.24 * rate)
	assert(frames.size() == rate)
	var ringing := 0.0
	for i in range(strike, strike + rate / 1000):
		ringing += frames[i].x * frames[i].x
	assert(sqrt(ringing / (rate / 1000)) > .025)
	var second_peak := 0.0
	for i in range(strike, strike + rate / 20):
		second_peak = maxf(second_peak, absf(frames[i].x))
	assert(second_peak > .25)
	playback.stop()
	game.horn.stop()
	game.paused=true
	game._honk()
	assert(not game.horn.playing)
	print("PASS: fourteen distinct road horn types, separate police/outboard boat horns, driver-only tram double bell and pause guard")
	game._finish_quit(false)
