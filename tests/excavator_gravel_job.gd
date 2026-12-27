extends SceneTree

func _initialize() -> void:
	check_job.call_deferred()

func check_job() -> void:
	var scene := preload("res://main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	game.vehicle_selector.get_child(game.LEGACY_ROAD_COUNT).pressed.emit()
	game.start_button.pressed.emit()
	game.set_process(false)
	var carriage := game.excavator.find_child("Cross carriage", true, false) as MeshInstance3D
	var signals = game.excavator_turn_signals
	var faces := carriage.mesh.get_faces()
	for side in [-1, 1]:
		signals.advance(side, 0, true)
		var lamps: Array = signals.left if side < 0 else signals.right
		assert(lamps.size() == 2 and not game.cab_turntable.is_ancestor_of(carriage))
		var ends := {}
		for lamp: MeshInstance3D in lamps:
			var lens := lamp.get_parent() as MeshInstance3D
			assert(lamp.visible and lens.get_parent() == carriage and lens.position.x * side > 0)
			ends[signf(lens.position.z)] = true
			var half: Vector3 = lens.get_aabb().size * .5
			for belt in game.crawler_belts:
				assert(absf(belt.position.x - lens.position.x) > .455 + half.x)
			for x in [-1, 1]:
				for y in [-1, 1]:
					var p := lens.position + Vector3(x * half.x, y * half.y, 0)
					var d := Vector3.BACK * half.z
					var hit := false
					for i in range(0, faces.size(), 3):
						if Geometry3D.segment_intersects_triangle(p-d, p+d, faces[i], faces[i+1], faces[i+2]) != null:
							hit = true
							break
					assert(hit)
		assert(ends.size() == 2)
	signals.advance(0, 0, false)
	if "--reach-only" in OS.get_cmdline_user_args():
		if check_bucket_reach(game):
			game._finish_quit(false)
		else:
			quit(1)
		return
	var stockpile: MeshInstance3D = game.excavation_sand.pile
	var bucket_bounds: AABB = game.bucket_joint.global_transform * game._model_bounds(game.bucket_joint, game.bucket_joint)
	assert(not bucket_bounds.intersects(stockpile.global_transform * stockpile.get_aabb()),
		"The parked excavator bucket must be clear of the stockpile")
	assert(not game.excavation_sand.cargo.visible, "The excavator bucket should start empty")
	game.phone.open_button.pressed.emit()
	game.excavation_sand.remaining = 0
	game.excavation_sand.delivered = game.excavation_sand.LOADS
	game.excavation_sand.refresh()
	game._refresh_dispatch()
	assert(not game.phone.take_job.is_visible_in_tree() and game.phone.current_job == game.EXCAVATOR_GRAVEL_WAIT)
	game.excavation_sand.remaining = game.excavation_sand.LOADS
	game.excavation_sand.delivered = 0
	game.excavation_sand.refresh()
	game._refresh_dispatch()
	assert(game.operating_excavator and game.phone.take_job.is_visible_in_tree())
	game.phone.take_job.pressed.emit()
	assert(game.excavator_gravel_job and game.phone.current_job == game.EXCAVATOR_GRAVEL_TASK)
	var before: int = game.wallet
	var before_points: int = game.delivery_points
	game.cab_turntable.rotation.y = 0.0
	game.boom_joint.rotation.x = -.1
	game.stick_joint.rotation.x = .2
	game.bucket_joint.rotation.x = -.7
	game._support_bucket()
	var hull: Transform3D = game.excavator.transform
	var sand: Node3D = game.excavation_sand
	var tip: Vector3 = game.bucket_joint.to_global(sand.TOOTH_TIP)
	var contact: Vector3 = sand.pile.to_local(tip)
	contact.x = 1.05
	game.excavator.position += sand.pile.to_global(contact) - tip
	var outside: Vector3 = game.excavator.position
	var stick_angle: float = game.stick_joint.rotation.x
	Input.action_press("pad_accelerate")
	game.tablet_excavator_arm = true
	game._drive_excavator(.1)
	assert(game.excavator.position.is_equal_approx(outside) and game.stick_joint.rotation.x > stick_angle,
		"Work mode should move the stick without driving the excavator")
	assert(not sand.cargo.visible and sand.remaining == sand.LOADS)
	assert(not game.gravel_contact.playing)
	Input.action_release("pad_accelerate")
	game.tablet_excavator_arm = false
	game._drive_excavator(.01)
	Input.action_press("pad_accelerate")
	game._drive_excavator(.1)
	Input.action_release("pad_accelerate")
	assert(game.excavator.position.distance_to(outside) > .01 and not sand.cargo.visible,
		"Drive mode should move the tracks without collecting gravel")
	game.excavator.transform = hull
	game.crawler_speed = 0.0
	game.stick_joint.rotation.x = stick_angle
	game._drive_excavator(0.0)
	game._move_excavator_bucket(.1)
	assert(game.excavation_sand.cargo.visible and game.wallet == before)
	assert(game.gravel_contact.playing and game.gravel_contact.stream.resource_path.ends_with("gravel_scoop.wav"))
	assert(game.gravel_contact.get_parent() == game.bucket_joint)
	var remaining: int = game.excavation_sand.remaining
	game._refresh_status()
	assert(game.status_label.text == game.tr(game.EXCAVATOR_GRAVEL_FULL))
	game._save_checkpoint()
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	assert(game.operating_excavator and game.excavator_gravel_job and game.excavation_sand.cargo.visible)
	assert(game.excavation_sand.remaining == remaining and game.excavation_sand.delivered == 0)
	assert(game.wallet == before and game.delivery_points == before_points)
	game.cab_turntable.rotation.y = -PI * .5
	game.boom_joint.rotation.x = -.3
	game.stick_joint.rotation.x = .2
	game.bucket_joint.rotation.x = -.6
	game._support_bucket()
	# The shell's inner profile and the plane across its mouth, in joint Z/Y.
	var cavity := PackedVector2Array([
		Vector2(-.65,-.84), Vector2(.27,-.80), Vector2(.48,-.63),
		Vector2(.54,-.36), Vector2(.42,-.14), Vector2(.16,.04)
	])
	var cargo: MeshInstance3D = game.excavation_sand.cargo
	var bucket: Node3D = game.bucket_joint
	var cargo_to_bucket := bucket.global_transform.affine_inverse() * cargo.global_transform
	for vertex: Vector3 in cargo.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
		var point := cargo_to_bucket * vertex
		assert(absf(point.x) < .79 and Geometry2D.is_point_in_polygon(Vector2(point.z, point.y), cavity),
			"Lifted gravel extends outside the shell or through the bucket mouth")
	assert(not game.gravel_contact.playing)
	game._move_excavator_bucket(-.1)
	assert(game.gravel_contact.playing and game.gravel_contact.stream.resource_path.ends_with("gravel_drop.wav"))
	game._toggle_pause()
	game._toggle_pause()
	assert(game.gravel_contact.playing)
	game.gravel_contact.stop()
	game._move_excavator_bucket(-.1)
	assert(not game.gravel_contact.playing)
	assert(not game.excavator_gravel_job and not game.excavation_sand.cargo.visible and game.excavation_sand.delivered == 1)
	assert(game.wallet == before + 10 and game.delivery_points == before_points + 10 and game.tipper_load == 0)
	assert(game.road_checkpoint.excavator_gravel_job == false and game.road_checkpoint.sand.y == 1)
	# The dump itself must save the completed job and the available gravel.
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	assert(game.operating_excavator and not game.excavator_gravel_job)
	assert(not game.excavation_sand.cargo.visible and game.excavation_sand.delivered == 1)
	assert(game.excavation_sand.remaining == remaining and game.wallet == before + 10)
	assert(game.phone.delivery_receipts == PackedStringArray([game.phone.EXCAVATOR_RECEIPT]))
	var excavator_name: String = game.EXTRA_GALLERY_NAMES[0]
	assert(game.phone.delivery_receipt_vehicles[0] == excavator_name)
	game.phone.open_button.pressed.emit()
	assert(game.phone.handset.is_visible_in_tree() and game.phone.receipt_menu.is_visible_in_tree())
	game.phone.receipt_menu.show_popup()
	var receipt_list: PopupMenu = game.phone.receipt_menu.get_popup()
	assert(receipt_list.item_count == 1 and receipt_list.get_item_text(0).ends_with(game.tr(excavator_name)))
	receipt_list.hide()
	receipt_list.id_pressed.emit(receipt_list.get_item_id(0))
	assert(game.phone.receipt_dialog.dialog_text == game.tr(excavator_name) + "\n" + game.tr(game.phone.EXCAVATOR_RECEIPT))
	game.phone.receipt_dialog.hide()
	game.phone.open_button.pressed.emit()
	game._move_excavator_bucket(-.1)
	assert(game.excavation_sand.delivered == 1 and game.wallet == before + 10)
	game._change_seat()
	assert(game.walker.visible and not game.operating_excavator)
	var truck: Node3D = game.parked_cars[game.TIPPER]
	var truck_half_size: Vector2 = game.parked_sizes[game.TIPPER]
	game.walker.global_position = truck.to_global(Vector3(truck_half_size.x + .5, 0, -truck_half_size.y * .27))
	assert(game._nearest_car() == game.TIPPER)
	game._change_seat()
	assert(game.vehicle_index == game.TIPPER and not game.walker.visible)
	game.phone.open_button.pressed.emit()
	game.phone.take_job.pressed.emit()
	assert(game.phone.current_job == game.TIPPER_TASKS[0])
	game.ambulance.position = game._mission_destination()
	game._help_at_target()
	assert(game.tipper_load == 1 and game.excavation_sand.delivered == 0 and game.wallet == before + 10)
	game._refresh_dispatch()
	assert(game.mission_index == 1 and game.phone.current_job == game.TIPPER_TASKS[1],
		"A partial load must advance the phone to the unloading step")
	assert(game.tipper_gravel.visible and game._vehicle_payload() == 500.0)
	game.ambulance.position = game._mission_destination()
	game._help_at_target()
	game._process(3.3)
	assert(game.tipper_load == 0 and game.wallet == before + 25 and game.delivery_points == before_points + 25)
	assert(game.free_drive and game.tipper_stockpile == 1 and game.excavation_sand.remaining == remaining,
		"An early delivery must add only its single bucket and leave the rest of the source available")
	assert(game.phone.delivery_receipts.count(game.phone.GRAVEL_RECEIPT) == 1)
	game.queue_free()
	await process_frame
	game = scene.instantiate()
	root.add_child(game)
	game._resume_road_checkpoint()
	game.set_process(false)
	game.phone.open_button.pressed.emit()
	game.phone.receipt_menu.show_popup()
	receipt_list = game.phone.receipt_menu.get_popup()
	assert(receipt_list.item_count == 2)
	assert(receipt_list.get_item_id(0) == 1 and receipt_list.get_item_id(1) == 0)
	receipt_list.hide()
	receipt_list.id_pressed.emit(receipt_list.get_item_id(0))
	var tipper_name: String = game.VEHICLE_NAMES_ALL[game.TIPPER]
	var tipper_receipt: String = game.phone.receipt_dialog.dialog_text
	assert(tipper_receipt.begins_with(game.tr(tipper_name) + "\n"))
	assert(tipper_receipt.contains(game.tr(game.phone.GRAVEL_RECEIPT)))
	assert(tipper_receipt.contains(game.tr("Delivered gravel: %d kg") % 500))
	game.phone.receipt_dialog.hide()
	receipt_list.id_pressed.emit(receipt_list.get_item_id(1))
	assert(game.phone.receipt_dialog.dialog_text == game.tr(excavator_name) + "\n" + game.tr(game.phone.EXCAVATOR_RECEIPT))
	game.phone.receipt_dialog.hide()
	print("Excavator and tipper completed separate jobs using the same gravel and paid 25 coins total.")
	game._finish_quit(false)

func check_bucket_reach(game: Node3D) -> bool:
	var machine: Node3D = game.excavator
	var parked_pose := machine.global_transform
	var reaches: Array[float] = []
	for side in [-1.0, 1.0]:
		var max_reach := 0.0
		for slew in range(65, 116, 5):
			game.cab_turntable.rotation.y = side * deg_to_rad(slew)
			for boom in range(17):
				for stick in range(21):
					for curl in range(11):
						game.boom_joint.rotation.x = lerpf(-.82, 0.0, boom / 16.0)
						game.stick_joint.rotation.x = lerpf(-.62, .65, stick / 20.0)
						game.bucket_joint.rotation.x = lerpf(-.95, .95, curl / 10.0)
						if game._bucket_clearance() < 0:
							continue
						var tip: Vector3 = game.bucket_joint.to_global(game.excavation_sand.TOOTH_TIP)
						max_reach = maxf(max_reach, machine.to_local(tip).x * side)
		reaches.append(max_reach)
	if reaches.min() < 4.0 or absf(reaches[0] - reaches[1]) > .05 or machine.global_transform != parked_pose:
		printerr("Unexpected lateral bucket reach from a fixed chassis: ", reaches)
		return false
	print("Maximum sampled tooth reach from chassis centre: left %.2f m, right %.2f m." % [reaches[0], reaches[1]])
	return true
