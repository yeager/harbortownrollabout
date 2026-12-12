extends SceneTree

func _initialize() -> void:
	check.call_deferred()

func touch(pad: TouchScreenButton, finger: int, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = pad.get_global_transform_with_canvas().origin
	event.pressed = pressed
	event.canceled = canceled
	root.push_input(event, true)
	Input.flush_buffered_events()

func check() -> void:
	if "--tablet-controls" not in OS.get_cmdline_user_args():
		printerr("Run this test with -- --tablet-controls")
		quit(1)
		return
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._on_vehicle_selected(game.REFUSE)
	game._start_game()
	game.set_process(false)
	game.set_physics_process(false)
	game._refresh_status()
	var options := OS.get_cmdline_user_args()
	var layout_only := "--tablet-layout-only" in options
	var check_layout_size := layout_only or "--tablet-4-3" in options or "--tablet-16-10" in options
	var expected_layout_size := Vector2i(1200, 900) if "--tablet-4-3" in options else Vector2i(1280, 800)
	if check_layout_size:
		root.mode = Window.MODE_WINDOWED
		root.borderless = true
		root.size = expected_layout_size
	await process_frame
	if check_layout_size and root.size != expected_layout_size:
		printerr("Expected tablet layout at ", expected_layout_size, ", got ", root.size)
		quit(1)
		return
	var settings: Window = game.get_node("GameSettings")
	if game.renderer_choices.visible or not settings.find_child("LongViewDistance", true, false).visible or not settings.find_child("StreetlampShadows", true, false).visible:
		printerr("Tablet graphics settings must keep the controls that apply in-game")
		quit(1)
		return
	for button: Button in [game.pause_button, game.seat_button, game.horn_button, game.camera_button, game.phone.open_button, game.map_button, game.radio_button, game.next_song_button]:
		if " · " in button.text:
			printerr("Unexpected keyboard hint in ", button.text)
			quit(1)
			return
	game.pause_button.pressed.emit()
	var settings_button: Button = game.find_child("SettingsButton", true, false)
	if not game.paused or not settings_button.is_visible_in_tree():
		printerr("The touch pause menu must offer Settings")
		quit(1)
		return
	var quit_button := game.find_child("QuitGameButton", true, false) as Button
	if not quit_button or not quit_button.is_visible_in_tree() or quit_button.text != "Quit game":
		printerr("The tablet pause menu must omit the keyboard shortcut from Quit")
		quit(1)
		return
	settings_button.pressed.emit()
	if not settings.visible:
		printerr("The Settings button did not open the tablet settings")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if settings.visible or not game.paused:
		printerr("Closing tablet settings must return to the pause menu")
		quit(1)
		return
	game.start_button.pressed.emit()
	if game.paused:
		printerr("The Resume button did not return to gameplay")
		quit(1)
		return
	for dialog: Window in [settings, game.get_node("TownMap")]:
		dialog.popup_centered()
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		if dialog.visible or game.paused:
			printerr("Android Back did not close ", dialog.name)
			quit(1)
			return
	game.phone.toggle_with_focus()
	var receipt_list: PopupMenu = game.phone.receipt_menu.get_popup()
	game.phone.delivery_receipts.append(game.phone.CLINIC_RECEIPT)
	game.phone.receipt_menu.about_to_popup.emit()
	receipt_list.popup()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if receipt_list.visible or not game.phone.handset.is_visible_in_tree() or game.paused:
		printerr("Android Back must close the receipt list before closing the phone")
		quit(1)
		return
	receipt_list.id_pressed.emit(0)
	if not game.phone.receipt_dialog.visible:
		printerr("The phone did not open the delivery receipt")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if game.phone.receipt_dialog.visible or not game.phone.handset.is_visible_in_tree() or game.paused:
		printerr("Android Back must close the delivery receipt before closing the phone")
		quit(1)
		return
	game.phone.delivery_receipts.clear()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if game.phone.handset.is_visible_in_tree() or game.paused:
		printerr("Android Back did not close the phone before pausing")
		quit(1)
		return
	for expected_pause: bool in [true, false]:
		game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
		if game.paused != expected_pause:
			printerr("Android Back did not toggle pause")
			quit(1)
			return
	var controls: Control = game.tablet_controls
	if not check_gauge_layout(game, controls.steering.get_children() + controls.pedals.get_children()):
		quit(1)
		return
	if layout_only:
		if not await check_address_map_layout(game):
			quit(1)
			return
		var inset_area := controls.get_rect().grow_individual(-48, 0, -32, -34)
		controls._position_pads_in(inset_area)
		game._refresh_status()
		if not check_gauge_layout(game, controls.steering.get_children() + controls.pedals.get_children()):
			quit(1)
			return
		for group: Node2D in [controls.steering, controls.pedals]:
			for pad: TouchScreenButton in group.get_children():
				if not pad.is_visible_in_tree():
					continue
				touch(pad, 9, true)
				var activated := Input.is_action_pressed(pad.name)
				touch(pad, 9, false)
				if not activated or Input.is_action_pressed(pad.name):
					printerr("An inset driving pad did not respond at its new position: ", pad.name)
					quit(1)
					return
		var original_pose: Transform3D = game.ambulance.global_transform
		game.ambulance.global_position = Vector3(-190, 0, 2.35)
		game.ambulance.rotation.y = -PI * .5
		game.speed = 0.0
		game._update_road_speed_needles(0.0)
		var accelerator: TouchScreenButton = controls.pedals.get_node("pad_accelerate")
		touch(accelerator, 9, true)
		var needle_frame := 0
		var digital_frame := 0
		for frame in range(1, 16):
			game._process(1.0 / 60.0)
			if needle_frame == 0 and game.speedometer_needle.rotation_degrees > 150.001:
				needle_frame = frame
			if game.speedometer_kmh > 0:
				digital_frame = frame
				break
		touch(accelerator, 9, false)
		game.speed = 0.0
		game.ambulance.global_transform = original_pose
		game._update_road_speed_needles(0.0)
		if needle_frame != 1 or digital_frame == 0:
			printerr("Tablet speed response exceeded the test bounds: ", needle_frame, " / ", digital_frame)
			quit(1)
			return
		print("Tablet speed response at ", root.size, ": needle frame ", needle_frame, ", numeric frame ", digital_frame)
		game.seat_button.pressed.emit()
		game.walker.position = Vector3(71, game._foot_height(71, 0), 0)
		game.walker.rotation.y = PI
		game.tablet_scooter_button.pressed.emit()
		game._refresh_status()
		var scooter_pads: Array[Node] = controls.walking.get_children() + controls.steering.get_children()
		if not game.scooter.visible or not controls.walking.is_visible_in_tree() or not check_gauge_layout(game, scooter_pads):
			printerr("The scooter speedometer and walking pads must fit together")
			quit(1)
			return
		var scooter_action: Button = game.tablet_scooter_button
		var gauge: Control = game.speedometer_face
		if not scooter_action.is_visible_in_tree() or not inset_area.encloses(scooter_action.get_global_rect()) or gauge.get_global_rect().intersects(scooter_action.get_global_rect()):
			printerr("The scooter action and speedometer must fit inside the safe area without overlapping")
			quit(1)
			return
		print("Truck and scooter speedometers fit beside the touch controls at ", root.size)
		game.mode = "menu"
		game.start_in_excavator = true
		game._start_game()
		game._refresh_status()
		if not await check_excavator_layout(game, inset_area):
			quit(1)
			return
		print("Excavator controls fit the inset tablet area in all seven languages at ", root.size)
		game._finish_quit(false)
		return
	var gas: TouchScreenButton = controls.pedals.get_node("pad_accelerate")
	var touch_brake: TouchScreenButton = controls.pedals.get_node("pad_brake")
	for pad in [gas, touch_brake]:
		touch(pad, 0, true)
		touch(pad, 2, true)
		touch(pad, 0, false)
		if not Input.is_action_pressed(pad.name):
			printerr("The pedal released while the second finger was still down: ", pad.name)
			quit(1)
			return
		touch(pad, 2, false, true)
		if Input.is_action_pressed(pad.name):
			printerr("The pedal stayed pressed after the final touch was canceled: ", pad.name)
			quit(1)
			return
	var left: TouchScreenButton = controls.steering.get_node("pad_left")
	touch(gas, 0, true)
	touch(left, 1, true)
	if not Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left"):
		printerr("Simultaneous steering and acceleration did not register")
		quit(1)
		return
	# Moving across another control must keep the actions assigned at touch-down.
	var drag := InputEventScreenDrag.new()
	drag.index = 0
	drag.position = left.get_global_transform_with_canvas().origin
	root.push_input(drag, true)
	drag = InputEventScreenDrag.new()
	drag.index = 1
	drag.position = touch_brake.get_global_transform_with_canvas().origin
	root.push_input(drag, true)
	if not Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left") or Input.is_action_pressed("pad_brake"):
		printerr("Dragging across control boundaries changed the captured actions")
		quit(1)
		return
	var outside := InputEventScreenTouch.new()
	outside.index = 0
	outside.position = root.get_visible_rect().end + Vector2(15, 15)
	outside.pressed = false
	root.push_input(outside, true)
	Input.flush_buffered_events()
	if Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left"):
		printerr("A release outside the game must clear only the released finger's action")
		quit(1)
		return
	touch(gas, 0, true)
	var center := root.get_visible_rect().get_center()
	var camera_press := InputEventScreenTouch.new()
	camera_press.index = 4
	camera_press.position = center
	camera_press.pressed = true
	root.push_input(camera_press, true)
	var orbit_before: float = game.orbit_angle
	var look := InputEventScreenDrag.new()
	look.index = 4
	look.position = center + Vector2(50, 15)
	look.relative = Vector2(50, 15)
	root.push_input(look, true)
	if is_equal_approx(game.orbit_angle, orbit_before) or not Input.is_action_pressed("pad_accelerate"):
		printerr("Camera swipe did not work while holding the accelerator")
		quit(1)
		return
	var camera_cancel := InputEventScreenTouch.new()
	camera_cancel.index = camera_press.index
	camera_cancel.position = look.position
	camera_cancel.canceled = true
	root.push_input(camera_cancel, true)
	var orbit_after_cancel: float = game.orbit_angle
	root.push_input(look, true)
	touch(gas, 0, false, true)
	if game.tablet_camera_finger != -1 or not is_equal_approx(game.orbit_angle, orbit_after_cancel) or Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left"):
		printerr("Canceled touches must release the camera and accelerator without releasing a different finger")
		quit(1)
		return
	touch(gas, 0, true)
	root.push_input(camera_press, true)
	var old_area: Rect2 = controls.safe_area
	var old_pedal_position: Vector2 = gas.global_position
	var scooter_position: Vector2 = game.tablet_scooter_button.position
	var excavator_position: Vector2 = game.tablet_excavator_button.position
	controls._position_pads_in(old_area.grow_individual(0, 0, -12, -8))
	if gas.global_position.is_equal_approx(old_pedal_position) or Input.is_action_pressed("pad_accelerate") or Input.is_action_pressed("pad_left") or game.tablet_camera_finger != -1:
		printerr("Changing the safe area must move the controls and cancel old touches")
		quit(1)
		return
	if not game.tablet_scooter_button.position.is_equal_approx(scooter_position - Vector2(12, 8)) or not game.tablet_excavator_button.position.is_equal_approx(excavator_position - Vector2(12, 8)):
		printerr("The scooter and excavator buttons did not follow the safe area")
		quit(1)
		return
	controls._position_pads_in(old_area)
	touch(left, 1, true)
	touch(gas, 0, true)
	var pause_touch := InputEventScreenTouch.new()
	pause_touch.index = 2
	pause_touch.position = game.pause_button.get_global_rect().get_center()
	pause_touch.pressed = true
	root.push_input(pause_touch, true)
	pause_touch.pressed = false
	root.push_input(pause_touch, true)
	if not game.paused or Input.is_action_pressed("pad_accelerate") or Input.is_action_pressed("pad_left"):
		printerr("The third finger did not pause and release both driving actions")
		quit(1)
		return
	touch(gas, 0, false)
	touch(left, 1, false)
	game._toggle_pause()
	game.speed = 0.0
	game._drive(1.0 / 60.0)
	if not is_zero_approx(game.speed):
		printerr("An old touch must not accelerate immediately after resuming")
		quit(1)
		return
	touch(gas, 0, true)
	touch(gas, 0, false)
	touch(gas, 0, true)
	game._drive(1.0 / 60.0)
	if game.speed <= 0.0:
		printerr("A quick new accelerator tap must work after resuming")
		quit(1)
		return
	touch(left, 1, true)
	root.push_input(camera_press, true)
	if not Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left") or game.tablet_camera_finger != camera_press.index:
		printerr("The map check needs three active touches")
		quit(1)
		return
	game.map_button.pressed.emit()
	var driving_map := game.get_node("TownMap") as Window
	if not driving_map.visible or not game.paused or Input.is_action_pressed("pad_accelerate") or Input.is_action_pressed("pad_left") or game.tablet_camera_finger != -1:
		printerr("Opening the town map must release held pedals, steering and camera input")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if driving_map.visible or game.paused or not gas.is_visible_in_tree() or Input.is_action_pressed("pad_accelerate") or Input.is_action_pressed("pad_left"):
		printerr("Closing the town map must restore the controls without reactivating held touches")
		quit(1)
		return
	touch(left, 1, false)
	touch(gas, 0, false)
	var road_brake: TouchScreenButton = controls.pedals.get_node("pad_brake")
	var road_pose: Transform3D = game.ambulance.transform
	game.speed = 1.5
	touch(gas, 0, true)
	touch(road_brake, 7, true)
	for frame in 80:
		game._drive(1.0 / 60.0)
	if not is_zero_approx(game.speed):
		printerr("Holding the tablet brake must stop the truck without reversing")
		quit(1)
		return
	touch(gas, 0, false)
	touch(road_brake, 7, false)
	touch(road_brake, 7, true)
	for frame in 18:
		game._drive(1.0 / 60.0)
	if game.speed >= 0.0:
		printerr("Pressing the tablet brake again must reverse the stopped truck")
		quit(1)
		return
	var reversing_pose: Transform3D = game.ambulance.global_transform
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	for frame in 6:
		game._process(1.0 / 60.0)
	if not game.paused or Input.is_action_pressed("pad_brake") or not game.ambulance.global_transform.is_equal_approx(reversing_pose):
		printerr("Suspending the app while reversing must hold the truck and release the brake touch")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if not game.paused or Input.is_action_pressed("pad_brake"):
		printerr("Returning to the app reactivated reverse without player confirmation")
		quit(1)
		return
	game._toggle_pause()
	touch(road_brake, 7, false)
	if Input.is_action_pressed("pad_brake"):
		printerr("Continuing the trip carried reverse input across the pause")
		quit(1)
		return
	game.speed = 0.0
	game.ambulance.transform = road_pose
	touch(gas, 0, true)
	touch(left, 1, true)
	if not Input.is_action_pressed("pad_accelerate") or not Input.is_action_pressed("pad_left"):
		printerr("Expected active touch controls before suspension")
		quit(1)
		return
	game.ambulance.position.x += 1.2
	game.sound_on = true
	for frame in 6:
		game._process(1.0 / 60.0)
	var previous_rain: Vector2 = game.weather.intensity
	game.weather.intensity.x = 1.0
	game.weather.update_rain_audio(1.0, true, false)
	var rain: AudioStreamPlayer = game.weather.rain_audio
	if not rain.playing:
		printerr("The suspension test needs active rain audio")
		quit(1)
		return
	var suspended_position: Vector3 = game.ambulance.global_position
	var motor: AudioStreamPlayer3D = game.ambulance.get_meta("motor_player")
	if not game.radio.playing or not motor.playing:
		printerr("The suspension test needs active radio and engine audio")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if rain.playing:
		printerr("Tablet suspension did not silence rain audio before the next frame")
		quit(1)
		return
	if not game.radio.stream_paused or motor.playing:
		printerr("Tablet suspension did not silence radio and engine audio")
		quit(1)
		return
	if not game.paused or Input.is_action_pressed("pad_accelerate") or Input.is_action_pressed("pad_left"):
		printerr("Tablet suspension did not pause and release active touch controls")
		quit(1)
		return
	var preferences := ConfigFile.new()
	if preferences.load(game.SETTINGS_PATH) != OK:
		printerr("Tablet suspension did not save preferences")
		quit(1)
		return
	var checkpoint: Dictionary = preferences.get_value(game._profile_section(), "road_checkpoint", {})
	if checkpoint.get("position") != suspended_position or checkpoint.get("vehicle") != game.REFUSE:
		printerr("Tablet suspension did not save the current trip")
		quit(1)
		return
	touch(gas, 0, false)
	touch(left, 1, false)
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	if not game.paused:
		printerr("Tablet resumed driving without the player's confirmation")
		quit(1)
		return
	game._toggle_pause()
	if game.radio.stream_paused or not motor.playing:
		printerr("Continuing the trip did not restore radio and engine audio")
		quit(1)
		return
	game._process(0.0)
	if not rain.playing:
		printerr("Continuing the trip did not restore the rain loop")
		quit(1)
		return
	game.weather.intensity = previous_rain
	var stale_steering := InputEventScreenDrag.new()
	stale_steering.index = 1
	stale_steering.position = left.get_global_transform_with_canvas().origin
	stale_steering.relative = Vector2(-20, 0)
	root.push_input(stale_steering, true)
	Input.flush_buffered_events()
	if Input.is_action_pressed("pad_left"):
		printerr("A drag from before suspension latched steering after resuming")
		quit(1)
		return
	touch(left, 1, true)
	if not Input.is_action_pressed("pad_left"):
		printerr("A new touch using the same finger index did not steer after resuming")
		quit(1)
		return
	touch(left, 1, false, true)
	if Input.is_action_pressed("pad_left"):
		printerr("An operating-system touch cancellation left steering latched")
		quit(1)
		return
	var trip_before_switch: Vector3 = game.ambulance.global_position
	joy_axis(JOY_AXIS_LEFT_X, 0.8)
	joy_axis(JOY_AXIS_TRIGGER_RIGHT, 0.7)
	if game._gamepad_steering() <= 0 or game._gamepad_trigger(JOY_AXIS_TRIGGER_RIGHT) <= 0:
		printerr("Controller could not steer and accelerate in tablet mode")
		quit(1)
		return
	joy_axis(JOY_AXIS_LEFT_X, 0)
	joy_axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	touch(left, 1, true)
	touch(gas, 0, true)
	if game._gamepad_steering() >= 0 or game._gamepad_trigger(JOY_AXIS_TRIGGER_RIGHT) <= 0:
		printerr("Touch controls did not take over from the controller")
		quit(1)
		return
	touch(gas, 0, false)
	touch(left, 1, false)
	if not is_zero_approx(game._gamepad_steering()) or not is_zero_approx(game._gamepad_trigger(JOY_AXIS_TRIGGER_RIGHT)):
		printerr("Tablet controls remained active after releasing both fingers")
		quit(1)
		return
	joy_axis(JOY_AXIS_LEFT_X, 0.8)
	joy_axis(JOY_AXIS_TRIGGER_RIGHT, 0.7)
	if game._gamepad_steering() <= 0 or game._gamepad_trigger(JOY_AXIS_TRIGGER_RIGHT) <= 0 or game.paused or game.ambulance.global_position != trip_before_switch:
		printerr("Switching back to the controller interrupted the current trip")
		quit(1)
		return
	joy_axis(JOY_AXIS_LEFT_X, 0)
	joy_axis(JOY_AXIS_TRIGGER_RIGHT, 0)
	game.ambulance.position.x += 1.1
	var dialog_position: Vector3 = game.ambulance.global_position
	game._request_quit()
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if preferences.load(game.SETTINGS_PATH) != OK or preferences.get_value(game._profile_section(), "road_checkpoint", {}).get("position") != dialog_position:
		printerr("Suspending with the quit dialog open must save the latest position")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	if paused or not game.paused or game.quit_dialog.visible:
		printerr("Canceling quit after app suspension must leave gameplay paused")
		quit(1)
		return
	game._toggle_pause()
	game._change_seat()
	game._refresh_status()
	var forward: TouchScreenButton = controls.walking.get_node("pad_forward")
	touch(forward, 2, true)
	if not Input.is_action_pressed("pad_forward") or gas.is_visible_in_tree():
		printerr("Walking controls did not replace driving pedals")
		quit(1)
		return
	var jump: TouchScreenButton = controls.jump_pad
	if not jump.is_visible_in_tree():
		printerr("Jump pad is missing from the walking view")
		quit(1)
		return
	touch(jump, 5, true)
	if game.walk_jump_left <= 0.0 or not Input.is_action_pressed("pad_forward"):
		printerr("Touch jump did not start while walking")
		quit(1)
		return
	touch(jump, 5, false)
	game.walk_jump_left = 0.0
	root.push_input(camera_press, true)
	var walker_yaw: float = game.walker.rotation.y
	var walking_start: Vector3 = game.walker.position
	for frame in 20:
		root.push_input(look, true)
		game._walk(1.0 / 60.0)
	if is_zero_approx(game.walk_camera_orbit) or not is_equal_approx(game.walker.rotation.y, walker_yaw) \
			or game.walker.position.distance_to(walking_start) < .1 or not Input.is_action_pressed("pad_forward"):
		printerr("Walking and camera orbit must continue together without turning the player")
		quit(1)
		return
	touch(forward, 2, false)
	camera_press.pressed = false
	root.push_input(camera_press, true)
	if game.tablet_camera_finger != -1:
		printerr("Camera swipe remained active after release")
		quit(1)
		return
	touch(forward, 2, true)
	camera_press.pressed = true
	root.push_input(camera_press, true)
	game._walk(1.0 / 60.0)
	var walking_checkpoint: Transform3D = game.walker.transform
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	if not game.paused or Input.is_action_pressed("pad_forward") or game.tablet_camera_finger != -1:
		printerr("App suspension did not release walking and camera touches")
		quit(1)
		return
	if preferences.load(game.SETTINGS_PATH) != OK:
		printerr("App suspension did not save the walking checkpoint")
		quit(1)
		return
	var saved_walk: Dictionary = preferences.get_value(game._profile_section(), "road_checkpoint", {})
	if saved_walk.get("walk_position") != walking_checkpoint.origin or not is_equal_approx(float(saved_walk.get("walk_heading", INF)), game.walker.rotation.y):
		printerr("App suspension saved the wrong walking position or heading")
		quit(1)
		return
	touch(forward, 2, false)
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	game._toggle_pause()
	var exit_pose: Transform3D = game.walker.transform
	game.walker.position = Vector3(71,game._foot_height(71,0),0)
	game.walker.rotation.y = PI
	game.tablet_scooter_button.pressed.emit()
	if not game.scooter.visible:
		printerr("The tablet button could not unfold the scooter")
		quit(1)
		return
	touch(forward, 2, true)
	for frame in 12:
		game._walk(1.0 / 60.0)
	if not check_moving_speed(game, game.walker, 1.0 / 60.0):
		quit(1)
		return
	touch(forward, 2, false)
	if game.scooter.speed <= .1:
		printerr("Touch direction did not accelerate the scooter")
		quit(1)
		return
	game.tablet_scooter_button.pressed.emit()
	if game.scooter.visible:
		printerr("The tablet button could not fold the scooter")
		quit(1)
		return
	var shop: Node3D = game.shops
	var doorway: Vector3 = shop.storefront_entrance("Toy Harbour")
	var inside_z: float = shop.FRONT_Z + .8
	game.walker.position = Vector3(doorway.x, game._foot_height(doorway.x, inside_z), inside_z)
	game.walker.rotation.y = PI
	shop.update_customer(true, game.walker.position, true)
	game._refresh_status()
	var found_touch_hint := false
	for label: Label in shop.shop_card.find_children("*", "Label", true, false):
		if label.text == "Tap an item.":
			found_touch_hint = true
			break
	if not found_touch_hint:
		printerr("The shop did not show the touch purchase hint")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	if not game.paused:
		printerr("Android Back could not pause the game inside a shop")
		quit(1)
		return
	game._request_quit()
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	await process_frame
	if game.quit_dialog.visible or paused or not game.paused:
		printerr("Android Back did not cancel quit and keep the game paused")
		quit(1)
		return
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	game._refresh_status()
	var back: TouchScreenButton = controls.walking.get_node("pad_back")
	if not shop.shop_card.visible or not back.is_visible_in_tree():
		printerr("Walking controls disappeared while the shop card was open")
		quit(1)
		return
	touch(back, 6, true)
	for frame in 90:
		game._walk(1.0 / 60.0)
		if game.walker.position.z < shop.FRONT_Z - .3:
			break
	touch(back, 6, false)
	shop.update_customer(true, game.walker.position, true)
	if shop.shop_card.visible or game.walker.position.z >= shop.FRONT_Z:
		printerr("The tablet back button could not take the player out of the shop")
		quit(1)
		return
	game.walker.transform = exit_pose
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.REFUSE:
		printerr("The player could not re-enter the refuse truck after leaving the shop. Vehicle: ",
			game.vehicle_index, ", nearest parked vehicle: ", game._nearest_car())
		quit(1)
		return
	var bin: Node3D = game.villa_refuse_bins.front()
	var curb := bin.global_position
	game.ambulance.basis = Basis.looking_at(Vector3.RIGHT)
	game.ambulance.position = Vector3(curb.x, game._surface_height(curb.x, -53.7), -53.7)
	game.ambulance.position.x += curb.x - game.vehicle_model.to_global(Vector3(0,.315,-3.985)).x
	game.speed = 1.0
	game._refresh_status()
	if controls.help_pad.is_visible_in_tree():
		printerr("The collection button appeared while driving")
		quit(1)
		return
	game.speed = 0.0
	game._refresh_status()
	if not controls.help_pad.is_visible_in_tree() or "✓" not in game.status_label.text:
		printerr("The touch collection action was not shown after stopping. On foot: ",
			game.walker.visible, ", vehicle: ", game.vehicle_index,
			", nearest bin: ", game._nearby_villa_bin(), ", controls active: ",
			game._world_controls_available(), ", status: ", game.status_label.text)
		quit(1)
		return
	touch(controls.help_pad, 3, true)
	if not game.refuse_lift or not game.refuse_lift.is_running():
		printerr("Touch help did not engage the villa bin lift")
		quit(1)
		return
	touch(controls.help_pad, 3, false)
	game._refresh_status()
	if controls.help_pad.is_visible_in_tree():
		printerr("The touch collection action remained available during the lift")
		quit(1)
		return
	await game.refuse_lift.finished
	await process_frame
	game.mode = "menu"
	game.start_in_excavator = true
	game._start_game()
	game._refresh_status()
	if not game.tablet_excavator_button.is_visible_in_tree():
		printerr("Excavator arm control was hidden")
		quit(1)
		return
	if not await check_excavator_layout(game, root.get_visible_rect()):
		quit(1)
		return
	game.tablet_excavator_button.pressed.emit()
	for caption: Label in controls.arm_captions:
		if not caption.is_visible_in_tree() or caption.text not in ["+", "−"]:
			printerr("Excavator arm mode did not display its direction markings")
			quit(1)
			return
	for picture: TextureRect in controls.pedal_pictures:
		if picture.is_visible_in_tree():
			printerr("A driving pedal picture stayed visible in arm mode")
			quit(1)
			return
	game.boom_joint.rotation.x = -.4
	game.stick_joint.rotation.x = 0.0
	game.bucket_joint.rotation.x = 0.0
	var cab_yaw: float = game.cab_turntable.rotation.y
	var crawler_pose: Transform3D = game.excavator.transform
	camera_press.pressed = true
	root.push_input(camera_press, true)
	root.push_input(look, true)
	touch(gas, 0, true)
	touch(left, 1, true)
	game._drive_excavator(.15)
	touch(gas, 0, false)
	touch(left, 1, false)
	camera_press.pressed = false
	root.push_input(camera_press, true)
	if not crawler_pose.is_equal_approx(game.excavator.transform) or is_equal_approx(game.cab_turntable.rotation.y, cab_yaw) or is_equal_approx(game.boom_joint.rotation.x, -.4) or is_zero_approx(game.stick_joint.rotation.x) or is_zero_approx(game.bucket_joint.rotation.x):
		printerr("Touch arm controls did not move all four joints with the crawler stationary")
		quit(1)
		return
	touch(gas, 0, true)
	game.tablet_excavator_button.pressed.emit()
	for picture: TextureRect in controls.pedal_pictures:
		if not picture.is_visible_in_tree():
			printerr("Switching back to driving did not restore the pedal pictures")
			quit(1)
			return
	game._drive_excavator(.15)
	if not crawler_pose.is_equal_approx(game.excavator.transform):
		printerr("An arm pedal held during the mode switch moved the crawler")
		quit(1)
		return
	touch(gas, 0, false)
	game._drive_excavator(1.0 / 60.0)
	touch(gas, 0, true)
	game._drive_excavator(.15)
	touch(gas, 0, false)
	if crawler_pose.origin.is_equal_approx(game.excavator.position):
		printerr("Touch pedals did not resume crawler driving")
		quit(1)
		return
	game.mode = "menu"
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size() + 2).pressed.emit()
	game.start_button.pressed.emit()
	game._refresh_status()
	if not game.boating or not game.seat_button.is_visible_in_tree():
		printerr("Tablet motorboat controls or disembark button missing at the pier")
		quit(1)
		return
	if not game.camera_button.is_visible_in_tree() or game.camera_button.text.contains(" · "):
		printerr("The boat camera button must be available without keyboard shortcuts on a tablet")
		quit(1)
		return
	game.camera_button.pressed.emit()
	var helm_orbit: float = game.orbit_angle
	camera_press.pressed = true
	root.push_input(camera_press, true)
	root.push_input(look, true)
	camera_press.pressed = false
	root.push_input(camera_press, true)
	if not game.boat_cab_view or is_zero_approx(game.cockpit_look.x) or not is_equal_approx(helm_orbit, game.orbit_angle):
		printerr("A tablet swipe must turn the helm camera independently of the chase camera")
		quit(1)
		return
	game.camera_button.pressed.emit()
	if game.boat_cab_view or not game.cockpit_look.is_zero_approx():
		printerr("The tablet camera button must return to the chase camera")
		quit(1)
		return
	game.seat_button.pressed.emit()
	game._refresh_status()
	if game.boating or not game.walker.visible:
		printerr("Could not disembark with the tablet button")
		quit(1)
		return
	game.seat_button.pressed.emit()
	game._refresh_status()
	var boat_pose: Transform3D = game.launch.transform
	touch(gas, 0, true)
	for frame in 60:
		game._drive_launch(1.0 / 60.0)
	touch(left, 1, true)
	for frame in 10:
		game._drive_launch(1.0 / 60.0)
	touch(gas, 0, false)
	touch(left, 1, false)
	if not game.boating or game.launch_speed <= .1 or is_zero_approx(game.launch_helm_angle) or boat_pose.origin.is_equal_approx(game.launch.position):
		printerr("Tablet pedals and steering did not move the motorboat")
		quit(1)
		return
	var brake: TouchScreenButton = controls.pedals.get_node("pad_brake")
	touch(brake, 0, true)
	for frame in 60:
		game._drive_launch(1.0 / 60.0)
	if not check_moving_speed(game, game.launch, 1.0 / 60.0):
		quit(1)
		return
	touch(brake, 0, false)
	if game.launch_speed >= -.1:
		printerr("Tablet brake did not slow and reverse the motorboat")
		quit(1)
		return
	game.mode = "menu"
	game.vehicle_selector.get_child(game.VEHICLE_NAMES_ALL.size() + 1).pressed.emit()
	game.start_button.pressed.emit()
	game._refresh_status()
	if game.tram_mode != 2 or not gas.is_visible_in_tree() or left.is_visible_in_tree():
		printerr("Tram must show touch pedals without steering arrows")
		quit(1)
		return
	game.tram.dwell = 0.0
	touch(gas, 0, true)
	for frame in 30:
		game._process(1.0 / 60.0)
	if not check_moving_speed(game, game.tram.sections[0], 1.0 / 60.0):
		quit(1)
		return
	touch(gas, 0, false)
	var tram_speed: float = game.tram.velocity
	touch(brake, 0, true)
	game._process(.15)
	touch(brake, 0, false)
	if tram_speed <= .1 or game.tram.velocity >= tram_speed:
		printerr("Touch pedals did not accelerate and brake the tram")
		quit(1)
		return
	game.seat_button.pressed.emit()
	if not game.tram_driver_exit_requested:
		printerr("Touch exit did not request the next tram stop")
		quit(1)
		return
	var platform: int = game.tram.next_stop
	touch(gas, 0, true)
	for frame in 1800:
		game._process(.05)
		if game.tram_mode == 0:
			break
	touch(gas, 0, false)
	if game.tram_mode != 0 or not game.walker.visible or game.tram.platform_at(game.walker.position) != platform:
		printerr("Touch exit did not leave the player on the requested tram platform")
		quit(1)
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.BUS)
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	game._refresh_status()
	game.traffic_data.clear()
	var bus_pose: Transform3D = game.ambulance.transform
	touch(gas, 0, true)
	touch(left, 1, true)
	for frame in 24:
		game._drive(1.0 / 60.0)
	touch(gas, 0, false)
	touch(left, 1, false)
	var bus_speed: float = game.speed
	touch(brake, 0, true)
	game._drive(.15)
	touch(brake, 0, false)
	if bus_speed <= .1 or game.speed >= bus_speed or game.ambulance.basis.is_equal_approx(bus_pose.basis):
		printerr("Touch pedals and steering did not control the bus")
		quit(1)
		return
	for leg in [0, 1]:
		game.ambulance.position = game._mission_destination()
		game.speed = 0.0
		game._refresh_status()
		if not controls.help_pad.is_visible_in_tree():
			printerr("Touch passenger action was missing at bus stop ", leg)
			quit(1)
			return
		touch(controls.help_pad, 3, true)
		touch(controls.help_pad, 3, false)
		if game.bus_leg != leg + 1 or game.seated_bus_riders.is_visible_in_tree() != (leg == 0):
			printerr("Touch action did not board or drop off the bus passengers")
			quit(1)
			return
	game.mode = "menu"
	game.weather.season_setting = 4
	game.number_vehicle_switches = true
	game._on_vehicle_selected(game.FARM_TRACTOR)
	game.start_button.pressed.emit()
	game._refresh_ui()
	if not game.spreader_button.is_visible_in_tree() or not game.light_button.is_visible_in_tree() or not game.siren_button.is_visible_in_tree():
		printerr("Winter tractor actions are missing in touch mode")
		quit(1)
		return
	for button: Button in [game.spreader_button, game.light_button, game.siren_button]:
		if " · " in button.text:
			printerr("Keyboard binding shown on touch control: ", button.text)
			quit(1)
			return
	game.spreader_button.button_pressed = false
	if game.spreader_enabled or game.spreader_button.text != "Spreader off":
		printerr("Touch spreader control did not disable the spreader")
		quit(1)
		return
	game.spreader_button.button_pressed = true
	if not game.spreader_enabled or game.spreader_button.text != "Spreader on":
		printerr("Touch spreader control did not re-enable the spreader")
		quit(1)
		return
	game.mode = "menu"
	game.weather.season_setting = 0
	game._on_vehicle_selected(game.BULLDOZER)
	game.start_button.pressed.emit()
	game._refresh_status()
	var bulldozer_pose: Transform3D = game.ambulance.transform
	touch(left, 1, true)
	for frame in 25:
		game._drive(1.0 / 60.0)
	touch(left, 1, false)
	if not game.ambulance.position.is_equal_approx(bulldozer_pose.origin) or game.ambulance.basis.is_equal_approx(bulldozer_pose.basis):
		printerr("Touch steering must turn the bulldozer in place")
		quit(1)
		return
	touch(gas, 0, true)
	for frame in 45:
		game._drive(1.0 / 60.0)
	var bulldozer_driving := check_moving_speed(game, game.ambulance, 1.0 / 60.0)
	touch(gas, 0, false)
	touch(brake, 0, true)
	for frame in 45:
		game._drive(1.0 / 60.0)
	touch(brake, 0, false)
	if not bulldozer_driving or not is_zero_approx(game.speed):
		printerr("Touch pedals must drive and stop the bulldozer")
		quit(1)
		return
	game.mode = "menu"
	game._on_vehicle_selected(game.FAMILY_ESTATE)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	game.job_call_driving_time = game.JOB_CALL_DELAY - .01
	var call_count: int = game.phone.messages.count(game.JOB_CALL_MESSAGE)
	game._process(1.0 / 60.0)
	if game.phone.messages.count(game.JOB_CALL_MESSAGE) != call_count:
		printerr("The phone must wait for driving before offering a job")
		quit(1)
		return
	var job_map: Window = game.get_node("TownMap")
	game.map_button.pressed.emit()
	job_map.find_child("TownMapChart", true, false).picked.emit(2)
	if game.map_goal == Vector3.INF or game.job_call_driving_time != 0.0:
		printerr("Picking a map destination must restart the job call timer immediately")
		quit(1)
		return
	touch(gas, 0, true)
	for frame in 15:
		game._process(1.0 / 60.0)
	touch(gas, 0, false)
	if game.measured_speed <= .12 or game.job_call_driving_time != 0.0 \
			or game.phone.messages.count(game.JOB_CALL_MESSAGE) != call_count:
		printerr("Driving to a map destination must not advance the job call timer")
		quit(1)
		return
	game.map_button.pressed.emit()
	job_map.find_child("CancelRoute", true, false).pressed.emit()
	game.job_call_driving_time = game.JOB_CALL_DELAY - .01
	touch(gas, 0, true)
	for frame in 30:
		game._process(1.0 / 60.0)
	touch(gas, 0, false)
	if not game.free_drive or not game.phone.job_ringtone.playing \
			or game.phone.messages.count(game.JOB_CALL_MESSAGE) != call_count + 1:
		printerr("Touch driving must ring the phone without accepting the offered job")
		quit(1)
		return
	game.pause_button.pressed.emit()
	if not game.paused or game.phone.job_ringtone.playing:
		printerr("Pausing during a job call must silence the ringtone")
		quit(1)
		return
	game.start_button.pressed.emit()
	if game.paused or game.phone.job_ringtone.playing or game.phone.unread <= 0:
		printerr("Resuming must keep the call unread without restarting its ringtone")
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	if not game.phone.take_job.is_visible_in_tree() or game.phone.job_ringtone.playing:
		printerr("Opening the phone must stop the ring and show the job button")
		quit(1)
		return
	game.phone.take_job.pressed.emit()
	if game.free_drive or game.phone.current_job.is_empty():
		printerr("The phone's job button did not start the offered job")
		quit(1)
		return
	if game.status_label.text == game.tr(game.JOB_CALL_MESSAGE) or not game.mission_marker.visible:
		printerr("Accepting the call must clear the prompt and show the active mission marker")
		quit(1)
		return
	print("Timed job offer passed with simulated tablet controls.")
	print("Tablet tractor lights, sound and spreader captions passed.")
	print("Tablet steering, pedals, camera swipe, pause, walking, jump, scooter, shop exit, bin collection, excavator arm, motorboat, tram, bus and bulldozer passed at ", root.size, ".")
	game._finish_quit(false)

