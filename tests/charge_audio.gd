extends SceneTree

func _initialize() -> void:
	create_timer(80).timeout.connect(func(): quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.ELECTRIC_SEDAN)
	await game._start_game()
	game.set_process(false)
	game.free_drive = false
	game.mission_index = 0
	var audio = game.vehicle_audio
	game.ambulance.global_transform = Transform3D(Basis.IDENTITY, game.ELECTRIC_CHARGE_STOP)
	game.speed = 0
	game._update_arrival(.1)
	audio.update(game, .1)
	assert(not game.ev_charge_cable.visible and not audio.charger)
	game.ambulance.rotation.y = PI
	game._update_arrival(.1)
	audio.update(game, .1)
	assert(game.ev_charge_cable.visible and audio.charger.playing)
	assert(audio.charger.get_parent() == game.ev_charge_socket)
	assert(is_equal_approx(audio.charger.stream.get_length(), game.ELECTRIC_CHARGE_SECONDS))
	game.paused = true
	audio.update(game, .1)
	assert(not audio.charger.playing and not audio.disconnect_click)
	game.paused = false
	game._update_arrival(.2)
	audio.update(game, .2)
	assert(audio.charger.playing)
	game.speed = 1.0
	game._update_arrival(.1)
	audio.update(game, .1)
	assert(not audio.charger.playing and not game.ev_charge_cable.visible)
	var release: AudioStreamPlayer3D = audio.disconnect_click
	assert(release.playing and release.get_parent() == game.ev_charge_socket)
	release.stop()
	audio.update(game, .1)
	assert(not release.playing)
	game.speed = 0.0
	game._update_arrival(.1)
	audio.update(game, .1)
	game.speed = 1.0
	game._update_arrival(.1)
	audio.update(game, .1)
	assert(release.playing)
	game.speed = 0.0
	for tick in 41:
		game._update_arrival(.1)
		audio.update(game, .1)
		assert(not release.playing)
	assert(not game._electric_charge_active() and not audio.charger.playing)
	print("Charging socket audio passed alignment, pause, restart, interruption and completion.")
	game._finish_quit(false)
