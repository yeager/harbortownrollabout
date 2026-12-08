extends SceneTree
## Run from the imported project with godot --headless --script res://tests/bus_route.gd

func _initialize() -> void:
	call_deferred("check_route")

func check_route() -> void:
	if "--fare-checkpoint" in OS.get_cmdline_user_args():
		check_fare_checkpoint.call_deferred()
		return
	if FileAccess.file_exists("user://preferences.cfg"):
		printerr("Run this test with a fresh XDG_DATA_HOME")
		quit(1)
		return
	var config := ConfigFile.new()
	config.set_value("gallery", "favorites", PackedStringArray(["City bus"]))
	if config.save("user://preferences.cfg") != OK:
		printerr("Could not prepare the legacy bus favorite")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.category_tabs.get_child(-1).pressed.emit()
	var bus := game.vehicle_selector.get_child(game.BUS) as Button
	if not bus.is_visible_in_tree() or bus.text != "City bus 74" or not bus.get_node("Favorite").button_pressed:
		printerr("The legacy City bus favorite did not display City bus 74")
		quit(1)
		return
	bus.pressed.emit()
	# This route exercises automatic service after stopping.
	game.gentle_driving = true
	game.start_button.pressed.emit()
	if game.vehicle_index != game.BUS:
		printerr("Starting from the legacy favorite did not select the bus")
		quit(1)
		return
	if not check_driver(game):
		quit(1)
		return
	var floor_panel := game.vehicle_model.find_child("Passenger saloon floor",true,false) as MeshInstance3D
	if not check_door_floor(game.vehicle_model):
		quit(1)
		return
	for bus_model: Node3D in [game.vehicle_model, game.parked_cars[game.BUS]]:
		if not check_accessible_bay(bus_model):
			quit(1)
			return
	var driver: Node3D = game.road_driver
	var cushion := game.vehicle_model.find_child("Driver seat cushion",true,false) as MeshInstance3D
	var hips := driver.to_global(Vector3.UP*.64)
	var seat_contact := cushion.to_local(hips)
	if absf(seat_contact.y-cushion.get_aabb().end.y) > .035 or absf(seat_contact.x) > .12:
		printerr("The bus driver is detached from the seat cushion")
		quit(1)
		return
	var mount := game.vehicle_model.find_child("Driver seat suspension",true,false) as MeshInstance3D
	var platform := game.vehicle_model.find_child("Driver platform",true,false) as MeshInstance3D
	var rail := game.vehicle_model.find_child("Driver seat slide rail",true,false) as MeshInstance3D
	var base := game.vehicle_model.find_child("Driver seat mounting plate",true,false) as MeshInstance3D
	if not mount or not platform or not rail or not base \
			or platform.position.y + platform.get_aabb().end.y < base.position.y + base.get_aabb().position.y \
			or base.position.y + base.get_aabb().end.y < mount.position.y + mount.get_aabb().position.y \
			or mount.position.y + mount.get_aabb().end.y < rail.position.y + rail.get_aabb().position.y \
			or rail.position.y + rail.get_aabb().end.y < cushion.position.y + cushion.get_aabb().position.y:
		printerr("The driver seat needs a mount connecting it to the platform")
		quit(1)
		return
	var platform_bounds := platform.transform * platform.get_aabb()
	var floor_bounds := floor_panel.transform * floor_panel.get_aabb()
	var platform_centre := platform_bounds.get_center()
	if absf(platform_bounds.position.y - floor_bounds.end.y) > .005 \
			or platform_centre.x < floor_bounds.position.x or platform_centre.x > floor_bounds.end.x \
			or platform_centre.z < floor_bounds.position.z or platform_centre.z > floor_bounds.end.z:
		printerr("The driver platform does not meet the bus floor: ", platform_bounds, " / ", floor_bounds)
		quit(1)
		return
	var pedestals: Array[Node] = game.vehicle_model.find_children("Seat pedestal*", "MeshInstance3D", true, false)
	if pedestals.is_empty():
		printerr("No passenger seat pedestals were found")
		quit(1)
		return
	var cushions: Array[Node] = game.vehicle_model.find_children("Seat cushion*", "MeshInstance3D", true, false)
	var aisle_half_width := INF
	var saloon_space := floor_panel.global_transform.affine_inverse()
	for seat: MeshInstance3D in cushions:
		var bounds := (saloon_space * seat.global_transform) * seat.get_aabb()
		aisle_half_width = minf(aisle_half_width,maxf(bounds.position.x,-bounds.end.x))
	if aisle_half_width < .23:
		printerr("Passenger cushions narrow the central aisle to ", aisle_half_width * 2.0, " metres")
		quit(1)
		return
	for pedestal: MeshInstance3D in pedestals:
		var bounds: AABB = (floor_panel.global_transform.affine_inverse() * pedestal.global_transform) * pedestal.get_aabb()
		if absf(bounds.position.y - floor_panel.get_aabb().end.y) > .005:
			printerr("A passenger seat pedestal does not reach the saloon floor: ", pedestal.name)
			quit(1)
			return
		var joined := false
		for seat: MeshInstance3D in cushions:
			var seat_bounds: AABB = (floor_panel.global_transform.affine_inverse() * seat.global_transform) * seat.get_aabb()
			if bounds.grow(.005).intersects(seat_bounds):
				joined = true
				break
		if not joined:
			printerr("A passenger seat pedestal is detached from its cushion: ", pedestal.name)
			quit(1)
			return
	var route_cushions: Array[Node] = game.vehicle_model.find_children("Seat cushion*route row","MeshInstance3D",true,false)
	if route_cushions.size() != 2:
		printerr("The bus must have two seats for the route passengers")
		quit(1)
		return
	for seat: MeshInstance3D in route_cushions:
		var original := game.vehicle_model.find_child(String(seat.name).trim_suffix(" route row"),true,false) as MeshInstance3D
		if not original or seat.mesh != original.mesh:
			printerr("The route passengers should sit in the same seats as the rest of the saloon")
			quit(1)
			return
	for rider: Node3D in game.seated_bus_riders.get_children():
		var shoes := 0
		for part: MeshInstance3D in rider.get_node("Bus passenger legs").get_children():
			if part.mesh != preload("res://characters/Trainer.obj"):
				continue
			shoes += 1
			var sole := part.get_aabb().get_center()
			sole.y = part.get_aabb().position.y
			if absf(game.vehicle_model.to_local(part.to_global(sole)).y - game.BUS_SALOON_FLOOR_Y) > .005:
				printerr("A route passenger's shoe misses the lowered saloon floor")
				quit(1)
				return
		if shoes != 2:
			printerr("A route passenger must have two shoes")
			quit(1)
			return
	var headlamps: Array[Node] = game.vehicle_model.find_children("Bus headlight lens*","MeshInstance3D",true,false)
	if headlamps.size() != 4 or game.headlights.size() != 2:
		printerr("The bus must have four lenses and two headlight beams")
		quit(1)
		return
	for beam: SpotLight3D in game.headlights:
		var aligned := false
		for lamp: MeshInstance3D in headlamps:
			aligned = aligned or lamp.to_global(lamp.get_aabb().get_center()).distance_to(beam.global_position) < .05
		if not aligned:
			printerr("A bus headlight beam is detached from its lens")
			quit(1)
			return
	if game.side_bus_board.text != game.BUS_DESTINATION:
		printerr("The side display must show the bus line and destination")
		quit(1)
		return
	if not check_glazing(game, game.vehicle_model) or not check_door_apertures(game.vehicle_model) \
		or not check_registration(game.vehicle_model) \
			or not check_body_fittings(game.vehicle_model):
		quit(1)
		return
	var original_time: int = game.time_mode
	if game.reverse_lens == null:
		printerr("The bus is missing its reversing light material")
		quit(1)
		return
	game.speed = -1.0
	game.mouse_brake = true
	game._drive(.016)
	game.mouse_brake = false
	if game.reverse_lens.emission_energy_multiplier <= 0.0:
		printerr("Bus reversing lights did not turn on")
		quit(1)
		return
	var centre_brake: StandardMaterial3D = game.player_brake_lens.get_meta("centre_lamp", null)
	if centre_brake == null or centre_brake.emission_enabled:
		printerr("The bus centre brake light should be present and initially off")
		quit(1)
		return
	game.speed = 3.0
	game.mouse_brake = true
	game._drive(.016)
	game.mouse_brake = false
	if game.reverse_lens.emission_energy_multiplier > 0.0:
		printerr("Bus reversing lights stayed on after forward travel")
		quit(1)
		return
	if not centre_brake.emission_enabled:
		printerr("The bus centre brake light did not turn on under braking")
		quit(1)
		return
	for lighting in [1, 0]:
		game.time_mode = lighting
		game._update_daylight(0.0)
		if not centre_brake.emission_enabled or not is_equal_approx(game.player_brake_lens.emission_energy_multiplier, 2.4):
			printerr("Changing the time of day interrupted an active bus brake light")
			quit(1)
			return
	game.time_mode = 1
	game._update_daylight(0.0)
	game.speed = 0.0
	game._drive(.016)
	if centre_brake.emission_enabled or not is_equal_approx(game.player_brake_lens.emission_energy_multiplier, .75):
		printerr("The bus centre brake light stayed on after releasing the brake")
		quit(1)
		return
	var rear_markers: Array[Node] = game.vehicle_model.find_children("Bus rear upper marker lens*", "MeshInstance3D", true, false)
	if rear_markers.size() != 2:
		printerr("The city bus needs two upper rear position lights")
		quit(1)
		return
	var plate_beams: Array[Node] = game.vehicle_model.find_children("Bus plate spotlight*", "SpotLight3D", true, false)
	if plate_beams.size() != 2:
		printerr("The bus needs two spotlights for its rear plate")
		quit(1)
		return
	for beam: SpotLight3D in plate_beams:
		var direction := -beam.basis.z
		var reach := (.013+beam.position.z)/-direction.z
		var hit := beam.position+direction*reach
		if reach <= 0.0 or reach > beam.spot_range or absf(hit.x) >= .23 or absf(hit.y) >= .0525:
			printerr("A bus plate spotlight misses the plate")
			quit(1)
			return
	for night in [false,true,false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0.0)
		if (float(game.bus_glazing.get_shader_parameter("night")) > .5) != night:
			printerr("Bus window reflections did not follow daylight")
			quit(1)
			return
		if not rear_markers.all(func(lens: MeshInstance3D): return (lens.material_override.emission_energy_multiplier > 0.0) == night):
			printerr("Upper rear position lights did not follow the time of day")
			quit(1)
			return
		if (game.bus_plate_finish.emission_energy_multiplier > 0) != night or (game.bus_plate_lamp_finish.emission_energy_multiplier > 0) != night:
			printerr("The rear registration plate lights did not follow the time of day")
			quit(1)
			return
		if not plate_beams.all(func(beam: SpotLight3D) -> bool: return (beam.light_energy > 0.0) == night):
			printerr("The bus plate spotlights did not follow daylight")
			quit(1)
			return
		if game.projector_finish == null or (game.projector_finish.emission_energy_multiplier > 0.0) != night:
			printerr("The bus headlight lenses did not follow the time of day")
			quit(1)
			return
		for beam: SpotLight3D in game.headlights:
			if beam.visible != night or (beam.light_energy > 0.0) != night:
				printerr("The bus headlight beams did not follow the time of day")
				quit(1)
				return
		if (game.bus_dashboard_backlight.emission_energy_multiplier > 0.0) != night:
			printerr("The bus dashboard backlight did not follow the time of day")
			quit(1)
			return
		if game.bus_ceiling_lights.size() != 3:
			printerr("The bus must have three saloon lights")
			quit(1)
			return
		for lamp: SpotLight3D in game.bus_ceiling_lights:
			if lamp.visible != night or (lamp.light_energy > 0.0) != night:
				printerr("The bus saloon lights did not follow the time of day")
				quit(1)
				return
	var original_phase: float = game.day_phase
	game.time_mode = 2
	var levels := PackedFloat32Array()
	for phase: float in [0.0, .25, .5, .75, 0.0]:
		game.day_phase = phase
		game._update_daylight(0.0)
		levels.append(game.projector_finish.emission_energy_multiplier)
		for beam: SpotLight3D in game.headlights:
			if beam.visible != (levels[-1] > 0) or not is_equal_approx(beam.light_energy, levels[-1] * 1.5):
				printerr("Bus road lighting disagreed with its lenses at day phase ", phase)
				quit(1)
				return
			var direction := -beam.basis.z.normalized()
			var ground_distance := -beam.position.y / minf(direction.y, -.001)
			if direction.dot(Vector3.FORWARD) < .95 or ground_distance <= 0.0 or ground_distance >= beam.spot_range:
				printerr("A bus headlight is not aimed at the road within its range")
				quit(1)
				return
	if levels[0] != 0 or levels[4] != 0 or not (0 < levels[1] and levels[1] < levels[2] and is_equal_approx(levels[1], levels[3])):
		printerr("Bus headlight brightness did not follow dusk, midnight and dawn: ", levels)
		quit(1)
		return
	game.day_phase = original_phase
	game.time_mode = original_time
	game._update_daylight(0.0)
	if game.driver_bus_stop_board.visible:
		printerr("The dashboard stop display should be off in free drive")
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	if not game.free_drive or not game.phone.take_job.is_visible_in_tree():
		printerr("The vehicle must start in free exploration and offer a job in the phone")
		quit(1)
		return
	game.phone.take_job.pressed.emit()
	TranslationServer.set_locale("sv")
	check_route_stops.call_deferred(game)

