extends SceneTree
## The actual yard road and the two asphalt wings must meet without a step.
const Parking := preload("res://environment/north_parking.gd")

func _initialize() -> void:
	check_parking.call_deferred()

func check_parking() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game._start_game()
	game.set_process(false)
	game._change_seat()
	var apron := game.get_node("Neighbourhood parking") as MeshInstance3D
	var faces := apron.mesh.get_faces()
	for z: float in [46.3, 47.5, 52.0, 54.9, 55.1, 57.9]:
		for step in 310:
			var x := -222.45 + .1 * step
			var at := apron.to_local(Vector3(x, 1, z))
			var hit_y := NAN
			for i in range(0, faces.size(), 3):
				var hit: Variant = Geometry3D.ray_intersects_triangle(at, Vector3.DOWN, faces[i], faces[i+1], faces[i+2])
				if hit != null and (is_nan(hit_y) or hit.y > hit_y):
					hit_y = hit.y
			var driveway := x > -211 and x < -203
			var service := x < (-221.25 if z < 46.5 else -220.5) and z < 53.5
			var trucks := x > -203 and z > 55
			assert(is_nan(hit_y) == (driveway or service or trucks), "Apron outline at %s" % at)
			var ground: float = game._surface_height(x, z)
			assert(absf(ground - (Parking.TOP if is_nan(hit_y) else hit_y)) < .0001)
			assert(absf(game._foot_height(x, z) - ground) < .0001)
	for x in [-219.0, -213.0, -201.0, -195.0]:
		assert(is_equal_approx(game._foot_height(x, 46.19), .065))
	for direction in [-1, 1]:
		var last_height := Parking.TOP
		for i in 2401:
			var x: float = -207 + direction * (12.0 - i * .01)
			var ground: float = game._surface_height(x, 47.5)
			assert(absf(ground - last_height) <= .000201, "Grade above 2 percent at %s" % x)
			assert(game._on_foot_clear(Vector3(x, ground, 47.5)), "Blocked aisle at %s" % x)
			last_height = ground
		for i in 501:
			var z: float = 45 + direction * (2.5 - i * .01)
			assert(is_equal_approx(game._foot_height(-207, z), Parking.TOP))
			assert(game._on_foot_clear(Vector3(-207, Parking.TOP, z)))
	for index in game.NORTH_PARKED_CARS:
		var car: Node3D = game.parked_cars[index]
		assert(car.transform == game.fleet_home_registry[index].pose)
		var count := 0
		for part: MeshInstance3D in car.find_children("*", "MeshInstance3D", true, false):
			if not (part.name.begins_with("Däck") or part.name.begins_with("Performance tire")):
				continue
			var tyre: AABB = part.global_transform * part.get_aabb()
			for x in [tyre.position.x, tyre.get_center().x, tyre.end.x]:
				assert(absf(tyre.position.y - game._surface_height(x, tyre.get_center().z)) < .0001)
			count += 1
		assert(count == 4)
		var exit_point: Vector3 = game._road_exit_position(car, index)
		assert(exit_point.is_finite() and game._on_foot_clear(exit_point))
		game.walker.global_position = exit_point
		assert(game._nearest_car() == index)
		for side in [-1, 1]:
			var door := car.to_global(Vector3(side * (game.parked_sizes[index].x + .55), 0, game._parked_driver_door_z(index)))
			door.y = game._foot_height(door.x, door.z)
			game.walker.global_position = door
			assert(game._on_foot_clear(door) and game._nearest_car() == index)
			var stripe := Parking.stripe(car.position + Vector3(side * 2.35, 0, 0))
			for corner in [-.5, .5]:
				for end in [-.5, .5]:
					var point := stripe * Vector3(corner, -.5, end)
					assert(absf(point.y - game._surface_height(point.x, point.z) - .0005) < .0001)
	print("North parking checked apron triangles, linked walking and driving surfaces, 20 tyres, 5 doors and 10 stripes.")
	game._finish_quit(false)
