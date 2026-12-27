extends SceneTree
## Geometry probe. Pass -- --live for normal city updates and pedestrian holds.
## Run --save-turn followed by --resume-turn or --takeover with the same isolated profile.
var partial := "--partial" in OS.get_cmdline_user_args()
var save_turn := "--save-turn" in OS.get_cmdline_user_args()
var takeover := "--takeover" in OS.get_cmdline_user_args()
var resume_turn := takeover or "--resume-turn" in OS.get_cmdline_user_args()
var live := "--live" in OS.get_cmdline_user_args()

const Route = preload("res://scripts/fleet_apron_route.gd")
const FleetDriver = preload("res://scripts/fleet_driver.gd")
const WheelMotion = preload("res://scripts/fleet_wheel_motion.gd")
const STEER := Route.LOCK
const STEP := Route.STEP

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if resume_turn:
		game._resume_road_checkpoint()
		assert(game.mode == "playing" and game.pending_fleet_restore.is_empty())
		assert(game._fleet_parked_snapshot().size() == 3)
		assert(game.fleet_apron.active == game.ELECTRIC_SEDAN)
		if "--automatic" in OS.get_cmdline_user_args():
			game.set_process(false)
			game.set_physics_process(false)
			var resumed = game.fleet_apron_route
			for frame in 800:
				game._process(.05)
				if game.fleet_apron.active < 0:
					break
			assert(resumed.cursor == resumed.count and game.fleet_apron.active < 0)
			assert(game.parked_cars[game.ELECTRIC_SEDAN].position.distance_to(resumed.sample(resumed.count).origin) < .001)
			print("Automatic checkpoint arrival passed")
			game._finish_quit(false)
			return
		if not takeover:
			game.fleet_apron.stop(game)
	else:
		game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game.ui.hide()
	var ids := [game.CLASSIC_ESTATE, game.CLASSIC_FASTBACK, game.ELECTRIC_SEDAN]
	var keys = game.CheckpointVehicles.keys(game.VEHICLE_SCENES_ALL)
	var rigs := {}
	for id in ids:
		var car: Node3D = game.parked_cars[id]
		var wheels: Array = game.fleet_apron.wheels(game, id).wheels
		assert(wheels.size() == 4)
		rigs[id] = WheelMotion.new(car, wheels)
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
	for id in ([] if resume_turn else game.WESTERN_ROW):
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
	var walker_start := {}
	for item in game.walker_data:
		if item.actor.visible:
			walker_start[item.actor] = item.actor.position
	var walkers_moved := {}
	var total := 0
	var rebuilds := 0
	var validation := PackedInt64Array()
	for returning in [false, true]:
		if returning:
			ids.reverse()
		if graphical:
			game.time_mode = int(returning)
			game._update_daylight(0)
		for id in ids:
			var rig: WheelMotion = rigs[id]
			var car: Node3D = game.parked_cars[id]
			var home: Transform3D = game.fleet_home_registry[id].pose
			var destination := home
			if not returning:
				destination.origin.x -= game.WESTERN_PITCH
			if resume_turn and not returning and id != game.ELECTRIC_SEDAN:
				assert(car.transform.is_equal_approx(destination))
				continue
			var replay: bool = resume_turn and not returning
			var route: Route = game._fleet_apron_plan(id, rig, returning, replay)
			assert(route != null)
			if replay:
				assert(route.cursor > 0 and route.cursor < route.count)
				assert(not route.recover({"key": keys[id], "returning": returning, "step": route.cursor + 1}, car.transform))
				assert(not route.recover({"key": keys[id], "returning": not returning, "step": route.cursor}, car.transform))
				for bad in [null, {}, 123, {"key": keys[id], "returning": returning, "step": -1},
						{"key": keys[id], "returning": returning, "step": route.count},
						{"key": keys[id], "returning": returning, "step": "1"}]:
					assert(not route.recover(bad, car.transform))
				assert(route.cursor == game.road_checkpoint.fleet_apron_v1.step)
				print("Recovered angled sedan and both displaced neighbours at step ", route.cursor)
				if takeover:
					await check_takeover(game, id, car)
					game._finish_quit(false)
					return
			game.fleet_apron_route = route
			var radius: float = rig.wheelbase / tan(STEER)
			var record := {"id": id, "key": keys[id], "pose": car.transform}
			var samples := 0
			var leg_index := 0
			var driver: FleetDriver
			if not takeover:
				driver = FleetDriver.new(game, car, id)
				assert(driver.rest.size() == (2 if id == game.CLASSIC_ESTATE else 5))
				if id == game.CLASSIC_FASTBACK:
					assert(not driver.glazing.is_empty())
					for surface: int in driver.glazing:
						assert(driver.cabin.get_active_material(surface).transparency == BaseMaterial3D.TRANSPARENCY_ALPHA)
				assert(driver.radius > .12 and driver.radius < .15)
			for leg in route.legs:
				var count := ceili(absf(leg.x) / STEP)
				var travel := route.travel(leg_index)
				rig.plan_arc(leg.y)
				var first := route.cursor - (0 if leg_index == 0 else route.ends[leg_index - 1])
				if first >= count:
					leg_index += 1
					continue
				for step in range(first, count):
					var pose := route.sample(route.cursor + 1)
					if step == first:
						while true:
							var ready := rig.steer(STEP * 1.6 if live else PI)
							var sum := 0.0
							for i in rig.wheels.size():
								if rig.points[i].z < 0:
									sum += rig.wheels[i].get_parent().rotation.y
							driver.pose(game, sum * .5)
							for arm: Node3D in driver.person.get_meta("arms"):
								var palm: Vector3 = arm.get_node("Hand").to_global(game.PALM_GRIP)
								assert(palm.distance_to(driver.grips[int(arm.position.x > 0)]) < .0001)
							if ready:
								break
							game._process(STEP)
					var previous := car.transform
					record.pose = pose
					if live:
						if leg_index == 0 and step == 10:
							check_blocker(game, record, car)
						var grid: Dictionary = game.walker_parked_grid_cache
						game._process(STEP)
						if step == 10:
							for actor: Node3D in walker_start:
								if actor.visible and actor.position.distance_to(walker_start[actor]) > .1:
									walkers_moved[actor] = true
						if not is_same(grid, game.walker_parked_grid_cache):
							rebuilds += 1
					var started := Time.get_ticks_usec()
					var placed: bool = game._restore_fleet_parked([record])
					validation.append(Time.get_ticks_usec() - started)
					assert(placed, str(id, " blocked at ", pose.origin))
					var old_wheels: Array[Basis] = []
					for pivot in rig.wheels:
						old_wheels.append(pivot.basis)
					rig.roll(travel)
					for i in rig.wheels.size():
						var pivot := rig.wheels[i]
						var chord := pose * rig.points[i] - previous * rig.points[i]
						var spin := old_wheels[i].x.dot(old_wheels[i].y.cross(pivot.basis.y))
						var tread := asin(spin) * float(pivot.get_meta("radius"))
						var bottom := pivot.global_basis.x.cross(Vector3.DOWN).normalized()
						var mid := bottom.rotated(Vector3.UP, -travel * leg.y * .5)
						assert((chord + mid * tread).length() < .00015, str(id, " tyre ", i, " slip ", chord + mid * tread))
					for point: Vector3 in rig.points:
						var wheel := pose * point
						assert(absf(game._surface_height(wheel.x, wheel.z) - home.origin.y) < .001)
					route.cursor += 1
					samples += 1
					if save_turn and id == game.ELECTRIC_SEDAN and leg_index == 1 and step == (count >> 1 if partial else count - 1):
						print("Saving mid-turn ", route.cursor, " ", car.transform)
						game._finish_quit(true)
						return
				if graphical and leg_index == 1:
					await capture(game, id, returning)
				leg_index += 1
			assert(car.position.distance_to(destination.origin) < .002)
			assert(car.basis.is_equal_approx(destination.basis))
			record.pose = destination
			assert(game._restore_fleet_parked([record]))
			assert(route.cursor == route.count)
			game.fleet_apron_route = null
			driver.detach(game)
			assert(not is_instance_valid(driver.person))
			for surface: int in driver.glazing:
				assert(driver.cabin.get_surface_override_material(surface) == driver.glazing[surface])
			for part: MeshInstance3D in driver.rest:
				assert(part.transform.is_equal_approx(driver.rest[part]))
			total += samples
			print("Car ", id, " to ", destination.origin, " radius ", radius, " samples ", samples)
		var snapshot: Array = game._fleet_parked_snapshot()
		assert(snapshot.size() == (0 if returning else ids.size()))
		assert(game._restore_fleet_parked(snapshot))
	if live:
		assert(traffic_start.distance_to(game.traffic_data[0].actor.position) > .1)
		print("Visible walkers displaced ", walkers_moved.size(), " of ", walker_start.size())
		assert(not walkers_moved.is_empty())
		print("Live grid rebuilds ", rebuilds, " during ", total, " travel steps")
	validation.sort()
	print("Placement microseconds median=", validation[total >> 1], " p99=", validation[floori(total * .99)])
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

