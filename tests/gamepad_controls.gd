extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func axis(which: int, value: float, device := 1) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = device
	event.axis = which
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func set_button(which: int, pressed: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.device = 1
	event.button_index = which
	event.pressed = pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func button(which: int) -> void:
	set_button(which, true)
	set_button(which, false)

func check_bulldozer(game) -> bool:
	game.mode = "menu"
	game.vehicle_selector.get_child(game.BULLDOZER).pressed.emit()
	game.start_button.pressed.emit()
	if game.vehicle_index != game.BULLDOZER:
		return false
	var start: Transform3D = game.ambulance.transform
	var tracks = game.bulldozer_tracks
	var circuit_length: float = tracks.circuit.get_baked_length()
	var start_offsets: Vector2 = tracks.offsets
	axis(JOY_AXIS_LEFT_X, .85)
	for frame in 30:
		game._drive(1.0 / 60.0)
	axis(JOY_AXIS_LEFT_X, 0)
	if start.origin.distance_to(game.ambulance.position) > .05 or start.basis.z.angle_to(game.ambulance.basis.z) < .1:
		return false
	var turn_offsets: Vector2 = (tracks.offsets - start_offsets).posmod(circuit_length)
	if turn_offsets.x <= .1 or turn_offsets.x >= circuit_length * .5 \
			or not is_equal_approx(turn_offsets.x + turn_offsets.y, circuit_length):
		printerr("The bulldozer belts did not counter-rotate during the pivot")
		return false
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	for frame in 60:
		game._drive(1.0 / 60.0)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	var drove_forward: bool = game.speed > 0.5 and start.origin.distance_to(game.ambulance.position) > .5
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	for frame in 60:
		game._drive(1.0 / 60.0)
	var stopped := is_zero_approx(float(game.speed))
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	game._drive(1.0 / 60.0)
	var reverse_offsets: Vector2 = tracks.offsets
	var reverse_origin: Vector3 = game.ambulance.global_position
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	for frame in 60:
		game._drive(1.0 / 60.0)
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	var reverse_steps: Vector2 = (reverse_offsets - tracks.offsets).posmod(circuit_length)
	var reverse_distance: float = reverse_origin.distance_to(game.ambulance.global_position)
	if reverse_distance <= .1 or not is_equal_approx(reverse_steps.x, reverse_steps.y) \
			or absf(reverse_steps.x - reverse_distance) > .02:
		printerr("Both bulldozer belts must follow the machine's reverse travel")
		return false
	return drove_forward and stopped and game.speed < -.5

func check_excavator(game) -> bool:
	game.mode = "menu"
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size()).pressed.emit()
	set_button(JOY_BUTTON_LEFT_SHOULDER, true)
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_RIGHT_X, .8)
	game.start_button.pressed.emit()
	if not game.operating_excavator:
		return false
	game.boom_joint.rotation.x = -.40
	game.stick_joint.rotation.x = 0
	game.bucket_joint.rotation.x = 0
	var hull: Transform3D = game.excavator.transform
	var slew: float = game.cab_turntable.rotation.y
	var orbit: float = game.orbit_angle
	game._drive_excavator(.15)
	if not is_equal_approx(game.cab_turntable.rotation.y, slew) \
		or not is_zero_approx(game.bucket_joint.rotation.x):
		printerr("Held sticks moved the excavator arm when launching from the gallery")
		return false
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_LEFT_Y, -.8)
	axis(JOY_AXIS_RIGHT_X, .8)
	axis(JOY_AXIS_RIGHT_Y, -.8)
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	button(JOY_BUTTON_START)
	button(JOY_BUTTON_START)
	game._drive_excavator(.15)
	if game.paused or not is_equal_approx(game.cab_turntable.rotation.y, slew) \
		or not is_equal_approx(game.boom_joint.rotation.x, -.40) \
		or not is_zero_approx(game.stick_joint.rotation.x) \
		or not is_zero_approx(game.bucket_joint.rotation.x):
		printerr("Held sticks moved the excavator arm when resuming")
		return false
	for stick_axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
		axis(stick_axis, 0)
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_LEFT_Y, -.8)
	axis(JOY_AXIS_RIGHT_X, .8)
	axis(JOY_AXIS_RIGHT_Y, -.8)
	game._process(.15)
	var arm_moved: bool = (
		game.cab_turntable.rotation.y < slew - .03
		and game.boom_joint.rotation.x < -.42
		and game.stick_joint.rotation.x > .03
		and game.bucket_joint.rotation.x > .03
	)
	set_button(JOY_BUTTON_LEFT_SHOULDER, false)
	for stick_axis in [JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y, JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y]:
		axis(stick_axis, 0)
	game._drive_excavator(.15)
	var blocked: bool = game.excavator.transform.is_equal_approx(hull) and is_equal_approx(game.orbit_angle, orbit)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	game._drive_excavator(.05)
	axis(JOY_AXIS_TRIGGER_RIGHT, lerpf(game.gamepad_trigger_deadzone, 1.0, .5))
	game._drive_excavator(.1)
	var partial_speed: float = game.crawler_speed
	game.excavator.transform = hull
	game.crawler_speed = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	game._drive_excavator(.1)
	if partial_speed <= 0.0 or not is_equal_approx(partial_speed, game.crawler_speed * .5):
		printerr("Excavator acceleration must follow the analog trigger")
		return false
	for frame in 45:
		game._drive_excavator(1.0 / 60)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	var drove: bool = hull.origin.distance_to(game.excavator.position) > .3
	var driven_pose: Transform3D = game.excavator.transform
	var moving_speed: float = game.crawler_speed
	game._drive_excavator(.1)
	if not (0.0 < game.crawler_speed and game.crawler_speed < moving_speed):
		printerr("The excavator must slow progressively with both triggers released")
		return false
	var reverse_speeds: Array[float] = []
	for trigger in [lerpf(game.gamepad_trigger_deadzone, 1.0, .5), 1.0]:
		game.excavator.transform = hull
		game.crawler_speed = 0.0
		axis(JOY_AXIS_TRIGGER_LEFT, trigger)
		game._drive_excavator(.1)
		reverse_speeds.append(game.crawler_speed)
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	if reverse_speeds[0] >= 0.0 or not is_equal_approx(reverse_speeds[0], reverse_speeds[1] * .5):
		printerr("Excavator reverse acceleration must follow the analog trigger")
		return false
	game.excavator.transform = driven_pose
	game.crawler_speed = 0.0
	button(JOY_BUTTON_X)
	if game.operating_excavator or not game.walker.visible:
		return false
	set_button(JOY_BUTTON_LEFT_SHOULDER, true)
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_RIGHT_X, .8)
	var parked_slew: float = game.cab_turntable.rotation.y
	var parked_bucket: float = game.bucket_joint.rotation.x
	button(JOY_BUTTON_X)
	game._drive_excavator(.15)
	var boarded_with_arm_still: bool = game.operating_excavator \
		and is_equal_approx(game.cab_turntable.rotation.y, parked_slew) \
		and is_equal_approx(game.bucket_joint.rotation.x, parked_bucket)
	set_button(JOY_BUTTON_LEFT_SHOULDER, false)
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_RIGHT_X, 0)
	return arm_moved and blocked and drove and boarded_with_arm_still

