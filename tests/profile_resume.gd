extends SceneTree
## Run with an isolated user data directory, starting without saved progress.

func _initialize() -> void:
	check_profiles.call_deferred()

func choose_driver(game: Node, driver: String) -> void:
	for button: Button in game.find_children("*", "Button", true, false):
		if button.text == driver:
			button.button_pressed = true
			button.pressed.emit()
			return
	assert(false, "Missing driver button")

func check_profiles() -> void:
	var scene := preload("res://main.tscn")
	var positions := [Vector3(-8, 0, 2), Vector3(12, 0, 2)]
	var headings := [PI / 2.0, PI]
	var game = scene.instantiate()
	root.add_child(game)
	game.find_child("SeparateProfiles", true, false).button_pressed = true
	for i in 2:
		choose_driver(game, ["Axel", "Alma"][i])
		assert(not game.find_child("ResumeCheckpoint", true, false))
		game._on_vehicle_selected(i)
		var traffic_before: Array = game.traffic_data.map(func(entry: Dictionary): return entry.actor.get_instance_id())
		assert(not traffic_before.is_empty())
		game.start_button.pressed.emit()
		game.ambulance.global_position = positions[i]
		game.ambulance.rotation.y = headings[i]
		game.start_button.pressed.emit()
		assert(game.mode == "playing" and game.ambulance.global_position.is_equal_approx(positions[i]),
			"A repeated Start press must preserve the active trip")
		for attempt in 3:
			game.mode = "complete"
			game.start_button.pressed.emit()
			game.start_button.pressed.emit()
			assert(game.mode == "playing")
			var traffic_after: Array = game.traffic_data.map(func(entry: Dictionary): return entry.actor.get_instance_id())
			assert(traffic_after == traffic_before, "Restarting must preserve the existing traffic rather than spawn duplicates")
		game.ambulance.global_position = positions[i]
		game.ambulance.rotation.y = headings[i]
		if i == 0:
			game.excavation_sand.remaining -= 2
			game.excavation_sand.hauled = 2
			game.tipper_load = 1
			game.tipper_stockpile = 1
		game._save_checkpoint()
		game.free()
		game = scene.instantiate()
		root.add_child(game)
	for i in 2:
		choose_driver(game, ["Axel", "Alma"][i])
		assert(game.tipper_load == 1 - i and game.tipper_stockpile == 1 - i, "Gravel progress followed the wrong character")
		game.orbit_angle = PI
		Input.action_press("ui_up")
		game.find_child("ResumeCheckpoint", true, false).pressed.emit()
		assert(game.vehicle_index == i)
		assert(game.ambulance.global_position.is_equal_approx(positions[i]))
		var forward: Vector3 = -game.ambulance.global_basis.z
		var view: Vector3 = -game.camera.global_basis.z
		assert(absf(angle_difference(game.ambulance.rotation.y, headings[i])) < .001)
		assert(Vector2(view.x, view.z).normalized().dot(Vector2(forward.x, forward.z).normalized()) > .99,
			"The first chase view must face the saved heading even after a previous camera orbit")
		var destination := Vector3(2, 0, 4)
		game.map_goal = destination
		game._resume_road_checkpoint()
		assert(game.map_goal == destination, "A repeated Continue press must preserve active navigation")
		game._drive(.1)
		Input.action_release("ui_up")
		assert(is_zero_approx(game.speed), "Resuming must ignore the previously held accelerator")
		game._drive(.01)
		assert(game._keyboard_pedals_available(), "Releasing the accelerator must restore pedal control")
		game._change_seat()
		game.walker.position = game.BOULE_BENCH_APPROACH
		game._set_boule_seated(true)
		game._save_checkpoint()
		assert(game.road_checkpoint.get("boule_bench", false))
		if i == 1:
			# Earlier builds stored a lowered standing origin without a bench flag.
			game.road_checkpoint.erase("boule_bench")
			game.road_checkpoint.walk_position.y += .20
			game._save_preferences()
		game.free()
		game = scene.instantiate()
		root.add_child(game)
	for i in 2:
		choose_driver(game, ["Axel", "Alma"][i])
		game._on_vehicle_selected(game.TIPPER)
		var resume := game.find_child("ResumeCheckpoint", true, false) as Button
		var saved_vehicle: String = game.VEHICLE_NAMES_ALL[i]
		assert(resume.text == game.tr("Continue walking") + " · " + game.tr(saved_vehicle),
			"The menu must describe the saved walking trip and its vehicle, even after browsing the garage")
		game.walk_camera_orbit = PI
		resume.pressed.emit()
		assert(game.walker.visible and game.boule_seated)
		var forward: Vector3 = -game.walker.global_basis.z
		var view: Vector3 = -game.camera.global_basis.z
		assert(Vector2(view.x, view.z).normalized().dot(Vector2(forward.x, forward.z).normalized()) > .99,
			"The first walking view must face the saved heading: %s %s, orbit %s" % [forward, view, game.walk_camera_orbit])
		var gait = game.walker.get_meta("gait")
		for shoe: Node3D in gait.shoes:
			var sole := shoe.to_global(Vector3.DOWN * gait.SOLE_HEIGHT)
			assert(absf(sole.y - game._foot_height(sole.x, sole.z)) < .004)
		game._change_seat()
		assert(not game.boule_seated and game.walker.position.is_equal_approx(game.BOULE_BENCH_APPROACH))
		game.free()
		game = scene.instantiate()
		root.add_child(game)
	choose_driver(game, "Axel")
	game.vehicle_selector.get_child(game.BULLDOZER).pressed.emit()
	game.start_button.pressed.emit()
	Input.action_press("ui_up")
	for frame in 60:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_up")
	var bulldozer_pose: Transform3D = game.ambulance.global_transform
	assert(game.speed > 0.0, "Bulldozer must move before saving")
	game._save_checkpoint()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Axel")
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	assert(game.vehicle_index == game.BULLDOZER and game.ambulance.global_transform.is_equal_approx(bulldozer_pose))
	var tracks = game.bulldozer_tracks
	var initial_offsets: Vector2 = tracks.offsets
	Input.action_press("ui_up")
	for frame in 30:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_up")
	assert(tracks.belts.size() == 2 and not initial_offsets.is_equal_approx(tracks.offsets),
		"Bulldozer tracks must animate after restoring a save")
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Axel")
	game.vehicle_selector.get_child(game.LADDER_TRUCK).pressed.emit()
	game.start_button.pressed.emit()
	var ladder_pose: Transform3D = game.ambulance.global_transform
	var ladder_hub: Vector3 = game.player_wheels.front().global_position
	var floor_y: float = game._surface_height(ladder_hub.x, ladder_hub.z)
	var curb := AABB(Vector3(ladder_hub.x-.35, floor_y, ladder_hub.z-.35), Vector3(.70, .10, .70))
	game._save_checkpoint()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	game.driving_surfaces.append(curb)
	choose_driver(game, "Axel")
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	assert(game.vehicle_index == game.LADDER_TRUCK and game.ambulance.global_transform.is_equal_approx(ladder_pose))
	assert(game.player_wheels.size() == 6)
	for wheel: Node3D in game.player_wheels:
		var hub := wheel.global_position
		var surface: float = game._surface_height(hub.x, hub.z)
		assert(absf(hub.y - float(wheel.get_meta("radius")) - surface) < .008,
			"The restored ladder truck must touch the ground before its first driving frame")
	print("Ladder truck loaded with ground contact on all six wheels.")
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Alma")
	game.vehicle_selector.get_child(game.GULLWING).pressed.emit()
	game.start_button.pressed.emit()
	game.camera_button.pressed.emit()
	assert(game.cockpit_view)
	var gullwing_pose: Transform3D = game.ambulance.global_transform
	game._save_checkpoint()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Alma")
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	assert(game.vehicle_index == game.GULLWING and game.ambulance.global_transform.is_equal_approx(gullwing_pose))
	assert(game.cockpit_view and not game.road_driver.visible and game.speedometer_kmh == 0)
	game.camera_button.pressed.emit()
	assert(not game.cockpit_view and game.road_driver.visible)
	game.road_checkpoint.cockpit_view = "broken legacy value"
	game._save_preferences()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Alma")
	assert(game.mode == "menu" and game.start_button.is_visible_in_tree() and game.road_checkpoint.is_empty())
	assert(not game.find_child("ResumeCheckpoint", true, false), "A malformed cockpit mode must not be offered for resume")
	choose_driver(game, "Axel")
	assert(game.find_child("ResumeCheckpoint", true, false), "Alma's invalid checkpoint must not erase Axel's valid trip")
	choose_driver(game, "Alma")
	game.vehicle_selector.get_child(game.GULLWING).pressed.emit()
	game.start_button.pressed.emit()
	assert(game.mode == "playing" and game.vehicle_index == game.GULLWING and not game.cockpit_view,
		"A corrupted vehicle mode must not block a fresh trip in the same vehicle")
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Axel")
	game._on_vehicle_selected(game.DAM_PICKUP)
	game.start_button.pressed.emit()
	var axel_wallet: int = game.wallet
	var axel_receipts: PackedStringArray = game.phone.delivery_receipts.duplicate()
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	for leg in 2:
		game.ambulance.position = game._mission_destination()
		game._help_at_target()
	assert(game.mission_index == 2 and game._vehicle_payload() == 9.0)
	axel_receipts.append(game.phone.PARCEL_PICKUP_RECEIPT)
	axel_receipts.append(game.phone.CLINIC_RECEIPT)
	var axel_destination: Vector3 = game._mission_destination()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Alma")
	assert(game.phone.delivery_receipts.is_empty() and game.phone.delivery_receipt_vehicles.is_empty())
	game._on_vehicle_selected(game.TAXI)
	game.start_button.pressed.emit()
	var alma_wallet: int = game.wallet
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	for leg in 2:
		game.ambulance.position = game._mission_destination()
		game._help_at_target()
	assert(game.taxi_leg == 2 and game.wallet == alma_wallet + 15)
	game.free()
	# The process could stop halfway through writing the next preferences file.
	var interrupted := FileAccess.open("user://preferences.cfg.pending", FileAccess.WRITE)
	assert(interrupted != null)
	interrupted.store_string("[axel_progress]\nroad_checkpoint={")
	interrupted.close()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Axel")
	game._resume_road_checkpoint()
	assert(game.vehicle_index == game.DAM_PICKUP and game.mission_index == 2 and game._vehicle_payload() == 9.0)
	assert(game._mission_destination() == axel_destination and game.wallet == axel_wallet + 20)
	assert(game.phone.delivery_receipts == axel_receipts)
	var clinic_index := axel_receipts.size() - 1
	var pickup_name: String = game.VEHICLE_NAMES_ALL[game.DAM_PICKUP]
	assert(game.phone.delivery_receipt_vehicles[clinic_index] == pickup_name)
	game.phone.receipt_menu.get_popup().id_pressed.emit(clinic_index)
	var clinic_receipt: String = game.phone.receipt_dialog.dialog_text
	assert(clinic_receipt.begins_with(game.tr(pickup_name) + "\n"))
	assert(clinic_receipt.contains(game.tr(game.phone.CLINIC_RECEIPT)))
	game.phone.receipt_dialog.hide()
	game.ambulance.position = axel_destination
	game._help_at_target()
	axel_receipts.append(game.phone.MARINA_RECEIPT)
	assert(game.wallet == axel_wallet + 30 and game.phone.delivery_receipts == axel_receipts)
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	choose_driver(game, "Alma")
	game._resume_road_checkpoint()
	assert(game.vehicle_index == game.TAXI and game.taxi_leg == 2 and game.wallet == alma_wallet + 15)
	assert(game.phone.delivery_receipts == PackedStringArray([game.phone.TAXI_RECEIPT]))
	var taxi_name: String = game.VEHICLE_NAMES_ALL[game.TAXI]
	assert(game.phone.delivery_receipt_vehicles[0] == taxi_name)
	game.phone.receipt_menu.get_popup().id_pressed.emit(0)
	assert(game.phone.receipt_dialog.dialog_text == game.tr(taxi_name) + "\n" + game.tr(game.phone.TAXI_RECEIPT))
	game.phone.receipt_dialog.hide()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	game.find_child("SeparateProfiles", true, false).button_pressed = false
	assert(not game.find_child("ResumeCheckpoint", true, false))
	print("Both profiles restored their own vehicle and the seated bench pose. A legacy bench save also resumed seated. The bulldozer resumed with working tracks and the Gullwing restored its cockpit view.")
	var saved_index: int = game.FAMILY_ESTATE
	var neighbour_index: int = game.VOVLO_434
	game._on_vehicle_selected(saved_index)
	game.start_button.pressed.emit()
	var bay: Vector2 = game._depot_bay(saved_index)
	var beside_parked_cars := Vector3(bay.x, game._surface_height(bay.x, bay.y), bay.y)
	game.ambulance.position = beside_parked_cars
	game.ambulance.rotation.y = 0.0
	game.camera_button.pressed.emit()
	assert(game.cockpit_view and not game.road_driver.visible)
	var saved_eye: Vector3 = game.camera.global_position
	game.cockpit_look = Vector2(.6, -.25)
	game._save_checkpoint()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	game._on_vehicle_selected(neighbour_index)
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	assert(game.vehicle_index == saved_index and not game.walker.visible \
		and game.ambulance.global_position.is_equal_approx(beside_parked_cars),
		"Continue must restore the saved estate, even after selecting the nearby Volvo")
	assert(game.cockpit_view and game.cockpit_look == Vector2.ZERO and not game.road_driver.visible,
		"The estate must restore the cockpit view looking straight ahead")
	assert(game.camera.global_position.is_equal_approx(saved_eye))
	game.camera_button.pressed.emit()
	assert(not game.cockpit_view and game.road_driver.visible)
	for index: int in [neighbour_index, game.GULLWING]:
		var parked: Node3D = game.parked_cars[index]
		var expected: Vector2 = game._depot_bay(index)
		var parked_at := Vector2(parked.global_position.x, parked.global_position.z)
		assert(parked.visible and parked_at.is_equal_approx(expected),
			"The checkpoint must leave the other driveable cars in their assigned bays")
	assert(game.parked_cars[neighbour_index].global_position.distance_to(beside_parked_cars) < 7.0,
		"The Volvo must remain near the restored estate")
	print("Continue selected the saved estate and preserved the two other parking positions.")
	game._finish_quit(false)