func capture(game, id: int, returning: bool) -> void:
	var p: Vector3 = game.parked_cars[id].position
	game.camera.look_at_from_position(p + Vector3(3, 8, 10), p)
	game._update_parked_render_distance()
	for frame in 6:
		await process_frame
		await RenderingServer.frame_post_draw
	var file := "user://apron-%d-%d.png" % [id, int(returning)]
	assert(root.get_texture().get_image().save_png(file) == OK)
	game.camera.look_at_from_position(p + car_offset(game.parked_cars[id]), p + Vector3.UP)
	for frame in 6:
		await process_frame
		await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png("user://driver-%d-%d.png" % [id, int(returning)]) == OK)

func check_takeover(game, id: int, car: Node3D) -> void:
	var pose := car.transform
	game._change_seat()
	assert(game.walker.visible)
	var door := car.to_global(Vector3(-game.parked_sizes[id].x - .65, 0, game._parked_driver_door_z(id)))
	door.y = game._foot_height(door.x, door.z)
	assert(game._on_foot_clear(door), str("Door blocked ", door))
	game.walker.position = door
	assert(game._nearest_car() == id)
	game._change_seat()
	assert(game.vehicle_index == id and not game.walker.visible)
	assert(game.ambulance.visible and not car.visible and game.ambulance.transform.is_equal_approx(pose))
	assert(game.speed == 0 and game.steering == 0)
	assert(game.player_wheels.size() == 4)
	for wheel: Node3D in game.player_wheels:
		assert(absf(wheel.get_parent().rotation.y) < .001, str(wheel.get_path()))
	game._save_checkpoint()
	assert(game.road_checkpoint.vehicle == id)
	assert(not game.road_checkpoint.has("fleet_apron_v1"))
	for entry in game.road_checkpoint.fleet_parked_v1:
		assert(entry.id != id)
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.vehicle_index == id and not car.visible and game.ambulance.visible)
	assert(game.ambulance.transform.is_equal_approx(pose), str(game.ambulance.transform, " vs ", pose))
	game._change_seat()
	assert(car.visible and game.walker.visible and not game.ambulance.visible)
	assert(game._on_foot_clear(game.walker.position) and game._nearest_car() == id)
	game._change_seat()
	assert(game.vehicle_index == id and not car.visible)
	Input.action_press("ui_up")
	for frame in 20:
		game._drive(1.0 / 60)
	Input.action_release("ui_up")
	var displacement: Vector3 = game.ambulance.position - pose.origin
	assert(displacement.dot(-pose.basis.z) > .1, str("Failed to drive away ", displacement))
	if DisplayServer.get_name() != "headless":
		var target: Vector3 = game.ambulance.position + Vector3.UP
		game.camera.look_at_from_position(target + pose.basis * Vector3(-3.5, 1.6, -4.5), target)
		game._update_parked_render_distance()
		for frame in 6:
			await process_frame
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png("user://takeover.png") == OK)
	print("Angled sedan takeover, steering, save, resume, exit and drive passed ", displacement)

func car_offset(car: Node3D) -> Vector3:
	return car.basis * Vector3(-1.0, 1.45, -2.6)
