extends SceneTree
## Run from the imported project with godot --headless --script res://tests/water_exit.gd

func _initialize() -> void:
	call_deferred("check_exits")

func check_exits() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if "--bridge-contact-only" in OS.get_cmdline_user_args():
		quit(0 if check_land_vehicles(game, true) else 1)
		return
	game._start_game()
	var harbor_only := "--harbor-only" in OS.get_cmdline_user_args()
	if not harbor_only and not check_traffic_circuits(game):
		quit(1)
		return
	game.traffic_data.clear()
	if not harbor_only and not check_land_vehicles(game):
		return
	game.mode = "menu"
	game._on_vehicle_selected(0)
	game._start_game()
	game.traffic_data.clear()
	for center_z in [0.0, -48.0]:
		for side in [-1.0, 1.0]:
			var z: float = center_z + side * 4.1
			game.ambulance.position = Vector3(71, game._surface_height(71, z), z)
			game.ambulance.rotation.y = -side * PI / 2
			game._change_seat()
			if not game.walker.visible or absf(game.walker.position.z - center_z) > 4.9:
				printerr("Expected player on bridge after leaving car at ", game.ambulance.position)
				quit(1)
				return
			game._change_seat()
			if game.walker.visible:
				printerr("Could not return to the car from the bridge")
				quit(1)
				return
	game.free_drive = true
	game.map_goal = game.FOUNTAIN_APPROACH
	game.ambulance.position = game.FOUNTAIN_APPROACH + Vector3.FORWARD * 2.5
	game._update_route_arrows()
	if game.map_goal != game.FOUNTAIN_APPROACH or game.route_arrows[0].visible:
		printerr("Parking near the fountain should preserve the walking destination")
		quit(1)
		return
	game.walker.show()
	game.walker.position = game.ambulance.position
	game._update_route_arrows()
	if not game.route_arrows[0].visible:
		printerr("Walking directions to the fountain are missing")
		quit(1)
		return
	game.walker.position = game.FOUNTAIN_APPROACH
	game._update_route_arrows()
	if game.map_goal.is_finite() or game.route_arrows[0].visible:
		printerr("Walking to the fountain did not finish navigation")
		quit(1)
		return
	game.walker.hide()
	game.map_goal = game.LAUNCH_MAP_STOP
	game.ambulance.position = game.LAUNCH_ROAD_STOP
	for heading: float in [0.0, PI]:
		game.ambulance.rotation.y = heading
		game._update_route_arrows()
		if game.map_goal != game.LAUNCH_MAP_STOP or game.route_arrows[0].visible:
			printerr("Arriving at the parking bay did not preserve the motorboat as a walking destination")
			quit(1)
			return
		game._change_seat()
		game._update_route_arrows()
		if not game.walker.visible or not game.route_arrows[0].visible:
			printerr("Walking guidance did not start at the motorboat parking bay")
			quit(1)
			return
		if is_zero_approx(heading):
			var saved_walk: Vector3 = game.walker.position
			var time_choices: Node = game.find_child("TimeChoices", true, false)
			time_choices.get_child(0).button_pressed = true
			time_choices.get_child(0).pressed.emit()
			assert(game._launch_at_berth() and game.time_mode == 0)
			var moored_pose: Transform3D = game.launch.transform
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			time_choices = game.find_child("TimeChoices", true, false)
			assert(game.time_mode == 0)
			assert(game.mode == "menu" and time_choices.get_child(0).button_pressed)
			time_choices.get_child(1).button_pressed = true
			time_choices.get_child(1).pressed.emit()
			game._resume_road_checkpoint()
			game.traffic_data.clear()
			assert(game.time_mode == 1 and time_choices.get_child(1).button_pressed)
			assert(not game.boating and game._launch_at_berth() and game.launch.transform.is_equal_approx(moored_pose))
			game._update_daylight(0.0)
			assert(is_equal_approx(game.last_night, 1.0))
			print("Moored motorboat kept its berth and heading after changing to night and resuming.")
			if not game.walker.visible or not game.walker.position.is_equal_approx(saved_walk) or game.map_goal != game.LAUNCH_MAP_STOP or not game.route_arrows[0].visible:
				printerr("Guidance to the motorboat was lost when resuming beside the parked car")
				quit(1)
				return
		var walk_start := Vector2(game.walker.position.x, game.walker.position.z)
		var path: PackedVector2Array = game._launch_walking_path(walk_start)
		game.map_button.pressed.emit()
		var parking_map := game.get_node("TownMap") as AcceptDialog
		var parking_chart = parking_map.find_child("TownMapChart", true, false)
		if parking_chart.route_preview != path:
			printerr("The town map and walking arrows disagreed at the motorboat parking bay")
			quit(1)
			return
		parking_map.hide()
		for segment in range(1, path.size()):
			var steps := maxi(1, ceili(path[segment-1].distance_to(path[segment]) / .25))
			for step in range(1, steps + 1):
				var sample := path[segment-1].lerp(path[segment], float(step) / steps)
				var foot := Vector3(sample.x, game._foot_height(sample.x, sample.y), sample.y)
				if not game._on_foot_clear(foot):
					printerr("Motorboat walking guidance crosses an obstruction at ", foot)
					quit(1)
					return
		game._change_seat()
		if game.walker.visible:
			printerr("Could not re-enter the car at the motorboat parking bay")
			quit(1)
			return
	game._select_gallery_activity(4)
	game.walker.hide()
	game.launch.position = Vector3(71, 0, 25)
	game._process(0)
	if game.seat_button.visible:
		printerr("The disembark button was visible offshore")
		quit(1)
		return
	game._change_seat()
	if game.walker.visible or not game.boating or game.listener.get_parent() != game.launch:
		printerr("Player left the motorboat over open water")
		quit(1)
		return
	game.launch.rotation.y = .7
	var saved_pose: Transform3D = game.launch.transform
	game.camera_button.pressed.emit()
	assert(game.boat_cab_view)
	game.cockpit_look = Vector2(.5, -.2)
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.boating or game.listener.get_parent() != game.launch or not game.launch.transform.is_equal_approx(saved_pose):
		printerr("Boat position, heading or controls lost after reopening")
		quit(1)
		return
	if not check_helm_restore(game):
		quit(1)
		return
	game.camera_button.pressed.emit()
	var phone_pose: Transform3D = game.launch.transform
	game.phone.toggle()
	Input.action_press("ui_up")
	Input.action_press("ui_left")
	game._drive_launch(.25)
	Input.action_release("ui_left")
	game.phone.toggle()
	game._drive_launch(.25)
	Input.action_release("ui_up")
	if not game.launch.transform.is_equal_approx(phone_pose) or not is_zero_approx(game.launch_speed):
		printerr("Motorboat responded to driving keys while the phone was open")
		quit(1)
		return
	game.mouse_gas = true
	for frame in 60:
		game._process(1.0 / 60)
	if game.launch.position.distance_to(saved_pose.origin) < .3:
		printerr("Boat did not move after reopening")
		quit(1)
		return
	if not check_boat_bridges(game):
		quit(1)
		return
	var motorboat_pose: Transform3D = game.launch.transform
	game.launch.transform = Transform3D(Basis.IDENTITY, game.LAUNCH_BERTH)
	game._select_police_boat(true)
	game.camera_button.pressed.emit()
	assert(game.boat_cab_view)
	game.cockpit_look = Vector2(-.5, .2)
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if not game.police_boating or not check_helm_restore(game):
		quit(1)
		return
	print("Both boats restored the saved helm view looking straight ahead.")
	game.camera_button.pressed.emit()
	game.mouse_gas = true
	if not check_boat_bridges(game):
		quit(1)
		return
	game._select_police_boat(false)
	assert(game.launch.position.is_equal_approx(game.LAUNCH_BERTH))
	game.launch.transform = motorboat_pose
	var ferry_bounds: AABB = game.ferry.global_transform * game.ferry_hull_bounds
	game.launch.position = Vector3(77, -.94, ferry_bounds.get_center().z)
	game.launch.rotation.y = PI * .5
	game.launch_speed = 0.0
	for frame in 260:
		game._drive_launch(1.0 / 60.0)
	if game.launch.position.x > 75.0 or game.launch.position.x - 2.7 < ferry_bounds.end.x - .01 or not is_zero_approx(game.launch_speed):
		printerr("The motorboat did not stop before Lotten: ", game.launch.position, " bounds=", ferry_bounds)
		quit(1)
		return
	var berth: Dictionary = game.moorings[3]
	var moored: Node3D = berth.boat
	var moored_bounds: AABB = moored.global_transform * berth.hull_bounds
	game.launch.position = Vector3(73, -.94, moored.position.z)
	game.launch.rotation.y = -PI * .5
	game.launch_speed = 0.0
	for frame in 240:
		game._drive_launch(1.0 / 60.0)
	if game.launch.position.x < 74.0 or game.launch.position.x + 2.7 > moored_bounds.position.x + .01 or not is_zero_approx(game.launch_speed):
		printerr("Motorboat did not stop before the moored hull: ", game.launch.position, " speed=", game.launch_speed, " bounds=", moored_bounds)
		quit(1)
		return
	var blocked_at: float = game.launch.position.x
	game.mouse_gas = false
	game.mouse_brake = true
	for frame in 60:
		game._drive_launch(1.0 / 60.0)
	if game.launch.position.x > blocked_at - .5 or game.launch_speed >= 0.0:
		printerr("The motorboat could not reverse away from the moored hull")
		quit(1)
		return
	game.mouse_brake = false
	game.mouse_gas = true
	game.launch.position = Vector3(76, -.94, game.LAUNCH_LANDING.y)
	game.launch.rotation.y = -PI * .5
	game.launch_speed = 4.0
	for frame in 60:
		game._drive_launch(1.0 / 60.0)
	if game.launch.position.x > game.LAUNCH_PIER.position.x - 2.69 or not is_zero_approx(game.launch_speed):
		printerr("The motorboat bow passed through the pier")
		quit(1)
		return
	var stopped_x: float = game.launch.position.x
	game.mouse_gas = false
	game.mouse_brake = true
	for frame in 60:
		game._drive_launch(1.0 / 60.0)
	game.mouse_brake = false
	if game.launch.position.x >= stopped_x - .5 or game.launch_speed >= 0.0:
		printerr("The motorboat could not reverse away from the pier")
		quit(1)
		return
	game._recover_position()
	game._update_moorings(0.0)
	var recovered_wash: Vector3 = game.water_finish.get_shader_parameter("launch_propeller_wash")
	if not is_zero_approx(recovered_wash.z) or not is_zero_approx(float(game.water_finish.get_shader_parameter("wake_strength"))):
		printerr("Returning the motorboat to its berth must clear propeller wash and wake")
		quit(1)
		return
	if not game.seat_button.visible or game.seat_button.disabled:
		printerr("The disembark button was unavailable at the berth")
		quit(1)
		return
	var approach_berth: Vector3 = game.LAUNCH_BERTH
	game.launch.position = approach_berth + Vector3(-.5, 0, 3)
	game.launch.rotation.y = -.16
	assert(not game._launch_at_berth())
	for frame in 360:
		game.mouse_gas = game.launch.position.z > approach_berth.z + .45 and game.launch_speed < 1.1
		game._drive_launch(1.0 / 60.0)
		if game.launch.position.z <= approach_berth.z + .45:
			break
	game.mouse_gas = false
	for frame in 90:
		game._drive_launch(1.0 / 60.0)
		if is_zero_approx(game.launch_speed):
			break
	game._process(0.0)
	if game.launch.position.z > approach_berth.z + .45 or not game._launch_at_berth() or game.seat_button.disabled:
		printerr("Could not stop at the motorboat berth after a shallow approach: ", game.launch.position)
		quit(1)
		return
	game.free_drive = true
	game.map_goal = game.TARGETS[0]
	game._change_seat()
	if game.boating or not game.walker.visible or not game._feet_supported(game.walker.position):
		printerr("Could not step onto the motorboat landing")
		quit(1)
		return
	var expected_landing := Vector2(game.walker.position.x, game.walker.position.z)
	if not expected_landing.is_equal_approx(game.LAUNCH_LANDING):
		printerr("The player stepped ashore at the wrong end of the pier: ", expected_landing)
		quit(1)
		return
	if not game.route_arrows[0].visible or game.route_arrows[0].position.x <= game.walker.position.x or not game.LAUNCH_PIER.has_point(Vector2(game.route_arrows[0].position.x, game.route_arrows[0].position.z)):
		printerr("Walking guidance did not lead along the motorboat pier toward the east bank")
		quit(1)
		return
	var landing: Vector3 = game.walker.position
	game.map_button.pressed.emit()
	var town_map: AcceptDialog = game.get_node("TownMap")
	var town_chart = town_map.find_child("TownMapChart", true, false)
	var outbound: PackedVector2Array = town_chart.route_preview
	var pier_exit := Vector2(game.LAUNCH_PIER.end.x + .5, game.LAUNCH_LANDING.y)
	if outbound.size() <= 3 or not outbound[0].is_equal_approx(Vector2(landing.x, landing.z)) or not outbound[2].is_equal_approx(pier_exit):
		printerr("Map route from the boat did not begin along the pier toward the quay")
		quit(1)
		return
	town_map.hide()
	Input.action_press("ui_up")
	for direction in [1.0, -1.0]:
		if direction < 0:
			game.map_button.pressed.emit()
			var map: AcceptDialog = game.get_node("TownMap")
			var chart = map.find_child("TownMapChart", true, false)
			var pin := chart.get_child(chart.stops.find(game.LAUNCH_MAP_STOP)) as Button
			pin.pressed.emit()
			if game.map_goal != game.LAUNCH_MAP_STOP:
				printerr("The motorboat map pin did not select the landing")
				quit(1)
				return
			game.map_button.pressed.emit()
			var preview: PackedVector2Array = chart.route_preview
			var pier_entrance := Vector2(game.LAUNCH_PIER.end.x + .5, game.LAUNCH_LANDING.y)
			var player_point := Vector2(game.walker.position.x, game.walker.position.z)
			if preview.size() < 3 or not preview[0].is_equal_approx(player_point) or not preview[-2].is_equal_approx(pier_entrance) or not preview[-1].is_equal_approx(game.LAUNCH_LANDING):
				printerr("Map preview did not follow the pier from the quay to the motorboat")
				quit(1)
				return
		game.walker.rotation.y = -direction * PI * .5
		game.walking_velocity = Vector3.ZERO
		for frame in 300:
			game._walk(1.0 / 60.0)
			if direction > 0 and game.walker.position.x > game.LAUNCH_PIER.end.x + .4:
				break
			if direction < 0 and game.walker.position.distance_to(landing) < .4:
				break
		if (direction > 0 and game.walker.position.x <= game.LAUNCH_PIER.end.x + .4) or (direction < 0 and game.walker.position.distance_to(landing) >= .4):
			Input.action_release("ui_up")
			printerr("Could not walk between the motorboat landing and the quay")
			quit(1)
			return
	Input.action_release("ui_up")
	game._update_route_arrows()
	if game.map_goal.is_finite():
		printerr("The motorboat route did not finish at the landing")
		quit(1)
		return
	var saved_landing: Vector3 = game.walker.position
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.map_goal.is_finite() or game.boating or not game.walker.visible or not game.walker.position.is_equal_approx(saved_landing) or not game._feet_supported(game.walker.position):
		printerr("Saved walking position on the motorboat pier was not restored")
		quit(1)
		return
	var docked_pose: Transform3D = game.launch.transform
	var board_key := InputEventKey.new()
	board_key.pressed = true
	board_key.keycode = KEY_F3
	game.seat_f3 = true
	game.launch.position += Vector3.LEFT * 3.0
	game._update_entry_button()
	if game.tablet_controls:
		game.seat_button.pressed.emit()
	else:
		game._unhandled_key_input(board_key)
	if not game.seat_button.disabled or game.boating or not game.walker.visible:
		printerr("The motorboat could be boarded while away from the berth")
		quit(1)
		return
	game.launch.transform = docked_pose
	game._update_entry_button()
	var boarding_caption: String = game.tr("Enter %s") % game.tr("Motorboat")
	var expected_caption := boarding_caption if game.tablet_controls else boarding_caption + " · F / F3"
	if game.seat_button.disabled or game.seat_button.atr(game.seat_button.text) != expected_caption:
		printerr("The motorboat did not advertise the configured boarding shortcut")
		quit(1)
		return
	Input.action_press("ui_up")
	if game.tablet_controls:
		game.seat_button.pressed.emit()
	else:
		game._unhandled_key_input(board_key)
	game._drive_launch(.25)
	Input.action_release("ui_up")
	var dock_offset: Vector3 = game.launch.position - docked_pose.origin
	if not Vector2(dock_offset.x, dock_offset.z).is_zero_approx() or not is_zero_approx(game.launch_speed):
		printerr("Motorboat moved horizontally with a key carried over from walking")
		quit(1)
		return
	if not game.boating or game.walker.visible or game.listener.get_parent() != game.launch:
		printerr("Could not reboard the motorboat from the landing")
		quit(1)
		return
	if not check_ferry_yields(game):
		quit(1)
		return
	game.queue_free()
	await process_frame
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	for index in [game.BUS, game.DAM_PICKUP]:
		game.mode = "menu"
		game._on_vehicle_selected(index)
		game._start_game()
		game.ambulance.position = Vector3(70, 0, 20)
		game._save_checkpoint()
		game.queue_free()
		await process_frame
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		for span: Vector2 in game.OPEN_WATER:
			if game.vehicle_index != index or game._shore_overlap(span, game.ambulance.position, game._player_extent()) > .01:
				printerr(game.VEHICLE_NAMES_ALL[index], " saved in the canal was not moved onto dry land")
				quit(1)
				return
		for bridge_z: float in [0.0, -48.0]:
			var bridge_position := Vector3(71, game._surface_height(71, bridge_z), bridge_z)
			game.ambulance.position = bridge_position
			game.ambulance.rotation.y = -PI * .5
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game._resume_road_checkpoint()
			if game.vehicle_index != index or not game.ambulance.position.is_equal_approx(bridge_position):
				printerr(game.VEHICLE_NAMES_ALL[index], " checkpoint moved off the bridge at z = ", bridge_z)
				quit(1)
				return
	print("Bridge exits, offshore safety and the motorboat pier checkpoint passed.")
	game._finish_quit(false)


