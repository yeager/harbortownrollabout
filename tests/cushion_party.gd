extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game._on_vehicle_selected(game.MONSTER_TRUCK)
	game._start_game()
	game._refresh_dispatch()
	var party = game.cushion_party
	if not game.phone.town_activity.visible:
		printerr("Cushion party missing from phone")
		quit(1)
		return
	game.phone.town_activity.pressed.emit()
	game.sound_on = false
	var hits := 0
	Input.action_press("ui_up", .5)
	for frame in 900:
		var previous: Vector3 = game.ambulance.global_position
		game._drive(1.0 / 60)
		party.advance(game, 1.0 / 60, previous)
		for index in party.row_hits.size():
			var hit: AudioStreamPlayer3D = party.row_hits[index]
			if hit.playing:
				assert(index == hits and hit.position.x == party.ROWS[index])
				assert(hit.volume_db >= -18 and hit.volume_db <= -8)
				hit.stop()
				hits += 1
		assert(hits == party.rows_hit)
		if not party.active:
			break
	Input.action_release("ui_up")
	assert(hits == 3 and party.poof.playing)
	if party.active or party.rows_hit != 3 or party.scattered.size() != 27 or absf(game.ambulance.position.y - party.ground - 1.24) > .02:
		printerr("Course stopped at %s with %d stacks" % [game.ambulance.position, party.rows_hit])
		quit(1)
		return
	if "--capture" in OS.get_cmdline_user_args():
		game._update_camera(0.0, true)
		game.camera.global_position = Vector3(-576, 8, 24)
		game.camera.look_at(Vector3(-568, 1, 7))
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/cushion-party.jpg")
	game._refresh_dispatch()
	game.phone.town_activity.pressed.emit()
	assert(party.row_hits.size() == 3 and not party.poof.playing)
	for hit in party.row_hits:
		assert(not hit.playing)
	if not party.active or party.rows_hit != 0:
		printerr("The phone did not restart the course")
		quit(1)
		return
	print("Phone start, throttle, three stacks, sofa landing and replay verified.")
	game._finish_quit(false)
