extends SceneTree
## Exercise the same city dispatch used during play, not just machine helpers.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._start_game()
	game._change_seat()
	var rink = game.hockey_rink
	rink.set_process(false)
	check_ice_visibility(rink)
	assert(game.walker.visible and not rink.driving)
	assert(not rink.board(), "Distant player must not board")
	game.walker.global_position = rink.machine.find_child("Boarding point", true, false).global_position
	game._change_seat()
	assert(rink.driving and rink.operator.visible and not game.walker.visible)
	assert(game._player_actor() == rink.machine)
	assert(game.listener.get_parent() == rink.machine)
	assert(rink.pose_allowed(rink.machine.transform, 0, false))
	assert(not rink.pose_allowed(Transform3D(Basis.IDENTITY, Vector3.ZERO), INF, true))
	var road: Transform3D = game.ambulance.transform
	var start: Vector3 = rink.machine.position
	game._process(1.0 / 60.0)
	Input.action_press("ui_up")
	for frame in 360:
		game._process(1.0 / 60.0)
		rink._process(1.0 / 60.0)
	Input.action_release("ui_up")
	print("Rink movement diagnostic: start ", start, " end ", rink.machine.position, " water ", rink.to_local(rink.water.global_position), " lift ", rink.lift.rotation.x, " covered ", rink.coverage.covered_count, " gate ", rink.visuals.service_open())
	assert(start.distance_to(rink.machine.position) > 10, "Normal game loop must drive the actual resurfacer")
	assert(game.ambulance.transform == road, "Site controls must not move the hidden road vehicle")
	assert(rink.coverage.covered_count > 100, "Moving conditioner must lay visible ice")
	assert(rink.visuals.uploaded_revision >= 0)
	assert(rink.visuals.service_open())
	for frame in 60:
		game._process(1.0 / 60.0)
		rink._process(1.0 / 60.0)
	var stopped: Vector3 = rink.machine.position
	var covered: int = rink.coverage.covered_count
	for frame in 60:
		game._process(1.0 / 60.0)
		rink._process(1.0 / 60.0)
	assert(rink.machine.position == stopped and rink.coverage.covered_count == covered)
	var saved: Dictionary = rink.checkpoint()
	game._save_checkpoint()
	assert(game.road_checkpoint.rink_ice == saved)
	for invalid: Variant in [{"version": 2}, saved.merged({"position": Vector3.INF}, true),
			saved.merged({"heading": NAN}, true), saved.merged({"completed": true}, true)]:
		assert(not rink.restore(invalid))
		assert(rink.checkpoint() == saved, "Invalid restore must preserve the whole active session")
	assert(rink.leave(true))
	game._sync_machine_listener()
	assert(game.walker.visible and not rink.operator.visible and not rink.driving)
	assert(game._on_foot_clear(game.walker.global_position))
	assert(rink.restore(saved))
	assert(rink.visuals.markings.visible and rink.visuals.ice_surface.get_shader_parameter("has_ice"))
	game._sync_machine_listener()
	assert(rink.driving and rink.operator.visible and not game.walker.visible)
	assert(rink.coverage.covered_count == covered)
	assert(rink.visuals.uploaded_revision == rink.coverage.revision)
	var coins_before: int = game.wallet
	for row in range(-15, 16):
		for column in range(-30, 30, 10):
			rink.coverage.stamp(Vector2(column, row), Vector2(column + 10, row), 1.956)
	assert(rink.coverage.covered_count == rink.coverage.eligible_count)
	rink._check_completion()
	assert(rink.completed and game.wallet == coins_before + 25)
	assert(game.road_checkpoint.rink_ice.completed)
	rink._check_completion()
	assert(game.wallet == coins_before + 25, "Completion reward must be paid once")
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(rink.visuals.markings.visible and rink.visuals.ice_surface.get_shader_parameter("has_ice"))
	assert(rink.completed and game.wallet == coins_before + 25)
	assert(rink.coverage.covered_count == rink.coverage.eligible_count)
	assert(game.phone.delivery_receipts.has(rink.RECEIPT))
	rink._check_completion()
	assert(game.wallet == coins_before + 25, "Resume must not pay the reward again")
	# The pinned dummy renderer deliberately leaves texture_2d_update empty.
	# Hardware runs must also verify the actual uploaded texture bytes.
	if DisplayServer.get_name() != "headless":
		assert(rink.visuals.texture.get_image().get_data() == rink.coverage.pixels)
	print("Rink activity: drive, gate, ice, stationary hold, atomic resume and one-time reward passed")
	game._finish_quit(false)

func check_ice_visibility(rink) -> void:
	var visuals = rink.visuals
	assert(not visuals.markings.visible and not visuals.ice_surface.get_shader_parameter("has_ice"))
	rink.coverage.stamp(Vector2(-1, 0), Vector2(1, 0), 1.956)
	visuals.upload_elapsed = 0.0
	visuals.upload()
	assert(not visuals.markings.visible and not visuals.ice_surface.get_shader_parameter("has_ice"))
	visuals.upload_elapsed = 0.1
	visuals.upload()
	assert(visuals.markings.visible and visuals.ice_surface.get_shader_parameter("has_ice"))
	rink.coverage.clear()
	visuals.upload(true)
	assert(not visuals.markings.visible and not visuals.ice_surface.get_shader_parameter("has_ice"))