func check_traffic_circuits(game: Node) -> bool:
	if game.traffic_data.is_empty():
		printerr("No street traffic was available for the canal test")
		return false
	for item: Dictionary in game.traffic_data:
		var circuit: Curve3D = item.route
		var length := circuit.get_baked_length()
		if length <= 0:
			printerr("An ambient vehicle has an empty circuit")
			return false
		var initial_distance: float = item.distance
		var samples := ceili(length / .25)
		for sample in samples:
			item.distance = length * float(sample) / samples
			game._place_traffic(item)
			var actor: Node3D = item.actor
			var extent: Vector2 = game._traffic_extent(item)
			for span: Vector2 in game.OPEN_WATER:
				if game._shore_overlap(span, actor.position, extent) > .01:
					printerr(actor.name, " crosses open water at ", actor.position)
					return false
		item.distance = initial_distance
		game._place_traffic(item)
	print("All ambient traffic circuits stayed out of open water, including at the bridges.")
	return true

func check_helm_restore(game: Node3D) -> bool:
	var heading: Vector3 = -game.camera.global_basis.z
	if not game.boat_cab_view or game.skipper.visible or game.cockpit_look != Vector2.ZERO \
			or game.camera.fov != 70.0 or heading.dot(-game.launch.global_basis.z) < .98:
		printerr("The saved helm view must reopen looking straight ahead")
		return false
	return true

