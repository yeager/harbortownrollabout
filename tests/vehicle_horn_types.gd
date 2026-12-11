extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game=load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.start_button.pressed.emit()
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
	game.paused=true
	game._honk()
	assert(not game.horn.playing)
	print("PASS: fourteen distinct road horn types, separate police/outboard boat horns and pause guard")
	game._finish_quit(false)
