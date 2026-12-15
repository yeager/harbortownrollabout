extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.LADDER_TRUCK)
	await game._start_game()
	game.set_process(false)
	var job = game.pancake_rescue
	assert(game.phone.town_activity.visible)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.pancake.position == job.ROOF)
	game.ambulance.position = job.STOP - Vector3.RIGHT * 18
	game.ambulance.rotation.y = -PI * .5
	game._update_route_arrows()
	assert(game.route_arrows[0].visible)
	game._use_pancake_rescue()
	assert(job.stage == job.Stage.WAITING)
	game.ambulance.position = job.STOP
	game.speed = 0.0
	game._refresh_status()
	var rung: Node3D = game.vehicle_model.find_child("Ladder rung*", true, false)
	var rung_pose := rung.global_transform
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.RAISING and job.movable_parts.size() > 35)
	job.advance(game, 2.8)
	assert(job.stage == job.Stage.READY and job.spatula.visible and job.helper.visible)
	assert(not rung.global_transform.is_equal_approx(rung_pose))
	assert(job.level_basket.global_basis.y.normalized().dot(Vector3.UP) > .999)
	game.phone.open_button.pressed.emit()
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.FLIPPING)
	job.advance(game, .9)
	assert(job.pancake.position.distance_to(job.ROOF) > .15)
	if "--capture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
		game.camera.position = job.ROOF + Vector3(7, 3.2, -8.5)
		game.camera.look_at(job.ROOF.lerp(game.ambulance.position, .33))
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_jpg(".cache/pancake-rescue.jpg")
	job.advance(game, 1.0)
	assert(job.stage == job.Stage.LOWERING and job.pancake.position.distance_to(job.PLATE) < .15)
	job.advance(game, 2.35)
	assert(job.stage == job.Stage.DONE and rung.global_transform.is_equal_approx(rung_pose))
	assert(game.phone.messages.front() == job.DONE and game.phone.town_activity.visible)
	game.phone.town_activity.pressed.emit()
	assert(job.stage == job.Stage.WAITING and job.pancake.position == job.ROOF)
	print("Pancake rescue: route, ladder, basket, spatula, pancake landing, stowing and replay verified.")
	game._finish_quit(false)