func check_watercraft_and_tram(game) -> bool:
	var half_trigger := lerpf(game.gamepad_trigger_deadzone, 1.0, .5)
	game.mode = "menu"
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size() + 2).pressed.emit()
	game.start_button.pressed.emit()
	if not game.boating:
		return false
	button(JOY_BUTTON_Y)
	if not game.boat_cab_view or not game.camera_button.text.ends_with(" · Y"):
		printerr("Y must select the helm camera and update the controller hint")
		return false
	axis(JOY_AXIS_RIGHT_X, .8)
	game._process(1.0 / 60.0)
	axis(JOY_AXIS_RIGHT_X, 0)
	if is_zero_approx(game.cockpit_look.x):
		printerr("The right stick must turn the helm camera")
		return false
	button(JOY_BUTTON_Y)
	if game.boat_cab_view or not game.cockpit_look.is_zero_approx():
		printerr("Y must restore the chase camera and clear helm look")
		return false
	var berth: Transform3D = game.launch.transform
	if not game._gamepad_control_hint().contains("X"):
		printerr("Motorboat at the pier must show the disembark button")
		return false
	game.launch.position.x -= 8.0
	if game._gamepad_control_hint() != tr("Left stick Steer · RT Gas · LT Slow or reverse"):
		printerr("Motorboat offshore must show boating controls without a disembark button")
		return false
	game.launch.transform = berth
	button(JOY_BUTTON_X)
	if game.boating or not game.walker.visible:
		return false
	axis(JOY_AXIS_LEFT_X, .8)
	button(JOY_BUTTON_X)
	game._drive_launch(.15)
	if not game.boating or not is_zero_approx(game.launch_helm_angle):
		printerr("Boarding the motorboat with a held stick must keep the helm centered")
		return false
	axis(JOY_AXIS_LEFT_X, 0)
	game.siren_player.pitch_scale = .8
	var propeller_phase: float = game.launch_propeller.rotation.z
	axis(JOY_AXIS_TRIGGER_RIGHT, half_trigger)
	game._drive_launch(.02)
	var forward_spin := wrapf(game.launch_propeller.rotation.z - propeller_phase, -PI, PI)
	var drive_pitch: float = game.siren_player.pitch_scale
	if not is_equal_approx(game.launch_throttle.rotation.x, .36):
		printerr("Motorboat throttle lever must show partial forward input")
		return false
	game._update_moorings(0.0)
	var wash: Vector3 = game.water_finish.get_shader_parameter("launch_propeller_wash")
	var propeller: Vector3 = game.launch_propeller.global_position
	if not wash.is_equal_approx(Vector3(propeller.x, propeller.z, .5)):
		printerr("Propeller wash must follow the propeller position and throttle")
		return false
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	propeller_phase = game.launch_propeller.rotation.z
	game._drive_launch(.005)
	if drive_pitch <= .8 or game.siren_player.pitch_scale >= drive_pitch or game.launch_speed <= 0.0:
		printerr("Motorboat revs must rise with throttle and fall while coasting")
		return false
	game._update_moorings(0.0)
	wash = game.water_finish.get_shader_parameter("launch_propeller_wash")
	if not is_zero_approx(wash.z) or float(game.water_finish.get_shader_parameter("wake_strength")) <= 0.0:
		printerr("Neutral must remove propeller wash while preserving the moving hull wake")
		return false
	if not is_zero_approx(game.launch_throttle.rotation.x):
		printerr("Motorboat throttle lever must return to neutral while coasting")
		return false
	if not is_equal_approx(game.launch_propeller.rotation.z, propeller_phase):
		printerr("Motorboat propeller must stop driving in neutral while the hull coasts")
		return false
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	game._drive_launch(.02)
	var reverse_spin := wrapf(game.launch_propeller.rotation.z - propeller_phase, -PI, PI)
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	if not is_equal_approx(game.launch_throttle.rotation.x, -.72):
		printerr("Motorboat throttle lever must lean back in reverse")
		return false
	if forward_spin <= 0.0 or reverse_spin >= 0.0:
		printerr("Motorboat propeller must turn with the selected direction of thrust")
		return false
	game.launch.transform = berth
	game.launch_speed = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, half_trigger)
	game._drive_launch(.25)
	var partial_speed: float = game.launch_speed
	game.launch.transform = berth
	game.launch_speed = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	game._drive_launch(.25)
	var full_speed: float = game.launch_speed
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	if partial_speed <= 0.0 or not is_equal_approx(partial_speed, full_speed * .5):
		return false
	axis(JOY_AXIS_LEFT_X, -.8)
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	game._drive_launch(.5)
	var backed_and_turned: bool = game.launch_speed < 0.0 and not game.launch.basis.is_equal_approx(berth.basis)
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	if not backed_and_turned or game.launch_helm_angle >= -.1:
		return false
	if not is_equal_approx(game.outboard.rotation.y, -game.launch_helm_angle * (.52 / .85)):
		return false
	game._update_moorings(0.0)
	var wash_direction: Vector2 = game.water_finish.get_shader_parameter("launch_propeller_direction")
	var stern_direction: Vector2 = game.water_finish.get_shader_parameter("launch_stern_direction")
	var shaft_aft: Vector3 = -game.outboard.global_basis.z
	if not wash_direction.is_equal_approx(Vector2(shaft_aft.x, shaft_aft.z).normalized()) \
		or wash_direction.dot(stern_direction) <= .8 or wash_direction.is_equal_approx(stern_direction):
		printerr("Propeller wash must swivel with the outboard while the stern light faces aft")
		return false
	wash = game.water_finish.get_shader_parameter("launch_propeller_wash")
	if not is_equal_approx(wash.z, -1.0):
		printerr("Reversing must direct propeller wash toward the hull")
		return false
	game._drive_launch(.5)
	if not is_zero_approx(game.launch_helm_angle) or not is_zero_approx(game.outboard.rotation.y):
		return false
	game.mode = "menu"
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size() + 1).pressed.emit()
	game.start_button.pressed.emit()
	if game.tram_mode != 2:
		return false
	# Measure pedal response on a clear section, apart from station and signal braking.
	var route_length: float = game.tram.track.get_baked_length()
	var pedestrians: Array[AABB] = game.tram._street_users(game._visible_parked_bounds())
	var clear_distance := -1.0
	for offset in range(12, 75, 3):
		game.tram.distance = fposmod(game.tram.stops[0] + offset, route_length)
		if game.tram.distance_to_next_stop() > 12.0 and game.street_signals.tram_clearance(game.tram.distance, route_length) > 12.0 \
				and is_equal_approx(game.tram._safe_tram_step(1.0, pedestrians, game.tram.track, game.tram.distance), 1.0):
			clear_distance = game.tram.distance
			break
	if clear_distance < 0.0:
		printerr("No clear track found for the analogue pedal test")
		return false
	game.tram.place_sections()
	game.tram.dwell = 0.0
	game.tram.velocity = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, half_trigger)
	game._process(.15)
	var partial_acceleration: float = game.tram.velocity
	game.tram.distance = clear_distance
	game.tram.place_sections()
	game.tram.velocity = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	game._process(.15)
	var full_acceleration: float = game.tram.velocity
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	if partial_acceleration <= 0.0 or not is_equal_approx(partial_acceleration, full_acceleration * .5):
		printerr("Tram half/full throttle velocities: ", partial_acceleration, " / ", full_acceleration)
		return false

	game.tram.distance = clear_distance
	game.tram.place_sections()
	game.tram.velocity = 2.0
	axis(JOY_AXIS_TRIGGER_LEFT, half_trigger)
	game._process(.15)
	var partial_braking: float = 2.0 - game.tram.velocity
	game.tram.distance = clear_distance
	game.tram.place_sections()
	game.tram.velocity = 2.0
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	game._process(.15)
	var full_braking: float = 2.0 - game.tram.velocity
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	return partial_braking > 0.0 and is_equal_approx(partial_braking, full_braking * .5)

