extends SceneTree

const Trailer := preload("res://vehicles/semitrailer.gd")
const Truck := preload("res://vehicles/peterbild_379.glb")

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	var tractor := Truck.instantiate() as Node3D
	root.add_child(tractor)
	var trailer := Trailer.new(tractor)
	var film := preload("res://vehicles/trailer_reflective_red.tres")
	var white := preload("res://vehicles/trailer_reflective_white.tres")
	assert(film.shader == white.shader and film.shader != null)
	var finishes := []
	for rail: MeshInstance3D in tractor.find_children("Side rail reflective film*", "MeshInstance3D", true, false):
		finishes.append(rail.get_active_material(0))
	assert(film in finishes and white in finishes)
	assert(trailer.wheels.size() == 8)
	assert(is_equal_approx(trailer.axle_offset.z, -9.885))
	var hitch_offset := tractor.to_local(trailer.hitch.global_position)
	var original: Array[Basis] = []
	for wheel in trailer.wheels:
		assert(is_equal_approx(float(wheel.get_meta("radius")), .478))
		original.append(wheel.basis)
	tractor.position.z += .1
	trailer.advance()
	for i in trailer.wheels.size():
		var wheel := trailer.wheels[i]
		var step := wheel.basis * original[i].inverse()
		assert(absf(atan2(step.y.z, step.y.y) - .1 / .478) < .0001)
	tractor.position.z -= .1
	trailer.advance()
	for i in trailer.wheels.size():
		assert(trailer.wheels[i].basis.is_equal_approx(original[i]))
	trailer.advance()
	for i in trailer.wheels.size():
		assert(trailer.wheels[i].basis.is_equal_approx(original[i]))
	for turn in [1.0, -1.0]:
		tractor.transform = Transform3D.IDENTITY
		trailer.reset()
		for i in 45:
			tractor.rotate_y(turn * .012)
			tractor.position += tractor.basis.z * .16
			trailer.advance()
			assert(trailer.hitch.global_position.is_equal_approx(tractor.to_global(hitch_offset)))
		assert(trailer.hitch.rotation.y * turn < -.1)
		assert(absf(trailer.hitch.rotation.y) <= Trailer.MAX_ARTICULATION)
		for i in 120:
			tractor.rotate_y(turn * .02)
			tractor.position -= tractor.basis.z * .12
			trailer.advance()
			assert(absf(trailer.hitch.rotation.y) <= Trailer.MAX_ARTICULATION)
	# A shallow initial bend should straighten on a bridge just as on level ground.
	tractor.transform = Transform3D(Basis(Vector3.RIGHT, .35), Vector3.ZERO)
	trailer.reset(.01)
	for frame in 80:
		tractor.position += tractor.basis.z * .16
		trailer.advance()
		assert(absf(trailer.hitch.rotation.y) <= .01001)
	assert(absf(trailer.hitch.rotation.y) < .005)
	tractor.basis = Basis.IDENTITY
	tractor.position = Vector3(150,0,-40)
	trailer.reset()
	trailer.advance()
	assert(is_zero_approx(trailer.hitch.rotation.y))
	print("Peterbild semitrailer: fifth-wheel pivot, eight rolling wheels, forward, reverse and articulation limits verified.")
	tractor.free()
	await verify_main_scene()

func verify_main_scene() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	verify_airstrim_departure(game)
	verify_vehicle(game, game.PETERBILD, 10, 8)
	verify_vehicle(game, game.AIRSTRIM, 4, 4)
	print("Main scene: Peterbild and Airstrim wheel travel, rear collision and recovery verified.")
	await verify_airstrim_slope_resume(game)


func verify_airstrim_slope_resume(game: Node3D) -> void:
	var position := Vector3(62.0, game._surface_height(62.0, -45.65), -45.65)
	assert(absf(game._surface_height(63.0, position.z) - position.y) > .01)
	game.ambulance.global_position = position
	game.ambulance.rotation.y = -PI * .5
	game.speed = 0.0
	game.semitrailer.reset(.07)
	var pose: Transform3D = game.semitrailer.hitch.global_transform
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._resume_road_checkpoint()
	assert(game.vehicle_index == game.AIRSTRIM and game.ambulance.global_position.is_equal_approx(position))
	assert(game.semitrailer.hitch.global_transform.is_equal_approx(pose))
	assert(game.semitrailer.last_pose.is_equal_approx(pose))
	assert(is_equal_approx(game.semitrailer.hitch.rotation.y, .07))
	game._change_seat()
	assert(game.walker.visible, "The driver must be able to leave the camper on the incline")
	var landing: Vector3 = game.walker.global_position
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._resume_road_checkpoint()
	var parked: Node3D = game.parked_cars[game.AIRSTRIM]
	var hitch := parked.find_child("Trailer articulation", true, false) as Node3D
	assert(game.walker.visible and parked.visible and not game.ambulance.visible)
	assert(game.walker.global_position.is_equal_approx(landing))
	assert(hitch.global_transform.is_equal_approx(pose))
	game._change_seat()
	assert(not game.walker.visible and game.ambulance.visible)
	assert(game.semitrailer.last_pose.is_equal_approx(pose))
	print("Airstrim resumed on the bridge incline, both seated and on foot, with its original trailer angle.")
	game._finish_quit(false)

