extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	seed(74)
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await game._start_game()
	game.set_process(false)
	game.traffic_data.clear()
	game.sound_on = false
	game.lights_on = false
	var tram = game.tram
	var parked: Array[AABB] = game._visible_parked_bounds()
	# Isolate one resident at the leading cab from the rest of the city.
	var resident: Node3D = game.santa
	var original := resident.transform
	var was_visible := resident.visible
	var pose: Transform3D = tram._track_pose(tram.distance)
	if not tram.long_main_bogies.is_empty():
		pose = tram.Articulation.front_pose(tram.track, tram.distance, tram.track.get_baked_length())
	resident.position = pose.origin - pose.basis.z
	for present in [true, false]:
		resident.visible = present
		var nearby: Array[AABB] = []
		for box: AABB in tram._street_users(parked):
			if box.has_point(resident.position):
				nearby.append(box)
		var step: float = tram._safe_tram_step(1.0, nearby, tram.track, tram.distance) if tram.long_main_bogies.is_empty() \
			else tram._safe_long_step(1.0, nearby, tram.track, tram.distance)
		if step != (0.0 if present else 1.0):
			printerr("Unexpected tram step ", step, " with resident visible=", present)
			quit(1)
			return
	resident.transform = original
	resident.visible = was_visible
	print("Tram stopped for visible resident and passed after hiding")
	var users: Array[AABB] = tram._street_users(parked)
	# Hiding only the visual model for distance culling must leave the
	# actor solid. Removing the actor must release the same footprint.
	var bmw: Dictionary = tram.road_cars[1]
	var body: Node3D = bmw.actor
	var before: Transform3D = body.transform
	var without_car: Array[AABB] = tram.car_bounds(body)
	var was_rendered: bool = bmw.model.visible
	bmw.model.hide()
	if tram.car_bounds().size() != without_car.size() + 1:
		printerr("Active avenue car has no collision footprint")
		quit(1)
		return
	bmw.model.visible = was_rendered
	body.hide()
	if tram.car_bounds() != without_car:
		printerr("Hidden avenue car still blocks the roadway")
		quit(1)
		return
	tram._advance_road_cars(.1, users, parked, true)
	if body.transform != before:
		printerr("Hidden avenue car continued moving")
		quit(1)
		return
	body.show()
	if tram.car_bounds().size() != without_car.size() + 1:
		printerr("Returning avenue car has no collision footprint")
		quit(1)
		return
	print("Avenue car footprint released and restored")
	var times: Array[int] = []
	for batch in 7:
		var start := Time.get_ticks_usec()
		for i in 200:
			tram._advance_road_cars(0.0,users,parked,true)
		times.append(Time.get_ticks_usec()-start)
	times.sort()
	print("Road cars us per stationary update ", times[3]/200.0)
	for car in tram.road_cars:
		if game.street_signals.vehicle_in_junction(game._traffic_bounds(car)): continue
		game.ambulance.transform = car.actor.transform.translated_local(Vector3(0,0,14))
		game.lights_on = true
		tram._advance_road_cars(.1,tram._street_users(parked),parked,true)
		if car.yield_target <= 0 or car.get("yield_offset",0.0) <= 0:
			printerr("No pull-over for ambulance")
			quit(1)
			return
		game.lights_on = false
		game.ambulance.position = Vector3(0,0,0)
		tram._advance_road_cars(.1,tram._street_users(parked),parked,true)
		if car.yield_target != 0 or not is_zero_approx(car.yield_offset):
			printerr("Stale yield after emergency ended")
			quit(1)
			return
		print("Pulled aside and returned")
		game._finish_quit(false)
		return
	quit(1)