func check_land_vehicles(game: Node, bridge_contact_only := false) -> bool:
	var timings := "--timings" in OS.get_cmdline_user_args()
	var vehicles := range(game.VEHICLE_NAMES_ALL.size())
	vehicles.append(game.BUS)
	var original_snow: float = game.weather.snow
	var track_only: Array[int] = [game.BULLDOZER, game.PAVER, game.ROAD_MILL]
	for pass_index in vehicles.size():
		var index: int = vehicles[pass_index]
		var snow_trial := pass_index == vehicles.size() - 1
		var check_contact: bool = not snow_trial and index != game.SNOWMOBILE and index not in track_only
		if bridge_contact_only and not check_contact:
			continue
		var started := Time.get_ticks_msec()
		game.mode = "menu"
		game._on_vehicle_selected(index)
		game._start_game()
		game.traffic_data.clear()
		game.weather.snow = .95 if snow_trial else 0.0
		var ready_at := Time.get_ticks_msec()
		if check_contact and not check_bridge_wheel_contact(game, index):
			quit(1)
			return false
		var bridge_at := Time.get_ticks_msec()
		if bridge_contact_only:
			continue
		for bank_x: float in [42.0, 98.0]:
			var toward_water := 1.0 if bank_x < 55.0 else -1.0
			var approach_z := -14.0 if toward_water > 0 else -64.0
			for reverse in [false, true]:
				# Start the whole combination on land when its trailer leads.
				var start_x := bank_x
				if game.semitrailer and reverse:
					start_x = 37.0 if toward_water > 0 else 104.0
				game.ambulance.position = Vector3(start_x, game._surface_height(start_x, approach_z), approach_z)
				game.ambulance.rotation.y = toward_water * (PI * .5 if reverse else -PI * .5)
				if game.semitrailer:
					game.semitrailer.reset()
				game.speed = -4.0 if reverse else 4.0
				game.brake_held = false
				game.mouse_gas = not reverse
				game.mouse_brake = reverse
				var stopped_frames := 0
				for frame in 520:
					var previous_position: Vector3 = game.ambulance.position
					game._drive(1.0 / 60.0)
					if road_body_intersects_open_water(game):
						printerr(game.VEHICLE_NAMES_ALL[index], " entered the canal, reverse: ", reverse)
						quit(1)
						return false
					if is_zero_approx(game.speed) and game.ambulance.position.is_equal_approx(previous_position):
						stopped_frames += 1
						if stopped_frames >= 30:
							break
					else:
						stopped_frames = 0
				if index == game.DUMPER and stopped_frames < 30:
					printerr("AX40 did not settle at the canal bank ", bank_x, " reverse ", reverse)
					quit(1)
					return false
				if (game.ambulance.position.x - start_x) * toward_water < .5 or absf(game.speed) > .05:
					printerr(game.VEHICLE_NAMES_ALL[index], " did not approach and stop before the canal, start: ", start_x, " end: ", game.ambulance.position, " speed: ", game.speed, " reverse: ", reverse)
					quit(1)
					return false
				if index == game.DUMPER:
					var stopped_at: Vector3 = game.ambulance.position
					var angles: PackedFloat64Array = game.dumper_vehicle.rig.wheel_angles.duplicate()
					game._drive(1.0 / 60.0)
					assert(game.dumper_vehicle.rig.wheel_angles == angles)
					game.mouse_gas = reverse
					game.mouse_brake = not reverse
					for frame in 45:
						game._drive(1.0 / 60.0)
					if (stopped_at.x - game.ambulance.position.x) * toward_water < .1:
						printerr("AX40 stuck at the canal bank ", bank_x, " reverse ", reverse)
						quit(1)
						return false
			game.mouse_brake = false
		game.mouse_gas = false
		if timings:
			print("Canal %d/%d %s | setup %d ms | bridges %d ms | banks %d ms" % [
				pass_index + 1, vehicles.size(), game.VEHICLE_NAMES_ALL[index],
				ready_at - started, bridge_at - ready_at, Time.get_ticks_msec() - bridge_at])
	game.weather.snow = original_snow
	if bridge_contact_only:
		print("Road vehicles with tyres kept contact across both bridges and both headings.")
		return true
	print("All road vehicles stayed out of the canal from both banks in forward and reverse. The bus passed on snow as well.")
	return true

