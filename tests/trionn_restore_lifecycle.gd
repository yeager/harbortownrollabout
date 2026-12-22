extends SceneTree
## Restoring a farm must never leave the old operator driving the new profile.

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	game._select_player_profile(false, true)
	var farm = game.harvest_landmark
	game.walker.global_position = farm.combine.to_global(farm.CAB_LADDER_FOOT)
	game._change_seat()
	assert(farm.driving and farm.operator.visible and not game.walker.visible)
	var seated: Dictionary = farm.checkpoint()
	farm.restore({"position": Vector3.INF}, false)
	assert(farm.checkpoint() == seated and farm.operator.visible and not game.walker.visible)

	for frame in 1120:
		farm.advance(Vector2.UP, 1.0 / 60.0)
		if farm.loaded == farm.LOAD_TARGET:
			break
	assert(farm.loaded == farm.LOAD_TARGET)
	farm.combine.position = Vector3(farm.UNLOAD_PARK.x, farm.combine.position.y, farm.UNLOAD_PARK.z)
	farm.combine.rotation.y = -PI * .5
	farm.drive_speed = 0.0
	farm.advance(Vector2.ZERO, farm.AUGER_OPEN_TIME)
	farm.advance(Vector2.ZERO, farm.GRAIN_TRANSFER_TIME * .5)
	var transfer: Dictionary = farm.checkpoint()
	var balance: int = game.wallet
	assert(farm.unload_phase == 2 and farm.grain_stream.visible)
	assert(not farm.leave())
	for invalid in [{"cut": [Vector2i.ZERO, Vector2i.ZERO]}, {"heading": NAN},
			{"driving": "yes"}, {"unload_timer": INF}, {"unload_phase": 3}]:
		farm.restore(transfer.merged(invalid, true), false)
		assert(farm.checkpoint() == transfer and farm.operator.visible and not game.walker.visible)
		assert(farm.grain_stream.visible and is_equal_approx(farm.barley_load.scale.y, .5))

	# A failed recovery exit must not apply the incoming crop or pose.
	var block_index: int = game.building_bounds.size()
	game.building_bounds.append(AABB(Vector3(-1000, -20, -500), Vector3(2000, 100, 1000)))
	farm.restore({}, false)
	game.building_bounds.remove_at(block_index)
	assert(farm.checkpoint() == transfer and farm.operator.visible and not game.walker.visible)
	assert(farm.grain_stream.visible and is_equal_approx(farm.barley_load.scale.y, .5))

	farm.restore({}, false)
	assert_parked(game, farm)
	assert(farm.loaded == 0 and not farm.barley_load.visible and farm.combine.position.is_equal_approx(farm.COMBINE_HOME))
	farm.restore(transfer)
	assert(farm.driving and farm.operator.visible and not game.walker.visible and farm.unload_phase == 2)
	assert(farm.grain_stream.visible and is_equal_approx(farm.barley_load.scale.y, .5))
	assert(game.wallet == balance)
	game._save_checkpoint()
	game._select_player_profile(true, true)
	assert_parked(game, farm)
	assert(farm.loaded == 0 and not farm.barley_load.visible and farm.harvested.is_empty())
	game._select_player_profile(false, true)
	assert_parked(game, farm)
	assert(farm.loaded == farm.LOAD_TARGET and farm.barley_load.visible and is_equal_approx(farm.barley_load.scale.y, 1.0))
	assert(game.wallet == balance)

	farm.restore(transfer)
	farm.advance(Vector2.ZERO, farm.GRAIN_TRANSFER_TIME * .5)
	assert(farm.delivered and farm.unload_phase == 3 and game.wallet == balance + 15)
	assert(not farm.leave())
	farm.restore(farm.checkpoint(), false)
	assert_parked(game, farm)
	assert(farm.delivered and not farm.barley_load.visible and game.wallet == balance + 15)
	print("Trionn restore retained the driver on invalid data and blocked exits, changed profiles and resumed one delivery.")
	game._finish_quit(false)

func assert_parked(game: Node3D, farm: Node3D) -> void:
	assert(not farm.driving and not farm.operator.visible and game.walker.visible and not farm.cab_view)
	assert(farm.unload_phase == 0 and is_zero_approx(farm.unload_timer) and is_zero_approx(farm.auger_progress))
	assert(not farm.grain_stream.visible and farm.vehicle_bounds == farm.folded_vehicle_bounds)
