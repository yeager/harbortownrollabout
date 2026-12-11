extends SceneTree

func _initialize() -> void: verify.call_deferred()

func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game._on_vehicle_selected(game.RECOVERY)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	var forward := Vector3(.699832,0,-.714316).normalized()
	var start := Vector3(50.37999,-.02,4.213765)
	for crashes in [true,false]:
		game.allow_crashes = crashes
		game.ambulance.transform = Transform3D(Basis.looking_at(forward),start)
		game.speed = 0
		game.mouse_steering = 0
		game.mouse_brake = false
		game.mouse_gas = true
		for frame in 40: game._drive(1.0/60)
		assert(game.ambulance.position.distance_to(start)>.2,"The long rear overhang created an invisible bank in front of the cab")
		for span: Vector2 in game.OPEN_WATER:
			assert(game._vehicle_overlap_depth(game._shore_water_bounds(span),game._player_extent(),game.ambulance.basis)<.001,"The truck entered open water while clearing the bridge approach")
	game.mouse_gas = false
	var water: AABB = game._shore_water_bounds(game.OPEN_WATER[2])
	for reversing in [false,true]:
		var heading := Vector3.LEFT if reversing else Vector3.RIGHT
		game.ambulance.transform = Transform3D(Basis.looking_at(heading),Vector3(water.position.x-7,-.02,water.position.z+7))
		var reach: float = game.rear_reach if reversing else game.front_reach
		var contact: float = game._road_body_contact(water,Vector3.RIGHT*10)
		assert(absf(contact-(7-reach))<.001,"The water stop must use the actual leading bumper in either direction")
		game.ambulance.position.x += contact-.02
		assert(game._vehicle_overlap_depth(water,game._player_extent(),game.ambulance.basis)==0)
		game.ambulance.position.x += .10
		assert(game._vehicle_overlap_depth(water,game._player_extent(),game.ambulance.basis)>.05,"The actual water boundary must remain solid")
	print("Asymmetric road footprint clears the bridge approach and retains forward/reverse bumper protection at the actual water boundary.")
	game._finish_quit(false)
