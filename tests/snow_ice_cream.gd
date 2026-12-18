extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.ICE_CREAM)
	game._start_game()
	game.set_process(false)
	var cue: AudioStreamPlayer = game.shops.till_sound
	var customer = game.snow_ice_cream
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(customer.active and game.phone.current_job == customer.DIRECTIONS)
	game.ambulance.position = customer.STOP - Vector3.RIGHT * 18
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	game._serve_snow_ice_cream(false)
	assert(customer.scoops == 0 and not cue.playing)
	game.ambulance.position = customer.STOP
	game.speed = 1.0
	game._serve_snow_ice_cream(false)
	assert(customer.scoops == 0 and not cue.playing)
	game.speed = 0.0
	game._refresh_status()
	assert(game.phone.town_activity.visible and game.phone.town_activity_alternative.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity_alternative.pressed.emit()
	assert(customer.moustache.visible and customer.scoops == 0)
	assert(game.phone.messages.front() == customer.PINK)
	assert(cue.playing and cue.stream.resource_path == "res://audio/shop_splat.wav")
	var previous := 0.0
	for scoop in 3:
		cue.stop()
		game.phone.town_activity.pressed.emit()
		assert(customer.servings[scoop].visible)
		assert(cue.playing and cue.stream == game.shops.SCOOP and cue.pitch_scale > previous)
		previous = cue.pitch_scale
	assert(not customer.active and customer.scoops == 3)
	assert(game.phone.messages.front() == customer.DONE)
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		if game.phone.handset.visible:
			game.phone.toggle()
		game.camera.position = customer.position + Vector3(2.0, 2.0, -3.1)
		game.camera.look_at(customer.position + Vector3.UP * 1.25)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/snow-ice-cream.jpg")
	game.phone.town_activity.pressed.emit()
	assert(customer.active and customer.scoops == 0 and not customer.moustache.visible)
	print("Snowman: job, arrows, stopped guard, strawberry reaction, three scoops and replay verified.")
	game._finish_quit(false)