func check_route_stops(game) -> void:
	await process_frame
	var stops := ["TORGET", "SJÖSTADSSKOLAN", "SMÅBÅTSHAMNEN", "VÅRDCENTRALEN", "VÄSTRA TORGET", "SICKLA UDDE"]
	var clear_road_pose := Transform3D(Basis(Vector3.UP, -PI * .5), Vector3(-35, 0, 0))
	var starting_balance: int = game.wallet
	for leg in range(stops.size() + 1):
		if leg == 1:
			var curb: Vector3 = game._mission_destination()
			game.ambulance.position = curb + Vector3.RIGHT * 30
			game._update_bus_stop_request(.5)
			if game.bus_stop_request.visible:
				printerr("Passengers requested a stop before approaching the curb")
				quit(1)
				return
			game.ambulance.position = curb + Vector3.RIGHT * 15
			game._update_bus_stop_request(.5)
			game.ambulance.position = curb + Vector3.RIGHT * 30
			game._toggle_camera_view()
			game._save_checkpoint()
			game.queue_free()
			await process_frame
			game = load("res://main.tscn").instantiate()
			root.add_child(game)
			game.cockpit_look = Vector2(.9, .3)
			var resume = game.find_child("ResumeCheckpoint", true, false)
			if not resume or not resume.is_visible_in_tree():
				printerr("Missing resume button on the main menu")
				quit(1)
				return
			Input.action_press("ui_up")
			resume.pressed.emit()
			var resumed_pose: Transform3D = game.ambulance.transform
			game.ambulance.transform = clear_road_pose
			game._drive(.1)
			Input.action_release("ui_up")
			if not is_zero_approx(game.speed):
				printerr("The bus accelerated using a key held while resuming")
				quit(1)
				return
			game._drive(.01)
			Input.action_press("ui_up")
			game._drive(.1)
			Input.action_release("ui_up")
			if game.speed <= 0.0:
				printerr("The resumed bus did not respond to a fresh accelerator press")
				quit(1)
				return
			game.ambulance.transform = resumed_pose
			game.speed = 0.0
			if not game.cockpit_view or game.road_driver.visible or not game.cockpit_look.is_zero_approx():
				printerr("The saved bus did not resume in driver view")
				quit(1)
				return
			TranslationServer.set_locale("sv")
			await process_frame
		for locale in ["en","de","es","fi","fr","nb","sv"]:
			TranslationServer.set_locale(locale)
			await process_frame
			var stop_name: String = game.BUS_STOP_NAMES[game.BUS_STOPS[leg % stops.size()]]
			var expected: String = game.tr("Next stop: %s") % game.tr(stop_name)
			var driver_expected: String = game.tr("Stop requested") if leg == 1 else expected
			if game.next_bus_stop_board.text != expected or game.driver_bus_stop_board.text != driver_expected or game.bus_leg != leg:
				printerr("Interior display lost stop ", leg, " after switching to ", locale)
				quit(1)
				return
			for board: Label3D in [game.next_bus_stop_board, game.driver_bus_stop_board]:
				var limit := 1.61 if board == game.next_bus_stop_board else .31
				var width := ThemeDB.fallback_font.get_string_size(board.text, HORIZONTAL_ALIGNMENT_LEFT, -1, board.font_size).x * board.pixel_size
				if width > limit + .001:
					printerr("Interior display text overflows at stop ", leg, " in ", locale)
					quit(1)
					return
			for sign: Label3D in get_nodes_in_group("bus_stop_labels"):
				if sign.text != game.BUS_DESTINATION + "\n" + game.tr(sign.get_meta("stop_name")):
					printerr("Stale stop sign after switching to ", locale)
					quit(1)
					return
		var row: HBoxContainer = game.phone.action_rows.get_child(0)
		var picture: AtlasTexture = row.get_child(0).texture
		var action: int = game.phone.Action.BOARD if leg % 2 == 0 else game.phone.Action.ALIGHT
		if picture.region.position.x != action * 48 or row.get_child(1).text != game.phone.current_job:
			printerr("Passenger action picture did not follow the next stop")
			quit(1)
			return
		if game.seated_bus_riders.get_child_count() != 2 or game.seated_bus_riders.is_visible_in_tree() != (leg % 2 == 1):
			printerr("Wrong passenger count or visibility at stop ", leg)
			quit(1)
			return
		var stop_button: MeshInstance3D = game.vehicle_model.find_child("Stop button", true, false)
		var button_finish := stop_button.material_override as StandardMaterial3D
		if (button_finish.emission_energy_multiplier > 0.0) != (leg == 1):
			printerr("The stop button did not follow the saved or cleared request")
			quit(1)
			return
		if game.bus_stop_request.visible != (leg == 1) or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
			printerr("A stop request carried over to leg ", leg)
			quit(1)
			return
		if game._vehicle_payload() != (450.0 if leg % 2 else 0.0):
			printerr("Incorrect passenger payload")
			quit(1)
			return
		if leg > 0 and leg % 2 == 0:
			var badge: Button = game.reward_badge
			if not badge.is_visible_in_tree() or badge.icon.region.position.x != game.phone.Action.ALIGHT * 48 or not badge.text.contains("15 mynt"):
				printerr("Bus reward must show the completed drop-off and its fare")
				quit(1)
				return
		var nearest_sign: Label3D
		var nearest_distance := INF
		for sign: Label3D in get_nodes_in_group("bus_stop_labels"):
			var distance := sign.global_position.distance_to(game._mission_destination())
			if distance < nearest_distance:
				nearest_distance = distance
				nearest_sign = sign
		var stop_index := leg % stops.size()
		if not nearest_sign or nearest_distance > 12 or nearest_sign.text != "74  SICKLA UDDE\n" + stops[stop_index]:
			printerr("The route marker should lead to the stop sign for ", stops[stop_index])
			quit(1)
			return
		if game.phone.current_job != game.BUS_MESSAGES[stop_index] or game.mission_marker.get_node("MissionLabel").text != game.tr(game.phone.current_job).to_upper():
			printerr("Phone instruction and route marker disagree at ", stops[stop_index])
			quit(1)
			return
		if not game.next_bus_stop_board.is_visible_in_tree() or game.next_bus_stop_board.text != "Nästa hållplats: " + stops[stop_index]:
			printerr("Interior display disagrees with the stop sign at ", stops[stop_index])
			quit(1)
			return
		var destination := "74  SICKLA UDDE"
		if game.bus_board.text != destination or game.rear_bus_board.text != destination:
			printerr("Expected both destination displays to show ", destination)
			quit(1)
			return
		var expected_fares := floori(leg / 2.0)
		if game.wallet != starting_balance + expected_fares * 15 \
				or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != expected_fares:
			printerr("Incorrect bus fare payout or receipt count after stop ", leg)
			quit(1)
			return
		if leg == stops.size():
			print("All six stops verified with three fare receipts. Checking the saved route.")
		if leg < stops.size():
			if leg % 2 == 1 and leg != 1:
				var curb: Vector3 = game._mission_destination()
				game.ambulance.position = curb
				game.walker.position = curb
				game.walker.show()
				game._update_bus_stop_request(.5)
				game._update_arrival(game.HELP_DURATION)
				game._help_at_target()
				if game.bus_stop_request.visible or game.bus_leg != leg or game.wallet != starting_balance + expected_fares * 15:
					printerr("Passengers requested or completed a stop while the driver was outside")
					quit(1)
					return
				game.walker.hide()
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or not is_zero_approx(game.bus_press_time):
					printerr("Passengers requested a stop before approaching the curb")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 15
				game._update_bus_stop_request(.2)
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
					printerr("A partial stop request continued after leaving the stop area")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 15
				game._update_bus_stop_request(.2)
				game.walker.show()
				game._update_bus_stop_request(.5)
				if game.bus_stop_request.visible or button_finish.emission_energy_multiplier > 0.0:
					printerr("A partially pressed stop button activated after the driver stepped out")
					quit(1)
					return
				game.walker.hide()
				# Finish the press in short frames on one leg and a single long frame on the other.
				var frames := 18 if leg == 3 else 1
				for frame in frames:
					game._update_bus_stop_request(.3 / frames)
				if not game.bus_stop_request.is_visible_in_tree() or game.bus_request_arm.rotation.x < 1.0 or button_finish.emission_energy_multiplier <= 0.0:
					printerr("Passengers did not signal the upcoming stop")
					quit(1)
					return
				if game.driver_bus_stop_board.text != game.tr("Stop requested") or game.driver_bus_stop_board.modulate != game.bus_stop_request.modulate:
					printerr("The dashboard did not show the passenger stop request")
					quit(1)
					return
				game.ambulance.position = curb + Vector3.RIGHT * 30
				game._update_bus_stop_request(1.0)
				if not game.bus_stop_request.visible or button_finish.emission_energy_multiplier <= 0.0 or not is_equal_approx(game.bus_request_arm.rotation.x, game.BUS_PASSENGER_REST_ANGLE):
					printerr("An active stop request was lost after the bus passed the stop")
					quit(1)
					return
			game.ambulance.position = game._mission_destination()
			var pavement: Vector3 = game._stop_pavement(game.BUS_STOPS[leg])
			if leg % 2 == 1:
				# Face the opposite way so the usual right-hand doors point away from the stop.
				var toward_pavement: Vector3 = (pavement - game.ambulance.position).slide(Vector3.UP).normalized()
				game.ambulance.basis = Basis.looking_at(toward_pavement.cross(Vector3.UP))
			game._update_arrival(game.HELP_DURATION)
			if leg % 2 == 1:
				var arrival: Node3D = game.arriving_passenger
				var companion: Node3D = game.bus_companions[1]
				if not arrival.visible or not companion.visible \
						or not Vector2(arrival.position.x, arrival.position.z).is_equal_approx(Vector2(pavement.x, pavement.z)) \
						or (companion.position - game.ambulance.position).dot(pavement - game.ambulance.position) <= 0:
					printerr("Passengers did not appear on the pavement after arriving from the opposite heading at ", stops[leg])
					quit(1)
					return
	# Checkpoint after the six leaves start moving but before they reach the open angle.
	assert(is_equal_approx(game.road_checkpoint.bus_door_time, game.BUS_DOOR_CYCLE))
	game.bus_door_time = game.road_checkpoint.bus_door_time
	game._process(.25)
	var opening_time: float = game.bus_door_time
	var opening_angle: float = absf(game.bus_door_hinges[0].rotation.y)
	if opening_angle <= .05 or opening_angle >= deg_to_rad(78.0) or not check_door_angles(game, opening_angle):
		printerr("The six doors did not reach a matching intermediate angle before saving")
		quit(1)
		return
	game._save_checkpoint()
	check_finished_route.call_deferred(game, starting_balance, stops.size(), opening_time, opening_angle)