func verify_airstrim_departure(game) -> void:
	game._start_game()
	var parked: Node3D = game.parked_cars[game.AIRSTRIM]
	game.ambulance.hide()
	game.walker.show()
	game.walker.position = parked.to_global(game._road_entry_offset(game.AIRSTRIM, Vector3(-3, 0, -2.6)))
	game._change_seat()
	assert(game.vehicle_index == game.AIRSTRIM and game.ambulance.visible and not game.walker.visible)
	var start: Transform3D = game.ambulance.transform
	for departure in [Vector2(-1, 43.5), Vector2(1, 45.8), Vector2(-1, 45.8)]:
		var direction: float = departure.x
		game.ambulance.transform = start
		game.semitrailer.reset()
		game.speed = 0.0
		game.steering = 0.0
		var steer_action := "ui_left" if direction < 0 else "ui_right"
		var turning := false
		var straightening := false
		Input.action_press("ui_up", .62)
		for frame in 640:
			if not turning and game.ambulance.position.z < departure.y:
				Input.action_press(steer_action)
				turning = true
			if turning and not straightening and absf(game.ambulance.rotation.y) > 1.24:
				Input.action_release(steer_action)
				straightening = true
			game._drive(1.0 / 60.0)
			if straightening and direction * (game.ambulance.position.x - start.origin.x) >= 24.0:
				break
		Input.action_release("ui_up")
		Input.action_release(steer_action)
		assert(direction * (game.ambulance.position.x - start.origin.x) >= 24.0)
		var lane := Vector2(30.9, 35.0) if direction < 0 else Vector2(35.0, 39.1)
		# A deliberately early left turn must clear the wall and reach the road.
		if direction < 0 and departure.y > 44.0:
			lane = Vector2(30.9, 39.1)
		assert(game.ambulance.position.z > lane.x and game.ambulance.position.z < lane.y)
		var trailer: Trailer = game.semitrailer
		assert(trailer.last_pose.origin.z > lane.x and trailer.last_pose.origin.z < lane.y)
		assert(trailer.hitch.global_transform.is_equal_approx(trailer.last_pose))
	print("Airstrim and its caravan reached both lanes from the Dax parking space.")

