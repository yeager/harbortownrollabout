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
	# This timetable fixture advances trains without the city traffic controller.
	# Controlled obstacle protection is tested below and in traffic_network_contacts.
	for item: Dictionary in world.traffic_data:
		item.actor.hide()
	world.traffic_data.clear()
	world.emergency_traffic.clear()
	var train = world.tram
	var length: float = train.track.get_baked_length()
	if length < 650 or train.stops.size()!=4 or train.road_cars.size()!=4:
		fail("Incomplete tram corridor")
		return
	if not verify_curved_road_support(world, train):
		return
	if not verify_curved_sidewalks(world, train):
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
	var migrated: float = train.migrate_trip_distance(187.0 * .5, 1)
	if absf(migrated - (train.stops[0] + train.stops[1]) * .5) > .001:
		fail("An older save must resume on the same interstation leg")
		return
	# The fast path must leave both rows of platforms reachable.
	var platform_gap: Vector2 = train.ground_platform_gap
	if platform_gap.x >= 0.0 or platform_gap.y <= 0.0:
		fail("The central street should be clear of projected tram platforms")
		return
	for i in train.stations.size():
		var station: Node3D = train.stations[i]
		# Check the walking query just inside every platform corner, including tilted stops.
		for x in [train.PLATFORM_INNER_X + .002, train.PLATFORM_OUTER_X - .002]:
			for z in [train.RAMP_START + .002, train.PLATFORM_END - .002]:
				var ground := station.to_global(Vector3(x, 0, z))
				var up := station.global_basis.y
				ground -= up * (ground.y / up.y)
				ground.y = 0.0
				if (ground.z > platform_gap.x and ground.z < platform_gap.y) or not is_finite(train.platform_height(ground)):
					fail("Missing ground support at a projected platform corner")
					return
		var walkway := station.get_node_or_null("Platform median walkway") as MeshInstance3D
		if walkway == null:
			fail("Missing paved pedestrian approach at stop " + str(i))
			return
		var bounds := walkway.global_transform * walkway.get_aabb()
		for offset in [-4.3, -3.25, 0.0, 3.25, 4.3]:
			var sample: Vector3 = walkway.global_position + Vector3.BACK * offset
			var height: float = world._surface_height(sample.x, sample.z)
			if absf(height - bounds.end.y) > .001 or height <= .008 or height >= .055:
				fail("The paved approach has a gap or intersects a rail head at stop " + str(i))
				return
		var toe := station.to_global(Vector3(2.81,0,train.RAMP_START+.001))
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
		for index in train.sections.size():
			var car: Node3D = train.sections[index]
			var door_z: float = train.main_door_z(index)
			for side in [-1,1]:
				var doorway := car.to_global(Vector3(1.5,.29,door_z))
				world.walker.position = car.to_global(Vector3(2.8,.29,door_z+side*.55))
				world.walker.look_at(Vector3(doorway.x,world.walker.position.y,doorway.z))
				Input.action_press("ui_up")
				for frame in 60:
					world._walk(1.0/60, world.tram.rail_bounds())
					if world.tram_mode == 1: break
				Input.action_release("ui_up")
				if world.tram_mode != 1:
					fail("Diagonal boarding failed at stop %d, car %s, side %d" % [stop,car.name,side])
					return
				world._change_seat()
				if not world.walker.visible or train.platform_at(world.walker.position) != stop:
					fail("Alighting failed at stop "+str(stop))
					return
	train.stop_at_station(0)
	train.advance(1, false, 0.0, 0.0)
	var platform: Node3D = train.stations[0]
	var middle: Node3D = train.sections[1]
	var doorway := middle.to_global(Vector3(1.5, .29, train.main_door_z(1)))
	world.walker.position = middle.to_global(Vector3(2.8, .29, train.main_door_z(1)))
	world.walker.look_at(Vector3(doorway.x, world.walker.position.y, doorway.z))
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
	var cab: Node3D = train.sections[0].find_child("TramDriver", true, false)
	var driver := cab.get_node_or_null("Driver") as Node3D if cab else null
	if driver == null:
		fail("Missing driver in the front tram cab")
		return
	for cars: Array in [train.sections, train.return_sections]:
		var cab_driver := cars[0].find_child("TramDriver", true, false).get_node("Driver") as Node3D
		var driver_cab := cab_driver.get_parent().get_parent()
		var rear_console := cars[2].find_child("Driver console", true, false) as Node3D
		if rear_console == null or cars[2].find_child("TramDriver", true, false) != null:
			fail("Expected a complete, unoccupied rear cab on each tram")
			return
		var rear_cab := rear_console.get_parent()
		var rear_shell := rear_cab.find_child("Swept cab shell*", true, false) as MeshInstance3D
		var glazed := false
		for surface in rear_shell.mesh.get_surface_count():
			var glass := rear_shell.get_surface_override_material(surface) as StandardMaterial3D
			if glass and glass.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA:
				glazed = true
		if not glazed or not rear_cab.has_node("Tram driver seat cushion") \
				or not rear_cab.has_node("Traction lever grip") or not rear_cab.has_node("Tram console display"):
			fail("Rear cab is missing transparent glazing, seating or controls")
			return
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
					var floor_y := .525
					for housing: Node3D in car.get_children():
						if not housing.has_meta("wheel_housing"):
							continue
						var bounds: AABB = housing.transform * housing.get_aabb()
						if bounds.has_point(Vector3(saloon_sole.x, .60, saloon_sole.z)):
							floor_y = bounds.end.y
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
				if display.text != world.tr("Next stop: %s") % world.tr(expected):
					fail("Incorrect saloon display before "+expected)
					return
			reached+=1
			previous=train.next_stop
			if reached==4: break
	if reached!=4 or not is_equal_approx(train.distance, train.stops[0]):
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
	var person_offset := fposmod(train.stops[0] + train.signal_extents().x + 16.0, length)
	var ahead: Vector3 = train.track.sample_baked(person_offset)
	world.walker.position = ahead
	for tick in 100: train.advance(.2, false, 0.0, 0.0)
	var gap: float = fposmod(person_offset - train.distance, length) - train.signal_extents().x
	if gap < -.10 or gap > 8.0 or train.velocity > .01:
		fail("Unsafe approach to player on tracks at offset "+str(train.distance))
		return
	var front: Node3D = train.sections.front()
	var blocked_pose := front.transform
	train.place_sections()
	if not front.transform.is_equal_approx(blocked_pose):
		fail("The cab moved beyond its recorded stop while blocked")
		return
	world.walker.position=platform.to_global(Vector3(2.8,.29,0))
	for tick in 30: train.advance(.2, true, 1.0, 0.0)
	if fposmod(train.distance - train.stops[0], length) <= 16.0:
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
	if train.main_cab_controls.angle >= 0.0 or train.main_cab_controls.readout.text != str(roundi(train.velocity * 3.6)):
		fail("The cab lever or speed display did not follow braking")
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
	if train.main_cab_controls.angle <= 0.0 or train.main_cab_controls.readout.text != str(roundi(train.velocity * 3.6)):
		fail("The cab lever or speed display did not follow acceleration")
		return
	var camera_key := InputEventKey.new()
	camera_key.pressed = true
	camera_key.keycode = KEY_C
	world._unhandled_key_input(camera_key)
	var current_driver: Node3D = train.sections[0].find_child("TramDriver", true, false)
	if not world.tram_cab_view or current_driver.visible or world.camera.global_position.distance_to(current_driver.get_parent().to_global(Vector3(0, 1.77, -2.36))) > .02:
		fail("The cab camera did not move to the driver's eye level")
		return
	world._unhandled_key_input(camera_key)
	if world.tram_cab_view or not current_driver.visible:
		fail("Leaving the cab camera did not restore the driver")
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