func check_finished_route(game, starting_balance: int, stop_count: int, opening_time: float, opening_angle: float) -> void:
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.bus_leg != stop_count or game.wallet != starting_balance + 45 \
			or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != 3:
		printerr("The completed bus leg, total fares and three receipts did not restore together")
		quit(1)
		return
	if not game.bus_departure_pending or not is_equal_approx(game.bus_merge_time, game.BUS_MERGE_SECONDS):
		printerr("A waiting bus departure was lost on resume")
		quit(1)
		return
	if not is_equal_approx(game.bus_door_time, opening_time) or not check_door_angles(game, opening_angle):
		printerr("The checkpoint did not restore the door cycle and all six hinge angles")
		quit(1)
		return
	game._process(.15)
	assert(absf(game.bus_door_hinges[0].rotation.y) > opening_angle)
	var stop_pose: Transform3D = game.ambulance.transform
	var depart_angle: float = absf(game.bus_door_hinges[0].rotation.y)
	game.mouse_gas = true
	game._drive(.02)
	assert(game.ambulance.transform.is_equal_approx(stop_pose) and is_zero_approx(game.speed))
	assert(check_door_angles(game, depart_angle) and game.bus_door_time <= game.BUS_DOOR_SWING_TIME)
	game._process(game.bus_door_time * .5)
	assert(absf(game.bus_door_hinges[0].rotation.y) < depart_angle)
	assert(game.ambulance.transform.is_equal_approx(stop_pose) and is_zero_approx(game.speed))
	for frame in 60:
		game._process(.01)
		if is_zero_approx(game.bus_door_time):
			break
	assert(is_zero_approx(game.bus_door_time))
	for hinge: Node3D in game.bus_door_hinges:
		assert(is_zero_approx(hinge.rotation.y))
	assert(game.speed > 0.0)
	game.mouse_gas = false
	game.ambulance.transform = stop_pose
	game.speed = 0.0
	if not check_departure_indicator(game):
		quit(1)
		return
	TranslationServer.set_locale("en")
	await process_frame
	if game.bus_board.text != "74  SICKLA UDDE" or game.rear_bus_board.text != game.bus_board.text:
		printerr("Changing language did not update the bus displays")
		quit(1)
		return
	var labels := get_nodes_in_group("bus_stop_labels")
	for label in labels:
		if label.text != "74  SICKLA UDDE\n" + str(label.get_meta("stop_name")):
			printerr("Changing language did not update the stop sign")
			quit(1)
			return
	if labels.size() != 12:
		printerr("Expected two signs at each of six stops")
		quit(1)
		return
	game._save_checkpoint()
	write_incomplete_checkpoint(game)
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if game.find_child("ResumeCheckpoint", true, false) or game.wallet != starting_balance + 45:
		printerr("Incomplete checkpoint affected the menu or wallet")
		quit(1)
		return
	game.start_button.pressed.emit()
	if game.mode != "playing":
		printerr("Fresh start unavailable after incomplete checkpoint")
		quit(1)
		return
	if not check_traffic_lights(game) or not check_opposing_bus(game):
		quit(1)
		return
	game.queue_free()
	await process_frame
	await create_timer(.4).timeout
	print("Both bus displays followed the six stops and three completed journeys paid once each.")
	quit()

