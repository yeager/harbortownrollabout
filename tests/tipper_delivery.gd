extends SceneTree
## Use -- --save-unloading to save during the tip and exit.
## Then use -- --resume-unloading with the same test profile in a new Godot process.

func _initialize() -> void:
	check_delivery.call_deferred()

func check_treads(model: Node3D) -> bool:
	var steps := model.find_children("Cab access step*", "MeshInstance3D", true, false)
	var pads := model.find_children("Step grip*", "MeshInstance3D", true, false)
	if steps.size() != 4 or pads.size() != 4:
		return false
	var shared: Mesh = pads[0].mesh
	for step: MeshInstance3D in steps:
		var deck := step.transform * step.get_aabb()
		var mounted := 0
		for pad: MeshInstance3D in pads:
			var bounds := pad.transform * pad.get_aabb()
			if not deck.intersects(bounds):
				continue
			if pad.mesh != shared or bounds.position.x < deck.position.x or bounds.end.x > deck.end.x:
				return false
			if bounds.position.z < deck.position.z or bounds.end.z > deck.end.z:
				return false
			if minf(absf(bounds.position.x), absf(bounds.end.x)) < .91 or bounds.end.y <= deck.end.y:
				return false
			mounted += 1
		if mounted != 1:
			return false
	return true