# Independent polygon clipping checks the actual calibrated four corners;
# a symmetric maximum overhang is not the vehicle's forward bumper.
func road_body_intersects_open_water(game: Node3D) -> bool:
	if game.vehicle_index == game.DUMPER:
		# Project both halves independently. The single vehicle envelope also
		# includes the empty space swept by the cab when the joint turns.
		var vehicle = game.dumper_vehicle
		assert(not vehicle.collider.compound.is_empty())
		for volume in vehicle.collider.compound:
			var mount: Node3D = vehicle.rig.roles.front if volume.frame == "front" else vehicle.model
			var box: AABB = mount.global_transform * AABB(volume.center - volume.half, volume.half * 2)
			for span: Vector2 in game.OPEN_WATER:
				if box.intersects(game._shore_water_bounds(span).grow(-.01)):
					printerr("AX40 water contact ", volume.frame, " ", box, " at ", game.ambulance.position)
					return true
		return false
	var body := PackedVector2Array()
	for corner: Vector3 in [Vector3(-game.player_half_size.x,0,-game.front_reach),
		Vector3(game.player_half_size.x,0,-game.front_reach),
		Vector3(game.player_half_size.x,0,game.rear_reach),
		Vector3(-game.player_half_size.x,0,game.rear_reach)]:
		var point: Vector3 = game.ambulance.global_transform * corner
		body.append(Vector2(point.x,point.z))
	for span: Vector2 in game.OPEN_WATER:
		var west: float = game.SOUTH_BASIN.position.x if span.x >= game.SOUTH_BASIN.position.y else game.CANAL_BOUNDS.position.x
		var inset := Rect2(Vector2(west+.01,span.x+.01),Vector2(game.CANAL_BOUNDS.end.x-west-.02,span.y-span.x-.02))
		var water := PackedVector2Array([inset.position,Vector2(inset.end.x,inset.position.y),inset.end,Vector2(inset.position.x,inset.end.y)])
		if not Geometry2D.intersect_polygons(body,water).is_empty(): return true
	return false

