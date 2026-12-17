extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game.set_physics_process(false)
	var phase := OS.get_cmdline_user_args()[0]
	var rails: Array[AABB] = []
	if phase == "load":
		game._on_vehicle_selected(game.DUMPER)
		await game._start_game()
		game.set_process(false)
		game.wallet = 100
		game.excavation_sand.remaining = 0
		game.excavation_sand.delivered = 6
		game._update_tipper_load()
		# Two opposed arcs and a straight reverse into the loading lane.
		assert(game.ambulance.position.distance_to(Vector3(-113,-.2,75)) < .1)
		for leg in [[-1,0,31],[-1,4,48],[0,0,31],[0,4,15],[1,0,31],[1,4,61],[0,0,31],[0,-1.8,210]]:
			game.steering = leg[0]
			for tick in leg[2]:
				game.speed = leg[1]
				game._drive_articulated_dumper(.05,rails)
				if leg[1] != 0 and game.speed == 0:
					print("AX40 stopped ",game.ambulance.position)
					game._finish_quit(false,1)
					return
			print("AX40 approach ",game.ambulance.position," ",game.dumper_vehicle.rig.steering_degrees)
		assert(game.ambulance.position.distance_to(game.DUMPER_PICKUP) < .5)
		game.steering = .25
		game.speed = 0
		for i in 10: game._drive_articulated_dumper(.05,rails)
		game._help_at_target()
		assert(game.dumper_load == 6)
	else:
		game._resume_road_checkpoint()
		game.set_process(false)
	assert(game.vehicle_index == game.DUMPER and game.mode == "playing")
	var rig = game.dumper_vehicle.rig
	print("AX40_RESTART ",phase," ",game.ambulance.position," ",rig.steering_degrees," ",game.dumper_load," ",game.wallet)
	if phase == "check":
		assert(game.wallet == 115 and game.dumper_load == 0 and game.tipper_stockpile == 6)
		assert(game.phone.delivery_receipts.size() == 1 and game.phone.gravel_receipt_kg.get(0) == 3000)
		assert(game.excavation_sand.remaining == 6 and not game.dumper_gravel.visible)
	else:
		assert(game.dumper_load == 6 and game.wallet == 100 and game.dumper_gravel.visible)
		assert(is_equal_approx(rig.steering_degrees,-11.25))
		assert(is_equal_approx(game.dumper_vehicle.committed.articulation,deg_to_rad(-11.25)))
		assert(is_equal_approx(game.dumper_vehicle.displayed_angle,-11.25))
	if phase == "deliver":
		game.steering = 0
		game.speed = 0
		for i in 10: game._drive_articulated_dumper(.05,rails)
		for i in 65:
			game.speed = 4
			game._drive_articulated_dumper(.05,rails)
		game.speed = 0
		assert(game._dumper_at_drop())
		game._help_at_target()
		for i in 121: game._process(.05)
		assert(game.wallet == 115)
	game._finish_quit()