func check_door_angles(game: Node3D, angle: float) -> bool:
	if game.bus_door_hinges.size() != 6:
		return false
	for index in game.bus_door_hinges.size():
		var hinge: Node3D = game.bus_door_hinges[index]
		if hinge.get_child_count() < 7 or not is_equal_approx(hinge.rotation.y, -angle if index % 2 == 0 else angle):
			return false
	return true

func check_fare_checkpoint() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.BUS)
	game.gentle_driving = true
	game.start_button.pressed.emit()
	game.set_process(false)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	var balance: int = game.wallet
	var original_locale := TranslationServer.get_locale()
	for locale in ["en", "de", "es", "fi", "fr", "nb", "sv"]:
		TranslationServer.set_locale(locale)
		await process_frame
		var stop_name: String = game.BUS_STOP_NAMES[game.BUS_STOPS[0]]
		var expected: String = game.tr("Next stop: %s") % game.tr(stop_name)
		if game.next_bus_stop_board.text != expected or game.bus_leg != 0:
			printerr("The first stop did not survive the language switch to ", locale)
			quit(1)
			return
	TranslationServer.set_locale(original_locale)
	await process_frame
	for stop in game.BUS_STOPS.size():
		game.ambulance.position = game._mission_destination()
		game._update_arrival(game.HELP_DURATION)
		var fares := floori((stop + 1) / 2.0)
		if game.bus_leg != stop + 1 or game.wallet != balance + fares * 15 \
				or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != fares:
			printerr("Incorrect bus leg, fare or receipt at stop ", stop + 1)
			quit(1)
			return
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	if game.bus_leg != game.BUS_STOPS.size() or game.wallet != balance + 45 \
			or game.phone.delivery_receipts.count(game.phone.BUS_RECEIPT) != 3:
		printerr("The saved bus route did not restore all three fares and receipts")
		quit(1)
		return
	print("The first stop survived seven language switches. All six stops, three fares and three saved receipts verified.")
	game._finish_quit(false)

func check_glazing(game: Node, body: Node3D) -> bool:
	var mounts := body.find_children("Windscreen wiper mounting cap*", "MeshInstance3D", true, false)
	if mounts.size() != 2:
		printerr("The bus must have one washer nozzle at each windscreen wiper")
		return false
	for mount: MeshInstance3D in mounts:
		var nozzle := mount.get_node_or_null("Windscreen washer nozzle") as MeshInstance3D
		var outlet := mount.get_node_or_null("Windscreen washer outlet") as MeshInstance3D
		if nozzle == null or outlet == null or outlet.position.z <= nozzle.position.z:
			printerr("The windscreen washer outlet is missing or recessed behind its housing")
			return false
	var doors := body.find_children("Passenger door tinted glazing*", "MeshInstance3D", true, false)
	var cabin := body.find_child("Cabin", true, false) as MeshInstance3D
	var cabin_uses_glazing := false
	if cabin:
		for surface in cabin.mesh.get_surface_count():
			if cabin.get_surface_override_material(surface) == game.bus_glazing:
				cabin_uses_glazing = true
				break
	if not cabin_uses_glazing or doors.size() != 6 or not doors.all(func(pane: MeshInstance3D): return pane.material_override == game.bus_glazing):
		printerr("Unexpected bus glazing on ", body.name, " (", doors.size(), " panes, cabin override ", cabin_uses_glazing, ")")
		return false
	var header := body.find_child("Bus continuous upper glazing header", true, false) as MeshInstance3D
	if header == null:
		printerr("The bus must have a continuous upper glazing header")
		return false
	for side in [-1.0,1.0]:
		for z in [-4.7,-2.5,0.0,2.5,4.7]:
			var sill := header.to_global(Vector3(side*1.168,2.88,z))
			if not mesh_meets_fitting(header, sill, Vector3.RIGHT*.045):
				printerr("The glazing header does not cover the top of a side window")
				return false
		for z in [-4.951,4.971]:
			var corner := header.to_global(Vector3(side*1.10,2.88,z))
			if not mesh_meets_fitting(header, corner, Vector3(side,0,signf(z))*.06):
				printerr("The glazing header does not wrap around a window corner")
				return false
	return true