func check_settings(game) -> bool:
	var dialog := game.find_child("GameSettings", true, false) as AcceptDialog
	var deadzone := dialog.find_child("GamepadDeadzone", true, false) as HSlider
	var camera_deadzone := dialog.find_child("GamepadCameraDeadzone", true, false) as HSlider
	var trigger_deadzone := dialog.find_child("GamepadTriggerDeadzone", true, false) as HSlider
	var camera_speed := dialog.find_child("GamepadCameraSpeed", true, false) as HSlider
	var invert := dialog.find_child("GamepadInvertY", true, false) as CheckButton
	var invert_horizontal := dialog.find_child("GamepadInvertX", true, false) as CheckButton
	var reset := dialog.find_child("GamepadReset", true, false) as Button
	var previous_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("sv" if previous_locale != "sv" else "en")
	await process_frame
	var localized_sliders := deadzone.accessibility_name == tr("Left stick dead zone") \
		and camera_deadzone.accessibility_name == tr("Right stick dead zone") \
		and trigger_deadzone.accessibility_name == tr("Trigger dead zone") \
		and camera_speed.accessibility_name == tr("Gamepad camera speed")
	TranslationServer.set_locale(previous_locale)
	await process_frame
	if not localized_sliders:
		return false
	var tabs := deadzone.get_parent().get_parent().get_parent().get_parent() as TabContainer
	var settings := game.find_child("SettingsButton", true, false) as Button
	settings.grab_focus()
	button(JOY_BUTTON_A)
	await process_frame
	tabs.current_tab = 1
	await process_frame
	await process_frame
	var game_volume: HSlider = game.game_volume_slider
	var traffic_sirens: HSlider = game.traffic_volume_slider
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		await process_frame
		await process_frame
		if not game_volume.is_visible_in_tree() or not traffic_sirens.is_visible_in_tree() \
				or traffic_sirens.global_position.y < game_volume.get_global_rect().end.y:
			printerr("Game volume and traffic sirens must occupy separate rows in ", locale)
			return false
	TranslationServer.set_locale(previous_locale)
	await process_frame
	var original_master := game_volume.value
	var original_sirens := traffic_sirens.value
	var siren: AudioStreamPlayer3D = game.emergency_traffic.front().siren
	traffic_sirens.value = 30.0
	game_volume.grab_focus()
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != traffic_sirens:
		printerr("D-pad down must move from game volume to traffic sirens")
		return false
	button(JOY_BUTTON_DPAD_LEFT)
	if game_volume.value != original_master or game.traffic_siren_volume != 25.0 \
			or not is_equal_approx(siren.volume_db, -6.0 + linear_to_db(.25)):
		printerr("The traffic siren slider must only change traffic sirens")
		return false
	button(JOY_BUTTON_DPAD_UP)
	if dialog.gui_get_focus_owner() != game_volume:
		printerr("D-pad up must move from traffic sirens to game volume")
		return false
	game_volume.value = 55.0
	button(JOY_BUTTON_DPAD_LEFT)
	if traffic_sirens.value != 25.0 or not is_equal_approx(AudioServer.get_bus_volume_db(0), linear_to_db(.5)):
		printerr("The game volume slider must change the master independently")
		return false
	game_volume.value = original_master
	traffic_sirens.value = original_sirens
	tabs.current_tab = 0
	await process_frame
	button(JOY_BUTTON_LEFT_SHOULDER)
	await process_frame
	if tabs.current_tab != tabs.get_tab_count() - 1:
		return false
	if dialog.gui_get_focus_owner() != deadzone:
		return false
	button(JOY_BUTTON_DPAD_RIGHT)
	if not is_equal_approx(deadzone.value, 21.0):
		return false
	deadzone.value = 40.0
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != camera_deadzone:
		return false
	button(JOY_BUTTON_DPAD_LEFT)
	if camera_deadzone.value != 19.0:
		return false
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != trigger_deadzone:
		return false
	button(JOY_BUTTON_DPAD_RIGHT)
	if trigger_deadzone.value != 21.0:
		return false
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != camera_speed:
		return false
	button(JOY_BUTTON_DPAD_RIGHT)
	game._load_preferences()
	if camera_speed.value != 105.0 or not is_equal_approx(game.gamepad_camera_speed, 1.05):
		printerr("Camera speed must change and persist in five-percent steps")
		return false
	camera_speed.value = 150.0
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != invert:
		return false
	button(JOY_BUTTON_A)
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != invert_horizontal:
		return false
	button(JOY_BUTTON_A)
	button(JOY_BUTTON_DPAD_DOWN)
	if dialog.gui_get_focus_owner() != reset:
		return false
	button(JOY_BUTTON_A)
	game._load_preferences()
	if deadzone.value != 20.0 or camera_deadzone.value != 20.0 or trigger_deadzone.value != 20.0 or camera_speed.value != 100.0 or invert.button_pressed or invert_horizontal.button_pressed:
		return false
	if not is_equal_approx(game.gamepad_deadzone, .20) or game.gamepad_camera_speed != 1.0 or game.gamepad_invert_x or game.gamepad_invert_y:
		return false
	deadzone.value = 0.0
	camera_deadzone.value = 2.0
	trigger_deadzone.value = 0.0
	game._load_preferences()
	if not is_zero_approx(InputMap.action_get_deadzone("pad_right")) \
		or not is_equal_approx(InputMap.action_get_deadzone("pad_look_right"), .02) \
		or not is_zero_approx(InputMap.action_get_deadzone("pad_accelerate")):
		printerr("Saved dead zones below five percent must be restored")
		return false
	deadzone.value = 23.0
	camera_deadzone.value = 17.0
	trigger_deadzone.value = 32.0
	game._load_preferences()
	if not is_equal_approx(InputMap.action_get_deadzone("pad_right"), .23) \
		or not is_equal_approx(InputMap.action_get_deadzone("pad_look_right"), .17) \
		or not is_equal_approx(InputMap.action_get_deadzone("pad_accelerate"), .32):
		printerr("The three dead zones must retain values in one-percent steps")
		return false
	deadzone.value = 40.0
	camera_deadzone.value = 15.0
	trigger_deadzone.value = 35.0
	camera_speed.value = 150.0
	invert.button_pressed = true
	invert_horizontal.button_pressed = true
	button(JOY_BUTTON_B)
	if dialog.visible:
		return false
	button(JOY_BUTTON_A)
	await process_frame
	if not dialog.visible or dialog.gui_get_focus_owner() != deadzone:
		printerr("Reopening the gamepad tab must focus the left stick slider")
		return false
	button(JOY_BUTTON_B)
	game.gamepad_deadzone = .20
	game.gamepad_camera_deadzone = .20
	game.gamepad_trigger_deadzone = .20
	game.gamepad_camera_speed = 1.0
	game.gamepad_invert_x = false
	game.gamepad_invert_y = false
	game._load_preferences()
	axis(JOY_AXIS_LEFT_X, .30)
	var ignores_drift := is_zero_approx(Input.get_action_strength("pad_right")) and is_zero_approx(Input.get_action_strength("ui_right"))
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_RIGHT_X, .30)
	var camera_responds := Input.get_action_strength("pad_look_right") > 0.0
	axis(JOY_AXIS_RIGHT_X, 0)
	if not is_equal_approx(game.gamepad_trigger_deadzone, .35):
		return false
	axis(JOY_AXIS_TRIGGER_RIGHT, .30)
	axis(JOY_AXIS_TRIGGER_LEFT, .30)
	var ignores_trigger_drift := is_zero_approx(Input.get_action_strength("pad_accelerate")) \
		and is_zero_approx(Input.get_action_strength("pad_brake"))
	axis(JOY_AXIS_TRIGGER_RIGHT, .60)
	axis(JOY_AXIS_TRIGGER_LEFT, .60)
	var triggers_respond := Input.get_action_strength("pad_accelerate") > 0.0 \
		and Input.get_action_strength("pad_brake") > 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	return ignores_trigger_drift and triggers_respond and ignores_drift and camera_responds \
		and is_equal_approx(game.gamepad_camera_deadzone, .15) \
		and is_equal_approx(game.gamepad_deadzone, .40) \
		and is_equal_approx(game.gamepad_camera_speed, 1.5) \
		and game.gamepad_invert_y and game.gamepad_invert_x

