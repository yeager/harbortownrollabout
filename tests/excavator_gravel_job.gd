extends SceneTree

func _initialize() -> void:
	check_job.call_deferred()

func check_job() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size()).pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	game.phone.open_button.pressed.emit()
	game.excavation_sand.remaining = 0
	game.excavation_sand.delivered = game.excavation_sand.LOADS
	game.excavation_sand.refresh()
	game._refresh_dispatch()
	assert(not game.phone.take_job.is_visible_in_tree() and game.phone.current_job == game.EXCAVATOR_GRAVEL_WAIT)
	game.excavation_sand.remaining = game.excavation_sand.LOADS
	game.excavation_sand.delivered = 0
	game.excavation_sand.refresh()
	game._refresh_dispatch()
	assert(game.operating_excavator and game.phone.take_job.is_visible_in_tree())
	game.phone.take_job.pressed.emit()
	assert(game.excavator_gravel_job and game.phone.current_job == game.EXCAVATOR_GRAVEL_TASK)
	var before: int = game.wallet
	var before_points: int = game.delivery_points
	game.cab_turntable.rotation.y = 0.0
	game.boom_joint.rotation.x = -.1
	game.stick_joint.rotation.x = .2
	game.bucket_joint.rotation.x = -.7
	game._support_bucket()
	game._move_excavator_bucket(.1)
	assert(game.excavation_sand.cargo.visible and game.wallet == before)
	game._refresh_status()
	assert(game.status_label.text == game.tr(game.EXCAVATOR_GRAVEL_FULL))
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	assert(game.operating_excavator and game.excavator_gravel_job and game.excavation_sand.cargo.visible)
	game.cab_turntable.rotation.y = -PI * .5
	game.boom_joint.rotation.x = -.3
	game.stick_joint.rotation.x = .2
	game.bucket_joint.rotation.x = -.6
	game._support_bucket()
	game._move_excavator_bucket(-.1)
	game._move_excavator_bucket(-.1)
	assert(not game.excavator_gravel_job and not game.excavation_sand.cargo.visible and game.excavation_sand.delivered == 1)
	assert(game.wallet == before + 10 and game.delivery_points == before_points + 10 and game.tipper_load == 0)
	assert(game.road_checkpoint.excavator_gravel_job == false and game.road_checkpoint.sand.y == 1)
	game._change_seat()
	assert(game.walker.visible and not game.operating_excavator)
	var truck: Node3D = game.parked_cars[game.TIPPER]
	var truck_half_size: Vector2 = game.parked_sizes[game.TIPPER]
	game.walker.global_position = truck.to_global(Vector3(truck_half_size.x + .5, 0, -truck_half_size.y * .27))
	assert(game._nearest_car() == game.TIPPER)
	game._change_seat()
	assert(game.vehicle_index == game.TIPPER and not game.walker.visible)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	assert(game.phone.current_job == game.TIPPER_TASKS[0])
	game.ambulance.position = game._mission_destination()
	game._help_at_target()
	assert(game.tipper_load == 1 and game.excavation_sand.delivered == 0 and game.wallet == before + 10)
	game.ambulance.position = game._mission_destination()
	game._help_at_target()
	game._process(3.3)
	assert(game.tipper_load == 0 and game.wallet == before + 25 and game.delivery_points == before_points + 25)
	print("Excavator and tipper completed separate jobs using the same gravel and paid 25 coins total.")
	game._finish_quit(false)