func check_bridge_wheel_contact(game: Node, index: int) -> bool:
	var actor: Node3D = game.ambulance
	var model: Node3D = game.vehicle_model
	if index == game.DUMPER:
		# The articulated suspension is exercised by articulated_dumper_bridge in CI.
		var rig = game.dumper_vehicle.rig
		assert(rig.WHEEL_ROLES.size() == 6)
		for role in rig.WHEEL_ROLES:
			assert(model.is_ancestor_of(rig.roles[role]))
		return true
	var wheels: Array[Node3D] = game.player_wheels.filter(func(wheel: Node3D): return not wheel.has_meta("equipment_wheel"))
	if wheels.is_empty():
		printerr("No wheel pivots to check for ", game.VEHICLE_NAMES_ALL[index])
		return false
	var wheelbase: float = game.VEHICLE_WHEELBASES[index]
	var west: float = game.HIGH_BRIDGE_X.front()
	var east: float = game.HIGH_BRIDGE_X.back()
	var rest_positions := wheels.map(func(wheel: Node3D): return wheel.position)
	for bridge_z in [0.0, -48.0]:
		for heading in [-PI * .5, PI * .5]:
			actor.rotation.y = heading
			for step in 121:
				var x := lerpf(west, east, step / 120.0)
				actor.position = Vector3(x, game._surface_height(x, bridge_z), bridge_z)
				game._align_model_to_bridge(actor, model, wheelbase, game.player_wheels)
				for wheel in wheels:
					var hub := wheel.global_position
					var grade: float = (game._bridge_rise(hub.x + .01, bridge_z) - game._bridge_rise(hub.x - .01, bridge_z)) / .02
					var contact := hub - Vector3(-grade, 1.0, 0).normalized() * float(wheel.get_meta("radius"))
					var error := absf(contact.y - game._surface_height(contact.x, bridge_z))
					if error > .025:
						printerr(game.VEHICLE_NAMES_ALL[index], " tyre clearance ", error, " m at ", contact)
						return false
			actor.position.x = east + wheelbase + 1.0
			game._align_model_to_bridge(actor, model, wheelbase, game.player_wheels)
			for wheel_index in wheels.size():
				if not wheels[wheel_index].position.is_equal_approx(rest_positions[wheel_index]):
					printerr("Wheel suspension did not return to rest off the bridge on ", game.VEHICLE_NAMES_ALL[index])
					return false
	return true