func check_door_apertures(body: Node3D) -> bool:
	var cabin := body.find_child("Cabin", true, false) as MeshInstance3D
	var shell := body.find_child("Painted bodyshell", true, false) as MeshInstance3D
	for sill: MeshInstance3D in body.find_children("Passenger door sill*", "MeshInstance3D", true, false):
		var center := body.to_local(sill.global_position)
		for fixed_part: MeshInstance3D in [shell, cabin]:
			var faces := fixed_part.mesh.get_faces()
			for height in [.65, .99, 1.33, 1.65, 2.30]:
				for offset in [-.30, 0.0, .30]:
					var start := body.to_global(Vector3(center.x - .20, height, center.z + offset))
					var end := body.to_global(Vector3(center.x + .50, height, center.z + offset))
					var a := fixed_part.to_local(start)
					var b := fixed_part.to_local(end)
					for i in range(0, faces.size(), 3):
						if Geometry3D.segment_intersects_triangle(a, b, faces[i], faces[i + 1], faces[i + 2]) != null:
							printerr("Bus doorway at ", center.z, " is blocked by fixed ", fixed_part.name)
							return false
	return true

func check_departure_indicator(game: Node) -> bool:
	var calm: bool = game.calm_mode
	var steady: bool = game.steady_player_lights
	game.calm_mode = false
	game.steady_player_lights = false
	game.speed = 0.0
	game.steering = 0.0
	game.driven_turn_signals.advance(0.0, 0.0, false)
	for tick in 20:
		game._update_traffic(.4)
	game._update_traffic(.1)
	var lamps: Array[MeshInstance3D] = game.bus_departure_lamps
	var right_lamps: Array[MeshInstance3D] = game.driven_turn_signals.right
	if not check_bus_indicator_mounts(game.vehicle_model, lamps, 1.0) \
			or not check_bus_indicator_mounts(game.vehicle_model, right_lamps, -1.0):
		return false
	var arrow: Label3D = game.vehicle_model.find_child("Dashboard left indicator", true, false)
	var right_arrow: Label3D = game.vehicle_model.find_child("Dashboard right indicator", true, false)
	if not arrow.visible or right_arrow.visible:
		printerr("Dashboard did not indicate the left turn")
		return false
	if not game.bus_departure_pending or lamps.size() != 3 or not lamps.all(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure indicators expired before the bus could move: ", game.bus_departure_pending,
			", ", lamps.size(), " lamps, phase ", game.driven_turn_signals.phase)
		return false
	game._update_traffic(.4)
	if arrow.visible or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure lights did not blink together while waiting")
		return false
	var departure_time: float = game.bus_merge_time
	game.speed = -1.0
	game._update_traffic(.1)
	if not game.bus_departure_pending or game.bus_merge_time != departure_time or game.driven_turn_signals.direction != 0:
		printerr("Reversing started or cancelled the bus departure")
		return false
	game.speed = 0.0
	game._update_traffic(.1)
	if game.driven_turn_signals.direction != -1 or not arrow.visible:
		printerr("The departure signal did not resume after reversing")
		return false
	game.speed = 2.0
	for tick in 60:
		game._update_traffic(.1)
	game._update_traffic(.1)
	game.speed = 0.0
	game.calm_mode = calm
	game.steady_player_lights = steady
	if game.bus_departure_pending or game.bus_merge_time != 0 or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("Departure indicators stayed on after leaving the stop")
		return false
	game.driven_turn_signals.advance(1.0, .1, false)
	if arrow.visible or not right_arrow.visible:
		printerr("Dashboard did not indicate the right turn")
		return false
	if not right_lamps.all(func(lamp: MeshInstance3D): return lamp.visible) \
			or lamps.any(func(lamp: MeshInstance3D): return lamp.visible):
		printerr("The right turn did not light just the three right-side indicators")
		return false
	game.driven_turn_signals.advance(0.0, 0.0, false)
	print("All three departure indicators blinked through the wait and switched off after moving.")
	return true

func check_bus_indicator_mounts(body: Node3D, lamps: Array[MeshInstance3D], expected_side: float) -> bool:
	var front_lens: MeshInstance3D
	var rear_attached := false
	var side_attached := false
	for lamp in lamps:
		var lens := lamp.get_parent() as MeshInstance3D
		if lens == null or signf(body.to_local(lens.global_position).x) != expected_side:
			printerr("A bus turn indicator is on the wrong side")
			return false
		if lamp.mesh != lens.mesh:
			continue
		if lens.name.begins_with("Bus front indicator lens"):
			front_lens = lens
		rear_attached = rear_attached or lens.name.begins_with("Amber lens")
		side_attached = side_attached or lens.name.begins_with("Bus side indicator amber lens")
	if lamps.size() != 3 or not (front_lens and rear_attached and side_attached):
		printerr("Expected three bus indicators using their lens meshes")
		return false
	var model_inverse := body.global_transform.affine_inverse()
	var indicator := (model_inverse * front_lens.global_transform) * front_lens.get_aabb()
	for housing: MeshInstance3D in body.find_children("Bus running light housing*", "MeshInstance3D", true, false):
		var running_light := (model_inverse * housing.global_transform) * housing.get_aabb()
		if signf(running_light.get_center().x) != expected_side:
			continue
		var gap := indicator.position.x-running_light.end.x if expected_side > 0 else running_light.position.x-indicator.end.x
		if gap < .005:
			printerr("Bus front indicator clearance is less than 5 mm: ", gap)
			return false
		return true
	printerr("The bus front indicator has no adjacent running light housing")
	return false

func check_registration(body: Node3D) -> bool:
	var front := body.find_child("Bus front registration", true, false) as Label3D
	var rear := body.find_child("Bus rear registration", true, false) as Label3D
	var imported := body.find_child("Bus fleet registration", true, false) as MeshInstance3D
	if not front or not rear or not imported or imported.visible or front.text != "HBR 074" or rear.text != front.text:
		printerr("The front and rear registrations do not match on ", body.name)
		return false
	return true

func check_body_fittings(body: Node3D) -> bool:
	var bumper := body.find_child("Bus wraparound front bumper", true, false) as MeshInstance3D
	var original := body.find_child("Bumper", true, false) as MeshInstance3D
	var seam := body.find_child("Front towing eye cover seam", true, false) as MeshInstance3D
	var cover := body.find_child("Front towing eye cover", true, false) as MeshInstance3D
	var notch := body.find_child("Front towing eye cover release notch", true, false) as MeshInstance3D
	if not bumper or not original or original.visible or not seam or not cover or not notch:
		printerr("A bus variant is missing its front towing eye cover or fitting")
		return false
	if not mesh_meets_fitting(bumper, seam.global_position, Vector3.BACK*.005):
		printerr("A bus towing eye cover is not attached to its front bumper")
		return false
	var apron := body.find_child("Sculpted red front apron", true, false) as MeshInstance3D
	var hatch_edges := body.find_children("Front service hatch seam*", "MeshInstance3D", true, false)
	if apron == null or hatch_edges.size() != 4:
		printerr("A bus variant is missing its front apron or service hatch")
		return false
	for edge: MeshInstance3D in hatch_edges:
		if not mesh_meets_fitting(apron, edge.global_position, Vector3.BACK*.008):
			printerr("A bus service hatch edge is detached from the front apron")
			return false
	return check_roof_fairing(body) and check_rear_panel_fittings(body) and check_dashboard_finishes(body)

