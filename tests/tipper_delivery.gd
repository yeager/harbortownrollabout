extends SceneTree

func _initialize() -> void:
	check_delivery.call_deferred()

func check_delivery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	var tile := game.vehicle_selector.get_child(game.TIPPER) as Button
	if not tile.icon or tile.icon.get_size() != Vector2(256, 128) or tile.icon.resource_path != "res://vehicles/tipper_thumbnail.png":
		printerr("The tipper does not have its own vehicle selector image")
		quit(1)
		return
	tile.pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	game.mouse_steering = .5
	game._drive(.1)
	if game.front_knuckles.size() != 2 or game.rear_tire_contacts.size() != 4:
		printerr("The tipper must steer on its front axle and have two rear axles")
		quit(1)
		return
	for pivot: Node3D in game.player_wheels:
		var knuckle := pivot.get_parent_node_3d()
		var should_turn: bool = knuckle in game.front_knuckles
		if should_turn == is_zero_approx(knuckle.rotation.y):
			printerr("Unexpected tipper wheel steering on ", knuckle)
			quit(1)
			return
	game.mouse_steering = 0.0
	game.steering = 0.0
	var indicators: RefCounted = game.driven_turn_signals
	for direction in [-1, 1]:
		indicators.advance(direction, 0.0, false)
		var active: Array = indicators.left if direction < 0 else indicators.right
		var inactive: Array = indicators.right if direction < 0 else indicators.left
		if active.size() != 2 or not active.all(func(lamp: Node3D): return lamp.visible) or inactive.any(func(lamp: Node3D): return lamp.visible):
			printerr("The tipper must flash both lamps only on the selected side")
			quit(1)
			return
		var lenses_used: Array[String] = []
		for lamp: Node3D in active:
			lenses_used.append(String(lamp.get_parent().name))
		if not lenses_used.any(func(lens: String): return lens.begins_with("Front amber indicator")) or not lenses_used.any(func(lens: String): return lens.begins_with("Rear indicator lens")):
			printerr("The turn signals are not attached to the modelled front and rear lenses")
			quit(1)
			return
	indicators.advance(0.0, 0.0, false)
	var lenses: Array[Node] = game.vehicle_model.find_children("Projector headlight*", "MeshInstance3D", true, false)
	if lenses.size() != 2 or game.headlights.size() != 2:
		printerr("The tipper must have two projector headlights")
		quit(1)
		return
	for night in [true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		for i in lenses.size():
			var lens := lenses[i] as MeshInstance3D
			var beam: SpotLight3D = game.headlights[i]
			var lens_center := lens.to_global(lens.get_aabb().get_center())
			var luminous: bool = lens.get_active_material(0).emission_energy_multiplier > 0.0
			if beam.global_position.distance_to(lens_center) > .05 or beam.visible != night or luminous != night:
				printerr("Tipper headlight did not match its projector or time of day")
				quit(1)
				return
	var rear_lenses: Array[Node] = game.vehicle_model.find_children("Reversing lens*", "MeshInstance3D", true, false)
	if rear_lenses.size() != 2 or not game.reverse_lens or not game.player_brake_lens:
		printerr("The tipper needs two reversing lenses and separate brake lights")
		quit(1)
		return
	game.speed = 1.0
	game.mouse_brake = true
	game._drive(.10)
	if game.player_brake_lens.emission_energy_multiplier < 2.0 or game.reverse_lens.emission_energy_multiplier > 0.0:
		printerr("Tipper did not illuminate only the brake lights when stopping")
		quit(1)
		return
	game.mouse_brake = false
	game._drive(.01)
	Input.action_press("ui_down")
	game._drive(.10)
	Input.action_release("ui_down")
	if game.speed >= 0 or game.reverse_lens.emission_energy_multiplier <= 0.0:
		printerr("Tipper reversing lights did not follow reversing motion")
		quit(1)
		return
	var picture := "--tipper-picture" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	if picture:
		game.ui.hide()
		indicators.advance(1.0, 0.0, false)
		game.camera.position = game.ambulance.to_global(Vector3(5, 3, 9))
		game.camera.look_at(game.ambulance.position + Vector3.UP * 1.25)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://tipper-reversing.png")
		indicators.advance(0.0, 0.0, false)
		game.ui.show()
	game.speed = 0.0
	game._drive(.01)
	game.map_button.pressed.emit()
	var town_map := game.get_node("TownMap") as Window
	await process_frame
	var chart := town_map.find_child("TownMapChart", true, false) as Control
	var pins: Array[Rect2] = []
	for pin: Button in chart.find_children("*", "Button", false, false):
		var bounds := pin.get_rect()
		if not Rect2(Vector2.ZERO, chart.size).encloses(bounds) or pins.any(func(other: Rect2): return bounds.intersects(other)):
			printerr("Town map pin is clipped or overlaps another destination: ", pin.text)
			quit(1)
			return
		pins.append(bounds)
	if pins.size() != game.MAP_NAMES.size():
		printerr("A destination is missing its map pin")
		quit(1)
		return
	for button: Button in town_map.find_children("*", "Button", true, false):
		if button.text.ends_with(game.tr("Equipment yard")):
			button.pressed.emit()
			break
	if town_map.visible or game.map_goal != game.TIPPER_PICKUP or not game.navigator.cached_wide_turns:
		printerr("The town map did not set a wide-turn route to the equipment yard")
		quit(1)
		return
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	if game.phone.current_job != game.TIPPER_PREPARE:
		printerr("The phone did not explain how to prepare an empty loading deck")
		quit(1)
		return
	game.ambulance.position = game._mission_destination()
	if game.tablet_controls:
		game._refresh_status()
		if game.tablet_controls.help_pad.is_visible_in_tree() or game.status_label.text != game.tr(game.TIPPER_PREPARE):
			printerr("An empty deck must explain how to get gravel without offering a load action")
			quit(1)
			return
	game._help_at_target()
	if game.tipper_load != 0 or game.mission_index != 0 or game.player_wheels.size() != 6:
		printerr("Tipper rig or empty pickup failed")
		quit(1)
		return
	var sand: Node3D = game.excavation_sand
	var buckets := 3 if "--multiple-gravel-buckets" in OS.get_cmdline_user_args() else 1
	# Exercise the last load in a partly hauled batch.
	sand.hauled = sand.LOADS - buckets
	sand.remaining = buckets
	game.tipper_stockpile = sand.hauled
	game._update_tipper_load()
	for bucket in buckets:
		game.cab_turntable.rotation.y = 0.0
		game.boom_joint.rotation.x = -.1
		game.stick_joint.rotation.x = .2
		game.bucket_joint.rotation.x = -.7
		game._support_bucket()
		sand.move_bucket(game.bucket_joint, .1)
		if not sand.cargo.visible or game._bucket_clearance() < 0.0:
			printerr("The real excavator bucket could not reach the pile from its work position")
			quit(1)
			return
		game.cab_turntable.rotation.y = -PI * .5
		game.boom_joint.rotation.x = -.3
		game.bucket_joint.rotation.x = -.6
		game._support_bucket()
		sand.move_bucket(game.bucket_joint, -.1)
		if sand.cargo.visible or sand.delivered != bucket + 1:
			printerr("The real excavator bucket could not unload onto the deck")
			quit(1)
			return
	game._refresh_dispatch()
	if game.phone.current_job != game.TIPPER_TASKS[0]:
		printerr("The phone did not offer pickup after material was prepared")
		quit(1)
		return
	if game.tablet_controls:
		game.message_timer = 0.0
		game._refresh_status()
		if not game.tablet_controls.help_pad.is_visible_in_tree() or game.status_label.text != "✓ · " + game.tr(game.TIPPER_TASKS[0]):
			printerr("A prepared load must show a touch action and the pickup instruction")
			quit(1)
			return
	help(game)
	if game.tipper_load != buckets or sand.delivered != 0 or sand.cargo.visible or not game.tipper_gravel.visible or not is_equal_approx(game._vehicle_payload(), 500.0 * buckets):
		printerr("The tipper did not collect gravel unloaded by the bucket")
		quit(1)
		return
	if game.status_label.text != game.tr_n("Loaded %d bucket of gravel.", "Loaded %d buckets of gravel.", buckets) % buckets:
		printerr("The driver did not get confirmation of the gravel load")
		quit(1)
		return
	var shown_arrows := 0
	for arrow: Node3D in game.route_arrows:
		if not arrow.visible:
			continue
		shown_arrows += 1
		if not game.TIPPER_LOADING_LANE.has_point(Vector2(arrow.position.x, arrow.position.z)):
			printerr("The loaded tipper was routed outside its loading lane")
			quit(1)
			return
	if shown_arrows < 2:
		printerr("No direct route arrows between the loading and unloading points")
		quit(1)
		return
	game._change_seat()
	if not game.walker.visible or not game.parked_tipper_gravel.is_visible_in_tree():
		printerr("The parked tipper lost its visible load")
		quit(1)
		return
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.TIPPER or not game.tipper_gravel.is_visible_in_tree():
		printerr("The tipper lost its visible load after re-entry")
		quit(1)
		return
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	if game.vehicle_index != game.TIPPER or game.tipper_load != buckets or game.mission_index != 1 or not game.tipper_gravel.visible:
		printerr("Loaded tipper or mission stage lost on resume")
		quit(1)
		return
	game.traffic_data.clear()
	var target: Vector3 = game._mission_destination()
	game.ambulance.rotation.y = -PI * .5
	game.mouse_gas = true
	for frame in 600:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.distance_to(target) < 3.4:
			break
	game.mouse_gas = false
	for frame in 120:
		game._drive(1.0 / 60.0)
		if absf(game.speed) < .12:
			break
	if not game._at_target() or absf(game.speed) >= .12:
		printerr("Could not drive the loaded tipper to its unloading point: ", game.ambulance.position)
		quit(1)
		return
	var before: int = game.wallet
	help(game)
	game._process(1.5)
	if game.tipper_bed.rotation.x >= -.6 or game.tipper_gate.rotation.x <= .4 or not game.tipper_ram.visible or game.player_brake_lens.emission_energy_multiplier < 2.0:
		printerr("The bed, gate and hydraulic lift did not animate")
		quit(1)
		return
	if game.tablet_controls and game.tablet_controls.help_pad.is_visible_in_tree():
		printerr("The tablet help pad stayed visible while the bed was tipping")
		quit(1)
		return
	if picture:
		game.ui.hide()
		game.mission_marker.hide()
		game.camera.position = game.ambulance.position + Vector3(8, 5, 10)
		game.camera.look_at(game.ambulance.position + Vector3.UP * 2.1)
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://tipper-raised.png")
	var raised_angle: float = game.tipper_bed.rotation.x
	game._toggle_pause()
	game._process(.75)
	if not is_equal_approx(game.tipper_bed.rotation.x, raised_angle) or game.wallet != before:
		printerr("The tipper continued unloading while paused")
		quit(1)
		return
	game._toggle_pause()
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	if game.tipper_load != buckets or not game.tipper_gravel.visible or game.wallet != before or not game._at_target():
		printerr("An interrupted tip lost the gravel, stop, or reward state")
		quit(1)
		return
	help(game)
	game._process(3.3)
	game._help_at_target()
	if game.tipper_load != 0 or game.wallet != before + 15 or not game.free_drive or not game.tipper_dump.visible or not is_zero_approx(game.tipper_bed.rotation.x):
		printerr("Gravel drop, one-time reward or lowered bed failed")
		quit(1)
		return
	if game.excavation_sand.remaining != game.excavation_sand.LOADS or game.excavation_sand.hauled != 0 or game.tipper_stockpile != game.excavation_sand.LOADS:
		printerr("The finished batch did not leave a new source pile and a full delivered pile")
		quit(1)
		return
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if game.phone.delivery_receipts != PackedStringArray([game.phone.GRAVEL_RECEIPT]):
		printerr("Expected exactly one saved gravel receipt")
		quit(1)
		return
	game.phone.receipt_menu.about_to_popup.emit()
	var receipts: PopupMenu = game.phone.receipt_menu.get_popup()
	if receipts.item_count != 1 or not receipts.get_item_text(0).ends_with(game.tr("Equipment yard")):
		printerr("The gravel receipt is missing from the equipment yard entry")
		quit(1)
		return
	receipts.id_pressed.emit(0)
	if game.phone.receipt_dialog.dialog_text != game.tr(game.phone.GRAVEL_RECEIPT):
		printerr("The phone did not open the saved gravel receipt")
		quit(1)
		return
	print(buckets, " gravel buckets dug, picked up, saved and tipped for one reward.")
	game._finish_quit(false)

func help(game: Node3D) -> void:
	if not game.tablet_controls:
		game._help_at_target()
		return
	game._refresh_status()
	var pad: TouchScreenButton = game.tablet_controls.help_pad
	for pressed in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = pad.get_global_transform_with_canvas().origin
		event.pressed = pressed
		root.push_input(event, true)
		Input.flush_buffered_events()
