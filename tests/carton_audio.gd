extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game._change_seat()
	game.sound_on = false
	game.walker.position = game.courier.position
	game._update_courier_delivery()
	assert(not game.courier_sound.playing)
	game.shops.inside = 4
	game.walker.position = game.courier_parcel.position
	game._update_courier_delivery()
	assert(game.courier_sound.playing and game.courier_sound.stream == preload("res://audio/carton_pickup.wav"))
	assert(game.courier_sound.global_position == game.courier_parcel.global_position)
	game.shops.inside = -1
	game.walker.position = game.courier.position
	game._update_courier_delivery()
	assert(game.courier_sound.playing and game.courier_sound.stream == preload("res://audio/parcel_drop.wav"))
	game.courier_sound.stop()
	game._place_courier_parcel()
	assert(not game.courier_sound.playing)
	game.walker.position = game.cake_box.position
	game._update_birthday_delivery(.016)
	assert(game.cake_sound.playing and game.cake_sound.pitch_scale > 1.0)
	game.walker.position = game.birthday_host.position
	game._update_birthday_delivery(.016)
	assert(game.cake_sound.playing and game.cake_sound.stream == preload("res://audio/cake_lid.wav"))
	assert(game.cake_sound.global_position == game.cake_box.global_position)
	assert(game.cake_sound.pitch_scale == 1.0 and game.cake_sound.stream.get_length() > 1.95 / 1.6)
	game._toggle_pause()
	assert(game.cake_sound.stream_paused or (not game.cake_sound.playing and game.cake_sound in game.pending_work_audio))
	game._toggle_pause()
	assert(game.cake_sound.playing and not game.cake_sound.stream_paused)
	game.set_process(false)
	await physics_frame
	await physics_frame
	game._update_birthday_delivery(.5)
	game._toggle_pause()
	assert(game.cake_sound.stream_paused)
	game._toggle_pause()
	assert(not game.cake_sound.stream_paused)
	game.cake_sound.stop()
	for frame in 90:
		game._update_birthday_delivery(1.0/60)
	assert(is_equal_approx(game.cake_lid.rotation.x, 1.95) and not game.cake_sound.playing)
	print("PASS: parcel and birthday box pickup, delivery, pause and lid motion")
	game._finish_quit(false)
