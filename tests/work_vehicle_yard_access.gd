extends SceneTree

const STEP := 1.0 / 60.0

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var game = preload("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button) or not game.start_button.is_inside_tree():
		await process_frame
	game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	game.walker_data.clear()
	game.walker.hide()
	game.free_drive = true
	game.gentle_driving = true

	var yard := game.get_node("Work vehicle yard") as Node3D
	var marker := game.parked_cars[game.ROAD_MARKER].find_child("Road marking truck", true, false) as Node3D
	if not check_marking_wheels(game, marker):
		return
	var driveway := yard.get_node("Service yard access") as MeshInstance3D
	var x := driveway.global_position.x
	var street_z: float = game.tram.SOUTH + game.tram.LANE_OFFSET + .5
	var stop_z := yard.global_position.z - 8.0
	for i in range(41):
		var z := lerpf(street_z, stop_z, float(i)/40.0)
		if absf(game._surface_height(x, z) + .018) > .005:
			fail("The paved approach has a gap or raised step at %s" % Vector2(x, z))
			return
	for vehicle in [game.QUATTRO, game.TIPPER]:
		game.vehicle_index = vehicle
		var label := "Quattro" if vehicle == game.QUATTRO else "Tipper"
		if not check_vehicle(game, x, street_z, stop_z, label):
			return
		if not check_street_turn(game, x, street_z, stop_z, label):
			return
	game._finish_quit(false)

func check_marking_wheels(game: Node3D, marker: Node3D) -> bool:
	var wheels: Array[Node3D] = game._rig_wheels(marker)
	var knuckles := marker.find_children("Front steering knuckle*", "Node3D", false, false)
	if wheels.size() != 7 or knuckles.size() != 2:
		fail("The marking truck must have six road wheels, a gauge wheel and two steering knuckles.")
		return false
	for knuckle: Node3D in knuckles:
		knuckle.rotation.y = .3
		if not wheels.has(knuckle.get_child(0).get_child(0)):
			fail("A steerable wheel was missing from the rolling rig.")
			return false
	for distance in [.20, -.20]:
		var before: Array[float] = []
		for wheel in wheels:
			before.append(wheel.rotation.x)
		game._roll_wheels(wheels, distance)
		for index in wheels.size():
			var wheel := wheels[index]
			var expected: float = distance / float(wheel.get_meta("radius"))
			if absf(angle_difference(before[index], wheel.rotation.x) - expected) > .001:
				fail("Incorrect rotation at %s" % wheel.get_path())
				return false
	for knuckle: Node3D in knuckles:
		knuckle.rotation.y = 0.0
	print("The marking truck's six road wheels and gauge wheel rolled in both directions.")
	return true

func check_vehicle(game: Node3D, x: float, street_z: float, stop_z: float, label: String) -> bool:
	var car: Node3D = game.ambulance
	car.show()
	car.position = Vector3(x, game._surface_height(x, street_z), street_z)
	car.rotation.y = PI
	game._load_vehicle_model()
	game.speed = 0.0

	Input.action_press("ui_up", .28)
	for frame in range(1200):
		game._drive(STEP)
		if car.position.z >= stop_z:
			break
	Input.action_release("ui_up")
	if car.position.z < stop_z:
		fail("%s could not reach the service yard at %s" % [label, car.position])
		return false

	for frame in range(120):
		game._drive(STEP)
	if absf(game.speed) > .01 or car.position.z > stop_z + 3.0:
		fail("%s failed to stop in the service yard aisle at %s" % [label, car.position])
		return false

	Input.action_press("ui_down", .40)
	for frame in range(1300):
		game._drive(STEP)
		if car.position.z <= street_z:
			break
	Input.action_release("ui_down")
	if car.position.z > street_z:
		fail("%s could not reverse out to the road at %s" % [label, car.position])
		return false
	print("%s entered, stopped in the aisle and reversed to the adjoining avenue." % label)
	return true

func check_street_turn(game: Node3D, x: float, street_z: float, stop_z: float, label: String) -> bool:
	var car: Node3D = game.ambulance
	var radius: float = game.VEHICLE_WHEELBASES[game.vehicle_index] / tan(deg_to_rad(33.0))
	car.position = Vector3(x-radius, game._surface_height(x-radius,street_z), street_z)
	car.rotation.y = -PI*.5
	game._load_vehicle_model()
	game.speed = 0.0
	game.steering = 0.0
	Input.action_press("ui_right")
	for frame in range(32):
		game._drive(STEP)

	Input.action_press("ui_up", .16)
	for frame in range(720):
		game._drive(STEP)
		if (-car.basis.z).dot(Vector3.BACK) > .999:
			break
	Input.action_release("ui_right")
	if (-car.basis.z).dot(Vector3.BACK) <= .999:
		Input.action_release("ui_up")
		fail("%s could not turn into the entrance at %s" % [label, car.position])
		return false

	for frame in range(720):
		game._drive(STEP)
		if car.position.z >= stop_z:
			break
	Input.action_release("ui_up")
	if car.position.z < stop_z or absf(car.position.x-x) > 1.0:
		fail("%s did not stay aligned with the entrance at %s" % [label, car.position])
		return false
	print("%s turned right from the avenue into the work vehicle yard." % label)
	return true

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)