func check_legacy_deadzone(game) -> bool:
	var config := ConfigFile.new()
	if config.load(game.SETTINGS_PATH) != OK:
		return false
	var saved_camera_deadzone = config.get_value("gamepad", "camera_deadzone")
	var saved_trigger_deadzone = config.get_value("gamepad", "trigger_deadzone")
	config.erase_section_key("gamepad", "camera_deadzone")
	config.erase_section_key("gamepad", "trigger_deadzone")
	if config.save(game.SETTINGS_PATH) != OK:
		return false
	game._load_preferences()
	var inherited := is_equal_approx(InputMap.action_get_deadzone("pad_right"), .40) \
		and is_equal_approx(InputMap.action_get_deadzone("pad_look_right"), .40) \
		and is_equal_approx(InputMap.action_get_deadzone("pad_accelerate"), .20) \
		and is_equal_approx(InputMap.action_get_deadzone("pad_brake"), .20)
	config.set_value("gamepad", "camera_deadzone", saved_camera_deadzone)
	config.set_value("gamepad", "trigger_deadzone", saved_trigger_deadzone)
	if config.save(game.SETTINGS_PATH) != OK:
		return false
	game._load_preferences()
	return inherited

func speedometer_matches_step(game, position_before_step: Vector3, moving: bool) -> bool:
	var displacement: Vector3 = game.ambulance.position - position_before_step
	var measured_kmh := Vector2(displacement.x, displacement.z).length() * 60.0 * 3.6
	var displayed_kmh := roundi(measured_kmh)
	var expected_angle := 150.0 + 240.0 * clampf(measured_kmh / float(game.speedometer_range), 0.0, 1.0)
	return (displayed_kmh > 0) == moving and game.speedometer.text == game.tr("%d km/h") % displayed_kmh \
		and game.speedometer_needle.is_visible_in_tree() \
		and is_equal_approx(game.speedometer_needle.rotation_degrees, expected_angle)