func check_boat_bridges(game: Node3D) -> bool:
	var decks := get_nodes_in_group("south_bridge_deck") + get_nodes_in_group("north_bridge_deck")
	if decks.is_empty():
		printerr("Missing canal bridge decks")
		return false
	var launch: Node3D = game.launch
	var bounds: AABB = game._model_bounds(game.police_boat if game.police_boating else launch, launch)
	var boat_name := "Police boat" if game.police_boating else "Motorboat"
	for southbound in [false, true]:
		var destination := 12.0 if southbound else -60.0
		var direction := 1.0 if southbound else -1.0
		launch.position = Vector3(73, -.94, -60.0 if southbound else 12.0)
		launch.rotation = Vector3(0, PI if southbound else 0.0, 0)
		game.launch_speed = 0.0
		for frame in 1200:
			game._drive_launch(1.0 / 60.0)
			var hull := launch.global_transform * bounds
			var focus := launch.to_global(Vector3(0, .4, -1.7))
			for part: MeshInstance3D in decks:
				if hull.intersects(part.global_transform * part.get_aabb()):
					printerr(boat_name, " hit a deck under ", part.name, " at ", launch.position)
					return false
			for camera_angle in [0.0, -.75, .75, PI]:
				game.orbit_angle = camera_angle
				game.orbit_height = 5.0
				game._update_camera(0.0, true)
				for part: MeshInstance3D in decks:
					if part.get_aabb().intersects_segment(part.to_local(game.camera.position), part.to_local(focus)) != null:
						printerr("The bridge blocked the camera for ", boat_name, " at ", launch.position, " angle=", camera_angle)
						return false
			if direction * (launch.position.z - destination) >= 0.0:
				break
		if direction * (launch.position.z - destination) < 0.0:
			printerr(boat_name, " stopped short of crossing both bridges at ", launch.position)
			return false
	game.orbit_angle = 0.0
	game.orbit_height = 0.0
	print(boat_name, " and orbit camera cleared both canal bridges in both directions.")
	return true