func check_dashboard_finishes(body: Node3D) -> bool:
	var dashboard := body.find_child("Curved dashboard housing", true, false) as MeshInstance3D
	var binnacle := body.find_child("Instrument binnacle", true, false) as MeshInstance3D
	var surround := body.find_child("Switch bank surround", true, false) as MeshInstance3D
	var rockers := body.find_children("Dashboard rocker*", "MeshInstance3D", true, false)
	var stalks := body.find_children("Bus column stalk grip*", "MeshInstance3D", true, false)
	if stalks.size() != 2 or dashboard == null or binnacle == null or surround == null or rockers.size() != 10:
		printerr("A bus variant is missing its dashboard trim or switch bank")
		return false
	var dashboard_finish := dashboard.material_override as StandardMaterial3D
	var binnacle_finish := binnacle.material_override as StandardMaterial3D
	if dashboard_finish == null or binnacle_finish == null or not dashboard_finish.detail_enabled \
			or not binnacle_finish.detail_enabled or dashboard_finish.roughness <= binnacle_finish.roughness \
			or surround.material_override != dashboard_finish:
		printerr("The bus dashboard should have distinct grained surfaces and a matching switch surround")
		return false
	return true

func check_rear_panel_fittings(body: Node3D) -> bool:
	var apron := body.find_child("Bus rounded rear apron", true, false) as MeshInstance3D
	var bumper := body.find_child("Bus wraparound rear bumper", true, false) as MeshInstance3D
	var lamps := body.find_children("Rear combination lamp housing*", "MeshInstance3D", true, false)
	var reflectors := body.find_children("Rear reflector gasket*", "MeshInstance3D", true, false)
	if apron == null or bumper == null or lamps.size() != 2 or reflectors.size() != 2:
		printerr("A bus variant is missing its rear panel fittings")
		return false
	for lamp: MeshInstance3D in lamps:
		if not mesh_meets_fitting(apron, lamp.global_position, Vector3.BACK*.045):
			printerr("A rear lamp housing is detached from the apron")
			return false
	for reflector: MeshInstance3D in reflectors:
		if not mesh_meets_fitting(bumper, reflector.global_position, Vector3.BACK*.012):
			printerr("A rear reflector is detached from the bumper")
			return false
	return true

func check_roof_fairing(body: Node3D) -> bool:
	var fairing := body.find_child("Raised roof equipment fairing", true, false) as MeshInstance3D
	var vents := body.find_children("Bus roof vent*", "Node3D", true, false)
	var lids := body.find_children("Roof service gasket*", "MeshInstance3D", true, false)
	if fairing == null or vents.size() != 4 or lids.size() != 2:
		printerr("A bus variant is missing its roof fairing fittings")
		return false
	for vent: Node3D in vents:
		var air_gap := vent.to_global(Vector3.UP*.013)
		var upper_rim := vent.to_global(Vector3.UP*.066)
		var backing := vent.get_node_or_null("Recessed duct back") as MeshInstance3D
		if mesh_meets_fitting(fairing, air_gap, Vector3.RIGHT*.028) \
				or not mesh_meets_fitting(fairing, upper_rim, Vector3.RIGHT*.028):
			printerr("A roof grille is missing its opening or surrounding fairing")
			return false
		if backing == null or absf(backing.position.x) < .080 or vent.get_child_count() != 8:
			printerr("A roof grille is missing its recessed duct or louvres")
			return false
	for gasket: MeshInstance3D in lids:
		if not mesh_meets_fitting(fairing, gasket.to_global(gasket.get_aabb().get_center()), Vector3.UP*.020):
			printerr("A roof service gasket is detached from the fairing")
			return false
	return true

func mesh_meets_fitting(panel: MeshInstance3D, global_center: Vector3, reach: Vector3) -> bool:
	var center := panel.to_local(global_center)
	var faces := panel.mesh.get_faces()
	for index in range(0,faces.size(),3):
		var hit: Variant = Geometry3D.segment_intersects_triangle(
			center+reach,center-reach,faces[index],faces[index+1],faces[index+2])
		if hit != null:
			return true
	return false

func check_accessible_bay(body: Node3D) -> bool:
	var bay := body.find_child("Bus accessible bay", true, false) as Node3D
	if bay == null or not bay.has_node("Accessible bay floor pictogram"):
		printerr("The middle door should face a marked accessible bay")
		return false
	var bay_space := bay.global_transform.affine_inverse()
	var parking_space := AABB(Vector3(-.34, .03, -.44), Vector3(.66, 1.24, 1.30))
	for pattern in ["Seat cushion*", "Seat pedestal*", "Passenger grab pole*", "Wheel arch enclosure*"]:
		for part: MeshInstance3D in body.find_children(pattern, "MeshInstance3D", true, false):
			var bounds := (bay_space * part.global_transform) * part.get_aabb()
			if parking_space.intersects(bounds):
				printerr("Accessible bay is blocked by ", part.name, ": ", bounds)
				return false
	return true

func check_door_floor(body: Node3D) -> bool:
	var floor_panel := body.find_child("Passenger saloon floor", true, false) as MeshInstance3D
	var sills := body.find_children("Passenger door sill*", "MeshInstance3D", true, false)
	if floor_panel == null or sills.size() != 3:
		printerr("The bus must have a saloon floor and three passenger door sills")
		return false
	var aisle := body.find_child("Saloon non-slip aisle", true, false) as MeshInstance3D
	var liner := body.find_child("Saloon ceiling liner", true, false) as MeshInstance3D
	var soffits := body.find_children("Saloon ceiling side liner*", "MeshInstance3D", true, false)
	if aisle == null or liner == null or soffits.size() != 2:
		printerr("A bus variant is missing its saloon finishes")
		return false
	var aisle_finish := aisle.material_override as ShaderMaterial
	var floor_finish := floor_panel.material_override as ShaderMaterial
	var liner_finish := liner.material_override as ShaderMaterial
	var soffit_finish := soffits[0].material_override as ShaderMaterial
	if aisle_finish == null or floor_finish == null or aisle_finish.shader != floor_finish.shader \
			or aisle_finish.get_shader_parameter("aisle_tone") != 1.0 or liner_finish == null \
			or soffit_finish == null or liner_finish.shader != soffit_finish.shader \
			or liner_finish.get_shader_parameter("laminate_color") == soffit_finish.get_shader_parameter("laminate_color"):
		printerr("The bus must distinguish slip-resistant flooring, ceiling liner and side trim")
		return false
	var body_space := body.global_transform.affine_inverse()
	var floor_y := ((body_space * floor_panel.global_transform) * floor_panel.get_aabb()).end.y
	for sill: MeshInstance3D in sills:
		var sill_y := ((body_space * sill.global_transform) * sill.get_aabb()).end.y
		if floor_y < sill_y or floor_y - sill_y > .15:
			printerr("The bus aisle must start no more than 15 cm above ", sill.get_path())
			return false
	return true

