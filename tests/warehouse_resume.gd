extends SceneTree

const GAME := preload("res://main.tscn")

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game := make_game()
	game._start_game()
	game._change_seat()
	for unloading in [true, false]:
		var warehouse = game.warehouse
		game.walker.global_position = warehouse.to_global(warehouse.UNLOAD_CONSOLE if unloading else warehouse.JOB_CONSOLE)
		game._help_at_target()
		assert(warehouse.forklift_job and warehouse.job_unloading == unloading)
		assert(game.walker.visible and game.walker.get_node("Face").layers == 0)
		var audio = game.vehicle_audio
		audio.update(game, .1)
		warehouse.move_job_forklift(Vector2.RIGHT, .1)
		audio.update(game, .1)
		assert(audio.fork_lift.playing and audio.fork_lift.stream == audio.loop("res://audio/fork_raise.wav"))
		var motor = warehouse.loader.get_meta("special_motor_player", false)
		assert(not motor or not motor.playing)
		warehouse.move_job_forklift(Vector2.LEFT, .1)
		audio.update(game, .1)
		assert(audio.fork_lift.playing and audio.fork_lift.stream == audio.loop("res://audio/fork_lower.wav"))
		audio.update(game, .1)
		assert(not audio.fork_lift.playing)
		var coins: int = game.wallet
		var receipts: int = game.phone.delivery_receipts.size()
		for pallet in warehouse.PALLET_COUNT:
			transfer(game)
			assert(warehouse.job_has_pallet)
			assert(game.vehicle_audio.pallet_contact.playing and game.vehicle_audio.pallet_contact.pitch_scale > 1.0)
			if pallet == 1:
				var grabbed: Dictionary = warehouse.job_checkpoint()
				game = await reopen_game(game)
				warehouse = game.warehouse
				assert(warehouse.forklift_job and warehouse.job_checkpoint() == grabbed)
				game._update_camera(0.0)
				assert(game.listener.is_current() and game.listener.get_parent() == warehouse.loader)
				assert(game._listener_velocity().is_zero_approx())
				assert(game.walker.visible and game.walker.get_node("Face").layers == 0)
				assert(warehouse.cargo.visible and warehouse.cargo.position.is_equal_approx(
					Vector3(warehouse.BAY, warehouse.carriage.position.y, warehouse.loader.position.z + warehouse.FORK_OFFSET)))
				assert(game.wallet == coins and game.phone.delivery_receipts.size() == receipts)
			transfer(game)
			assert(game.vehicle_audio.pallet_contact.playing and game.vehicle_audio.pallet_contact.pitch_scale < 1.0)
			assert(not warehouse.job_has_pallet and warehouse.job_pallet_count == pallet + 1)
		game = await reopen_game(game)
		warehouse = game.warehouse
		assert(warehouse.forklift_job and warehouse.job_pallet_count == warehouse.PALLET_COUNT)
		assert(warehouse.job_floor_pallets[2].visible == unloading and warehouse.shipment[2].visible != unloading)
		game._help_at_target()
		assert(game.wallet == coins + 15 and game.phone.delivery_receipts.size() == receipts + 1)
		game._change_seat()
		assert(not warehouse.forklift_job and not game.road_checkpoint.has("warehouse_job"))
		assert(game.walker.visible and game.walker.get_node("Face").layers == 1)
	print("Both warehouse jobs restored a carried pallet and completed with exactly one receipt each.")
	game._finish_quit(false)

func transfer(game: Node) -> void:
	var warehouse = game.warehouse
	var slot: Vector3 = warehouse._job_slot()
	var lift := 1.0 if slot.y > 0 else -1.0
	var distance: float = slot.z - warehouse.FORK_OFFSET - warehouse.loader.position.z
	warehouse.move_job_forklift(Vector2(lift, signf(distance)), absf(distance) / 1.75)
	warehouse.move_job_forklift(Vector2(lift, 0), 2.0)
	game._help_at_target()

func make_game() -> Node:
	var game := GAME.instantiate()
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	game.warehouse.set_process(false)
	return game

func reopen_game(game: Node) -> Node:
	game.queue_free()
	await process_frame
	var reopened := make_game()
	var resume := reopened.find_child("ResumeCheckpoint", true, false) as Button
	assert(resume != null)
	resume.pressed.emit()
	return reopened