func verify_curved_road_support(world: Node3D, train: Node3D) -> bool:
	var connectors := train.find_children("Curved avenue road connection*", "MeshInstance3D", false, false)
	var faces := PackedVector3Array()
	for connector: MeshInstance3D in connectors:
		for vertex in connector.mesh.get_faces():
			faces.append(connector.to_global(vertex))
	var asphalt_samples := 0
	var exposed_ground_samples := 0
	var points := PackedVector3Array()
	for connector: MeshInstance3D in connectors:
		var bounds := (connector.global_transform * connector.get_aabb()).grow(.35)
		for ix in range(1, 8):
			for iz in range(1, 8):
				points.append(bounds.position + Vector3(bounds.size.x * ix / 8.0, 1, bounds.size.z * iz / 8.0))
	# Also sample each triangle so asphalt coverage is independent of mesh batching.
	for i in range(0, faces.size(), 3):
		points.append((faces[i] + faces[i + 1] + faces[i + 2]) / 3.0 + Vector3.UP)
	for point in points:
		var covered := false
		for floor: AABB in world.driving_surfaces:
			var footprint := Rect2(Vector2(floor.position.x, floor.position.z), Vector2(floor.size.x, floor.size.z))
			if footprint.has_point(Vector2(point.x, point.z)) and floor.end.y >= train.CURVED_ROAD_TOP:
				covered = true
				break
		if covered:
			continue
		var hits_asphalt := false
		for face in range(0, faces.size(), 3):
			if Geometry3D.ray_intersects_triangle(point, Vector3.DOWN, faces[face], faces[face + 1], faces[face + 2]) != null:
				hits_asphalt = true
				break
		var has_support := is_equal_approx(world._surface_height(point.x, point.z), train.CURVED_ROAD_TOP)
		if hits_asphalt != has_support:
			fail("Curved road height disagrees with visible asphalt at %s" % point)
			return false
		if hits_asphalt:
			asphalt_samples += 1
		else:
			exposed_ground_samples += 1
	if asphalt_samples == 0 or exposed_ground_samples == 0:
		fail("Curved-road test did not cover both asphalt and exposed ground")
		return false
	print("Curved connections: %d asphalt samples and %d ground samples checked." % [asphalt_samples, exposed_ground_samples])
	return true

func verify_curved_sidewalks(world: Node3D, train: Node3D) -> bool:
	var checked := 0
	for corner in [
		[Vector2(train.WEST + train.RADIUS, train.SOUTH - train.RADIUS), PI * .5],
		[Vector2(train.WEST + train.RADIUS, train.NORTH + train.RADIUS), PI],
		[Vector2(train.EAST - train.RADIUS, train.NORTH + train.RADIUS), PI * 1.5],
		[Vector2(train.EAST - train.RADIUS, train.SOUTH - train.RADIUS), 0.0],
	]:
		var centre: Vector2 = corner[0]
		var radius: float = train.RADIUS - world.TRAM_AVENUE_HALF - 1.4
		for i in range(-1, 26):
			var angle: float = corner[1] + PI * clampi(i, 0, 24) / 48.0
			var radial := Vector2.from_angle(angle)
			var tangent := Vector2(-radial.y, radial.x)
			var point := centre + radial * radius
			if i < 0:
				point -= tangent * .08
			elif i > 24:
				point += tangent * .08
			if not is_equal_approx(world._surface_height(point.x, point.y), train.CURVED_WALK_TOP):
				fail("Curved sidewalk has a gap or mismatched height at %s" % point)
				return false
			checked += 1
	print("Four curved sidewalks and eight joins verified at %d points." % checked)
	return true