func check_ferry_yields(game: Node3D) -> bool:
	for sign_value: float in [1.0, -1.0]:
		game.ferry_delay = 0.0
		game.ferry_speed_factor = 1.0
		game.wave_time = 10.0 if sign_value > 0.0 else 39.0
		game._update_moorings(0.0)
		var start_z: float = game.ferry.position.z
		game.launch.position = Vector3(68.0, -.94, -41.5)
		game.launch.rotation.y = 0.0
		var launch_hull: Rect2 = game._launch_footprint(game.launch.position, game.launch.rotation.y)
		for frame in 900:
			game._update_moorings(1.0 / 60.0)
			var bounds: AABB = game.ferry.global_transform * game.ferry_hull_bounds
			var ferry_hull := Rect2(bounds.position.x, bounds.position.z, bounds.size.x, bounds.size.z)
			if ferry_hull.intersection(launch_hull.grow_individual(0.0, .55, 0.0, .55)).get_area() > .01:
				printerr("Lotten did not leave room in front of the stopped motorboat")
				return false
		var stopped_z: float = game.ferry.position.z
		var stopped_clock: float = game._ferry_clock()
		if sign_value * (stopped_z - start_z) < 4.0 or game.ferry_delay < 1.0:
			printerr("Lotten did not approach the boat and then yield")
			return false
		game.launch.position.x = 74.0
		game._update_moorings(1.0 / 60.0)
		if game._ferry_clock() <= stopped_clock or game.ferry_speed_factor >= .10:
			printerr("Lotten restarted at full speed")
			return false
		for frame in 120:
			game._update_moorings(1.0 / 60.0)
		if game.ferry_speed_factor < .99 or game._ferry_clock() - stopped_clock < 1.5 or sign_value * (game.ferry.position.z - stopped_z) < 2.0:
			printerr("Lotten did not continue after the channel cleared")
			return false
	print("Lotten yielded to the stopped motorboat and continued in both directions.")
	return true
