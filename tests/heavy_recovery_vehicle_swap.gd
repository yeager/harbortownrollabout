extends SceneTree

func _initialize() -> void:
	create_timer(90).timeout.connect(func():quit(1))
	check.call_deferred()

func check() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game._on_vehicle_selected(game.HEAVY_RECOVERY)
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var recovery = game.heavy_recovery
	for pickup in [0,2]:
		recovery.leg = pickup
		recovery.advance(0)
		game.ambulance.position = recovery.destination()
		game.ambulance.position.y = game._surface_height(game.ambulance.position.x,game.ambulance.position.z)
		game.ambulance.rotation.y = PI
		game.speed = 0
		recovery.action()
		assert(recovery.elapsed>0)
		for step in 230: recovery.advance(1.0/60)
		assert(recovery.loaded())
		var target: Node3D = recovery.targets[pickup/2]
		var truck_pose: Transform3D = game.ambulance.transform
		var target_pose := target.global_transform
		var next_pose: Transform3D = game.parked_cars[3].transform
		game.paused = true
		game._on_vehicle_selected(3)
		assert(game.vehicle_index==3)
		assert(game.parked_cars[game.HEAVY_RECOVERY].transform.is_equal_approx(truck_pose))
		assert(game.ambulance.transform.is_equal_approx(next_pose))
		game.paused = false
		recovery.advance(.1)
		assert(target.global_transform.is_equal_approx(target_pose),"Parked load must not teleport")
		game.paused = true
		game._on_vehicle_selected(game.HEAVY_RECOVERY)
		assert(game.ambulance.transform.is_equal_approx(truck_pose))
		assert(game.parked_cars[3].transform.is_equal_approx(next_pose))
		game.paused = false
		recovery.advance(.1)
		assert(target.global_transform.is_equal_approx(target_pose),"Reboarding must preserve load pose")
		assert(recovery.convoy_clear(game.ambulance.transform))
	print("PASS: loaded bus and truck remain in place through both gallery swaps")
	game._finish_quit(false)