func check_excavator_layout(game: Node3D, area: Rect2) -> bool:
	var initial_locale := TranslationServer.get_locale()
	var arm_button: Button = game.tablet_excavator_button
	var brake_pad: TouchScreenButton = game.tablet_controls.pedals.get_node("pad_brake")
	for caption in ["Arm controls", "Drive controls"]:
		for locale in ["en", "sv", "de", "es", "fr", "fi", "nb"]:
			TranslationServer.set_locale(locale)
			await process_frame
			var rect := arm_button.get_global_rect()
			var brake_start := brake_pad.get_global_transform_with_canvas().origin.x - 39.0
			if not arm_button.is_visible_in_tree() or arm_button.text != caption or not area.encloses(rect) or rect.end.x > brake_start or rect.size.x + .01 < arm_button.get_minimum_size().x:
				printerr("Excavator control is clipped or overlaps the pedals in ", locale, ": ", rect)
				return false
		arm_button.pressed.emit()
	TranslationServer.set_locale(initial_locale)
	return true

func check_address_map_layout(game: Node3D) -> bool:
	var map := game.get_node("TownMap") as AcceptDialog
	var picker := map.find_child("MapAddressPicker", true, false)
	var cancel := map.find_child("CancelRoute", true, false) as Button
	var search := picker.get_node("AddressSearch") as LineEdit
	var street := picker.get_node("AddressStreet") as OptionButton
	var number := picker.get_node("AddressNumber") as OptionButton
	var route := picker.get_node("AddressRoute") as Button
	var original_locale := TranslationServer.get_locale()
	for locale in ["sv", "en", "de", "fr", "es", "fi", "nb"]:
		TranslationServer.set_locale(locale)
		game.free_drive = true
		game.map_button.pressed.emit()
		await process_frame
		var address: Dictionary = game.address_signs.entries[0]
		var caption := TranslationServer.translate(address.street)
		var query := "%s%s\u00a0%d" % [caption.substr(0, 1), caption, address.number]
		search.text = query
		search.text_changed.emit(query)
		await process_frame
		if route.disabled or street.get_selected_metadata() != address.street \
				or number.get_item_text(number.selected) != str(address.number):
			printerr("Mistyped full address was not selected in tablet layout in ", locale)
			return false
		route.pressed.emit()
		await process_frame
		if map.visible or game.map_goal_address.get("street") != address.street \
				or game.map_goal_address.get("number") != address.number:
			printerr("The selected address did not start a route in tablet layout in ", locale)
			return false
		game.map_button.pressed.emit()
		await process_frame
		await process_frame
		var map_area := Rect2i(map.position, map.size)
		var content_area := Rect2(Vector2.ZERO, map.size)
		if not root.get_visible_rect().encloses(Rect2(map_area)):
			printerr("Address map exceeds the tablet viewport in ", locale, ": ", map_area)
			return false
		for button in [search, street, number, route, cancel]:
			if not button.is_visible_in_tree() or not content_area.encloses(button.get_global_rect()):
				printerr("Address control is clipped in ", locale, ": ", button.name)
				return false
		var longest_address := ""
		var font := search.get_theme_font("font")
		var font_size := search.get_theme_font_size("font_size")
		var longest_width := 0.0
		for candidate: Dictionary in game.address_signs.entries:
			var label := "%s %s" % [TranslationServer.translate(candidate.street), candidate.number]
			var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
			if width > longest_width:
				longest_address = label
				longest_width = width
		var search_padding := search.get_theme_stylebox("normal").get_minimum_size().x
		var clear_icon_width := search.get_theme_icon("clear").get_width()
		if search.size.x < longest_width + search_padding + clear_icon_width:
			printerr("Address search clips ", longest_address, " in ", locale)
			return false
		if locale == "es":
			for argument in OS.get_cmdline_user_args():
				if argument.begins_with("--address-image="):
					search.text = longest_address
					search.text_changed.emit(search.text)
					await process_frame
					RenderingServer.force_draw()
					assert(root.get_texture().get_image().save_png(argument.trim_prefix("--address-image=")) == OK)
		search.text = "zzzzzz 99999"
		search.text_changed.emit(search.text)
		await process_frame
		var empty_caption := TranslationServer.translate("No addresses found")
		if not street.disabled or not number.disabled or not route.disabled \
				or street.get_item_text(0) != empty_caption or street.accessibility_name != empty_caption \
				or not content_area.encloses(street.get_global_rect()):
			printerr("No-result search feedback is missing or clipped in ", locale)
			return false
		search.clear()
		await process_frame
		if street.disabled or street.item_count <= 1:
			printerr("Clearing the search must restore the street list in ", locale)
			return false
		cancel.pressed.emit()
		if map.visible or game.map_goal.is_finite():
			printerr("Address cancellation failed in tablet layout in ", locale)
			return false
	TranslationServer.set_locale(original_locale)
	print("Tablet address map and cancellation fit in all seven languages at ", root.size)
	return true

