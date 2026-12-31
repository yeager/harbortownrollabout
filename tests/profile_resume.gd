extends SceneTree
## Run with an isolated user data directory, starting without saved progress.

func _initialize() -> void:
	if "--local-bodies" in OS.get_cmdline_user_args():
		check_local_bodies.call_deferred()
	elif "--recover-saved-position" in OS.get_cmdline_user_args():
		check_position_recovery.call_deferred()
	else:
		check_profiles.call_deferred()

func check_position_recovery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game._on_vehicle_selected(3)
	game.start_button.pressed.emit()
	game.traffic_data.clear()
	var original := Vector3(-200.0, game._surface_height(-200.0, 2.35), 2.35)
	game.ambulance.global_position = original
	game._save_checkpoint()
	var checkpoint: Dictionary = game.road_checkpoint.duplicate(true)
	var obstruction := AABB(original - Vector3(3.0, .2, 2.0), Vector3(6.0, 4.0, 4.0))
	game.building_bounds.append(obstruction)
	game.mode = "menu"
	game._resume_road_checkpoint()
	var fallback: Vector3 = game.ambulance.global_position
	assert(game.vehicle_index == 3 and fallback.distance_to(original) > 5.0)
	assert(not obstruction.has_point(fallback))
	game.mouse_gas = true
	for frame in 30:
		game._drive(1.0 / 60.0)
	game.mouse_gas = false
	assert(game.ambulance.global_position.distance_to(fallback) > .2, "Fallback must be driveable")
	game.building_bounds.pop_back()
	game.road_checkpoint = checkpoint
	game.road_checkpoint.position = original + Vector3.UP * 30.0
	game.mode = "menu"
	game._resume_road_checkpoint()
	assert(game.ambulance.global_position.is_equal_approx(original))
	print("Saved vehicle found a driveable fallback behind a new obstruction and returned to ground from an invalid height.")
	game._finish_quit(false)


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
		game.sound_on = i == 1
		game._apply_channel_volume("Engines", 37.0)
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
		assert(not game.sound_on, "Resumed profiles must start with the siren switched off")
		assert(is_equal_approx(game._channel_volume("Engines"), 37.0), "Engine mix volume must survive resume")
		game._update_siren()
		assert(not game.siren_player.playing, "Resuming a trip must not start siren playback")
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
		var home: Vector2 = game._depot_bay(index)
		assert(parked.visible and Vector2(parked.global_position.x, parked.global_position.z).is_equal_approx(home),
			"The checkpoint must leave the other driveable cars in their assigned bays")
	var neighbour: Node3D = game.parked_cars[neighbour_index]
	assert(neighbour.global_position.distance_to(beside_parked_cars) < 7.0,
		"The resume scenario must still have a nearby driveable car")
	print("Continue restored the saved estate and left the nearby Vovlo and the Gullwing in their assigned bays.")
	game.mode = "menu"
	var motorcycle_index: int = game.POLICE_MOTORCYCLE
	game.vehicle_selector.get_child(motorcycle_index).pressed.emit()
	game.start_button.pressed.emit()
	game.phone.open_button.pressed.emit()
	assert(game.phone.take_job.visible)
	game.phone.take_job.pressed.emit()
	var coins_before_patrol: int = game.wallet
	game.ambulance.global_position = game._mission_destination()
	game._help_at_target()
	assert(game.mission_index == 1 and game.wallet == coins_before_patrol + 10)
	var yard := game.get_node("Polisstationen/PoliceVehicleYard") as Node3D
	var bike_position := yard.to_global(Vector3(9.6, -.06, -6.0))
	game.ambulance.global_position = bike_position
	game.ambulance.rotation.y = yard.global_rotation.y + PI
	game.seat_button.pressed.emit()
	assert(game.walker.visible and not game.ambulance.visible, "Dismount before saving the motorcycle")
	var walk_position: Vector3 = game.walker.position
	var bike_pose: Transform3D = game.parked_cars[motorcycle_index].global_transform
	game._save_checkpoint()
	game.free()
	game = scene.instantiate()
	root.add_child(game)
	game.find_child("ResumeCheckpoint", true, false).pressed.emit()
	var motorcycle: Node3D = game.parked_cars[motorcycle_index]
	assert(game.vehicle_index == motorcycle_index and game.walker.visible and motorcycle.visible)
	assert(game.walker.position.is_equal_approx(walk_position))
	assert(motorcycle.global_transform.is_equal_approx(bike_pose), "Continue must restore the parked motorcycle outside its original bay")
	game.seat_button.pressed.emit()
	assert(not game.walker.visible and not motorcycle.visible and game.ambulance.visible)
	assert(game.ambulance.global_position.is_equal_approx(bike_position) and game.player_wheels.size() == 2)
	assert(not game.free_drive and game.mission_index == 1 and game.wallet == coins_before_patrol + 10)
	assert(game.phone.current_job == game.MOTORCYCLE_PATROL_TASKS[2])
	for stop: int in [2, 1]:
		var expected: Vector3 = game.TARGETS[stop]
		var destination: Vector3 = game._mission_destination()
		assert(Vector2(destination.x, destination.z).is_equal_approx(Vector2(expected.x, expected.z)))
		game.ambulance.global_position = destination
		game._help_at_target()
	assert(game.mode == "complete" and game.wallet == coins_before_patrol + 30 and game.road_checkpoint.is_empty())
	print("Continue restored the parked police motorcycle and resumed the patrol with no duplicate payment.")
	game._finish_quit(false)

