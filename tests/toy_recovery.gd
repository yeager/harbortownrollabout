extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.RECOVERY)
	game._start_game()
	game.set_process(false)
	var job = game.toy_recovery
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and game.phone.current_job == job.DRIVE)
	game.ambulance.position = job.STOP - Vector3.RIGHT * 10
	game.ambulance.rotation.y = -PI * .5
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	game._use_toy_recovery()
	assert(job.stage == job.Stage.WAITING)
	game.ambulance.position = job.STOP
	game.speed = 1.0
	game._use_toy_recovery()
	assert(job.stage == job.Stage.WAITING)
	game.speed = 0.0
	game._refresh_status()
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.PULLING)
	var deck: Node3D = game._recovery_deck()
	var ramp: Node3D = game.ambulance.get_node("LoadingRamp")
	var start: Vector3 = job.toy.global_position
	game._advance_recovery_pull(.2)
	assert(deck.rotation.x < -.10 and start.is_equal_approx(job.toy.global_position))
	game._advance_recovery_pull(.25)
	assert(ramp.visible and game.recovery_cable.visible and job.lights.emission_enabled)
	assert(job.horn.playing)
	game._advance_recovery_pull(1.38)
	assert(job.toy.global_position.y > start.y + .1 and absf(job.wheels[0].rotation.x) > .1)
	game._save_checkpoint()
	assert(not game.road_checkpoint.has("recovery_pull_elapsed"))
	game._advance_recovery_pull(2.0)
	assert(job.stage == job.Stage.LOADED and job.toy.get_parent() == game.ambulance)
	assert(not ramp.visible and is_zero_approx(deck.rotation.x) and not game.recovery_cable.visible)
	assert(game.phone.messages.front() == job.DONE and job.melody.playing)
	assert(game.free_drive and game.recovery_leg == 0)
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		var target: Vector3 = job.toy.global_position
		game.camera.position = target + Vector3(3.2, 2.4, 4)
		game.camera.look_at(target + Vector3.UP * .3)
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/toy-recovery.jpg")
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.toy.get_parent() == job)
	print("Toy recovery: approach, ramp, flashing lamps, horn, winch, melody and replay verified.")
	game._finish_quit(false)