func check_gauge_layout(game: Node3D, pads: Array[Node]) -> bool:
	var gauge: Control = game.speedometer_face
	var gauge_rect := gauge.get_global_rect()
	var safe_area: Rect2 = game.tablet_controls.safe_area
	if not gauge.is_visible_in_tree() or not safe_area.encloses(gauge_rect):
		printerr("The speedometer must fit in the tablet viewport: ", gauge_rect)
		return false
	for pad: TouchScreenButton in pads:
		if not pad.is_visible_in_tree():
			continue
		var shape := pad.shape as RectangleShape2D
		var center := pad.get_global_transform_with_canvas().origin
		var pad_rect := Rect2(center - shape.size / 2.0, shape.size)
		if not safe_area.encloses(pad_rect):
			printerr("The tablet viewport clips the touch area of ", pad.name)
			return false
		if pad.name in [&"pad_accelerate", &"pad_brake"]:
			var pictures := pad.find_children("*", "TextureRect", true, false)
			var name := "accelerator_pedal.svg" if pad.name == &"pad_accelerate" else "brake_pedal.svg"
			var picture := pictures[0] as TextureRect if pictures.size() == 1 else null
			if not picture or not picture.texture or picture.texture.resource_path.get_file() != name or not pad_rect.encloses(picture.get_global_rect()):
				printerr("The pedal artwork must fit its touch area: ", pad.name)
				return false
		if gauge_rect.intersects(pad_rect):
			printerr("The tablet speedometer overlaps ", pad.name)
			return false
	return true

func check_moving_speed(game: Node3D, actor: Node3D, delta: float) -> bool:
	var before := actor.global_position
	game._process(delta)
	var motion := actor.global_position - before
	var actual_kmh := Vector2(motion.x, motion.z).length() * 3.6 / delta
	var kmh := roundi(actual_kmh)
	var expected_angle := 150.0 + 240.0 * clampf(actual_kmh / game.speedometer_range, 0.0, 1.0)
	var needle: Line2D = game.speedometer_needle
	if kmh > 0 and game.speedometer.is_visible_in_tree() and game.speedometer.text == game.tr("%d km/h") % kmh \
			and needle.is_visible_in_tree() and is_equal_approx(needle.rotation_degrees, expected_angle):
		return true
	printerr("Expected ", kmh, " km/h and needle angle ", expected_angle, " for ", actor.name,
		", got ", game.speedometer.text, " at ", needle.rotation_degrees)
	return false


func joy_axis(axis: JoyAxis, value: float) -> void:
	var event := InputEventJoypadMotion.new()
	event.device = 1
	event.axis = axis
	event.axis_value = value
	Input.parse_input_event(event)
	Input.flush_buffered_events()
