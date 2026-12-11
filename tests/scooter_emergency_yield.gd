extends SceneTree

func _initialize() -> void: verify.call_deferred()

func verify() -> void:
	seed(2)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not game.is_node_ready(): await process_frame
	game.set_process(false)
	game._on_vehicle_selected(game.RECOVERY)
	game.start_button.pressed.emit()
	game.ambulance.hide()
	var rider: Dictionary
	var fire: Dictionary
	for item in game.traffic_data:
		if item.has("scooter"): rider = item
		elif item.model.scene_file_path == "res://vehicles/brandbil.glb": fire = item
	assert(not rider.is_empty() and not fire.is_empty() and fire.get("emergency",false))
	game.traffic_data.clear()
	game.traffic_data.append(fire)
	game.traffic_data.append(rider)
	fire.distance = fire.route.get_closest_offset(Vector3(-53.09113,0,-.150132))
	fire.speed = 0.0
	game._place_traffic(fire)
	rider.distance = rider.route.get_closest_offset(Vector3(-51.8,0,-6.234281))
	rider.yield_offset = .46
	rider.speed = 0.0
	game._place_traffic(rider)
	var start: Vector3 = rider.actor.position
	game._process(.1)
	assert(rider.speed>.05,"A scooter without a clear refuge must continue forward instead of blocking the emergency vehicle")
	var fire_start: Vector3 = fire.actor.position
	var fire_travel := 0.0
	var fire_previous: Vector3 = fire.actor.position
	for frame in 250:
		game._process(.1)
		assert(rider.scooter.riding_surface_clear(game,rider.actor.position,rider.actor.rotation.y,rider.actor.scale.y),"Emergency yielding sent the rider onto the sidewalk")
		assert(Geometry2D.intersect_polygons(footprint(rider),footprint(fire)).is_empty(),"The emergency vehicle and scooter overlapped")
		fire_travel += fire.actor.position.distance_to(fire_previous)
		fire_previous = fire.actor.position
	assert(rider.actor.position.distance_to(start)>3,"The rider did not leave the corner")
	print("Emergency yield final fire ",fire.actor.position," speed ",fire.speed," rider ",rider.actor.position," speed ",rider.speed," offset/target ",rider.get("yield_offset",0),"/",rider.get("yield_target",0))
	assert(fire_travel > 30.0 and fire.actor.position.distance_to(fire_start) > 20.0,"The emergency vehicle remained trapped behind the yielding road scooter")
	print("Scooter keeps moving to a safe refuge, stays off sidewalks and clears the emergency vehicle's route without overlap.")
	game._finish_quit(false)

func footprint(item: Dictionary) -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for corner: Vector3 in [Vector3(-item.width,0,-item.length),Vector3(item.width,0,-item.length),Vector3(item.width,0,item.length),Vector3(-item.width,0,item.length)]:
		var point: Vector3 = item.actor.global_transform * corner
		polygon.append(Vector2(point.x,point.z))
	return polygon