func check_local_bodies() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	while not is_instance_valid(game.start_button):
		await process_frame
	game.set_process(false)
	game.traffic_data.clear()
	game._select_player_profile(false, true)
	var id: int = game.PORSCHE
	var card: Button = game.vehicle_selector.get_child(game._road_card(id))
	var cycle := card.get_node("Body") as Button
	var police: Button = game.vehicle_selector.get_child(game._road_card(game.XC60_POLICE))
	police.get_node("Body").pressed.emit()
	cycle.pressed.emit()
	cycle.pressed.emit()
	var picture := card.icon
	assert(game.local_bodies.selected[id] == "citrine")
	game.start_button.pressed.emit()
	game.ambulance.position = Vector3(28, game._surface_height(28, 0), 0)
	game.ambulance.rotation.y = .3
	game._change_seat()
	assert(game.walker.visible)
	game._save_checkpoint()
	var key: String = game._fleet_keys[id]
	assert(game.road_checkpoint.local_bodies_v1[key] == "citrine")
	# Preserve a sole installed option if more bodies are added next launch.
	var partial := preload("res://scripts/local_vehicle_bodies.gd").new()
	partial.selected[id] = "citrine"
	assert(partial.checkpoint(game._fleet_keys)[key] == "citrine")
	game.mode = "menu"
	game._select_player_profile(true, true)
	assert(game.local_bodies.selected[id] == "wing" and card.icon != picture)
	assert(game.local_bodies.selected[game.XC60_POLICE] == "patrol")
	game._select_player_profile(false, true)
	assert(game.local_bodies.selected[id] == "citrine" and card.icon == picture)
	assert(game.local_bodies.selected[game.XC60_POLICE] == "x5")
	# A preview change cannot rewrite a saved drive.
	cycle.pressed.emit()
	assert(game.local_bodies.selected[id] == "wing")
	game._resume_road_checkpoint()
	var parked: Node3D = game.parked_cars[id]
	assert(game.walker.visible and parked.visible)
	assert(parked.get_node("Parked exterior").find_child("Citrus coupe", true, false).is_visible_in_tree())
	assert(card.icon == picture and cycle.text.begins_with("3/3"))
	game._change_seat()
	assert(game.ambulance.visible and not game.walker.visible)
	assert(game.local_bodies.shell.find_child("Citrus coupe", true, false).is_visible_in_tree())
	for invalid in [null, 8, {}, {key: "x5"}, {key: "missing"}, {key: []}]:
		game.local_bodies.restore(invalid, game._fleet_keys)
		assert(game.local_bodies.selected[id] == "wing" and cycle.text.begins_with("1/3"))
	print("Restored local choices, gallery pictures, parked exterior and re-entry across profiles.")
	game._finish_quit(false)
