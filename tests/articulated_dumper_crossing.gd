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
	game._on_vehicle_selected(game.DUMPER)
	await game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	var fire: Dictionary
	for item in game.traffic_data:
		if item.model.scene_file_path == "res://vehicles/brandbil.glb":
			fire = item
			break
	assert(not fire.is_empty())
	game.traffic_data.clear()
	game.traffic_data.append(fire)
	var start: Transform3D = game.ambulance.transform
	var route := Curve3D.new()
	for x in [-25,25]:
		route.add_point(start * Vector3(x,0,5.9))
	fire.route = route
	fire.cruise = 16.0
	# Control uses the same early arrival with the dumper already clear.
	var cleared := start
	for trial in 3:
		var gap := 3.5 if trial == 1 else .5
		var control := trial == 2
		game.ambulance.transform = cleared if control else start
		game.speed = 0.0 if control else 15.2
		game.mouse_gas = not control
		fire.distance = 25.0 - fire.length - 1.7 - gap
		fire.speed = 16.0
		fire.yield_offset = 0.0
		game._place_traffic(fire)
		assert(fire.actor.is_visible_in_tree() and game.ambulance.is_visible_in_tree())
		var before := float(fire.distance)
		game._process(.25)
		var step: float = game.ambulance.position.distance_to(cleared.origin) if control else start.origin.distance_to(game.ambulance.position)
		var travel := float(fire.distance) - before
		print("AX40_CROSSING gap=",gap," dumper=",step," fire=",travel)
		if control:
			assert(step < .001 and travel > 3.5)
			continue
		assert(step > 3.3)
		cleared = game.ambulance.transform
		if gap < 1:
			assert(travel == 0 and fire.speed == 0)
			for tick in 10: game._process(.05)
			assert(fire.distance > before + .05)
		else:
			assert(travel > gap)
	# Use the live high bridge surface with a synthetic lower road beneath it.
	var route_above := Curve3D.new()
	route_above.add_point(Vector3(51,0,-48))
	route_above.add_point(Vector3(99,0,-48))
	fire.route = route_above
	fire.distance = 14.5
	fire.yield_offset = 0.0
	game._place_traffic(fire)
	var bridge: Transform3D = fire.actor.transform
	var half := Vector2(fire.width,fire.length)
	var over := bridge.translated_local(Vector3(0,0,-7))
	assert(bridge.origin.y > 5.5)
	game.ambulance.transform = Transform3D(Basis.IDENTITY, over.origin)
	game.dumper_vehicle.synchronize_from_actor()
	for height in [bridge.origin.y, 0.0, bridge.origin.y + game.HIGH_BRIDGE_RISE]:
		game.ambulance.position.y = height
		var separate: bool = height != bridge.origin.y
		assert(is_inf(game._traffic_gap_to_player(bridge,half)) == separate)
		assert(game._traffic_turn_hits_player(bridge,over,half) != separate)
		assert(game._crosses_moving_dumper(bridge,half,7.0,Vector3.FORWARD) != separate)
		print("AX40_DECK fire=",bridge.origin.y," dumper=",height," separate=",separate)
	game._finish_quit(false)
