extends SceneTree

func _initialize() -> void:
	verify.call_deferred()

func verify() -> void:
	seed(2)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game._on_vehicle_selected(game.RECOVERY)
	game.start_button.pressed.emit()
	var rider_data: Dictionary
	for item in game.walker_data:
		if item.has("scooter"):
			rider_data = item
			break
	assert(not rider_data.is_empty() and rider_data.get("traffic_route",false))
	assert(game.traffic_data.has(rider_data), "Road scooter must participate in normal traffic")
	var rig: Node3D = rider_data.scooter
	var frame_mesh := rig.get_node("Traffic scooter frame") as MeshInstance3D
	var stem := rig.folding_pivot.get_node("Traffic scooter stem") as MeshInstance3D
	assert(frame_mesh.mesh.get_surface_count() == 2 and stem.mesh.get_surface_count() == 2)
	var originals := 0
	for part: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		if part.layers != 0:
			continue
		assert("indicator" not in str(part.name).to_lower())
		assert(part.get_active_material(0).resource_name in ["Graphite frame", "Folding joint powder-coated casting"])
		for wheel: Node3D in rig.wheels:
			assert(not wheel.is_ancestor_of(part))
		originals += 1
	assert(originals == 65 and not game.scooter.has_node("Traffic scooter frame"))
	var rider: Node3D = rider_data.actor
	var audio = game.vehicle_audio
	var expected: Dictionary = audio.scooter_profile
	var motor: AudioStreamPlayer3D = rider_data.motor_player
	print("Scooter traffic audio ", rider_data.motor_profile.engine, " ", rider_data.horn.stream.resource_path)
	if motor.stream != audio.loop(expected.engine) or rider_data.horn.stream != load(expected.horn):
		printerr("Traffic scooter needs its electric drive and bell")
		game._finish_quit(false, 1)
		return
	var route: Curve3D = rider_data.route
	var length := route.get_baked_length()
	assert(route.get_point_position(0).is_equal_approx(route.get_point_position(route.point_count-1)))
	for sample in 600:
		var distance := length * sample / 600.0
		var point := route.sample_baked(distance)
		var direction := point.direction_to(route.sample_baked(fposmod(distance+.1,length)))
		var yaw := atan2(-direction.x,-direction.z)
		assert(rider_data.scooter.riding_surface_clear(game,point,yaw,rider.scale.y), "Scooter circuit crosses a sidewalk at %s heading %s" % [point,direction])
		if absf(direction.x) > .99:
			assert((direction.x < 0 and point.z > -24) or (direction.x > 0 and point.z < -24), "Scooter is travelling against its lane")
	game.ambulance.transform = Transform3D(Basis.looking_at(Vector3.LEFT), Vector3(-20.15999,-.02,-2.350017))
	game.speed = 0
	rider_data.distance = route.get_closest_offset(Vector3(-24.20985,0,-3.65))
	rider_data.speed = rider_data.cruise
	game._place_traffic(rider_data)
	var listener: Vector3 = game.listener.global_position
	game.listener.global_position = rider.global_position
	audio.update(game, .1)
	assert(motor.playing and rider_data.motor_profile.kind == "electric")
	rider_data.speed = 0.0
	audio.update(game, .1)
	assert(not motor.playing)
	rider_data.speed = rider_data.cruise
	audio.update(game, .1)
	assert(motor.playing)
	game.listener.global_position = listener
	var passed_old_limit := false
	for frame in 400:
		game._process(.1)
		assert(rider_data.scooter.riding_surface_clear(game,rider.position,rider.rotation.y,rider.scale.y))
		assert(rider_data.scooter.helmet.is_visible_in_tree())
		passed_old_limit = passed_old_limit or rider.position.x < -43.2
	assert(passed_old_limit, "The scooter remains trapped at its former patrol endpoint")
	rider_data.yield_target = 2.0
	for frame in 40:
		game._move_traffic_yield(rider_data,.1,game._visible_parked_bounds())
		assert(rider_data.scooter.riding_surface_clear(game,rider.position,rider.rotation.y,rider.scale.y), "Emergency yielding sent the scooter onto a sidewalk")
	# Traffic-cycle recovery must keep reverse wheel roll and deck height valid.
	var all_traffic: Array[Dictionary] = game.traffic_data.duplicate()
	game.traffic_data.clear()
	game.traffic_data.append(rider_data)
	rider_data.distance = route.get_closest_offset(Vector3(-28,0,-44.8))
	rider_data.yield_offset = 0.0
	var clear_reverse_pose := false
	for sample in 600:
		rider_data.distance = length*sample/600.0
		game._place_traffic(rider_data)
		if game._traffic_can_reverse(rider_data,.3,game._visible_parked_bounds(),game.tram.rail_bounds()):
			clear_reverse_pose = true
			break
	assert(clear_reverse_pose, "The circuit has no safe straight reverse segment")
	rider_data.junction_reverse = .3
	var before: Basis = rider_data.scooter.wheels[0].basis
	var old_distance: float = rider_data.distance
	game._back_traffic_out(rider_data,.1,game._visible_parked_bounds(),game.tram.rail_bounds())
	var backed: float = fposmod(old_distance-rider_data.distance,length)
	assert(backed > .1, "A clear scooter could not back out of a traffic cycle")
	assert(rider_data.scooter.wheels[0].basis.is_equal_approx(before * Basis(Vector3.RIGHT,backed/(.118*rider.scale.y))))
	assert(not rider_data.scooter.speed_display.text.begins_with("-"))
	assert(absf(rider.position.y-game._surface_height(rider.position.x,rider.position.z)-game.Scooter.DECK_HEIGHT*rider.scale.y)<.001)
	game.traffic_data.clear()
	game.traffic_data.append_array(all_traffic)
	print("Scooter traffic circuit is closed, follows directional lanes, clears its former endpoint and stays off sidewalks when yielding.")
	game._finish_quit(false)