func check_delivery() -> void:
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	if OS.get_cmdline_user_args().has("--resume-unloading"):
		verify_interrupted_unload(game)
		return
	var muted := "--muted" in OS.get_cmdline_user_args()
	if muted:
		game.game_volume_slider.value = 0.0
	var tile := game.vehicle_selector.get_child(game.TIPPER) as Button
	var selector_picture := tile.icon as AtlasTexture
	var expected_region := Rect2(game.TIPPER % 6 * 256, floori(game.TIPPER / 6.0) * 128, 256, 128)
	if not selector_picture or selector_picture.atlas.resource_path != "res://vehicles/menu_gallery_atlas.png" or selector_picture.region != expected_region:
		printerr("The tipper does not have its own gallery atlas tile")
		quit(1)
		return
	tile.pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	if not check_treads(game.vehicle_model):
		printerr("Each tipper step needs one seated tread clear of the carrier")
		quit(1)
		return
	var approach_start := Vector2(-129, 37.35)
	var approach: PackedVector2Array = game._tipper_pickup_path(approach_start, Vector2.RIGHT)
	var repeated_approach: PackedVector2Array = game._tipper_pickup_path(approach_start, Vector2.RIGHT)
	if approach != repeated_approach or not approach.has(game.TIPPER_YARD_ENTRANCE):
		printerr("Tipping-yard directions must not append the turn again on each refresh")
		quit(1)
		return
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
	var roof_lenses: Array[Node] = game.vehicle_model.find_children("Roof spotlight lens*", "MeshInstance3D", true, false)
	if lenses.size() != 2 or roof_lenses.size() != 6 or game.headlights.size() != 2:
		printerr("Expected two dipped projector beams and six auxiliary roof lenses")
		quit(1)
		return
	for night in [true, false]:
		game.time_mode = 1 if night else 0
		game._update_daylight(0)
		if game.player_high_beams.visible:
			printerr("Auxiliary high beams must stay off during ordinary dipped lighting")
			quit(1)
			return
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
	var waiting_at_deck: Vector3 = game.TIPPER_PICKUP
	waiting_at_deck.y = game._surface_height(waiting_at_deck.x, waiting_at_deck.z)
	game.ambulance.global_position = waiting_at_deck
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	if game.phone.current_job != game.TIPPER_PREPARE:
		printerr("The phone did not explain how to prepare an empty loading deck")
		quit(1)
		return
	if not game._at_target() or not game.ambulance.global_position.is_equal_approx(waiting_at_deck):
		printerr("Taking the job must leave the tipper stopped at the loading deck")
		quit(1)
		return
	if game.tablet_controls:
		game._refresh_status()
		if game.tablet_controls.help_pad.is_visible_in_tree() or game.status_label.text != game.tr(game.TIPPER_PREPARE):
			printerr("An empty deck must explain how to get gravel without offering a load action")
			quit(1)
			return
	game._help_at_target()
	if game.tipper_load != 0 or game.mission_index != 0 or game.player_wheels.size() != 6 \
			or game.status_label.text != game.tr(game.TIPPER_PREPARE):
		printerr("Tipper rig or empty pickup failed")
		quit(1)
		return
	var sand: Node3D = game.excavation_sand
	var buckets := 3 if "--multiple-gravel-buckets" in OS.get_cmdline_user_args() else 1
	var direct_loading := "--direct-gravel-loading" in OS.get_cmdline_user_args()
	if direct_loading:
		buckets = 1
		game.ambulance.rotation.y = PI * .5
		game._change_seat()
		assert(game.walker.visible and game.parked_cars[game.TIPPER].visible)
		var truck_door: Vector3 = game.walker.position
		game.walker.position = game.excavator.position + Vector3.RIGHT * 3.8
		game.walker.position.y = game._foot_height(game.walker.position.x, game.walker.position.z)
		game._change_seat()
		assert(game.operating_excavator)
		game.cab_turntable.rotation.y = 0.0
		game.boom_joint.rotation.x = -.1
		game.stick_joint.rotation.x = .2
		game.bucket_joint.rotation.x = -.7
		game._support_bucket()
		game._move_excavator_bucket(.1)
		assert(sand.cargo.visible)
		game.cab_turntable.rotation.y = -2.022372
		game.boom_joint.rotation.x = -.15
		game.stick_joint.rotation.x = -.60
		game.bucket_joint.rotation.x = -.90
		game._support_bucket()
		if "--spill-beside-truck" in OS.get_cmdline_user_args():
			var bed: Node3D = game.parked_tipper_gravel.get_parent_node_3d()
			var tooth: Vector3 = game.bucket_joint.to_global(sand.TOOTH_TIP)
			var beside := bed.to_local(tooth)
			beside.x = 2.1
			game.excavator.global_position += bed.to_global(beside) - tooth
			game._move_excavator_bucket(-.01)
			assert(sand.spills.size() == 1 and not sand.cargo.visible)
			assert(game.tipper_load == 0 and sand.hauled == 0 and sand.delivered == 0)
			var spill: MeshInstance3D = sand.spills[0]
			var point := spill.global_position
			assert(spill.is_visible_in_tree() and absf(point.y - game._surface_height(point.x, point.z)) < .001)
			if "--capture-spill" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless":
				var camera := Camera3D.new()
				game.add_child(camera)
				camera.position = point + Vector3(3.2, 1.65, 3.2)
				camera.look_at(point + Vector3.UP * .45)
				camera.current = true
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_jpg(".cache/tipper-gravel-spill.jpg")
			assert(game.road_checkpoint.sand_spills.size() == 1)
			game._restore_gravel_progress()
			assert(sand.spills.size() == 1 and sand.spills[0].global_position.is_equal_approx(point))
			tooth = game.bucket_joint.to_global(sand.TOOTH_TIP)
			game.excavator.global_position += point - tooth
			game._move_excavator_bucket(.01)
			assert(sand.cargo.visible and sand.spills.is_empty() and game.tipper_load == 0)
			print("Missed gravel fell beside the truck, survived checkpoint restore and could be collected again.")
			game._finish_quit(false)
			return
		game._move_excavator_bucket(-.01)
		assert(not sand.cargo.visible and sand.delivered == 0 and sand.hauled == 1)
		assert(game.parked_tipper_gravel.is_visible_in_tree() and game.road_checkpoint.tipper_load == buckets)
		game._change_seat()
		assert(game.walker.visible and not game.operating_excavator)
		game.walker.position = truck_door
		game._change_seat()
		assert(not game.walker.visible and game.mission_index == 1 and game.tipper_load == buckets)
		assert(game.tipper_gravel.is_visible_in_tree())
		assert(game.phone.current_job == game.TIPPER_TASKS[1],
			"The tipper phone should switch from collecting gravel to tipping it")
		game._update_route_arrows()
	else:
		# Exercise the last load in a partly hauled batch.
		sand.hauled = sand.LOADS - buckets
		sand.remaining = buckets
		game.tipper_stockpile = sand.hauled
		game._update_tipper_load()
		var first_deposit_volume := 0.0
		for bucket in buckets:
			game.cab_turntable.rotation.y = 0.0
			game.boom_joint.rotation.x = -.1
			game.stick_joint.rotation.x = .2
			game.bucket_joint.rotation.x = -.7
			game._support_bucket()
			sand.move_bucket(game.bucket_joint, .1)
			if not sand.cargo.visible or game._bucket_clearance() < 0.0 \
					or sand.remaining != buckets - bucket - 1 or sand.delivered != bucket:
				printerr("Each scoop must move exactly one bucket of gravel from the source pile to the bucket")
				quit(1)
				return
			var previous_deposit: Vector3 = sand.deposit.scale
			sand.move_bucket(game.bucket_joint, -.1)
			if not sand.cargo.visible or sand.delivered != bucket or sand.deposit.scale != previous_deposit:
				printerr("Opening away from the deck should leave the bucket and deposit unchanged")
				quit(1)
				return
			game.cab_turntable.rotation.y = -PI * .5
			game.boom_joint.rotation.x = -.3
			game.bucket_joint.rotation.x = -.6
			game._support_bucket()
			sand.move_bucket(game.bucket_joint, -.1)
			if sand.cargo.visible or sand.delivered != bucket + 1 or not sand.deposit.is_visible_in_tree() \
					or sand.remaining != buckets - bucket - 1:
				printerr("The real excavator bucket could not unload onto the deck")
				quit(1)
				return
			var volume: float = sand.deposit.basis.determinant()
			if bucket == 0:
				first_deposit_volume = volume
			elif not is_equal_approx(volume, first_deposit_volume * (bucket + 1)):
				printerr("Visible gravel at the loading deck did not grow in proportion to the emptied buckets")
				quit(1)
				return
		game._refresh_dispatch()
		if game.phone.current_job != game.TIPPER_TASKS[0]:
			printerr("The phone did not offer pickup after material was prepared")
			quit(1)
			return
		var loading_stop: Vector3 = game._mission_destination()
		var loading_heading: Basis = game.ambulance.basis
		game.ambulance.position = loading_stop + Vector3.BACK * 3.0
		game.ambulance.basis = Basis.looking_at(Vector3.FORWARD)
		game._help_at_target()
		game._update_route_arrows()
		if game._at_target() or game.tipper_load != 0 or sand.delivered != buckets \
				or not game.route_arrows.any(func(arrow: Node3D): return arrow.visible):
			printerr("The wrong side of the loading deck must reject pickup and keep the route visible")
			quit(1)
			return
		game.ambulance.position = loading_stop
		# The loading lane is a position check. The cab can face either end of it.
		game.ambulance.basis = loading_heading.rotated(Vector3.UP, PI)
		var reversed_loading_pose: Transform3D = game.ambulance.global_transform
		if game.tablet_controls:
			game.message_timer = 0.0
			game._refresh_status()
			if not game.tablet_controls.help_pad.is_visible_in_tree() or game.status_label.text != "✓ · " + game.tr(game.TIPPER_TASKS[0]):
				printerr("A prepared load must show a touch action and the pickup instruction")
				quit(1)
				return
		help(game)
		if game.tipper_load != buckets or sand.delivered != 0 or sand.remaining != 0 or sand.cargo.visible \
				or not game.tipper_gravel.visible or not is_equal_approx(game._vehicle_payload(), 500.0 * buckets) \
				or not game.ambulance.global_transform.is_equal_approx(reversed_loading_pose):
			printerr("The tipper did not collect gravel unloaded by the bucket")
			quit(1)
			return
		if game.status_label.text != game.tr_n("Loaded %d bucket of gravel.", "Loaded %d buckets of gravel.", buckets) % buckets:
			printerr("The driver did not get confirmation of the gravel load")
			quit(1)
			return
	print("Tipper loaded ", buckets, " gravel bucket(s).")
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
	var tipper_door: Vector3 = game.walker.global_position
	var parked_ambulance: Node3D = game.parked_cars[0]
	var ambulance_size: Vector2 = game.parked_sizes[0]
	var ambulance_door := parked_ambulance.to_global(Vector3(ambulance_size.x + .65, 0, -ambulance_size.y * .27))
	ambulance_door.y = game._foot_height(ambulance_door.x, ambulance_door.z)
	var wallet_before_switch: int = game.wallet
	game.walker.global_position = ambulance_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != 0 or game.wallet != wallet_before_switch:
		printerr("Changing from the loaded tipper to the ambulance failed")
		quit(1)
		return
	game._change_seat()
	if not game.walker.visible:
		printerr("Could not leave the ambulance to return to the tipper")
		quit(1)
		return
	game.walker.global_position = tipper_door
	game._change_seat()
	if game.walker.visible or game.vehicle_index != game.TIPPER or not game.tipper_gravel.is_visible_in_tree() \
			or game.mission_index != 1 or game.tipper_load != buckets or game.wallet != wallet_before_switch:
		printerr("The tipper lost its load or delivery progress after switching vehicles")
		quit(1)
		return
	var loaded_pose: Transform3D = game.ambulance.global_transform
	var loaded_wallet: int = game.wallet
	var loaded_stockpile: int = game.tipper_stockpile
	# Keep the separate-process scenario focused on the one interruption at the drop-off.
	var save_unloading := OS.get_cmdline_user_args().has("--save-unloading")
	for reopening in (0 if save_unloading else 2):
		print("Reopening loaded tipper, pass ", reopening + 1)
		game._save_checkpoint()
		game.queue_free()
		await process_frame
		game = load("res://main.tscn").instantiate()
		root.add_child(game)
		game._resume_road_checkpoint()
		game.set_process(false)
		if game.vehicle_index != game.TIPPER or game.tipper_load != buckets or game.mission_index != 1 \
				or not game.tipper_gravel.is_visible_in_tree() or not game.ambulance.global_transform.is_equal_approx(loaded_pose) \
				or game.wallet != loaded_wallet or game.tipper_stockpile != loaded_stockpile or game._vehicle_payload() != 500.0 * buckets:
			printerr("Loaded tipper or mission state changed on reopening ", reopening + 1)
			quit(1)
			return
	if direct_loading:
		assert(game.phone.current_job == game.TIPPER_TASKS[1],
			"The resumed phone should still direct the driver to the unloading point")
	game.traffic_data.clear()
	var target: Vector3 = game._mission_destination()
	var reverse_delivery := "--reverse-gravel-delivery" in OS.get_cmdline_user_args()
	if not reverse_delivery:
		game.ambulance.rotation.y = -PI * .5
	var gravel: MeshInstance3D = game.tipper_gravel
	assert(gravel.get_parent() == game.tipper_bed, "Gravel must move with the bed")
	var loaded_offset: Vector3 = gravel.position
	var route_locale := TranslationServer.get_locale()
	TranslationServer.set_locale("sv")
	game._help_at_target()
	if game._at_target() or game.tipper_tip_elapsed != 0.0 or game.tipper_load != buckets \
			or game.status_label.text != game.tr("Follow the green mission marker.") \
			or not game.mission_marker.visible:
		printerr("An attempted tip at the loading point should direct the driver to the unloading marker")
		quit(1)
		return
	TranslationServer.set_locale(route_locale)
	var inner_tyres: Array[Node] = game.vehicle_model.find_children("Inner twin tire*", "MeshInstance3D", true, false)
	var inner_rims: Array[Node] = game.vehicle_model.find_children("Pressed inner twin rim*", "MeshInstance3D", true, false)
	if inner_tyres.size() != 4 or inner_rims.size() != 4:
		printerr("The tipper needs four inner tyres and their rims")
		quit(1)
		return
	var initial_wheels: Array[Basis] = []
	for wheel: Node3D in game.player_wheels:
		initial_wheels.append(wheel.basis)
	for tyre: MeshInstance3D in inner_tyres:
		var pivot := tyre.get_parent()
		if pivot not in game.player_wheels or not pivot.find_child("Däck*", false, false) \
				or not pivot.find_child("Pressed inner twin rim*", false, false):
			printerr("An inner tyre or rim does not share the outer tyre's rolling pivot")
			quit(1)
			return
	var reverse_start: Vector3 = game.ambulance.position
	Input.action_press("ui_down")
	for frame in 24:
		game._drive(1.0 / 60.0)
	Input.action_release("ui_down")
	if (game.ambulance.position - reverse_start).dot(game.ambulance.basis.z) <= .05 or not gravel.visible \
			or not gravel.position.is_equal_approx(loaded_offset):
		printerr("Gravel did not follow the loaded bed while reversing")
		quit(1)
		return
	for i in game.player_wheels.size():
		if game.player_wheels[i].basis.is_equal_approx(initial_wheels[i]):
			printerr("A loaded tipper wheel did not roll while reversing")
			quit(1)
			return
	if reverse_delivery:
		Input.action_press("ui_down")
	else:
		game.mouse_gas = true
	for frame in 600:
		game._drive(1.0 / 60.0)
		if game.ambulance.position.distance_to(target) < 3.4:
			break
	Input.action_release("ui_down")
	game.mouse_gas = reverse_delivery
	game.mouse_brake = not reverse_delivery
	for frame in 120:
		game._drive(1.0 / 60.0)
		if not gravel.visible or not gravel.position.is_equal_approx(loaded_offset):
			printerr("Gravel shifted or disappeared while the truck slowed")
			quit(1)
			return
		if absf(game.speed) < .12:
			break
	game.mouse_gas = false
	game.mouse_brake = false
	if not game._at_target() or absf(game.speed) >= .12:
		printerr("Could not drive the loaded tipper to its unloading point: ", game.ambulance.position)
		quit(1)
		return
	print("Tipper reached the drop-off under its own power.")
	var before: int = game.wallet
	var stockpile_before: int = game.tipper_stockpile
	help(game)
	game.sound_on = true
	game._process(.6)
	var lift: AudioStreamPlayer3D = game.vehicle_audio.tipper_lift
	assert(lift.playing and not game.vehicle_audio.tipper_gravel.playing)
	var rising_center := lift.global_position
	var rising_pitch := lift.pitch_scale
	var rising_gain := lift.volume_db
	game._process(.9)
	assert(not lift.global_position.is_equal_approx(rising_center))
	assert(lift.global_position.is_equal_approx((game.tipper_ram.global_position + game.tipper_ram_stages.back().global_position) * .5))
	assert(lift.pitch_scale < rising_pitch and lift.volume_db < rising_gain)
	var stones: AudioStreamPlayer3D = game.vehicle_audio.tipper_gravel
	if not lift or not stones or not lift.playing or not stones.playing:
		printerr("Hydraulics and falling gravel should both be audible during unloading")
		quit(1)
		return
	assert(stones.global_position.is_equal_approx(game.tipper_falling_gravel.global_position))
	var tipped_offset: Vector3 = gravel.position
	if not gravel.visible or not is_equal_approx(tipped_offset.y, loaded_offset.y) \
			or tipped_offset.z >= loaded_offset.z - .15:
		printerr("Gravel did not slide along the raised bed before disappearing")
		quit(1)
		return
	if game.tipper_bed.rotation.x >= -.6 or game.tipper_gate.rotation.x <= .4 or not game.tipper_ram.visible or game.player_brake_lens.emission_energy_multiplier < 2.0:
		printerr("The bed, gate and hydraulic lift did not animate")
		quit(1)
		return
	var ram: Node3D = game.tipper_ram
	var stages: Array[Node3D] = game.tipper_ram_stages
	var upper_pin: Vector3 = game.tipper_bed.to_global(Vector3(0, .09, 4.40))
	assert(stages.size() == 6 and ram.scale.is_equal_approx(Vector3.ONE))
	assert(stages.back().global_position.distance_to(upper_pin) < .005)
	var hose: MeshInstance3D = game.tipper_hose
	assert(is_instance_valid(hose) and hose.visible)
	var hose_vertices: PackedVector3Array = hose.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	var supply: Vector3 = game.tipper_hose_supply.global_position
	var cylinder: Vector3 = game.tipper_hose_cylinder.global_position
	assert(is_equal_approx(hose.to_global(hose_vertices[0]).distance_to(supply), .020))
	assert(is_equal_approx(hose.to_global(hose_vertices[-1]).distance_to(cylinder), .020))
	var previous_height := .72
	for stage in stages:
		var extension := stage.position.y - previous_height
		assert(extension > .1 and extension < .70)
		previous_height = stage.position.y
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
	var raised_elapsed: float = game.tipper_tip_elapsed
	game._help_at_target()
	if game.tipper_tip_elapsed != raised_elapsed or game.tipper_load != buckets or game.wallet != before:
		printerr("A second action restarted or committed a tip with the bed raised")
		quit(1)
		return
	game._toggle_pause()
	game._process(.75)
	if lift.playing or stones.playing:
		printerr("Tipper sounds continued during pause")
		quit(1)
		return
	if not is_equal_approx(game.tipper_bed.rotation.x, raised_angle) or game.wallet != before:
		printerr("The tipper continued unloading while paused")
		quit(1)
		return
	game._toggle_pause()
	var partial := "--interrupt-partial-tip" in OS.get_cmdline_user_args()
	game._process(.25 if partial else .55)
	var saved_discharge: float = game.tipper_discharged
	var saved_heap: Vector3 = game.tipper_dump.scale
	if game.tipper_gravel.visible != partial or saved_discharge <= 0.0 or (saved_discharge < 1.0) != partial \
			or game.tipper_tip_elapsed <= 0.0 or game.tipper_load != buckets or not game.tipper_dump.visible \
			or game.tipper_stockpile != stockpile_before or game.wallet != before or not game.phone.delivery_receipts.is_empty():
		printerr("The tip must remain pending after the visible gravel leaves the bed")
		quit(1)
		return
	var saved_pose: Transform3D = game.ambulance.global_transform
	if game.walker.visible or not game.ambulance.visible or absf(game.speed) > .01 \
			or not game.tipper_falling_gravel.emitting:
		printerr("The checkpoint test needs a stopped driver and an active gravel discharge")
		quit(1)
		return
	game._save_checkpoint()
	if save_unloading:
		print("Saved the stopped tipper during its active gravel discharge.")
		game._finish_quit(false)
		return
	print("Reopening the tipper during unloading.")
	game.queue_free()
	await process_frame
	game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	if game.walker.visible or not game.ambulance.visible or absf(game.speed) > .01 \
			or not game.ambulance.global_transform.is_equal_approx(saved_pose) or game.tipper_falling_gravel.emitting:
		printerr("Restoring a tip should put the driver back at the saved stop with the gravel flow off")
		quit(1)
		return
	if game.tipper_load != buckets or game.tipper_gravel.visible != partial or game.wallet != before or not game._at_target() \
			or not is_equal_approx(game.tipper_discharged, saved_discharge) or not game.tipper_dump.scale.is_equal_approx(saved_heap) \
			or not is_equal_approx(game._vehicle_payload(), 500.0 * buckets * (1.0 - saved_discharge)) \
			or game.mission_index != 1 or game.free_drive or game.tipper_tip_elapsed != 0.0 \
			or not is_zero_approx(game.tipper_bed.rotation.x) or not is_zero_approx(game.tipper_gate.rotation.x) \
			or game.tipper_ram.visible or game.tipper_stockpile != stockpile_before or not game.phone.delivery_receipts.is_empty():
		printerr("An interrupted tip lost the gravel, stop, or reward state")
		quit(1)
		return
	help(game)
	game.sound_on = true
	game._process(1.38)
	if not game.vehicle_audio.tipper_lift.playing or game.vehicle_audio.tipper_gravel.playing:
		printerr("Restored tip should lift without replaying gravel already unloaded")
		quit(1)
		return
	if not is_equal_approx(game.tipper_discharged, saved_discharge) or game.tipper_falling_gravel.emitting \
			or not game.tipper_dump.scale.is_equal_approx(saved_heap):
		printerr("Restarting a tip discharged gravel that was already on the ground")
		quit(1)
		return
	var returning: AudioStreamPlayer3D = game.vehicle_audio.tipper_lift
	game._process(.22)
	var crest_pitch := returning.pitch_scale
	var crest_gain := returning.volume_db
	game._process(1.0)
	assert(returning.playing and not game.vehicle_audio.tipper_gravel.playing)
	assert(returning.pitch_scale > crest_pitch and returning.pitch_scale < rising_pitch)
	assert(returning.volume_db > crest_gain and returning.volume_db < rising_gain)
	if not finish_gravel_delivery(game, before):
		quit(1)
		return
	var expected_hauled := buckets if direct_loading else 0
	var expected_stockpile: int = buckets if direct_loading else game.excavation_sand.LOADS
	if game.excavation_sand.remaining != game.excavation_sand.LOADS - expected_hauled \
			or game.excavation_sand.hauled != expected_hauled or game.tipper_stockpile != expected_stockpile:
		printerr("The source and delivered piles do not account for the hauled gravel")
		quit(1)
		return
	# Seed one bucket at the loading deck for the next job.
	game.excavation_sand.remaining -= 1
	game.excavation_sand.delivered = 1
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	game.ambulance.position = game._mission_destination()
	help(game)
	if game.tipper_load != 1 or not game.tipper_gravel.visible or game.tipper_ram.visible \
			or not is_zero_approx(game.tipper_bed.rotation.x) or not is_zero_approx(game.tipper_gate.rotation.x) \
			or game.wallet != before + 15:
		printerr("The next load did not start with the bed and gate in their driving position")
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
	var original_locale := TranslationServer.get_locale()
	var captions := {
		"en": "Delivered gravel: %d kg",
		"sv": "Levererat grus: %d kg",
		"de": "Gelieferter Kies: %d kg",
		"es": "Grava entregada: %d kg",
		"fi": "Toimitettua soraa: %d kg",
		"fr": "Gravier livré : %d kg",
		"nb": "Levert grus: %d kg",
	}
	for locale: String in captions:
		TranslationServer.set_locale(locale)
		receipts.id_pressed.emit(0)
		var expected_receipt: String = game.tr(game.VEHICLE_NAMES_ALL[game.TIPPER]) + "\n" + game.tr(game.phone.GRAVEL_RECEIPT) + "\n" + (captions[locale] % (buckets * 500))
		if game.phone.receipt_dialog.dialog_text != expected_receipt:
			printerr("The saved gravel receipt had the wrong text or weight in ", locale)
			quit(1)
			return
		game.phone.receipt_dialog.hide()
	TranslationServer.set_locale(original_locale)
	var legacy := ConfigFile.new()
	legacy.set_value("player", "delivery_receipts", PackedStringArray([game.phone.GRAVEL_RECEIPT]))
	game._load_player_progress(legacy, "player")
	receipts.id_pressed.emit(0)
	if game.phone.receipt_dialog.dialog_text != game.tr(game.phone.GRAVEL_RECEIPT):
		printerr("An old gravel receipt must remain readable without an invented weight")
		quit(1)
		return
	game.phone.receipt_dialog.hide()
	if muted and not AudioServer.is_bus_mute(0):
		printerr("Master audio did not stay muted through the delivery and restarts")
		quit(1)
		return
	print(buckets, " gravel buckets dug, picked up, saved and tipped for one reward.")
	game._finish_quit(false)

