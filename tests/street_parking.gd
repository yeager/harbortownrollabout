extends SceneTree

const Parking := preload("res://environment/street_parking.gd")

func _initialize() -> void:
	call_deferred("check_parking")

func check_parking() -> void:
	var world = load("res://main.tscn").instantiate()
	root.add_child(world)
	world._on_vehicle_selected(world.TAXI)
	world._start_game()
	world.set_process(false)
	for first in world.parked_cars.size():
		for second in range(first + 1, world.parked_cars.size()):
			if world._parked_bounds(first).intersects(world._parked_bounds(second)):
				printerr("Home parking bays overlap for ",world.VEHICLE_NAMES_ALL[first],
					" and ",world.VEHICLE_NAMES_ALL[second])
				quit(1)
				return
	var parked_models: Array[AABB] = []
	for vehicle: Node3D in world.parked_cars:
		parked_models.append(vehicle.global_transform * world._model_bounds(vehicle, vehicle))
	for first in parked_models.size():
		for second in range(first + 1, parked_models.size()):
			if parked_models[first].intersects(parked_models[second]):
				printerr("Parked model geometry overlaps for ", world.VEHICLE_NAMES_ALL[first],
					" and ", world.VEHICLE_NAMES_ALL[second])
				quit(1)
				return
	world.traffic_data.clear()
	var deck_mode := OS.get_environment("SteamDeck") == "1"
	var shadow_distance := 24.0 if deck_mode else 45.0
	if not world.city_sun.shadow_enabled or not is_equal_approx(world.city_sun.directional_shadow_max_distance, shadow_distance):
		printerr("Expected enabled sun shadows with a range of ", shadow_distance, " metres")
		quit(1)
		return
	if deck_mode:
		var parked: Node3D = world.parked_cars[0]
		var original_position := parked.position
		var walking_point := Vector3(28, world._foot_height(28, 0), 0)
		if not world._on_foot_clear(walking_point):
			printerr("The parked-car collision check needs a clear test point")
			quit(1)
			return
		parked.position = walking_point
		var geometry := parked.find_children("*", "GeometryInstance3D", true, false)
		var first: GeometryInstance3D = geometry.front()
		var original_layers := first.layers
		world.camera.global_position = parked.global_position + Vector3.RIGHT * 82.0
		world._update_parked_render_distance()
		if not parked.visible or not world._visible_parked_bounds().has(world._parked_bounds(0)) or geometry.any(func(part: GeometryInstance3D): return part.layers != 0):
			printerr("Distant parked vehicle must stop rendering as a whole and keep its collision bounds")
			quit(1)
			return
		if world._on_foot_clear(walking_point):
			printerr("The parked vehicle stopped blocking pedestrians when its graphics were culled")
			quit(1)
			return
		var long_view: CheckButton = world.get_node("GameSettings").find_child("LongViewDistance", true, false)
		long_view.button_pressed = true
		if world.camera.far != 4000.0 or first.layers != original_layers or world.culled_parked_layers.has(parked):
			printerr("Long view must restore the full parked vehicle at a distance")
			quit(1)
			return
		long_view.button_pressed = false
		if world.camera.far != 160.0 or first.layers != 0:
			printerr("Disabling long view must immediately restore the Deck render distance")
			quit(1)
			return
		world.camera.global_position = parked.global_position + Vector3.RIGHT * 77.0
		world._update_parked_render_distance()
		if first.layers != 0:
			printerr("Parked vehicle reappeared inside the transition band")
			quit(1)
			return
		world.camera.global_position = parked.global_position + Vector3.RIGHT * 74.0
		world._update_parked_render_distance()
		if first.layers != original_layers or world.culled_parked_layers.has(parked):
			printerr("Parked vehicle did not restore its render layers on approach")
			quit(1)
			return
		parked.position = world.camera.global_position + Vector3.RIGHT * 82.0
		world._update_parked_render_distance(.02)
		if first.layers != original_layers:
			printerr("The stationary camera did not defer an early scan")
			quit(1)
			return
		world._update_parked_render_distance(.09)
		if first.layers != 0:
			printerr("A moved parked vehicle was not culled on the timed scan")
			quit(1)
			return
		world.camera.global_position = parked.global_position + Vector3.RIGHT * 73.0
		world._update_parked_render_distance(.001)
		if first.layers != original_layers:
			printerr("A camera move did not force an immediate parked-vehicle scan")
			quit(1)
			return
		parked.position = original_position
		var coupe: Node3D = world.parked_cars[world.GULLWING]
		var doors: Array[GeometryInstance3D] = []
		for hinge in coupe.find_children("*GullwingHinge", "Node3D", true, false):
			for piece: GeometryInstance3D in hinge.find_children("*", "GeometryInstance3D", true, false):
				doors.append(piece)
		world.camera.global_position = coupe.global_position + Vector3.RIGHT * 74.0
		world._update_parked_render_distance()
		var layers := PackedInt32Array()
		for door in doors:
			layers.append(door.layers)
		world.camera.global_position = coupe.global_position + Vector3.RIGHT * 82.0
		world._update_parked_render_distance()
		if doors.is_empty() or layers.has(0) or doors.any(func(door: GeometryInstance3D): return door.layers != 0):
			printerr("Gullwing door geometry must be culled along with the parked body")
			quit(1)
			return
		world.camera.global_position = coupe.global_position + Vector3.RIGHT * 74.0
		world._update_parked_render_distance()
		for index in doors.size():
			if doors[index].layers != layers[index]:
				printerr("Gullwing door layers were not restored on approach")
				quit(1)
				return
	var bays := get_nodes_in_group("street_parking_bays")
	if bays.size() != 7:
		printerr("Expected seven street parking bays")
		quit(1)
		return
	for marker: Node3D in bays:
		var spot := marker.global_position
		var parked_body := AABB(spot + Vector3(-2.75, -.02, -1.03), Vector3(5.5, 2.3, 2.06))
		for obstacle: AABB in world.building_bounds + world.roadside_solids:
			if obstacle.intersects(parked_body):
				printerr("An obstacle occupies the parking bay on ", marker.get_parent().name)
				quit(1)
				return
		for trunk: Vector3 in world.trunks:
			if parked_body.grow(trunk.y).has_point(Vector3(trunk.x, .4, trunk.z)):
				printerr("A tree occupies the parking bay on ", marker.get_parent().name)
				quit(1)
				return
	for snow in [0.0, .95]:
		world.weather.snow = snow
		for bay: Node3D in bays:
			var street := bay.get_parent().name
			var direction := 1.0 if street == "Södra kajgatan" else -1.0
			if not drive_into_bay(world, bay.global_position, direction):
				printerr("The taxi could not park on ", street, " at ", bay.name, " with snow=", snow)
				quit(1)
				return
	print("The taxi parked within all seven white rectangles on dry asphalt and in heavy snow.")
	if OS.get_environment("SteamDeck") == "1":
		var long_view: CheckButton = world.get_node("GameSettings").find_child("LongViewDistance", true, false)
		long_view.button_pressed = true
		world.queue_free()
		await process_frame
		world = load("res://main.tscn").instantiate()
		root.add_child(world)
		var restored_switch: CheckButton = world.get_node("GameSettings").find_child("LongViewDistance", true, false)
		world._update_parked_render_distance()
		if not restored_switch.button_pressed or world.camera.far != 4000.0 or not world.culled_parked_layers.is_empty():
			printerr("The Deck did not restore long view and all parked vehicle graphics after restart")
			quit(1)
			return
		print("Long view and parked vehicle graphics were restored on restart.")
	world._finish_quit(false)