func verify_vehicle(game, index: int, tractor_wheels: int, trailer_wheels: int) -> void:
	game.mode = "menu"
	var tile: Button = game.vehicle_selector.get_child(index)
	tile.pressed.emit()
	game.start_button.pressed.emit()
	assert(game.vehicle_index == index and game.player_wheels.size() == tractor_wheels)
	# The tractor's bumper reach and footprint both exclude the trailer.
	assert(game.rear_reach <= game.player_half_size.y + .0001)
	var trailer: Trailer = game.semitrailer
	assert(trailer.wheels.size() == trailer_wheels)
	var saved_pose: Transform3D = game.ambulance.global_transform
	game.vehicle_audio.update(game, .1)
	trailer.reset(.06)
	game.vehicle_audio.update(game, .1)
	assert(game.vehicle_audio.hitch_sound.playing)
	assert(game.vehicle_audio.hitch_sound.get_parent() == trailer.hitch)
	game.vehicle_audio.update(game, .1)
	assert(not game.vehicle_audio.hitch_sound.playing)
	var crossing: Vector3 = game.tram.crossing_centers()[0]
	game.ambulance.global_transform = Transform3D(Basis.looking_at(Vector3.RIGHT), crossing)
	trailer.reset()
	game.ambulance.global_position.x += crossing.x - trailer.wheels[0].global_position.x - 4.05
	trailer.reset()
	var old_hitch := trailer.last_pose
	var old_vehicle: Transform3D = game.ambulance.global_transform
	game.ambulance.global_position.x += .12
	trailer.advance()
	assert(not game.vehicle_audio.cross_rails(game, old_vehicle, .02))
	assert(game.vehicle_audio.cross_rails(game, old_vehicle, .02, old_hitch))
	check_trailer_splash(game, trailer)
	game.ambulance.global_transform = saved_pose
	trailer.reset()
	var behind := trailer.last_pose * trailer.local_bounds
	var wall := AABB(behind.position - Vector3(.35, 0, 0), Vector3(.25, behind.size.y, behind.size.z))
	var blockers: Array[AABB] = [wall]
	assert(game._semitrailer_hits_obstacle(Vector3.LEFT * .2, blockers))
	assert(not game._semitrailer_hits_obstacle(Vector3.RIGHT * .2, blockers))
	var traffic_car := Node3D.new()
	game.add_child(traffic_car)
	traffic_car.rotation.y = PI / 4.0
	traffic_car.position = Vector3(behind.position.x - 1.5, game.ambulance.position.y, behind.end.z + 1.5)
	var traffic_entry := {"actor": traffic_car, "width": .8, "length": 3.0}
	game.traffic_data.append(traffic_entry)
	var next_pose := trailer.predicted_pose(Vector3.LEFT * .2)
	assert((next_pose * trailer.local_bounds).intersects(game._traffic_bounds(traffic_entry)))
	var no_static_obstacles: Array[AABB] = []
	assert(not game._semitrailer_hits_obstacle(Vector3.LEFT * .2, no_static_obstacles))
	game.traffic_data.pop_back()
	traffic_car.free()
	var angled_pose := Transform3D(Basis(Vector3.UP, PI / 6.0), trailer.last_pose.origin)
	var broad_bounds := angled_pose * trailer.local_bounds
	var empty_corner := AABB(broad_bounds.position + Vector3(.02, .2, .02), Vector3(.12, .5, .12))
	assert(broad_bounds.intersects(empty_corner))
	assert(is_zero_approx(trailer.overlap_depth(angled_pose, empty_corner)))
	var trailer_center := angled_pose * trailer.local_bounds.get_center()
	assert(trailer.overlap_depth(angled_pose, AABB(trailer_center - Vector3.ONE * .1, Vector3.ONE * .2)) > 0.0)

	# Traffic should slow for the trailer even when the tow vehicle is far ahead.
	var trailer_pose := trailer.hitch.global_transform
	var center := trailer_pose * trailer.local_bounds.get_center()
	var traffic_reach := 2.0
	var traffic_width := .9
	var trailing_pose := Transform3D(trailer_pose.basis,
		center + trailer_pose.basis.z * (trailer.local_bounds.size.z * .5 + traffic_reach + 3.0))
	assert(absf(game._traffic_gap_to_player_trailer(trailing_pose, traffic_reach, traffic_width) - 3.0) < .001)
	trailing_pose.origin += trailer_pose.basis.x * (trailer.local_bounds.size.x * .5 + traffic_width + .2)
	assert(is_inf(game._traffic_gap_to_player_trailer(trailing_pose, traffic_reach, traffic_width)))

	var start: Vector3 = game.ambulance.position
	var initial_wheels: Array[Basis] = []
	for wheel in trailer.wheels:
		initial_wheels.append(wheel.basis)
	for reverse in [false, true]:
		game.speed = 0.0
		var pedal := "ui_down" if reverse else "ui_up"
		Input.action_press(pedal)
		for frame in 30:
			game._drive(1.0 / 60.0)
		Input.action_release(pedal)
		assert((game.ambulance.position.x - start.x) * (-1 if reverse else 1) > .1)
		start = game.ambulance.position
		for i in trailer.wheels.size():
			var wheel := trailer.wheels[i]
			var step := wheel.basis * initial_wheels[i].inverse()
			assert(atan2(step.y.z, step.y.y) * (-1 if reverse else 1) > .05)
			initial_wheels[i] = wheel.basis
	assert(game._recover_road_vehicle())
	assert(trailer.hitch.global_transform.is_equal_approx(trailer.last_pose))
	if index == game.AIRSTRIM:
		var ball := game.vehicle_model.find_child("Tow ball", true, false) as MeshInstance3D
		var coupler := trailer.hitch.find_child("Formed coupling head", true, false) as MeshInstance3D
		assert(coupler.get_aabb().has_point(coupler.to_local(ball.global_position)))
		for label in ["Jack swivel foot", "Jack ground plate"]:
			var foot := trailer.hitch.find_child(label, true, false) as MeshInstance3D
			assert((foot.global_transform * foot.get_aabb()).position.y > .38)

func check_trailer_splash(game, trailer: Trailer) -> void:
	var water := preload("res://scripts/street_puddles.gd").new()
	game.add_child(water)
	water.fill = 1.0
	trailer.reset(.27)
	var previous_hitch := trailer.last_pose
	var previous: Transform3D = game.ambulance.global_transform
	# Sweep the trailer across a wet patch while the tractor stays clear.
	trailer.reset(-.27)
	var center := trailer.wheels[0].global_position
	center.y = previous.origin.y
	var radius := Vector3(.5, 0, .5)
	water.cells[water._cell(center)] = [AABB(center - radius, radius * 2)]
	assert(not water.drive(previous, previous, game.player_wheels, .2))
	assert(water.drive(previous, previous, game.player_wheels, .2, trailer, previous_hitch))
	assert(water.player.playing)
	assert(not water.drive(previous, previous, game.player_wheels, .1, trailer, previous_hitch))
	assert(not water.drive(previous, previous, game.player_wheels, .3, trailer, trailer.last_pose))
	for direction in [1.0, -1.0]:
		previous = game.ambulance.global_transform
		previous_hitch = trailer.last_pose
		game.ambulance.global_position.x += direction * 1.5
		trailer.advance()
		var current: Transform3D = game.ambulance.global_transform
		center = trailer.wheels[0].global_position
		center.y = current.origin.y
		water.cells.clear()
		water.cells[water._cell(center)] = [AABB(center - radius, radius * 2)]
		assert(not water.drive(previous, current, game.player_wheels, .3))
		assert(water.drive(previous, current, game.player_wheels, .3, trailer, previous_hitch))
		assert(not water.drive(current, current, game.player_wheels, .3, trailer, trailer.last_pose))
	water.free()
