extends SceneTree

const Parking := preload("res://environment/street_parking.gd")

func _initialize() -> void:
	call_deferred("check_parking")

func check_parking() -> void:
	var world = load("res://main.tscn").instantiate()
	root.add_child(world)
	world._on_vehicle_selected(world.TAXI)
	await world._start_game()
	world.set_process(false)
	# This test checks the daytime preset; current-time defaults are tested separately.
	world.time_mode=0
	world._update_daylight(0)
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
	var parking_view: CheckButton = world.get_node("GameSettings").find_child("LimitParkedVehicleView", true, false)
	assert(parking_view.button_pressed == deck_mode)
	parking_view.button_pressed = true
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
	var warning_lamps := geometry.filter(func(part: Node) -> bool: return part.has_meta(&"warning_module"))
	assert(warning_lamps.size() == 12)
	var warning_lamp := warning_lamps[0] as GeometryInstance3D
	assert(not warning_lamp.visible)
	# A mesh may belong to multiple render layers and be intentionally hidden.
	var warning_layers := warning_lamp.layers
	warning_lamp.layers = 5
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
	if world.camera.far != (160.0 if deck_mode else 220.0) or first.layers != 0:
		printerr("Disabling long view must immediately restore the limited parking view")
		quit(1)
		return
	parking_view.button_pressed = false
	assert(first.layers == original_layers and world.culled_parked_layers.is_empty())
	parking_view.button_pressed = true
	assert(first.layers == 0)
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
	assert(warning_lamp.layers == 5 and not warning_lamp.visible,
		"Restoring a parked vehicle must restore its warning-light layers without turning on the LEDs")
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
	warning_lamp.layers = warning_layers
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
	var station_parking := world.get_node("Street parking/Stationsallén") as Node3D
	var road_edge: float = world.STATION_AVENUE_Z - world.ROAD_HALF
	var station_asphalt := station_parking.get_node("Parallel parking asphalt") as MeshInstance3D
	var station_bounds := station_asphalt.global_transform * station_asphalt.get_aabb()
	if absf(station_bounds.end.z - road_edge - .06) > .001:
		printerr("Station parking asphalt must meet the real avenue edge.")
		quit(1)
		return
	for stripe: MeshInstance3D in station_parking.find_children("White parking line*", "MeshInstance3D", false, false):
		var paint_bounds := stripe.global_transform * stripe.get_aabb()
		if paint_bounds.end.z > road_edge + .001:
			printerr("Station parking paint overlaps the avenue rather than lying on the bay.")
			quit(1)
			return
	var path := station_parking.get_node("Parking pavement") as MeshInstance3D
	var link := station_parking.get_node("Parkgatan pavement link") as MeshInstance3D
	var path_bounds := path.global_transform * path.get_aabb()
	var link_bounds := link.global_transform * link.get_aabb()
	# Walk from the parking path through the bend and onto the corner pavement.
	var bend_x := link_bounds.get_center().x
	var approach := PackedVector2Array([
		Vector2(path_bounds.end.x - .3, 26.65),
		Vector2(bend_x, 26.65),
		Vector2(bend_x, 28.45),
		Vector2(link_bounds.end.x + .3, 28.45),
	])
	if not check_pavement(world, "Stationsallén to Parkgatan", approach, Parking.STATION_WALK_TOP):
		quit(1)
		return
	for street in ["Norra kajgatan", "Södra kajgatan"]:
		var row: Node3D = world.get_node("Street parking/" + street)
		var quay_path := row.get_node("Parking pavement") as MeshInstance3D
		var bounds := quay_path.global_transform * quay_path.get_aabb()
		var centre_z := bounds.get_center().z
		var side := -1.0 if street == "Norra kajgatan" else 1.0
		var street_z: float = world.NORTH_QUAY_Z if side < 0.0 else world.SOUTH_QUAY_Z
		var roadside_z := street_z + side * (Parking.ROAD_EDGE + Parking.QUAY_WALK_WIDTH * .5)
		var west := bounds.position.x - Parking.QUAY_WALK_WIDTH * .5
		var east := bounds.end.x + Parking.QUAY_WALK_WIDTH * .5
		var quay_approach := PackedVector2Array([
			Vector2(west - Parking.QUAY_WALK_WIDTH, roadside_z),
			Vector2(west, roadside_z),
			Vector2(west, centre_z),
			Vector2(east, centre_z),
			Vector2(east, roadside_z),
			Vector2(east + Parking.QUAY_WALK_WIDTH, roadside_z),
		])
		if not check_pavement(world, street, quay_approach, bounds.end.y):
			quit(1)
			return
	var display := world.get_node("Street parking/Stationsallén display asphalt") as MeshInstance3D
	var display_bounds := display.global_transform * display.get_aabb()
	for index: int in [world.CHEVRAY_G20, world.SYBERTRAK]:
		var footprint: AABB = world._parked_bounds(index)
		if footprint.position.x < display_bounds.position.x or footprint.end.x > display_bounds.end.x \
				or footprint.position.z < display_bounds.position.z or footprint.end.z > road_edge:
			printerr("A station display vehicle leaves its asphalt or reaches the driving lane.")
			quit(1)
			return
	for step in range(57):
		var x := 7.0 + step * .25
		var point := Vector3(x, world._foot_height(x, 26.0), 26.0)
		if absf(point.y - Parking.STATION_WALK_TOP) > .001 or not world._on_foot_clear(point):
			printerr("The west station pavement is obstructed or stepped at ", point)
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
	long_view.button_pressed = true
	world.queue_free()
	await process_frame
	world = load("res://main.tscn").instantiate()
	root.add_child(world)
	var restored_switch: CheckButton = world.get_node("GameSettings").find_child("LongViewDistance", true, false)
	var restored_parking: CheckButton = world.get_node("GameSettings").find_child("LimitParkedVehicleView", true, false)
	world._update_parked_render_distance()
	if not restored_switch.button_pressed or not restored_parking.button_pressed or world.camera.far != 4000.0 or not world.culled_parked_layers.is_empty():
		printerr("The game did not restore long view and the parking preference after restart")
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

func check_pavement(world: Node3D, label: String, approach: PackedVector2Array, expected_height: float) -> bool:
	var samples := 0
	for segment in range(approach.size() - 1):
		var start := approach[segment]
		var finish := approach[segment + 1]
		var steps := ceili(start.distance_to(finish) / .025)
		for step in range(steps + 1):
			var coordinate := start.lerp(finish, float(step) / steps)
			var elevation: float = world._foot_height(coordinate.x, coordinate.y)
			if absf(elevation - expected_height) > .001 \
					or not world._on_foot_clear(Vector3(coordinate.x, elevation, coordinate.y)):
				printerr(label, " has a gap, step or obstruction at ", coordinate)
				return false
			samples += 1
	print(label, " verified at ", samples, " points.")
	return true