func check_traffic_lights(game: Node) -> bool:
	var bus: Node3D = game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.BUS], -480, 56, 1, 5.0, .8)
	var traffic_bus: Dictionary = game.traffic_data.back()
	var route := Curve3D.new()
	route.add_point(Vector3(-480,0,65))
	route.add_point(Vector3(-480,0,10))
	traffic_bus.route = route
	traffic_bus.distance = 9.0
	game._place_traffic(traffic_bus)
	var beams := bus.find_children("*", "SpotLight3D", false, false)
	var lenses := bus.find_children("Bus headlight lens*", "MeshInstance3D", true, false)
	if not check_glazing(game, bus) or not check_glazing(game, game.parked_cars[game.BUS]):
		return false
	for body: Node3D in [bus, game.parked_cars[game.BUS]]:
		if not check_registration(body) or not check_body_fittings(body) or not check_door_floor(body):
			return false
		var markers := body.find_children("Bus rear upper marker lens*", "MeshInstance3D", true, false)
		if markers.size() != 2 or not markers.all(func(lens: MeshInstance3D): return lens.material_override == game.bus_rear_marker_finish):
			printerr("A bus variant did not use the shared rear position lights")
			return false
		var plate := body.find_child("Bus rear number plate", true, false) as MeshInstance3D
		var badge := body.find_child("Bus front badge", true, false) as Label3D
		if badge == null or badge.text != "SKANIA" or badge.position.z <= 5.25:
			printerr("A bus variant is missing its front badge")
			return false
		if body.find_children("Bus mirror housing*", "MeshInstance3D", true, false).size() != 2 or body.find_children("Bus mirror glass*", "MeshInstance3D", true, false).size() != 4:
			printerr("A bus variant is missing its side mirror assemblies")
			return false
		for shell: MeshInstance3D in body.find_children("Mirror*", "MeshInstance3D", true, false):
			if shell.visible:
				printerr("An imported mirror shell is visible below its replacement")
				return false
		if plate == null or plate.material_override != game.bus_plate_finish:
			printerr("A bus variant did not use the day-controlled registration plate")
			return false
		var lamps := 0
		for part in plate.get_children():
			if part is MeshInstance3D and part.material_override == game.bus_plate_lamp_finish:
				lamps += 1
		if lamps != 2:
			printerr("A bus variant did not have two day-controlled plate lamps")
			return false
	if beams.size() != 2 or lenses.size() != 4:
		printerr("The traffic bus should have two beams and four lenses")
		return false
	for beam: SpotLight3D in beams:
		if not lenses.any(func(lens: MeshInstance3D): return lens.to_global(lens.get_aabb().get_center()).distance_to(beam.global_position) < .05):
			printerr("A traffic bus beam is detached from its lens")
			return false
	for night in [true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		if not beams.all(func(beam: SpotLight3D): return beam.visible == night) or not lenses.all(func(lens: MeshInstance3D): return (lens.get_active_material(0).emission_energy_multiplier > 0) == night):
			printerr("Traffic bus beams or lenses did not follow the day cycle")
			return false
	var centre: StandardMaterial3D = traffic_bus.brake_lens.get_meta("centre_lamp", null)
	if centre == null or centre.emission_enabled:
		printerr("The traffic bus centre brake lamp should start off")
		return false
	traffic_bus.speed = 4.0
	traffic_bus.cruise = 0.0
	game._update_traffic(.016)
	if not centre.emission_enabled:
		printerr("Traffic braking did not activate the bus centre lamp")
		return false
	traffic_bus.cruise = 5.0
	traffic_bus.speed = 0.0
	game._update_traffic(.016)
	if centre.emission_enabled:
		printerr("Traffic acceleration did not release the bus centre lamp")
		return false
	return true

func check_opposing_bus(game: Node3D) -> bool:
	game.mode = "menu"
	game._on_vehicle_selected(game.BUS)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	var stop: Vector3 = game._stop_curb(4)
	var player: Node3D = game.ambulance
	player.global_position = stop - Vector3.RIGHT * 12.0
	player.global_basis = Basis.looking_at(Vector3.RIGHT)
	var opposite_lane := -2.35
	var traffic: Node3D = game._spawn_traffic(game.VEHICLE_SCENES_ALL[game.BUS], stop.x + 14.0, opposite_lane, -1.0, 4.0, 1.0)
	var item: Dictionary = game.traffic_data.back()
	var route := Curve3D.new()
	route.add_point(Vector3(stop.x + 14.0, 0, opposite_lane))
	route.add_point(Vector3(stop.x - 26.0, 0, opposite_lane))
	item.route = route
	item.distance = 0.0
	game._place_traffic(item)
	var player_shape: AABB = game._model_bounds(player, game.vehicle_model)
	var traffic_shape: AABB = game._model_bounds(traffic, item.model)
	var player_start := player.position.x
	var traffic_start := traffic.position.x
	var minimum_gap := INF
	var crossed := false
	var traffic_wheels: Array[Node3D] = item.wheels
	if traffic_wheels.size() != 4:
		printerr("The traffic bus must have four rolling wheel assemblies")
		return false
	var initial_angles: Array[float] = []
	for wheel in traffic_wheels:
		initial_angles.append(wheel.rotation.x)
	game.mouse_gas = true
	for frame in 420:
		game._drive(1.0 / 60.0)
		game._update_traffic(1.0 / 60.0)
		var player_bounds := player.global_transform * player_shape
		var traffic_bounds := traffic.global_transform * traffic_shape
		if player_bounds.end.x >= traffic_bounds.position.x and traffic_bounds.end.x >= player_bounds.position.x:
			minimum_gap = minf(minimum_gap, player_bounds.position.z - traffic_bounds.end.z)
		if player.position.x > traffic.position.x + 5.0:
			crossed = true
			break
	game.mouse_gas = false
	if not crossed or player.position.x - player_start < 5.0 or traffic_start - traffic.position.x < 5.0 \
			or not is_finite(minimum_gap) or minimum_gap <= 0.0:
		printerr("The two buses did not meet with body clearance: ", minimum_gap, " m")
		return false
	print("Opposing buses passed Västra torget with %.2f m of model clearance." % minimum_gap)
	var traffic_travel := traffic_start - traffic.position.x
	for index in traffic_wheels.size():
		var wheel := traffic_wheels[index]
		var expected := traffic_travel / float(wheel.get_meta("radius"))
		if absf(angle_difference(initial_angles[index] + expected, wheel.rotation.x)) > .015:
			printerr("A traffic bus wheel did not follow the measured travel: ", wheel.name)
			return false
	player.global_position = stop - Vector3.RIGHT * 12.0
	game.speed = 0.0
	var prior_crash_setting: bool = game.allow_crashes
	game.allow_crashes = false
	traffic.global_position = player.global_position + Vector3.RIGHT * 16.0
	var obstacle := traffic.global_transform * traffic_shape
	game.mouse_gas = true
	for frame in 420:
		game._drive(1.0 / 60.0)
		if (player.global_transform * player_shape).intersects(obstacle):
			game.mouse_gas = false
			printerr("The player bus overlapped stopped traffic")
			return false
	game.mouse_gas = false
	var gap := obstacle.position.x - (player.global_transform * player_shape).end.x
	if absf(game.speed) > .05 or gap > 1.5 or player.position.x - player_start < 1.0:
		printerr("The player bus did not approach and stop behind traffic: gap ", gap)
		return false
	var stopped_x := player.position.x
	traffic.global_position += Vector3.FORWARD * 5.0
	game.mouse_gas = true
	for frame in 180:
		game._drive(1.0 / 60.0)
		if player.position.x > stopped_x + 2.0:
			break
	game.mouse_gas = false
	if player.position.x <= stopped_x + 2.0:
		printerr("The player bus did not resume when its lane cleared")
		return false
	game.allow_crashes = true
	player.global_position = stop - Vector3.RIGHT * 12.0
	traffic.global_basis = player.global_basis
	var clearance: float = game._player_extent().x + item.length
	traffic.global_position = player.global_position + Vector3.RIGHT * (clearance + .8)
	item.speed = 0.0
	game.speed = 7.0
	game.mouse_gas = true
	var transferred := false
	for frame in 40:
		game._drive(1.0 / 60.0)
		if item.speed > 0.0:
			var contact_gap := traffic.position.x - player.position.x - clearance
			transferred = contact_gap >= -.002 and game.speed < 7.0
			break
	game.mouse_gas = false
	game.allow_crashes = prior_crash_setting
	if not transferred:
		printerr("The bus did not transfer speed at bumper contact")
		return false
	return true

func write_incomplete_checkpoint(game: Node) -> void:
	var damaged: Dictionary = game.road_checkpoint.duplicate(true)
	damaged["tram"] = {"mode": 1}
	var config := ConfigFile.new()
	config.load(game.SETTINGS_PATH)
	config.set_value("player", "road_checkpoint", damaged)
	config.save(game.SETTINGS_PATH)


func check_driver(game: Node) -> bool:
	var wheel: Node3D = game.cabin_wheel
	var driver: Node3D = game.road_driver
	var bus: Node3D = game.ambulance
	if not wheel or bus.to_local(wheel.global_position).x >= 0.0:
		printerr("Bus steering wheel is missing or is on the wrong side")
		return false
	var stalks := game.vehicle_model.find_children("Bus column stalk grip*", "MeshInstance3D", true, false) as Array
	if stalks.size() != 2:
		printerr("The bus must have two steering column stalks")
		return false
	var stalk_rest: Array[Vector3] = []
	for stalk: MeshInstance3D in stalks:
		stalk_rest.append(bus.to_local(stalk.global_position))
	var door_sills: Array[Node] = game.vehicle_model.find_children("Passenger door sill*","MeshInstance3D",true,false)
	var tyres: Array[Node] = game.vehicle_model.find_children("Däck*","MeshInstance3D",true,false)
	if door_sills.size() != 3 or tyres.size() != 4:
		printerr("Bus door or wheel geometry is missing: ",door_sills.size()," sills, ",tyres.size()," tyres")
		return false
	var cushion := game.vehicle_model.find_child("Driver seat cushion",true,false) as MeshInstance3D
	var cushion_bounds := cushion.get_aabb()
	for alma in [true,false]:
		game.play_as_alma = alma
		game._apply_player_appearance()
		game._refresh_ui()
		if not driver.is_visible_in_tree() or absf(bus.to_local(driver.global_position).x-bus.to_local(wheel.global_position).x) > .03:
			printerr("Bus driver is not seated behind the wheel")
			return false
		var jacket := driver.get_node("Jacket") as MeshInstance3D
		var fabric := jacket.material_override as StandardMaterial3D
		var insignia := jacket.get_node_or_null("Bus uniform insignia") as Node3D
		if fabric == null or not fabric.albedo_color.is_equal_approx(Color("#223751")) or insignia == null:
			printerr("The bus driver must wear the navy uniform")
			return false
		for arm: Node3D in driver.get_meta("arms"):
			var upper := arm.get_child(0) as MeshInstance3D
			var forearm := arm.get_node("Forearm") as MeshInstance3D
			if upper.material_override != fabric or forearm.material_override != fabric:
				printerr("The bus driver's sleeves must match the uniform jacket")
				return false
		for detail in ["Name badge","Uniform tie"]:
			var accessory := insignia.get_node_or_null(detail) as MeshInstance3D
			if accessory == null or not accessory.is_visible_in_tree():
				printerr("The bus driver's uniform is missing ", detail)
				return false
		for turn in [-1.0,1.0,0.0]:
			game.mouse_steering = turn
			game.steering = turn
			game._drive(1.0/60.0)
			for index in stalks.size():
				var stalk: MeshInstance3D = stalks[index]
				if not bus.to_local(stalk.global_position).is_equal_approx(stalk_rest[index]):
					printerr("A bus column stalk rotated with the steering wheel")
					return false
				var plane_side := signf(wheel.to_local(stalk.global_position).dot(game.cabin_wheel_axis))
				for corner in 8:
					var point := wheel.to_local(stalk.to_global(stalk.get_aabb().get_endpoint(corner)))
					if plane_side*point.dot(game.cabin_wheel_axis) < .045:
						printerr("A bus column stalk is too close to the steering wheel plane")
						return false
			var contact := cushion.to_local(driver.to_global(Vector3.UP * .64))
			if absf(contact.y - cushion_bounds.end.y) > .035 \
					or contact.x < cushion_bounds.position.x or contact.x > cushion_bounds.end.x \
					or contact.z < cushion_bounds.position.z or contact.z > cushion_bounds.end.z:
				printerr("The bus driver lost seat contact while steering: ", contact)
				return false
			if game.front_knuckles.size() != 2:
				printerr("Both front wheels must steer")
				return false
			for joint: Node3D in game.front_knuckles:
				if not is_equal_approx(joint.rotation.y,-turn*deg_to_rad(33.0)):
					printerr("Front wheel did not reach the tested steering angle")
					return false
			var bus_inverse := bus.global_transform.affine_inverse()
			for sill: MeshInstance3D in door_sills:
				var door_bounds: AABB = (bus_inverse*sill.global_transform)*sill.get_aabb()
				for tyre: MeshInstance3D in tyres:
					var tyre_bounds: AABB = (bus_inverse*tyre.global_transform)*tyre.get_aabb()
					var longitudinal_gap := maxf(door_bounds.position.z-tyre_bounds.end.z,tyre_bounds.position.z-door_bounds.end.z)
					if longitudinal_gap < .06:
						printerr("A bus door is too close to a wheel: ",longitudinal_gap)
						return false
			var arms: Array = driver.get_meta("arms")
			for index in arms.size():
				var hand: Node3D = arms[index].get_node("Hand")
				var grip: Vector3 = wheel.to_global(Vector3.RIGHT*game.grip_radius*(-1 if index == 0 else 1))
				if hand.to_global(game.PALM_GRIP).distance_to(grip) > .01:
					printerr("Bus driver lost their grip while steering")
					return false
	var blades: Array[Node] = game.vehicle_model.find_children("Windscreen wiper blade*","MeshInstance3D",true,false)
	if blades.size() != 2 or game.wiper_pivots.size() != 2:
		printerr("Both bus wipers must have a working pivot")
		return false
	var parked_heights: Array[float] = []
	game.weather.intensity = Vector2.ZERO
	game._advance_wipers(TAU)
	for blade: MeshInstance3D in blades:
		parked_heights.append(blade.to_global(blade.get_aabb().get_center()).y)
	for precipitation in [Vector2.RIGHT,Vector2.DOWN]:
		game.weather.intensity = precipitation
		game._advance_wipers(PI/5.4)
		for index in blades.size():
			var blade := blades[index] as MeshInstance3D
			if blade.to_global(blade.get_aabb().get_center()).y <= parked_heights[index]+.1:
				printerr("Precipitation did not lift both bus wipers")
				return false
		game.weather.intensity = Vector2.ZERO
		game._advance_wipers(TAU)
		for index in blades.size():
			var blade := blades[index] as MeshInstance3D
			if not is_equal_approx(blade.to_global(blade.get_aabb().get_center()).y,parked_heights[index]):
				printerr("A bus wiper did not return to its parked position")
				return false
	game.camera_f6 = true
	var view_key := InputEventKey.new()
	view_key.pressed = true
	game.phone.open_button.pressed.emit()
	for key in [KEY_C, KEY_F6]:
		view_key.keycode = key
		game._unhandled_key_input(view_key)
		if game.cockpit_view:
			printerr("A camera shortcut changed the view while the phone was open")
			return false
	game.phone.toggle()
	game._unhandled_key_input(view_key)
	if not game.cockpit_view or driver.visible:
		printerr("Bus driver obstructed the cockpit camera")
		return false
	var previous_locale := TranslationServer.get_locale()
	for locale in ["en","de","es","fi","fr","nb","sv"]:
		TranslationServer.set_locale(locale)
		for speed_mps in [0.0,5.0,-2.0]:
			# Simulate a frame in which steering or contact limited the actual travel.
			game.speedometer_actor = game.ambulance
			game.measured_speed = absf(speed_mps)
			game.speed = -12.0 if speed_mps < 0.0 else 12.0
			game._refresh_status()
			var expected := game.tr("%d km/h") % roundi(absf(speed_mps)*3.6)
			if game.dash_speed.text != expected or game.speedometer.text != expected:
				printerr("Bus dashboard did not report the current speed")
				return false
			var direction := "Reversing" if speed_mps < 0.0 else "Forward" if speed_mps > 0.0 else "Stopped"
			if game.dash_direction.text != direction:
				printerr("Bus dashboard did not indicate the actual movement state")
				return false
			for label: Label3D in [game.dash_speed,game.dash_direction]:
				var width := ThemeDB.fallback_font.get_string_size(label.atr(label.text),HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size).x
				if width*label.pixel_size > .311:
					printerr("Bus dashboard text is wider than its screen in ",locale)
					return false
	TranslationServer.set_locale(previous_locale)
	game.speed = 0.0
	game.mode = "complete"
	view_key.keycode = KEY_ENTER
	game._unhandled_key_input(view_key)
	if game.cockpit_view or not driver.visible:
		printerr("A new bus trip inherited the previous driver's camera")
		return false
	return true