func verify_interrupted_unload(game: Node3D) -> void:
	game._resume_road_checkpoint()
	game.set_process(false)
	var buckets: int = game.tipper_load
	var receipt_index: int = game.phone.delivery_receipts.size()
	if game.vehicle_index != game.TIPPER or game.mission_index != 1 or buckets < 1 \
			or not game._at_target() or game.tipper_gravel.visible != (game.tipper_discharged < 1.0) \
			or game.tipper_falling_gravel.emitting \
			or not is_zero_approx(game.tipper_bed.rotation.x):
		printerr("The saved tipper did not reopen loaded and ready to tip at the drop-off.")
		quit(1)
		return
	if not finish_gravel_delivery(game, game.wallet) \
			or game.phone.delivery_receipts.size() != receipt_index + 1 \
			or game.phone.delivery_receipts[receipt_index] != game.phone.GRAVEL_RECEIPT \
			or game.phone.gravel_receipt_kg.get(receipt_index) != buckets * 500:
		printerr("The reopened delivery did not issue exactly one receipt with the correct weight.")
		quit(1)
		return
	print("A fresh process finished the interrupted unload with 15 coins and one receipt for ", buckets * 500, " kg.")
	game._finish_quit(false)

func finish_gravel_delivery(game: Node3D, before: int) -> bool:
	help(game)
	game._process(3.3)
	if game.vehicle_audio.tipper_lift and (game.vehicle_audio.tipper_lift.playing or game.vehicle_audio.tipper_gravel.playing):
		printerr("Tipper sounds continued after the bed returned")
		return false
	game._help_at_target()
	if game.tipper_load != 0 or game.wallet != before + 15 or not game.free_drive \
			or not game.tipper_dump.visible or not is_zero_approx(game.tipper_bed.rotation.x):
		printerr("Gravel drop, one-time reward or lowered bed failed")
		return false
	return true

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
