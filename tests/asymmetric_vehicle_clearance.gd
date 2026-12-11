extends SceneTree
## The repaired car must remain solid without blocking a clear tow-truck nose.
func _initialize() -> void:
	verify.call_deferred()
func verify() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game._on_vehicle_selected(game.RECOVERY)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	game.workshop_car.hide()
	# Retain the original failed spacing independently of the revised yard layout.
	var car_bounds := AABB(Vector3(-122.1,-1,19.14),Vector3(4.2,3,1.72))
	game.roadside_solids.append(car_bounds)
	var forward := Vector3(.24091, 0, .970548).normalized()
	var start := Vector3(-120.5463, -.02, 13.82084)
	for crashes in [false, true]:
		game.allow_crashes = crashes
		game.ambulance.transform = Transform3D(Basis.looking_at(forward), start)
		game.speed = 0
		game.mouse_steering = 0
		game.mouse_brake = false
		game.mouse_gas = true
		for frame in 40: game._drive(1.0 / 60.0)
		assert(game.ambulance.position.distance_to(start) > .20,
			"A clear tow-truck nose was blocked by the longer rear overhang")
		for frame in 240: game._drive(1.0 / 60.0)
		game.mouse_gas = false
		# In this fixture the delivered car spans the whole projected front edge.
		# Compare the actual front corner against the car's known near face.
		var front_z: float = game.ambulance.position.z + forward.z * game.front_reach \
			+ absf(game.ambulance.basis.x.z) * game.player_half_size.x
		assert(front_z <= car_bounds.position.z + .025,
			"The corrected clearance allowed the truck to penetrate the repaired car")
		assert(absf(game.speed) < .1, "The truck must stop at real contact")
	print("Asymmetric tow-truck nose can approach the repaired car and stops at real contact, with and without assistance.")
	game._finish_quit(false)
