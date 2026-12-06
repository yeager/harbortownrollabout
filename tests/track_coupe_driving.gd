extends SceneTree
## Run with godot --headless --script res://tests/track_coupe_driving.gd

func _initialize() -> void:
	call_deferred("check_porsche")

func measure_car(game, vehicle: int, gentle: bool) -> Vector2:
	game.paused = true
	game._on_vehicle_selected(vehicle)
	game.paused = false
	game.gentle_driving = gentle
	game.ambulance.position = Vector3(-490, 0, -45.8)
	game.ambulance.rotation.y = -PI * 0.5
	game.mouse_gas = true
	var after_one_second := 0.0
	var peak := 0.0
	for frame in 360:
		# Measure the powertrain on a clear section, away from junctions.
		game.ambulance.position = Vector3(-490, 0, -45.8)
		game._drive(1.0 / 60.0)
		peak = maxf(peak, game.speed)
		if frame == 59:
			after_one_second = game.speed
	return Vector2(after_one_second, peak)

func check_porsche() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._start_game()
	var porsche: int = game.PORSCHE
	if porsche < 0:
		printerr("Porsche missing from vehicle selector")
		quit(1)
		return
	for gentle in [true, false]:
		var taxi := measure_car(game, game.TAXI, gentle)
		var sports := measure_car(game, porsche, gentle)
		print("Gentle ", gentle, " | taxi and GT3 RS at 1 s and maximum (m/s): ", taxi, " ", sports)
		var taxi_mass: float = game.Mass.for_model(game.VEHICLE_SCENES_ALL[game.TAXI])
		var sports_mass: float = game.Mass.for_model(game.VEHICLE_SCENES_ALL[porsche])
		var acceleration_ratio: float = 3 * game.Mass.road_response(sports_mass) / game.Mass.road_response(taxi_mass)
		if taxi.x <= 0 or not is_equal_approx(sports.x, taxi.x * acceleration_ratio) or not is_equal_approx(sports.y, taxi.y * 3):
			printerr("Expected rapid acceleration and three times the ordinary top speed")
			quit(1)
			return
	if game.player_wheels.size() != 4 or not game.player_brake_lens:
		printerr("Porsche wheel or brake-light rig missing")
		quit(1)
		return
	var before: Vector3 = game.ambulance.global_position
	var speed_sample_delta := 1.0 / 60.0
	game._process(speed_sample_delta)
	var motion: Vector3 = game.ambulance.global_position - before
	var kmh := roundi(Vector2(motion.x, motion.z).length() * 3.6 / speed_sample_delta)
	if kmh <= 120 or game.speedometer_range < kmh or game.speedometer_kmh != kmh or game.speedometer.text != game.tr("%d km/h") % kmh:
		printerr("Speedometer did not show the measured high speed: ", kmh, " km/h")
		quit(1)
		return
	var actual_kmh := Vector2(motion.x, motion.z).length() * 3.6 / speed_sample_delta
	if not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0 + 240.0 * actual_kmh / game.speedometer_range):
		printerr("The needle did not match the measured speed")
		quit(1)
		return
	var unrestricted_scale: float = game.speedometer_range
	game.gentle_driving = true
	game._refresh_speedometer()
	if game.speedometer_range != unrestricted_scale or game.speedometer_kmh != kmh:
		printerr("Selecting gentle driving shrank the scale while the car was still above its limit")
		quit(1)
		return
	game.measured_speed = 20.0
	game._refresh_speedometer()
	if game.speedometer_range != 90.0 or game.speedometer_kmh != 72:
		printerr("The speedometer did not adapt after the car slowed to its new range")
		quit(1)
		return
	game.gentle_driving = false
	var needle_positions := PackedFloat64Array()
	for fractional_kmh in [10.1, 10.4]:
		game.measured_speed = fractional_kmh / 3.6
		game._refresh_speedometer()
		if game.speedometer_kmh != 10 or not is_equal_approx(game.speedometer_needle_fraction, fractional_kmh / game.speedometer_range):
			printerr("The needle must move even while the displayed km/h stays the same")
			quit(1)
			return
		needle_positions.append(game.speedometer_needle.rotation_degrees)
	if needle_positions[0] >= needle_positions[1]:
		printerr("The needle stayed still as the measured speed increased")
		quit(1)
		return
	print("Speedometer matched the measured ", kmh, " km/h.")
	for time in [1, 0]:
		game.time_mode = time
		game._update_daylight(0)
		var lenses = game.vehicle_model.find_children("Headlight lens*", "MeshInstance3D", true, false)
		if lenses.size() != 2 or game.headlights.size() != 2:
			printerr("Expected two projector headlights")
			quit(1)
			return
		for i in lenses.size():
			var lens = lenses[i]
			var beam = game.headlights[i]
			var origin = lens.to_global(lens.get_aabb().get_center())
			var night: bool = time == 1
			if beam.global_position.distance_to(origin) > .05 or beam.visible != night or (lens.get_active_material(0).emission_energy_multiplier > 0) != night:
				printerr("Headlight lens and beam did not match the selected time of day")
				quit(1)
				return
	game.mouse_gas = false
	game.mouse_brake = true
	for frame in 360:
		game._drive(1.0 / 60.0)
	if not game.reverse_lens or game.reverse_lens.emission_energy_multiplier != 0 or game.player_brake_lens.emission_energy_multiplier < 2:
		printerr("Expected red brake lights and unlit reversing lights at a braked stop")
		quit(1)
		return
	game.mouse_brake = false
	game._drive(1.0 / 60.0)
	Input.action_press("ui_down")
	game._drive(1.0 / 60.0)
	Input.action_release("ui_down")
	if game.speed >= 0 or game.reverse_lens.emission_energy_multiplier < 1:
		printerr("Expected white reversing lights while backing up")
		quit(1)
		return
	game.mouse_brake = true
	game._drive(1.0 / 60.0)
	game._change_seat()
	if not game.walker.visible or not game.parked_cars[porsche].visible:
		printerr("Could not park and leave the GT3 RS")
		quit(1)
		return
	game._change_seat()
	if game.vehicle_index != porsche or game.walker.visible:
		printerr("Could not re-enter the GT3 RS")
		quit(1)
		return
	if game.speedometer_kmh != 0:
		printerr("Speedometer retained the previous reading after re-entering the car")
		quit(1)
		return
	game.ambulance.position = Vector3(-490, 0, -45.8)
	game.ambulance.rotation.y = -PI * .5
	game.mouse_gas = true
	for frame in 30:
		game._process(speed_sample_delta)
	if game.speedometer_kmh <= 0:
		printerr("The vehicle change test needs a nonzero reading first")
		quit(1)
		return
	game._toggle_pause()
	game.vehicle_selector.get_child(game.TAXI).pressed.emit()
	game.start_button.pressed.emit()
	if game.vehicle_index != game.TAXI or game.paused or not game.speedometer_face.is_visible_in_tree() \
			or game.speedometer.text != game.tr("%d km/h") % 0 \
			or not is_equal_approx(game.speedometer_needle.rotation_degrees, 150.0):
		printerr("The stationary taxi must show zero before the first driving update")
		quit(1)
		return
	for target_kmh: float in [5.0, 15.0, 25.0]:
		game.ambulance.position = Vector3(-490, 0, -45.8)
		game.ambulance.rotation.y = -PI * .5
		game.speed = 0.0
		Input.action_press("pad_accelerate", target_kmh / (3.6 * game._road_top_speed()))
		for frame in 120:
			game._process(speed_sample_delta)
		var start_sample: Vector3 = game.ambulance.global_position
		for frame in 30:
			game._process(speed_sample_delta)
		Input.action_release("pad_accelerate")
		var travel: Vector3 = game.ambulance.global_position - start_sample
		var measured_kmh := Vector2(travel.x, travel.z).length() * 3.6 / (30 * speed_sample_delta)
		var measured_angle: float = 150.0 + 240.0 * measured_kmh / game.speedometer_range
		if absf(measured_kmh - target_kmh) > .05 or game.speedometer_kmh != roundi(measured_kmh) \
				or absf(game.speedometer_needle.rotation_degrees - measured_angle) > .1:
			printerr("Steady speedometer reading disagreed with measured speed: ", target_kmh, " / ", measured_kmh)
			quit(1)
			return
	game.speed = 0.0
	for vehicle: int in [game.TAXI, game.TIPPER]:
		if game.vehicle_index != vehicle:
			game._toggle_pause()
			game.vehicle_selector.get_child(vehicle).pressed.emit()
			game.start_button.pressed.emit()
		game.ambulance.position = Vector3(-470, 0, -45.8)
		game.ambulance.rotation.y = -PI * .5
		Input.action_press("ui_down")
		var maximum_reverse := 0.0
		for frame in 90:
			var origin: Vector3 = game.ambulance.global_position
			game._process(speed_sample_delta)
			var reverse_motion: Vector3 = game.ambulance.global_position - origin
			var reverse_kmh := Vector2(reverse_motion.x, reverse_motion.z).length() * 3.6 / speed_sample_delta
			maximum_reverse = maxf(maximum_reverse, reverse_kmh)
			var expected_angle := 150.0 + 240.0 * clampf(reverse_kmh / game.speedometer_range, 0.0, 1.0)
			if reverse_motion.x > .0001 or game.speedometer.text != game.tr("%d km/h") % roundi(reverse_kmh) \
					or not is_equal_approx(game.speedometer_needle.rotation_degrees, expected_angle):
				Input.action_release("ui_down")
				printerr("Reverse speedometer disagreed with actual motion for ", game.VEHICLE_NAMES_ALL[vehicle])
				quit(1)
				return
		Input.action_release("ui_down")
		if maximum_reverse < 2.0:
			printerr("The reverse speed probe did not reach a measurable speed")
			quit(1)
			return
		print("Measured reverse speedometer up to ", snappedf(maximum_reverse, .1), " km/h for ", game.VEHICLE_NAMES_ALL[vehicle])
	game.queue_free()
	await process_frame
	await process_frame
	quit()
