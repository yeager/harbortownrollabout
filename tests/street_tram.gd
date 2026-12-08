extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func fail(reason: String) -> void:
	printerr(reason)
	quit(1)

func verify() -> void:
	var world = load("res://main.tscn").instantiate()
	root.add_child(world)
	world._start_game()
	var train = world.tram
	var length: float = train.track.get_baked_length()
	if length < 650 or train.stops.size()!=4 or train.road_cars.size()!=4:
		fail("Incomplete tram corridor")
		return
	train.stop_at_station(0)
	var stopped_distance: float = train.distance
	train.dwell = 1.5
	train.advance(.05, true, 1.0, 0.0)
	if train.door_chime.playing:
		fail("The door signal started before the departure cue")
		return
	train.advance(.10, true, 1.0, 0.0)
	if not train.door_chime.playing or train.door_chime.get_parent() != train.sections[1] \
			or train.distance != stopped_distance or train.velocity != 0.0:
		fail("The door signal must come from the middle car before the tram moves")
		return
	train.door_chime.stop()
	var leaves: Dictionary[Node3D, Vector3] = {}
	train.stop_at_station(0)
	for car in train.sections:
		for leaf: Node3D in car.find_children("Passenger sliding door leaf*", "Node3D", false, false):
			leaves[leaf] = leaf.position
	var departure_step: Node3D = train.full_main.cars[0].get_node("Sliding boarding step")
	for manual in [false, true]:
		train.stop_at_station(0)
		train.dwell = train.DOOR_TRAVEL_TIME
		train.advance(0.0, manual, 1.0, 0.0)
		if not departure_step.visible:
			fail("Expected the main train boarding step before the departure test")
			return
		train.advance(train.DOOR_TRAVEL_TIME * .5, manual, 1.0, 0.0)
		if train.distance != stopped_distance or train.velocity != 0.0:
			fail("The main train moved while closing its doors")
			return
		train.advance(train.DOOR_TRAVEL_TIME, manual, 1.0, 0.0)
		if train.distance != stopped_distance or train.velocity != 0.0 or departure_step.visible:
			fail("The main train moved before the doors and step retracted")
			return
		for leaf: Node3D in leaves:
			if not leaf.position.is_equal_approx(leaves[leaf]):
				fail("The main train released the stop with an open door")
				return
	for invalid in ["moving", "away from platform"]:
		train.stop_at_station(0)
		train.dwell = train.STOP_DURATION * .5
		if invalid == "moving":
			train.velocity = .25
		else:
			train.distance += .6
			train.place_sections()
		train.advance(.05, true, 0.0, 0.0)
		if train.open_station() != -1 or train.full_main.cars[0].get_node("Sliding boarding step").visible:
			fail("Doors and steps activated while " + invalid)
			return
	train.stop_at_station(0)
	for i in train.stations.size():
		var station: Node3D = train.stations[i]
		var toe := station.to_global(Vector3(2.81,0,-6.999))
		if absf(train.platform_height(toe)-world._surface_height(toe.x,toe.z)) > .002:
			fail("Step from road to ramp at stop "+str(i))
			return
		if world._on_foot_clear(station.to_global(Vector3(3.8,.29,.9))):
			fail("Can walk through shelter glass at stop "+str(i))
			return
		if not world._on_foot_clear(station.to_global(Vector3(2.8,.29,.9))):
			fail("Shelter blocks boarding aisle at stop "+str(i))
			return
		var signs = train.stations[i].find_children("*","Label3D",true,false)
		if signs.size()!=2 or signs[0].text!=train.STATION_NAMES[i] or signs[1].text!=train.STATION_NAMES[i]:
			fail("Incorrect platform sign at stop "+str(i))
			return
	for metre in ceili(length):
		var p: Vector3 = train.track.sample_baked(metre)
		if absf(p.y-world._surface_height(p.x,p.z))>.12:
			fail("Track not at street level at "+str(p))
			return
		for side in [-1,1]:
			var pose: Transform3D = train._carriageway_pose(metre,side)
			if world._surface_height(pose.origin.x,pose.origin.z)<-.1:
				fail("Traffic lane runs off-road at "+str(pose.origin))
				return
	world._change_seat()
	for stop in train.stations.size():
		train.stop_at_station(stop)
		train.advance(1, false, 0.0, 0.0)
		var station: Node3D = train.stations[stop]
		var deck: MeshInstance3D = station.get_node("Island platform")
		for center: Vector3 in train.full_main.doors.doorway_centers_at(deck):
			var z := station.to_local(center).z
			for approach in [-1, 1]:
				var doorway := station.to_global(Vector3(1.47, .29, z))
				world.walker.position = station.to_global(Vector3(2.8, .29, z + approach * .55))
				world.walker.look_at(Vector3(doorway.x, world.walker.position.y, doorway.z))
				Input.action_press("ui_up")
				for frame in 60:
					world._walk(1.0 / 60)
					if world.tram_mode == 1: break
				Input.action_release("ui_up")
				if world.tram_mode != 1:
					fail("Diagonal boarding failed at stop %d, door %.2f, side %d" % [stop, z, approach])
					return
				world._change_seat()
				if not world.walker.visible or train.platform_at(world.walker.position) != stop:
					fail("Alighting failed at stop " + str(stop))
					return
	train.stop_at_station(0)
	train.advance(1, false, 0.0, 0.0)
	var platform: Node3D = train.stations[0]
	world.walker.position = platform.to_global(Vector3(2.8,.29,train.PLATFORM_CENTER))
	world.walker.rotation.y = platform.global_rotation.y + PI / 2
	Input.action_press("ui_up")
	for frame in 60:
		world._walk(1.0/60)
		if world.tram_mode == 1: break
	Input.action_release("ui_up")
	if world.tram_mode != 1 or world.walker.visible:
		fail("Could not board through open doors")
		return
	var reached := 0
	var previous: int = train.next_stop
	var cab: Node3D = train.find_child("TramDriver", true, false)
	var driver := cab.get_node_or_null("Driver") as Node3D if cab else null
	if driver == null:
		fail("Missing driver in the front tram cab")
		return
	for cars: Array in [train.sections, train.return_sections]:
		var cab_driver := cars[0].find_child("TramDriver", true, false).get_node("Driver") as Node3D
		var driver_cab := cab_driver.get_parent().get_parent()
		var cushion := driver_cab.get_node("Tram driver seat cushion") as MeshInstance3D
		var footboard := driver_cab.get_node("Tram cab footboard") as MeshInstance3D
		var hips := cushion.to_local(cab_driver.to_global(Vector3(0,.64,0)))
		if absf(hips.y - cushion.get_aabb().end.y) > .02 or absf(hips.z) > .10:
			fail("A tram driver is detached from the seat cushion")
			return
		for boot_name in ["Left boot", "Right boot"]:
			var boot := cab_driver.get_node("Tram driver legs").get_node(boot_name) as MeshInstance3D
			var sole := boot.get_aabb().get_center()
			sole.y = boot.get_aabb().position.y
			if absf(footboard.to_local(boot.to_global(sole)).y - footboard.get_aabb().end.y) > .005:
				fail("A tram driver's shoe misses the footboard")
				return
		if train.full_main != null and train.full_return != null:
			# The full-length test checks every occupied cushion and its own floor height.
			continue
		var seated_count := 0
		for car: Node3D in cars:
			var group := car.find_child("SeatedPassengers", true, false) as Node3D
			if group == null:
				fail("Tram saloon is missing a passenger group")
				return
			for rider: Node3D in group.get_children():
				seated_count += 1
				for boot_name in ["Left boot", "Right boot"]:
					var boot := rider.get_node("Tram passenger legs").get_node(boot_name) as MeshInstance3D
					var sole := boot.get_aabb().get_center()
					sole.y = boot.get_aabb().position.y
					var saloon_sole := group.to_local(boot.to_global(sole))
					var floor_y := .586 if absf(saloon_sole.x) > .59 else .509
					if absf(saloon_sole.y - floor_y) > .005:
						fail("A tram passenger's shoe misses the saloon floor")
						return
		if seated_count == 0:
			fail("Expected passengers on both trains")
			return
	var driver_pose := driver.transform
	# A full circuit includes six independently timed junctions.
	for tick in 4200:
		train.advance(.1, false, 0.0, 0.0)
		if not driver.is_visible_in_tree() or not driver.transform.is_equal_approx(driver_pose):
			fail("The tram driver disappeared or moved away from the cab during service")
			return
		if world.tram.open_station()<0:
			world._change_seat()
			if world.tram_mode!=1:
				fail("Could leave train between stations")
				return
		if train.next_stop!=previous:
			var expected: String = train.STATION_NAMES[train.next_stop]
			if train.next_stop_display.text!=expected or train.front_display.text!=expected or train.rear_display.text!=expected or train.interior_displays.size()!=3:
				fail("Missing or incorrect destination display")
				return
			for display in train.interior_displays:
				if display.text!=expected:
					fail("Incorrect saloon display before "+expected)
					return
			reached+=1
			previous=train.next_stop
			if reached==4: break
	if reached != 4 or not is_equal_approx(train.distance, train.stops[0]):
		fail("Failed to complete four-stop service")
		return
	train.advance(1, false, 0.0, 0.0)
	world.free_drive = true
	world._refresh_ui()
	world.map_button.pressed.emit()
	var map: AcceptDialog = world.get_node("TownMap")
	if not map.visible:
		fail("Could not open the map aboard the tram")
		return
	var chart = map.get_child(0).get_child(0)
	chart.picked.emit(0)
	var destination_after_tram: Vector3 = chart.stops[0]
	if world.map_goal != destination_after_tram:
		fail("Could not choose a destination aboard the tram")
		return
	Input.action_press("pad_right")
	world._change_seat()
	var landing_heading: float = world.walker.rotation.y
	world._walk(.1)
	Input.action_release("pad_right")
	if not is_equal_approx(world.walker.rotation.y, landing_heading):
		fail("A held stick turned the player when leaving the tram")
		return
	if world.tram_mode!=0 or not world.walker.visible or train.platform_at(world.walker.position)!=0:
		fail("Could not alight on platform")
		return
	var landed: Vector3 = world.walker.global_position
	var chime: AudioStreamPlayer3D = train.door_chime
	var chime_position := chime.global_position
	if world.listener.get_parent() != world.walker or not world.listener.is_current() \
			or chime.get_parent() != train.sections[1] or chime.max_distance <= 0.0:
		fail("Alighting must move the live listener to the walker and leave the spatial chime on the tram")
		return
	world.walker.global_position = landed + Vector3.RIGHT * (chime.max_distance + 5.0)
	if not chime.global_position.is_equal_approx(chime_position) \
			or world.listener.global_position.distance_to(chime_position) <= chime.max_distance:
		fail("Walking away must leave the stationary door sound beyond audible range")
		return
	world.walker.global_position = landed
	world._update_route_arrows()
	if world.map_goal != destination_after_tram or not world.route_arrows.any(func(arrow): return arrow.visible):
		fail("Walking guidance did not resume after leaving the tram")
		return
	world.map_button.pressed.emit()
	var route: PackedVector2Array = chart.route_preview
	var platform_position := Vector2(world.walker.position.x, world.walker.position.z)
	var destination_point := Vector2(destination_after_tram.x, destination_after_tram.z)
	if route.size() < 2 or not route[0].is_equal_approx(platform_position) or not route[-1].is_equal_approx(destination_point):
		fail("Map route did not connect the player's position on the platform to the destination")
		return
	map.hide()
	# Stand on the track and verify service stops before the train reaches the player.
	var obstacle_offset := 30.0
	var ahead: Vector3 = train.track.sample_baked(obstacle_offset)
	world.walker.position = ahead
	for tick in 100: train.advance(.2, false, 0.0, 0.0)
	var nose_gap: float = obstacle_offset - train.distance - train.main_track_envelope().y
	if nose_gap < .25 or nose_gap > 2.0 or train.velocity > .01:
		fail("Unsafe approach to player on tracks at offset "+str(train.distance))
		return
	world.walker.position=platform.to_global(Vector3(2.8,.29,train.PLATFORM_CENTER))
	for tick in 30: train.advance(.2, true, 1.0, 0.0)
	if train.distance + train.main_track_envelope().y <= obstacle_offset:
		fail("Driver could not restart with clear track")
		return
	for role in [1, 2]:
		world._select_gallery_activity(role + 1)
		var saved_distance: float = train.distance
		var destination: int = train.next_stop
		world._save_checkpoint()
		world.free()
		world = load("res://main.tscn").instantiate()
		root.add_child(world)
		world._resume_road_checkpoint()
		train = world.tram
		if world.tram_mode != role or not is_equal_approx(saved_distance, train.distance) or train.next_stop != destination:
			fail("Lost tram trip after restart")
			return
		var mouse_hint := tr("Hold left mouse to accelerate or right mouse to brake.")
		if world.driving_hints.text.contains(mouse_hint) != (role == 2):
			fail("Tram mouse help does not match the player's role")
			return
		for frame in 60:
			train.advance(.05, role == 2, 1.0 if role == 2 else 0.0, 0.0)
		if train.distance <= saved_distance:
			fail("Resumed tram did not move")
			return
	var velocity_before: float = train.velocity
	Input.action_press("ui_down")
	world._process(.25)
	Input.action_release("ui_down")
	if train.velocity >= velocity_before:
		fail("The shared brake action did not slow the driven tram")
		return
	velocity_before = train.velocity
	world.phone.toggle()
	Input.action_press("ui_up")
	world._process(.25)
	world.phone.toggle()
	world._process(.25)
	Input.action_release("ui_up")
	if train.velocity > velocity_before:
		fail("The tram accelerated with the phone open or before the accelerator was released")
		return
	world._process(.01)
	velocity_before = train.velocity
	Input.action_press("ui_up")
	world._process(.25)
	Input.action_release("ui_up")
	if train.velocity <= velocity_before:
		fail("The shared accelerator action did not speed up the driven tram")
		return
	var exit_key := InputEventKey.new()
	exit_key.pressed = true
	exit_key.keycode = KEY_F
	world._unhandled_key_input(exit_key)
	if world.tram_mode != 2 or not world.tram_driver_exit_requested:
		fail("Driving exit request did not wait for the platform")
		return
	var exit_station: int = train.next_stop
	world._save_checkpoint()
	world.free()
	world = load("res://main.tscn").instantiate()
	root.add_child(world)
	world._resume_road_checkpoint()
	train = world.tram
	if world.tram_mode != 2 or not world.tram_driver_exit_requested or not world.seat_button.disabled:
		fail("The pending tram exit was lost after reload")
		return
	world.mouse_gas = true
	for tick in 1800:
		world._process(.05)
		if world.tram_mode == 0: break
	world.mouse_gas = false
	if world.tram_mode != 0 or not world.walker.visible or train.platform_at(world.walker.position) != exit_station:
		fail("The driver did not leave when the doors opened at the platform")
		return
	print("Verified ", snappedf(length,.1), " m of at-grade track, opposing traffic lanes, four station stops, boarding, alighting and person protection.")
	world._finish_quit(false)