func run() -> void:
	OS.unset_environment("SteamDeck")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not await check_settings(game):
		printerr("Gamepad settings navigation, saving or deadzone failed")
		quit(1)
		return
	if not check_legacy_deadzone(game):
		printerr("The right stick did not inherit the legacy shared deadzone")
		quit(1)
		return
	var favorite_tab := game.category_tabs.get_child(-1) as Button
	var favorite_tile := game.vehicle_selector.get_child(0) as Button
	var favorite_star := favorite_tile.get_node("Favorite") as Button
	favorite_star.grab_focus()
	button(JOY_BUTTON_A)
	favorite_tab.grab_focus()
	button(JOY_BUTTON_A)
	if not favorite_tile.visible or not favorite_star.button_pressed:
		printerr("The gamepad could not add or display a favorite")
		quit(1)
		return
	favorite_star.grab_focus()
	button(JOY_BUTTON_A)
	if favorite_tile.visible or root.gui_get_focus_owner() != favorite_tab:
		printerr("Removing the last favorite must return gamepad focus to its category")
		quit(1)
		return
	game.category_tabs.get_child(0).pressed.emit()
	game.start_button.grab_focus()
	var start_focus := root.gui_get_focus_owner()
	button(JOY_BUTTON_DPAD_UP)
	if root.gui_get_focus_owner() == start_focus:
		printerr("The D-pad did not move menu focus")
		quit(1)
		return
	game.start_button.grab_focus()
	button(JOY_BUTTON_A)
	await process_frame
	if game.mode != "playing":
		printerr("The gamepad could not start from the menu")
		quit(1)
		return
	var driving_hint := tr("Left stick Steer · RT Gas · LT Brake or reverse · X Exit")
	if game.driving_hints.text != driving_hint:
		printerr("Driving with a gamepad must show the compact controller instructions")
		quit(1)
		return
	if not game.pause_button.text.ends_with(" · ☰") or not game.seat_button.text.ends_with(" · X") \
			or not game.horn_button.text.ends_with(" · RB"):
		printerr("Driving buttons must show controller labels")
		quit(1)
		return
	for utility_button: Button in [game.phone.open_button, game.map_button, game.radio_button, game.next_song_button]:
		if " · " in utility_button.text:
			printerr("A utility button still displayed a keyboard shortcut: ", utility_button.text)
			quit(1)
			return
	OS.set_environment("SteamDeck", "1")
	var driving_locale := TranslationServer.get_locale()
	for locale in ["en", "sv", "de", "es", "fi", "fr", "nb"]:
		TranslationServer.set_locale(locale)
		game._refresh_ui()
		var logo: TextureRect = game.driving_logo
		var expected_logo := "res://branding/rollabout-%s.png" % locale
		if not logo.is_visible_in_tree() or logo.get_index() != 0 or not logo.texture or logo.texture.resource_path != expected_logo:
			printerr("The driving header must start with the selected language's logo: ", locale)
			quit(1)
			return
		if not game.driving_hints.text.contains("R2 ") or not game.driving_hints.text.contains("L2 ") \
				or not game.horn_button.text.ends_with(" · R1"):
			printerr("Steam Deck must show the labels printed on its controls in ", locale)
			quit(1)
			return
	TranslationServer.set_locale(driving_locale)
	OS.unset_environment("SteamDeck")
	game._refresh_ui()
	var keyboard := InputEventKey.new()
	keyboard.keycode = KEY_F1
	keyboard.pressed = true
	game._input(keyboard)
	await process_frame
	if not game.driving_hints.text.contains(tr("Mouse left Gas · Right Brake · Drag to steer")):
		printerr("Keyboard input must restore the mouse instructions")
		quit(1)
		return
	if not game.pause_button.text.ends_with(" · P"):
		printerr("Keyboard input must restore the pause shortcut")
		quit(1)
		return
	OS.set_environment("SteamDeck", "1")
	game._refresh_ui()
	if not game.pause_button.text.ends_with(" · ☰"):
		printerr("Steam Deck must show the Menu button before controller input")
		quit(1)
		return
	if game.driving_controls.visible or not game.driving_hints.text.contains("R2 ") \
			or not game.horn_button.text.ends_with(" · R1") or not game.seat_button.text.ends_with(" · X"):
		printerr("Steam Deck must show controller driving instructions before controller input")
		quit(1)
		return
	for utility_button: Button in [game.phone.open_button, game.map_button, game.radio_button, game.next_song_button]:
		if " · " in utility_button.text:
			printerr("Steam Deck still displayed a keyboard shortcut: ", utility_button.text)
			quit(1)
			return
	OS.unset_environment("SteamDeck")
	button(JOY_BUTTON_DPAD_UP)
	await process_frame
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_MIDDLE
	mouse.pressed = true
	Input.parse_input_event(mouse)
	mouse = mouse.duplicate()
	mouse.pressed = false
	Input.parse_input_event(mouse)
	Input.flush_buffered_events()
	await process_frame
	if not game.driving_controls.is_visible_in_tree() or not game.driving_hints.text.contains(tr("Mouse left Gas · Right Brake · Drag to steer")):
		printerr("A mouse click must restore the pedals and mouse instructions")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, .8)
	await process_frame
	if game.driving_hints.text != driving_hint or not game.driving_hints.is_visible_in_tree() or game.driving_controls.is_visible_in_tree():
		printerr("Moving the stick after mouse input must show the controller instructions")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	var old_lights: bool = game.lights_on
	var old_sound: bool = game.sound_on
	button(JOY_BUTTON_LEFT_SHOULDER)
	button(JOY_BUTTON_B)
	if game.lights_on == old_lights or game.sound_on == old_sound:
		printerr("Gamepad emergency light or siren control failed")
		quit(1)
		return
	var resting_position := Vector2(game.ambulance.position.x, game.ambulance.position.z)
	axis(JOY_AXIS_TRIGGER_RIGHT, .30)
	for frame in 30:
		game._drive(1.0 / 60)
	if not is_zero_approx(game.speed) or not Vector2(game.ambulance.position.x, game.ambulance.position.z).is_equal_approx(resting_position):
		printerr("Trigger input below the saved dead zone moved the vehicle")
		quit(1)
		return
	OS.set_environment("SteamDeck", "1")
	axis(JOY_AXIS_TRIGGER_RIGHT, .60)
	for frame in 29:
		game._drive(1.0 / 60)
	var position_before_step: Vector3 = game.ambulance.position
	game._process(1.0 / 60)
	OS.unset_environment("SteamDeck")
	if game.speed <= 0.0 or Vector2(game.ambulance.position.x, game.ambulance.position.z).is_equal_approx(resting_position):
		printerr("Trigger input above the saved dead zone did not move the vehicle")
		quit(1)
		return
	if not speedometer_matches_step(game, position_before_step, true):
		printerr("Steam Deck speedometer must show actual movement during trigger acceleration")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	axis(JOY_AXIS_LEFT_X, .55)
	for frame in 45:
		game._drive(1.0 / 60)
	if game.speed <= .5 or not is_equal_approx(float(game.steering), .25):
		printerr("Expected 25% steering from 55% stick input with a 40% dead zone, got ", game.steering)
		quit(1)
		return
	Input.joy_connection_changed.emit(2, false)
	if game.paused:
		printerr("Disconnecting a different controller must not pause the game")
		quit(1)
		return
	Input.joy_connection_changed.emit(1, false)
	if not game.paused:
		printerr("Disconnecting the active controller must pause the game")
		quit(1)
		return
	button(JOY_BUTTON_START)
	if game.paused or game._keyboard_pedals_available():
		printerr("A held trigger must be released after resuming")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	axis(JOY_AXIS_LEFT_X, 0)
	game._keyboard_pedals_available()
	OS.set_environment("SteamDeck", "1")
	axis(JOY_AXIS_TRIGGER_LEFT, 1)
	var braking_readings := {}
	for frame in 119:
		position_before_step = game.ambulance.position
		game._process(1.0 / 60)
		var motion: Vector3 = game.ambulance.position - position_before_step
		var kmh := roundi(Vector2(motion.x, motion.z).length() * 60.0 * 3.6)
		if not speedometer_matches_step(game, position_before_step, kmh > 0):
			printerr("Needle and numeric display disagreed with motion during braking")
			quit(1)
			return
		braking_readings[kmh] = true
	if braking_readings.size() < 3 or not braking_readings.has(0):
		printerr("The speedometer probe did not capture deceleration through to rest")
		quit(1)
		return
	position_before_step = game.ambulance.position
	game._process(1.0 / 60)
	if absf(game.speed) > .05 or not speedometer_matches_step(game, position_before_step, false):
		printerr("Gamepad braking must stop the ambulance and return the speedometer to zero")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	game._drive(1.0 / 60)
	axis(JOY_AXIS_TRIGGER_LEFT, .30)
	for frame in 30:
		game._drive(1.0 / 60)
	if not is_zero_approx(game.speed):
		printerr("Brake trigger input below the saved dead zone started reversing")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_LEFT, .60)
	for frame in 59:
		game._drive(1.0 / 60)
	position_before_step = game.ambulance.position
	game._process(1.0 / 60)
	OS.unset_environment("SteamDeck")
	if game.speed >= -.3 or not speedometer_matches_step(game, position_before_step, true):
		printerr("Gamepad reverse must show the actual reversing speed")
		quit(1)
		return
	var road_pose: Transform3D = game.ambulance.transform
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	for direction: float in [1.0, -1.0]:
		var trigger := JOY_AXIS_TRIGGER_RIGHT if direction > 0 else JOY_AXIS_TRIGGER_LEFT
		var full_speed: float = game._road_top_speed()
		if direction < 0:
			full_speed = minf(full_speed, 1.8 if game.gentle_driving else 4.0)
		game.ambulance.position = Vector3(-485, 0, -45.8)
		game.ambulance.rotation.y = -PI * .5
		game.speed = 0.0
		game.brake_held = false
		axis(trigger, lerpf(game.gamepad_trigger_deadzone, 1.0, 1.0 / full_speed))
		for frame in 90:
			position_before_step = game.ambulance.position
			game._process(1.0 / 60)
			if frame >= 60 and (absf(game.speed - direction) > .03 or not speedometer_matches_step(game, position_before_step, true)):
				printerr("Partial trigger did not hold a steady 1 m/s in direction ", direction)
				quit(1)
				return
		axis(trigger, 0)
	game.ambulance.transform = road_pose
	axis(JOY_AXIS_TRIGGER_LEFT, .60)
	game.speed = 1.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	for frame in 60:
		game._drive(1.0 / 60.0)
	if not is_zero_approx(game.speed):
		printerr("The brake must stop the car while both triggers are held")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	game.mouse_brake = true
	var mouse_release := InputEventMouseButton.new()
	mouse_release.button_index = MOUSE_BUTTON_RIGHT
	game._input(mouse_release)
	game._drive(.1)
	if not is_zero_approx(game.speed):
		printerr("Releasing the mouse brake must not start reverse while the trigger is held")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	axis(JOY_AXIS_TRIGGER_LEFT, .60)
	game._drive(.1)
	if game.speed >= 0.0:
		printerr("A quick brake release and new press must start reversing")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_LEFT, 0)
	button(JOY_BUTTON_START)
	if not game.paused:
		printerr("Gamepad pause failed")
		quit(1)
		return
	if game.quit_button.text != "Quit game":
		printerr("The controller pause menu must omit the keyboard shortcut from Quit")
		quit(1)
		return
	var pause_settings := game.find_child("SettingsButton", true, false) as Button
	var pause_dialog := game.find_child("GameSettings", true, false) as AcceptDialog
	button(JOY_BUTTON_DPAD_LEFT)
	if root.gui_get_focus_owner() != pause_settings:
		printerr("Settings must be reachable from Resume using the D-pad")
		quit(1)
		return
	button(JOY_BUTTON_A)
	await process_frame
	if not pause_dialog.visible or not game.paused:
		printerr("Opening Settings must keep the game paused")
		quit(1)
		return
	var pause_tabs := pause_dialog.get_child(0) as TabContainer
	var saw_graphics := false
	var saw_sound := false
	for tab in pause_tabs.get_tab_count():
		saw_graphics = saw_graphics or game.renderer_choices.is_visible_in_tree()
		saw_sound = saw_sound or (game.game_volume_slider.is_visible_in_tree() and game.traffic_volume_slider.is_visible_in_tree())
		button(JOY_BUTTON_RIGHT_SHOULDER)
		await process_frame
	if not saw_graphics or not saw_sound:
		printerr("Controller navigation from the pause menu did not reach graphics and audio settings")
		quit(1)
		return
	button(JOY_BUTTON_B)
	await process_frame
	if pause_dialog.visible or not game.paused or root.gui_get_focus_owner() != pause_settings:
		printerr("Closing Settings must return focus to the pause menu")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, .8)
	button(JOY_BUTTON_START)
	if game.paused:
		printerr("Gamepad resume failed")
		quit(1)
		return
	game._drive(.1)
	if not is_zero_approx(game.steering):
		printerr("A held left stick must not steer the car when resuming")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_LEFT_X, .8)
	game._drive(.1)
	axis(JOY_AXIS_LEFT_X, 0)
	if game.steering <= .1:
		printerr("Centering the left stick must restore steering after resuming")
		quit(1)
		return
	game.speed = 0.0
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	button(JOY_BUTTON_START)
	button(JOY_BUTTON_START)
	game._drive(.1)
	if not is_zero_approx(game.speed):
		printerr("A held accelerator must not start the car after pause")
		quit(1)
		return
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	game._drive(.1)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	if game.speed <= 0.0:
		printerr("Releasing and pressing the accelerator between frames must restore gas")
		quit(1)
		return
	game.speed = 0.0
	var paused_angle: float = game.orbit_angle
	axis(JOY_AXIS_RIGHT_X, .8)
	button(JOY_BUTTON_START)
	game._process(1.0 / 60)
	button(JOY_BUTTON_START)
	game._process(1.0 / 60)
	if not is_equal_approx(game.orbit_angle, paused_angle):
		printerr("A held right stick must not rotate the camera across pause")
		quit(1)
		return
	# Centre and move the stick again before another frame samples it.
	axis(JOY_AXIS_RIGHT_X, 0)
	var old_orbit: float = game.orbit_angle
	axis(JOY_AXIS_RIGHT_X, .8)
	game._process(1.0 / 60)
	axis(JOY_AXIS_RIGHT_X, 0)
	if game.orbit_angle <= old_orbit:
		printerr("Gamepad horizontal camera inversion failed")
		quit(1)
		return
	# Compare the applied rate with the saved 150% setting at the same stick input.
	var fast_turn: float = game.orbit_angle - old_orbit
	var camera_speed := game.find_child("GamepadCameraSpeed", true, false) as HSlider
	camera_speed.value = 100.0
	game.orbit_angle = old_orbit
	axis(JOY_AXIS_RIGHT_X, .8)
	game._process(1.0 / 60)
	axis(JOY_AXIS_RIGHT_X, 0)
	var normal_turn: float = game.orbit_angle - old_orbit
	camera_speed.value = 150.0
	if normal_turn <= 0.0 or not is_equal_approx(fast_turn / normal_turn, 1.5):
		printerr("Gamepad camera speed must scale the actual orbit rate")
		quit(1)
		return
	var old_height: float = game.orbit_height
	axis(JOY_AXIS_RIGHT_Y, .8)
	game._process(1.0 / 60)
	axis(JOY_AXIS_RIGHT_Y, 0)
	if game.orbit_height >= old_height:
		printerr("Gamepad vertical camera inversion failed")
		quit(1)
		return
	button(JOY_BUTTON_BACK)
	if not game.phone.handset.is_visible_in_tree() or not game.phone.handset.is_ancestor_of(root.gui_get_focus_owner()):
		printerr("Gamepad phone control failed")
		quit(1)
		return
	button(JOY_BUTTON_LEFT_SHOULDER)
	button(JOY_BUTTON_B)
	if game.lights_on == old_lights or game.sound_on == old_sound:
		printerr("Gamepad emergency controls must stay inactive while the phone is open")
		quit(1)
		return
	var phone_angle: float = game.orbit_angle
	axis(JOY_AXIS_RIGHT_X, .8)
	game._process(1.0 / 60)
	button(JOY_BUTTON_BACK)
	if root.gui_get_focus_owner() != null:
		printerr("Closing the phone left menu focus behind")
		quit(1)
		return
	game._process(1.0 / 60)
	if not is_equal_approx(game.orbit_angle, phone_angle):
		printerr("A held right stick must not rotate the camera when closing the phone")
		quit(1)
		return
	axis(JOY_AXIS_RIGHT_X, 0)
	axis(JOY_AXIS_RIGHT_X, .8)
	game._process(1.0 / 60)
	axis(JOY_AXIS_RIGHT_X, 0)
	if is_equal_approx(game.orbit_angle, phone_angle):
		printerr("Centering the right stick must restore the camera after closing the phone")
		quit(1)
		return
	button(JOY_BUTTON_BACK)
	Input.joy_connection_changed.emit(1, false)
	if not game.paused or game.phone.handset.is_visible_in_tree() or root.gui_get_focus_owner() != game.start_button:
		printerr("Losing the active controller with the phone open must show the pause menu")
		quit(1)
		return
	button(JOY_BUTTON_START)
	if game.paused:
		printerr("The game must resume after dismissing the disconnect pause")
		quit(1)
		return
	for trigger in [JOY_AXIS_TRIGGER_RIGHT, JOY_AXIS_TRIGGER_LEFT]:
		game.speed = 4.0
		axis(JOY_AXIS_LEFT_X, .8)
		axis(trigger, 1.0)
		var initial_heading: float = game.ambulance.rotation.y
		game._process(.05)
		var controls: Control = game.driving_controls
		if is_equal_approx(game.ambulance.rotation.y, initial_heading) or controls.gas != (trigger == JOY_AXIS_TRIGGER_RIGHT) or controls.brake != (trigger == JOY_AXIS_TRIGGER_LEFT):
			printerr("The disconnect probe needs a moving turn and an active pedal")
			quit(1)
			return
		var parked_pose: Transform3D = game.ambulance.transform
		Input.joy_connection_changed.emit(1, false)
		game._process(.05)
		if not game.paused or game.active_gamepad != -1 or not game.ambulance.transform.is_equal_approx(parked_pose):
			printerr("Disconnecting while turning must pause and freeze the vehicle")
			quit(1)
			return
		axis(JOY_AXIS_LEFT_X, 0)
		axis(trigger, 0)
		button(JOY_BUTTON_START)
		game._process(.05)
		if game.paused or not is_zero_approx(game.steering) or controls.gas or controls.brake:
			printerr("Resuming after a disconnect must clear steering and both pedals")
			quit(1)
			return
	axis(JOY_AXIS_TRIGGER_RIGHT, .8)
	axis(JOY_AXIS_LEFT_X, -.8)
	axis(JOY_AXIS_LEFT_X, .8, 2)
	if game.active_gamepad != 2 or game._gamepad_steering() <= 0 or game._gamepad_trigger(JOY_AXIS_TRIGGER_RIGHT) != 0.0:
		printerr("Only the most recently used controller should supply steering and pedals")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0, 2)
	if not is_zero_approx(game._gamepad_steering()):
		printerr("Centering the active controller must not expose the other held steering input")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, -.9)
	if game.active_gamepad != 1 or game._gamepad_steering() >= 0:
		printerr("A fresh deflection should return control to the first controller")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	game.speed = 0
	button(JOY_BUTTON_X)
	if not game.walker.visible:
		printerr("Gamepad exit failed")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, .8)
	button(JOY_BUTTON_X)
	game._drive(.1)
	if game.walker.visible or not is_zero_approx(game.steering):
		printerr("Entering a road vehicle with the left stick held must keep the steering centered")
		quit(1)
		return
	button(JOY_BUTTON_X)
	var exit_heading: float = game.walker.rotation.y
	game._walk(.1)
	if not game.walker.visible or not is_equal_approx(game.walker.rotation.y, exit_heading):
		printerr("Leaving a road vehicle with the left stick held must preserve the walking heading")
		quit(1)
		return
	button(JOY_BUTTON_X)
	game._drive(.1)
	if game.walker.visible or not is_zero_approx(game.steering):
		printerr("The same held stick must stay blocked when returning to the vehicle")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_LEFT_X, .8)
	game._drive(.1)
	if game.steering < .1:
		printerr("Steering must respond to a new deflection after centering")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	button(JOY_BUTTON_X)
	var before: Vector3 = game.walker.position
	button(JOY_BUTTON_START)
	axis(JOY_AXIS_LEFT_Y, -1)
	button(JOY_BUTTON_START)
	game._walk(.1)
	if game.paused or not before.is_equal_approx(game.walker.position):
		printerr("A held left stick must not start walking when resuming")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_Y, 0)
	axis(JOY_AXIS_LEFT_Y, -1)
	for frame in 45:
		game._walk(1.0 / 60)
	axis(JOY_AXIS_LEFT_Y, 0)
	if before.distance_to(game.walker.position) < .3:
		printerr("Gamepad walk failed")
		quit(1)
		return
	game.walker.position = Vector3(71, game._foot_height(71, 0), 0)
	game.walker.rotation.y = PI
	axis(JOY_AXIS_LEFT_Y, -1)
	button(JOY_BUTTON_LEFT_STICK)
	if not game.scooter.visible:
		printerr("The gamepad could not unfold the scooter")
		quit(1)
		return
	var mount_pose: Transform3D = game.walker.transform
	game._walk(.2)
	if not game.walker.transform.is_equal_approx(mount_pose):
		printerr("A held stick must not start the scooter while mounting")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_Y, 0)
	axis(JOY_AXIS_LEFT_Y, -.70)
	game._walk(.1)
	var partial_scooter_speed: float = game.scooter.speed
	game.walker.transform = mount_pose
	game.scooter.speed = 0.0
	axis(JOY_AXIS_LEFT_Y, -1)
	game._walk(.1)
	if partial_scooter_speed <= 0.0 or not is_equal_approx(partial_scooter_speed, game.scooter.speed * .5):
		printerr("Scooter acceleration must follow the analog stick above the dead zone")
		quit(1)
		return
	var speeds_after_braking: Array[float] = []
	for stick_position in [0.0, .70, 1.0]:
		game.walker.transform = mount_pose
		game.scooter.speed = 2.0
		axis(JOY_AXIS_LEFT_Y, stick_position)
		game._walk(.1)
		speeds_after_braking.append(game.scooter.speed)
	var coast_speed := speeds_after_braking[0]
	var half_brake_speed := speeds_after_braking[1]
	var full_brake_speed := speeds_after_braking[2]
	if not (0.0 < full_brake_speed and full_brake_speed < half_brake_speed and half_brake_speed < coast_speed) \
		or not is_equal_approx(half_brake_speed, (coast_speed + full_brake_speed) * .5):
		printerr("Scooter braking must scale with the stick between coasting and full braking")
		quit(1)
		return
	button(JOY_BUTTON_LEFT_STICK)
	if game.scooter.visible:
		printerr("The gamepad could not put away the scooter")
		quit(1)
		return
	var dismount_pose: Transform3D = game.walker.transform
	game._walk(.2)
	axis(JOY_AXIS_LEFT_Y, 0)
	if not game.walker.transform.is_equal_approx(dismount_pose):
		printerr("A held stick must not start walking while dismounting the scooter")
		quit(1)
		return
	game.free_drive = true
	game._refresh_ui()
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	var map := game.find_child("TownMap", true, false) as Window
	if not map or not map.visible or not game.paused or not map.gui_get_focus_owner():
		printerr("The gamepad could not open and focus the town map")
		quit(1)
		return
	var map_camera_height: float = game.walk_camera_height
	var map_walker_pose: Transform3D = game.walker.transform
	axis(JOY_AXIS_LEFT_Y, -1)
	axis(JOY_AXIS_RIGHT_Y, .8)
	game._process(1.0 / 60)
	button(JOY_BUTTON_B)
	await process_frame
	if map.visible or game.paused:
		printerr("The gamepad could not close the town map")
		quit(1)
		return
	game._process(1.0 / 60)
	if not is_equal_approx(game.walk_camera_height, map_camera_height):
		printerr("Closing the town map with the right stick held must not move the walking camera")
		quit(1)
		return
	game._walk(.1)
	if not game.walker.transform.is_equal_approx(map_walker_pose):
		printerr("Closing the town map with the left stick held must not move the player")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_Y, 0)
	axis(JOY_AXIS_RIGHT_Y, 0)
	axis(JOY_AXIS_RIGHT_Y, .8)
	game._process(1.0 / 60)
	axis(JOY_AXIS_RIGHT_Y, 0)
	if is_equal_approx(game.walk_camera_height, map_camera_height):
		printerr("Centering the right stick must restore the walking camera after closing the map")
		quit(1)
		return
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	var address_picker := map.find_child("MapAddressPicker", true, false)
	address_picker.chosen.emit(game.address_signs.entries[0])
	await process_frame
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	var street := address_picker.get_node("AddressStreet") as OptionButton
	if not map.visible or map.gui_get_focus_owner() != street:
		printerr("Reopening the map with an active address must focus its street selector")
		quit(1)
		return
	button(JOY_BUTTON_B)
	await process_frame
	if map.visible or not game.map_goal.is_finite():
		printerr("Closing the map with B must preserve the address route")
		quit(1)
		return
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	var cancel := map.find_child("CancelRoute", true, false) as Button
	cancel.grab_focus()
	button(JOY_BUTTON_A)
	await process_frame
	if map.visible or game.map_goal.is_finite():
		printerr("Activating the focused cancel button must clear the address route")
		quit(1)
		return
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	var first_pin: Control = map.gui_get_focus_owner()
	if not map.visible or not first_pin is Button:
		printerr("The map did not focus the first destination after cancellation")
		quit(1)
		return
	button(JOY_BUTTON_A)
	await process_frame
	if map.visible or not game.map_goal.is_finite():
		printerr("A must select the focused map destination")
		quit(1)
		return
	button(JOY_BUTTON_RIGHT_STICK)
	await process_frame
	if not cancel.is_visible_in_tree() or map.gui_get_focus_owner() != first_pin:
		printerr("An active map pin needs its own focus and a visible cancel action")
		quit(1)
		return
	cancel.grab_focus()
	button(JOY_BUTTON_A)
	await process_frame
	if map.visible or game.map_goal.is_finite():
		printerr("A did not cancel the selected map pin")
		quit(1)
		return
	button(JOY_BUTTON_BACK)
	var phone_pose: Transform3D = game.walker.transform
	set_button(JOY_BUTTON_DPAD_RIGHT, true)
	axis(JOY_AXIS_LEFT_Y, -1)
	game._walk(.1)
	set_button(JOY_BUTTON_DPAD_RIGHT, false)
	button(JOY_BUTTON_BACK)
	game._walk(.1)
	if not game.walker.transform.is_equal_approx(phone_pose):
		printerr("The phone must block gamepad walking until the player centers the stick after closing it")
		quit(1)
		return
	# The engine can clear an action without dispatching a motion event.
	axis(JOY_AXIS_LEFT_Y, 0)
	game._walk(.1)
	axis(JOY_AXIS_LEFT_X, .8)
	game._walk(.1)
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_LEFT_Y, 0)
	if game.walker.transform.basis.is_equal_approx(phone_pose.basis):
		printerr("Walking must recover after the left stick is centered")
		quit(1)
		return
	game.walker.position = Vector3(game.shops.storefront_x(3), 0, 44)
	game.shops.update_customer(true, game.walker.position, true)
	await process_frame
	var first_product := root.gui_get_focus_owner()
	button(JOY_BUTTON_DPAD_DOWN)
	if root.gui_get_focus_owner() == first_product:
		printerr("The D-pad did not move focus in the shop")
		quit(1)
		return
	var shop_heading: float = game.walker.rotation.y
	set_button(JOY_BUTTON_DPAD_RIGHT, true)
	game._walk(.1)
	set_button(JOY_BUTTON_DPAD_RIGHT, false)
	if not game.shops.shop_card.visible or not is_equal_approx(shop_heading, game.walker.rotation.y):
		printerr("D-pad shop navigation must not turn the player")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, .8)
	game._walk(.1)
	axis(JOY_AXIS_LEFT_X, 0)
	if is_equal_approx(shop_heading, game.walker.rotation.y):
		printerr("The left stick must still turn the player in the shop")
		quit(1)
		return
	Input.joy_connection_changed.emit(1, false)
	game._process(1.0 / 60)
	if not game.paused or game.shops.shop_card.visible or root.gui_get_focus_owner() != game.start_button:
		printerr("Losing the active controller inside a shop must focus the pause menu")
		quit(1)
		return
	button(JOY_BUTTON_START)
	game._process(1.0 / 60)
	await process_frame
	if game.paused or not game.shops.shop_card.visible or not game.shops.shop_card.is_ancestor_of(root.gui_get_focus_owner()):
		printerr("Resuming inside a shop must restore the product menu and its focus")
		quit(1)
		return
	game.shops.update_customer(false, game.walker.position, true)
	if not check_excavator(game):
		printerr("Gamepad excavator arm, isolation or track control failed")
		quit(1)
		return
	if not check_watercraft_and_tram(game):
		printerr("Gamepad launch or tram controls failed")
		quit(1)
		return
	game.mode = "menu"
	game.vehicle_selector.get_child(0).pressed.emit()
	game.start_button.pressed.emit()
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	button(JOY_BUTTON_BACK)
	await process_frame
	if not game.phone.recovery_button.is_visible_in_tree() or game.phone.recovery_hint.is_visible_in_tree():
		printerr("The gamepad phone must offer recovery without a keyboard hint")
		quit(1)
		return
	for i in 8:
		if root.gui_get_focus_owner() == game.phone.recovery_button:
			break
		button(JOY_BUTTON_DPAD_UP)
	if root.gui_get_focus_owner() != game.phone.recovery_button:
		printerr("The phone recovery button must be reachable by D-pad")
		quit(1)
		return
	button(JOY_BUTTON_A)
	if game.phone.handset.is_visible_in_tree():
		printerr("Recovery must close the phone")
		quit(1)
		return
	var recovered_pose: Transform3D = game.ambulance.transform
	game._drive(.1)
	if game.message != "Back in a safe place." or not game.ambulance.transform.is_equal_approx(recovered_pose) \
		or not is_zero_approx(game.steering) or not is_zero_approx(game.speed):
		printerr("Held steering and gas must not move a recovered car")
		quit(1)
		return
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	game._drive(.1)
	axis(JOY_AXIS_LEFT_X, .8)
	axis(JOY_AXIS_TRIGGER_RIGHT, 1)
	game._drive(.1)
	axis(JOY_AXIS_LEFT_X, 0)
	axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	if game.steering <= .1 or game.speed <= 0.0:
		printerr("Steering and gas must work again once released after recovery")
		quit(1)
		return
	OS.set_environment("SteamDeck", "1")
	var bulldozer_passed := check_bulldozer(game)
	OS.unset_environment("SteamDeck")
	if not bulldozer_passed:
		printerr("Expected the bulldozer to pivot, drive, brake, and reverse with the gamepad")
		quit(1)
		return
	print("Gamepad settings, menu, steering, pedals, pause, camera, phone, map, emergency controls, seat, walking, boat, tram and bulldozer passed.")
	game.game_volume_slider.value = 0.0
	game.traffic_volume_slider.value = 35.0
	# Let the audio server release active engine and traffic playbacks before teardown.
	game.set_process(false)
	game.set_physics_process(false)
	for player in game.find_children("*", "AudioStreamPlayer", true, false) + game.find_children("*", "AudioStreamPlayer3D", true, false):
		player.stop()
	await create_timer(.10).timeout
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var restored_siren: AudioStreamPlayer3D = game.emergency_traffic.front().siren
	if game.game_volume_slider.value != 0.0 or not AudioServer.is_bus_mute(0) or game.traffic_volume_slider.value != 35.0 or not is_equal_approx(restored_siren.volume_db, -6.0 + linear_to_db(.35)):
		printerr("Master mute and the independent traffic siren setting did not survive reload")
		quit(1)
		return
	print("Master mute and the traffic siren level were restored independently.")
	game._finish_quit(false)
