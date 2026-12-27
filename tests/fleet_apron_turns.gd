extends SceneTree
## Geometry probe. Pass -- --live for normal city updates and pedestrian holds.
var live := "--live" in OS.get_cmdline_user_args()

const STEER := .46
const STEP := .05

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var ids := [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN]
	var keys = game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)
	var rigs := {}
	for id in ids:
		var car: Node3D = game.parked_cars[id]
		var wheels: Array = game._rig_wheels(car)
		assert(wheels.size() == 4)
		var points: Array[Vector3] = []
		var front: Array[Node3D] = []
		for wheel: Node3D in wheels:
			var point := car.to_local(wheel.global_position)
			points.append(point)
			if point.z < 0:
				front.append(wheel.get_parent())
		assert(front.size() == 2)
		rigs[id] = {"points": points, "front_axle": front, "actor": car}
	var graphical := DisplayServer.get_name() != "headless"
	if graphical:
		game.time_mode = 0
		game._update_daylight(0)
		game.camera.look_at_from_position(Vector3(-286, 28, -48), Vector3(-286, 0, -65))
		game._update_parked_render_distance()
		for frame in 6:
			await process_frame
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("user://spare-bays.png") == OK)
	var initial: Vector3 = game.walker.position
	for id in game.WESTERN_ROW:
		if id < 0:
			continue
		var car: Node3D = game.parked_cars[id]
		var door := car.to_global(Vector3(-game.parked_sizes[id].x - .65, 0, game._parked_driver_door_z(id)))
		door.y = game._foot_height(door.x, door.z)
		assert(game._on_foot_clear(door), str("Door blocked ", id))
		game.walker.position = door
		assert(game._nearest_car() == id, str("Wrong door ", id))
	game.walker.position = initial
	var traffic_start: Vector3 = game.traffic_data[0].actor.position
	var walker_start: Vector3 = game.walker_data[0].actor.position
	var total := 0
	var rebuilds := 0
	for returning in [false, true]:
		if returning:
			ids.reverse()
		if graphical:
			game.time_mode = int(returning)
			game._update_daylight(0)
		for id in ids:
			var rig: Dictionary = rigs[id]
			var car: Node3D = rig.actor
			var home: Transform3D = game.fleet_home_registry[id].pose
			var destination := home
			if not returning:
				destination.origin.x -= game.WESTERN_PITCH
			var offset := destination.origin.x - car.position.x
			assert(is_equal_approx(absf(offset), game.WESTERN_PITCH))
			var rear := 0.0
			var front := 0.0
			for point: Vector3 in rig.points:
				rear = maxf(rear, point.z)
				front = minf(front, point.z)
			rig.wheelbase = rear - front
			var radius: float = rig.wheelbase / tan(STEER)
			var passes := 4 if id == game.ELECTRIC_SEDAN else 3
			var axle := car.position - Vector3.BACK * rear
			var angle := 0.0
			var record := {"id": id, "key": keys[id], "pose": car.transform}
			var samples := 0
			var leg_index := 0
			for leg in legs(offset, radius, passes):
				var count := ceili(absf(leg.x) / STEP)
				var travel := leg.x / count
				if live:
					# Stop at each change of steering before setting off again.
					var lock := atan(rig.wheelbase * leg.y)
					while not is_equal_approx(rig.front_axle[0].rotation.y, lock):
						for joint: Node3D in rig.front_axle:
							joint.rotation.y = move_toward(joint.rotation.y, lock, STEP * 1.6)
						game._process(STEP)
				for step in count:
					var next := angle + travel * leg.y
					if leg.y == 0:
						axle.z += travel
					else:
						axle.x += (cos(angle) - cos(next)) / leg.y
						axle.z += (sin(next) - sin(angle)) / leg.y
					var yaw := PI + next
					var basis := Basis(Vector3.UP, yaw)
					var pose := Transform3D(basis, axle - basis.z * rear)
					record.pose = pose
					if live:
						if leg_index == 0 and step == 10:
							check_blocker(game, record, car)
						var grid: Dictionary = game.walker_parked_grid_cache
						game._process(STEP)
						if not is_same(grid, game.walker_parked_grid_cache):
							rebuilds += 1
					assert(game._restore_fleet_parked([record]), str(id, " blocked at ", pose.origin))
					game._steer_traffic_car(rig, PI + angle, travel)
					for joint: Node3D in rig.front_axle:
						assert(absf(joint.rotation.y - atan(rig.wheelbase * leg.y)) < .001)
					for point: Vector3 in rig.points:
						var wheel := pose * point
						assert(absf(game._surface_height(wheel.x, wheel.z) - axle.y) < .001)
					angle = next
					samples += 1
				if graphical and leg_index == 1:
					await capture(game, id, returning)
				leg_index += 1
			assert(car.position.distance_to(destination.origin) < .002)
			assert(car.basis.is_equal_approx(destination.basis))
			record.pose = destination
			assert(game._restore_fleet_parked([record]))
			total += samples
			print("Car ", id, " to ", destination.origin, " radius ", radius, " samples ", samples)
		var snapshot: Array = game._fleet_parked_snapshot()
		assert(snapshot.size() == (0 if returning else ids.size()))
		assert(game._restore_fleet_parked(snapshot))
	if live:
		assert(traffic_start.distance_to(game.traffic_data[0].actor.position) > .1)
		assert(walker_start.distance_to(game.walker_data[0].actor.position) > .1)
		print("Live grid rebuilds ", rebuilds, " during ", total, " travel steps")
	print("Apron geometry passed at ", total, " poses")
	game._finish_quit(false)

func check_blocker(game, record: Dictionary, car: Node3D) -> void:
	var person: Node3D = game.shoe_owner
	var saved := person.transform
	var was_visible := person.visible
	var stopped := car.transform
	var box: AABB = record.pose * game.parked_local_bounds[record.id]
	var clear: AABB = stopped * game.parked_local_bounds[record.id]
	person.show()
	person.position = Vector3(box.get_center().x, car.position.y, box.position.z - .59)
	assert(not clear.grow(.6).has_point(person.position))
	assert(box.grow(.6).has_point(person.position))
	for tick in 20:
		game._process(STEP)
		assert(person.visible and not game._restore_fleet_parked([record]))
		assert(car.transform == stopped)
	person.transform = saved
	person.visible = was_visible

func legs(offset: float, radius: float, passes: int) -> Array[Vector2]:
	# Opposite arcs cancel yaw and shift the rear axle by 2R(1-cos(angle)).
	var angle := acos(1.0 - absf(offset) / (2 * passes * radius))
	var reach := radius * sin(angle)
	var curvature := signf(offset) / radius
	var result: Array[Vector2] = [Vector2(-reach - .3, 0)]
	var distance := radius * angle
	for i in passes:
		result.append(Vector2(distance, curvature))
		result.append(Vector2(distance, -curvature))
		distance = -distance
	result.append(Vector2((reach if passes % 2 == 0 else -reach) + .3, 0))
	return result

func capture(game, id: int, returning: bool) -> void:
	var p: Vector3 = game.parked_cars[id].position
	game.camera.look_at_from_position(p + Vector3(3, 8, 10), p)
	game._update_parked_render_distance()
	for frame in 6:
		await process_frame
		await RenderingServer.frame_post_draw
	var file := "user://apron-%d-%d.png" % [id, int(returning)]
	assert(root.get_texture().get_image().save_png(file) == OK)