func drive_into_bay(world: Node, spot: Vector3, direction: float) -> bool:
	world.ambulance.position = spot + Vector3(-direction * 16.0, 0, -direction * 2.675)
	world.ambulance.rotation.y = -PI / 2.0 * direction
	world.speed = 1.9
	world.steering = 0.0
	world.brake_held = false
	world.mouse_brake = false
	for tick in 500:
		var error: Vector3 = spot - world.ambulance.position
		if error.x * direction < .09:
			break
		var target := Vector3(direction, 0, clampf(error.z * .26, -.4, .4)).normalized()
		var forward: Vector3 = -world.ambulance.basis.z
		world.mouse_steering = clampf(-forward.signed_angle_to(target, Vector3.UP) * 3.2, -.85, .85)
		world.mouse_gas = world.speed < 2.0
		world._drive(.04)
	world.mouse_gas = false
	world.mouse_steering = 0.0
	world.mouse_brake = true
	for tick in 30:
		if absf(world.speed) <= .05:
			break
		world._drive(.04)
	world.mouse_brake = false
	var offset: Vector3 = spot - world.ambulance.position
	var half_size: Vector2 = world._player_extent()
	return absf(world.speed) <= .05 \
		and absf(offset.x) + half_size.x < (Parking.BAY_LENGTH - Parking.STRIPE) * .5 \
		and absf(offset.z) + half_size.y < Parking.BAY_WIDTH * .5 - Parking.STRIPE
